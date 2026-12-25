extends RefCounted
## The painting has perspective. Map each nosing to a foot support, leaving
## the upper wall rigid and distributing the correction under the rail.
const T=preload("res://scripts/terrain.gd")
const Art=preload("res://scripts/mesh_art.gd")
const EDGE:=T.BOTTOM+62.
const U:=[0.,640.,879.,1008.,1060.,1115.,1170.,1227.,1285.,1345.,1408.,1478.]
const V:=[0.,638.,678.,709.,739.,770.,802.,834.,871.,909.,958.,1024.]
const X:=[1110.,1707.,1926.,2028.,2080.,2132.,2184.,2236.,2288.,2340.,2392.,EDGE]
const Y:=[-182.,393.,430.,454.,478.,502.,526.,550.,574.,598.,622.,730.]
var image:=preload("res://scripts/plates.gd").picture("stairwell")
var points:=PackedVector2Array()
var uv:=PackedVector2Array()
var indices:=PackedInt32Array()

func _init():
	for j in V.size():
		for i in U.size():
			if i>0 and j>0:
				var a:=points.size()-U.size()-1
				var b:=a+U.size()
				indices.append_array([a,a+1,b,b,a+1,b+1])
			points.append(Vector2(X[i],Y[j]))
			uv.append(Vector2(U[i],V[j])/image.get_size())

func paint(s:Art,clock:float,light:float):
	var tint:=Color("c3c4ce").lerp(Color("edebee"),light)
	RenderingServer.canvas_item_add_triangle_array(s.get_canvas_item(),indices,points,PackedColorArray([tint]),uv,[],[],image.get_rid())
	# A fixed pool below the tube and a little cold spill from the pavement.
	s.glow(Vector2(2120,-96),Vector2(591,247),Color(.83,.92,.98,.31*light))
	s.glow(Vector2(2095,436),Vector2(501,261),Color(.45,.58,.68,.17*light))
	s.glow(Vector2(1276,24),Vector2(323,371),Color(1.,.19,.33,.25+.044*sin(clock*6.4)))
	s.glow(Vector2(2427,623),Vector2(282,126),Color(.34,.56,.81,.31))
	# Occlude the corner of the wet street with a return on the jamb.
	s.draw_texture_rect_region(image,Rect2(2397,-180,57,797),Rect2(1415,0,62,958),Color("999498"))
	s.draw_texture_rect_region(s.plates[2],Rect2(2392,622,63,106),Rect2(374,619,61,101),Color("918991"))
	s.draw_line(Vector2(2392,621),Vector2(2454,621),Color("5c5551"),2.)
	s.glow(Vector2(2463,634),Vector2(245,73),Color(.74,.64,.54,.11))

func outer_leaf(s:Art,amount:float):
	# Seen from the other side, both hinge and lever change sides.
	var panel:=Rect2(1723,-4,187,396)
	s.draw_rect(panel,Color("261719"))
	s.draw_texture_rect_region(s.stage.plates[1],panel,Rect2(1189,147,226,449),Color("8a665e"))
	s.glow(Vector2(1810,262),Vector2(321,525),Color(1,.46,.14,.32*amount))
	var w:=187.*(1.-.94*amount)
	s.draw_set_transform(Vector2(1723+w,-4),0.,Vector2(-1,1))
	s.draw_texture_rect_region(image,Rect2(0,0,w,396),Rect2(657,198,205,439),Color("e7e5e7"))
	s.draw_set_transform(Vector2.ZERO)
	s.draw_line(Vector2(1723+w,-4),Vector2(1723+w,392),Color(.51,.32,.18,.88*amount),4.)
