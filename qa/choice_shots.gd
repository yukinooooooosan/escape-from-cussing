extends "gallery.gd"
## First night, look back, leave the movie early. Second night, keep walking.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	for i in 60*620:
		var again:=r.thoughts.again
		var pair:=not again and r.x>8510 and r.x<8715 and not r.thoughts.watched_pair
		tick(pair or Controls.hold(r,15.8 if again else 4.8,.35,"",not again))
		if r.mode==Run.Mode.DREAM:
			if r.mode_time>=1.2:await snap("dream")
			continue
		if r.loss.wake:continue
		if r.mode!=Run.Mode.WALK:break
		var night:="b" if again else "a"
		if r.thoughts.question!="" and r.thoughts.since>.56:await snap(night+r.thoughts.question)
		for x in [1060,7520,8075,8280,8590,13290,13900,17960,21957,25828,26580,30220,30900]:
			if r.x>=x:await snap(night+"x"+str(x))
		match r.action:
			Run.Action.SEAT:await series(night+"film",r.age,[2.86,4.94,5.98,8.78,9.61,12.4,14.8])
			Run.Action.BATH:await series(night+"bath",r.age,[1.52,3.33,4.61])
			Run.Action.VANITY:await series(night+"lip",r.age,[3.11])
		if r.speech in ["together","wish","nearby","stopped","go","what","echo"] and r.speech_time>.43:await snap(night+r.speech)
	print(Run.Mode.keys()[r.mode]," ",r.x," ",r.cause)
	quit(0 if r.mode==Run.Mode.LIGHT else 1)
