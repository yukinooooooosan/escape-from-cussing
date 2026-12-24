extends SceneTree
## Freeze 12 distinct phases of a stride to check foot landing and
## the posture at the end of a hold, with optional long-pause gestures.
const Actor = preload("res://scripts/actor.gd")
const T=preload("res://scripts/terrain.gd")

func _initialize():
	call_deferred("capture")

func capture():
	var out:=OS.get_environment("TEST_OUT")
	if out=="": out=ProjectSettings.globalize_path("res://../outputs/stance")
	DirAccess.make_dir_recursive_absolute(out)
	var slate:=ColorRect.new()
	slate.color=Color("5d5758")
	slate.size=Vector2(1280,720)
	root.add_child(slate)
	var bodies: Array[Actor]=[]
	for n in 6:
		var a:=Actor.new()
		a.position=Vector2(105+213*n,555)
		root.add_child(a)
		bodies.append(a)
	var line:=ColorRect.new()
	line.color=Color("da9758")
	line.size=Vector2(1280,1.25)
	line.position.y=555
	root.add_child(line)
	for sub in 4:
		for i in 6:
			var a:=bodies[i]
			a.motion=Actor.Motion.new()
			a.dress=0 if sub<2 else 1
			a.motion.reset(a.dress==0)
			a.ground_x=T.STEP*(.005+(sub%2)*.5+i/12.0)
			if sub in [1,2]: a.ground_x+=T.STEP
		for k in range(-19,184):
			for a in bodies:
				a.motion.tick(1./60,k>=0,T.phase(a.ground_x)*PI,a.dress==0,0.0)
				a.pose()
			if k in [-1,7,14,23,41,91,154,182]:
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				im.get_region(Rect2i(0,138,1280,430)).save_png(out+"/%d_%03d.png"%[sub,k])
	quit()
