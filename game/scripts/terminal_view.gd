extends RefCounted
## Painted stations share one set of moving hands. The platform, hall
## and taxi rank form a single strip ending at the laundry door.
const Plates=preload("plates.gd")
const WALLS:=["shukugodai","hall_night","rank"]
const EDGE:=28960.
const SPAN:=2200.
var faces:={}
var dial:Texture2D

func prepare(r):
	if r.x>=23600. and r.x<r.HOME+2. and not dial:
		dial=Plates.picture("dial","back",true)
	if r.x<23600. or r.x>r.HOME+2.:dial=null
	if not r.in_terminal():
		faces.clear()
		return
	var d:float=r.terminal.d
	for i in 2:
		if d>SPAN*(i+1)+105.:
			faces.erase(i)
		elif d>SPAN*i-1760. and not faces.has(i):
			faces[i]=Plates.picture(WALLS[i])

func start(r)->float:
	return EDGE-3*SPAN+(r.terminal.LENGTH-r.terminal.d if r.in_terminal() else 0.)

func paint(s):
	var r=s.run
	var left:=start(r)
	var now:float=s.now
	for i in 3:
		var x:=left+i*SPAN
		if x>s.cx+1289. or x+SPAN<s.cx-7.:continue
		var image:Texture2D=s.plates[22] if i==2 else faces[i]
		var shift:float=[0.,0.,-29.][i]
		var rect:=Rect2(x-1.,-2.+shift,SPAN+2.,724.-shift)
		if i==0:rect=rect.grow_side(SIDE_LEFT,49.)
		s.draw_texture_rect(image,rect,false)
		if i==2:
			var fade:=smoothstep(28130.,30100.,r.x)
			s.draw_rect(rect,Color(.0,.0,.02,.84*fade))
	# Cold platform tubes give way to the softer light in the station.
	for at in [375.,1094.,1838.,2724.,3720.,4400.+1070.,4400.+1456.]:
		var p:=Vector2(left+at,104. if at<4400. else (114. if at>5600. else 248.))
		if not s.on_screen(p.x,328.):continue
		var hum:=.81+.06*sin(now*27.+at)-.41*pow(maxf(0.,cos(now*2.12+at)),100.)
		var ink:=Color("b7d5fe") if at<2200. else Color("ffd498")
		s.glow(p,Vector2(375,166),Color(ink,.24*hum))
		s.glow(Vector2(p.x,633),Vector2(235,109),Color(ink,.124*hum))
		for j in 4:
			var t:float=now*(1.48+j*.21)+175.*j+at
			var bug:=p+Vector2(44.*sin(t)+16.*sin(t*5.),20.*cos(t*2.4)+45.+j*9.)
			s.draw_line(bug,bug+Vector2(3.2,2.2*sin(t*22.)),Color(ink,.46*hum),1.9,true)
	if r.in_terminal():
		var center:=Vector2(r.x+r.terminal.CLOCK-r.terminal.d,225.)
		if s.on_screen(center.x,245.):
			s.glow(center,Vector2(373,335),Color(.98,.83,.53,.22+.056*cos(now*3.6)))
			face(s,center,79.,not r.thoughts.again,now,r.terminal.watch)
	var lamp:=Vector2(left+SPAN*2+2160.,137.)
	if s.on_screen(lamp.x,210.) and r.x<29530:
		var flare:=.16*pow(maxf(0.,sin(now*2.83)),3.)
		s.glow(lamp,Vector2(139,114),Color(1.,.48,.13,flare))
		s.glow(Vector2(lamp.x-14,635),Vector2(72,192),Color(1.,.37,.11,flare))

func gates(layer,s):
	var left:=start(s.run)
	for i in [1,2]:
		var x:float=left+i*SPAN
		if not s.on_screen(x,180.):continue
		var p:=Vector2(x,355.)
		layer.light(p,Vector2(226,2100),Color(.015,.011,.012,.97))
		layer.draw_rect(Rect2(x-43,-5,86,732),Color("100f10"))
		layer.draw_texture_rect(s.props.girder,Rect2(x-45,-5,90,731),false,Color("837977"))
		layer.draw_line(Vector2(x+44,0),Vector2(x+44,715),Color(.87,.71,.56,.27),2.)
		layer.light(p,Vector2(123,1531),Color(.013,.012,.014,.47))

func face(v,p:Vector2,radius:float,late:bool,t:float,read_time:float):
	if not dial:return
	v.draw_circle(p+Vector2(2,5),radius+2,Color(.015,.012,.014,.73),true,-1,true)
	var points:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for i in 96:
		var dir:=Vector2.from_angle(i*TAU/96.)
		points.append(p+dir*radius)
		uv.append(Vector2(.5,.5)+dir*.499)
	v.draw_polygon(points,PackedColorArray([Color.WHITE]),uv,dial)
	p.y-=radius*.03
	var step:=floorf(t) if read_time<0. else floorf(t-read_time)-floorf(read_time)
	var hours:=1.+17./60. if late else 11.
	for k in 3:
		var angle:float=[hours/12.,17./60. if late else 0.,step/60.][k]
		var unit:=Vector2.UP.rotated(TAU*angle)
		var size:float=radius*[.49,.716,.83][k]
		var base:=p-unit*radius*.13
		var end:=p+unit*size
		var width:float=maxf(1.6,radius*[.049,.029,.009][k])
		var color:=Color("852c22") if k==2 else Color("241b17")
		v.draw_line(base+Vector2(2,2),end+Vector2(2,2),Color(0,0,0,.23),width*1.31,true)
		v.draw_line(base,end,color,width,true)
	v.draw_circle(p,radius*.046,Color("211914"),true,-1,true)
	v.draw_circle(p,radius*.021,Color("b69567"),true,-1,true)

func insert(v,r):
	var arrival:bool=r.in_terminal()
	var elapsed:float=r.terminal.watch if arrival else r.glances.clock
	var end:=2.62 if arrival else 1.97
	if elapsed<0. or elapsed>end or not dial:return
	var a:=smoothstep(.0,.21,elapsed)*(1.-smoothstep(end-.28,end,elapsed))
	v.draw_rect(v.FULL,Color(.007,.008,.013,.94*a))
	if a<.50:return
	var center:=Vector2(640,311.)
	v.splash(center,Vector2(987,859),Color(.85,.69,.43,.21))
	face(v,center,260.+elapsed*5.,arrival and not r.thoughts.again,r.clock,elapsed)
	v.draw_rect(v.FULL,Color(.01,.008,.01,2.-2.*a))
