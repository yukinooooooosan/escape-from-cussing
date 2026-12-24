extends Node2D
func _ready() -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/workspace/evidence/probe.png")
		get_tree().quit()
func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), Color("15101a"))
	draw_circle(Vector2(640,360), 124, Color("cf6050"))
	draw_string(ThemeDB.fallback_font, Vector2(542,365), "Compatibility   /   4.8", HORIZONTAL_ALIGNMENT_CENTER, 196, 20)
