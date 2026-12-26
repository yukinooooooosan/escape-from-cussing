extends "gallery.gd"
## One uninterrupted route. Hesitate long enough to check the fallback
## prompts, then look at each optional sight and leave on the first key.
func test():
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	r.begin()
	# Optional silent excerpts use real 60 Hz touch physics. Skip the long
	# walks in the recording only, without seeking inside the simulation.
	var clip:=args.has("--clip")
	var excerpt:=0
	var seen:={}
	var early:=args.has("--early")
	for i in 60*385:
		var eye:=r.glances
		var use:=Controls.hold(r,7.8 if early else 14.84,.36,"",true)
		if r.action==Run.Action.STOOL:use=r.clock>=6.41 and not r.thoughts.checked
		if r.action==Run.Action.DINNER:use=r.thoughts.table_wait>=3.08 and not r.thoughts.hidden
		if r.action==Run.Action.FREE:
			if not eye.unlatched and r.x>=eye.HANDLE:use=eye.waiting>1.08
			if r.x>=eye.STREET_OPEN and eye.dress_glance<0.:use=eye.stop=="street" and eye.waiting>1.58
			if r.x>=eye.CLOCK_OPEN and eye.clock<0.:use=eye.stop=="clock" and eye.waiting>1.58
			if eye.envelope>=0. and eye.opened<0.:use=eye.stop=="mail" and eye.waiting>1.26
			if r.lobby.choice>=0 and r.lobby.choice<r.Lobby.LEAVE:use=r.lobby.wait_time>3.87 and not r.lobby.consent
			if r.x>=6935 and r.x<7050 and eye.visitor<1.:use=true
			if r.x>=10763 and r.x<10840 and eye.pool<1.:use=true
			if r.x>=13314 and r.x<13422 and eye.loafers<1.32:use=true
			if r.x>=15768 and r.x<15924 and not seen.has("audience_key") and not seen.has("audience"):use=true
			if r.x>=19783 and r.x<19900 and eye.picture<1.1:use=true
			if r.x>21250 and r.x<21365 and r.recording<1.07:use=true
			if r.x>=21926 and r.x<22030 and not seen.has("fringe"):use=true
			if r.x>=29544 and r.x<29600 and eye.reflection<1.12:use=true
			if r.thoughts.question=="doubt" and r.thoughts.answer==0:use=true
		if r.action==Run.Action.RIDE:use=r.age>.84
		tick(use)
		if r.mode!=Run.Mode.WALK:break
		if r.speech!="" and r.speech_time>=.61:seen[r.speech]=true
		if clip:
			var t:=r.alive_time
			var selected:bool=(t>=3.53 and t<8.49) or (t>=54.88 and t<60.15) or (t>=105.64 and t<109.4) or (t>=189.28 and t<197.21) or (t>=285.88 and t<290.39)
			if selected and i%3==0:
				await snap("clip_%04d"%excerpt)
				excerpt+=1
			if t>=290.4:break
			continue
		if eye.blocking() and eye.waiting>=.99:await snap("wait_"+eye.stop)
		if r.action==Run.Action.STOOL and r.clock>5.28:await snap("wait_read")
		if r.action==Run.Action.DINNER:
			var lit:=Run.Thoughts.LIT
			await series("eat",r.age,[.95,lit-.58,lit+.21,Run.Thoughts.PHONE_OFF,lit+1.,lit+1.51])
			if r.thoughts.table_wait>1.:await snap("wait_dinner")
		if r.lobby.choice>=0. and r.lobby.choice<r.Lobby.LEAVE:
			await series("nod",r.lobby.choice,[1.27,1.48,1.68,2.1,2.6,2.81,3.27])
			if r.lobby.wait_time>.68:await snap("wait_panel")
		if eye.glint>=0. and eye.glint<1.2:await series("washer",eye.glint,[.07,.20,.44,.73])
		if eye.dress_glance>=0. and eye.dress_glance<2.:await series("dress",eye.dress_glance,[.05,.33,.52,.75,1.1])
		if r.action==Run.Action.RIDE:
			await series("rail",r.age,[.58,1.58,2.3,3.91,4.86,5.92,6.83,8.89])
		if eye.pool>=0. and eye.pool<1.7:await series("water",eye.pool,[.21,.78,1.33])
		if r.speech!="" and r.speech_time>=.61:await snap(r.speech)
		if r.phone.page!="" and r.phone.age>=.59:await snap(r.phone.page+str(r.phone.index))
		if r.x>=r.CHASE:break
	print(Run.Mode.keys()[r.mode]," ",r.x," ",r.cause," ",r.alive_time," ",excerpt)
	game.sound.shutdown()
	quit(0 if r.action==Run.Action.CHASE or (clip and excerpt>490 and r.x>29674. and seen.has("wet") and seen.has("second_thought") and seen.has("red_home")) else 1)
