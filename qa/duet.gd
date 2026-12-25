extends SceneTree
const Play=preload("res://scripts/main.gd")
const Art=preload("res://scripts/mesh_art.gd")
const Pair=preload("res://scripts/park_duet.gd")
var game:=Play.new()
var layer:=Art.new()
var out:=OS.get_environment("TEST_OUT")
var stamp:=0.
var isolated:=false

func _initialize():call_deferred("render")

func single():
	Pair.paint(layer,Vector2(250.,710.),691.,stamp)

func frame(label:String):
	if isolated:layer.queue_redraw()
	else:game.render_state()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if isolated:im=im.get_region(Rect2i(0,0,500,720))
	im.save_png(out+"/"+label+".png")

func render():
	var movie:=OS.get_cmdline_user_args().has("--movie")
	DirAccess.make_dir_recursive_absolute(out)
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.muted=true
	var r:=game.run
	r.begin(6600.)
	for i in 432:
		game._physics_process(1./60.)
		if (movie and i%2==0) or (not movie and i in [18,86,168,201,275,346]):
			await frame("park_%03d"%i)
	game.hide()
	root.transparent_bg=true
	root.add_child(layer)
	layer.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	layer.draw.connect(single)
	isolated=true
	for i in 144:
		stamp=i/30.
		if movie or i in [0,13,19,27,42,63,82,110]:await frame("pair_%03d"%i)
	game.sound.shutdown()
	quit()
