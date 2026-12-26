extends "gallery.gd"
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	for i in 360:
		tick(false)
		if args.has("--clip"):
			if i%3==0:await snap("%04d"%frames)
		elif i in [0,60,125,279,299]:await snap("frame%d"%i)
	press(true)
	await snap("hold")
	press(false)
	for i in 136:tick(false)
	await snap("opening")
	var ok:=not game.street.visible and r.speech=="bye"
	r.mode=Run.Mode.LIGHT
	r.title()
	for i in 143:tick(false)
	await snap("return")
	game.sound.shutdown()
	quit(0 if ok and game.street.visible and r.returned else 1)
