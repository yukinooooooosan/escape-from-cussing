extends "gallery.gd"
## Follow the regular route so every sign is photographed with its foreground.
const STOPS:={
	"rose":340, "events":1150, "landing":1850,
	"gate":6390, "map":6610, "cinema":14200,
	"check_in":17780, "lift":18120, "vanity":20450,
}

func test():
	if output=="":output=ProjectSettings.globalize_path("res://../outputs/venues")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	var labels:=STOPS.keys()
	for i in 15000:
		tick(Controls.hold(r,16.49))
		if r.mode!=Run.Mode.WALK:break
		if r.x>=STOPS[labels[frames]]:
			await snap(labels[frames])
			if frames==labels.size():break
	tab.close()
	game.sound.shutdown()
	print("Venue frames ",frames,"/",labels.size())
	quit(int(frames!=labels.size()))
