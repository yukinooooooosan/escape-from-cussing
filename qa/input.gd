extends SceneTree
## Test the shipping input layer independently of timing in the browser.
const Game=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
const DT:=1.0/60
var g:=Game.new()
var r:=g.run
var faults:=0
var checks:=0

func verify(ok:bool,label:String):
	checks+=1
	if not ok:
		faults+=1
		printerr("FAIL ",label)

func touch(index:int,pressed:bool,cancelled:=false):
	var e:=InputEventScreenTouch.new()
	e.index=index
	e.position=Vector2(390,387)
	e.pressed=pressed
	e.canceled=cancelled
	g._input(e)

func keyboard(down:bool,repeat:=false):
	var e:=InputEventKey.new()
	e.keycode=KEY_SPACE
	e.pressed=down
	e.echo=repeat
	g._input(e)

func mouse(down:bool):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	g._input(e)

func advance(count:int):
	# Resuming intentionally clears the mute flag. This input-only
	# trace can traverse the whole city without a mixer callback, so
	# keep each accelerated batch silent, including after a resume.
	g.sound.muted=true
	for n in count:
		g._physics_process(DT)

func _initialize(): call_deferred("test")
func test():
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sound.muted=true
	touch(3,true)
	g.enter_portrait()
	verify(not g.down and not g.suspended and not g.cards.hand,"orientation clears title button")
	touch(3,false)
	verify(r.mode==Run.Mode.TITLE,"release outside title")
	touch(3,true)
	touch(3,false,true)
	verify(r.mode==Run.Mode.TITLE and not g.down,"cancelled start")
	touch(3,true)
	touch(1,true)
	touch(3,false)
	verify(not g.down and r.mode==Run.Mode.WALK,"start on primary finger release")
	touch(1,false)
	verify(r.mode==Run.Mode.WALK and not g.down,"ignore extra title release")
	advance(229)
	touch(1,true)
	touch(1,false)
	advance(72)
	verify(r.phone.page=="read","opening message")
	var stamp:=r.phone.elapsed
	g.interrupt()
	advance(60)
	verify(g.suspended and stamp==r.phone.elapsed,"messages pause with the story")
	touch(2,true)
	touch(2,false)
	advance(ceil(60*(Run.Thoughts.OPENING+r.counter_cut()+.53))-301)
	verify(r.action==Run.Action.FREE and r.x>Run.BAR_RETURN and r.x<Run.WAVE,"walking after counter cut")
	var at:=r.x
	mouse(true)
	advance(8)
	verify(r.x==at and r.motion.sight<.25,"immediate halt")
	keyboard(true)
	mouse(false)
	advance(61)
	verify(g.down and r.motion.sight>.99 and r.x==at,"mixed keys")
	g.interrupt()
	advance(180)
	verify(g.suspended and g.was_holding and not g.down and r.x==at,"suspend during hold")
	keyboard(false)
	verify(g.suspended,"stale up")
	touch(2,true)
	verify(not g.suspended and g.down,"recover original hold")
	advance(40)
	verify(r.x==at and r.motion.sight>.99,"keep cover")
	touch(2,false,true)
	advance(69)
	verify(g.suspended and g.was_holding and r.x==at and not g.down,"cancel freezes rather than lets go")
	touch(0,true)
	advance(5)
	touch(0,false)
	advance(69)
	verify(not g.suspended and r.x>at+60 and r.motion.look<.001,"intentional release resumes")
	# An orientation change between the DOM event and the next game
	# tick must give the correct instructions, even for a cancelled tap.
	# Preserve the original flat-road expectation. On the flight compare
	# against an uninterrupted release at the same point on the stair.
	for start in [2190.,2600.]:
		var minimum:=90.
		if start==2190.:
			var ref:=Run.new()
			ref.begin(start)
			ref.tick(DT,true)
			for i in 55:ref.tick(DT,false)
			minimum=ref.x-start-.01
			verify(minimum>65.,"descending at walking pace")
		r.begin(start)
		touch(2,true)
		touch(2,false,true)
		verify(g.suspended and not r.pressed and g.cards.resume_hold,"cancel before physics")
		touch(2,true)
		advance(1)
		touch(2,false)
		g.interrupt()
		verify(g.suspended and r.pressed and not g.cards.resume_hold,"release before physics")
		at=r.x
		touch(0,true)
		advance(60)
		verify(g.suspended and r.x==at,"stop behind prompt")
		touch(0,false)
		advance(55)
		verify(not g.suspended and r.x>at+minimum,"resume on release at "+str(start))
	keyboard(true,true)
	verify(not g.down,"no keyboard echo")

	# Stop too late. Keeping the original press for the whole intertitle
	# should not count as the new press and release needed for a retry.
	r.begin(7300)
	while r.mode==Run.Mode.WALK and r.x<7780: advance(1)
	touch(1,true)
	advance(488)
	verify(r.mode==Run.Mode.LOST and r.cause=="bench" and r.checkpoint==7300,"late death")
	touch(1,false)
	verify(r.mode==Run.Mode.LOST,"release from death")
	mouse(true)
	g.enter_portrait()
	touch(2,true)
	touch(2,false,true)
	mouse(false)
	verify(r.mode==Run.Mode.LOST and not g.down,"orientation cancels retry")
	mouse(true)
	mouse(false)
	verify(r.mode==Run.Mode.WALK and r.x==7300 and r.retries==1,"mouse retry")
	# Even a touch that begins and ends inside one physics frame must
	# activate a seat and release it again. It cannot skip the tutorial.
	r.begin(Run.SEAT-2)
	advance(30)
	verify(r.waiting() and r.x==Run.SEAT,"reached chair")
	touch(0,true)
	touch(0,false)
	advance(1)
	verify(r.action==Run.Action.SEAT,"subframe tap recognized")
	advance(30)
	verify(r.action==Run.Action.SEAT and r.left_seat<0,"tap can still be undone")
	advance(36)
	verify(r.x>Run.SEAT and r.action==Run.Action.FREE and r.speech=="","immediate departure")
	r.begin(Run.SEAT)
	touch(0,true)
	advance(180)
	touch(0,false)
	advance(30)
	touch(2,true)
	advance(25)
	verify(r.seat_weight()==1 and r.left_seat<0 and r.projection_time()>3.89,"resume with another finger")
	touch(2,false)
	advance(31)
	verify(r.left_seat>=0 and r.memory.watched>3.89,"deliberate exit after correction")
	r.begin(Run.STALL-112)
	touch(1,true)
	advance(99)
	var age:=r.age
	touch(1,false,true)
	advance(146)
	verify(r.age==age and g.suspended and g.was_holding,"no accidental early exit")
	touch(4,true)
	advance(175)
	touch(4,false)
	advance(96)
	verify(r.mode==Run.Mode.WALK and r.action==Run.Action.FREE and r.handoff and r.x>Run.STALL,"leave stall after resume")
	r.begin(Run.BATH-14)
	advance(21)
	keyboard(true)
	advance(162)
	g.interrupt()
	var bath:=r.bath_time
	keyboard(false)
	advance(180)
	verify(g.suspended and r.bath_time==bath and r.action==Run.Action.BATH,"bath is frozen")
	mouse(true)
	advance(234)
	verify(r.absent(),"wait until bed is empty")
	mouse(false)
	advance(138)
	verify(r.mode==Run.Mode.WALK and r.dress==Run.WEAR_ROBE and r.x>Run.BATH,"one release, no second judgement")
	r.begin(31660)
	r.memory.has_key=true
	advance(332)
	g.interrupt()
	at=r.x
	touch(1,true)
	advance(27)
	verify(g.suspended and r.x==at,"pause in chase")
	touch(1,false)
	advance(43)
	verify(not g.suspended and r.mode==Run.Mode.WALK and r.x>at,"chase recovery is not a turn")
	keyboard(true)
	advance(665)
	verify(r.mode==Run.Mode.LOST and r.cause=="hands","deliberate turn in chase")
	keyboard(false)
	verify(r.mode==Run.Mode.LOST,"late release cannot retry")
	keyboard(true)
	keyboard(false)
	verify(r.mode==Run.Mode.WALK and r.retries==1,"keyboard retry")
	advance(1710)
	verify(r.mode==Run.Mode.LIGHT and r.shoe_count==0 and r.no_hairpiece,"recovered and finished")
	touch(0,true)
	touch(0,false)
	verify(r.mode==Run.Mode.LIGHT,"no premature dismissal")
	advance(120)
	verify(r.mode==Run.Mode.LIGHT and r.phone.page=="","no phone beyond the door")
	advance(213+roundi(60*Run.EPILOGUE))
	touch(3,true)
	g.enter_portrait()
	touch(3,false)
	verify(not g.suspended and r.mode==Run.Mode.LIGHT and not g.down,"orientation cancels ending")
	touch(0,true)
	touch(0,false)
	verify(r.mode==Run.Mode.TITLE and r.returned,"return to the shoes on the threshold")
	touch(0,true)
	touch(0,false)
	verify(r.mode==Run.Mode.WALK and not r.returned and r.shoe_count==2 and r.retries==0,"another night starts fresh")
	r.begin(Run.CHASE-1)
	advance(1817)
	verify(r.mode==Run.Mode.DREAM and r.speech=="dream" and not r.no_bag,"wakes at the counter")
	g.interrupt()
	advance(90)
	verify(g.suspended and r.speech=="dream","pause during wake-up")
	touch(0,true)
	touch(0,false)
	advance(180)
	verify(not g.suspended and r.speech=="drink","friend finishes")
	touch(0,true)
	advance(455+roundi(60*Run.Thoughts.REPRISE))
	verify(r.mode==Run.Mode.WALK and r.action==Run.Action.BYE and r.wave_age<0,"no held input from dream")
	touch(0,false)
	advance(1)
	touch(0,true)
	advance(93)
	touch(0,false)
	advance(75)
	verify(r.x>Run.WAVE and r.action==Run.Action.FREE,"interactive second goodbye")
	g.sound.shutdown()
	print("input checks=",checks," failures=",faults)
	quit(int(faults>0))
