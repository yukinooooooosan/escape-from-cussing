extends Node2D
## Painted sprites with indexed strips. Each cross section carries four
## independently positioned vertices plus edge lighting, in local pixels.
static var _strips := {}

func strip(tex: Texture2D, points: PackedVector2Array, colors: PackedColorArray, cols := 2, region:=Rect2()) -> void:
	var rows := int(points.size() / cols)
	var key := cols * 1000 + rows
	if not _strips.has(key):
		var idx := PackedInt32Array()
		var uv := PackedVector2Array()
		for j in rows:
			for i in cols:
				var p: int = j * cols + i
				uv.append(Vector2(float(i) / (cols - 1), float(j) / (rows - 1)))
				if i + 1 < cols and j + 1 < rows:
					idx.append_array([p,p+1,p+cols,p+cols,p+1,p+cols+1])
		_strips[key] = [idx,uv]
	var buf: Array = _strips[key]
	var coords:PackedVector2Array=buf[1]
	if region.has_area():
		coords=Transform2D(0,region.size/tex.get_size(),0,region.position/tex.get_size())*coords
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),buf[0],points,colors,coords,[],[],tex.get_rid())

func sprite(tex: Texture2D, pos: Vector2, size: Vector2, pivot := Vector2(0.5,0.5), angle := 0.0, tint := Color.WHITE) -> void:
	draw_set_transform(pos,angle)
	draw_texture_rect(tex,Rect2(-size*pivot,size),false,tint)
	draw_set_transform(Vector2.ZERO)

func ellipse(pos: Vector2, radii: Vector2, c: Color) -> void:
	draw_set_transform(pos,0,radii)
	draw_circle(Vector2.ZERO,1,c)
	draw_set_transform(Vector2.ZERO)

func drape(tex: Texture2D, top: Vector2, width: float, length: float, wind: float, part: float, light:Color) -> void:
	# The fixed top rail stays put. Folds bunch towards the tie-back and
	# separate below the waist according to a second, slower envelope.
	var pts:=PackedVector2Array()
	var tints:=PackedColorArray()
	for j in 13:
		var t:=j/12.0
		var fold:=smoothstep(0,.76,t)-.24*smoothstep(.76,1,t)
		var drift:=wind*(sin(4.7*t+top.x)*2.4+10*sin(t*1.33))*t
		for i in 8:
			var u:=i/7.0
			var gather:=(u-.5)*width*(1.0-absf(part)*.42*fold)
			var dx:=gather+part*fold*width*.59+drift
			var s:=sin(12.57*u+wind*3+t)
			var dy:=length*t+1.9*s*t*t
			pts.append(top+Vector2(dx,dy))
			tints.append(light*Color(1+.077*s,1+.066*s,1+.061*s))
	strip(tex,pts,tints,8)
