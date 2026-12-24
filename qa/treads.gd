extends Node2D
const T=preload("res://scripts/terrain.gd")
var actors: Array
func _draw():
	for a in actors:
		for j in range(-148,149):
			var x: float = a.ground_x+j
			var y: float = a.position.y+T.height(x)-a.gait.floor_world
			draw_line(Vector2(a.position.x+j,y),Vector2(a.position.x+j,y+25),Color("4a3d3d"))
			draw_line(Vector2(a.position.x+j,y),Vector2(a.position.x+j+1,y),Color("c8a38c"))
