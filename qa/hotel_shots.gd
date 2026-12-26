extends "gallery.gd"

func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin(Run.Lobby.START)

	for i in 60*40:
		var wait:=i>=175 and i<265
		tick(wait or Controls.hold(r,8.,.36,"room" if args.has("--fail") else ""))
		if i in [110,132,158,250,334]:await snap("walk%d"%i)
		await series("panel",r.lobby.choice,[.0,.18,.32,.52,.74,.91,1.28,1.82,2.14,2.31,2.37,2.48,2.71,2.75,2.99,3.15,3.39,3.61,3.86,4.44])
		if r.lobby.lift>=0:await series("lift",r.lobby.lift,[.13,2.7,4.3])
		if r.action==Run.Action.BATH:await series("bath",r.bath_time,[.1,1.1,2.,3.86,6.72])
		if r.cause=="room":await series("caught",r.aftershock(),[.08,.16,.26,.42,.6])
		if r.x>=19700 or (r.mode_time>1. and r.cause=="room"):break
	print(Run.Mode.keys()[r.mode]," ",r.x," ",r.cause," ",frames)
	game.sound.shutdown()
	quit(0 if (r.cause=="room" if args.has("--fail") else r.x>=19700) else 1)
