extends "gallery.gd"
## A missing sampler once filled the face masks, then the whole pane, with white.
## Run with a real renderer. TEST_OUT optionally saves each sampled pose.
var failures:=0

func test():
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	if output!="":DirAccess.make_dir_recursive_absolute(output)
	r.begin(Run.ABOARD)
	r.gaze_side=true
	r.memory.has_key=true
	var carriage=game.window_scene
	game.render_state()
	var original:Texture2D=carriage.textures.crowd
	if original==null:
		push_error("Missing crowd artwork")
		quit(1)
		return
	var blank:=Image.create(1,1,false,Image.FORMAT_RGBA8)
	blank.fill(Color.WHITE)
	var white:=ImageTexture.create_from_image(blank)
	for i in 660:
		tick(i>=39 and r.action==Run.Action.RIDE)
		if i not in [329,530]:continue
		var label:="faces" if i==329 else "portrait"
		var normal:=await sample(original,label)
		var missing:=await sample(null,label+"_missing")
		var invalid:=await sample(white,label+"_white")
		var change:=difference(normal,missing)
		print(label," difference ",change)
		if change<.012:
			failures+=1
			push_error("Crowd didn't appear at "+label)
		if difference(invalid,missing)>.02:
			failures+=1
			push_error("White fallback did not preserve the pane at "+label)
		carriage.textures.crowd=original
	game.sound.shutdown()
	print("Train reflections failures=",failures)
	quit(int(failures>0))

func sample(plate:Texture2D,label:String)->Image:
	var carriage=game.window_scene
	carriage.textures.crowd=plate
	game.render_state()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	if output!="":im.save_jpg(output+"/"+label+".jpg",.94)
	im.resize(1280,720)
	var bright:=0
	for y in range(80,640,10):
		for x in range(48,1232,10):
			if im.get_pixel(x,y).get_luminance()>.90:bright+=1
	print(label," white samples ",bright)
	if bright>60:
		failures+=1
		push_error("White pane at "+label)
	return im

func difference(a:Image,b:Image)->float:
	var change:=0.
	var n:=0
	for y in range(180,600,10):
		for x in range(680,1190,10):
			change+=absf(a.get_pixel(x,y).get_luminance()-b.get_pixel(x,y).get_luminance())
			n+=1
	return change/n
