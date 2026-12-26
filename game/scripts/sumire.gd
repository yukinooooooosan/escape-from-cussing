extends RefCounted
## The same painting spans both camera tiles. The inner jamb, lever and
## threshold stay fixed. The counter runs level to the umbrella stand.
const LEAF:=Rect2(1744,161,152,409)
const U:=[0,375,1087,1696,1744,1896,2172]
const V:=[0,161,370,570,724]
const X:=[-482,-90,823,1713,1761,1914,2340]
const Y:=[-34,146,383,600,764]
const COUNTER_Y:=[-34,134,359,562,744]
const NOOK_Y:=[-34,134,359,578,744]
const FONT=preload("res://ui/inscription.otf")
const EVENTS:=["4/12　カラオケ会","4/19　ドレスナイト","4/26　ROSE会"]
var vertices:=PackedVector2Array()
var uv:=PackedVector2Array()
var indices:=PackedInt32Array()
var tint:=PackedColorArray()

func _init():
	for j in V.size():
		for i in U.size():
			var n:=vertices.size()
			if i and j:
				var a:=n-U.size()-1
				indices.append_array([a,a+1,n,n,n-1,a])
			var rows:=COUNTER_Y if i<=2 else (NOOK_Y if i==3 else Y)
			vertices.append(Vector2(X[i],rows[j]))
			uv.append(Vector2(U[i]/2172.,V[j]/724.))
			tint.append(Color("e0dce1") if i<6 else Color("827279"))

func paint(layer:Node2D,wall:Texture2D):
	RenderingServer.canvas_item_add_triangle_array(layer.get_canvas_item(),indices,vertices,tint,uv,[],[],wall.get_rid())
	# Draw the listings in the house typeface on the two printed cards.
	var ink:=Color("371911")
	layer.draw_set_transform(Vector2(1365,176))
	layer.draw_rect(Rect2(0,0,181,90),Color("b98560"))
	for i in EVENTS.size():
		layer.draw_string(FONT,Vector2(8,22+i*30),EVENTS[i],HORIZONTAL_ALIGNMENT_LEFT,166,17,ink)
	layer.draw_set_transform(Vector2(1592,189))
	layer.draw_rect(Rect2(0,0,92,30),Color("c48d67"))
	layer.draw_string(FONT,Vector2(0,22),"どうぞ",HORIZONTAL_ALIGNMENT_CENTER,91,18,ink)
	layer.draw_set_transform(Vector2.ZERO)
