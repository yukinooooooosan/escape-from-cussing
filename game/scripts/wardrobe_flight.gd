extends RefCounted
## A bag, two pumps and a wig. The support pose stops following her
## at the instant of release. Everything below uses world coordinates.
const Actor=preload("res://scripts/actor.gd")
const Run=preload("res://scripts/journey.gd")
const T=Run.T
const View=preload("res://scripts/mesh_art.gd")
var bag_time:=-1.
var wig_time:=-1.
var bag:=Vector2.ZERO
var bag_size:=Vector2.ZERO
var bag_tilt:=0.
var line:=PackedVector2Array()
var wig:=Vector2.ZERO
var wig_tilt:=0.

func capture(item:StringName,run:Run):
	# No need to keep a second character or to wait for a viewport.
	# This off-tree pose never allocates textures or updates the story.
	var pose:=Actor.new()
	pose.act(run)
	var root:=Vector2(run.x,T.FLOOR)
	if item==&"bag":
		bag_time=run.age
		bag=root+pose.purse_center*T.SIZE
		bag_size=Vector2(pose.purse_width,46.)*T.SIZE
		bag_tilt=pose.purse_roll
		line=pose.strap()
		for i in line.size():
			line[i]=((line[i]-pose.purse_center)*T.SIZE).rotated(-bag_tilt)
	elif item==&"wig":
		wig_time=run.age
		wig_tilt=pose.head_tilt
		wig=root+(pose.head_center+Vector2(-13.,-5.).rotated(wig_tilt))*T.SIZE
	pose.free()

func draw(view:View,run:Run,paper:Dictionary):
	if run.no_bag and not run.memory.stolen and bag_time>=0.:
		var u:=run.age-bag_time
		if u>=0. and u<=2.38:falling_bag(view,paper.bag,u)
	for i in run.fallen_shoes.size():
		var u:=maxf(0,run.age-(Run.HEEL_LOSS if i==0 else Run.OTHER_LOSS))
		if u<2.5:falling_shoe(view,paper.pump,run.fallen_shoes[i],i,u)
	if run.no_hairpiece and wig_time>=0.:
		var u:=run.age-wig_time
		if u>=0. and u<2.6:falling_hair(view,paper.wig,u)

static func touchdown(h:float,speed:float,g:float)->float:
	return (-speed+sqrt(speed*speed+4.*g*maxf(.0,h)))/(2.*g)

func falling_bag(view:View,tex:Texture2D,u:float):
	var y:=T.FLOOR-bag_size.y*.5
	var t:=touchdown(y-bag.y,105.,508.)
	var v:=maxf(.0,u-t)
	var bounce:=absf(sin(15.*v))*exp(-6.2*v)
	var twist:=bag_tilt+2.42*minf(u,t)
	twist=lerp_angle(twist,PI*.5,smoothstep(.0,.28,v))
	twist-=.32*bounce
	var p:=bag+Vector2(-67.*(minf(u,t)+.16*(1.-exp(-8.*v))),minf(u*(105.+508.*u),y-bag.y))
	p.y-=18.*bounce+6.4*smoothstep(t-.07,t,u)
	var path:=PackedVector2Array()
	# Each end is stitched to the bag. The top of the loop stays
	# aloft briefly, twists, then collapses beside it on impact.
	var fold:=smoothstep(.0,.26,v)
	for i in line.size():
		var q:=line[i]
		if i>0 and i<line.size()-1:
			var f:=float(i)/float(line.size()-1)
			var belly:=sin(PI*f)
			var tip:=Vector2(21.*(2.*f-1.)-18.*belly,-9.-belly*(74.-44.*fold))
			tip.x+=belly*(11.*sin(12.*u+1.4*f)-9.*fold)
			q=q.lerp(tip,smoothstep(.03,.29+.075*belly,u))
		var point:=p+q.rotated(twist)
		point.y=minf(T.FLOOR-1.4,point.y)
		path.append(point)
	var shade:=.94*smoothstep(.56,2.38,u)
	view.draw_polyline(path,Color("1e1616").darkened(shade),4.3*T.SIZE,true)
	view.draw_polyline(path,Color("967045").darkened(shade),1.25*T.SIZE,true)
	view.sprite(tex,p,bag_size,Vector2(.5,.5),twist,Color("c3a990").darkened(shade))

func falling_shoe(view:View,tex:Texture2D,origin:Vector3,i:int,u:float):
	var vy:=-183.0 if i==0 else -160.0
	var y:=T.FLOOR-20.*T.SIZE
	var t:=touchdown(y-origin.y,vy,546.)
	var v:=maxf(0,u-t)
	var bounce:=absf(sin(13.12*v))*exp(-5.3*v)
	var drift:=-144.0*(minf(t,u)+.14*(1.0-exp(-7*v)))
	var p:=Vector2(origin.x+drift,minf(y,origin.y+vy*u+546*u*u)-25.*bounce)
	var rot:=origin.z+(-8.4 if i==0 else 6.42)*(minf(u,t)+.075*(1.0-exp(-13*v)))
	rot=lerp_angle(rot,-PI if i==0 else TAU,smoothstep(.0,.31,v))
	rot+=bounce*(-.26 if i==0 else .21)
	# Let the heel or toe touch the ground first during the rebound.
	var rim:=maxf(Vector2(-25.,20.).rotated(rot).y,Vector2(26.,20.).rotated(rot).y)
	rim=maxf(rim,Vector2(-22.,-20.).rotated(rot).y)
	p.y=minf(p.y,T.FLOOR-rim*T.SIZE)
	var color:=(Color("aea2a3") if i==0 else Color("dbcbbe")).lerp(Color("fff1dd"),smoothstep(.0,.12,u))
	color=color.darkened(.91*smoothstep(.66,2.4,u))
	view.sprite(tex,p,Vector2(69,40)*T.SIZE,Vector2(.5,.5),rot,color)

func falling_hair(view:View,tex:Texture2D,u:float):
	var y:=T.FLOOR-17.
	var t:=touchdown(y-wig.y,-187.,452.)
	var v:=maxf(.0,u-t)
	var p:=wig+Vector2(-74.*minf(u,t+.14),minf(y-wig.y,-187.*u+452.*u*u))
	var stretch:=smoothstep(.006,.22,u)
	var collapse:=smoothstep(t-.06,t+.14,u)
	var rot:=wig_tilt-2.91*minf(t,u)+.17*sin(12.*u)
	var color:=Color("ae9690").darkened(.93*smoothstep(.76,2.6,u))
	var points:=PackedVector2Array()
	for j in 12:
		var f:=j/11.
		var free:=f*f
		var sweep:=(2.+6.6*sin(10.*u-f*4.))*free
		var bend:=rot+.36*stretch*sin(9.*u-3.*f)*free
		for k in 5:
			var s:=k*.25-.5
			var off:=Vector2(s*(69.+f*6.+6.*stretch)-sweep,(f-.5)*61.)
			off.y+=stretch*4.7*sin(u*12.+s*3.)*free
			off=off.rotated(bend)
			off.y*=1.-.59*collapse
			points.append(p+off)
	view.strip(tex,points,PackedColorArray([color]),5)
