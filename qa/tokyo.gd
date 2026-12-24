extends "gallery.gd"
## Capture a turn, return and same-angle blink from the running game.
func test():
	if output=="":output=ProjectSettings.globalize_path("res://../outputs/tokyo")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin(301)
	for i in 165:
		tick(i>=41 and i<113)
		if i%3==0:
			await snap("greeting_%03d"%i)
	r.begin(3770)
	for i in 107:
		tick(i>=38 and i<54)
		if i%3==0:await snap("street_%03d"%i)
	tab.close()
	game.sound.shutdown()
	print("Head studies ",frames)
	quit(0)
