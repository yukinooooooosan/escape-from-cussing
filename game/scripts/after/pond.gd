extends "res://scripts/mesh_art.gd"
const SUNK:=9100.
var torso:=Node2D.new()
var t:=0.
var parts:Texture2D

func _ready():
	position=Vector2(SUNK,0)
	torso.position=position
	torso.draw.connect(behind)

func refresh(seq):
	visible=seq.at_bridge()
	torso.visible=visible
	if not visible:
		parts=null
		return
	if not parts:
		parts=preload("res://scripts/plates.gd").picture("rail","after",true)
		torso.queue_redraw()
	t=seq.time-.92
	queue_redraw()

func behind():
	var foot:=Vector2(-15.,432.)
	var arm:=216.
	var x0:=foot.x-310.*.254
	var scale_y:=(foot.y-arm)/(1492.-490.)
	torso.draw_texture_rect_region(parts,Rect2(x0,arm,600*.254,1046*scale_y),Rect2(0,490,600,1046),Color(1.36,1.34,1.39))

func _draw():
	var lean:=sin(t*1.32)*.9+.52*sin(t*.7)
	var tint:=Color(1.36,1.34,1.39)
	var arm:=216.
	var x0:=-15.-310.*.254
	draw_texture_rect_region(parts,Rect2(x0,arm-490.*.254+lean,600*.254,490.*.254-lean),Rect2(0,0,600,490),tint)
	# Fingertips and wrists go over both rail and trousers.
	for shape in [[[210,490],[271,490],[296,530],[303,573],[302,630],[257,644],[225,613],[230,534]],
				[[365,490],[430,490],[417,537],[422,615],[386,652],[349,638],[343,560]]]:
		var p:=PackedVector2Array()
		var uv:=PackedVector2Array()
		for pair in shape:
			var q:=Vector2(pair[0],pair[1])
			p.append(Vector2(x0+q.x*.254,arm+(q.y-490.)*.254))
			uv.append(q/parts.get_size())
		draw_polygon(p,PackedColorArray([tint]),uv,parts)
	var ribbon:=PackedVector2Array()
	var ruby:=PackedColorArray()
	for j in 18:
		var f:=j/17.
		for i in 6:
			var u:=i/5.
			var flap:=sin(t*2.12-f*3.6)+.46*cos(t*3.23-f*2.2)
			var d:=5.*flap*f*f-4.*f
			var dy:=1.8*sin(6.*f+t*3.+u)*f
			ribbon.append(Vector2(55.+(u-.5)*44.+d,arm-10.+118.*f+dy))
			ruby.append(Color(1.38+.11*flap,1.02,.99))
	strip(parts,ribbon,ruby,6,Rect2(764,559,209,444))
	for i in 16:
		var drift:=sin(i*3.1+t*.56)
		var a:=Vector2(-550.+fposmod(i*338.3+2.8*t,1100.),665.+fposmod(i*22.7,66.)+1.5*drift)
		ellipse(a,Vector2(3.+2*drift,.95),Color(.98,.72,.76,.43))
	for birth in [[1.33,6.,0.,10.],[1.52,27.,5.,6.],[1.58,-14.,6.,8.],[2.4,-3.,11.,7.],[3.63,7.,0.,5.]]:
		bubble(Vector2(birth[1],680+birth[2]),birth[3],t-birth[0])

func bubble(c:Vector2,r:float,u:float):
	if u<0. or u>2.25:return
	var end:=.53
	var b:=1.23*r*smoothstep(-.03,.18,u)*(1.-smoothstep(end-.045,end,u))
	if b>.3:
		ellipse(c-Vector2(0,b*.32),Vector2(b,b*.66),Color("081822eb"))
		draw_arc(c-Vector2(0,0.),b,PI,TAU,18,Color("ade6ffe2"),1.,true)
		draw_arc(c,maxf(0.1,b-1.),3.83,4.4,10,Color("fffaf6"),2.45,true)
		draw_line(c-Vector2(b,0),c+Vector2(b,0),Color("cce3ff98"),1.,true)
	for j in 3:
		var age:=u-j*.14
		if age<0.:continue
		var rad:=r+(1.-exp(-age*1.37))*r*15.
		var opacity:=.83*(1.-smoothstep(.0,1.95,age))
		draw_set_transform(c)
		var rim:=PackedVector2Array()
		for piece in 51:
			var a:=TAU*piece/50.
			rim.append(Vector2(rad*cos(a),.165*rad*sin(a)+.48*cos(6.*a+u*4.)))
		draw_polyline(rim,Color(.07,.12,.2,opacity),1.8,true)
		draw_polyline(rim.slice(2,22),Color(.7,.85,.99,opacity*.75),1.05,true)
		draw_polyline(rim.slice(30,48),Color(.75,.86,.95,opacity*.5),1.05,true)
		draw_set_transform(Vector2.ZERO)
