extends RefCounted
## All decisions are made on the fixed physics clock. Drawing, sound and
## subtitles consume this state. They cannot activate a trap.
const T=preload("res://scripts/terrain.gd")
const Gait=preload("res://scripts/gait.gd")
const Motion=preload("res://scripts/motion.gd")
enum Mode {TITLE, WALK, HIT, LOST, LIGHT}
enum Action {FREE, STOOL, BYE, STALL, SEAT, BATH, VANITY, BOARD, ARRIVE, CHASE}
const WAVE:=354.0
const DOOR:=1740.0
const TREE:=5920.0
const BENCH:=8032.0
const FIRST_FOOTSTEP:=9630.0
const SPEED:=150.0
const STALL:=13060.0
const STALL_OPEN:=STALL-208
const STALL_END:=STALL+34
const SWITCH_SHOES:=2.73
const STALL_SAFE:=3.84
const SEAT:=15516.0
const LIMIT:=17.6
const BATH:=19072.0
const VANITY:=20471.0
const BOARD:=24620.0
const ABOARD:=25648.0
const ALIGHT:=27241.0
const HOME:=28110.0
const DARK:=31490.0
const CHASE:=32250.0
const PURSE_LOSS:=3.2
const HEEL_LOSS:=5.8
const OTHER_LOSS:=7.0
const WIG_LOSS:=10.35
const LAST_HAND:=15.1
const END_TIME:=22.2
const SAVES:=[0,2120,6000,7300,9530,12355,13830,15000,17600,18560,20070,22700,25648,28110,31660]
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
	var resolved:=false
	var spent:=false
	var stop:=0.0
	func _init(k:String,a:float,b:float):
		kind=k
		start=a
		target=b

var x:=0.0
var mode:=Mode.TITLE
var motion:=Motion.new()
var clock:=0.0
var alive_time:=0.0
var mode_time:=0.0
var checkpoint:=0.0
var retries:=0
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
var shade_front:=0.0
var shade_recoil:=0.0
var gaze_side:=false
var pulse:=0.0
var taxi_age:=-1.0
var train_time:=-1.0
var coach_time:=-1.0
var active_salon:=false
var bath_time:=0.0
var leaving_bath:=-1.0
var film_length:=-1.0
var left_seat:=-1.0
var mirror_depart:=-1.0
var fallen_shoes:Array[Vector3]=[]
var chased:=false
var chase_press:=0.0
var blocked_final:=false
var fallen_time:=-1.0
var shoe_count:=2
var no_hairpiece:=false
var no_bag:=false

func title():
	begin()
	mode=Mode.TITLE
	motion=Motion.new()

func begin(at:=0.0):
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
	shade_rest=0
	shade_front=0
	shade_recoil=0
	gaze_side=false
	pulse=0
	bath_time=0
	leaving_bath=-1
	film_length=-1
	left_seat=-1
	mirror_depart=-1
	taxi_age=-1
	train_time=-1
	coach_time=-1
	chased=false
	fallen_shoes.clear()
	chase_press=0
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
	last_step=floori(T.phase(x))
	motion=Motion.new()
	motion.reset(heels())
	if at==0:
		start_action(Action.STOOL)
		motion.reset_still()
		say("leaving",1.95)

func retry():
	var count:=retries
	begin(checkpoint)
	retries=count+1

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

func speed()->float:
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

func lose(why:String):
	if mode!=Mode.WALK: return
	mode=Mode.HIT
	cause=why
	mode_time=0
	speech=""
	cue("sting",x,-2)

func once(key:String)->bool:
	if triggered.has(key): return false
	triggered[key]=true
	return true

func start_action(kind:Action,first_tick:=0.0):
	action=kind
	entry_x=x
	age=first_tick
	out_time=-1
	speech=""
	triggered[kind]=true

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

# Both long holds use one path into depth. 0 = corridor, 1 = inside.
# A safe exit starts at the last planted posture in the room.
func threshold()->float:
	var shower:=action==Action.BATH
	var enter:=clampf((age-.035)/(.92 if shower else .96),0,1)
	var leave:=clampf((release_progress()-(.15 if shower else .11))/(1.37 if shower else 1.09),0,1)
	return enter*(1-leave)

func outside()->float:
	return STALL+32 if action==Action.STALL and out_time>=0 else entry_x

func recess()->Vector2:
	if action==Action.STALL:return Vector2(STALL-outside(),-43)
	return Vector2(BATH-138-outside(),-94)

func shower_cycle()->float:
	return fposmod(snappedf(bath_time,.0000001)+.00000001,7.8)

func absent()->bool:
	# Only a visibly vacant bed is safe, never the TV's blackout.
	return shower_cycle()>=4.35 and shower_cycle()<7.18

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
	return age if action==Action.SEAT else -.1

func bed_clock()->float:
	# Once the release is accepted the bed continues its own cycle.
	return fposmod(snappedf(bath_time+maxf(0,leaving_bath),.0000001)+.00000001,7.8)

func bed_empty()->bool:
	if leaving_bath<0:return action==Action.BATH and absent()
	return bed_clock()>=4.35 and bed_clock()<7.18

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

func seat_weight()->float:
	if action==Action.STOOL: return 1.0-progress_in(.87,1.17)
	if action!=Action.SEAT: return 0.0
	var sat:=progress_in(.14,.94)
	if out_time>=0:
		sat=smoothstep(.14,1.08,maxf(0,age-out_time))
		sat*=1-smoothstep(.02,.24+.72*sat,out_time)
	return sat

func seat_slide()->float:
	if action!=Action.SEAT:return 0.0
	return (SEAT-entry_x)*smoothstep(0,.91,age)*seat_weight()

func mirror_black()->float:
	if action!=Action.VANITY: return 0
	return progress_in(1.73,.21)*(1-progress_in(2.3,.47))

# The player and the actual moving leaf share the same hinge.
func bar_open()->float:
	return smoothstep(DOOR-63,DOOR+84,x)*(1-smoothstep(DOOR+154,DOOR+370,x))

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
	if mode==Mode.HIT:
		if mode_time>=1.28:
			mode=Mode.LOST
			mode_time=0
		return
	if mode!=Mode.WALK: return
	alive_time+=dt
	if speech!="":
		speech_time+=dt
		if speech_time>=speech_life: speech=""
	age+=dt
	if out_time>=0: out_time+=dt
	if wave_age>=0: wave_age+=dt
	if taxi_age>=0: taxi_age+=dt
	if train_time>=0: train_time+=dt
	if mirror_depart>=0: mirror_depart+=dt
	if leaving_bath>=0: leaving_bath+=dt
	if left_seat>=0: left_seat+=dt
	if coach_time>=0: coach_time+=dt
	pulse=move_toward(pulse,0,dt)
	var use:=hold and not require_up
	var pushed:=edge and not require_up
	if action==Action.FREE:
		if x>=STALL_OPEN and x<=STALL_END and not triggered.has(Action.STALL) and pushed:
			start_action(Action.STALL,dt)
			cue("creak",STALL)
		elif x>=SEAT-80 and x<=SEAT and pushed and not triggered.has(Action.SEAT):
			start_action(Action.SEAT,dt)
		elif x>=BATH-50 and x<=BATH and pushed and not triggered.has(Action.BATH):
			start_action(Action.BATH,dt)
	if action==Action.CHASE: chase(dt,use,pushed)
	else:
		var still:=action!=Action.FREE or waiting()
		var turn:=use and (action==Action.FREE or action==Action.BYE)
		if waiting(): turn=false
		if action==Action.BYE and out_time>=0: turn=wave_age<.79
		dress=costume()
		var duck:=smoothstep(11161,11327,x)*(1-smoothstep(11418,11574,x))
		motion.tick(dt,turn,T.phase(x)*PI,heels(),duck*.87,still)
		if action==Action.FREE:
			if not still:
				var before:=x
				x+=speed()*motion.walk_speed*dt
				arrival(before)
		else: special(dt,use)
	dress=costume()
	var phase:=floori(T.phase(x))
	if action!=Action.CHASE and phase!=last_step and abs(phase-last_step)<=1:
		step()
	last_step=phase
	if mode!=Mode.WALK:return
	for save in SAVES:
		if x<save: break
		if action not in [Action.STALL,Action.BATH,Action.BOARD,Action.ARRIVE]: checkpoint=maxf(checkpoint,save)
	street(dt)
	if x>5900 and x<12100: park(dt)
	if x>=STALL_OPEN and x<13600 and not triggered.has(Action.STALL) and x>STALL_END: lose("late")
	if recording>=0:recording+=dt
	if x>20660 and x<21590 and motion.sight>.84 and not saw_face:
		saw_face=true
		recording=0
	if x>22560 and x<24000 and train_time<1.14 and motion.sight>.8: gaze_side=true
	if x>=23400 and x<BOARD and train_time<0:
		train_time=0
		cue("pass",x+520,-4)
	if x>=ABOARD+49 and x<ALIGHT and once("coach"): say("train",2.5)

func step():
	if dress==WEAR_ROBE: cue("loafer",x,-8)
	elif heels(): cue("heel",x,-1)
	else:cue("loafer",x,-1)

func waiting()->bool:
	if action!=Action.FREE: return false
	return (x==SEAT and not triggered.has(Action.SEAT)) or (x==BATH and not triggered.has(Action.BATH))

func cross_at(a:float,b:float)->bool:
	return a<b and x>=b

func arrival(old:float):
	# Automatic beats and stop points are clamped to exact world coordinates.
	if cross_at(old,WAVE):
		x=WAVE
		start_action(Action.BYE)
		say("bye",2.12)
	elif cross_at(old,DOOR-65): cue("bell",DOOR)
	elif cross_at(old,DOOR+328): cue("close",DOOR,-3)
	elif cross_at(old,3810):
		taxi_age=0
		cue("taxi",x+200,-4)
	elif cross_at(old,11450): cue("buzz",x+233)
	elif cross_at(old,STALL_OPEN-411): cue("heavy",STALL)
	elif cross_at(old,STALL_OPEN-224): say("stall",2.65)
	elif cross_at(old,SEAT) and not triggered.has(Action.SEAT):
		x=SEAT
		age=0
		say("stand",1.81)
	elif cross_at(old,BATH) and not triggered.has(Action.BATH):
		x=BATH
		age=0
		say("water",1.8)
	elif cross_at(old,VANITY):
		x=VANITY
		start_action(Action.VANITY)
		say("belong",1.53)
	elif cross_at(old,21120):cue("key",20923,-8)
	elif cross_at(old,22482):
		cue("bell",22560,-6)
	elif cross_at(old,19938):
		cue("creak",20000,-5)
	elif cross_at(old,17397):
		cue("key",17440,-4)
	elif cross_at(old,BOARD):
		x=BOARD
		start_action(Action.BOARD)
		cue("pass",x+650)
	elif cross_at(old,ALIGHT):
		x=ALIGHT
		start_action(Action.ARRIVE)
		cue("bell",x+130,-5)
	elif cross_at(old,CHASE):
		x=CHASE
		start_action(Action.CHASE)
		blocked_final=pressed
		cue("cloth",x-320,-4)

func steps_inside(dt:float):
	# The floor sounds change after the silent swap behind the visitor.
	var bath:=action==Action.BATH
	var leaving:=out_time>=0
	var duration:=(1.37 if bath else 1.09) if leaving else (.92 if bath else .96)
	var phase:=(out_time if leaving else age)-((.15 if bath else .11) if leaving else .035)
	if phase<0 or phase>duration+dt:return
	var dist:=recess().length()
	var strikes:=[.5,1.]
	if dist>135:strikes=[.25,.5,.75,1.]
	elif dist>64:strikes=[.30,.70,1.]
	for t in strikes:
		if phase+.0000001>=duration*t and phase-dt+.0000001<duration*t:
			if bath:cue("softstep" if leaving else "heel",x-86,-11 if leaving else -8)
			else:cue("heel" if leaving else "loafer",STALL,-7)

func special(dt:float,use:bool):
	if action in [Action.STALL,Action.BATH]:steps_inside(dt)
	match action:
		Action.STOOL:
			if age>=.97 and once("stool"): cue("creak",x,-4)
			if age>=2.16: finish()
		Action.BYE:
			if use and motion.look>=.89 and wave_age<0:
				wave_age=0
				say("wave",1.64)
				cue("cloth",x)
			if wave_age>=0 and not use and out_time<0: out_time=0
			if out_time>=.28 and wave_age>=1.05:
				finish()
		Action.STALL:
			if out_time<0 and not use:
				if age-dt<STALL_SAFE-0.00001: lose("early");return
				depart()
				cue("creak",STALL,-3)
			if age>=.85 and once("click"): cue("key",STALL)
			if age>=1.73 and once("handle"):
				cue("latch",STALL+34)
				say("breath",1.64)
			if age>=SWITCH_SHOES: handoff=true
			if age>=STALL_SAFE and once("safe"):
				cue("heavy",STALL-278)
				say("gone",2.03)
			if out_time>=1.28:
				x=STALL+32
				last_step=floori(T.phase(x))
				finish()
		Action.SEAT:
			if out_time<0:
				if not use:
					depart()
					film_length=age-dt
					left_seat=0
					if film_length>.39: cue("chair_up",x,-1)
				elif age>=LIMIT-.0000001: lose("row")
				elif age>=3.75 and once("camera"): say("movie",2.8)
				elif age>=10.12 and once("close"): say("strange",1.94)
				elif age>=14.55 and once("notice"): say("eyes",1.75)
				if use and age>=.35 and once("seat"): cue("chair",x,-2)
				for i in [3.6,6.3,8.7,11.2,13.1,15.0,16.7]:
					if use and age>=i and once("seat_"+str(i)): cue("chair_up" if i<5 or i>15 else "chair",x+375*cos(i*3),-1.5)
			elif out_time>.29+.83*smoothstep(.0,1.1,age-out_time):
				finish()
		Action.BATH:
			if out_time<0:
				# Judge the last displayed fixed state, before advancing time.
				if not use:
					if absent():
						leaving_bath=0
						depart()
						cue("cloth",x,-2)
					else:
						lose("room")
				else:
					var was:=absent()
					bath_time+=dt
					if was!=absent():
						cue("buzz",x+465,-1)
						if absent() and once("dent"): say("dent",1.88)
						if not absent(): speech=""
			if out_time>=1.77: finish()
		Action.VANITY:
			if age>=1.74 and once("bulb"): cue("buzz",x,-1)
			if age>=2.11: active_salon=true
			if age>=2.79 and once("back"):
				cue("key",x)
				say("bag",2.44)
			if age>=4.11:
				mirror_depart=0
				finish()
		Action.BOARD,Action.ARRIVE:
			var boarding:=action==Action.BOARD
			if age>=1.49 and once("doors_in" if boarding else "doors_out"):
				x=ABOARD if boarding else HOME
				coach_time=0
				cue("scrape",x+165,-4)
			if age>=3.02: finish()

func chase(dt:float,use:bool,edge:bool):
	if not use: blocked_final=false
	if age<.72 and edge: blocked_final=true
	if edge and age>=.72 and age<LAST_HAND-.0000001 and not blocked_final: chased=true
	if chased:
		chase_press+=dt
		motion.tick(dt,true,T.phase(x)*PI,heels(),0)
		if motion.look>=.77: lose("hands")
		return
	if age>=PURSE_LOSS and not no_bag: cue("cloth",x-117); no_bag=true
	if age>=WIG_LOSS and not no_hairpiece: cue("cloth",x-170,1); no_hairpiece=true
	if age>=7.9 and once("again"):say("echo",2.73)
	if age>=12.2 and once("lungs"):cue("exhale",x,-3)
	if age<13 and pulse<=0: cue("pulse",x-260,-5);pulse=.65
	var sprint:=running()
	speed_px=lerpf(132.0,303.0+17.0*sin(age*1.79),sprint)-82*stumble()
	motion.tick(dt,false,T.phase(x)*PI,heels(),0,age>20.77)
	x+=speed_px*motion.walk_speed*dt
	if shoe_count>1 and age>=HEEL_LOSS-.000001: slip_shoe(1)
	if shoe_count>0 and age>=OTHER_LOSS-.000001: slip_shoe(0)
	var planted:=floori(T.phase(x))
	if planted!=last_step:
		if shoe_count==0 or (shoe_count==1 and planted%2==1):cue("softstep",x,-2.7)
		else:step()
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

func street(dt:float):
	if x>=2820 and x<5050:
		if hawk_age<0:
			hawk_age=0
			say("hello",2.4)
			cue("heavy",x-263,-6)
		hawk_age+=dt
		if hawk_response==0:
			if motion.look>.72 and hawk_age<=4.83:
				hawk_response=1
				hawk_leave=hawk_age
				say("what",1.9)
			elif hawk_age>4.83:
				hawk_response=2
				hawk_leave=hawk_age
				say("oh",1.6)
	if x>5370 and x<5770 and once("wind"):cue("cloth",x+240,-6)

func park(dt:float):
	for b in events:
		if b.spent: continue
		if x<b.start and b.t<0:
			if b.kind=="bench" and b.start-x<119 and not b.warn:
				b.warn=true
				cue("creak",BENCH)
			# The waist starts to lift before the lunge. A stopped player
			# in that last fraction of a stride can already provoke it.
			if b.kind!="bench" or b.start-x>33 or motion.press_time<.175: continue
		b.t=0 if b.t<0 else b.t+dt
		if b.kind=="bench":
			if b.t>=.55 and b.t<.75 and absf(x-b.target)<=.10*SPEED+.01:
				lose("bench")
				return
			if b.t>=.75 and not b.resolved:
				b.resolved=true
				cue("cloth",b.target)
				misses+=1
			if b.t>=2.30: b.spent=true
		else: pursuit(b,dt)
	if x>9460 and once("chain"): cue("chain",x+370,-2)
	if x>FIRST_FOOTSTEP and x<10052 and once("feet"):
		say("follower",2.62)
		cue("heavy",x-312,-2)
	# A player who reacts to the anomalous step on the last tread should
	# already meet the man's eyes, even before the explicit prompt.
	if x>FIRST_FOOTSTEP and x<10062 and motion.press_time>=.35:
		var seen:=beat("gaze")
		seen.start=minf(seen.start,x)

func pursuit(b:Beat,dt:float):
	var gap:=385.0-b.t*103.0
	if b.t<=0 or (fposmod(b.t,.66)<dt and not b.resolved):
		cue("scrape",x-maxf(20,gap),2)
	if not b.resolved:
		shade_x=x-gap
		shade_opacity=smoothstep(0,.34,b.t)
		if motion.sight>=.77 and motion.look>.92: b.stop+=dt
		else: b.stop=0
		# Meet the player's gaze before the recoil and its subtitle.
		shade_front=move_toward(shade_front,1.0 if b.stop>0 else 0.0,dt*6.25)
		if pulse<=0:
			pulse=.73
			cue("pulse",x,-2)
		if b.stop>.38:
			b.resolved=true
			b.stop=b.t
			# Remember exactly where he stopped. The player may have run
			# several strides beyond the start of the encounter by now.
			shade_rest=shade_x
			cue("cloth",shade_x)
			say("backs",1.67)
		elif gap<66: lose("gaze")
	else:
		var s:=b.t-b.stop
		shade_recoil=smoothstep(0,.33,s)
		shade_front=1.0-smoothstep(.0,.22,s)
		shade_opacity=1.0-smoothstep(1.29,2.23,s)
		# Step back onto a real tread and finish in double support.
		var mark:=floori(T.phase(shade_rest-66.0))
		var tread:=T.anchor(mark)
		var width:=T.HALF if T.stair(tread) else T.STEP
		shade_x=lerpf(shade_rest,tread-width*.44,smoothstep(.07,1.18,s))
		if s>=2.31: b.spent=true
