extends RefCounted
## Rotate around the runner. The solver and collision clock stay side-on;
## horizontal travel recedes into depth, lateral offsets open up to camera.
const Run=preload("res://scripts/journey.gd")
const T=Run.T
const TURN=preload("res://art/reel/turn.png")
const BACK=preload("res://art/reel/back.png")
const CROP=preload("res://art/reel/crop_angle.png")
const NAPE=preload("res://art/reel/crop.png")
const KEY=preload("res://art/reel/master.png")
const DOOR=preload("res://art/reel/latch.png")
const Arm=preload("res://scripts/puppet_arm.gd")

static func orbit(t:float)->float:
	return smoothstep(3.36,5.69,t)

static func arrival(t:float)->float:
	return smoothstep(13.26,18.14,t)

static func foot(t:float)->Vector2:
	var u:=orbit(t)
	return Vector2(677.-60.*u+49.*arrival(t),622.-36.*u-8.*arrival(t))

static func zoom(t:float)->float:
	return 1.+.096*orbit(t)-.24*arrival(t)

static func view_angle(t:float)->float:
	return orbit(t)*(.81+.32*arrival(t))

static func ground(v:Vector2,side:float,t:float)->Vector2:
	var a:=view_angle(t)
	var depth:=v.x*sin(a)-side*cos(a)*orbit(t)
	var point:=Vector2(v.x*cos(a)+side*sin(a),v.y-.51*depth)
	return point/clampf(1.+depth*.00049,.69,1.4)

static func dropped(p:Vector2,r:Run,side:float)->Vector2:
	var relative:=p-Vector2(r.x,T.FLOOR)
	return Vector2(r.x,foot(r.age).y)+ground(relative,side,r.age)*zoom(r.age)

static func threshold(t:float)->Rect2:
	var near:=arrival(t)
	var approach:=smoothstep(4.3,13.8,t)
	var h:=164.+47.*approach+265.*near
	var center:=Vector2(1630.-528.*orbit(t)-146.*approach-130.*near,178.+24.*approach+127.*near)
	return Rect2(center-Vector2(.26,.5)*h,Vector2(.52,1.)*h)

static func light(v,tex:Texture2D,p:Vector2,size:Vector2,c:Color):
	v.draw_texture_rect(tex,Rect2(p-size*.5,size),false,c)

static func corridor(v,r:Run,cx:float):
	var u:=orbit(r.age)
	if u==0.:return
	var frame:=threshold(r.age)
	frame.position.x+=cx
	var sill:=Vector2(frame.get_center().x,frame.end.y)
	var tip:=Vector2(r.x-270.,740.)
	var fan:=PackedVector2Array()
	var colors:=PackedColorArray()
	for j in 14:
		var f:=j/13.
		var p:=sill.lerp(tip,f)
		for k in 11:
			var s:=k*.2-1.
			fan.append(p+Vector2(s*(frame.size.x*.48+293.*f),0.))
			colors.append(Color(.99,.72,.46,u*(.59-.13*f)*(1.-.57*f)*pow(maxf(0.,1.-s*s),1.4)))
	v.strip(v.props.glow,fan,colors,11,Rect2(v.props.glow.get_size()*.32,v.props.glow.get_size()*.36))
	v.draw_rect(frame.grow(7),Color("221813"))
	v.draw_rect(frame.grow(5),Color("7e6142"),false,2.)
	v.draw_texture_rect(DOOR,frame,false)
	v.draw_line(Vector2(frame.position.x,frame.end.y),frame.end,Color("fff0c4"),2.5)
	light(v,v.props.glow,sill,Vector2(frame.size.x*2.37,55),Color(1.,.72,.42,.75))
	light(v,v.props.glow,sill,Vector2(433,260),Color(1.,.72,.42,.2))
	for i in 54:
		var b:=fposmod(i*4.138+.066*r.clock,1.)
		var p:=sill.lerp(tip,b)+Vector2(189*sin(i*32.6+r.clock*.33),-85.-113.*cos(7.44*i+.23*r.clock))
		v.draw_circle(p,1.+.56*sin(i),Color(1.,.83,.56,.34*pow(cos(i+r.clock*.88),2)))
	var base:=Vector2(r.x,foot(r.age).y)
	light(v,v.props.glow,base,Vector2(212,48),Color(.025,.012,.016,.9*u))
	v.draw_polygon(PackedVector2Array([base+Vector2(-13,-4),base+Vector2(13,2),base+Vector2(-111,180),base+Vector2(-317,164)]),
		PackedColorArray([Color(0,0,0,.8*u),Color(0,0,0,.8*u),Color(0,0,0,0),Color(0,0,0,0)]))

# Capture the same limbs on every frame without changing the pose used by
# dropped items. Never accumulate rotations across pause/resume or skipped draws.
static func pose(a,t:float,has_key:bool):
	var u:=orbit(t)
	var end:=arrival(t)
	var sprint:float=a.sprint
	var stride:float=a.gait.sway
	var turn:float=a.motion.look
	var body:Vector2=a.waist
	var legs:Array=a.gait.legs
	var old:=[]
	for i in 2:
		var l=legs[i]
		var side:float=1.-i*2.
		old.append([l.hip,l.knee,l.ankle,l.foot_origin,l.contact,l.foot_angle])
		l.hip=ground(l.hip,side*21.,t)
		l.knee=ground(l.knee,side*22.,t)
		l.ankle=ground(l.ankle,side*23.,t)
		l.contact=ground(l.contact,side*23.,t)
		l.foot_angle-=u*.24
		l.foot_origin=l.ankle-Vector2(15,-17.2-11.8*a.gait.soles[i]).rotated(l.foot_angle)
	for i in [1,0]:a.draw_leg(i)
	a.waist=ground(body,0,t)
	a.draw_skirt()
	a.waist=body
	for i in 2:
		var l=legs[i]
		var b:Array=old[i]
		l.hip=b[0];l.knee=b[1];l.ankle=b[2];l.foot_origin=b[3];l.contact=b[4];l.foot_angle=b[5]
	var hip:=ground(body,0,t)
	var neck:Vector2=ground(a.neck,0,t)+Vector2(7.*u,-4.*u)
	var lift:=smoothstep(16.97,17.88,t)
	var cloth:=Color("fff0dc")
	var hand:Vector2
	for i in [1,0]:
		var side:float=1.-i*2.
		var old_arm=a.near if i==0 else a.far
		var arm:=Arm.new()
		var origin:Vector2=neck+Vector2(side*(37.+stride*4.),19.+side*6.)
		arm.origin=old_arm.origin.lerp(origin,u)
		var elbow:=ground(old_arm.elbow,side*60.,t)
		var wrist:=ground(old_arm.wrist,side*59.,t)
		if i==0:
			var reach:=maxf(lift,.83*smoothstep(.05,.7,a.fall_mass))
			elbow=elbow.lerp(arm.origin+Vector2(48,25),reach)
			var latch:=threshold(t)
			var goal:=(latch.position+latch.size*Vector2(.18,.48)-foot(t))/(zoom(t)*T.SIZE)
			wrist=wrist.lerp(arm.origin+Vector2(97,-18),reach)
			wrist=wrist.lerp(goal+Vector2(-11,21),lift)
		arm.arc(elbow,wrist,1.)
		arm.pose(old_arm.hand,old_arm.angle)
		if i==0 and lift>.12:arm.pose("clutch",-.12)
		if i==0:hand=wrist
		if i==0 and has_key and t>4. and a.acting.catch_hair<.1:
			var p:=wrist+Vector2(7,4)
			a.sprite(KEY,p,Vector2(15,39),Vector2(.5,.28),-.34+.2*stride,Color("ffe9bc"))
		a.draw_arm(arm,cloth if i==0 else Color("d1b49b"))
		if i==1:
			var width:=lerpf(83.,117.+9.*end,u)
			var tex:Texture2D=a.parts.blouse if u<.25 else TURN if end<.55 else BACK
			var pts:=PackedVector2Array()
			var col:=PackedColorArray()
			for j in 10:
				var f:=j/9.
				var c:=neck.lerp(hip,f)+Vector2(0,-4.+12.*f)
				var cross:=Vector2(width*.5,5.*u).rotated(a.roll*(1.-f)*.48)
				pts.append(c-cross)
				pts.append(c+cross)
				col.append(Color("b69384"))
				col.append(Color("ffe6c5"))
			a.strip(tex,pts,col)
	if has_key and t>4.:
		light(a,preload("res://art/props/glow.png"),hand,Vector2(71,47),Color(1.,.67,.14,.27+.09*sin(8.*t)))
	var head:Vector2=ground(a.head_center,0.,t)+Vector2(2.*u,1.*u)
	a.draw_line(neck,head,Color("986446"),23.,true)
	var yaw:=u*(.69+.31*end)-turn*1.62
	var angle:float=a.head_tilt+.078*stride*sprint-.10*u
	if yaw<.15:
		var center:Vector2=a.head_center
		a.head_center=head
		a.draw_portrait()
		a.head_center=center
	else:
		var size:=Vector2(79.,89.) if a.cropped else Vector2(91.,101.)
		var face:Texture2D
		if a.cropped:face=NAPE if yaw>.86 else CROP
		else:face=a.parts.away1 if yaw<.46 else a.parts.away2 if yaw<.85 else a.parts.away3
		a.sprite(face,head,size,Vector2(.51,.45),angle,Color("ffdfba"))
