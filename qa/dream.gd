extends SceneTree
## Play two nights in one session with no direct changes to story state.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")

func _init():
	var r:=Run.new()
	r.begin()
	var woke:=false
	var first:=false
	var drink:=false
	var wave:=false
	var memories:=false
	var second_key:=false
	var verdict:=1
	for i in 60*620:
		r.tick(1./60.,Controls.hold(r,15.8 if woke else 4.8,.35,"",not woke))
		if r.mode==Run.Mode.HANDS_CUTIN and r.loss.wake:continue
		if r.mode==Run.Mode.DREAM:
			if not woke:
				if not memories or r.checkpoint!=0 or r.shoe_count!=2 or r.no_hairpiece or r.no_bag or r.memory.watched!=0. or not r.memory.goodbye.poses.is_empty() or r.memory.answered or r.retries!=0:break
				woke=true
			if r.speech=="dream":first=true
			if first and r.speech=="drink":drink=true
		elif r.mode==Run.Mode.WALK:
			if not woke and r.x>Run.BATH:memories=r.memory.answered and not r.memory.has_key
			if drink and r.action==Run.Action.BYE and r.wave_age>0.:wave=true
			if wave and r.x>Run.BATH:second_key=r.memory.has_key and not r.memory.answered and r.memory.watched>=Run.Marks.KEY_FRAME
		else:
			if r.mode==Run.Mode.LIGHT and second_key and r.memory.has_key:verdict=0
			break
	print("Two nights: woke ",woke,", dialogue ",first and drink,", new goodbye ",wave,", second key ",second_key,", end ",Run.Mode.keys()[r.mode])
	quit(verdict)
