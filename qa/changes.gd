extends "gallery.gd"
## Visual regression frames for the new local gestures. Each vignette
## begins from a fresh restart. Production input and drawing are used.
func group(label:String,start:float,commands:Array):
	if game.down:press(false)
	r.begin(start)
	for cmd in commands:
		for n in int(cmd[0]):tick(bool(cmd[1]))
		if cmd.size()>2:await snap(label+"_"+cmd[2])

func test():
	if output=="": output=ProjectSettings.globalize_path("res://../outputs/changes")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	if args.has("--sitting"):
		for k in [0,43,80]:
			var rows:=[]
			for i in range(21):rows.append([3,true,"%02d"%i])
			for i in range(21,42):rows.append([3,false,"%02d"%i])
			await group("row%02d"%k,Run.SEAT-k,rows)
		await group("getup",0,[[53,false]]+Array(range(0,22)).map(func(n): return [3,false,"%02d"%n]))
		tab.close()
		print("sitting samples ",frames)
		game.sound.shutdown()
		quit(0)
		return
	if not args.has("--salon"):
		await group("bar",298,[[68,false,"friend"],[31,true,"answer"],[10,false,"short"],[38,false,"lower"],[50,false,"walk"]])
		await group("offer",2730,[[48,false,"call"],[49,true,"recoil"],[105,false,"pass"]])
		await group("ignore",2730,[[48,false,"call"],[267,false,"alone"]])
		await group("stairs",8410,[[49,false,"base"],[145,false,"ascending"],[49,true,"pause"],[196,false,"landing"],[264,false,"descending"]])
		await group("branch",11129,[[36,false,"approach"],[44,false,"duck"],[95,false,"rise"]])
		await group("stall",Run.STALL_OPEN,[[29,true,"turn"],[49,true,"close"],[78,true,"feet"],[7,true,"covered"],[1,true,"change"],[79,true,"pumps"],[35,false,"peek"],[60,false,"outside"]])
		await group("theater",Run.SEAT,[[27,false,"prompt"],[64,true,"sit"],[140,true,"rise"],[159,true,"neighbor"],[32,false,"leave"],[121,false,"exit"]])
		await group("film",Run.SEAT,[[20,false],[1,true],[41,false,"instant"]])
		await group("hotel",Run.BATH,[[107,true,"water"],[153,true,"there"],[1,true,"gone"],[169,true,"last"],[1,false,"release"],[9,false,"return"],[48,false,"step"],[89,false,"safe"]])
	await group("salon",Run.VANITY-69,[[101,false,"robe"],[52,false,"black"],[85,false,"dress"],[302,false,"sign"],[65,true,"caught"]])
	await group("case",21130,[[22,false,"ajar"],[59,true,"tag"],[141,false,"snow"],[60,false,"eyes"],[33,false,"ear"],[36,false,"stare"],[47,false,"behind"],[62,false,"last"],[46,true,"reflection"]])
	if not args.has("--salon"):
		await group("platform",22575,[[129,false,"another"],[83,true,"stopped"],[223,false,"coach"],[129,false,"empty"]])
		await group("street",3002,[[34,false,"neon"],[88,false,"crossing"],[88,false,"rain"],[141,false,"last"]])
		await group("platform",24130,[[93,false,"clock"],[78,false,"edge"]])
		await group("rail",25648,[[30,false,"glass"],[499,false,"alone"],[48,false,"door"],[101,false,"out"],[151,false,"empty"]])
		await group("dark",31302,[[103,false,"gone"],[95,true,"nothing"],[97,false,"quiet"]])
	tab.close()
	print("changes samples ",frames)
	game.sound.shutdown()
	quit(0)
