extends RefCounted
## Analytic foot placement. The same forward coordinate drives camera,
## gameplay and planted feet. No animation time advances a planted shoe.
const T = preload("res://scripts/terrain.gd")
const THIGH := 129.0
const SHIN := 115.0

class Leg:
	var ankle: Vector2
	var surface:=0.0
	var knee: Vector2
	var hip: Vector2
	var pivot: Vector2
	var foot_angle: float
	var foot_origin: Vector2
	var planted := false
	var contact := Vector2.ZERO
	var weight := 0.0
	# 0 = side view, 1 = turned towards us. A negative value goes
	# into the picture. The standing toe is the centre of rotation.
	var facing := 0.0
	var footprint := 0.0
	var knee_depth := 0.

var legs: Array[Leg] = [Leg.new(),Leg.new()]
var hip := Vector2.ZERO
var sway := 0.0
var cycle := 0.0
var near_phase := 0.0
var load_shift := 0.0
var drive_off := 0.
var compression := 0.
var support := 0.
var settle := 0.
var brake_phase:=-1.
var shoe_mix := 0.0
var floor_world := 0.0
var step_left := 0
# Performance layers are set by Actor. Zero keeps the walking solver exact.
var panel_step:=0.
var sit:=0.0
var boarding:=-1.
var run:=0.0
var stagger:=0.0
var soles:=Vector2.ONE
var fold:=0.0
var perched:=false
var seat_slide:=0.0
var seat_distance:=0.0
var threshold:=-1.0
var shrink:=.128
var recess:=Vector2.ZERO
var to_door := false
var hips_away := 0.
var transfer := 0.

func place(x: float, walk: float, heel: float, crouch: float, turn: float, breath: float, brake: float) -> void:
	shoe_mix = heel
	floor_world = -T.RISE*T.level(x)
	var phase := T.phase(x)
	step_left = floori(phase)
	near_phase = fposmod(phase,2.0)
	cycle = near_phase*PI
	sway = cos(cycle-0.15)*walk
	var step_time := fposmod(phase,1.0)
	var stairs := T.stair(x)
	hips_away = smoothstep(.055,.405,threshold) if to_door else 0.
	transfer = sin(threshold*4.*PI)*hips_away
	for i in 2:
		legs[i].facing = 0.
		var local_phase := fposmod(phase+i,2)
		# Finish settling the airborne step before the first new support.
		# Using the braking weight after it landed dragged the shoe.
		var stride:=walk
		if threshold>=0 and local_phase>=1:
			stride*=1-smoothstep(0,.24,threshold)
		place_foot(legs[i],floori(phase-local_phase+0.5),local_phase,x,stride,heel,stairs)
		if run>0:
			sprint(legs[i],local_phase,soles[i],run)
		elif soles[i]<1:
			legs[i].ankle.y+=(1-soles[i])*6.1
		if threshold>=0:cross_sill(legs[i],i,heel,phase)
	# Let the front leg take the load. Only roll a shoe on its toe
	# on level ground. Rails, seats and the chase own their own contacts.
	var level := 1.-smoothstep(T.UP-172,T.UP-26,x)*(1.-smoothstep(T.DOWN+T.FLIGHT+26,T.DOWN+T.FLIGHT+172,x))
	var free := level*(1.-run)*(1.-sit)*(1.-crouch)*minf(soles.x,soles.y) if threshold<0 else 0.
	support = 0.
	compression = (brake*1.55+.53*drive_off)*free
	if free>0. and (walk<1. or turn>.0):
		var swivel := turn*(1.-smoothstep(.0,.68,walk))*free
		turn_feet(phase,swivel,heel,drive_off*free)
	if panel_step>0.:
		for i in 2:
			var leg:=legs[i]
			var u:=smoothstep(.0,.86,panel_step) if i==0 else smoothstep(.14,1.,panel_step)
			var foot:=Vector2(-38.+i*21.,0.)
			var move:=u*(foot-leg.foot_origin)-Vector2(0.,sin(PI*u)*(4.+i*11.))
			leg.foot_origin+=move
			leg.contact+=move
			leg.ankle+=move
			leg.foot_angle*=1.-u
	if sit>0:
		# The trailing shoe comes forward first. The other stays planted
		# until that foot can carry the load, then crosses the last inch.
		for i in 2:
			var rear:=fposmod(phase+i,2.0)
			var behind:=rear>=1.0
			sit_down(legs[i],behind)
	# Weight sinks into a loafer on heel strike. In pumps, keep the
	# pelvis higher and move over the ball before the other foot swings.
	var bob := cos(step_time*TAU-lerpf(.86,.66,heel))*lerpf(5.65,3.35,heel)
	var midfoot := (legs[0].ankle.x+legs[1].ankle.x)*0.5
	# Transition to a balanced stance by moving the pelvis over the feet.
	load_shift = clampf(midfoot+12,-26,22)*(1.0-walk)
	var lift := -260.0 - heel*5.4 + 8.0*maxf(smoothstep(T.UP-68,T.UP+38,x)*(1.0-smoothstep(T.UP+T.FLIGHT-10,T.UP+T.FLIGHT+58,x)),smoothstep(T.DOWN-68,T.DOWN+38,x)*(1.0-smoothstep(T.DOWN+T.FLIGHT-10,T.DOWN+T.FLIGHT+58,x)))
	hip = Vector2(-3.0+load_shift*0.6 + sin(cycle*2.0-0.6)*2.7*walk + 7.0*brake - (23.0+11.0*(1.0-walk))*crouch,
		lift+(bob+2.2)*walk + 3.0*brake + (58.0+35.0*(1.0-walk))*crouch + 3.0*turn + 0.34*breath)
	hip.x += support*15. + free*drive_off*7.
	# After the first pivot, settle back as far as the rear toe allows.
	# Preserve both foot marks and recompute the knees under the new load.
	hip+=Vector2(-6.3,4.1)*free*settle*(1.-walk)
	hip.y += 8.6*compression + 1.8*absf(support)
	if sit>0:
		hip=hip.lerp(Vector2(-42 if not perched else -34,-148 if not perched else -189)+Vector2(0,.64*breath),sit)
	hip+=Vector2(-10,20)*fold
	var crossing:=sin(PI*threshold) if threshold>=0 else .0
	if crossing>0:
		# Dip before stepping over the rail. A softer transfer of weight
		# prevents a vertical snap when the other knee takes the load.
		hip.y+=crossing*(8.0+.15*absf(recess.y))
		hip.x-=(load_shift+5*signf(recess.x))*.45*crossing
	if to_door:
		hip.x += 8.*transfer
		hip.y += hips_away*(4.2*cos(8.*PI*threshold)-5.)
	if run>0:
		# Takeoff comes just before the other foot lands. During flight the
		# pelvis rises while the swinging knee passes the loaded one.
		var down:=cos(step_time*TAU-1.78)
		hip=hip.lerp(Vector2(-11.0+4.0*sin(cycle*2.0),-255.0+11.8*down-3.7*heel),run)
		hip+=Vector2(21,43)*stagger
		sway=lerpf(sway,cos(cycle-.46),run)
	# A foot on the lower tread bounds the maximum reachable height.
	for i in 2:
		var l: Leg = legs[i]
		var d := l.ankle.x-hip.x-(1-2*i)*lerpf(6.5*sway-13.*turn,18.,hips_away)
		var reach := sqrt(maxf(0,pow(THIGH+SHIN-0.6,2)-d*d))
		var bound := l.ankle.y-reach + 1.3
		var diff := hip.y-bound
		hip.y = (hip.y+bound+sqrt(diff*diff+11.0+210*crossing*crossing))*0.5
	for i in 2:
		var l: Leg = legs[i]
		l.hip = hip+Vector2(lerpf(6.5*sway-13.*turn,18.,hips_away),-1.15*sin(cycle+.4)*walk+2.7*transfer)*(1-2*i)
		var delta := l.ankle-l.hip
		var length := minf(THIGH+SHIN-0.05,delta.length())
		var along := (THIGH*THIGH-SHIN*SHIN+length*length)/(2.0*length)
		var bent := sqrt(maxf(0.01,THIGH*THIGH-along*along))
		# Project the flexion plane into depth when walking away.
		# A side-view knee otherwise sticks out beyond the silhouette.
		var azimuth := hips_away*1.43
		l.knee_depth = sin(azimuth)*bent
		l.knee = l.hip+delta.normalized()*along+delta.normalized().orthogonal()*(bent*cos(azimuth))

# Roll the rear shoe about the ball. The planted front heel never
# translates. Both influences fall to zero as the ankles pass each other.
func turn_feet(phase:float,swivel:float,heel:float,push:float):
	for i in 2:
		var l := legs[i]
		var f := fposmod(phase+i,2.)
		var gap := legs[1-i].footprint-l.footprint
		var behind := smoothstep(-4,64,gap)*smoothstep(.52,.83,f)
		var front := smoothstep(8,65,-gap)*(1.-smoothstep(.28,.5,f))
		var open := swivel*behind
		var rise := behind*push
		l.facing = .86*open + .37*front*swivel
		if l.facing<=0. and rise<=0.: continue
		var roll := lerpf(.24,.19,heel)*open + .30*rise
		l.weight = lerpf(l.weight,.19 if behind>0 else .91,swivel)
		# When the leg that has nearly passed the standing one is
		# lowered, finish the pivot on its forefoot before raising it.
		if not l.planted:
			var tip := lerpf(l.pivot.x,55.,smoothstep(.0,.14,roll))
			l.contact.x += tip-l.pivot.x
			l.pivot.x = tip
		l.foot_angle += roll
		l.foot_origin = l.contact - l.pivot.rotated(l.foot_angle)
		var ankle_x := turned_ankle(l)
		l.ankle = l.foot_origin + Vector2(ankle_x,-23.-6.*heel).rotated(l.foot_angle)
		support += open

static func turned_ankle(l:Leg)->float:
	# Measured from the rim to the end of the toe on the drawings.
	var depth := smoothstep(.46,.96,l.facing)
	var angle := smoothstep(.06,.46,l.facing)
	return 15.+(3.5*angle+17.*depth)*clampf((l.pivot.x-10.)/45.,0.,1.)

# Reproject the two shoes from the fixed floor into the shrinking actor.
# Only one shoe moves at a time. Longer crossings add a short extra step,
# all ending with the same stance under the stall door.
func cross_sill(l:Leg,i:int,heel:float,phase:float):
	var t:=threshold
	var depth:=smoothstep(0,1,t)
	var size:=T.SIZE*(1-shrink*depth)
	var first:=fposmod(phase+i,2.0)>=1
	var path:=recess.length()
	var start:=.0
	var end:=1.0
	var prev:=.0
	var next:=1.0
	if path>135:
		if first:
			if t<.5:end=.25; next=.315
			else: start=.5; end=.75; prev=.315
		else:
			if t<.65:start=.25; end=.5; next=.685
			else: start=.75; prev=.685
	elif path>64:
		if first:
			if t<.5:end=.3; next=.5
			else: start=.7; prev=.5
		else: start=.3; end=.7
	else:
		if first:end=.5
		else:start=.5
	var u:=smoothstep(start,end,t)
	var travel:=lerpf(prev,next,u)
	var rise:=sin(PI*u)
	var pivot:=l.pivot.lerp(Vector2(31,0),travel)
	var foot:=l.contact+Vector2(31,0)-l.pivot
	var hidden:=Vector2(-27+i*47,0)
	if to_door:
		# The near leg crosses first, to the right of the door. Turn
		# each loafer while airborne and leave its heel on that mark.
		hidden.x = 17.-i*34.
		l.facing = -smoothstep(0.,.26,travel)*(.84+.16*smoothstep(.31,1.,travel))
	var goal:=recess+hidden*T.SIZE*(1-shrink)
	var world:=(foot*T.SIZE).lerp(goal,travel)
	world+=(pivot-Vector2(31,0))*lerpf(T.SIZE,(1-shrink)*T.SIZE,travel)
	l.surface=(recess.y*(travel-depth))/size
	l.pivot=pivot
	l.foot_angle=l.foot_angle*(1-travel)+rise*(.08+.12*cos(PI*u))*signf(recess.x)
	l.contact=(world-recess*depth)/size-Vector2(0,rise*(20+absf(recess.y)*.10))
	l.foot_origin=l.contact-l.pivot.rotated(l.foot_angle)
	l.ankle=l.foot_origin+Vector2(15.-14.*l.facing,-23.-6.*heel+3.*l.facing).rotated(l.foot_angle)
	l.planted=rise<.00001 and (l.planted or travel>0)
	l.weight=1-rise

func place_foot(l: Leg, n: int, f: float, x: float, walk: float, heel: float, stairs: bool) -> void:
	var end_stance := lerpf(1.15,1.24,heel)
	var a := T.anchor(n)
	var b := T.anchor(n+2)
	var ay := T.height(a)
	var by := T.height(b)
	var climb := by-ay
	var u := clampf((f-end_stance)/(2.0-end_stance),0,1)
	var progress := u*u*(3.0-2.0*u)
	var u_y := smoothstep(0.0,0.69,u) if climb < 0 else smoothstep(0.37,1.0,u)
	# When the player stops during swing, set the loose shoe on the
	# appropriate tread instead of freezing in the air.
	var center := lerpf(a,b,progress)
	var ground_y := lerpf(ay,by,u_y)
	var settle_step := (1.0-walk)*sin(PI*u)
	var free_lift := sin(PI*u)*lerpf(29.0,22.0,heel)*(1.0 + 0.32*cos(PI*u))
	# Derive the target from the phase on the braking tick, never from
	# the last draw. This is also used on a retry, a skipped presentation,
	# an off-tree handoff and the silent film inside the game.
	var stopped:=center
	if brake_phase>=0.:
		# Both actors with a local two-step cycle and long world paths
		# report the last stance relative to this leg, in [0,2).
		var mark:=fposmod(brake_phase-n,2.)
		stopped=lerpf(a,b,smoothstep(end_stance,2.,mark))
	if climb != 0:
		free_lift += 4.0*sin(PI*u)
		if walk<.99999 and u>0.:
			var tread_center := T.anchor(floori(T.phase(stopped)))
			var blend := (1.0-walk)*smoothstep(0.0,0.22,u)*(1.0-smoothstep(0.77,1.0,u))
			ground_y = lerpf(ground_y,T.height(tread_center),blend)
			center = lerpf(center,tread_center,blend)
	elif u>0 and u<1:
		# During a stop finish the free step nearer the supporting
		# foot. Keep both ends of the swing tangent to the stance.
		var close := smoothstep(0.,.25,u)*(1.-smoothstep(.66,1.,u))
		var catch := lerpf(center,x+8,.13+.31*close)
		var fixed := T.anchor(n+1)
		var gap := catch-fixed
		var side:=-1. if stopped<fixed else 1.
		catch = fixed+side*maxf(25.,gap*side)
		center = lerpf(center,catch,settle_step)
	var roll_in := lerpf(-0.22,-0.12,heel)
	var roll_out := lerpf(0.46,0.32,heel)
	var pivot_x := 10.0
	var angle := roll_in*(1.0-smoothstep(0,0.155,f))
	if f>0.5:
		angle = roll_out*smoothstep(0.78+0.04*heel,end_stance,f)
		angle += 0.1*sin(PI*minf(1,u*2.0))
		angle = lerpf(angle,roll_in,smoothstep(0.2,0.93,u))
		pivot_x = lerpf(55,10,smoothstep(0.40,0.80,u))
	if stairs or climb!=0: angle *= 0.58
	l.footprint = (center-x)/T.SIZE
	l.foot_angle = angle*walk
	l.planted = f <= end_stance
	l.weight = smoothstep(0.0,0.16,f)*(1.0-smoothstep(0.84,end_stance,f))
	var ankle_height := lerpf(23.0,29.0,heel)
	l.pivot = Vector2(pivot_x, 0)
	l.contact = Vector2((center-x)/T.SIZE-31.0+pivot_x,(ground_y-floor_world)/T.SIZE - free_lift*walk)
	l.foot_origin = l.contact - l.pivot.rotated(l.foot_angle)
	l.ankle = l.foot_origin + Vector2(15.0,-ankle_height).rotated(l.foot_angle)


func sit_down(leg:Leg,behind:bool) -> void:
	var a:=smoothstep(.0,.51,sit) if behind else smoothstep(.51,1,sit)
	var lift:=sin(a*PI)*(20.0 if behind else 13.0)
	var aim:=Vector2(52.0 if behind else 85.0,0)
	if perched:aim.x-=43
	# Lift each heel over the sill, drawing the second foot after the first.
	if boarding>=0.:
		var into:=smoothstep(.16,.48,boarding) if behind else smoothstep(.39,.67,boarding)
		aim+=Vector2(-32.*into,-83.*into)
		lift+=16.*sin(PI*into)
	# Work in the frame of the chair. When the press starts before
	# its center, the root and the two shoes move at different times.
	aim.x+=seat_distance
	leg.contact=leg.contact.lerp(aim+leg.pivot,a)-Vector2(seat_slide,lift)
	leg.foot_angle=lerpf(leg.foot_angle,0,a)
	leg.foot_origin=leg.contact-leg.pivot.rotated(leg.foot_angle)
	leg.ankle=leg.foot_origin+Vector2(15,-23-6*shoe_mix).rotated(leg.foot_angle)
	leg.weight=1.0-smoothstep(0,11,lift)
	leg.planted=absf(leg.contact.y)<.001

static func sprint(leg:Leg,f:float,sole:float,drive:float) -> void:
	# Motion is expressed in stride units: on support the contact travels
	# back one world pixel for every pixel of forward displacement. Once
	# off the ground the heel folds up before the knee comes through.
	var launch:=.731
	var u:=clampf((f-launch)/(2.0-launch),0,1)
	var push:=smoothstep(.31,launch,f)
	var step:=u*u*(3.0-2.0*u)
	var lift:=pow(maxf(0,sin(PI*u)),1.44)*(87.0+34*cos(PI*u))
	var center:=(.447-f+step*2.0)*T.STEP/T.SIZE - 32.0*sin(u*TAU)
	var angle:=lerpf(-.202,0,smoothstep(.0,.139,f))+.52*push
	angle+=.63*sin(PI*smoothstep(0,.89,u))
	angle=lerpf(angle,-.202,smoothstep(.38,.976,u))
	var pivot:=Vector2(lerpf(57,10,1.0-push+smoothstep(.36,.8,u)),0)
	var hit:=Vector2(center-31+pivot.x,-lift)
	var orig:=hit-pivot.rotated(angle)
	leg.foot_origin=leg.foot_origin.lerp(orig,drive)
	leg.foot_angle=lerpf(leg.foot_angle,angle,drive)
	leg.pivot=leg.pivot.lerp(pivot,drive)
	leg.contact=leg.foot_origin+leg.pivot.rotated(leg.foot_angle)
	leg.ankle=leg.foot_origin+Vector2(15,-17.2-11.8*sole).rotated(leg.foot_angle)
	leg.weight=lerpf(leg.weight,smoothstep(0,.11,f)*(1-smoothstep(launch-.16,launch,f)),drive)
	if drive>.5:
		leg.planted=f<=launch
		# The walking and running pivots do not quite coincide during a
		# blend. Evaluate the contact once more in the final orientation.
		if leg.planted:
			leg.ankle.y-=leg.contact.y
			leg.foot_origin.y-=leg.contact.y
			leg.contact.y=0
