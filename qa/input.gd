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
	for n in count:
		if not g.suspended: r.tick(DT,g.down)

func _initialize(): call_deferred("test")
func test():
	root.add_child(g)
	g.set_physics_process(false)
	g.sound.muted=true
	touch(3,true)
	touch(3,false,true)
	verify(r.mode==Run.Mode.TITLE and not g.down,"cancelled start")
	touch(3,true)
	touch(1,true)
	touch(3,false)
	verify(g.down and r.mode==Run.Mode.TITLE,"two fingers")
	touch(1,false)
	verify(r.mode==Run.Mode.WALK and not g.down,"start on last release")
	advance(114)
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
	verify(r.x>at+60 and not g.down and r.motion.look<.001,"cancel while holding")
	g.interrupt()
	at=r.x
	touch(0,true)
	advance(60)
	verify(g.suspended and r.x==at,"stop behind prompt")
	touch(0,false)
	advance(55)
	verify(not g.suspended and r.x>at+90,"resume on release")
	keyboard(true,true)
	verify(not g.down,"no keyboard echo")

	# Stop too late. Keeping the original press for the whole intertitle
	# should not count as the new press and release needed for a retry.
	r.begin(7300)
	while r.mode==Run.Mode.WALK and r.x<7780: advance(1)
	touch(1,true)
	advance(138)
	verify(r.mode==Run.Mode.LOST and r.cause=="bench" and r.checkpoint==7300,"late death")
	touch(1,false)
	verify(r.mode==Run.Mode.LOST,"release from death")
	mouse(true)
	mouse(false)
	verify(r.mode==Run.Mode.WALK and r.x==7300 and r.retries==1,"mouse retry")
	r.begin(Run.CHOICE-5)
	advance(18)
	keyboard(true)
	advance(246)
	verify(r.mode==Run.Mode.MIRROR,"mirror")
	keyboard(false)
	verify(r.mode==Run.Mode.MIRROR,"late release doesn't skip")
	keyboard(true)
	keyboard(false)
	verify(r.mode==Run.Mode.TITLE,"return to title")
	r.begin(Run.END-20)
	advance(57)
	touch(0,true)
	touch(0,false)
	verify(r.mode==Run.Mode.DAWN,"no premature dismissal")
	advance(233)
	touch(0,true)
	touch(0,false)
	verify(r.mode==Run.Mode.TITLE,"return from dawn")
	print("input checks=",checks," failures=",faults)
	quit(int(faults>0))
