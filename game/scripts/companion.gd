extends RefCounted
## The greeting at the counter, the print in the theatre and the last
## stool are the same performance. Trace one stationary lap and lift
## only the far hand. Each of the three portraits keeps the same neck.
const View=preload("res://scripts/mesh_art.gd")
const Acting=preload("res://scripts/performance.gd")
const SIZE=Vector2(194,469)
const LAP:=[Vector2(0,101),Vector2(113,101),Vector2(123,140),
	Vector2(118,157),Vector2(111,189),Vector2(102,211),Vector2(116,230),
	Vector2(194,231),Vector2(194,469),Vector2(0,469)]
const HAND:=[Vector2(129,61),Vector2(172,61),Vector2(172,125),
	Vector2(153,128),Vector2(132,126),Vector2(129,114)]
const SLEEVE:=[Vector2(114,159),Vector2(131,143),Vector2(133,116),
	Vector2(148,116),Vector2(151,142),Vector2(159,177),Vector2(148,206),
	Vector2(119,205),Vector2(115,188)]

static func patch(view:View,image:Texture2D,outline:Array,base:Vector2,
		source:Vector2,angle:float,tint:Color,scale:=Vector2.ONE):
	var p:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for q:Vector2 in outline:
		p.append(base+((q-source)*scale).rotated(angle))
		uv.append(q/image.get_size())
	view.draw_polygon(p,PackedColorArray([tint]),uv,image)

static func draw(view:View,people:Dictionary,paper:Dictionary,root:Vector2,
		h:float,t:float,ask:float,answer:float,amount:float,film:=false):
	var s:=h/SIZE.y
	view.draw_set_transform(root,0.,Vector2.ONE*s)
	var tint:=Color(Color.WHITE if film else Color("efcfa8"),amount)
	var guest:Texture2D=people.friend2
	var call:=smoothstep(.0,.53,ask)*(1.-smoothstep(-.08,.33,answer))
	var elbow_up:=Acting.envelope(answer,-.12,.27,2.01,2.84)
	var rise:=Acting.envelope(answer,-.036,.34,1.91,2.75)
	var open:=Acting.envelope(answer,.035,.32,1.87,2.63)
	var dip:=exp(-pow((answer-.82)/.214,2))
	var shoulder:=Vector2(1.52*sin(t*1.64)+6.*call,1.81*cos(t*2.06)+1.4*call)
	shoulder+=Vector2(13.,6.)*dip+Vector2(4.2,-3.1)*elbow_up
	# The far sleeve rises from below her near wrist. When she answers,
	# only the fingers follow the second, smaller flick of the hand.
	var stroke:=sin(10.3*(answer-.16))*(1.-.5*smoothstep(.58,1.54,answer))
	var lead:=sin(10.3*(answer-.09))
	var base:=Vector2(-97.,-469.)
	var elbow:=base+shoulder*.76+Vector2(96.+41.*elbow_up,191.-5.*elbow_up)
	var forearm:=lerpf(2.64,.059+.126*lead,rise)
	var length:=lerpf(.72,1.,rise)
	var wrist:=elbow+Vector2(4.,-67.*length).rotated(forearm)
	var wave:=lerpf(1.74,.03+.36*stroke,open)
	# The sleeve seam hides under the obi. Both contours are pinned to
	# the corner of the cuff so the dark floral fabric follows the elbow.
	var sleeve:Texture2D=people.friend0
	var cap:=base+shoulder+Vector2(108.,140.)
	var p0:=PackedVector2Array([cap+Vector2(-18,-17),cap+Vector2(2,-9),cap+Vector2(12,4),
		elbow+Vector2(13.,-7.),elbow+Vector2(12.,9.),elbow+Vector2(-3.,19.),
		elbow+Vector2(-19.,8.),cap+Vector2(-23.,18.)])
	var u0:=PackedVector2Array([Vector2(89,128),Vector2(107,125),Vector2(115,139),
		Vector2(126,191),Vector2(129,210),Vector2(119,217),Vector2(94,225),Vector2(85,167)])
	for i in u0.size():u0[i]/=sleeve.get_size()
	view.draw_polygon(p0,PackedColorArray([tint]),u0,sleeve)
	var color:=tint*Color("f8f6f4")
	patch(view,guest,SLEEVE,elbow,Vector2(137,187),forearm,color,Vector2(1.,length))
	if open>.68:
		patch(view,guest,HAND,wrist,Vector2(141,120),wave,tint)
	else:
		var kind:="curl" if open>.19 else "clutch"
		var size:=Vector2(31,46) if open>.19 else Vector2(24,37)
		var art:Texture2D=paper[kind]
		patch(view,art,[Vector2.ZERO,Vector2(art.get_width(),0),
			art.get_size(),Vector2(0,art.get_height())],wrist,art.get_size()*Vector2(.38,.86),
			wave,tint*Color("ffede0"),size/art.get_size())
	var p:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for q:Vector2 in LAP:
		p.append(base+q+shoulder*(1.-smoothstep(109,255,q.y)))
		uv.append(q/SIZE)
	view.draw_polygon(p,PackedColorArray([tint]),uv,guest)
	# Her eyes only close on the smile. One short open syllable and a
	# second after a pause, with the same earring as a registration mark.
	var talking:=ask>=0. and (ask<.25 or (ask>.31 and ask<.69) or (ask>.78 and ask<1.21))
	var id:=2 if answer>.13 and answer<1.81 else (1 if talking and answer<0. else 0)
	var portrait:Texture2D=people["friend"+str(id)]
	var top:=Vector2(77.,104.) if id==2 else Vector2(78.,106.)
	var tilt:=.129*dip-.092*call+.038*rise+.016*cos(t*1.69)
	var pin:=base+Vector2(77.,104.)+shoulder
	patch(view,portrait,[Vector2(23,0),Vector2(128,0),Vector2(128,103),
		Vector2(94,112),Vector2(61,105),Vector2(23,95)],pin,top,tilt,tint)
	view.draw_set_transform(Vector2.ZERO)
