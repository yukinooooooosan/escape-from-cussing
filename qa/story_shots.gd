extends "gallery.gd"
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	for i in 60*650:
		var night:=r.thoughts.again
		var turn:=not night
		var pair:=turn and r.x>8460 and r.x<8715 and not r.thoughts.watched_pair
		var hall:=turn and r.x>=18150 and r.x<18220 and not marks.has("hurry")
		var home:=turn and r.thoughts.question=="doubt" and r.thoughts.answer==0
		tick(pair or hall or home or Controls.hold(r,15.8 if night else 7.8,.35,"",turn))
		if r.mode==Run.Mode.LIGHT:
			await series("light",r.mode_time,[1.51,4.,6.8,10.82,14.])
			if r.mode_time>14.3:break
		if r.mode==Run.Mode.DREAM and r.mode_time>1.82:await snap("dream")
		if r.mode not in [Run.Mode.WALK,Run.Mode.DREAM,Run.Mode.LIGHT,Run.Mode.HANDS_CUTIN]:break
		for x in [620,2900,6480,6830,6970,8420,12497,17480,17550,17650,17720,18124,18445,22100,23200,26500,31580]:
			if r.x>=x:await snap(str(x))
		if r.phone.page!="" and r.phone.age>.62:await snap(r.phone.page+str(r.phone.index))
		if r.action==Run.Action.SEAT:await series("seat",r.age,[1.26,2.84,14.3])
		if r.action==Run.Action.CHASE:await series("run",r.age,[8.5,19.8])
		if r.speech_time>.58 and r.speech!="":await snap(r.speech)
	print(Run.Mode.keys()[r.mode]," ",r.x," ",r.cause)
	game.sound.shutdown()
	quit(0 if r.mode==Run.Mode.LIGHT else 1)
