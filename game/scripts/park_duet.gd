extends RefCounted
## A background encounter. The animation reads only the park clock.
const Sheet=preload("res://art/park_duet.png")
const Art=preload("res://scripts/mesh_art.gd")
const PERIOD:=4.8
const X:=8308.
const Mask=preload("res://art/people/shade_mask.png")
const Bob=preload("res://art/actor/short3.png")
const SOLES:=1524.
const HANDS:=[Rect2(730,850,267,203),Rect2(730,1064,249,191),Rect2(730,1283,230,173)]
const PALM:=[Vector2(45,108),Vector2(45,105),Vector2(45,99)]

static func envelope(t:float,begin:float,close:float,rest:float,end:float)->float:
	return smoothstep(begin,close,t)*(1.-smoothstep(rest,end,t))

static func park(v:Art,clock:float,alpha:float,returned:bool):
	var feet:=Vector2(X,577.)
	v.ellipse(feet+Vector2(0.,-1.),Vector2(67,7),Color(.018,.018,.023,.59*alpha))
	v.ellipse(feet+Vector2(6.,-3.),Vector2(54,4.5),Color(.009,.01,.018,.74*alpha))
	if returned:
		# On the next walk their bodies are still. Only the faces have turned.
		paint(v,feet,313.,.34,Color(.62,.65,.79,alpha))
		var rise:=1.13*sin(clock*2.)
		v.sprite(Mask,feet+Vector2(-7,-282+rise),Vector2(46,61),Vector2(.5,.5),-.09,Color(1,1,1,alpha))
		v.sprite(Bob,feet+Vector2(27,-268-rise),Vector2(45,55),Vector2(.5,.5),.14,Color(.73,.66,.72,alpha))
	else:paint(v,feet,313.,clock,Color(.86,.88,.98,alpha))

static func paint(v:Art,feet:Vector2,height:float,clock:float,tint:=Color.WHITE):
	var t:=fposmod(clock,PERIOD)
	var phase:=TAU*t/PERIOD
	# The second squeeze is shorter, with a slow release and a breath.
	var press:=envelope(t,.24,.82,.98,1.58)+.91*envelope(t,1.74,2.18,2.31,3.19)
	var follow:=envelope(t,.39,.98,1.13,1.81)+.85*envelope(t,1.89,2.38,2.49,3.46)
	var weight:=sin(phase-.56)
	var lift:=sin(phase*2.-.53)
	var scale_factor:=height/SOLES
	var base:=feet-Vector2(352.,SOLES)*scale_factor
	v.draw_set_transform(base,0.,Vector2.ONE*scale_factor)
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	# One shared contact at the lips. Ankles stay planted as the pelvis,
	# shoulders and back knee answer the change in stance at different rates.
	for j in 39:
		var y:=1536.*j/38.
		var chest:=1.-smoothstep(320.,820.,y)
		var lean:=envelope(y,10.,164.,735.,1402.)
		var hips:=envelope(y,370.,646.,781.,1084.)
		var bend:=envelope(y,812.,1002.,1065.,1430.)
		for k in 18:
			var x:=40.+640.*k/17.
			var partner:=smoothstep(296.,419.,x)
			var delta:=Vector2(9.*weight*lean,-6.*lift*chest)
			delta+=Vector2(10.,-6.)*chest*weight
			delta+=Vector2(10.*(1.-partner)-19.*partner,-8.*partner)*hips*follow
			delta+=Vector2(-12.,-5.)*bend*partner*sin(phase-.85)
			var grip:=hips*smoothstep(430.,565.,x)*press
			delta+=Vector2(-11.,-18.)*grip
			delta.y+=partner*smoothstep(524.,635.,x)*smoothstep(1190.,1420.,y)*(-14.*follow)
			points.append(Vector2(x,y)+delta)
			colors.append(tint.darkened(.11*grip))
	v.strip(Sheet,points,colors,18,Rect2(40,0,640,1536))
	var shoulder:=Vector2(221.+19.*weight,304.-5.*lift-6.*weight)
	var wrist:=Vector2(407.+8.*weight+27.*press-14.*follow,737.-67.*press-8.*follow+13.*sin(phase+.52))
	# Solve for the lower elbow, retaining a little give in the fabric.
	var span:=wrist-shoulder
	var travel:=span.length()
	var along:=(342.*342.-244.*244.+travel*travel)/(2.*travel)
	var elbow:=shoulder+span.normalized()*along+span.normalized().rotated(PI*.5)*sqrt(maxf(0.,342.*342.-along*along))
	var roll:=(wrist-elbow).angle()
	var grip_angle:=roll*.48-.11-.18*press
	# The fingers close slightly later than the movement of the wrist.
	var fingers:=envelope(t,.38,.89,1.05,1.55)+envelope(t,1.88,2.28,2.39,3.05)
	var index:=0 if fingers<.26 else 1 if fingers<.75 else 2
	# Keep the knuckles moving through the two changes of drawing.
	var hand_scale:=Vector2(.66+.065*index-.13*fingers,.656)
	var hand:Rect2=HANDS[index]
	var anchor:Vector2=PALM[index]
	for shadow in [true,false]:
		var offset:=Vector2(3.,11.) if shadow else Vector2.ZERO
		var color:=Color(.06,.025,.02,.42*tint.a) if shadow else tint
		v.draw_set_transform(base+(wrist+offset)*scale_factor,grip_angle,hand_scale*scale_factor)
		v.draw_texture_rect_region(Sheet,Rect2(-anchor,hand.size),hand,color)
	# The sleeve covers the hand's attachment point at every wrist angle.
	v.draw_set_transform(base+elbow*scale_factor,roll-PI*.5,Vector2(scale_factor*.91,scale_factor*.842))
	v.draw_texture_rect_region(Sheet,Rect2(-80.,-58.,147.,372.),Rect2(747.,459.,147.,372.),tint)
	v.draw_set_transform(base+shoulder*scale_factor,(elbow-shoulder).angle()-PI*.5,Vector2(scale_factor*.86,scale_factor*1.23))
	# Taper the overlapping edge of the upper sleeve into the elbow.
	var edge:=PackedVector2Array([Vector2(-91,-73),Vector2(89,-73),Vector2(89,184),Vector2(69,216),Vector2(55,238),Vector2(47,269),Vector2(22,289),Vector2(2,294),Vector2(-29,288),Vector2(-91,251)])
	var uv:=PackedVector2Array()
	for p in edge:uv.append((p+Vector2(803,155))/Sheet.get_size())
	v.draw_polygon(edge,PackedColorArray([tint]),uv,Sheet)
	v.draw_set_transform(Vector2.ZERO)
