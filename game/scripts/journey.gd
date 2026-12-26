extends RefCounted
## All decisions are made on the fixed physics clock. Drawing, sound and
## subtitles consume this state. They cannot activate a trap.
const T=preload("res://scripts/terrain.gd")
const Gait=preload("res://scripts/gait.gd")
const Motion=preload("res://scripts/motion.gd")
# Observe the last attached pose on this physics tick, even on frames
# that will never be drawn. The actor is not needed to run the game.
signal shedding(item:StringName,source:RefCounted)
enum Mode {TITLE, WALK, HIT, LOST, LIGHT, DREAM, HANDS_CUTIN}
var loss:=preload("res://scripts/after/sequence.gd").new()
const Marks=preload("res://scripts/encounters/positions.gd")
const Slots=preload("res://scripts/encounters/lineup.gd")
const Action=Slots.Action
var slots:Slots
const Memory=preload("res://scripts/encounters/memory.gd")
const Thoughts=preload("res://scripts/thoughts.gd")
const Lobby=preload("res://scripts/encounters/lobby.gd")
const Glances=preload("res://scripts/encounters/glances.gd")
const Terminus=preload("res://scripts/encounters/terminus.gd")
var terminal:=Terminus.new()
var glances:=Glances.new(0.)
var lobby:=Lobby.new()
const Phone=preload("res://scripts/messages.gd")
var phone:=Phone.new()
var thoughts:=Thoughts.new()
var memory:=Memory.new()
const Footfalls=preload("res://scripts/encounters/footfalls.gd")
var echo:=Footfalls.new()
const Mirror=preload("res://scripts/encounters/mirror.gd")
var mirror:Mirror=Mirror.new(0.0)

func _init(replacements:Dictionary={}):
	slots=Slots.new(replacements)

const BAR_RETURN:=182.0
const WAVE:=354.0
var counter_fade:=0.0
const DOOR:=1740.0
const SILL:=1756.
const TO_HALL:=Vector2(80,-75)
const FROM_BAR:=Vector2(-10,-39)
const REVERSE:=1.32
const EXIT_END:=2.24
const TREE:=5920.0
const CALL:=2820.0
const TAXI:=3720.0
# Follow the path into the painted entrance before cutting to the basins.
const ENTRY_X:=11604.0
const ENTRY_PATH:=Vector2(96,-112)
const ENTRY_SHRINK:=.355
const ENTRY_START:=.12
const ENTRY_WALK:=1.52
const ENTRY_CUT:=1.88
const BASINS:=12422.0
const BENCH:=Marks.BENCH
const FIRST_FOOTSTEP:=Marks.FIRST_FOOTSTEP
const SPEED:=150.0
const STALL:=Marks.STALL
const STALL_OPEN:=Marks.STALL_OPEN
const STALL_END:=Marks.STALL_END
const SWITCH_SHOES:=Marks.SWITCH_SHOES
const STALL_SAFE:=Marks.STALL_SAFE
const SEAT:=Marks.SEAT
const DINNER_ENTRY:=17102.
const LIMIT:=Marks.LIMIT
const BATH:=Marks.BATH
const VANITY:=20471.0
const BOARD:=24620.0
const ABOARD:=25648.0
const ALIGHT:=27241.0
const RIDE_LENGTH:=8.45
const DOOR_CUT:=1.49
const HOME:=28110.0
const DARK:=31490.0
const CHASE:=32250.0
const PURSE_LOSS:=3.2
const HEEL_LOSS:=5.8
const OTHER_LOSS:=7.0
const WIG_LOSS:=10.35
const LAST_HAND:=15.1
const END_TIME:=22.2
const EPILOGUE:=12.60
const RETURN_TITLE:=EPILOGUE+5.2
const SAVES:=[0,2540,6000,7300,9530,BASINS,13830,15000,17600,18560,20070,21590,22700,25648,28110,31660]
const WEAR_PRIVATE:=0
const WEAR_SAILOR:=1
const WEAR_OFFICE:=2
const WEAR_ROBE:=3
class Beat:
	var kind:String
	var start:float
	var target:float
	var t:=-1.0
	var warn:=false
	var warning_age:=0.
	var resolved:=false
	var spent:=false
	var stop:=0.0
	var lead:=0.0
	func _init(k:String,a:float,b:float):
		kind=k
		start=a
		target=b

var x:=0.0
var mode:=Mode.TITLE
var returned:=false
var motion:=Motion.new()
var clock:=0.0
var alive_time:=0.0
var mode_time:=0.0
var checkpoint:=0.0
var retries:=0
var lessons:Dictionary={}
var cause:=""
var action:=Action.FREE
var age:=0.0
var out_time:=-1.0
var entry_x:=0.0
var triggered:={}
var pressed:=false
var require_up:=false
var dress:=0
var speed_px:=0.0
var heel_echo:=-1.
var last_step:=0
var cue_queue:=[]
var events:Array[Beat]=[]
var misses:=0
var speech:=""
var speech_time:=0.0
var speech_life:=0.0
var wave_age:=-1.0
var hawk_age:=-1.0
var hawk_response:=0
var hawk_leave:=0.0
var handoff:=false
var saw_face:=false
var recording:=-1.0
var shade_x:=0.0
var shade_opacity:=0.0
var shade_rest:=0.0
var double_step:=-1.0
var swing_age:=-1.0
var bough_age:=-1.
var shade_front:=0.0
var shade_recoil:=0.0
var gaze_side:=false
var glance_age:=-1.
var attention:=0.
const CROWD_EXTRA:=2.35
const CROWD_START:=7.71
var pulse:=0.0
var taxi_age:=-1.0
var train_time:=-1.0
var active_salon:=false
var bath_time:=0.0
var leaving_bath:=-1.0
# The screening keeps running during a reversible rise. Only a confirmed
# departure writes the release frame into the memory of this night.
var seat_release:=-1.
var seat_gap:=0.
var seat_lift:=0.
var film_length:=-1.0
var left_seat:=-1.0
var mirror_depart:=-1.0
var fallen_shoes:Array[Vector3]=[]
var chased:=false
var blocked_final:=false
var fallen_time:=-1.0
var shoe_count:=2
var no_hairpiece:=false
var no_bag:=false

func title():
	var after_light:=mode==Mode.LIGHT
	begin()
	mode=Mode.TITLE
	returned=after_light
	motion=Motion.new()

func begin(at:=0.0):
	loss.clear()
	returned=false
	counter_fade=0.
	phone=Phone.new()
	lobby=Lobby.new(at)
	glances=Glances.new(at)
	terminal=Terminus.new()
	thoughts=Thoughts.new()
	memory=Memory.new()
	echo=slots.footfalls.new()
	mirror=slots.mirror.new(at)
	x=at
	checkpoint=at
	mode=Mode.WALK
	clock=0
	mode_time=0
	alive_time=0
	action=Action.FREE
	triggered.clear()
	entry_x=at
	age=0
	out_time=-1
	cause=""
	retries=0
	lessons={}
	misses=0
	cue_queue.clear()
	speech=""
	speech_time=0
	speech_life=0
	pressed=false
	require_up=false
	wave_age=-1
	hawk_age=-1
	hawk_response=0
	hawk_leave=0
	handoff=at>STALL_END
	active_salon=at>VANITY
	saw_face=false
	recording=-1
	shade_opacity=0
	double_step=-1
	swing_age=-1
	bough_age=-1.
	shade_rest=0
	shade_front=0
	shade_recoil=0
	gaze_side=false
	glance_age=-1.
	attention=0.
	pulse=0
	bath_time=0
	leaving_bath=-1
	seat_release=-1.
	seat_gap=0.
	seat_lift=0.
	film_length=-1
	left_seat=-1
	mirror_depart=-1
	taxi_age=-1
	heel_echo=-1.
	train_time=-1
	chased=false
	fallen_shoes.clear()
	blocked_final=false
	fallen_time=-1
	shoe_count=2
	no_hairpiece=false
	no_bag=false
	events=[Beat.new("bench",BENCH-240-.65*SPEED,BENCH-240),Beat.new("gaze",10062,10410)]
	for b in events:
		if at>b.start:
			b.resolved=true
			b.spent=true
	dress=costume()
	last_step=floori(T.phase(footing()))
	motion=Motion.new()
	motion.reset(heels())
	if on_train():
		start_action(Action.RIDE,RIDE_LENGTH*inverse_lerp(ABOARD,ALIGHT,at))
		motion.reset_still()
	if at==0:
		start_action(Action.STOOL,-Thoughts.OPENING)
		motion.reset_still()
		say("leaving",1.78)

func retry():
	var at_rank:=cause=="cab"
	var count:=retries
	var earlier:=lessons
	if not cause.is_empty():earlier[cause]=true
	var old:=memory
	var prior:=thoughts
	var met:=gaze_side and checkpoint>=ABOARD
	var face:=saw_face and checkpoint>=21590
	begin(checkpoint)
	if at_rank:terminal.retry_at_rank(self)
	saw_face=face
	if face:recording=1.0
	memory.restore(old,checkpoint)
	thoughts.restore(prior,checkpoint)
	gaze_side=met
	no_bag=memory.stolen
	retries=count+1
	lessons=earlier

func beat(kind:String)->Beat:
	for b in events:
		if b.kind==kind: return b
	return null

func costume()->int:
	if x<TREE: return WEAR_PRIVATE
	if not handoff: return WEAR_SAILOR
	if not triggered.has(Action.BATH) and x<=BATH: return WEAR_OFFICE
	if action==Action.BATH and bath_time<.88: return WEAR_OFFICE
	if active_salon: return WEAR_PRIVATE
	return WEAR_ROBE

func heels()->bool:
	return (dress==WEAR_PRIVATE or dress==WEAR_OFFICE) and shoe_count>0

# Approach, start/end of original timing, return to open-path speed.
const SLOW_ZONES:=[
	Vector4(1490,1660,1740,1920), # keep the hand on the rotating bar door
	Vector4(7010,7440,7930,8340), # bench
	Vector4(8170,8410,10460,10800), # stairs and footsteps
	Vector4(10970,11180,13130,13460), # duck, turn and stall
	Vector4(21500,21800,22560,22900), # mirror
	Vector4(29400,29870,32250,32400), # walk home
]

static func coach_center(t:float)->float:
	var travel:=1.-smoothstep(.05,1.28,t) if t<DOOR_CUT else -smoothstep(1.63,3.,t)
	return 640.+travel*1461.

func on_train()->bool:
	return x>=ABOARD and x<=ALIGHT

# Screen time includes both edges of the passing carriage.
func ride_end()->float:
	return RIDE_LENGTH+(CROWD_EXTRA if glance_age>=0. else 0.)

func window_time()->float:
	if action==Action.BOARD:return age-DOOR_CUT
	var lead:=3.02-DOOR_CUT
	return lead+age+(ride_end() if action in [Action.DOZE,Action.ARRIVE] else 0.)

# The last line ends at age 3.18 (2.39 on the next night).
func counter_cut()->float:
	return 2.79 if thoughts.again else 3.58

func in_bar()->bool:
	return x<T.LANDING

func in_terminal()->bool:
	return action==Action.TERMINUS or (action==Action.ARRIVE and x>=HOME)

func footing()->float:
	if in_terminal():return HOME+terminal.d
	return T.footing(x)

func speed()->float:
	if lobby.active(x) and x<Lobby.PANEL:return 80.
	if x>=T.LANDING and x<T.BOTTOM+130:
		var descent:=smoothstep(T.FIRST-95,T.FIRST,x)*(1.-smoothstep(T.BOTTOM,T.BOTTOM+130,x))
		return lerpf(193.2,94.,descent)
	var base:=usual_speed()
	# Taper into anticipatory cues; keep entry timing and the return of the footsteps.
	var free:=1.
	for zone:Vector4 in SLOW_ZONES:
		if x>=zone.x and x<=zone.w:
			free=minf(free,1.-smoothstep(zone.x,zone.y,x)*(1.-smoothstep(zone.z,zone.w,x)))
	return base*(1.+free*(.25 if dress==WEAR_ROBE else (.18 if dress==WEAR_SAILOR else .15)))

func usual_speed()->float:
	if dress==WEAR_ROBE:return 132.0
	if dress==WEAR_SAILOR:
		var crossing:=smoothstep(T.UP-115,T.UP,x)*(1-smoothstep(T.DOWN+T.FLIGHT,T.DOWN+T.FLIGHT+112,x))
		return lerpf(SPEED,81.0,crossing)
	return 153.0 if x<1800 or x>30050 else 168.0

func cue(id:String,source:float,db:=0.0):
	cue_queue.append([id,source,db])

func say(id:String,seconds:=2.6):
	speech=id
	speech_time=0.0
	speech_life=seconds

func lose(why:String,back_to_bar:=false):
	if mode!=Mode.WALK: return
	mode=Mode.HANDS_CUTIN if why=="hands" else Mode.HIT
	loss.start(why,no_hairpiece,back_to_bar)
	cause=why
	mode_time=0
	speech=""
	phone.page=""
	# The cause stays audible even when the light goes out.
	match why:
		"bench":cue("cloth",x+54,1)
		"gaze":cue("exhale",x-79,-2)
		"late":cue("heavy",x+236,1)
		"early":cue("bang",STALL,-2)
		"row":cue("latch",x+162,-8)
		"room":cue("scrape",BATH+410,-3)
		"glass":cue("knock",x-174,0)

func showing_loss()->bool:
	return mode in [Mode.HIT,Mode.HANDS_CUTIN]

func skip_loss():
	if showing_loss() and loss.can_skip():
		loss.time=loss.finish
		finish_loss(false)

func finish_loss(hold:bool):
	loss.remember()
	if loss.wake:
		var next:=Thoughts.new()
		next.next_night(self)
		begin()
		thoughts=next
		mode=Mode.DREAM
		pressed=hold
		require_up=hold
	else:
		mode=Mode.LOST
		mode_time=0.

func aftershock()->float:
	return minf(1.28,mode_time) if mode==Mode.HIT else (1.28 if mode==Mode.LOST else .0)

func once(key:String)->bool:
	if triggered.has(key): return false
	triggered[key]=true
	return true

func start_action(kind:Action,first_tick:=0.0):
	action=kind
	entry_x=x
	age=first_tick
	out_time=-1
	if not ((kind==Action.BATH and speech=="water") or (kind==Action.BOARD and speech in ["eleven_clock","eleven_again"])):speech=""
	triggered[kind]=true
	if kind in [Action.SEAT,Action.BATH,Action.STALL,Action.CHASE]:phone.page=""

func depart():
	out_time=0
	speech=""

func finish():
	action=Action.FREE
	require_up=pressed
	out_time=-1
	age=0

func progress_in(start:float,duration:float)->float:
	return smoothstep(start,start+duration,age)

func shower_open()->float:
	if action!=Action.BATH:return 0
	var entering:=progress_in(.0,.32)*(1-progress_in(.50,.35))
	var leaving:=smoothstep(.01,.39,release_progress())*(1-smoothstep(.86,1.55,release_progress()))
	return maxf(entering,leaving)

func behind_glass()->bool:
	return action==Action.BATH and age>=.46 and release_progress()<.56

func entering_park_wc()->bool:
	return action==Action.ENTRY and x==ENTRY_X

func entry_dim()->float:
	if action==Action.BAR_EXIT:
		return smoothstep(REVERSE-.18,REVERSE-.01,age)*(1.-smoothstep(REVERSE+.01,REVERSE+.19,age))
	if action!=Action.ENTRY:return 0
	return smoothstep(1.48,ENTRY_CUT-.04,age)*(1-smoothstep(ENTRY_CUT+.055,2.29,age))

# 0 = street or corridor, 1 = inside. Only the two long holds
# retrace the path from the final planted stance on a safe exit.
func threshold()->float:
	if action==Action.BAR_EXIT:
		if in_bar():return clampf((age-.05)/1.12,0.,1.)
		return 1.-smoothstep(REVERSE+.08,EXIT_END-.06,age)
	if action==Action.ENTRY:return clampf((age-ENTRY_START)/ENTRY_WALK,0,1)
	var shower:=action==Action.BATH
	var enter:=clampf((age-.035)/(.92 if shower else .96),0,1)
	var leave:=clampf((release_progress()-(.15 if shower else .11))/(1.37 if shower else 1.09),0,1)
	return enter*(1-leave)

func outside()->float:
	return STALL+32 if action==Action.STALL and out_time>=0 else entry_x

func recess()->Vector2:
	if action==Action.BAR_EXIT:return TO_HALL if in_bar() else FROM_BAR
	if action==Action.ENTRY:return ENTRY_PATH
	if action==Action.STALL:return Vector2(STALL-outside(),-43)
	return Vector2(BATH-138-outside(),-94)

func shower_cycle()->float:
	return fposmod(snappedf(bath_time,.0000001)+.00000001,Marks.BED_REPEAT)

func absent()->bool:
	# Only a visibly vacant bed is safe, never the TV's blackout.
	return shower_cycle()>=Marks.BED_EMPTY and shower_cycle()<Marks.BED_RETURN

func release_progress()->float:
	# Failures keep the logical clock frozen but the room reacts. The
	# seized moment remains visible beneath the retry overlay.
	if cause in ["early","room"]:
		return minf(1.13,mode_time*2.32) if mode==Mode.HIT else 1.13
	return out_time

func lunge()->float:
	if mode==Mode.LOST:return 1.0
	return smoothstep(.035,.46,mode_time) if mode==Mode.HIT else .0

func projection_time()->float:
	if film_length>=0: return film_length
	if action!=Action.SEAT:return -.1
	# Do not show a newly winnable key after a release on the door, or
	# black out a valid last-frame catch. Re-press rejoins the live reel.
	if seat_release>=0.:
		return minf(age,(Marks.KEY_FRAME if seat_release<Marks.KEY_FRAME-.0000001 else LIMIT)-.00001)
	return age

func half_rise()->float:
	return smoothstep(.025,Marks.RESEAT,seat_lift)

func bed_clock()->float:
	# The last movement of the sheets completes, even on a quick exit.
	return fposmod(snappedf(bath_time+maxf(0,leaving_bath),.0000001)+.00000001,Marks.BED_REPEAT)

func bed_empty()->bool:
	# Once out, the guest returns in the picture above the pillows.
	# The bed itself is never occupied on a successful exit.
	return leaving_bath>=0 or (action==Action.BATH and absent())

func stall_x()->float:
	# The visitor pauses, then both trouser cuffs cross the changing shoes.
	if action!=Action.STALL: return STALL+554-1.03*clampf(x-STALL_OPEN+172,0,435)
	var near_end:=STALL+109
	if age<1.43:
		return lerpf(STALL+554-1.03*clampf(entry_x-STALL_OPEN+172,0,435),near_end,smoothstep(0,1.43,age))
	if age<SWITCH_SHOES:
		return lerpf(near_end,STALL,smoothstep(2.01,SWITCH_SHOES,age))
	var u:=age-SWITCH_SHOES
	return STALL-208.0*(u-.195*(1-exp(-u/.195)))

# Even a brief tap has a recovery beat. The looks land together as
# she lifts off the cushion, regardless of how far she sat down.
func audience_stare()->float:
	if left_seat<0 or x>18020:return 0.
	var depth:=smoothstep(.14,1.08,film_length)
	return smoothstep(.04+.25*depth,.21+.29*depth,left_seat)

func seat_weight()->float:
	if action==Action.STOOL: return 1.0-progress_in(.87,1.17)
	if action!=Action.SEAT: return 0.0
	var sat:=progress_in(.14,.94)
	if out_time>=0:
		sat=smoothstep(.14,1.08,maxf(0,age-out_time))
		sat*=1-smoothstep(.02,.24+.72*sat,out_time)
	return sat*(1.-.10*half_rise())

func seat_slide()->float:
	if action!=Action.SEAT:return 0.0
	return (SEAT-entry_x)*smoothstep(0,.91,age)*seat_weight()

func mirror_black()->float:
	if action!=Action.VANITY: return 0
	return progress_in(1.73,.21)*(1-progress_in(2.3,.47))

# The player and the actual moving leaf share the same hinge.
func bar_open()->float:
	if action==Action.BAR_EXIT:
		if not in_bar():return 1.-smoothstep(REVERSE+.24,EXIT_END,age)
		return smoothstep(Glances.KNOCK,DOOR+84,x+age*153.)
	return smoothstep(Glances.KNOCK,DOOR+84,x) if in_bar() else 0.

func knob()->Vector2:
	return Vector2(1781+130*bar_open(),383)

# The hand and the bag share the handle position in world space.
func handle()->Vector2:
	var t:=age if action==Action.VANITY else 0.0
	var pull:=smoothstep(1.29,1.96,t)
	return Vector2(VANITY+102-18*pull,346-18*pull)

func chase_clock()->float:
	return age if action==Action.CHASE else -1.0

func running()->float:
	var u:=chase_clock()
	return smoothstep(.1,1.33,u)*(1.0-smoothstep(15.3,18.7,u))

func stumble()->float:
	return exp(-pow((chase_clock()-HEEL_LOSS-.33)/.225,2))+.44*exp(-pow((chase_clock()-OTHER_LOSS-.24)/.21,2))

func tick(dt:float,hold:bool):
	clock+=dt
	mode_time+=dt
	cue_queue.clear()
	var edge:=hold and not pressed
	pressed=hold
	if not pressed: require_up=false
	if mode==Mode.TITLE:
		motion.tick(dt,false,0,true,0,true)
		return
	if mode==Mode.LOST:
		loss.time+=dt
		return
	if showing_loss():
		loss.tick(self,dt)
		if cause=="cab" and loss.time<loss.CAB_CUT:
			motion.tick(dt,false,T.phase(footing())*PI,heels(),0.,true)
		if mode_time>=.32 and once("impact"):
			match cause:
				"bench":cue("key",x+45,-5)
				"late":cue("latch",STALL,-4)
				"early":cue("cloth",x,-3)
				"row":cue("chair",x-64,1)
				"room":cue("close",x+142,-1)
				"glass":cue("bell",x-137,-4)
		if cause=="row":
			if mode_time>=.43 and once("row_up"):cue("chair_up",x+375,-1)
			if mode_time>=.57 and once("row_left"):cue("heavy",x-303,0)
			if mode_time>=.71 and once("row_close"):cue("cloth",x+42,0)
			if mode_time>=.84 and once("row_air"):cue("exhale",x,-3)
		if loss.time+.000001>=loss.finish:finish_loss(hold)
		return
	if mode not in [Mode.WALK,Mode.DREAM,Mode.LIGHT]:return
	phone.tick(self,dt)
	if mode==Mode.LIGHT:
		return
	if speech!="":
		speech_time+=dt
		if speech_time>=speech_life: speech=""
	if mode==Mode.DREAM:
		# Stay on the opening stool. No input during the dream can carry
		# over to the next goodbye, including a finger held through black.
		motion.tick(dt,false,0,true,0,true)
		if mode_time>=.65 and once("dream"):say("dream",3.48)
		if mode_time>=1.06 and once("startle"):cue("exhale",x,-6)
		if mode_time>=1.38 and once("sit_up"):cue("cloth",x,-5)
		if mode_time>=4.25 and once("drink"):say("drink",1.14)
		if mode_time>=5.42 and once("hour"):say("hour",.98)
		if mode_time>=6.42:
			mode=Mode.WALK
			mode_time=0.
			alive_time=clock
			require_up=hold
			age=-Thoughts.REPRISE
			say("eleven",1.68)
		return
	counter_fade=maxf(0.,counter_fade-dt)
	alive_time+=dt
	var use:=hold and not require_up
	var pushed:=edge and not require_up
	if action==Action.FREE and not glances.unlatched:
		glances.latch(self,pushed)
		if require_up:
			use=false
			pushed=false
	if not thoughts.rest(self,pushed):age+=dt
	if out_time>=0: out_time+=dt
	if wave_age>=0:
		wave_age+=dt
		if wave_age>=.36 and once("toast"):cue("cloth",-90,-7)
	if taxi_age>=0: taxi_age+=dt
	if train_time>=0: train_time+=dt
	if mirror_depart>=0: mirror_depart+=dt
	if leaving_bath>=0: leaving_bath+=dt
	if left_seat>=0: left_seat+=dt
	pulse=move_toward(pulse,0,dt)
	if action==Action.FREE:
		if lobby.active(x):lobby.tick(self,dt,use,pushed)
		if pushed:slots.try_enter(self,dt)
		if x>=31810 and x<CHASE and use and motion.look>=.77:
			lose("hands")
			return
	if action==Action.CHASE: chase(dt,use,pushed)
	else:
		var still:=action!=Action.FREE or waiting() or mirror.waiting() or lobby.locked() or glances.blocking()
		if action==Action.RIDE:
			# A one-tick tap is enough. The first glance buys a silent beat
			# after the unread message. Further input cannot extend it.
			if use and (glance_age>=0. or age<=CROWD_START):
				if glance_age<0.:glance_age=0.
				attention=minf(1.,attention+dt*.48+(.19 if pushed else 0.))
			if glance_age>=0.:glance_age+=dt
		var turn:=use and action in [Action.FREE,Action.BYE,Action.RIDE]
		if action==Action.TERMINUS:
			still=terminal.locked()
			turn=use and not terminal.chosen and not terminal.offered() and (terminal.friend<0. or terminal.sent>=.83)
		if action==Action.FREE and x<BOARD and glances.clock>=0. and glances.clock<1.97:
			still=true
		if waiting() or lobby.locked(): turn=false
		if action==Action.BYE and out_time>=0: turn=wave_age<.79
		dress=costume()
		var duck:=smoothstep(11161,11327,x)*(1-smoothstep(11418,11574,x))
		motion.tick(dt,turn,T.phase(footing())*PI,heels(),duck*.87,still)
		if action==Action.FREE:
			if not still:
				var before:=x
				x+=speed()*motion.walk_speed*dt
				arrival(before)
		elif action==Action.TERMINUS:terminal.walk(self,dt,use,pushed)
		else: special(dt,use)
	dress=costume()
	var phase:=floori(T.phase(footing()))
	if heel_echo>=0:
		heel_echo-=dt
		if heel_echo<0:cue("heel_tail",x-125,-14)
	if mode==Mode.WALK and not on_train() and action!=Action.CHASE and phase!=last_step and abs(phase-last_step)<=1:
		step()
	last_step=phase
	if mode!=Mode.WALK:return
	for save in SAVES:
		if x<save: break
		if action not in [Action.STALL,Action.BATH,Action.BOARD,Action.ARRIVE,Action.TERMINUS]: checkpoint=maxf(checkpoint,save)
	street(dt)
	if x<4050:memory.record(self)
	if x>5900 and x<12100: park(dt)
	for slot in slots.holds.values(): slot.missed(self)
	if recording>=0:recording+=dt
	if x>20660 and x<21590 and use and Glances.turning(self) and not saw_face:
		saw_face=true
		recording=0
		cue("key",20923,-5)
		# Complete the two halves of the memory before answering the sign.
		if not thoughts.again and triggered.has("back") and once("pretty"):
			thoughts.react(self,"pretty",2.53,21168.)
		thoughts.react(self,"angle",1.78,21895.)
	if x>21280 and x<23000:mirror.advance(self,dt,use)
	if x>Footfalls.START and x<DARK:echo.advance(self,dt,use)
	if x>=Thoughts.PLATFORM and x<24000 and not gaze_side and use and sees_commuter() and motion.sight>.8:
		gaze_side=true
		cue("heavy",commuter_x(),-7)
	if mode==Mode.WALK:
		thoughts.tick(self,dt,use)
		glances.tick(self,dt,use,pushed)
		if x>=HOME:terminal.update_screen(self,dt)
	if x>=23400 and x<BOARD and train_time<0:
		train_time=0
		cue("pass",x+520,-4)

# Car, headlights and the draft hitting the actor share one moving mark.
func taxi_x()->float:
	return 5450.-752.*taxi_age

func commuter_x()->float:
	# Same cadence at a different depth. At the blue seats we pass him.
	return 22738.+(x-22560.)*.422

func express_edge()->float:
	# The front of the train is in world space. Looking around must
	# not change when it cuts off a line of sight.
	return 24020.-861.*train_time

func sees_commuter()->bool:
	var man:=commuter_x()
	return mirror.passed and man<x-92 and (train_time<0 or express_edge()>man+25)

func step():
	if x>=T.LANDING and x<=T.BOTTOM:
		heel_echo=.105
		cue("heel",x,-1)
	elif dress==WEAR_ROBE: cue("loafer",x,-8)
	elif heels(): cue("heel",x,-1)
	else:cue("loafer",x,-1)

func waiting()->bool:
	if action!=Action.FREE: return false
	for slot in slots.holds.values():
		if slot.waiting(self):return true
	return false

func cross_at(a:float,b:float)->bool:
	return a<b and x>=b

func arrival(old:float):
	glances.arrive(self,old)
	thoughts.walk(self,old)
	if lobby.active(x):lobby.arrive(self,old)
	if x>21280 and x<22600:mirror.step(self,old)
	for slot in slots.holds.values(): slot.approach(self,old)
	# Automatic beats and stop points are clamped to exact world coordinates.
	if cross_at(old,WAVE):
		x=WAVE
		start_action(Action.BYE)
		say("cute",2.12)
	elif cross_at(old,DOOR-42): cue("bell",DOOR)
	elif cross_at(old,SILL):
		x=SILL
		start_action(Action.BAR_EXIT)
		cue("creak",DOOR,-6)
	elif cross_at(old,TAXI):
		taxi_age=0
		cue("taxi",x+200,-4)
	elif cross_at(old,11450): cue("buzz",x+233)
	elif cross_at(old,ENTRY_X):
		x=ENTRY_X
		start_action(Action.ENTRY)
	elif cross_at(old,VANITY):
		x=VANITY
		start_action(Action.VANITY)
		say("bag",2.47)
	elif cross_at(old,21120):cue("key",20923,-8)
	elif cross_at(old,22482) and mirror.passed:
		cue("bell",22560,-6)
	elif cross_at(old,19938):
		cue("creak",20000,-5)
	elif cross_at(old,DINNER_ENTRY) and left_seat>=0:
		x=DINNER_ENTRY
		start_action(Action.DINNER)
		cue("close",x+130,-8)
	elif cross_at(old,BOARD):
		x=BOARD
		start_action(Action.BOARD)
		cue("pass",x+650)
	elif cross_at(old,CHASE):
		x=CHASE
		start_action(Action.CHASE)
		blocked_final=pressed and not triggered.has("tempted")
		cue("cloth",x-320,-4)

func steps_inside(dt:float):
	# The floor sounds change after the silent swap behind the visitor.
	var bath:=action==Action.BATH
	var leaving:=out_time>=0
	var duration:=(1.37 if bath else 1.09) if leaving else (.92 if bath else .96)
	var phase:=(out_time if leaving else age)-((.15 if bath else .11) if leaving else .035)
	if action==Action.ENTRY:
		duration=ENTRY_WALK
		phase=age-ENTRY_START
	if phase<0 or phase>duration+dt:return
	var dist:=recess().length()
	var strikes:=[.5,1.]
	if dist>135:strikes=[.25,.5,.75,1.]
	elif dist>64:strikes=[.30,.70,1.]
	for t in strikes:
		if phase+.0000001>=duration*t and phase-dt+.0000001<duration*t:
			if action==Action.ENTRY:cue("loafer",x+ENTRY_PATH.x*t,-4-5*t)
			elif bath:cue("softstep" if leaving else "heel",x-86,-11 if leaving else -8)
			else:cue("heel" if leaving else "loafer",STALL,-7)

func dinner_duration()->float:
	return Thoughts.GREETING+(6.99 if thoughts.again else 8.87)

func special(dt:float,use:bool):
	if action in [Action.STALL,Action.BATH,Action.ENTRY]:steps_inside(dt)
	if slots.holds.has(action):
		slots.holds[action].advance(self,dt,use)
		return
	match action:
		Action.BAR_EXIT:
			for foot in [.39,.83,1.17,1.79,2.11]:
				if age-dt<foot and age>=foot:cue("heel",x,-4)
			if age>=REVERSE and in_bar():
				x=T.LANDING
				last_step=floori(T.phase(footing()))
				motion.brake_phase=T.phase(footing())
			if age>=EXIT_END-.04 and once("shut"):cue("close",x-95,-3)
			if age>=EXIT_END:finish()
		Action.ENTRY:
			if age>=1.49 and once("tube"):cue("buzz",x+ENTRY_PATH.x,-5)
			if age>=ENTRY_CUT and x==ENTRY_X:
				x=BASINS
				say("wide",1.85)
				last_step=floori(T.phase(footing()))
			if age>=2.31:finish()
		Action.STOOL:
			thoughts.counter(self)
			if not thoughts.again and mode_time>=.38 and once("ice"):cue("ice",x+316)
			if age>=counter_cut()-.28 and once("stool"):cue("creak",x,-7)
			if age>=counter_cut():
				# Cut on black to a real stride, clear of the stool.
				x=BAR_RETURN
				last_step=floori(T.phase(footing()))
				motion.reset(heels())
				counter_fade=.36
				finish()
		Action.BYE:
			if use and motion.look>=.89 and wave_age<0:
				wave_age=0
				say("today",1.05)
				cue("cloth",x)
			if wave_age>=0 and not use and out_time<0: out_time=0
			if out_time>=.28 and wave_age>=1.05:
				finish()
		Action.DINNER:
			# Skip the last stretch of aisle under the opaque dinner still.
			if age>=.42 and once("long_time"):
				x=Lobby.START
				last_step=floori(T.phase(footing()))
				cue("ice",x+240,-9)
				say("long_time",1.26)
			var meal:=age-Thoughts.GREETING
			if meal>=0. and once("really"):say("really",1.27)
			if meal>=1.37 and once("glad"):say("glad",1.91)
			if speech=="expecting" and speech_time<1.72 and thoughts.hidden:
				age=Thoughts.PHONE_OFF
				return
			if thoughts.again:
				if meal>=3.39 and once("thanks"):say("thanks",1.76)
				if meal>=5.23 and once("always_say"):say("always_say",1.74)
			else:
				if meal>=3.39 and once("praise"):say("praise",1.85)
				if meal>=5.31 and once("treat"):say("treat",1.50)
				if meal>=6.89 and once("sometimes"):say("sometimes",1.96)
			if age>=dinner_duration():finish()
		Action.VANITY:
			if age>=1.74 and once("bulb"): cue("buzz",x,-1)
			if age>=2.11: active_salon=true
			if age>=2.79 and once("back"):
				cue("key",x)
				say("pose" if thoughts.again else "hundred",2.49)
			if age>=4.11:
				mirror_depart=0
				finish()
		Action.RIDE:
			# Distance is the timetable for subtitles and rail ambience.
			# Holding watches the window, never stops the train.
			var before:=x
			var stamp:=age
			if age>CROWD_START:
				stamp=lerpf(CROWD_START,RIDE_LENGTH,inverse_lerp(CROWD_START,ride_end(),age))
			x=lerpf(ABOARD,ALIGHT,minf(1.,stamp/RIDE_LENGTH))
			thoughts.walk(self,before)
			if age>=ride_end():
				start_action(Action.DOZE)
				if glance_age>=0.:thoughts.passenger_line(self)
		Action.DOZE:terminal.sleep_in(self)
		Action.BOARD,Action.ARRIVE:
			var boarding:=action==Action.BOARD
			if boarding:
				if age>=.16 and speech=="" and once("train_line"):say("train",1.84)
				if age>=2.36 and once("beard"):say("line" if thoughts.again else "beard",1.87)
			elif age>=1.88 and once("leaving_train"):cue("pass",x-415,-7)
			if age>=DOOR_CUT and once("doors_in" if boarding else "doors_out"):
				x=ABOARD if boarding else HOME
				last_step=floori(T.phase(footing()))
				cue("scrape",x+165,-4)
			if age>=3.02:
				if boarding:
					# Keep the line that began under the passing doors.
					action=Action.RIDE
					age=0.
				else:
					start_action(Action.TERMINUS)
					require_up=pressed

func chase(dt:float,use:bool,edge:bool):
	# A touch can be taken back until she actually sees the hands.
	# On a phone even a press and release between frames arrives as one tick.
	if not use:blocked_final=false
	if age<.72 and edge and not triggered.has("tempted"):blocked_final=true
	chased=use and not blocked_final and (age>=.72 or triggered.has("tempted")) and age<LAST_HAND-.0000001
	motion.tick(dt,chased,T.phase(x)*PI,heels(),0,age>17.81,true)
	if chased and motion.look>=.77:
		lose("hands")
		return
	if age>=12.2 and once("lungs"):cue("exhale",x,-3)
	if age<13 and pulse<=0:
		cue("pulse",x-260,-5)
		pulse=.65
	var sprint:=running()
	speed_px=lerpf(132.0,303.0+17.0*sin(age*1.79),sprint)-82*stumble()
	x+=speed_px*motion.walk_speed*dt
	if age>=PURSE_LOSS and not no_bag:
		shedding.emit(&"bag",self)
		cue("cloth",x-117)
		no_bag=true
	if age>=WIG_LOSS and not no_hairpiece:
		shedding.emit(&"wig",self)
		cue("cloth",x-170,1)
		no_hairpiece=true
	if shoe_count>1 and age>=HEEL_LOSS-.000001: slip_shoe(1)
	if shoe_count>0 and age>=OTHER_LOSS-.000001: slip_shoe(0)
	var planted:=floori(T.phase(x))
	if planted!=last_step:
		if shoe_count==0 or (shoe_count==1 and planted%2==1):cue("softstep",x,-2.7)
		else:step()
	if not memory.has_key and age>=18.25 and once("try_lock"):cue("latch",x+156,-3)
	if memory.has_key:
		if age>=18.91 and once("insert"):cue("key",x+109,1)
		if age>=19.59 and once("unlock"):cue("latch",x+93,-1)
	else:
		if age>=18.87 and once("resist"):cue("latch",x+96,-1)
		if age>=19.31 and once("pound"):cue("knock",x+58,0)
		if age>=19.63 and once("pound2"):cue("knock",x+54,-1)
		if age>=19.73 and once("rush"):cue("heavy",x-330,-1)
		if age>=20.08:
			lose("hands",true)
			return
	if memory.has_key and age>=19.95 and once("open_door"):cue("creak",x+96,-4)
	if age>=END_TIME:
		mode=Mode.LIGHT
		mode_time=0
		speech=""

func slip_shoe(which:int):
	# Use this tick's toe path even if a browser skipped the moment of
	# release. The dropped shoe travels in world coordinates from now on.
	var limb:=Gait.Leg.new()
	Gait.sprint(limb,fposmod(T.phase(x)+which,2.0),1.0,1.0)
	var origin:=(limb.foot_origin+Vector2(34.5,-20).rotated(limb.foot_angle))*T.SIZE
	fallen_shoes.append(Vector3(x+origin.x,T.FLOOR+origin.y,limb.foot_angle))
	shoe_count-=1
	cue("heel",x+origin.x,2)

func caller()->float:
	# One step off the kerb, a second unfinished step, then back.
	var h:=minf(hawk_age,hawk_leave) if hawk_response else hawk_age
	var late:=hawk_age-hawk_leave if hawk_response else .0
	return 2687+53*smoothstep(.0,.69,h)+76*smoothstep(.76,1.46,h)+39*smoothstep(1.49,2.07,h)-28*smoothstep(.14,.58,late)

func street(dt:float):
	if x>=CALL and x<5000:
		if hawk_age<0:
			hawk_age=0
			say("hello",2.4)
			cue("heavy",x-133,-7)
		hawk_age+=dt
		if hawk_response==0:
			if pressed and motion.look>.9 and hawk_age<=4.83:
				hawk_response=1
				hawk_leave=hawk_age
				say("what",1.9)
				cue("cloth",caller(),-4)
			elif hawk_age>4.83:
				hawk_response=2
				hawk_leave=hawk_age
				say("oh",1.6)
	if hawk_response==1 and hawk_age-hawk_leave>.44 and once("scuff"):
		cue("heavy",caller(),-6)
	if x>5370 and x<5770 and once("wind"):cue("cloth",x+240,-6)

func park(dt:float):
	for b in events:
		if b.spent: continue
		slots.park[b.kind].advance(self,b,dt)
		if mode!=Mode.WALK:return
	if double_step>=0:double_step+=dt
	if swing_age>=0:swing_age+=dt
	if bough_age>=0:bough_age+=dt
	elif x>=11348 and x<11360:bough_age=0.
	# A seat appears to be occupied for one swing, just as the man
	# takes his weight off the path. Not linked to another decision.
	if beat("gaze").resolved and x>10125 and once("chain"):
		swing_age=0
		cue("chain",10534,-2)
	if x>FIRST_FOOTSTEP and x<10052 and once("feet"):
		double_step=0
		say("coming" if thoughts.again else "follower",2.62)
		cue("heavy",x-312,-2)
	# A player who reacts to the anomalous step on the last tread should
	# already meet the man's eyes, even before he steps off the bridge.
	if x>FIRST_FOOTSTEP and x<10062 and motion.press_time>=.35:
		var seen:=beat("gaze")
		seen.start=minf(seen.start,x)
