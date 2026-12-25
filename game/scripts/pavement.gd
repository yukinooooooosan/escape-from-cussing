extends RefCounted
## World-space scenery below the facades. Only use the adjacent paintings
## while their common boundary is visible. The walk plane never moves.
const INK:=Color(.014,.021,.033,.91)
const STREET:=3360.
const CROSSWALK:=4640.
const EXIT:=28960.
const ASPHALT:=Rect2(466,601,520,119)

# Taper texture laterally. Keep the kerb line sharp along the top.
static func blend(s,tex:Texture2D,src:Rect2,box:Rect2,tint:Color):
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	for j in 2:
		for i in 17:
			var u:=i/16.
			var v:=float(j)
			var a:=smoothstep(0.,.43,minf(u,1.-u))
			points.append(box.position+box.size*Vector2(u,v))
			colors.append(Color(tint,tint.a*a))
	s.strip(tex,points,colors,17,src)

static func street(s):
	# 3360..4640 was painted with a second, raised island across the road.
	# Keep the shop fronts, bring the wet lane up to the opposite kerb,
	# and continue its reflections under both poles.
	var road:Texture2D=s.plates[3]
	var lane:=Rect2(STREET-8,537,1296,190)
	s.draw_texture_rect_region(road,lane,Rect2(12,616,1256,104))
	s.draw_texture_rect_region(road,Rect2(STREET-8,528,1296,15),Rect2(12,526,1256,15))
	s.draw_line(Vector2(STREET,543),Vector2(CROSSWALK,543),Color("1d1a20bc"),2.)
	if s.on_screen(STREET,260):
		blend(s,road,Rect2(853,618,412,102),Rect2(STREET-203,544,406,181),Color.WHITE)
		# Worn tail of the painted line, carried into the intersection.
		if s.plates.has(2):
			var line:Texture2D=s.plates[2]
			var points:=PackedVector2Array()
			var fade:=PackedColorArray()
			for j in 2:
				for i in 13:
					points.append(Vector2(STREET-30+19*i,562.8+j*9))
					fade.append(Color(1,1,1,1.-smoothstep(1.,11.,i)))
			s.strip(line,points,fade,13,Rect2(611,559,221,9))
		s.glow(Vector2(STREET,549),Vector2(234,171),INK)
	# The pedestrian stripes cross the old art boundary at an angle.
	if s.on_screen(CROSSWALK,290) and s.plates.has(4):
		var paint:Texture2D=s.plates[4]
		# Continue the painted stripes with a mirrored sample of the same
		# width. Follow their receding edge so asphalt stays between them.
		for j in 2:
			var pts:=PackedVector2Array()
			var uv:=PackedVector2Array()
			var colors:=PackedColorArray()
			for row in 2:
				var v:float=(j+row)*.5
				var edge:=CROSSWALK-105.-94.*v
				var y:=558.+167.*v
				for end in ([0,1] if row==0 else [1,0]):
					var x:=CROSSWALK+28. if end else edge
					pts.append(Vector2(x,y))
					uv.append(Vector2((46.5 if end else 205.-108.*v)/1280.,(y+5.)/730.))
					colors.append(Color.WHITE if end else Color("d3cbd1"))
			s.draw_polygon(pts,colors,uv,paint)
		s.glow(Vector2(CROSSWALK,551),Vector2(197,119),Color(.04,.03,.04,.47))

static func park(s):
	# One continuous, wet path below the roots, with each lamp's own
	# reflection surviving the blend at the edges.
	for i in range(6,10):
		var x:=7200+(i-6)*1280
		if not s.on_screen(x,275):continue
		if not s.plates.has(i):continue
		var path:Texture2D=s.plates[i]
		var paint:=ASPHALT
		if i==8:paint=Rect2(532,601,520,119)
		if i==9:paint=Rect2(243,580,307,140)
		blend(s,path,paint,Rect2(x-244,582,488,145),Color("bfc9d2"))
		s.glow(Vector2(x-17,579),Vector2(385,67),INK,"pool")
		s.glow(Vector2(x-17,598),Vector2(363,131),Color(.023,.036,.054,.53))

static func home(s):
	if not s.on_screen(EXIT,350) or not s.plates.has(22):return
	var platform:Texture2D=s.plates[22]
	var tint:=Color("b8c6e5")
	# End the tactile strip on a full block beyond the station exit.
	blend(s,platform,Rect2(778,610,368,110),Rect2(EXIT-224,604,448,123),tint)
	s.draw_texture_rect_region(platform,Rect2(EXIT-91,584,186,23),Rect2(912,581,180,23),tint)
	# Studded warning tiles mark the turn to the street. A drain catches
	# the first warm reflection of the shutters.
	for i in 2:
		var origin:=Vector2(EXIT+95.+i*35.,584.)
		s.draw_rect(Rect2(origin,Vector2(35,23)),Color("736044"))
		s.draw_rect(Rect2(origin,Vector2(35,23)),Color("3e3430"),1.)
		for j in 4:
			for k in 6:
				var stud:=origin+Vector2(3.5+k*5.5,3.2+j*5.3)
				s.draw_circle(stud,1.75,Color("43392b"))
				s.draw_circle(stud-Vector2(.5,.7),1.32,Color("967f54"))
	var drain:=Vector2(EXIT+165,586)
	s.draw_rect(Rect2(drain,Vector2(16,22)),Color("211d21"))
	for i in 6:
		var q:=drain+Vector2(0,i*4)
		s.draw_line(q,q+Vector2(16,0),Color("645958"),1.5)
	s.glow(Vector2(EXIT,596),Vector2(412,195),Color(.027,.036,.055,.61))
	s.glow(Vector2(EXIT+132,623),Vector2(317,115),Color(.81,.47,.25,.16))

# Sink the masonry into the path beneath the first tread. Keep the
# handrail and all eight tread tops at their painted contact positions.
static func bridge(s):
	var span:Texture2D=s.props.bridge
	s.draw_texture_rect_region(span,Rect2(8345,134,1562,483),Rect2(0,0,1562,483),Color("b0bdd2"))
	s.draw_texture_rect_region(span,Rect2(8645,617,962,120),Rect2(300,483,962,120),Color("b0bdd2"))
	for side in 2:
		var points:=PackedVector2Array()
		var colors:=PackedColorArray()
		var offset:=1262*side
		for j in 11:
			var depth:=j*12.
			for i in 21:
				var d:=15.*i
				var inward:=d if side==0 else 300.-d
				var edge:=184.-.79*depth+4*sin(depth*.33+side)
				var a:=smoothstep(edge-27.,edge+13.,inward)
				a=maxf(a,1.-smoothstep(0.,12.,depth))
				points.append(Vector2(8345.+offset+d,617.+depth))
				colors.append(Color(Color("b0bdd2"),a))
		s.strip(span,points,colors,21,Rect2(offset,483,300,120))
