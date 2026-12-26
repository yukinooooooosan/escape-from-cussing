extends "gallery.gd"
## Play the previous night right through to the next morning.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	var invert:=args.has("--inverse")
	for step in 60*660:
		var again:=r.thoughts.again
		var turn:=again==invert
		var night:="b_" if again else "a_"
		var pair:=turn and r.x>8460 and r.x<8715 and not r.thoughts.watched_pair
		tick(pair or Controls.hold(r,15.8 if again else 7.8,.35,"",turn))
		if r.mode==Run.Mode.LIGHT:
			await series("light",r.mode_time,[1.5,3.8,5.42,6.37,6.88,8.88,10.8,14.9])
			if r.mode_time>15.1:break
		if r.mode==Run.Mode.DREAM and r.mode_time>1.82:await snap("dream")
		if r.mode not in [Run.Mode.WALK,Run.Mode.DREAM,Run.Mode.LIGHT,Run.Mode.HANDS_CUTIN]:break
		if r.phone.page!="" and r.phone.age>.58:await snap(night+r.phone.page+str(r.phone.index))
		if r.phone.page=="reply" and r.phone.age>=2.27:await snap(night+"history")
		if r.speech=="lied" and r.speech_time>=.58:await snap(night+"arrival")
		if r.action==Run.Action.BYE:await series(night+"bye",r.age,[.7,1.92])
		if r.action==Run.Action.SEAT:await series(night+"film",r.age,[3.,6.66,14.3])
		if r.action==Run.Action.DINNER:await series(night+"meal",r.age,[2.6,4.32,6.36])
		if r.action==Run.Action.BATH:await series(night+"bath",r.age,[1.24,3.15,4.63])
		if r.action==Run.Action.CHASE:await series(night+"run",r.age,[5.9,9.1,12.64,14.95,15.53,20.18])
		if r.mirror.contact>=.52 and not r.mirror.passed:await snap(night+"contact")
		if r.thoughts.platform_wave>.72:await snap(night+"wave")
		if r.speech_time>.45 and r.speech in ["unwanted","trouble","bring","busy","busy","call","unwanted","answer","reply_yet","waste","water","pose","pose_again","waste","suit_fit","expensive","always_say","thanks","me_too","next_week","nextphoto","otherphoto","rest","hundred","many","pretty","meal","over","age","stand","sailor","later","skirt","lose_face","invite","weeks","always","textme","together","short","watch","after","sometimes","almost","flow","staring","still_here","easier","wish","wrong","later","stopped","sorry"]:
			await snap(night+r.speech)
	print(Run.Mode.keys()[r.mode]," ",r.x," ",r.cause)
	game.sound.shutdown()
	quit(0 if r.mode==Run.Mode.LIGHT else 1)
