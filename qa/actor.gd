extends SceneTree
const A = preload("res://scripts/actor.gd")
const M = preload("res://scripts/motion.gd")
const T = preload("res://scripts/terrain.gd")
var dir := OS.get_environment("TEST_OUT")
var args := OS.get_cmdline_user_args()
var count := 0

func _initialize():
	call_deferred("test")

func test():
	if dir.is_empty(): dir = ProjectSettings.globalize_path("res://../outputs/actor")
	DirAccess.make_dir_recursive_absolute(dir)
	root.size = Vector2i(1280,720)
	var color := ColorRect.new()
	color.color = Color("6f6360")
	color.size = Vector2(1280,720)
	root.add_child(color)
	var casts: Array[A] = []
	for i in 4:
		var a := A.new()
		a.position=Vector2(155+i*311,594)
		a.show_bones = args.has("--ik")
		a.dress = i if args.has("--wardrobe") else i%2
		a.motion.reset(a.dress not in [1,3])
		a.bag=a.dress!=3
		a.modest=float(a.dress==3)
		a.ground_x = 0.0 if i<2 else 0.47*T.STEP
		if args.has("--stairs"):
			a.ground_x += T.UP if i<2 else T.DOWN
		casts.append(a)
		root.add_child(a)
		var line := ColorRect.new()
		line.size=Vector2(300,1.2)
		line.color=Color("e3ba9e")
		line.position=Vector2(155+i*311-150,594)
		if not args.has("--stairs"): root.add_child(line)
		else: line.free()
	var steps := preload("treads.gd").new()
	if args.has("--stairs"):
		steps.actors = casts
		root.add_child(steps)
		root.move_child(steps,1)
	else: steps.free()
	var ticks := 388 if args.has("--long") else 245
	for k in ticks:
		for i in 4:
			var a := casts[i]
			var press := k>=100 and k<168
			if k>247: press = k<265 or (k>316 and k<325)
			a.motion.tick(1.0/60,press,T.phase(a.ground_x)*PI,a.dress not in [1,3],1.0 if args.has("--low") else 0.0)
			a.ground_x += (72.0 if args.has("--stairs") else 144.0)/60*a.motion.walk_speed
			a.pose()
		if k%6==0 or (args.has("--video") and k%2==0):
			if args.has("--stairs"): steps.queue_redraw()
			await RenderingServer.frame_post_draw
			var im := root.get_texture().get_image()
			im.get_region(Rect2i(0,170,1280,500)).save_png(dir+"/%04d.png"%k)
	quit(0)
