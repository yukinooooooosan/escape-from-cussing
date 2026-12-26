extends "gallery.gd"
## Use the actual keyless ending to check the cut and both goodbyes.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	press(true)
	press(false)
	for i in 60*390:
		tick(Controls.hold(r,7.8))
		if args.has("--clip"):
			if i%6==0 and (r.x<620 or r.mode==Run.Mode.DREAM):
				await snap("%04d"%frames)
			if r.thoughts.again and r.x>610:break
			continue
		if r.mode==Run.Mode.DREAM:
			await series("wake",r.mode_time,[.29,1.8,4.8,6.33])
		elif r.mode==Run.Mode.WALK:
			var n:="again" if r.thoughts.again else "first"
			if r.action==Run.Action.STOOL:
				await series(n,r.mode_time,[.8,2.35,5.6,9.,11.3,16.,17.5])
				await series(n+"cut",r.age-r.counter_cut()+1.,[.82,.99])
			elif r.action==Run.Action.FREE and r.x<Run.WAVE:
				await series(n+"walk",r.age,[.12,.44,.85])
			elif r.action==Run.Action.BYE:
				await series(n+"bye",r.age,[.6,1.91])
			elif r.x>610 and r.thoughts.again:break
		elif r.mode==Run.Mode.LOST:break
	print("second goodbye ",r.x," frames ",frames)
	game.sound.shutdown()
	quit(0 if r.thoughts.again and r.x>610 and r.wave_age>0. else 1)
