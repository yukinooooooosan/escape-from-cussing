extends "gallery.gd"
## Rehearse either platform choice, then board, look at the glass and alight.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin(22650.)
	r.thoughts.again=args.has("--again")
	r.memory.has_key=not args.has("--early")
	var turn:=not args.has("--ignore")
	for i in 60*52:
		var look:=args.has("--hold") and r.action==Run.Action.RIDE and r.age>2.59 and r.age<4.03
		if args.has("--sustain"):look=r.action==Run.Action.RIDE and r.age>=.65
		if r.action==Run.Action.RIDE and args.has("--tap") and r.age>=1.4 and r.glance_age<0.:look=true
		tick(look or Controls.hold(r,15.8,.35,"",turn))
		if r.x<24565:continue
		if args.has("--clip"):
			if i%3==0:await snap("%04d"%frames)
		else:
			if r.action in [Run.Action.BOARD,Run.Action.ARRIVE]:
				await series(Run.Action.keys()[r.action],r.age,[.58,1.46,1.54,2.32,2.98])
			if r.on_train():
				await series("glass",r.window_time(),[1.83,2.43,3.43,3.69,4.8,5.32,6.72,7.32,7.82,8.31,9.14,9.77,10.12,11.3,12.,12.64])
			for x in [28135,28795,29170,29450,29725,30060]:
				if r.x>=x:await snap("x"+str(x))
		if r.x>=30061:break
	print(r.x," gaze=",r.gaze_side," frames=",frames)
	game.sound.shutdown()
	quit(int(r.x<30061 or r.gaze_side!=turn))
