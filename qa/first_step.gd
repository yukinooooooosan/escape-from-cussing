extends "changes.gd"
## The first two responses are intentionally before the explicit guide.
func test():
	if output=="":output=ProjectSettings.globalize_path("res://../outputs/bridge")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	for line in [[9640,"first"],[9779,"lower"],[10115,"path"],[10380,"late"]]:
		var start:float=line[0]
		var name:String=line[1]
		if game.down:press(false)
		r.begin(9530)
		while r.x<start:
			tick(false)
		await snap(name+"_00")
		for k in 40:
			for n in 6: tick(k<16)
			await snap(name+"_%02d"%(k+1))
		if r.mode!=Run.Mode.WALK: printerr("failed to stare ",start);quit(1);return
	tab.close()
	print("Bridge ",frames)
	game.sound.shutdown()
	quit(0)
