extends "res://scripts/mesh_art.gd"
const T=preload("res://scripts/terrain.gd")
const CENTER:=(T.UP+T.FLIGHT+T.DOWN)*.5
const ARM:=215.
const END:=609.
const CROWN:=142.
var s
const Plates=preload("res://scripts/plates.gd")
var finish:=false
var front:=Node2D.new()
var near_rail:=Node2D.new()
var beams:=Node2D.new()
var stone:Texture2D
var near_art:Texture2D

func _ready():
	position=Vector2(CENTER,0)
	front.position=position
	front.add_child(near_rail)
	front.add_child(beams)
	near_rail.draw.connect(handrail)
	beams.draw.connect(shimmer)

func handrail():
	# One transparent image from end to end, including both slopes and all four light posts.
	var sx:=END/1004.
	var sy:=(467.-ARM)/(456.-162.)
	near_rail.draw_texture_rect(near_art,Rect2(-1086.*sx,ARM-162.*sy,2172.*sx,724.*sy),false,Color("bac8dc"))
func shimmer():
	for side in [-1.,1.]:
		for i in 2:
			var x:float=side*(CROWN if i==0 else END)
			var y:=ARM-32.+(0. if i==0 else 187.)
			var d:=.035*cos(6.*s.now+x)+.015*sin(3.6*s.now)
			beams.draw_texture_rect(s.props.glow,Rect2(x-118.,y-115.,236.,230.),false,Color(.94,.81,.65,.37+d))
			beams.draw_texture_rect(s.props.glow,Rect2(x-52.,y-50.,104.,100.),false,Color(1.,.89,.71,.44+d))
func refresh(ending:bool):
	finish=ending
	visible=s.on_screen(CENTER,716)
	front.visible=visible
	if not visible:
		if stone:
			stone=null
			near_art=null
		return
	if not stone:
		stone=Plates.picture("masonry","after",true)
		near_art=Plates.picture("front","after",true)
		near_rail.queue_redraw()
	beams.queue_redraw()
	queue_redraw()

func _draw():
	var pond:Texture2D=s.plates[7]
	# The route behind the arch is a continuation of the real pond.
	var rows:=PackedVector2Array()
	var color:=PackedColorArray()
	for j in 59:
		var f:=j/58.
		var y:=484.+f*322.
		var d:=(sin(2.12*j+s.now*2.1)*3.+sin(j*.74-s.now*1.25)*2.)*f
		for k in 19:
			var u:=k/18.
			var edge:=absf(2.*u-1.)
			var a:=smoothstep(.0,.13,f)*(1.-smoothstep(.69,1.,edge))
			rows.append(Vector2((u-.5)*1000.+d,y))
			color.append(Color(.55,.67,.82,a))
	strip(pond,rows,color,19,Rect2(161,395,968,182))
	# A single continuous mesh maps the new stone flight's 8 visible steps to the foot anchors.
	var xsrc:=[0.,80.,165.,242.,321.,396.,472.,548.,623.,698.,773.,1398.,1474.,1550.,1626.,1701.,1777.,1853.,1929.,2007.,2091.,2172.]
	var xdst:=[-695.,-624.,-572.,-520.,-468.,-416.,-364.,-312.,-260.,-208.,-156.,156.,208.,260.,312.,364.,416.,468.,520.,572.,624.,695.]
	var pts:=PackedVector2Array()
	var c:=PackedColorArray()
	var uv:=PackedVector2Array()
	var indices:=PackedInt32Array()
	var n:=xsrc.size()
	for j in 37:
		var f:=j/36.
		var v:=724.*f
		for i in n:
			var x:float=xdst[i]
			var y:=430.+(v-157.)*.631
			y-=42.*smoothstep(599.,694.,absf(x))*smoothstep(460.,546.,v)
			var sink:=smoothstep(569.,654.,absf(x))*smoothstep(605.,646.,y)
			pts.append(Vector2(x,y))
			c.append(Color(.78,.88,1.,1.-sink))
			uv.append(Vector2(xsrc[i]/2172.,f))
			var k:=j*n+i
			if j<36 and i<n-1:indices.append_array([k,k+1,k+n,k+n,k+1,k+n+1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,pts,c,uv,[],[],stone.get_rid())
	if finish:
		for j in 29:
			var y:=733.+j*2.8
			var dx:=sin(12.31*j+s.now*3.4)*4.+sin(3.78*j+s.now*1.4)*5.
			draw_texture_rect_region(stone,Rect2(-683.+dx,y,1366,3.),Rect2(0,632-j*4.4,2172,4.6),Color(.39,.46,.55,.62-.012*j))
