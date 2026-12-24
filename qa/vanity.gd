extends "gallery.gd"
## Review the hotel, the hand finding the handle, and the broken reflection.
func test():
	if output=="":output=ProjectSettings.globalize_path("res://../outputs/salon")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin(Run.VANITY-322)
	for n in 60*11:
		tick(r.x>=21250 and not r.saw_face)
		if r.action==Run.Action.VANITY:
			var f:=roundi(r.age*60)
			if f%4==0 and f<127 or f in [127,150,170,210,231]:
				await snap("van_%03d"%f)
		elif n%4==0 and n<=80:
			await snap("shoe_%03d"%n)
		elif n%18==0 and n>394:
			await snap("walk_%03d"%n)
	r.begin(Run.CHASE-3)
	for n in 1100:
		tick(false)
		if n>=329 and n<462 and n%5==0:
			await snap("run_%03d"%n)
	tab.close()
	game.sound.shutdown()
	print("vanity ",frames)
	quit(0)
