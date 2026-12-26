extends "gallery.gd"
## The real route in motion. Sample each nominal 1280 px boundary on
## approach and departure, plus the camera cuts that skip over a boundary.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	var points:=[2460,3348,3359,3382,4615,7190,8465,9749,11028,11600,12500,13572,13608,13650,13692,14490,16081,17429,17455,18888,20007,21290,22532,23841,24595,26555,27196,28150,30100,30590,31380,32140]
	for i in range(1,game.stage.WALLS.size()):
		var seam:int=game.stage.ORIGIN+1280*i
		for offset in [-316,-86,204]:points.append(seam+offset)
	points.sort()
	var next:=0
	var bar:=args.has("--bar")
	var pause:=0
	for n in 60*410:
		var hold:=Controls.hold(r,15.94)
		if r.x>=1070 and pause<70:
			pause+=1
			hold=true
		tick(hold)
		if r.mode!=Run.Mode.WALK:break
		if bar:
			if r.action==Run.Action.STOOL:await series("stool",r.age,[.69,1.73])
			if r.action==Run.Action.BYE:await series("bye",r.age,[.7,1.84])
			await series("bar",r.x,[520,675,799,889,1060,1220,1430,1600,1677,1740])
			if pause==65:await snap("reverse")
			if r.x>2640:break
		else:
			while next<points.size() and r.x>=points[next]:
				if r.x-points[next]<5.:await snap("x%05d"%points[next])
				next+=1
			if r.action==Run.Action.SEAT:await series("film",r.age,[2.6,3.25])
			if r.action==Run.Action.DINNER:await series("meal",r.age,[0.,.21,.55,r.dinner_duration()-.3])
			if r.action in [Run.Action.BOARD,Run.Action.ARRIVE,Run.Action.ENTRY]:
				await series(Run.Action.keys()[r.action],r.age,[.02,.36,1.4,1.57,1.88,2.1,2.95])
			if r.action==Run.Action.CHASE:await series("dark",r.age,[.8,4.6,9.2,17.1,20.6])
		if r.action==Run.Action.BAR_EXIT:await series("exit",r.age,[.21,.75,1.12,1.65,1.92,2.16])
	print("frames ",frames," x ",r.x," ending ",Run.Mode.keys()[r.mode]," ",r.cause)
	quit(int(r.x<2640 if bar else r.mode!=Run.Mode.LIGHT))
