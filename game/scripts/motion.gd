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
# Which side of the supporting leg (or which tread) received the
# braking foot. Store the unwrapped phase on the fixed clock.
var brake_phase:=-1.
var _push := 0.0
var _drive := 0.0
var _intent := 0.0
# The four joints have different ranges. On release the eyes are free
# to return immediately, without waiting for the pelvis to unwind.
var _chin := 0.0
var _gaze := 0.0
var _chest := 0.0
var _hips := 0.0
var drive_off := 0.0
var _release := 0.0
var _recovering := false
var head_speed := 0.0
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
var catch_breath:=0.
var settle:=0.
var check_low:=0.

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
	# A re-press starts at the exact current position and velocity.
	# Wind up against the planted leg just before auto-walk restarts.
	if _held and not press:
		_recovering = not waiting and not running
		_release = 1.0-walk
	if press or waiting or running:
		_recovering = false
	if (press or waiting) and brake_phase<0. and not running:
		brake_phase=cycle/PI
	_held = press
	press_time = press_time+d if press else 0.0
	# Reversible envelope with a short inertial tail on all joints.
	_intent = move_toward(_intent,float(press),d/(0.69 if press else 0.56))
	var step := d/.69
	_chin = move_toward(_chin,.696 if press else 0.,step if press else d/.576)
	_gaze = move_toward(_gaze,.48 if press else 0.,step if press else d/.56)
	_chest = move_toward(_chest,.97 if press else 0.,step if press else d/.65)
	_hips = move_toward(_hips,1.15 if press else 0.,step if press else d/.68)
	look = damp(look,smoothstep(.025,.696,_chin),31.,d)
	eyes = damp(eyes,smoothstep(0,.48,_gaze),38.,d)
	shoulder = damp(shoulder,smoothstep(.145,.86,_chest),26.,d)
	waist = damp(waist,smoothstep(.31,.99,_hips),20.,d)
	sight = damp(sight,smoothstep(0.0,0.96,_intent),16.5,d)
	# Begin while the face is returning. Ease the weight transfer over the planted foot.
	var advance:=not waiting and (running or (not press and _intent<.72))
	var ramp:=.28 if press else (.36 if _recovering else .34)
	_drive = move_toward(_drive,float(advance),d/ramp)
	walk = smoothstep(0.0,1.0,_drive)
	walk_speed = 0.0 if (press and not running) or waiting else walk
	brake = damp(brake,_push,14.0,d)
	_push = damp(_push,0.0,8.0,d)
	var push := _release*(1-smoothstep(.08,.68,walk))*(1-smoothstep(.31,.85,shoulder)) if _recovering else 0.
	drive_off = damp(drive_off,push,18.0,d)
	if walk>=.99999:
		_recovering=false
		brake_phase=-1.
	heel = move_toward(heel,float(high),d*4.5)
	crouch = low
	breath = sin(clock*2.42) + sin(clock*4.84-0.6)*0.16
	# First listen with the chin raised. After a longer pause the free
	# shoulder relaxes and the other hand draws up the bag by its strap.
	# A small intake when she first sees behind her. On a long pause
	# let the load settle, then check the ground behind her once. The
	# envelopes decay rather than resetting if the button is released.
	var intake:=smoothstep(.23,.49,press_time)*(1.-smoothstep(.63,1.14,press_time))
	var lean:=smoothstep(.72,1.56,press_time)*(1.-smoothstep(2.6,4.11,press_time))
	var downward:=smoothstep(1.58,1.99,press_time)*(1.-smoothstep(2.09,2.74,press_time))
	catch_breath=damp(catch_breath,intake if not running else .0,14.,d)
	settle=damp(settle,lean if not running else .0,6.5,d)
	check_low=damp(check_low,downward if not running else .0,9.6,d)
	var still := smoothstep(.91,1.15,press_time)*(1.0-walk)
	var tug := pow(maxf(0.0,cos(press_time*1.39-3.62+.23*sin(press_time*1.12))),5.5)*still
	grip = damp(grip,tug,10.5,d)
	shrug = damp(shrug,pow(maxf(0.0,cos(press_time*1.16-2.45)),12.0)*still,11.0,d)
	glance = damp(glance,still*sin(press_time*1.37-.45)*.83,6.0,d)
	head_speed = damp(head_speed,(look-old_face)/maxf(.001,d),26.,d)
	var shoulder_rate := (shoulder-old_shoulder)/maxf(0.001,d)
	# Hair, pleats, neckerchief and purse have different inertia and drag.
	var force := Vector4(
		-3.7*head_speed - 2.2*sin(cycle*2.0)*walk + 1.4*sin(clock*2.7),
		3.2*shoulder_rate - 22.0*walk - 5.3*cos(cycle*2.0-0.3)*walk,
		6.0*shoulder_rate - 12.0*walk + 6.0*sin(cycle*2.0-0.65)*walk + 2.0*sin(clock*2.8),
		4.5*shoulder_rate + 6.6*sin(cycle*2.0-0.3)*walk - 6.4*walk
	)
	var impulse := Vector4(6,26,26,33)*brake - Vector4(3,11,15,21)*drive_off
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
