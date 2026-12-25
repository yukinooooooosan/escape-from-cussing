extends "gallery.gd"

func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	var frame:=0
	for i in 2200:
		var pause:=args.has("--turn") and r.x>=2140 and r.x<2190 and frame<96
		if pause:frame+=1
		tick(Controls.hold(r) or pause)
		if r.x<1110:continue
		if args.has("--movie"):
			if i%3==0:await snap("bar_%04d"%frames)
		else:
			await series("x",r.x,[1150,1360,1580,1680,1740,1870,1950,2020,2100,2180,2250,2340,2400,2470,2580,2740,2880])
			if r.action==Run.Action.BAR_EXIT:await series("sill",r.age,[.11,.29,.48,.67,.91,1.10,1.18,1.25,1.34,1.45,1.62,1.86,2.02,2.19])
			if pause:await series("turn",frame,[14,41,85])
		if r.x>3040:break
	quit(int(r.x<3040))
