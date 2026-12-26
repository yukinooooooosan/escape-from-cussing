extends Node2D
## One full side elevation in its original pixel coordinates. The parked
## car and the tracking shot use the same glass, hubs and rear seat.
const Plates=preload("../plates.gd")
const Seq=preload("sequence.gd")
const Cab=preload("../encounters/terminus.gd")
const SIZE:=Vector2(2172.,724.)
const SEAT:=Vector2(835.,724.)
const SCALE:=.456
const GROUND:=599.
var glass:=PackedVector2Array([Vector2(564,319),Vector2(662,134),Vector2(712,96),Vector2(1056,96),Vector2(1079,314)])
var door_points:=PackedVector2Array([Vector2(564,319),
	Vector2(1079,314),Vector2(1076,588),Vector2(1042,623),Vector2(691,623),Vector2(676,527),
	Vector2(637,474),Vector2(566,414)])
const GLOW=preload("res://art/props/glow.png")
const POLE=preload("res://art/props/pole.png")
var body:=Sprite2D.new()
var finish:=ShaderMaterial.new()
var leaf:=Node2D.new()
# The street door sits behind passers-by, then swings across the rider.
var outer:Node2D
var road:Texture2D
var t:=0.
var door:=0.
var stage_car:=false
var travel:=0.
var night:=0.

func _ready():
	texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	finish.shader=preload("cab.gdshader")
	finish.set_shader_parameter("rider",preload("res://art/actor/head0.png"))
	finish.set_shader_parameter("blouse",preload("res://art/actor/blouse.png"))
	finish.set_shader_parameter("drive",Vector4(0,0,-2800,0))
	body.material=finish
	body.centered=false
	add_child(body)
	add_child(leaf)
	leaf.draw.connect(draw_door.bind(leaf))
	hide()

func front_door()->Node2D:
	stage_car=true
	outer=Node2D.new()
	outer.draw.connect(draw_door.bind(outer))
	outer.hide()
	return outer

func parked(r):
	var s=r.terminal
	var d:float=s.d if r.in_terminal() else Cab.LENGTH+r.x-r.HOME
	visible=r.x>=r.HOME and d>3730. and d<6360.
	outer.hide()
	if not visible:
		body.texture=null
		return
	if not body.texture:body.texture=Plates.picture("cab","after",true)
	t=r.loss.time if r.cause=="cab" else -1.
	position=Vector2(r.x+Cab.DOOR-d,GROUND)
	body.scale=Vector2.ONE*SCALE
	body.position=-SEAT*SCALE
	door=Cab.door_open(d)
	if t>=0.:door=1.-smoothstep(.59,.95,t)
	var passenger:=smoothstep(.649,.748,t)
	finish.set_shader_parameter("open_door",door)
	finish.set_shader_parameter("drive",Vector4(0,0,-2800,passenger))
	leaf.visible=door>.001 and t<.26
	outer.visible=door>.001 and t>=.26
	if outer.visible:
		outer.position=position
		outer.queue_redraw()
	leaf.queue_redraw()
	queue_redraw()

func track(seq,park):
	visible=seq.kind=="cab" and seq.time>=Seq.CAB_CUT
	if not visible:
		body.texture=null
		road=null
		return
	if not road:
		road=Plates.picture("suburb","after")
		body.texture=park.body.texture if park.body.texture else Plates.picture("cab","after",true)
	t=seq.time
	var pull:=smoothstep(1.,2.24,t)
	var dark:=smoothstep(3.,Seq.CAB_SILENCE,t)
	var widen:=smoothstep(1.,3.12,t)
	# Integrate a linear start, then let the wheels keep their velocity
	# indefinitely even after every stationary landmark has gone.
	var seconds:=maxf(.0,t-1.)
	travel=928.*(seconds-.52+.52*pow(1.-minf(1.,seconds/1.04),2.))
	var wheel:=fposmod(travel/58.,TAU)
	var light:=fposmod(3200.-travel*2.02,3600.)-720.
	var dye:=clampf((t-3.)/(Seq.CAB_SILENCE-3.),0.,1.)
	finish.set_shader_parameter("drive",Vector4(wheel,dye,lerpf(light,-3400.,dark),1.))
	night=dark
	var zoom:=.467-.078*widen-.042*dark
	var bob:=(1.-dark)*pull*(1.54*sin(t*15.8)+.65*sin(t*37.)-4.*exp(-pow((t-2.52)/.081,2)))
	var center:=Vector2(566.+91.*pull+103.*dark,601.-20.*widen-72.*dark+bob)
	body.scale=Vector2.ONE*zoom
	body.position=center-Vector2(1086.,724.)*zoom
	leaf.visible=t<Seq.CAB_SILENCE
	leaf.queue_redraw()
	queue_redraw()

func glow(p:Vector2,size:Vector2,color:Color):
	draw_texture_rect(GLOW,Rect2(p-size*.5,size),false,color)

func _draw():
	if not body.texture:return
	if not stage_car:
		draw_rect(Rect2(0,0,1280,720),Color.BLACK)
		if night>=1.:return
		street()
	var foot:=body.position+Vector2(1086,724)*body.scale
	var visibility:=1.-night
	glow(foot+Vector2(0,-4),Vector2(1360,115),Color(.002,.001,.002,.98*visibility))
	glow(foot+Vector2(0,-14),Vector2(1071,94),Color(.001,.001,.002,.98*visibility))
	# The wet pavement catches the windows in broken horizontal strips.
	var moment:=.0 if stage_car else t
	var at:=body.position+Vector2(0,724)*body.scale
	for j in 17:
		var dst:=Rect2(at+Vector2(3*sin(43.*j+moment*11.),j*6.+1.),Vector2(2172.*body.scale.x,6.))
		draw_texture_rect_region(body.texture,dst,Rect2(0,694-35*j,2172,32),Color(1.,.9,.73,(.12+.05*sin(j*57.))*visibility))
	var beam:=body.position+Vector2(2116.,412.)*body.scale
	glow(beam+Vector2(146.,74.),Vector2(661.,112.),Color(1.,.78,.48,.36*visibility))
	glow(beam,Vector2(183,130),Color(1.,.74,.41,.55*visibility))
	glow(body.position+Vector2(67.,434.)*body.scale,Vector2(149.,121.),Color(.96,.08,.013,.48*visibility))

func street():
	var day:=1.-night
	var slide:=fposmod(travel*.63,2172.)
	for left:float in [-slide,2172.-slide]:
		if left>1280.:continue
		draw_texture_rect(road,Rect2(left,-4.,2173.,724.),false,Color(.75,.83,.98,day))
		for px in [372.,1595.]:
			var lamp:=Vector2(left+px,206. if px<500 else 255.)
			glow(lamp,Vector2(286,201),Color(.93,.8,.45,.54*day))
			glow(Vector2(lamp.x,596.),Vector2(235,239),Color(1.,.81,.44,.19*day))
	# A continuous galvanized guardrail travels faster than the houses.
	for k in 8:
		var x:=k*221.-fposmod(travel*.87,221.)-94.
		draw_rect(Rect2(x,432,18,114),Color(.19,.19,.18,day))
		draw_rect(Rect2(x,432,4,114),Color(.53,.51,.46,day))
	for k in 6:
		var y:=428.+k*6.
		var b:float=[.6,.43,.22,.3,.47,.17][k]
		draw_rect(Rect2(0,y,1280,6.),Color(b*.88,b*.86,b*.81,day))
	for i in 7:
		var post:=Vector2(i*221.-fposmod(travel*.87,221.)-85.,435.)
		draw_circle(post,5.,Color(.85,.54,.23,day))
		glow(post,Vector2(66,22),Color(.92,.51,.17,.5*day))
	for n in 4:
		var x:=n*493.-fposmod(travel,493.)
		draw_rect(Rect2(x,682,234,9),Color(.81,.74,.56,.39*day))

func draw_door(layer:Node2D):
	if not stage_car:
		# Near poles sweep across the camera on the tracking cut.
		var x:=1540.-travel*1.44
		for i in 2:
			var at:=x+i*2048.
			if at>=-120. and at<=1400.:
				leaf.draw_texture_rect(POLE,Rect2(at-39,-62,87,852),false,Color(.25,.23,.28,.97*(1.-night)))
		return
	if door<=0. or not body.texture:return
	for window in [true,false]:
		var points:=PackedVector2Array()
		var uvs:=PackedVector2Array()
		# Hinge beside the B-pillar. The trailing edge swings toward the lens.
		var angle:=door*1.31
		for p in (glass if window else door_points):
			var delta:=1077.-p.x
			var depth:=delta*sin(angle)
			var projected:=Vector2(1077.-delta*cos(angle),p.y+(p.y-210.)*depth*.00024)
			points.append(body.position+projected*SCALE)
			uvs.append(p/SIZE)
		var tint:=Color.WHITE
		if window:tint.a=.16+.44*door
		layer.draw_polygon(points,PackedColorArray([tint]),uvs,body.texture)
		layer.draw_polyline(points,Color(.10,.08,.07,.95*door),6.,true)
		layer.draw_polyline(points,Color(.66,.57,.42,.76*door),1.65,true)
