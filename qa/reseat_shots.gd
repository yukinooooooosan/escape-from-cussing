extends "gallery.gd"

func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin(Run.SEAT)
	for i in 1100:
		tick(i<420 or (i>=447 and i<852) or (i>=882 and i<930))
		if i in [419,434,446,456,469,489,851,868,881,900,929,955,961,976,994,1010,1045]:
			await snap("seat_%04d"%i)
	quit(int(not r.memory.has_key or r.action!=Run.Action.FREE))
