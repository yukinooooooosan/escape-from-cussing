extends RefCounted
## One input, independent physical/visual clocks. The derivative of each
## joint's motion eases through zero even if the intent reverses mid-turn.
var clock := 0.0
var press_time := 0.0
var look := 0.0
var eyes := 0.0
var shoulder := 0.0
var waist := 0.0
var sight := 0.0
var walk := 0.0
var walk_speed := 0.0
var brake := 0.0
var _push := 0.0
var _drive := 0.0
var _intent := 0.0
var _held := false
var heel := 1.0
var hair := 0.0
var skirt := 0.0
var ribbon := 0.0
var purse := 0.0
var _lag := Vector4.ZERO
var _velocity := Vector4.ZERO
var breath := 0.0
var shrug := 0.0
var crouch := 0.0
var grip := 0.0
var glance := 0.0

func reset(high: bool) -> void:
	heel = float(high)
	_drive = 1.0
	walk = 1.0
	walk_speed = 1.0

func tick(d: float, press: bool, cycle: float, high: bool, low: float, waiting := false, running := false) -> void:
	clock += d
	var old_face := look
	var old_shoulder := shoulder
	if press and not _held and not running:
		_push = walk
	_held = press
	press_time = press_time+d if press else 0.0
	# Reversible envelope with a short inertial tail on all joints.
	_intent = move_toward(_intent,float(press),d/(0.69 if press else 0.56))
	look = damp(look,smoothstep(0.025,0.696,_intent),31.0,d)
	eyes = damp(eyes,smoothstep(0.0,0.48,_intent),38.0,d)
	shoulder = damp(shoulder,smoothstep(0.145,0.86,_intent),26.0,d)
	waist = damp(waist,smoothstep(0.31,0.99,_intent),20.0,d)
	sight = damp(sight,smoothstep(0.0,0.96,_intent),16.5,d)
	_drive = move_toward(_drive,float(not waiting and (running or (not press and _intent<0.49))),d/(0.28 if press else 0.34))
	walk = smoothstep(0.0,1.0,_drive)
	walk_speed = 0.0 if (press and not running) or waiting else walk
	brake = damp(brake,_push,14.0,d)
	_push = damp(_push,0.0,8.0,d)
	heel = move_toward(heel,float(high),d*4.5)
	crouch = low
	breath = sin(clock*2.42) + sin(clock*4.84-0.6)*0.16
	# First listen with the chin raised. After a longer pause the free
	# shoulder relaxes and the other hand draws up the bag by its strap.
	var still := smoothstep(.91,1.15,press_time)*(1.0-walk)
	var tug := pow(maxf(0.0,cos(press_time*1.39-3.62)),5.5)*still
	grip = damp(grip,tug,10.5,d)
	shrug = damp(shrug,pow(maxf(0.0,cos(press_time*1.16-2.45)),12.0)*still,11.0,d)
	glance = damp(glance,still*sin(press_time*1.37-.45)*.83,6.0,d)
	var head_rate := (look-old_face)/maxf(0.001,d)
	var shoulder_rate := (shoulder-old_shoulder)/maxf(0.001,d)
	# Hair, pleats, neckerchief and purse have different inertia and drag.
	var force := Vector4(
		-3.4*head_rate - 2.2*sin(cycle*2.0)*walk + 1.4*sin(clock*2.7),
		3.2*shoulder_rate - 22.0*walk - 5.3*cos(cycle*2.0-0.3)*walk,
		6.0*shoulder_rate - 12.0*walk + 6.0*sin(cycle*2.0-0.65)*walk + 2.0*sin(clock*2.8),
		4.5*shoulder_rate + 6.6*sin(cycle*2.0-0.3)*walk - 6.4*walk
	)
	var impulse := Vector4(4,22,20,23)*brake
	var k := Vector4(345.0,114.0,193.0,125.0)
	_velocity += ((force+impulse-_lag)*k - _velocity*Vector4(22,13,11,11))*d
	_lag += _velocity*d
	hair = _lag.x
	skirt = _lag.y
	ribbon = _lag.z
	purse = _lag.w

func damp(current: float, goal: float, rate: float, dt: float) -> float:
	return lerpf(current,goal,1.0-exp(-rate*dt))

func reset_still() -> void:
	_drive=0
	walk=0
	walk_speed=0
