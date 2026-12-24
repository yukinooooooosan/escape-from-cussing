extends Node2D
## Painted sprites with indexed strips. Each cross section carries four
## independently positioned vertices plus edge lighting, in local pixels.
static var _strips := {}

func strip(tex: Texture2D, points: PackedVector2Array, colors: PackedColorArray, cols := 2) -> void:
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
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),buf[0],points,colors,buf[1],[],[],tex.get_rid())

func sprite(tex: Texture2D, pos: Vector2, size: Vector2, pivot := Vector2(0.5,0.5), angle := 0.0, tint := Color.WHITE) -> void:
	draw_set_transform(pos,angle)
	draw_texture_rect(tex,Rect2(-size*pivot,size),false,tint)
	draw_set_transform(Vector2.ZERO)

func ellipse(pos: Vector2, radii: Vector2, c: Color) -> void:
	draw_set_transform(pos,0,radii)
	draw_circle(Vector2.ZERO,1,c)
	draw_set_transform(Vector2.ZERO)
