extends SceneTree
const Play=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
var out := OS.get_environment("TEST_OUT")
var game:=Play.new()
var args:=OS.get_cmdline_user_args()

func _initialize(): call_deferred("test")
func snap(name:String):
	game.render_state()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.save_png(out+"/"+name+".png")

func test():
	if out=="": out=ProjectSettings.globalize_path("res://../outputs/park")
	DirAccess.make_dir_recursive_absolute(out)
	root.add_child(game)
	game.set_physics_process(false)
	var r:=game.run
	var dt:=1.0/60
	if not args.has("--video"):
		for at in [6270,6790,7310,7420,7570,7760,8270,8830,9900,10140,11000,11760]:
			r.begin(at-102.0)
			for k in 41: r.tick(dt,false)
			await snap("world%d"%at)
			if at==7420:
				for k in 84:
					r.tick(dt,true)
					if k in [24,35,69]: await snap("light%d"%k)
	r.begin(7400)
	var event: Run.Beat
	for b in r.events:
		if b.kind=="bench": event=b
	for k in 300:
		var hold:=event.t>=.35 and event.t<1.03
		r.tick(dt,hold)
		if (k%2==0 and args.has("--video")) or k in [100,113,118,123,132,138,146,154,164,172,192,219,240]:
			await snap("grab%04d"%k)
		if r.mode==Run.Mode.HIT: print("failed"); quit(1);return
	print("bench captured ",r.misses)
	r.begin(7520)
	for k in 150:
		r.tick(dt,false)
		if r.mode==Run.Mode.HIT:
			await snap("caught")
			break
	quit(0)
