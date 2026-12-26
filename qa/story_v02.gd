extends SceneTree
const Run=preload("res://scripts/journey.gd")
const DT:=1./60.
var errors:=0

func verify(ok:bool,what:String):
	if not ok:
		errors+=1
		printerr("FAIL ",what)

func _init():
	var r:=Run.new()
	r.begin(Run.Lobby.START)
	for i in 300:
		r.tick(DT,false)
		if r.speech=="outfit":break
	var start:=r.x
	var lines:=[]
	for i in 680:
		r.tick(DT,true)
		if r.speech in Run.Lobby.APPEAL and r.speech not in lines:lines.append(r.speech)
	verify(lines==Run.Lobby.APPEAL and r.x==start and r.lobby.man>start+125.,"four reactions while waiting")
	r.tick(DT,false)
	verify(r.speech=="outfit" and r.lobby.pressure==0,"resume interrupted conversation")
	var beats:=[]
	var selections:=0
	for i in 1800:
		r.tick(DT,r.lobby.wait_time>.12 and not r.lobby.consent)
		for cue in r.cue_queue:
			if cue[0]=="panel":
				selections+=1
				verify(r.lobby.choice>=Run.Lobby.TOUCH and r.lobby.choice<Run.Lobby.TOUCH+DT,"207 contact")
				verify(r.speech=="silence" and r.lobby.locked(),"no answer before selection")
		r.cue_queue.clear()
		if r.speech!="" and r.speech not in beats:beats.append(r.speech)
		if r.speech=="cheap":verify(r.x==Run.Lobby.PANEL,"both stop at the panel")
		if r.waiting():break
	verify(selections==1,"207 single beep")
	verify(beats==["outfit","dining","cheap","silence","ready","promised","water"],"lobby sequence "+str(beats))
	verify(r.waiting() and r.x==Run.BATH,"room entrance")
	for turn in [true,false]:
		r.begin(Run.HOME)
		var mail:=[]
		for i in 1850:
			var tap:=r.glances.envelope>.54 and r.glances.opened<0.
			r.tick(DT,tap or (turn and r.thoughts.question=="doubt" and r.thoughts.answer==0))
			if r.phone.page!="" and r.phone.page not in mail:mail.append(r.phone.page)
			if r.x>=Run.DARK:verify(r.phone.page=="","darkness must be clear")
			if r.speech=="echo":break
		verify(mail==["week","outfits","remember","met" if turn else "knew","crowd"],"return messages "+str(mail))
		verify(r.speech=="echo" and r.thoughts.question=="","no final choice prompt")
		for i in 60:r.tick(DT,true)
		verify(r.cause=="hands","turn during the voice")
		r.retry()
		verify(r.x==31660 and r.speech=="" and r.phone.page=="","clear retry before voice")
		for i in 240:r.tick(DT,false)
		verify(r.action==Run.Action.CHASE and r.mode==Run.Mode.WALK,"walk beyond the voice")
	print("V02 errors=",errors)
	quit(int(errors>0))
