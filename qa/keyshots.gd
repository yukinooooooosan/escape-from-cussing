extends "gallery.gd"
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	if not args.has("--final"):
		for watch in [15.72,19.,5.]:
			r.begin(r.SEAT)
			for i in 1220:
				tick(i<watch*60.)
				if watch==15.72:
					await series("hall",r.age,[.62,1.71,3.53,4.7,6.72,9.63,11.04,13.56,14.58,15.46])
					await series("catch",r.left_seat,[.04,.25,.49,.72,.86,1.11,1.37,1.67,1.83,2.6])
				elif watch>18 and r.cause=="row":await series("row",r.aftershock(),[.0,.49,.71,1.04])
				elif watch==5. and r.left_seat>=0:await series("early",r.left_seat,[.3,.6,1.2])
				if r.left_seat>2.66 or r.mode==Run.Mode.LOST:break
	if not args.has("--film"):
		for key in [true,false]:
			r.begin(Run.CHASE-1)
			r.memory.has_key=key
			for i in 2250:
				tick(false)
				if key:await series("chase",r.age,[2.6,3.62,4.12,4.48,4.78,5.08,5.58,5.86,6.28,7.31,8.56,9.51,10.6,11.72,13.52,14.78,15.55,16.69,17.54,18.1])
				await series("door" if key else "loop",r.age,[18.42,18.92,19.62,19.96,20.04,20.13,20.23,20.31,20.54,21.17,21.75])
				if r.mode in [Run.Mode.LIGHT,Run.Mode.DREAM]:await series("white" if key else "bar",r.mode_time,[.26,.83,1.3,2.6,3.4,5.,5.7,6.36])
				if not key and r.mode==Run.Mode.WALK and r.x<500:await series("again",r.clock,[6.58,7.8,10.1,12.,14.])
	quit()
