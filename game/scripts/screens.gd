extends "res://scripts/mesh_art.gd"
## Foreground occlusion. Costume boundaries occupy the same world
## coordinate as the darkest fold. Projection light moves independently.
const Run=preload("res://scripts/journey.gd")
const T=preload("res://scripts/terrain.gd")
var stage
var run:Run
var props:Dictionary
var now:float
var x:float

func refresh():
	run=stage.run
	now=run.clock
	x=run.x
	props=stage.props
	queue_redraw()

func _draw():
	for joint in Run.OUTFITS:
		if not stage.on_screen(joint,220): continue
		var color:=Color("937c7c") if joint!=17440 else Color("6a666c")
		var wind:=sin(now*1.14+joint)*.75+cos(now*2.29)*.23
		var gust:=smoothstep(joint-49,joint+72,x)*(1.0-smoothstep(joint+72,joint+440,x))
		splash(Vector2(joint,652),Vector2(351,42),Color(.018,.01,.014,.95))
		drape(props.curtain,Vector2(joint,-31),185,691,wind+gust,0,color)
	if x<351: drape(props.curtain,Vector2(-518,-11),202,674,sin(now),0,Color("885e65"))
	if stage.on_screen(Run.PROJECTOR,600): projector()
	if x>22050: petals(x>28800)
	if x>28850: morning()
	if x>14170 and x<14460 and run.cause=="guest":
		splash(Vector2(x,439),Vector2(539,751),Color(.021,.009,.017,smoothstep(0,.94,run.mode_time)))
	if x>1050 and x<2300:
		var f:=1-smoothstep(200,1030,absf(x-1700))
		splash(Vector2(1661,93),Vector2(130,390),Color(1,.34,.21,f*.05))

func splash(where:Vector2,area:Vector2,tint:Color):
	draw_texture_rect(props.glow,Rect2(where-area*.5,area),false,tint)

func projector():
	var px:=Run.PROJECTOR
	var b:=run.beat("beam")
	var u:=smoothstep(.1,4.06,b.t)
	var safe:=run.held_in_cover()
	var active:=smoothstep(-.08,.49,b.t)*(1-smoothstep(3.59,4.19,b.t))
	if active>0:
		var from:=Vector2(px+38,149)
		var spot:=Vector2(px+511-598*u,620)
		var seeking:=smoothstep(2.45,2.94,b.t)*smoothstep(72,132,absf(x-px))
		if not b.resolved and not safe: spot.x=lerpf(spot.x,x,seeking)
		# As the cone reaches the covered chair its lower edge skims
		# the brass crest. The rim, not the face, takes the glint.
		var shield:float=(1.0-smoothstep(72,257,absf(spot.x-px))) if safe else 0.0
		var end:=spot.lerp(from,.74*shield)
		var f:=active*(.82+.08*sin(now*37.4))
		var ray:=Vector2.RIGHT
		var width:=lerpf(122.0,52.0,shield)
		for i in 7:
			var span:=ray*width*(1.0-.123*i)
			draw_polygon(PackedVector2Array([from-ray*6,from+ray*6,end+span,end-span]),
				PackedColorArray([Color(.89,.94,1,.102*f),Color(.89,.94,1,.102*f),Color(1,1,.87,.062*f),Color(1,1,.87,.062*f)]))
		splash(from,Vector2(190,236),Color(.97,.89,.73,f*.69))
		splash(end,Vector2(312,117-49*shield),Color(.94,.88,.72,f*.54))
		for i in 44:
			var p:=from.lerp(end,fposmod(i*.73+now*.036,1))
			p+=Vector2(33*cos(i*4.11+now*.41),17*sin(i*9.4+now*.52))
			draw_circle(p,1.1+i%2*.6,Color(1,.98,.79,f*.67))
	for side in [-1,0,1]:
		var center:=Vector2(px+115*side,656)
		var high:bool=side==0
		var lift:=133.0 if high else 23.0+3.2*sin(now*2+side)
		splash(center,Vector2(160,31),Color(.025,.013,.016,.98))
		var tint:=Color("f2b28c") if high else Color("785459")
		if safe and high: tint=Color("ffdbaf")
		sprite(props.seat,center,Vector2(194 if high else 133,219+lift),Vector2(.5,1),0,tint)
		if high:
			var marked:=Vector2(px,317)
			var centered:=smoothstep(0,.2,b.t)*(1-smoothstep(3.58,3.9,b.t))*(1-smoothstep(58,91,absf(x-px)))
			splash(marked,Vector2(216,66),Color(1,.49,.26,(.16+.17*centered+.09*sin(now*4.2)) if not safe else .33))
			splash(Vector2(px,644),Vector2(213,38),Color(1,.54,.31,.45*centered))
			draw_arc(Vector2(px-13,397),80,PI*1.33,PI*1.67,24,Color("ffddb381"),2.2,true)
			draw_line(Vector2(px-57,641),Vector2(px+57,641),Color("efc198b8"),2.0,true)

func petals(sun:bool):
	for i in 48:
		var k:=i*34.216+now*(.73+.29*sin(i))
		var sx:float=fposmod(i*943.15-stage.cx*1.043-now*17,1394)-53+stage.cx
		if sx>27800 and sx<28960: continue
		var y:=fposmod(k*61,774)-45
		var p:=Vector2(sx+cos(k)*33,y if sun else 647-y)
		var pink:=Color(1,.75,.71,.78) if sun else Color(.98,.44,.51,.63)
		draw_line(p,p+Vector2(5.8*sin(k*.55),6*cos(k*1.68)),pink,2+i%3,true)

func morning():
	var a:=smoothstep(28920,30160,x)
	splash(Vector2(30578,152),Vector2(650,701),Color(1,.74,.43,.27*a))
	for j in 4:
		var off:=fposmod(now*42+97*j,1576.0)
		var p:=Vector2(30101+off,129+58*sin(.003*off+j*2.7))
		for side in [-1,1]:
			draw_line(p,p+Vector2(7*side,-3-4*sin(now*8+j)),Color("322932ba"),1.5,true)
