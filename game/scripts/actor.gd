extends "res://scripts/mesh_art.gd"
## Adult protagonist. Geometry is authored at 500 px height, then scaled
## into the 720p stage. The character always keeps a rightward foothold.
const T = preload("res://scripts/terrain.gd")
const Gait = preload("res://scripts/gait.gd")
const Acting = preload("res://scripts/performance.gd")
const Arm = preload("res://scripts/puppet_arm.gd")
const Motion = preload("res://scripts/motion.gd")
const PART = "res://art/actor/"
const HEAD = ["head0","head1","head2","head3","leftquarter","head4","head5"]
const H_PIVOT = [0.54,0.52,0.51,0.50,0.49,0.48,0.46]
const H_WIDTH = [91,85,89,84,89,85,91]
# Eye-line and bridge of nose, measured in the drawings. A cut between
# adjacent portraits happens on a shared angle, not at the same UV.
const BRIDGE := [.935,.866,.653,.57,.347,.134,.065]
const EYE_LINE := [.544,.494,.495,.508,.495,.494,.544]
# Source-space landmarks in the seven portraits, measured on the original
# B drawings. Extra rows are used only in the small strip around the eyes.
const EYES := [Vector2(.862,.862),Vector2(.745,.92),Vector2(.551,.779),Vector2(.455,.71),
	Vector2(.221,.449),Vector2(.08,.255),Vector2(.138,.138)]
const SHORT_EYES := [Vector2(.86,.86),Vector2(.736,.92),Vector2(.595,.851),Vector2(.423,.71),
	Vector2(.149,.405),Vector2(.08,.264),Vector2(.14,.14)]
const SHORT_LID := [.477,.486,.493,.51,.493,.486,.477]
const JACKETS:=["blouse","sailor","office","robe"]
const SKIRTS:=["ruby","navy","pencil","terry"]
const PALETTE := [
	[Color("efe6e4"),Color("dcbdca")], # cream / bordeaux
	[Color("d4e1fd"),Color("e6ebff")], # midnight sailor
	[Color("f7f5ff"),Color("edeaff")], # office
	[Color("e1f1ff"),Color("ffffec")]  # terry cloth
]
var gait := Gait.new()
var acting:=Acting.new()
var near:=Arm.new()
var far:=Arm.new()
var purse_center:=Vector2.ZERO
var purse_grip:=Vector2.ZERO
var purse_roll:=0.
var purse_width:=0.
var head_center:=Vector2.ZERO
var head_tilt:=0.
var head_yaw:=0.
var head_key:=0
var head_size:=Vector2.ZERO
var loose_wave:=0.
const Flight=preload("res://scripts/flight_view.gd")
var flight_time:=-1.
var carrying:=false
var motion := Motion.new()
var dress := 0
var ground_x := 0.0
var illumination := 1.0
var edge_light := 0.0
var parts := {}
var waist: Vector2
var neck: Vector2
var shoulder: Vector2
var far_shoulder: Vector2
var roll: float
var body_turn: float
var chest_width: float
var shirt: String
var fabric: Color
var cloth: Color
var blush := Color("fde9df")
var far_tint := Color("aaa4aa")
var blink := 0.0
var fallen := 0.0
var show_bones := false


const Run=preload("res://scripts/journey.gd")
const SHORT=["short0","short1","short2","short3","short2","short4","short5"]
var sprint:=0.0
var loss:=0.0
var fall_mass:=0.0
var shoes:=2
var cropped:=false
var bag:=true
var sit:=0.0
var wave:=-1.0
var nod:=0.0
var flinch:=0.0
var listening:=0.0
var meet:=0.0
var sidelong:=0.0
var reach:=0.0
var attention:=0.0
var sweat:=0.0
var modest:=0.0
var bathing:=0.0
var bending:=0.0
var reading:=0.
var look_down:=0.0
var hands_free:=0.0
var vanishing:=0.0
var turn_back:=0.0
var rear:=0.0
var crown:=0.0
var glass_reach:=-1.0
var glass_lift:=0.
var glass_fold:=0.
var glass_cross:=0.
var falter:=.0
var handle_target:=Vector2.ZERO
var fetch:=0.0

func act(r:Run)->void:
	motion=r.motion
	flight_time=r.chase_clock()
	carrying=r.memory.has_key
	acting.evaluate(r)
	ground_x=r.footing()
	dress=r.dress
	sit=r.seat_weight()
	sprint=r.running()*(1-r.lunge())
	falter=.0
	fall_mass=r.stumble()
	shoes=r.shoe_count
	cropped=r.no_hairpiece
	bag=not r.no_bag and r.dress!=Run.WEAR_ROBE
	gait.perched=r.action==Run.Action.STOOL
	# Gather the trailing pump under her before changing to the rear view.
	gait.panel_step=smoothstep(.01,.30,r.lobby.choice)*(1.-smoothstep(3.66,Run.Lobby.LEAVE+.18,r.lobby.choice))
	wave=r.wave_age
	if r.thoughts.again:
		if r.mirror.contact>=0. and r.x<22600:wave=r.mirror.contact+maxf(0.,r.mirror.retreat)
		elif r.thoughts.platform_wave>=0. and r.x<24000:wave=r.thoughts.platform_wave
	flinch=0
	listening=0
	meet=0
	sidelong=0
	nod=exp(-pow((wave-.52)/.17,2))
	turn_back=0
	fetch=0
	attention=0
	reach=0
	if r.in_bar() and r.x>1533:
		fetch=smoothstep(1533,1673,r.x)*(1-smoothstep(1730,1845,r.x))*(1-smoothstep(0,.3,motion.shoulder))
		handle_target=(r.knob()-Vector2(ground_x,T.FLOOR))/T.SIZE
		reach=fetch
	reading=smoothstep(.0,1.,r.terminal.screen)*(1.-motion.look)
	look_down=.19*reading
	sweat=0
	bending=0
	bathing=0
	modest=float(dress==Run.WEAR_ROBE)
	hands_free=0
	vanishing=0
	gait.threshold=-1
	gait.shrink=.128
	crown=0
	rear=0
	gait.to_door=r.entering_park_wc()
	if r.action==Run.Action.BAR_EXIT:
		gait.to_door=r.in_bar()
		gait.recess=r.recess()
		gait.threshold=r.threshold()
		gait.shrink=.20 if gait.to_door else .095
		if gait.to_door:
			fetch*=1.-smoothstep(.0,.36,r.age)
			reach=fetch
			crown=r.progress_in(.01,.47)
			rear=r.progress_in(.09,.56)
		else:
			turn_back=.42*gait.threshold
			look_down=.095*sin(PI*gait.threshold)
	elif gait.to_door:
		crown=r.progress_in(.01,.54)
		rear=r.progress_in(.13,.56)
		bending=.08*sin(PI*r.threshold())
		flinch=.64*sin(PI*r.progress_in(0.,.86))
		gait.shrink=Run.ENTRY_SHRINK
	if r.entering_park_wc() or r.action in [Run.Action.STALL,Run.Action.BATH]:
		ground_x=r.outside()
		gait.recess=r.recess()
		gait.threshold=r.threshold()
	if r.action==Run.Action.STALL:
		var leave:=smoothstep(.11,1.2,r.release_progress())
		bending=sin(r.progress_in(.01,1.06)*PI)*.54+.55*sin(PI*leave)
		# Draw the elbows in as the man passes, then find the jamb.
		reach=acting.brace
		turn_back=smoothstep(0,.66,r.age)*(1-leave)
		# A brief look out through the opening, before presenting the suit.
		turn_back=maxf(turn_back,.94*sin(smoothstep(.0,.95,r.release_progress())*PI))
		look_down=turn_back*.14
	if r.action==Run.Action.BATH:
		bathing=smoothstep(0,1,gait.threshold)
		turn_back=.53*bathing
		bending=sin(PI*bathing)*.52
		modest=clampf(modest+.46*sin(PI*bathing),0,1)
		sweat=smoothstep(.91,1.6,r.bath_time)*(1-smoothstep(.18,1.65,r.release_progress()))
		look_down=.21*bathing+.09*sweat+.085*sin(2.17*r.clock)*bathing
		bag=r.bath_time<.62
	if r.action==Run.Action.VANITY:
		turn_back=.34*r.progress_in(.06,.99)*(1-r.progress_in(3.11,.85))
		bending=.7*r.progress_in(.51,.94)*(1-r.progress_in(2.26,.65))
		look_down=.13*sin(r.progress_in(.0,3.3)*PI)
		fetch=r.progress_in(.28,.92)*(1-r.progress_in(1.97,.31))
		handle_target=(r.handle()-Vector2(ground_x,T.FLOOR))/T.SIZE
		reach=fetch
	if r.action==Run.Action.SEAT:
		# Hold the bag close as the first seat beside her drops.
		flinch=sit*(.52*exp(-pow((r.age-5.94)/.32,2))+.88*smoothstep(7.38,8.28,r.age))
		var sideways:=smoothstep(7.23,7.92,r.age)*(1-smoothstep(8.69,9.68,r.age))
		sidelong=sit*sideways*.85
		attention=sit*(.79+.21*sin(.94*r.age))*(1-sideways)
		turn_back=attention*.19+sidelong*.48
		look_down=.14*sideways+.045*flinch
		bending=sin(sit*PI)*.63
	if r.hawk_response==1 and r.x<3950:
		var beat:=r.hawk_age-r.hawk_leave
		nod=.51*exp(-pow((beat-.49)/.155,2))
		flinch=.52*exp(-pow((beat-.22)/.178,2))
	if r.x>7370 and r.x<8300:
		var attack:=r.beat("bench")
		if attack.t>=0 and not attack.spent:
			# Pull the strap in, then look down at what hit the ground.
			flinch=smoothstep(.21,.52,attack.t)*(1-smoothstep(.64,1.25,attack.t))
			# While her face is left the chin moves in the opposite arc.
			var down:=1-2*motion.look
			look_down=down*(.158*smoothstep(.77,1.09,attack.t)*(1-smoothstep(1.35,1.84,attack.t))-.103*flinch)
	if r.double_step>=0 and r.x<10980 and r.cause=="":
		var seen:=r.beat("gaze")
		var elapsed:=seen.t-seen.stop if seen.resolved else -.1
		var startle:=smoothstep(.03,.22,r.double_step)*(1-smoothstep(.33,.84,r.double_step))
		var ease:=1-smoothstep(.07,.78,elapsed)
		# The scrape makes the shoulder rise first. The head never turns
		# by itself. Once facing left, follow the other pair of eyes as
		# they descend the stairs. Let the gaze fall after he retreats.
		meet=smoothstep(.46,.97,motion.look)*ease*r.shade_opacity
		listening=maxf(.72*startle,meet)
		flinch=.41*startle+.54*meet
		var rise:=(T.level(r.shade_x)-T.level(r.x))*T.RISE
		var slope:=atan2(rise+74,maxf(145,r.x-r.shade_x))
		look_down=meet*clampf(.86*slope,.13,.49)-.058*startle
		look_down-=.107*motion.look*smoothstep(.28,.74,elapsed)*(1-smoothstep(.75,1.18,elapsed))
	if r.mirror.contact>=0 and r.x<22600:
		var recoil:=r.mirror.pressure()
		flinch=.74*recoil
		look_down=.12*recoil
	if r.memory.stolen:
		var since:=r.echo.taken
		hands_free=1 if since<0 else smoothstep(.32,.98,since)
		flinch=smoothstep(.0,.095,since)*exp(-pow((since-.19)/.16,2))
		look_down=-.134*smoothstep(.04,.32,since)*(1-smoothstep(.79,1.17,since))
	if r.cause=="bench":
		flinch=.91*r.lunge()
		look_down=.23*flinch
	elif r.cause=="gaze":
		sidelong=.54*r.lunge()
		flinch=.97*r.lunge()
	elif r.cause=="row":
		attention=lerpf(attention,.0,r.lunge())
		sidelong=.48*r.lunge()
		turn_back=sidelong
		look_down=-.09*r.lunge()
	if gait.perched:
		bending=sin(sit*PI)*.66
		turn_back=.43*(1-r.progress_in(.43,.65))
		if r.age<0 and r.mode==Run.Mode.WALK:
			var listen:=1.-smoothstep(-1.45,-.28,r.age)
			var glance:=Acting.envelope(r.phone.elapsed,0.,.65,2.1,3.25) if r.phone.page!="" else 0.
			turn_back+=listen*(.36+.12*sin(r.clock*1.37)-.56*glance)
			look_down=.27*glance
		if r.mode==Run.Mode.DREAM:
			turn_back=.43*smoothstep(1.38,2.08,r.mode_time)+.49*smoothstep(1.57,2.36,r.mode_time)*(1.-smoothstep(4.8,6.11,r.mode_time))
	if r.action==Run.Action.CHASE:
		hands_free=maxf(hands_free,r.progress_in(Run.PURSE_LOSS-.038,.375))
		# Her elbow begins the goodbye of its own accord. Only the
		# player can turn the face far enough to look back.
		falter=r.progress_in(8.28,.47)*(1-r.progress_in(8.92,.56))
		flinch=.84*falter
		turn_back=.22*falter
		vanishing=smoothstep(17.6,21.2,r.age)
		loss=exp(-pow((r.age-Run.WIG_LOSS-.04)/.31,2))
		look_down=fall_mass*.18-.101*loss-.093*falter+.08*sin(PI*r.progress_in(16.3,4.42))
	else: loss=0.0
	if r.cause=="cab":
		var t:=r.loss.time
		sit=smoothstep(.05,.68,t)
		bending=.94*sin(PI*smoothstep(.0,.68,t))
		look_down=.34*bending
		turn_back=.24*sin(PI*sit)
		fallen=0.
	gait.boarding=r.loss.time if r.cause=="cab" else -1.
	gait.fold=bending
	gait.sit=sit
	gait.seat_slide=r.seat_slide()/T.SIZE
	gait.seat_distance=(Run.SEAT-r.entry_x)/T.SIZE if r.action==Run.Action.SEAT else 0.0
	gait.stagger=fall_mass
	gait.run=sprint
	gait.soles=Vector2(float(shoes>=1),float(shoes>=2))
	pose()


func _ready() -> void:
	scale = Vector2.ONE*T.SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["blink0","blink5","shock0","shock5","leftquarter","smile","head0","head1","head2","head3","head4","head5","short0","short1","short2","short3","short4","short5","bag","scarf","ruby","navy","pump","shoe","silk","pencil","terry","foot","slipper","wig","wave","loose","calf","ankle","lap","run_fist","pencil_seated","ruby_seated"]:
		parts[n] = load(PART+n+".png")
	for j in JACKETS:
		for suffix in ["","_f","_hold","_swing","_cuff"]:
			parts[j+suffix]=load(PART+j+suffix+".png")
	for n in ["away1","away2","away3","shoe_away","shoe_back","sailor_back",
			"brush","cheek","brace","clutch","curl","break_fall"]:
		parts[n] = load(PART+n+".png")
	for n in ["pump","shoe","slipper"]:
		for suffix in ["_angle","_in"]:
			parts[n+suffix] = load(PART+n+suffix+".png")
	pose()

func pose() -> void:
	var m := motion
	gait.drive_off = m.drive_off
	gait.settle = m.settle
	gait.brake_phase = m.brake_phase
	gait.place(ground_x,m.walk,m.heel,m.crouch,m.waist,m.breath,m.brake)
	body_turn = maxf(maxf(m.shoulder,turn_back),.88*rear)
	fabric = PALETTE[dress][0]
	cloth = PALETTE[dress][1]
	shirt = JACKETS[dress]
	# Lean into a step, counter-rotate the shoulders and drop into cover.
	var swing := gait.sway
	var inhale := -m.breath*(1.35-0.52*m.walk)
	inhale+=acting.slow_air*2.21*sin(m.clock*1.66+.6)
	inhale+=-3.3*m.catch_breath+1.42*m.settle
	roll = 0.063 + 0.035*m.walk + 0.024*swing + 0.011*m.breath + 0.082*m.brake - 0.156*m.shoulder + (0.73+0.22*(1.0-m.walk))*m.crouch + fallen*0.33
	roll-=rear*(.064+.045*sin(4*PI*gait.threshold+.65))
	roll += .212*sprint+.335*fall_mass+.42*bending-.18*attention-.09*flinch+.103*nod-.103*turn_back
	roll+=.112*meet + .081*m.drive_off - .036*gait.support
	roll += .021*lerpf(.78,1.3,m.heel)*sin(gait.cycle-.49)*m.walk*(1.-sprint)
	loose_wave=Acting.envelope(wave,.025,.36,1.02,1.50) if glass_reach<0 else 0.
	roll += acting.lean-.042*loose_wave+.031*acting.bashful
	roll+=.049*m.catch_breath-.075*m.settle+.024*m.grip
	waist = gait.hip + Vector2(1.2*swing,-46).rotated(roll*0.46)
	neck = waist + Vector2(0,-109.0+inhale).rotated(roll) + Vector2(-7.0*m.shoulder,0)
	neck.y+=sprint*2.44*sin(2*gait.cycle-.5)+vanishing*1.41*sin(m.clock*5.46)
	chest_width = 80.0 + 43.0*body_turn + 2.0*m.breath
	shoulder = neck + Vector2(-10 - 33*body_turn - (6+9*sprint)*swing,21.5 + 2.3*swing + inhale - 4*m.shrug).rotated(roll)
	shoulder+=Vector2(4,-7)*listening+Vector2(4.7,-4.3)*m.catch_breath
	shoulder+=Vector2(-2.7,3.6)*m.settle+Vector2(-3.6,-4.2)*m.grip
	shoulder+=Vector2(-9,-2.8)*rear+Vector2(-1,4)*gait.transfer
	far_shoulder = neck + Vector2(2 + 41*body_turn + (6+9*sprint)*swing,22 - 2*swing + inhale).rotated(roll)
	far_shoulder+=Vector2(8,0)*rear+Vector2(1,-4)*gait.transfer
	shoulder+=Vector2(-7,-.5)*acting.chair
	shoulder+=Vector2(3.,5.)*acting.shoulder_sag+Vector2(-3.,-5.)*loose_wave
	shoulder+=Vector2(1.8,-3.3)*acting.bashful+Vector2(-3.,-4.)*(acting.brush+acting.cheek)
	far_shoulder+=Vector2(-2.,3.)*acting.shoulder_sag+Vector2(2.7,1.7)*acting.carriage
	shoulder+=Vector2(5.,-9.)*acting.wince+Vector2(1.3,-1.6)*acting.shiver
	far_shoulder+=Vector2(-4.,-4.)*acting.wince
	far_shoulder+=Vector2(2.,-3.)*m.catch_breath+Vector2(2.3,5.7)*m.settle
	blink = pow(maxf(0.0,cos(m.clock*1.47+0.5*sin(m.clock*1.1)-2.97)),462.0)
	blink=maxf(blink*(1-smoothstep(.02,.27,meet)),acting.blink)
	blink=maxf(blink,Acting.envelope(wave,.33,.407,.45,.535))
	place_head()
	place_purse()
	pose_near_arm()
	pose_far_arm()
	queue_redraw()

func _draw() -> void:
	if parts.is_empty(): return
	if Flight.orbit(flight_time)>0.:
		Flight.pose(self,flight_time,carrying)
		return
	var shadow := Color(0.02,0.017,0.023,0.24)
	for i in 2:
		var l: Gait.Leg = gait.legs[i]
		var floor_pos := Vector2(l.foot_origin.x+31.0,(T.height(ground_x+(l.foot_origin.x+31.0)*T.SIZE)-gait.floor_world)/T.SIZE)
		if gait.threshold>=0:floor_pos.y=l.surface
		var lift := maxf(0,floor_pos.y-l.contact.y)
		ellipse(floor_pos+Vector2(0,1.3),Vector2(44+0.2*lift-21*absf(l.facing),4.1),Color(shadow,(0.22+0.31*l.weight)/(1+lift*0.08)))
	draw_leg(1)
	draw_leg(0)
	if far.hand=="hang":draw_hanging_arm()
	else:draw_arm(far,fabric*far_tint)
	draw_skirt()
	draw_neck()
	draw_shirt()
	if bag: draw_purse()
	if shirt=="sailor" and rear<.285:draw_ribbon()
	var across_face:=acting.brush+acting.cheek+acting.catch_hair>=.29 or falter>.047
	if near.hand=="grip":draw_grip()
	else:draw_arm(near,fabric,not across_face)
	draw_head()
	if across_face:draw_hand(near,fabric)
	if show_bones:
		for i in 2:
			var leg: Gait.Leg = gait.legs[i]
			draw_polyline(PackedVector2Array([leg.hip,leg.knee,leg.ankle,leg.contact]),Color.CYAN,1.5)
			for p in [leg.hip,leg.knee,leg.ankle,leg.contact]: draw_circle(p,3,Color.YELLOW)
		draw_polyline(PackedVector2Array([gait.hip,waist,neck,shoulder]),Color.PINK,1.7)

func draw_leg(i: int) -> void:
	var l: Gait.Leg = gait.legs[i]
	var tones := Color("a8a3af") if i==0 else Color("74707d")
	if dress==3: tones=Color("fff3dc") if i==0 else Color("dbc2bc")
	if dress==2: tones=Color("d7b7b5") if i==0 else Color("a48b92")
	var u := (l.knee-l.hip).normalized()
	var v := (l.ankle-l.knee).normalized()
	var radii := [24.5,25,24,23,21,19.8,18.6,17,16,15.2,15,15.4,16,16.3,15.6,14.8,13.2,12.0,11.1,10.0,9.9,10.1,10.5]
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	for j in radii.size():
		var t := j/10.0
		var axis := u.lerp(v,smoothstep(0.77,1.24,t)).normalized()
		var mid := l.hip.lerp(l.knee,t) if t<1 else l.knee.lerp(l.ankle,t-1)
		if j==10: mid = mid*0.89+(l.hip+l.ankle)*0.055
		if j==9 or j==11: mid = mid*0.98+(l.hip+l.ankle)*0.01
		if j>20:
			mid = l.ankle+Vector2(1,4.1).rotated(l.foot_angle)*(j-20)
		var side := axis.orthogonal()
		var offset := -3.4*exp(-pow((t-1.36)/0.24,2)) + 1.1*exp(-pow((t-1.0)/0.13,2))
		var across: float = radii[j]*smoothstep(-0.18,0.11,t)
		points.append(mid+side*(offset-across))
		points.append(mid+side*(offset+across))
		if dress in [1,3]: tones=Color("dcb9a5") if i==0 else Color("b39287")
		colors.append(tones*Color("a09398"))
		colors.append(tones*(1.0+edge_light*0.20))
	strip(parts.calf if dress in [1,3] else parts.silk,points,colors)
	if dress==1:
		var sock:=points.slice(22)
		var navy:=Color("353546") if i==0 else Color("262331")
		var shade:=PackedColorArray()
		for j in sock.size():
			var rim:=1.09 if j<4 else 1.038
			sock[j]=sock[j^1].lerp(sock[j],rim)
			shade.append(navy*(.76 if j%2==0 else 1.4))
		strip(parts.calf,sock,shade)
		draw_line(sock[0],sock[1],navy.darkened(.37),4.,true)
		draw_line(sock[0]+v*4.,sock[1]+v*4.,navy.lightened(.064),1.6,true)
	draw_polyline(edge(points,1,2),Color(0.73,0.45,0.32,0.10+edge_light*0.26),0.98,true)
	var shoe: String=["pump","shoe","pump","slipper"][dress]
	var shoe_h:float=[40.0,31.0,40.0,26.0][dress]
	if gait.soles[i]<.5:
		shoe="foot"
		shoe_h=32.5
	var width := 64.0 if T.stair(ground_x+(l.foot_origin.x+31.0)*T.SIZE) else 69.0
	if shoe=="foot" or shoe=="slipper":
		draw_ankle(l,i,shoe=="slipper",v)
		if shoe=="foot":return
	if l.facing>.001:
		draw_turning_shoe(l,i,shoe,width,shoe_h)
		return
	var tint := Color("d6cacc") if i==0 else Color("88818b")
	if l.facing<-.001:
		var turn := -l.facing
		var back := smoothstep(.46,.98,turn)
		var toe := l.foot_origin+Vector2(15.+14.*turn,0).rotated(l.foot_angle)
		var size := Vector2(lerpf(69.,30.,turn),31.+9.*turn)
		var pivot := Vector2(lerpf(15./69.,.49,turn),1)
		if shoe=="pump":
			if turn<.34:sprite(parts.pump,toe,Vector2(size.x,40),pivot,l.foot_angle,tint)
			else:
				var pin:=toe+Vector2(0,-11.*back)
				draw_line(pin,pin+Vector2(0,11.*back),Color("281c1e"),5.)
				sprite(parts.pump_in,pin,Vector2(size.x,39.-8.*back),pivot,l.foot_angle,tint.darkened(.18))
		elif turn<.28:sprite(parts.shoe,toe,size,pivot,l.foot_angle,tint)
		elif turn<.69:sprite(parts.shoe_away,toe,size,pivot,l.foot_angle,tint)
		else:sprite(parts.shoe_back,toe,size,pivot,l.foot_angle,Color(tint,1.-.06*back))
		return
	sprite(parts[shoe],l.foot_origin,Vector2(width,shoe_h),Vector2(0,1),l.foot_angle,tint)

func draw_turning_shoe(l:Gait.Leg,i:int,shoe:String,w:float,h:float):
	# The new angles are complete shoes. Attach the opening of each to
	# the ankle, then rotate around the toe, not the image centre.
	var u := l.facing
	var face := smoothstep(.06,.46,u)
	var close := smoothstep(.48,.96,u)
	var col := Color("d6cacc") if i==0 else Color("88818b")
	var angle := l.foot_angle
	var width := lerpf(lerpf(w,58.,face),33.,close)
	var height := h+6.*face+4.*close
	var lace := lerpf(lerpf(15./w,.275,face),.405,close)
	var x := Gait.turned_ankle(l)-width*lace
	var heel_down := 1.-smoothstep(10.,55.,l.pivot.x)
	var gap:=lerpf(1.2*face+.6*close,1.64*face+1.73*close,1.-heel_down)
	var base := l.foot_origin+Vector2(x,gap).rotated(angle)
	# Small overlaps conceal the seam; avoid drawing ghost soles.
	var middle := smoothstep(.13,.34,u)
	var end := smoothstep(.61,.83,u)
	if middle<1.:
		sprite(parts[shoe],base,Vector2(width,height),Vector2(0,1),angle,Color(col,1.-middle*middle))
	if middle>0. and end<1.:
		sprite(parts[shoe+"_angle"],base,Vector2(width,height),Vector2(0,1),angle,Color(col,(1.-(1.-middle)*(1.-middle))*(1.-end*end)))
	if end>0.:
		sprite(parts[shoe+"_in"],base,Vector2(width,height),Vector2(0,1),angle,Color(col,1.-(1.-end)*(1.-end)))

func draw_ankle(l:Gait.Leg,i:int,bare:bool,shin:Vector2):
	# Curve the canvas from the direction of the shin to the arch.
	# Only the toe and heel retain the orientation of the sole.
	var c:=Color("d5b4a0") if i==0 else Color("ab9089")
	if not bare:c=Color("604f5d") if i==0 else Color("493d4a")
	var pts:=PackedVector2Array()
	var colors:=PackedColorArray()
	var sz:=Vector2(58,36) if bare else Vector2(59,33.5)
	var cx:=.22 if bare else .19
	var across:=smoothstep(.06,.53,l.facing) if bare else 0.
	var forward:=smoothstep(.46,.89,l.facing) if bare else 0.
	var opening:=Gait.turned_ankle(l)
	var height:=lerpf(36.,28.,across)+4.*forward
	for j in 17:
		var v:=j/16.0
		var flex:=smoothstep(.025,.63,v)
		for k in 5:
			var u:=k/4.0
			var fixed:=l.foot_origin+Vector2(u*sz.x,(v-1)*sz.y-(4.2 if bare else 0.0)).rotated(l.foot_angle)
			if across>0.:
				# The hem of a slipper pivots with the ankle. Keep the visible
				# heel in its opening as the long bare foot turns into depth.
				var back:=opening-lerpf(12.,10.,forward)
				var side:=back+u*lerpf(45.,22.,forward)
				var point:=Vector2(side,(v-1)*height-8.-forward*6.)
				fixed=fixed.lerp(l.foot_origin+point.rotated(l.foot_angle),across)
			var calf:=l.ankle+shin*(v*32-11)+shin.orthogonal()*(u-cx)*60
			pts.append(calf.lerp(fixed,flex))
			var light:=.78+.22*smoothstep(.02,.31,u)
			colors.append(Color(c*light,smoothstep(.02,.36,v)))
	strip(parts.ankle if bare else parts.foot,pts,colors,5)

func edge(pts: PackedVector2Array, start: int, stride: int) -> PackedVector2Array:
	var result := PackedVector2Array()
	for j in range(start,pts.size(),stride): result.append(pts[j])
	return result

# Clearance at each horizontal cut through the two thighs. Let the
# cloth fall past the knee, then release the tension near the hem.
func cloth_edge(y:float)->float:
	var edge:=-INF
	for leg in gait.legs:
		var h:=maxf(1.,leg.knee.y-leg.hip.y)
		var v:=clampf((y-leg.hip.y)/h,0.,1.)
		var slack:=lerpf(29.,19.,v)
		var contour:=lerpf(leg.hip.x,leg.knee.x,v)+slack
		contour-=.225*maxf(0.,y-leg.knee.y)
		edge=maxf(edge,contour)
	return edge-waist.x

func draw_skirt() -> void:
	var m := motion
	if sit>=.32:
		# Match the waistband to the exact pencil line of the illustration,
		# then lift the fabric over the forward knee as weight settles.
		var knee:=gait.legs[0].knee.lerp(gait.legs[1].knee,.5)
		var size:=Vector2.ZERO
		size.x=clampf(knee.x-waist.x+76,159,223)
		size.y=clampf(knee.y-waist.y+65,109,162)
		var seat_art:Texture2D=parts.ruby_seated if dress==0 else parts.pencil_seated
		var anchor:=Vector2(.291,.036)
		var tint:=Color("d4b7bc") if dress==0 else Color("c3bdd2")
		# Keep an opaque fabric layer throughout the transfer of weight.
		tint.a=smoothstep(.32,.482,sit)
		sprite(seat_art,waist,size,anchor,0.0,tint)
		if sit>=.61: return
	var pleats := dress==1
	var skirt: Texture2D = parts[SKIRTS[dress]]
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var knee_r: Vector2 = gait.legs[0].knee
	var knee_l: Vector2 = gait.legs[1].knee
	var span := absf(knee_r.x-knee_l.x)
	var in_front := maxf(knee_r.x,knee_l.x)
	var push := maxf(in_front-33.0,0)*0.84 + 9.0*m.crouch
	push*=1.-gait.hips_away
	var size_y := float([184,139,183,219][dress]) - 39.0*m.crouch - 0.13*push
	var wave := sin(2.0*gait.cycle+0.8)
	var close_cut:=dress==2 or dress==3
	var gait_load:=m.walk*(1.-sit)*(1.-sprint)*(1.-rear)
	var c := 8
	for j in 13:
		var t := j/12.0
		var bend := t*t*(2-t)
		var width := lerpf(168.0+(11.0 if pleats else 0.0)+12.0*m.waist,135.0+0.53*span+7.0*m.waist+0.39*push,bend)
		if dress>=2:
			width=lerpf((88.0 if dress==2 else 107.0)+25*m.waist, (89.0 if dress==2 else 112.0)+span*.5+push*.38,bend)+13.0*sin(t*PI)
		if gait.hips_away>0.:
			width = lerpf(width,176.-15.*sin(PI*t)+16.*bend,gait.hips_away)
		var left_bias := (0.518 if pleats else 0.51) + 0.07*m.crouch*(1.0-t)
		var x_shift := m.skirt * bend + 0.95*push*bend - m.crouch*17.0*sin(PI*t) + 4.5*sin(PI*t)*gait.sway
		if dress>=2: x_shift*=.72
		x_shift += (9.-8.5*sin(gait.threshold*4.*PI-.92))*gait.hips_away*bend
		x_shift-=sprint*pow(t,1.3)*(26.0+7*sin(m.clock*7.3))
		# The straight skirt and the robe have much less spare width
		# than the pleated ones. Pull the front seam, not the waistband.
		var tension:=0.
		if close_cut and t>.22:
			var cut:=.96-.025*sin(PI*t)
			var room:=x_shift+width*(cut-left_bias)-3.*sin(t*3.)
			var level:=waist.y+t*size_y-7.
			var contour:=cloth_edge(level)
			if dress==3:
				contour=.5*contour+.25*(cloth_edge(level-39.)+cloth_edge(level+39.))+3.
			var tight:=contour-room
			tension=.5*(tight+sqrt(tight*tight+25.))*smoothstep(.22,.5,t)
		for i in c:
			var s := i/float(c-1)
			var local := (s-left_bias)
			var wind := sin(m.clock*3.15+t*4.0+s*3.0)
			var depth := 1.0-absf(local)*1.4
			var base := waist+Vector2(x_shift+width*local - 3.0*sin(t*3.0) + (m.waist*10.0)*depth,t*size_y-7)
			base.x += bend*(wind*2.7 + 1.9*wave*m.walk) + 0.12*push*sin(t*PI)
			base.y += bend*(s*(1.0-s)*9.0 - (1.0-s)*7.0 - 0.18*push*s - m.walk*3.4*wave*s + wind*2.3)
			var lap:=smoothstep(.03,.94,s)
			if close_cut:
				base.x+=tension*lap
				base.y-=(.23 if dress==2 else .095)*tension*lap
			else:
				var fold:=(2.*s-1.)*sin(9.4*s+gait.cycle-.72*t)
				base.x+=fold*bend*3.3*gait_load
				base.y-=bend*gait_load*(fold*2.8+2.7*lap*push/35.)
			# Fold fabric over the thighs. The near edge wraps around the
			# knees as they rise while the waistband stays on the pelvis.
			if sit>0:
				var knee:=knee_r.lerp(knee_l,s)
				var key:=waist.lerp(knee+Vector2(6,0),t)
				var across:=Vector2(49+13*float(dress==0),0).lerp(Vector2(27,-45),smoothstep(.0,.78,t))
				key+=across*(s-.5)*2.08
				key.y+=-8+25.0*sin(PI*t)+13.0*t*t+8.0*smoothstep(.7,1,t)
				key.x+=-18*sin(t*PI)
				if dress==0:key.x+=24*(s-.5)*cos(t*PI)
				base=base.lerp(key,sit)
			if acting.gust!=0.:
				var trailing:=acting.gust*bend*(1.-.8*s)
				base-=Vector2(12.+3.*wind,5.3+1.1*wind)*trailing
			base.y-=sprint*bend*(6+6*wave+9*(1-s))
			if sprint>0:
				# Lift the front hem with the higher knee; wind pulls only
				# the trailing edge, leaving an unbroken fold over the leg.
				var front_knee:=knee_r if knee_r.x>knee_l.x else knee_l
				var ceiling:=minf(157,front_knee.y-waist.y+37)
				var needed:=maxf(0,front_knee.x-waist.x-30)
				var edge_x:=waist.x+31+needed*smoothstep(.08,.73,t)+17*sin(t*PI)+16*t
				var fold:=smoothstep(.33,1,s)*smoothstep(.06,.77,t)
				base.x=lerpf(base.x,edge_x-122*(1-s),sprint*fold)
				base.x-=smoothstep(.82,1,t)*sprint*11*s
				base.y-=maxf(0,size_y-ceiling)*pow(s,1.8)*bend*sprint*.68
				base.y+=18*sprint*bend
			elif dress==3:
				base.y-=10*(1-t)
			points.append(base)
			if dress==3:
				colors.append(Color(.76+.14*s,.83+.15*s,.94+.18*s,1))
			else: colors.append(cloth*Color(0.66+s*0.35,0.65+s*0.34,0.75+s*0.31,1))
	if sit>.28:
		for i in colors.size():
			colors[i].a=1-smoothstep(.48,.61,sit)
	strip(skirt,points,colors,c)

func draw_neck() -> void:
	var n := neck + Vector2(6-14*motion.look,-22).rotated(roll*0.5)
	var pts := PackedVector2Array([neck+Vector2(-16,10),n+Vector2(-13,0),n+Vector2(15,0),neck+Vector2(15,13)])
	draw_polygon(pts,PackedColorArray([Color("ac7864"),Color("684334"),Color("9f6957"),Color("edbd9d")]))

func draw_shirt() -> void:
	var m := motion
	var top := neck+Vector2(0,-4).rotated(roll)
	var foot := waist+Vector2(0,9)
	var front := smoothstep(.12,.32,rear) if rear>0. else smoothstep(0.36,0.65,body_turn)
	var width := chest_width+(11.0 if shirt=="sailor" else 0.0)
	for view in 2:
		if (view==1 and front<=0.0) or (view==0 and front>=1.0): continue
		var tex: Texture2D = parts[shirt+("_f" if view else "")]
		if view==1 and rear>0. and shirt=="sailor":tex=parts.sailor_back
		var pts := PackedVector2Array()
		var col := PackedColorArray()
		for j in 8:
			var t := j/7.0
			var mid := top.lerp(foot,t)
			var amount := 1.0 if view==0 else front
			var widening := width*(1.0-0.087*body_turn*t)+1.8*sin(t*PI)*m.breath
			if view==0 and shirt=="sailor": mid.x -= 9
			var side := Vector2.RIGHT.rotated(roll*(1.0-t*0.63)-.074*gait.transfer*(1.-t))
			mid.x+=15.*sin(PI*rear)*(1.-t)
			pts.append(mid-side*widening*0.5)
			pts.append(mid+side*widening*0.5)
			col.append(Color(fabric*Color("c8baba"),amount))
			col.append(Color(fabric,amount))
		if view==1 and rear>0. and shirt=="blouse":
			# Use the two fabric panels, leaving the front buttons inside.
			var w:=tex.get_width()*.5
			var h:=float(tex.get_height())
			for side in 2:
				var panel:=PackedVector2Array()
				for row in 8:
					var l:=pts[row*2]
					var r:=pts[row*2+1]
					panel.append(l.lerp(r,.5*side))
					panel.append(l.lerp(r,.5*(side+1)))
				strip(tex,panel,col,2,Rect2(w*(.075+side),.17*h,.82*w,.79*h))
		else:strip(tex,pts,col)

# Upper edge of the painted parapet, measured in stage coordinates.
static func railing(x:float)->float:
	if x<=8670.:return 501.-.53*(x-8526.)
	if x<=8750.:return 424.68-.47*(x-8670.)
	return 387.08-.29*(x-8750.)

const LEADING_FINGER:=Vector2(12.,-1.8)
var swing_tip:=Vector2.ZERO
var wrist_flex:=0.

func pose_hanging_arm():
	var m := motion
	var swing := gait.sway
	var arm_top := far_shoulder + Vector2(-1.0+6.0*m.shoulder,-10)
	var upper := -swing*0.225 + 0.081 - 0.28*m.crouch - 0.23*m.waist + 0.055*m.grip
	upper=lerpf(upper,-.067-.084*gait.sway,acting.arm_tone)+.033*acting.carriage
	upper-=rear*(.23+.092*sin(4*PI*gait.threshold))
	upper-=.155*m.catch_breath+.109*m.settle
	upper-=.23*acting.balance
	var elbow := arm_top + Vector2(0,95).rotated(upper)
	var lower := -0.145 - 0.19*cos(gait.cycle-0.38)*m.walk - 0.3*m.crouch + 0.025*m.shoulder + 0.08*m.glance + 0.017*m.breath
	lower-=.26*acting.arm_tone+.06*acting.carriage
	lower+=rear*(.17+.14*sin(4*PI*gait.threshold))
	lower+=.34*m.catch_breath+.41*m.check_low-.172*m.settle
	lower-=acting.balance*(.54+.12*sin(gait.cycle*2.-.08))
	wrist_flex=.42*m.catch_breath+.18*m.check_low-.08*m.settle+.29*acting.balance
	swing_tip=elbow+Vector2(0,106).rotated(lower)
	if acting.rail>0.:
		var edge_x:=ground_x+(38. if dress==Run.WEAR_PRIVATE else 61.)
		var y:=railing(edge_x)+6.
		if dress==Run.WEAR_PRIVATE:
			y=225.+.632*(edge_x-T.DOWN-39.)
		var local:=Vector2(edge_x-ground_x,y-T.FLOOR-gait.floor_world)/T.SIZE
		var goal:=local-LEADING_FINGER.rotated(-.43)
		var bend:=clampf(5.+.34*(201.-arm_top.distance_to(goal)),3.,21.)
		elbow=elbow.lerp(arm_top.lerp(goal,.472)+Vector2(-bend,1.1),acting.rail)
		swing_tip=swing_tip.lerp(goal,acting.rail)
		upper=(elbow-arm_top).angle()-PI*.5
		lower=(swing_tip-elbow).angle()-PI*.5
		wrist_flex=lerpf(wrist_flex,-.43-lower,acting.rail)
	far.origin=arm_top
	far.elbow=elbow
	far.upper=upper
	far.lower=lower
	far.wrist=elbow.lerp(swing_tip,.48)
	far.hand="hang"

func draw_hanging_arm() -> void:
	var tex: Texture2D = parts[shirt+"_swing"]
	var points := PackedVector2Array()
	for j in 13:
		var t := j/12.0
		var mid:=far.origin.lerp(far.elbow,t*2.) if t<.5 else far.elbow.lerp(swing_tip,t*2.-1.)
		var wrist:=smoothstep(.72,1.,t)
		mid+=Vector2(-14.,-11.)*wrist*wrist_flex*(1.-acting.rail)
		var tangent:=Vector2.RIGHT.rotated(lerpf(far.upper,far.lower,smoothstep(.37,.66,t))+wrist*wrist_flex)*21.
		points.append(mid-tangent)
		points.append(mid+tangent)
	strip(tex,points,PackedColorArray([fabric*far_tint]))

func draw_grip() -> void:
	var tex: Texture2D = parts[shirt+"_hold"]
	var m := motion
	var start := shoulder + Vector2(-3,-17).rotated(roll)
	var points := PackedVector2Array()
	for j in 11:
		var t := j/10.0
		var bend := t*t
		var mid := start+Vector2(2+6.5*m.shoulder,107*t).rotated(roll*0.86)
		mid.x += (-6.0*gait.sway + 4.3*m.shoulder + 0.46*m.purse)*bend
		mid.x -= (10.+6.*sin(PI*t))*rear + 6.*gait.transfer*bend
		var wrist:=sin(PI*t)*(m.grip+.89*flinch)
		mid+=Vector2(-4.2,-8.3)*wrist
		mid+=Vector2(-3.,-5.)*sin(PI*t)*m.grip+Vector2(6.,-.5)*m.catch_breath*bend
		mid.y += (-3.0*m.shrug+m.breath)*sin(PI*t) - 2.4*bend*m.shoulder
		var d := Vector2(38.0-m.shoulder*4.0,0).rotated(roll*0.78+0.05*gait.sway)
		# Tuck the fist out of sight around the front of the blouse.
		# The sleeve stays on the same layer throughout the turn.
		points.append(mid-d+Vector2(14.*rear,0))
		points.append(mid+d-Vector2(31.*rear,0))
	strip(tex,points,PackedColorArray([fabric]),2,Rect2(Vector2.ZERO,tex.get_size()*Vector2(1.-.39*rear,1.)))

func place_purse() -> void:
	var m := motion
	var mid := gait.hip+Vector2(-32-24.0*body_turn+m.purse,5.5 + m.walk*3.2*sin(2*gait.cycle+0.46)-16.0*m.crouch)
	mid+=Vector2(2.6,-10.5)*(m.grip+.89*flinch)
	var rot := 0.16-0.012*m.purse+0.044*sin(m.clock*3.25)
	var w := 64.0-19.0*body_turn
	mid=mid.lerp(gait.hip+Vector2(61-14*flinch,-27-10*flinch),sit)
	mid+=Vector2(-29*sprint-9*cos(gait.cycle),-9+7*sin(gait.cycle*2))*sprint
	mid.x-=hands_free*21+rear*7*sin(4*PI*gait.threshold-.62)
	mid+=Vector2(-6.,-5.)*acting.gust+Vector2(3.,-10.)*acting.wince
	var tug:=m.grip+.89*flinch+.76*acting.wince
	var grip := shoulder + Vector2(24.0-3.8*tug,23.0-7.9*tug).rotated(roll)
	grip.x-=22*rear+4.*m.grip
	grip.y-=4.3*m.grip
	# The strap slides inwards under the fingers as the bag comes up.
	var front:=neck+Vector2(27.-15.*body_turn,106.+sin(m.clock*3.)*2.).rotated(roll)
	mid+=Vector2(7.2,-1.)*acting.carriage
	mid.x-=loose_wave*(6.+3.*cos(wave*7.))
	mid+=Vector2(-12.,34.)*acting.slipping+Vector2(3.,-16.)*acting.windup
	purse_center=mid.lerp(front,acting.hug)
	var slack:=maxf(maxf(loose_wave,acting.collar),maxf(acting.brush,acting.cheek))
	grip=grip.lerp(shoulder+Vector2(16.,24.),slack)
	grip+=Vector2(-24,43)*acting.slipping+Vector2(2.,-11.)*acting.windup
	purse_grip=grip.lerp(front+Vector2(-10,-33),acting.hug)
	purse_roll=lerpf(rot,-.055+.024*sin(m.clock*3.22),acting.hug)+.19*acting.slipping
	purse_width=lerpf(w,68.,acting.hug)

func strap()->PackedVector2Array:
	var mid:=purse_center
	var w:=purse_width
	var rot:=purse_roll
	var grip:=purse_grip
	var left := mid+Vector2(-w*.42,-15).rotated(rot)
	var right := mid+Vector2(w*.42,-14).rotated(rot)
	var pivot := shoulder + Vector2(3,-13).rotated(roll)
	pivot.x-=2*rear
	pivot+=Vector2(-28.,56.)*acting.slipping
	var crest := pivot+Vector2(1,-3)
	return PackedVector2Array([left,pivot+Vector2(-8,0),crest,pivot+Vector2(13.0,0.0).rotated(roll),grip,right])

func draw_purse() -> void:
	var line:=strap()
	draw_polyline(line,Color("1e1616"),4.3,true)
	draw_polyline(line,Color("967045"),1.25,true)
	sprite(parts.bag,purse_center,Vector2(purse_width,46),Vector2(.5,.5),purse_roll,Color("d3c0ab"))

func draw_ribbon() -> void:
	var m := motion
	var pts := PackedVector2Array()
	for i in 10:
		var t := i/9.0
		var distance := 24.0*(1.0-body_turn)+19.*smoothstep(.0,.37,rear)
		var mid := neck+Vector2(distance + 14.0*t,17.0+t*102).rotated(roll*(1.0-t))
		# The knot moves with the shoulders. The loose end catches up
		# after the chest and dips again on the next step.
		var bow := (m.ribbon-m.skirt*.38)*sin(PI*t)*.35
		mid.x += m.ribbon*t*t + 9.0*m.crouch*t - 16.0*body_turn*t + bow
		mid.y -= .28*absf(m.ribbon)*t*t
		mid.y += 1.65*sin(4.1*m.clock-3.0*t)*t - 5.0*m.crouch
		var width := 13.0 + 8.0*body_turn + 4.2*t
		pts.append(mid-Vector2(width,0))
		pts.append(mid+Vector2(width,0))
	strip(parts.scarf,pts,PackedColorArray([Color(Color("ebbbbe"),1-smoothstep(.025,.285,rear))]))

func place_head():
	var m := motion
	var yaw := maxf(m.look,maxf(turn_back,sidelong))*6.0
	# Use the same keys in both directions. During a reversal the hair
	# keeps moving for a few frames after the neck has changed direction.
	var index := clampi(roundi(yaw),0,6)
	var width: float = H_WIDTH[index]
	if cropped: width=[76,75,73,68,73,75,76][index]
	var h := 84.5 + 1.5*sin(PI*m.look)
	var dir := 1.0-2.0*yaw/6.0
	var turn_arc := sin(PI*yaw/6.)
	var center := neck+Vector2(10.0*dir+11.5*m.crouch,-41.5+2.9*turn_arc+3.8*m.brake+2.0*m.shrug)
	var pace := clampf(m.head_speed*.29,-1.,1.)
	center += Vector2(1.6*pace,2.7*absf(pace)+2.2*m.drive_off)
	if not cropped:
		center.y += (.544-EYE_LINE[index])*h*.68
		center.x -= (BRIDGE[index]-.443*dir-.5)*width*.32
	var tilt := 0.020 + 0.031*sin(gait.cycle*2-0.55)*m.walk + 0.014*m.breath + 0.092*m.brake + 0.20*m.crouch
	tilt += (0.008+0.088*m.shrug-0.075*m.glance)*dir + .065*pace*dir - .046*turn_arc + fallen*0.38
	tilt+=look_down+acting.chin+nod*.16-.13*attention+.043*sprint*sin(gait.cycle*2-1.38)
	center+=Vector2(2,4)*nod+Vector2(-1,2)*fall_mass+Vector2(4,-1)*sprint
	# Let the eyes clear the shoulder on the intake. The head stays
	# behind the retreating shoulder for a beat on the way back.
	tilt+=.082*m.catch_breath-.126*m.check_low
	center+=Vector2(-5.,2.)*m.check_low+Vector2(-3.,-2.7)*m.catch_breath
	if cropped:center.x+=6.4*dir
	center.x-=9.*crown
	width-=7.*crown
	head_center=center+Vector2(2.,3.)*acting.wince+Vector2(-2.3,1.)*acting.carriage
	head_tilt=tilt+acting.tilt+.049*acting.bashful+.014*acting.shiver
	head_yaw=yaw
	head_key=index
	head_size=Vector2(width,h)

func draw_head() -> void:
	if crown<.31:
		draw_portrait()
	if crown>0.:
		draw_bob(head_center,head_tilt)
	if sweat>.01:
		for i in 5:
			var drop:=fposmod(motion.clock*1.43+.47*i,1)
			var start:=head_center+Vector2(-24+i*12,19+31*drop)
			draw_line(start,start+Vector2(-1,4),Color(.66,.83,1,sweat*(1-drop)*.75),1.24,true)

func draw_portrait() -> void:
	var m:=motion
	var yaw:=head_yaw
	var dir:=1.-2.*yaw/6.
	var center:=head_center
	var tilt:=head_tilt
	var width:=head_size.x
	var h:=head_size.y
	var index:=head_key
	var tex: Texture2D = parts[HEAD[index]]
	if index==0 or index==6:
		var view:="0" if index==0 else "5"
		if fallen>.02 and fallen<.87 or (acting.startled>.63 and blink<.2):
			tex=parts["shock"+view]
		elif blink>.23 or fallen>=.87:
			tex=parts["blink"+view]
	if cropped: tex=parts[SHORT[index]]
	elif (sprint>.23 or fall_mass>.2) and index==0: tex=parts.shock0
	elif index==3 and (wave>=0 and wave<1.81 or acting.lip>.25): tex=parts.smile
	var pts := PackedVector2Array()
	var colors := PackedColorArray()
	var sweep := yaw-index
	var adjacent := clampi(index+int(signf(sweep)),0,6)
	var guide :float= BRIDGE[index]
	var lead := clampf((m.eyes-m.look)*3.,-1.,1.)
	var nose :float= (BRIDGE[adjacent]-guide)*absf(sweep)*width*.76
	var nonprofile:=cropped or (index>0 and index<6)
	var closed:=smoothstep(.015,.73,blink) if nonprofile else 0.
	var lead_eye:=clampf(lead+acting.eyes,-1.,1.)
	var detailed:=closed>.005 or absf(lead_eye)>.041 or acting.lip>.03
	var c:=31 if closed>.005 else (23 if detailed else 15)
	var rows:=45 if closed>.005 else (23 if detailed else 15)
	var iris:Vector2=SHORT_EYES[index] if cropped else EYES[index]
	var key_y:float=SHORT_LID[index] if cropped else EYE_LINE[index]
	var offset:float=[.0,.008,.011,.0,-.011,-.008,.0][index]
	# Rows share the light, the jaw and the swept edge of the bob.
	# The eye tracks, hair arc and nose only vary between columns.
	# Sample all vertices but solve the curves once per axis.
	var fringe:=PackedFloat64Array()
	var brow:=PackedFloat64Array()
	var light:=PackedFloat64Array()
	var smile:=PackedFloat64Array()
	var locks:=.34 if cropped else 1.
	var smiling:=detailed and acting.lip>.02
	var height_steps:=float(rows-1)
	for j in rows:
		var t:=j/height_steps
		fringe.append(smoothstep(.56,1.,t))
		brow.append(smoothstep(.06,.57,t))
		light.append(edge_light*pow(1.-t,3))
		if smiling:
			smile.append(smoothstep(.55,.75,t)*(1.-smoothstep(.77,.89,t)))
	pts.resize(c*rows)
	colors.resize(c*rows)
	for i in c:
		var u:=i/float(c-1)
		if cropped and index==4:u=1.-u
		var side:float=(u-H_PIVOT[index])*width
		var distance:=absf(u-guide)
		var ridge:=1.-smoothstep(.08,.52,distance)
		var ends:=smoothstep(.13,.39,absf(u-.5)-.36*dir*(u-.5))
		var sway:=m.hair+1.5*sin(m.clock*3.9+u*3.1)
		var flutter:=sprint*(15+3*sin(m.clock*13+u))+loss*12
		if acting.gust!=0.:
			flutter+=acting.gust*(16.+3.*sin(u*9.+m.clock*11.))
		var d:=minf(absf(u-iris.x),absf(u-iris.y))
		var lid_offset:=offset*signf(u-(iris.x+iris.y)*.5)
		var horizontal:=1.-smoothstep(.066,.118,d)
		var mouth_width:=1.-smoothstep(.015,.13,distance) if smiling else 0.
		for j in rows:
			var t:=j/height_steps
			var p:=Vector2(side,(t-.5)*h)
			var bridge:=ridge*brow[j]
			p.x+=nose*bridge-1.4*lead*bridge
			# Keep the brow and cheek outlines still when only the iris moves.
			if detailed and horizontal>0.:
				var line:=t-key_y-lid_offset
				if absf(line)<.083:
					var lid:=(1.-smoothstep(.042,.083,absf(line)))*horizontal
					p.y+=(-line*.96*h+1.07-112.*d*d)*closed*lid
					p.x-=lead_eye*1.45*(1.-closed)*horizontal*(1.-smoothstep(.012,.052,absf(line)))
			if smiling and mouth_width>0. and smile[j]>0.:
				p.y+=smile[j]*mouth_width*acting.lip*clampf(15.*(t-.738),-.56,.56)
			var hair_mask:=fringe[j]*ends
			if hair_mask>0.:
				var catch:=acting.brush*hair_mask
				p.x-=catch*(5.+4.*acting.tuck)
				p.y-=catch*(5.1+2.*acting.tuck)
				p.x+=sway*hair_mask*locks
				if not cropped:
					p.x-=flutter*hair_mask
					p.y+=m.hair*dir*hair_mask*.17-.61*flutter*hair_mask
			var key:=j*c+i
			pts[key]=center+p.rotated(tilt)
			var shine:=light[j]
			colors[key]=blush*Color(.89+.14*u+shine,.89+.12*u+shine*.62,.91+.1*u+shine*.5,1)
	strip(tex,pts,colors,c)
	if closed>.34:
		for eye in [iris.x,iris.y] if index in [1,2,3,4,5] else [iris.x]:
			var rim:=PackedVector2Array()
			for k in 9:
				var d:float=(k-4)*.25
				var uv:float=eye+d*.065
				var y:=key_y+signf(eye-(iris.x+iris.y)*.5)*offset
				var bridge:=1.-smoothstep(.08,.52,absf(uv-guide))
				var point:=Vector2((uv-H_PIVOT[index])*width+(nose-1.4*lead)*bridge,(y-.5)*h+.36+.86*(1.-d*d))
				rim.append(center+point.rotated(tilt))
			draw_polyline(rim,Color(.165,.098,.071,.85*smoothstep(.42,.93,closed)),.98,true)

func draw_bob(center:Vector2,tilt:float):
	# The stud disappears behind the last locks before the back is in view.
	var index := 1 if crown<.46 else (2 if crown<.84 else 3)
	var pts := PackedVector2Array()
	var colors := PackedColorArray()
	var sway := 4.6*rear*sin(gait.threshold*4.*PI-.76)
	var sweep := 6.7*sin(crown*PI)
	var tint := Color("ebd8cd")
	var opacity := smoothstep(.05,.29,crown)
	for j in 12:
		var v:=j/11.
		for k in 5:
			var u:=k/4.
			var end:=smoothstep(.46,1.,v)
			var x:=(u-.5)*(84.-6.*crown)+end*(sway-sweep+1.82*sin(4*u+motion.clock*4.1))
			var y:=(v-.5)*(84.+6.*crown)-end*(1.+1.7*cos(PI*u+8.*gait.threshold))
			pts.append(center+Vector2(x,y).rotated(tilt*(1.-crown)+.071*gait.transfer))
			colors.append(Color(tint*(.81+.16*u+edge_light*.14),opacity))
	strip(parts["away"+str(index)],pts,colors,5)

func draw_arm(arm:Arm,tint:Color,show_hand:=true):
	# A single warped strip exchanges its left and right edges when
	# the forearm goes over the biceps. Overlap the two folds instead.
	var tex:Texture2D=parts[shirt+"_cuff"]
	var radius:=22. if dress!=3 else 28.
	var cap:=Vector2.DOWN.rotated(arm.upper)*13.
	var fold:=smoothstep(1.,2.93,absf(angle_difference(arm.lower,arm.upper)))
	var cross:=glass_cross if arm==near else 0.
	var joint:=arm.elbow-(arm.elbow-arm.origin).normalized()*cross*10.
	sleeve(tex,arm.origin-cap,joint,radius,0.,.621,fold,tint)
	var lower:=tint
	lower.a*=1.-cross
	if lower.a>.001:
		sleeve(tex,arm.elbow,arm.wrist,radius,.485,1.,fold,lower)
		if show_hand:draw_hand(arm,lower)

func sleeve(tex:Texture2D,start:Vector2,stop:Vector2,radius:float,a:float,b:float,fold:float,tint:Color):
	var pts:=PackedVector2Array()
	var colors:=PackedColorArray()
	var along:=(stop-start).normalized()
	var side:=Vector2(along.y,-along.x)
	var cuff:=a>0.
	for i in 10:
		var t:=i/9.
		var hinge:=1.-t if cuff else t
		var cover:=smoothstep(.53,1.,hinge)
		var shade:=1.-cover*fold*(.068 if cuff else .216)
		var col:=tint*Color(shade,shade,shade)
		for j in 5:
			var u:=j*.5-1.
			var offset:=cover*(12.6-12.1*u*u)
			var p:=start.lerp(stop,t)+side*u*(radius-2.6*cover)
			p+=along*offset*(-1. if cuff else 1.)
			pts.append(p)
			colors.append(col)
	strip(tex,pts,colors,5,Rect2(0,a*tex.get_height(),tex.get_width(),(b-a)*tex.get_height()))

func draw_hand(arm:Arm,tint:Color):
	var p:=arm.wrist
	var a:=arm.angle
	match arm.hand:
		"cell":
			draw_set_transform(p,a)
			draw_rect(Rect2(1,-50,19,43),Color("14121a"))
			draw_line(Vector2(1,-49),Vector2(1,-10),Color("97b2be"),2.,true)
			draw_line(Vector2(4,-49),Vector2(18,-49),Color("806961"),1.6,true)
			draw_set_transform(Vector2.ZERO)
			sprite(parts.curl,p,Vector2(25,38),Vector2(.32,.9),a,tint)
		"brush":sprite(parts.brush,p,Vector2(29,46),Vector2(.23,.91),a,tint)
		"cheek":sprite(parts.cheek,p,Vector2(24,44),Vector2(.26,.92),a,tint)
		"brace":sprite(parts.brace,p,Vector2(44,24),Vector2(.10,.21),a,tint)
		"clutch":sprite(parts.clutch,p,Vector2(23,37),Vector2(.43,.89),a,tint)
		"curl":sprite(parts.curl,p,Vector2(26,42),Vector2(.38,.9),a,tint)
		"break_fall":sprite(parts.break_fall,p,Vector2(47,33),Vector2(.09,.52),a,tint)
		"wave":sprite(parts.wave,p,Vector2(28,43),Vector2(.29,.96),a,tint)
		"run_fist":sprite(parts.run_fist,p,Vector2(49,27),Vector2(.36,.46),a,tint)
		"lap":sprite(parts.lap,p,Vector2(50,30),Vector2(.29,.24),a,tint)
		"fetch":sprite(parts.lap,p,Vector2(51,31),Vector2(.29,.28),a,Color("eee0d4"))
		_:sprite(parts.loose,p,Vector2(17.8,45),Vector2(.35,.079),a,tint)

func pose_near_arm():
	if acting.snatch>=0. and acting.snatch<1.43:
		empty_hand()
		return
	if acting.run_age>.44:
		run_for_it()
		return
	if glass_reach>=0.:
		at_glass()
		return
	if acting.collar>.002:
		check_collar()
		return
	if acting.brush+acting.cheek>.01:
		feel_face()
		return
	if loose_wave>.005:
		say_goodbye()
		return
	if sit>.028 or acting.chair>.001 or acting.hug>.018:
		reach_purse()
		return
	if acting.robe_tuck>.025 or bathing>.023:
		bathe()
		return
	if hands_free<.027 or modest>.9:
		from_strap()
		near.hand="grip"
		return
	# Only the empty hand swings on the return street.
	var a:=lerpf(.36+.04*motion.breath,.11-gait.sway*.225,hands_free)
	var b:=lerpf(-2.71,-.12-.19*cos(gait.cycle-.38)*motion.walk,hands_free)
	near.set_angles(shoulder,a,b)
	near.pose("loose",b)

func at_glass():
	# The same hand first waves from inside the frame, presses flat
	# against the silver, then falls forward over the ledge.
	from_strap()
	var hello:=Acting.envelope(wave,.015,.3,1.02,1.44)
	var lift:=maxf(hello,glass_lift)
	if lift<.005:
		near.hand="grip"
		return
	var flick:=sin((wave-.29)*11.37)*hello*(1.-glass_lift)
	var weight:=glass_reach
	var elbow:=shoulder+Vector2(-31.-5.*flick-23.*weight,64.-11.*weight)
	elbow.x+=glass_fold*(15.+21.*weight)
	var wrist:=elbow+Vector2(0,-67).rotated(-.10-.19*flick-1.33*weight)
	wrist.x+=weight*glass_fold*29.
	near.arc(elbow,wrist,lift)
	var turn:=lerpf(.38,-.2+.58*flick-.83*weight,lift)
	near.pose("clutch" if lift<.22 else ("curl" if lift<.63 or weight>.65 else "wave"),turn)

func empty_hand():
	var t:=acting.snatch
	var grab:=Acting.envelope(t,.0,.304,.428,.86)
	var palm:=Acting.envelope(t,.32,.67,.841,1.28)
	var drop:=smoothstep(.87,1.425,t)
	var spin:=1.-motion.look
	from_strap()
	var elbow:=shoulder+Vector2(-42.,44.)
	var touch:=shoulder+Vector2(-29.,-14.)
	near.arc(elbow,touch,grab)
	near.arc(shoulder+Vector2(-51.+22.*spin,55.),shoulder+Vector2(-28.+32.*spin,19.),palm)
	var hand:=lerpf(.44,-1.31,grab)
	hand=lerp_angle(hand,-.61+.86*spin,palm)
	var a:=.11-gait.sway*.225
	var b:=-.12-.19*cos(gait.cycle-.38)*motion.walk
	var rest:=shoulder+Vector2.DOWN.rotated(a)*Arm.UPPER
	near.arc(rest,rest+Vector2.DOWN.rotated(b)*Arm.LOWER,drop)
	if drop>.5:near.pose("loose",lerp_angle(hand-PI,b,drop))
	elif t<.083:near.pose("clutch",hand)
	elif t<.25 or t>.62:near.pose("curl",lerp_angle(hand,b-PI,drop))
	else:near.pose("brush",hand)

func run_for_it():
	var t:=acting.run_age
	var pump:=cos(gait.cycle-.46)*sprint
	# Keep the wrist close to the falling handle for a few frames. The
	# first swing starts with the fingers still open behind the body.
	from_strap()
	var held_elbow:=near.elbow
	var held_wrist:=near.wrist
	if hands_free<.001:
		near.pose("curl" if acting.release>.43 else "clutch",.49-.57*acting.slipping)
		return
	var a:=lerpf(.11-gait.sway*.225,.26+.82*pump,sprint)
	var b:=lerpf(-.12-.19*cos(gait.cycle-.38)*motion.walk,-1.56+.78*pump,sprint)
	var brace:=smoothstep(.015,.85,fall_mass)
	a=lerpf(a,-1.16+.16*pump,brace)
	b=lerpf(b,-1.95+.20*pump,brace)
	# A single aborted version of the goodbye at the bar. The elbow
	# leaves first and the last movement comes from the wrist.
	var echo:=sin(11.37*(t-8.57))
	a=lerpf(a,.976+.08*echo,falter)
	b=lerpf(b,-3.46+.216*echo,falter)
	near.set_angles(shoulder,a,b)
	# The forearm comes towards the camera on its way past the collar.
	# Keep the fingertips clear of the jaw, even on the return stroke.
	if falter>.001:
		var cross:=sin(PI*falter)
		near.arc(near.elbow+Vector2(-5.,-4.),near.wrist+Vector2(1.,19.),cross*cross)
	var arc:=sin(PI*hands_free)
	near.arc(held_elbow,held_wrist,1.-hands_free)
	near.arc(near.elbow+Vector2(-8.,7.)*arc,near.wrist+Vector2(7.,23.)*arc,1.)
	var touch:=acting.catch_hair
	if touch>.001:
		var blown:=smoothstep(-.07,.23,t-Run.WIG_LOSS)
		var elbow:=shoulder+Vector2(35.-68.*blown,28.-16.*blown)
		var target:=head_center+Vector2(2.-34.*blown,10.+16.*blown)
		near.arc(elbow,target+Vector2(14.,2.)*sin(PI*touch),touch)
	var rotation:=near.lower+PI*.5+.09*pump
	if acting.release>.12:
		near.pose("break_fall",lerp_angle(-.34,rotation,hands_free))
	elif touch>.005:
		near.pose("brush" if acting.fingers>.55 else "curl",
			lerp_angle(rotation+PI*.5,-.27-.49*smoothstep(-.03,.26,t-Run.WIG_LOSS),touch))
	elif falter>.047:
		var opened:=Acting.envelope(t,8.42,8.71,8.96,9.24)
		near.pose("wave" if opened>.6 else "curl",lerp_angle(rotation+PI*.5,-.22+.52*sin(11.37*(t-8.62)),opened))
	elif fall_mass>.12:
		near.pose("break_fall",rotation+.23*brace)
	elif sprint>.14:
		near.pose("run_fist",rotation)
	else:
		near.pose("loose",near.lower)

func from_strap():
	near.pin(shoulder,purse_grip+Vector2(-9,14),.65)

func say_goodbye():
	# First arc from the elbow. The wrist keeps travelling when the
	# elbow stops. Two unequal waves and a quiet return to the strap.
	from_strap()
	var lift:=loose_wave
	var base:=Acting.envelope(wave,.005,.295,1.0,1.42)
	var energy:=1.-.37*smoothstep(.47,1.02,wave)
	var swing:=sin((wave-.29)*11.37)*energy
	var flick:=sin((wave-.339)*11.37)*energy
	var elbow:=shoulder+Vector2(-59.-4.1*swing,41.+4.*cos(6.*wave))
	var wrist:=elbow+Vector2(0,-67).rotated(-.32+.26*swing)
	wrist.y-=1.*sin(wave*PI)
	near.arc(elbow,wrist,base)
	var turn:=lerpf(.58,-.16+.65*flick,lift)
	var open:=Acting.envelope(wave,.088,.31,.99,1.37)
	near.pose("clutch" if open<.18 else ("curl" if open<.7 else "wave"),turn)

func check_collar():
	from_strap()
	var flex:=acting.collar
	var tug:=acting.straighten
	var split:=4.*flex*(1.-flex)
	var elbow:=shoulder+Vector2(-22.+14.*tug,61.+5.*tug)
	var wrist:=neck+Vector2(11.+7.*tug,42.+12.*tug).rotated(roll)
	near.arc(elbow,wrist+Vector2(9.,3.)*split,flex)
	near.pose("clutch" if flex<.47 or tug>.59 else "cheek",.56-.41*flex+.26*tug*flex)

func feel_face():
	from_strap()
	var flex:=acting.brush+acting.cheek
	var swept:=acting.tuck
	var at_cheek:=acting.cheek>0.
	var low:=motion.crouch
	var contact:=Vector2(-3.-21.*swept,24.+5.*swept)
	var raise:=Vector2(38.,31.)
	var angle:=-.155-.38*swept
	if at_cheek:
		contact=Vector2(-16.+21.*swept,37.+9.*swept)+Vector2(20.,7.)*acting.lipstick
		angle=-.29-.21*swept
		raise=Vector2(24.,48.)
	elif low>.001:
		contact=contact.lerp(Vector2(15,-8),low)
		angle+=.32*low
		raise+=Vector2(6,-26)*low
	var p:=head_center+contact.rotated(head_tilt)
	var split:=flex*(1.-flex)*4.
	var elbow:=shoulder+raise+Vector2(-13.,4.)*split
	near.arc(elbow,p+Vector2(13,7)*split,flex)
	var show_fingers:=smoothstep(.1,.84,flex)
	near.pose("clutch" if flex<.11 else ("cheek" if at_cheek else "brush"),lerpf(.51,angle,show_fingers))

func bathe():
	from_strap()
	var shield:=bathing*(1.-acting.robe_tuck)
	var flow:=acting.stretch
	var elbow:=shoulder+Vector2(59.-9.*acting.wince,12.+18.*flow)
	var wrist:=head_center+Vector2(-3.+10.*flow,18.+10.*flow)
	near.arc(elbow+Vector2(29.,19.)*sin(PI*shield),wrist+Vector2(8.,1.)*sin(PI*shield),shield)
	near.arc(shoulder+Vector2(-12.,61.),neck+Vector2(12.,37.),acting.robe_tuck)
	near.pose("clutch" if shield<.33 else "brush",lerpf(.5,-.63+.47*flow,shield))

func reach_purse():
	# Let go of the strap, put the heel of the hand down on the wood,
	# and brush the bag on the way back. The wrist rises over the rim,
	# including on a reversal part way down into the seat.
	var rest:=acting.chair
	var lap:=smoothstep(.025,.85,sit)*(1.-acting.hug)
	var target:=purse_grip+Vector2(-9,14)
	target=target.lerp(purse_center+Vector2(-19,-14),lap)
	target.x+=sin(PI*lap)*17.
	if rest>0.:
		target=target.lerp(acting.palm-Vector2(15,8),rest)
		target.y-=sin(PI*rest)*20.
	var plane:=lerpf(.65,.84,lap)-.26*rest
	near.pin(shoulder,target,plane)
	var open:=maxf(smoothstep(.03,.63,lap),smoothstep(.0,.7,rest))
	var angle:=.56+open*.94-rest*.19
	if open<.18:near.pose("clutch",angle)
	elif open<.47:near.pose("curl",angle)
	else:near.pose("brace",angle-1.27)

func fetch_angles()->Vector2:
	# Lead with the wrist, then settle the bent fingertips on the handle.
	var arc:=Vector2(-9,-42)*sin(PI*fetch) if ground_x==Run.VANITY else Vector2.ZERO
	var d:=handle_target-Vector2(28,16)+arc-far_shoulder
	return Arm.aim(d)

func pose_far_arm():
	if reading<=.001 and sprint<.0001 and sit<.001 and reach<.0001 and modest<=0 and bathing<.001 and hands_free<.0001 and acting.fold_in<.001:
		pose_hanging_arm()
		return
	var m:=motion
	var pump:=-cos(gait.cycle-.46)*sprint
	var a:=.09-gait.sway*.225-.22*m.waist
	var b:=-.145-.19*cos(gait.cycle-.38)*m.walk
	a=lerpf(a,.22+.93*pump,sprint)+.48*fall_mass
	b=lerpf(b,-1.54+.75*pump,sprint)+.38*fall_mass
	a=lerpf(a,-.18,sit)
	b=lerpf(b,-.98,sit)
	if fetch>0:
		var angles:=fetch_angles()
		a=lerpf(a,angles.x,fetch)
		b=lerpf(b,angles.y,smoothstep(0,.90,fetch))
	var shield:=bathing*(1.-acting.robe_tuck*.87)
	a=lerpf(a,-1.62+.13*sin(m.clock*2.03),shield)
	b=lerpf(b,-3.88+.19*cos(m.clock*2.03),shield)
	if reading>0.:
		a=lerpf(a,-.49+.022*sin(m.clock*2.),reading)
		b=lerpf(b,-2.53+.033*sin(m.clock*2.7),reading)
	far.set_angles(far_shoulder,a,b)
	if acting.fold_in>0.:
		var curve:=sin(PI*acting.fold_in)
		far.arc(far_shoulder+Vector2(13,68),far_shoulder+Vector2(-27,19),acting.fold_in)
		far.arc(far.elbow+Vector2(26.,-25.)*curve,far.wrist-Vector2(24.,13.)*curve,1.)
		b=far.lower
	if acting.brace>0.:
		var target:=far.wrist.lerp(acting.palm-Vector2(34,0),acting.brace)
		var hub:=far.elbow
		far.pin(far_shoulder,target,lerpf(.85,.67,acting.brace))
		far.arc(hub,far.wrist,1.-smoothstep(.02,.91,acting.brace))
		far.pose("break_fall",lerp_angle(-.78,-.04,acting.brace))
	elif reading>.17:
		far.pose("cell",.24+(b+2.53)*.66)
	elif fetch>.10:
		far.pose("fetch",lerpf(b+PI*.5,0,fetch))
	elif fall_mass>.19:
		far.pose("break_fall",b+PI*.5-.13)
	elif sprint>.14:
		far.pose("run_fist",b+PI*.5)
	elif sit>.25:
		far.pose("lap",b+1.14)
	else:
		far.pose("loose",b-.28*reach)
