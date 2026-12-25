extends "gallery.gd"
## Keep the gestures recorded on the walk to the cinema.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	for i in 14000:
		tick(Controls.hold(r,15.82))
		if r.x<13500:continue
		if args.has("--movie"):
			if i%5==0 and (r.x<14360 or (r.x>15110 and r.x<15650 and r.age<8.6) or (r.x>16600 and r.x<17150)):
				await snap("shot_%04d"%frames)
			if r.x>17300:break
			continue
		await series("hall",r.x,[13665,13716,13800,13960,14120,14360,14610,14950,15250,15496,15850,16400,16620,16850,16878,16920,17030,17260])
		if r.action==Run.Action.SEAT:
			await series("seat",r.age,[1.3,1.8,2.5,3.5,4.4,5.1,6.5,9.38,11.2,14.19,15.4])
		if r.left_seat>=0:await series("catch",r.left_seat,[.44,.83,1.3])
		if r.x>17300:break
	quit(0 if r.x>17300 and r.memory.has_key else 1)
