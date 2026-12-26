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
	var elapsed:=0.
	var early:=args.has("--early")
	for i in 60*385:
		var eye:=r.glances
		var use:=Controls.hold(r,7.8 if early else 14.84,.36,"",true)
		if r.action==Run.Action.STOOL:use=r.clock>=6.41 and not r.thoughts.checked
		if r.action==Run.Action.DINNER:use=r.thoughts.table_wait>=3.08 and not r.thoughts.hidden
		if r.action==Run.Action.FREE:
			if not eye.unlatched and r.x>=eye.HANDLE:use=eye.waiting>1.08
			if r.x>=eye.STREET_OPEN and eye.coat<0.:use=eye.stop=="street" and eye.waiting>1.58
			if r.x>=eye.CLOCK_OPEN and eye.clock<0.:use=eye.stop=="clock" and eye.waiting>1.58
			if eye.envelope>=0. and eye.opened<0.:use=eye.stop=="mail" and eye.waiting>1.26
			if r.lobby.choice>=0 and r.lobby.choice<r.Lobby.LEAVE:use=r.lobby.wait_time>3.87 and not r.lobby.consent
			if r.x>=6935 and r.x<7050 and eye.visitor<1.:use=true
			if r.x>=10763 and r.x<10840 and eye.pool<1.:use=true
			if r.x>=13314 and r.x<13422 and eye.loafers<1.32:use=true
			if r.x>=15768 and r.x<15924 and not marks.has("audience_key") and not marks.has("audience"):use=true
			if r.x>=19783 and r.x<19900 and eye.picture<1.1:use=true
			if r.x>21250 and r.x<21365 and r.recording<1.07:use=true
			if r.x>=29544 and r.x<29600 and eye.reflection<1.12:use=true
			if r.thoughts.question=="doubt" and r.thoughts.answer==0:use=true
		if r.action==Run.Action.RIDE:use=r.age>.84
		tick(use)
		if r.mode!=Run.Mode.WALK:break
		if eye.blocking() and eye.waiting>=.99:await snap("wait_"+eye.stop)
		if r.action==Run.Action.STOOL and r.clock>5.28:await snap("wait_read")
		if r.action==Run.Action.DINNER:
			await series("eat",r.age,[2.,2.79,3.32,3.58,4.09])
			if r.thoughts.table_wait>1.:await snap("wait_dinner")
		if r.lobby.choice>=0. and r.lobby.choice<r.Lobby.LEAVE:
			await series("nod",r.lobby.choice,[1.27,1.48,1.68,2.1,2.6,2.81,3.27])
			if r.lobby.wait_time>.68:await snap("wait_panel")
		if eye.coat>=0. and eye.coat<2.:await series("twin",eye.coat,[.05,.33,.52,.75,1.1])
		if r.action==Run.Action.RIDE:
			await series("rail",r.age,[.58,1.58,2.3,3.91,4.86,5.92,6.83,8.89])
		if eye.pool>=0. and eye.pool<1.7:await series("water",eye.pool,[.21,.78,1.33])
		if r.speech!="" and r.speech_time>=.61:await snap(r.speech)
		if r.phone.page!="" and r.phone.age>=.59:await snap(r.phone.page+str(r.phone.index))
		if r.x>=r.CHASE:break
		elapsed=i/60.
	print(Run.Mode.keys()[r.mode]," ",r.x," ",r.cause," ",elapsed)
	game.sound.shutdown()
	quit(0 if r.action==Run.Action.CHASE else 1)
