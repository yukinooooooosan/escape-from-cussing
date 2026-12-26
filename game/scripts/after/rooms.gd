extends RefCounted
## Reuse the three rooms from the scrolling stage at their original scale.
const FONT=preload("res://ui/inscription.otf")
const GLASS=Rect2(31,98,246,450)
# She steps closer to the pane. Keep the head just larger than in the solo
# shot and put the waist above the same band of steam (screens.gd, glass).
const SHADOW_SCALE:=.79
const WAIST:=Vector2(151,419)
const SHADOW_ORIGIN:=Vector2(183,371)-WAIST*SHADOW_SCALE
const PEOPLE:=[Rect2(0,32,571,940),Rect2(574,71,439,901),Rect2(1072,71,450,901)]
const STALL=Rect2(663,180,186,367)

static func stall(v,early:bool):
	var t:float=v.t
	var wc:Texture2D=v.stage.plates[10]
	v.draw_texture(wc,Vector2.ZERO,Color("aac7bf"))
	var strike:=1.72 if early else 1.82
	var shake:=t-strike
	var force:float=exp(-pow(shake/.13,2))+.56*exp(-pow((t-3.35)/.08,2)) if early else exp(-pow(shake/.07,2))
	var shut:=smoothstep(1.32,1.71,t) if early else 1.
	var left:=STALL.position.x+76.*(1.-shut)+6.*sin(73.*t)*force
	v.draw_rect(STALL.grow(-1),Color("0a1511"))
	v.draw_rect(Rect2(left-4.,180.,4.,367.),Color("283b32"))
	v.draw_texture_rect_region(wc,Rect2(left,180.,STALL.end.x-left,367.),STALL,Color("aac7bf"))
	# The tiny green window is the same indicator as the playable room.
	for i in 3:
		var x:=394.+277.*i
		if i==1:x+=left-663.
		var locked:bool=i!=1 or t>=(2.19 if early else 1.82)
		var c:=Color("bf4a3a") if locked else Color("76e5be")
		v.draw_rect(Rect2(x-3.,341,14,10),Color("382b25"))
		v.draw_rect(Rect2(x-1.,343,10,6),c)
		v.glow(Vector2(x+4,346),Vector2(49,31),Color(c,.22))
	if t>=strike:
		var sign:=Vector2(760.,274.)+Vector2(2.4*sin(t*41.)*force,1.)
		var angle:=.045*sin((t-strike)*22.)*exp(-3.*(t-strike))
		v.draw_set_transform(sign,angle)
		v.draw_rect(Rect2(-47,-20,94,40),Color("582a22"))
		v.draw_rect(Rect2(-45,-18,90,36),Color("aa745e"),false,1.5)
		v.draw_string(FONT,Vector2(-45,8),"使用中",HORIZONTAL_ALIGNMENT_CENTER,90,23,Color("e8d6b4"))
		v.draw_set_transform(Vector2.ZERO)
	# Shoes stay inside the opening. A different pair crosses the mirror
	# on the late route, just as it does during the successful escape.
	var crossing:=smoothstep(1.19,2.56,t)
	var stranger=v.stage.stranger
	for side in [-1.,1.]:
		var step:=smoothstep(1.6+side*.23,2.51+side*.23,t)
		var away:=smoothstep(2.91+side*.18,3.58+side*.18,t) if not early else 0.
		var at:=Vector2(757.+float(side)*(26.+12.*step),568.+10.*step-4.*away)
		var alpha:=crossing*(1.-away)
		v.glow(at,Vector2(79,41),Color(.002,.01,.012,.9*alpha))
		var pants:Texture2D=stranger.pants
		var stripe:=Rect2(Vector2(0,.65)*pants.get_size(),Vector2(1,.35)*pants.get_size())
		v.draw_texture_rect_region(pants,Rect2(at.x-14,546,26,at.y-553),stripe,Color(.39,.5,.47,alpha))
		v.draw_set_transform(at,-.15*sin(PI*step),Vector2(side,1.))
		v.draw_texture_rect(stranger.boot,Rect2(-20.,-17.,43.,19.),false,Color(.78,.84,.77,alpha))
		v.draw_set_transform(Vector2.ZERO)
	if not early:
		var in_mirror:=smoothstep(1.37,2.25,t)*(1.-smoothstep(3.4,3.54,t))
		var face:=Vector2(195.+34.*crossing,304.-12.*crossing)
		v.draw_texture_rect_region(stranger.shirt,Rect2(face+Vector2(-35,26),Vector2(70,36)),Rect2(Vector2.ZERO,stranger.shirt.get_size()*Vector2(1,.3)),Color(.32,.45,.41,.7*in_mirror))
		v.sprite(stranger.mask,face,Vector2(63,84),Vector2(.5,.5),.04,Color(.51,.67,.58,.76*in_mirror))
	else:
		for x in [481.,1027.]:
			v.glow(Vector2(x,559),Vector2(313,157),Color(.0,.016,.023,.63*smoothstep(2.5,3.6,t)))
	for i in 2:
		var fall:=smoothstep(1.99+i*.73,2.44+i*.73,t) if not early else (1. if i==0 else smoothstep(2.39,2.91,t))
		if fall<=0.:continue
		var p:=Vector2(751.+(i*2.-1.)*(26.+59.*fall),551.+(88.+i*19.)*fall-18.*sin(fall*PI))
		var w:=155. if i==0 else 123.
		var h:float=(49.+8.*i)*fall
		v.glow(p+Vector2(0,h*.25),Vector2(w*1.5,h),Color(.015,.016,.014,.88))
		v.draw_set_transform(p,(.19 if i else -.09)*(2.-fall))
		v.draw_texture_rect_region(v.art.items,Rect2(-w*.5,-h*.5,w,h),Rect2(i*836.,470,836,470),Color("b3bfb0"))
		v.draw_set_transform(Vector2.ZERO)
	var flicker:float=exp(-pow((t-3.5)/.05,2))+.55*exp(-pow((t-3.67)/.04,2))
	v.draw_rect(v.FULL,Color(.004,.026,.024,.13+.36*flicker))
	for x in [615,1132]:
		v.glow(Vector2(x,30),Vector2(691,287),Color(.56,1.,.93,.23-.2*flicker))
	v.glow(Vector2(762,647),Vector2(630,197),Color(.46,.89,.87,.1))

static func shadow(v,index:int,top:Vector2,hip:Vector2,alpha:float,blur:float,press:float):
	if alpha<=0.:return
	var rear:=index==0
	var width:=207. if rear else 168.
	var waist:=.70 if rear else .581
	for i in 9:
		var d:=Vector2.from_angle(i*2.4)*sqrt(i/8.)*blur
		var pts:=PackedVector2Array()
		var light:=PackedColorArray()
		for j in 19:
			var f:=j/18.
			var grip:=smoothstep(.38,waist,f)
			var center:=lerpf(top.x,hip.x,grip)
			var y:=lerpf(top.y,hip.y,f/waist) if f<waist else hip.y+148.*(f-waist)/(1.-waist)
			# Nine overlapping layers darken the glass. Fade them together
			# from the moving waist, well before the legs reach the frame.
			var density:=1.-smoothstep(-12.,108.,y-hip.y)
			var offset:=1.-smoothstep(waist,1.,f)
			for k in 9:
				var u:=k/8.-.5
				var x:=center+width*u
				var value:=y
				if not rear:
					# Palms stay against the glass as the shoulders rise and fall.
					var fixed:=press*smoothstep(.23,.38,absf(u))*(1.-smoothstep(.37,.54,f))
					value=lerpf(y,223.+338.*f,fixed)
				pts.append(Vector2(x,value)+d*offset*(1.-.35*grip))
				light.append(Color(0.,.007,.018,alpha*.112*density))
		v.strip(v.art.silhouettes,pts,light,9,PEOPLE[index])

static func grasp(v,hip:Vector2,side:float,amount:float):
	# The outer edge of each hand overlaps the corresponding wrist.
	var palm:=hip+Vector2(side*(50.-8.*amount),1.)
	# Offset, taper and soften the fingers in the same pane as the two bodies.
	for i in 6:
		var d:=Vector2.from_angle(i*2.4)*sqrt(i/5.)*1.65
		v.draw_set_transform(SHADOW_ORIGIN+(palm+d)*SHADOW_SCALE,side*(.18+.045*side),Vector2(side,1.)*SHADOW_SCALE)
		var shade:=Color(.0,.002,.007,.205*amount)
		v.draw_line(Vector2(13,-10),Vector2.ZERO,shade,16.,true)
		v.draw_circle(Vector2.ZERO,10.,shade)
		v.draw_line(Vector2(2,-5),Vector2(-10,-14),shade,5.,true)
		for j in 4:
			var a:=Vector2(-5.,-7.+j*4.5)
			var end:=a+Vector2(-14.-5.*sin(j*1.25),3.+j*.48)
			var mid:=a.lerp(end,.56)+Vector2(0,1.4)
			v.draw_line(a,mid,shade,4.9,true)
			v.draw_line(mid,end,shade,3.7,true)
			v.draw_circle(end,1.76,shade)
	v.draw_set_transform(Vector2.ZERO)

static func hotel(v):
	var t:float=v.t
	var plate:Texture2D=v.stage.plates[15]
	v.draw_texture(plate,Vector2.ZERO,Color("dfc9c6"))
	for lamp in [685.,1054.]:
		var warm:=.43-.34*smoothstep(3.36,3.57,t)
		v.glow(Vector2(lamp,365),Vector2(410,470),Color(1.,.56,.27,warm))
	v.glow(Vector2(849,550),Vector2(387,106),Color(0.,0.,0.,.77))
	v.draw_texture_rect_region(v.art.items,Rect2(685,460,312,143),Rect2(0,0,836,469),Color("e0c2bc"))
	v.draw_texture_rect_region(v.art.items,Rect2(918,590,164,76),Rect2(836,0,836,469),Color("cdb8a0"))
	var press:=smoothstep(2.04,2.32,t)
	var turn:=smoothstep(3.43,3.59,t)
	var approach:=smoothstep(1.25,2.6,t)
	var pulse:=(t-1.32)*TAU
	var rear:=sin(pulse/1.34)
	var front:=sin(pulse/1.56-.56)
	var hip:=WAIST+Vector2(2.1*sin(t*1.45),5.6*front+2.6*rear)
	var back:=Vector2(166.+4.*cos(t*1.74),148.+8.5*rear+7.*approach)
	var near:=Vector2(145.+2.7*sin(t*2.),221.+8.6*front+5.*press)
	v.glow(Vector2(154,271),Vector2(433,558),Color(.62,.85,1.,.68))
	v.draw_set_transform(SHADOW_ORIGIN,0.,Vector2.ONE*SHADOW_SCALE)
	shadow(v,0,back,hip,.49+.29*approach,10.-4.*approach,press)
	shadow(v,1,near,hip,1.04*(1.-turn),5.-3.6*press,press)
	shadow(v,2,near,hip,1.04*turn,1.4,press)
	v.glow(hip,Vector2(190,118),Color(.19,.31,.39,.26))
	for side in [-1.,1.]:grasp(v,hip,side,approach)
	v.draw_texture_rect_region(plate,GLASS,GLASS,Color(.86,1.,1.,.21))
	v.glow(Vector2(212,419),Vector2(495,218),Color(.69,.87,.98,.17))
	for j in 68:
		var top:=fposmod(j*74.+t*(23.+fposmod(j*93.,57.)),393.)
		var x:=44.+fposmod(j*137.83,457.)
		var q:=Vector2(x,112.+top)
		v.draw_line(q,q+Vector2(.3,7.+j%19),Color(.81,.94,1.,.09+.065*sin(j*8.)),1.)
		v.ellipse(q+Vector2(.3,7.+j%19),Vector2(.95,1.75),Color(.78,.92,1.,.21))
	v.draw_rect(v.FULL,Color(.03,.004,.025,.08+.18*smoothstep(3.36,3.57,t)))

static func salon(v):
	var t:float=v.t
	var plate:Texture2D=v.stage.plates[17]
	var pull:=smoothstep(1.1,4.63,t)
	var dim:=.24-.172*pull
	# Enlarge the floor mirror at the center of the same fitting room.
	v.draw_texture_rect(plate,Rect2(-339,-98,1697,929),false,Color(dim,dim*.82,dim*.8))
	var size:=Vector2(316,586)+Vector2(9,9)*pull
	var stand:=Rect2(Vector2(640,640)-Vector2(size.x*.5,size.y),size)
	v.glow(Vector2(640,603),Vector2(870,317),Color(.92,.59,.4,.29))
	# Fade the white wall outside the rolled metal trim into the dark set.
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	var uv:=PackedVector2Array()
	var ids:=PackedInt32Array()
	for j in 33:
		var f:=j/32.
		for i in 23:
			var u:=i/22.
			var corner:=Vector2(maxf(.13-minf(u,1.-u),0.),maxf(.066-f,0.)*2.).length()
			var a:float=smoothstep(.0,.048,minf(u,1.-u))*smoothstep(.0,.033,f)*(1.-smoothstep(.96,1.,f))
			a*=1.-smoothstep(.094,.145,corner)
			points.append(stand.position+Vector2(u,f)*stand.size)
			colors.append(Color(.91,.74,.67,a))
			uv.append((Vector2(628,93)+Vector2(u*223,f*502))/plate.get_size())
			var k:=j*23+i
			if i<22 and j<32:ids.append_array([k,k+1,k+23,k+23,k+1,k+24])
	RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(),ids,points,colors,uv,[],[],plate.get_rid())
	var pane:=stand.grow_individual(-31,-29,-31,-48)
	v.draw_rect(pane,Color(.17,.067,.056,.75))
	v.glow(pane.get_center(),Vector2(392,634),Color(1.,.58,.31,.45))
	for i in 2:
		var blend:=smoothstep(2.69,2.92,t)
		var opacity:=blend if i==1 else 1.-blend
		if opacity<=0.:continue
		var src:=Rect2(802. if i==1 else 157.,0,533,1024)
		var h:=557.+5.*pull+sin(2.1*t)
		var w:=h*src.size.aspect()
		v.glow(Vector2(640,651),Vector2(w*1.36,54),Color(.01,.01,.02,.62*opacity))
		v.draw_texture_rect_region(v.art.twin,Rect2(640.-w*.5,657.-h,w,h),src,Color(1.,.93,.89,opacity))
		v.draw_set_transform(Vector2(640.,657.),0.,Vector2(1,-1))
		v.draw_texture_rect_region(v.art.twin,Rect2(-w*.5,-h,w,h),src,Color(.87,.64,.45,.19*opacity))
		v.draw_set_transform(Vector2.ZERO)
	var blink:=exp(-pow((t-2.8)/.087,2))
	v.draw_rect(v.FULL,Color(.018,.009,.012,.94*blink))
	for j in 15:
		var y:=fposmod(j*112.3-t*14.,540.)
		v.draw_circle(Vector2(476.+fposmod(64.9*j+sin(2*t+j)*9.,330.),y+72.),1.1,Color(.97,.85,.7,.25))
