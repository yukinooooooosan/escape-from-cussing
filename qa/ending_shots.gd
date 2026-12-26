extends "gallery.gd"
## Finish from the title, capture the last thought, then tap back to the street.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	press(true)
	press(false)
	for i in 60*400:
		tick(Controls.hold(r,15.8))
		if r.mode==Run.Mode.LIGHT and r.mode_time>=10.5:break
	if r.mode!=Run.Mode.LIGHT or not r.memory.has_key:
		game.sound.shutdown()
		quit(1)
		return
	for i in 60*10:
		tick(i>=546 and i<554)
		if i%3==0:await snap("%04d"%frames)
	game.sound.shutdown()
	print("frames ",frames," back to title ",r.returned)
	quit(0 if r.returned and game.street.visible else 1)
