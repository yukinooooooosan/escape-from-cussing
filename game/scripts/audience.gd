extends RefCounted
## Landmarks in the painted drawings. Tilt, gaze and the neck pivot share
## one transform. The spectators' hands stay where they rest on their knees.
const EYES:=[
	[Vector2(60,38),Vector2(78,32)],
	[Vector2(50,39),Vector2(61,42)],
	[Vector2(68,38),Vector2(89,38)],
	[Vector2(46,43),Vector2(60,44)],
	[Vector2(112,43)]
]
const NECK:=[Vector2(82,69),Vector2(90,80),Vector2(78,68),Vector2(88,78),Vector2(83,74)]
const PROFILE:=[0,-1,0,-1,1]
const RISING:=[Vector2(52,44),Vector2(58,42),Vector2(26,40),Vector2(48,46),
	Vector2(44,39),Vector2(65,45),Vector2(42,48),Vector2(70,56)]

static func target(stage)->Vector2:
	var actor=stage.actor
	var facing:float=1.-actor.head_yaw/3.
	return actor.transform*(actor.head_center+Vector2(18.*facing,2.).rotated(actor.head_tilt))

# A narrow lower lid in the projector light, a dark pupil pressed right
# up against the lid. Nothing blinks once the chair springs back.
static func eye(view,p:Vector2,gaze:Vector2,amount:float,width:float,angle:float):
	if amount<.01:return
	var u:=Vector2.RIGHT.rotated(angle)
	var v:=Vector2.DOWN.rotated(angle)
	var w:=width*.5
	var iris:=p+u*gaze.x*w*.47+v*clampf(gaze.y*1.42,-.85,.55)
	var lid:=PackedVector2Array([p-u*w,p-u*w*.5-v*2.1,p+u*w*.33-v*2.45,p+u*w,p+u*w*.35+v*1.87,p-u*w*.45+v*1.69])
	view.draw_colored_polygon(lid,Color(.87,.82,.71,.85*amount))
	view.draw_circle(iris,minf(2.22,w*.51),Color(.062,.037,.029,amount),true,-1,true)
	view.draw_polyline(lid.slice(0,4),Color(.07,.038,.03,amount*.85),1.37,true)
	view.draw_circle(iris+Vector2(-.65,-.32),.64,Color(1,.94,.86,amount*.92),true,-1,true)

# Bow the front of a face around its centreline as it turns. Map the
# eye sockets through the same surface so the eyes stay under the brows.
static func yaw(x:float,centre:float,turn:float)->float:
	return turn*9.5*maxf(0,1.-absf(x-centre)/30.)

static func seated(view,id:int,base:Vector2,size:Vector2,angle:float,tint:Color,lock:float):
	var tex:Texture2D=view.people["crowd"+str(id)]
	if lock<=0:
		view.sprite(tex,base,size,Vector2(.5,1),angle,tint)
		return
	var scale:=size/tex.get_size()
	var origin:=base-Vector2(size.x*.5,size.y).rotated(angle)
	var local:=Transform2D(angle,scale,0,origin)
	var neck:Vector2=NECK[id]
	var delta:=local.affine_inverse()*target(view.stage)-neck+Vector2(0,37)
	var gaze:=delta/Vector2(108,130)
	gaze/=sqrt(1+gaze.length_squared())
	var side:int=PROFILE[id]
	var reverse:bool=side!=0 and gaze.x*side<0 and lock>.46
	var sign_x:float=-1. if reverse else 1.
	var vertical:=clampf(delta.y/100,-1.,1.)
	var lift:=lock*(7.-vertical*5)
	var turn:=lock*gaze.x
	var pitch:=turn*(.31*vertical+.045)+lock*(.23 if id==0 else 0.)
	var yaw_turn:=turn if side==0 else 0.
	var centre:=70. if id==0 else 79.
	var displacement:=Vector2((19 if side==0 else 11)*turn,-lift)
	var light:=tint.lerp(Color(1,.96,.89,tint.a),lock*.37)
	var top:=Transform2D(pitch,Vector2(sign_x*(1-.085*absf(turn)),1),0,neck+displacement)
	top.origin-=top.basis_xform(neck)
	# The first strip is rigid through the eyes. Blend into the jacket
	# below the chin. The lower half always samples the original pose.
	var pts:=PackedVector2Array()
	var colors:=PackedColorArray()
	var stop:=neck.y+49
	for j in 13:
		var y:=stop*j/12.
		var loose:=smoothstep(neck.y-14,stop-2,y)
		for k in 9:
			var x:=tex.get_width()*k/8.
			var p:=Vector2(x+yaw(x,centre,yaw_turn)*smoothstep(0,26,y),y)
			var fixed:=Vector2(tex.get_width()-x if reverse else x,y)
			# Straighten the shoulders before the lower, stationary strip.
			var shoulder:=maxf(loose,smoothstep(28,75,absf(x-neck.x))*smoothstep(28,80,y))
			pts.append(local*((top*p).lerp(fixed,shoulder)))
			var shade:=light.lerp(tint,shoulder)
			if reverse:shade.a*=1-smoothstep(neck.y+1,stop-6,y)
			colors.append(shade)
	# Blend only inside the shirt when the profile changes sides, so
	# mismatched sleeve seams never jump across a spectator's elbows.
	view.draw_set_transform_matrix(local)
	var start:=neck.y if reverse else stop
	var body:=Rect2(0,start,tex.get_width(),tex.get_height()-start)
	view.draw_texture_rect_region(tex,body,body,tint)
	view.draw_set_transform(Vector2.ZERO)
	view.strip(tex,pts,colors,9,Rect2(0,0,tex.get_width(),stop))
	view.draw_set_transform_matrix(local*top)
	gaze.x*=sign_x
	for i in EYES[id].size():
		var short_eye:bool=side<0 and i==0
		var socket:Vector2=EYES[id][i]
		socket.x+=yaw(socket.x,centre,yaw_turn)
		var width:=7. if short_eye else 11.5
		if side==0:width*=1.-.28*maxf(0,turn*(i*2.-1.))
		eye(view,socket,gaze,lock*tint.a,width,-.31 if id==0 else -.06*side)
	view.draw_set_transform(Vector2.ZERO)
