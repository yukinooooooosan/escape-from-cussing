extends "gallery.gd"
## Additional samples obtained only by holding, releasing or walking.
func stay(frames:int,held:bool):
	for k in frames: tick(held)

func test():
	if out=="": out=ProjectSettings.globalize_path("res://../outputs/changes")
	DirAccess.make_dir_recursive_absolute(out)
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted=true
	key(true)
	key(false)
	stay(46,false)
	await snap("salon0")
	for i in 2:
		stay(65,true)
		await snap("sign%d"%i)
		stay(38,false)
		await snap("salon%d"%(i+1))
	run.begin(5990)
	stay(146,false)
	await snap("reader")
	stay(209,false)
	await snap("tap")
	run.begin(8830)
	for i in 185:
		tick(Controls.hold(run))
		if i in [25,38,59,91,114,145,171]:
			await snap("swing%03d"%i)
	run.begin(10850)
	stay(47,false)
	await snap("park0")
	stay(68,true)
	await snap("park1")
	stay(36,false)
	await snap("park2")
	stay(198,false)
	await snap("park3")
	for before in [true,false]:
		run.begin(15230)
		for i in 324:
			tick(run.x>15413 if before else Controls.hold(run))
			if before:
				if run.mode==Run.Mode.HIT:
					await snap("seen")
					break
			elif i in [173,189,197,231,265,295]:
				await snap("cover%03d"%i)
	run.begin(28339)
	stay(20,false)
	await snap("door")
	print("changes samples ",snaps)
	quit()
