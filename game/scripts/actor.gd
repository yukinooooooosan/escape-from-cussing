extends "res://scripts/mesh_art.gd"
## Adult protagonist. Geometry is authored at 500 px height, then scaled
## into the 720p stage. The character always keeps a rightward foothold.
const T = preload("res://scripts/terrain.gd")
const Gait = preload("res://scripts/gait.gd")
const Motion = preload("res://scripts/motion.gd")
const PART = "res://art/actor/"
const HEAD = ["head0","head1","head2","head3","leftquarter","head4","head5"]
const H_PIVOT = [0.44,0.46,0.49,0.51,0.51,0.54,0.56]
const H_WIDTH = [96,95,91,90,91,95,96]
const JACKETS:=["blouse","sailor","blouse","velvet","knit","blouse"]
const SKIRTS:=["ruby","navy","plaid","lace","navy","floral"]
const PALETTE := [
	[Color("efe6e4"),Color("dcbdca")], # cream / bordeaux
	[Color("d4e1fd"),Color("e6ebff")], # midnight sailor
	[Color("b9cede"),Color("cad3da")], # smoke / check
	[Color("fff5df"),Color("edf2ee")], # peacock velvet
	[Color("fbe1de"),Color("b4bfda")], # mulberry cardigan
	[Color("e7c0c7"),Color("fff9ed")]  # dusty rose / brocade
]
var gait := Gait.new()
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


func _ready() -> void:
	scale = Vector2.ONE*T.SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["blink0","blink5","shock0","shock5","leftquarter","smile","head0","head1","head2","head3","head4","head5","sailor","blouse","sailor_f","blouse_f","sailor_hold","blouse_hold","sailor_swing","blouse_swing","bag","bag_f","scarf","ruby","navy","pump","shoe","silk","bow","pin","clasp","plaid","lace","floral","velvet","velvet_f","velvet_hold","velvet_swing","knit","knit_f","knit_hold","knit_swing"]:
		parts[n] = load(PART+n+".png")
	pose()

func pose() -> void:
	var m := motion
	gait.place(ground_x,m.walk,m.heel,m.crouch,m.waist,m.breath,m.brake)
	body_turn = m.shoulder
	fabric = PALETTE[dress][0]
	cloth = PALETTE[dress][1]
	shirt = JACKETS[dress]
	# Lean into a step, counter-rotate the shoulders and drop into cover.
	var swing := gait.sway
	var inhale := -m.breath*(1.35-0.52*m.walk)
	roll = 0.063 + 0.035*m.walk + 0.024*swing + 0.011*m.breath + 0.082*m.brake - 0.156*m.shoulder + (0.73+0.22*(1.0-m.walk))*m.crouch + fallen*0.33
	waist = gait.hip + Vector2(1.2*swing,-46).rotated(roll*0.46)
	neck = waist + Vector2(0,-109.0+inhale).rotated(roll) + Vector2(-7.0*m.shoulder,0)
	chest_width = 80.0 + 43.0*m.shoulder + 2.0*m.breath
	shoulder = neck + Vector2(-10 - 33*m.shoulder - 6*swing,21.5 + 2.3*swing + inhale - 4*m.shrug).rotated(roll)
	far_shoulder = neck + Vector2(2 + 41*m.shoulder + 6*swing,22 - 2*swing + inhale).rotated(roll)
	blink = pow(maxf(0.0,cos(m.clock*1.47+0.5*sin(m.clock*1.1)-2.97)),462.0)
	queue_redraw()

func _draw() -> void:
	if parts.is_empty(): return
	var shadow := Color(0.02,0.017,0.023,0.24)
	for i in 2:
		var l: Gait.Leg = gait.legs[i]
		var floor_pos := Vector2(l.foot_origin.x+31.0,(T.height(ground_x+(l.foot_origin.x+31.0)*T.SIZE)-gait.floor_world)/T.SIZE)
		var lift := maxf(0,floor_pos.y-l.contact.y)
		ellipse(floor_pos+Vector2(0,1.3),Vector2(44+0.2*lift,4.1),Color(shadow,(0.22+0.31*l.weight)/(1+lift*0.08)))
	draw_leg(1)
	draw_leg(0)
	draw_hanging_arm()
	draw_skirt()
	draw_neck()
	draw_shirt()
	draw_purse()
	if shirt=="sailor": draw_ribbon()
	if dress==2:
		var tie_x:=26.0*(1.0-body_turn)
		var bow:=neck+Vector2(tie_x,15.5).rotated(roll)
		sprite(parts.bow,bow,Vector2(24+21*body_turn,52),Vector2(.5,.18),roll-.021*motion.ribbon,Color("cbc7e0"))
	draw_grip()
	draw_head()
	if show_bones:
		for i in 2:
			var leg: Gait.Leg = gait.legs[i]
			draw_polyline(PackedVector2Array([leg.hip,leg.knee,leg.ankle,leg.contact]),Color.CYAN,1.5)
			for p in [leg.hip,leg.knee,leg.ankle,leg.contact]: draw_circle(p,3,Color.YELLOW)
		draw_polyline(PackedVector2Array([gait.hip,waist,neck,shoulder]),Color.PINK,1.7)

func draw_leg(i: int) -> void:
	var l: Gait.Leg = gait.legs[i]
	var tones := Color("a8a3af") if i==0 else Color("74707d")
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
		colors.append(tones*Color("a09398"))
		colors.append(tones*(1.0+edge_light*0.20))
	strip(parts.silk,points,colors)
	draw_polyline(edge(points,1,2),Color(0.73,0.45,0.32,0.10+edge_light*0.26),0.98,true)
	var shoe := "pump" if motion.heel>0.5 else "shoe"
	var shoe_h := 31.0+9.0*motion.heel
	var width := 64.0 if T.stair(ground_x+(l.foot_origin.x+31.0)*T.SIZE) else 69.0
	sprite(parts[shoe],l.foot_origin,Vector2(width,shoe_h),Vector2(0,1),l.foot_angle,Color("c2b7b8") if i==0 else Color("88818b"))

func edge(pts: PackedVector2Array, start: int, stride: int) -> PackedVector2Array:
	var result := PackedVector2Array()
	for j in range(start,pts.size(),stride): result.append(pts[j])
	return result

func draw_skirt() -> void:
	var m := motion
	var pleats := dress==1 or dress==3 or dress==4
	var skirt: Texture2D = parts[SKIRTS[dress]]
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var knee_r: Vector2 = gait.legs[0].knee
	var knee_l: Vector2 = gait.legs[1].knee
	var span := absf(knee_r.x-knee_l.x)
	var in_front := maxf(knee_r.x,knee_l.x)
	var push := maxf(in_front-33.0,0)*0.84 + 9.0*m.crouch
	var size_y := float([184,188,174,189,182,213][dress]) - 39.0*m.crouch - 0.13*push
	var wave := sin(2.0*gait.cycle+0.8)
	var c := 8
	for j in 13:
		var t := j/12.0
		var bend := t*t*(2-t)
		var width := lerpf(168.0+(21.0 if pleats else 0.0)+12.0*m.waist,135.0+0.53*span+7.0*m.waist+0.39*push,bend)
		var left_bias := (0.518 if pleats else 0.51) + 0.07*m.crouch*(1.0-t)
		var x_shift := m.skirt * bend + 0.95*push*bend - m.crouch*17.0*sin(PI*t) + 4.5*sin(PI*t)*gait.sway
		for i in c:
			var s := i/float(c-1)
			var local := (s-left_bias)
			var wind := sin(m.clock*3.15+t*4.0+s*3.0)
			var depth := 1.0-absf(local)*1.4
			var base := waist+Vector2(x_shift+width*local - 3.0*sin(t*3.0) + (m.waist*10.0)*depth,t*size_y-7)
			base.x += bend*(wind*2.7 + 1.9*wave*m.walk) + 0.12*push*sin(t*PI)
			base.y += bend*(s*(1.0-s)*9.0 - (1.0-s)*7.0 - 0.18*push*s - m.walk*3.4*wave*s + wind*2.3)
			points.append(base)
			colors.append(cloth*Color(0.66+s*0.35,0.65+s*0.34,0.75+s*0.31,1))
	strip(skirt,points,colors,c)

func draw_neck() -> void:
	var n := neck + Vector2(6-14*motion.look,-22).rotated(roll*0.5)
	var pts := PackedVector2Array([neck+Vector2(-16,10),n+Vector2(-13,0),n+Vector2(15,0),neck+Vector2(15,13)])
	draw_polygon(pts,PackedColorArray([Color("ac7864"),Color("684334"),Color("9f6957"),Color("edbd9d")]))

func draw_shirt() -> void:
	var m := motion
	var top := neck+Vector2(0,-4).rotated(roll)
	var foot := waist+Vector2(0,9)
	var front := smoothstep(0.36,0.65,body_turn)
	var width := chest_width+(11.0 if shirt=="sailor" else 0.0)
	for view in 2:
		if (view==1 and front<=0.0) or (view==0 and front>=1.0): continue
		var tex: Texture2D = parts[shirt+("_f" if view else "")]
		var pts := PackedVector2Array()
		var col := PackedColorArray()
		for j in 8:
			var t := j/7.0
			var mid := top.lerp(foot,t)
			var amount := 1.0 if view==0 else front
			var widening := width*(1.0-0.087*body_turn*t)+1.8*sin(t*PI)*m.breath
			if view==0 and shirt=="sailor": mid.x -= 9
			var side := Vector2.RIGHT.rotated(roll*(1.0-t*0.63))
			pts.append(mid-side*widening*0.5)
			pts.append(mid+side*widening*0.5)
			col.append(Color(fabric*Color("c8baba"),amount))
			col.append(Color(fabric,amount))
		strip(tex,pts,col)

func draw_hanging_arm() -> void:
	var m := motion
	var swing := gait.sway
	var tex: Texture2D = parts[shirt+"_swing"]
	var arm_top := far_shoulder + Vector2(-1.0+6.0*m.shoulder,-10)
	var upper := -swing*0.225 + 0.081 - 0.28*m.crouch - 0.23*m.waist + 0.055*m.grip
	var elbow := arm_top + Vector2(0,95).rotated(upper)
	var lower := -0.145 - 0.19*cos(gait.cycle-0.38)*m.walk - 0.3*m.crouch + 0.025*m.shoulder + 0.08*m.glance + 0.017*m.breath
	var tip := elbow + Vector2(0,106).rotated(lower)
	var points := PackedVector2Array()
	for j in 13:
		var t := j/12.0
		var mid := arm_top.lerp(elbow,t*2.0) if t<0.5 else elbow.lerp(tip,t*2-1)
		var tangent := Vector2.RIGHT.rotated(lerpf(upper,lower,smoothstep(0.37,0.66,t)))*21.0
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
		var wrist:=sin(PI*t)*m.grip
		mid+=Vector2(-4.2,-8.3)*wrist
		mid.y += (-3.0*m.shrug+m.breath)*sin(PI*t) - 2.4*bend*m.shoulder
		var d := Vector2(38.0-m.shoulder*4.0,0).rotated(roll*0.78+0.05*gait.sway)
		points.append(mid-d)
		points.append(mid+d)
	strip(tex,points,PackedColorArray([fabric]))

func draw_purse() -> void:
	var m := motion
	var mid := gait.hip+Vector2(-32-24.0*body_turn+m.purse,5.5 + m.walk*3.2*sin(2*gait.cycle+0.46)-16.0*m.crouch)
	mid+=Vector2(2.6,-10.5)*m.grip
	var pivot := shoulder + Vector2(3,-13).rotated(roll)
	var rot := 0.16-0.012*m.purse+0.044*sin(m.clock*3.25)
	var w := 64.0-19.0*body_turn
	var clasp:=dress in [3,5]
	var left := mid+Vector2(-w*.42,-15).rotated(rot)
	var right := mid+Vector2(w*.42,-14).rotated(rot)
	if clasp:
		left=mid+Vector2(-w*.12,-10).rotated(rot)
		right=mid+Vector2(w*.21,-14).rotated(rot)
	var grip := shoulder + Vector2(24.0-3.8*m.grip,23.0-7.9*m.grip).rotated(roll)
	var crest := pivot+Vector2(1,-3)
	for pair in [[left,pivot+Vector2(-8,0)],[right,grip],[pivot+Vector2(-8,0),crest],[crest,pivot+Vector2(13.0,0.0).rotated(roll)],[pivot+Vector2(13.0,0.0).rotated(roll),grip]]:
		draw_line(pair[0],pair[1],Color("1e1616"),4.3,true)
		draw_line(pair[0],pair[1],Color("967045"),1.25,true)
	sprite(parts.clasp if clasp else parts.bag,mid,Vector2(w-8 if clasp else w,54 if clasp else 46),Vector2(0.5,0.5),rot,Color("d3c0ab"))

func draw_ribbon() -> void:
	var m := motion
	var pts := PackedVector2Array()
	for i in 10:
		var t := i/9.0
		var distance := 24.0*(1.0-body_turn)
		var mid := neck+Vector2(distance + 14.0*t,17.0+t*102).rotated(roll*(1.0-t))
		mid.x += m.ribbon*t*t + 9.0*m.crouch*t - 16.0*body_turn*t
		mid.y += 1.65*sin(4.1*m.clock-3.0*t)*t - 5.0*m.crouch
		var width := 13.0 + 8.0*body_turn + 4.2*t
		pts.append(mid-Vector2(width,0))
		pts.append(mid+Vector2(width,0))
	strip(parts.scarf,pts,PackedColorArray([Color("ebbbbe")]))

func draw_head() -> void:
	var m := motion
	var yaw := m.look*6.0
	var index := clampi(roundi(yaw),0,6)
	var tex: Texture2D = parts[HEAD[index]]
	if index==0 or index==6:
		var side:="0" if index==0 else "5"
		if fallen>.02 and fallen<.87:
			tex=parts["shock"+side]
		elif blink>.23 or fallen>=.87:
			tex=parts["blink"+side]
	var width: float = H_WIDTH[index]
	var h := 84.5 + 1.5*sin(PI*m.look)
	var dir := 1.0-2.0*m.look
	var center := neck+Vector2(10.0*dir+11.5*m.crouch,-41.5+2.9*sin(PI*m.look)+3.8*m.brake+2.0*m.shrug)
	var tilt := 0.020 + 0.031*sin(gait.cycle*2-0.55)*m.walk + 0.014*m.breath + 0.092*m.brake + 0.20*m.crouch
	tilt += (0.008+0.088*m.shrug-0.075*m.glance)*dir - 0.095*sin(PI*m.look) + fallen*0.38
	var pts := PackedVector2Array()
	var colors := PackedColorArray()
	var c := 9
	for j in 11:
		var t := j/10.0
		for i in c:
			var u := i/float(c-1)
			var side: float = (u-H_PIVOT[index])*width
			var hair_mask := smoothstep(0.56,1,t)*smoothstep(0.13,0.39,absf(u-0.5)-0.18*dir*(u-0.5)*2.0)
			var p := Vector2(side,(t-0.5)*h)
			# Shift features by a few pixels within a drawing. Keep the
			# contour and the ears stable while the gaze leads the chin.
			p.x -= (11.6*(yaw-index) + 2.1*(m.eyes-m.look))*sin(u*PI)*smoothstep(.09,.72,t)
			p.x += m.hair*hair_mask + 1.5*sin(m.clock*3.9+u*3.1)*hair_mask
			p.y += m.hair*dir*hair_mask*0.17
			pts.append(center+p.rotated(tilt))
			var shine := edge_light*pow(1.0-t,3)
			colors.append(blush*Color(0.89+0.14*u+shine,0.89+0.12*u+shine*0.62,0.91+0.1*u+shine*0.5,1))
	strip(tex,pts,colors,c)
	if dress in [3,5]:
		var side:=smoothstep(.18,.56,m.look)
		var band:=center+Vector2(-14.0-13.0*side,-6.5+m.hair*.21).rotated(tilt)
		sprite(parts.pin,band,Vector2(32-16*side,14),Vector2(.45,.51),tilt-.255,Color(1,1,1,1-smoothstep(.41,.63,m.look)))
