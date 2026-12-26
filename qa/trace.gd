extends SceneTree
## Emit a list of input edges. 6 fixed physics ticks correspond to one of
## the Web test's render frames. Playwright replays only these input edges.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")

func _init():
	var args:=OS.get_cmdline_user_args()
	var watch:=.01 if args.has("--quick") else 15.96
	var reseat:=args.has("--reseat")
	var sustain:=args.has("--sustain")
	var look_back:=args.has("--glances")
	var rate:=10
	if args.has("--fps"): rate=int(args[args.find("--fps")+1])
	assert(60%rate==0 and rate>=10)
	var accidents:Array[String]=[]
	if args.has("--failures"):
		accidents.assign(["bench","gaze","late","early","row","room","glass","cab","hands"])
	var r:=Run.new()
	r.begin()
	var start:=rate*2
	var now:=0
	var down:=false
	var previous:=-1
	var edges:=[[rate,true,"title"],[start,false,"start"]]
	var frames:={}
	var seen:=[]
	for n in (600 if accidents else 407)*rate:
		now=start+n
		var expected:String=accidents[r.retries] if r.retries<accidents.size() else ""
		var label:String=Run.Action.keys()[r.action]
		if r.mode==Run.Mode.LOST:
			label="retry_"+r.cause
			down=r.mode_time>=2.2 and r.mode_time<2.48
			if r.mode_time>=2.48 and previous==1:
				# main.gd confirms on release, before the next physics step.
				r.retry()
		else:
			down=Controls.hold(r,watch,.334,expected,watch>1)
			if look_back and r.action==Run.Action.FREE:
				if r.x>=10718 and r.x<10843 and r.glances.pool<.6:down=true
				if r.x>=21900 and r.x<21989 and not r.triggered.has("wigs"):down=true
				if r.x>=29542 and r.x<29620 and r.glances.reflection<.67:down=true
				if r.thoughts.question=="doubt" and r.thoughts.answer==0:down=true
			if args.has("--look") and r.action==Run.Action.RIDE and r.age>=1.4 and r.glance_age<0.:down=true
			if sustain and r.action==Run.Action.RIDE and r.age>=.65:down=true
			if reseat and r.action==Run.Action.SEAT and ((r.age>=6.7 and r.age<7.1) or (r.age>=14.1 and r.age<14.5)):
				down=false
		if int(down)!=previous and n>0:
			edges.append([now,down,label])
		previous=int(down)
		for i in int(60/rate): r.tick(1./60,down)
		if sustain and r.action==Run.Action.RIDE and r.glance_age>=.5 and "first_faces" not in seen:
			frames[str(now)]="first_faces"
			seen.append("first_faces")
		if r.mode in [Run.Mode.LIGHT,Run.Mode.DREAM]:break
		if r.mode==Run.Mode.HANDS_CUTIN and r.loss.wake:continue
		if r.mode!=Run.Mode.WALK:
			if r.cause!=expected or expected=="":
				printerr("planner failed ",r.cause," expected ",expected)
				quit(1)
				return
			if r.mode==Run.Mode.LOST and r.mode_time>=1.0 and expected not in seen:
				frames[str(now)]="lost_"+expected
				seen.append(expected)
			continue
		if r.retries>0 and r.alive_time>=.52:
			var restart:="retry_"+accidents[r.retries-1]
			if restart not in seen:
				frames[str(now)]=restart
				seen.append(restart)
		if r.phone.page!="" and r.phone.age>.57 and r.phone.page in ["read","reply","meeting","unread","home_safe","week","outfits","crowd"]:
			var chat:="chat_%s_%d"%[r.phone.page,r.phone.index]
			if chat not in seen:
				frames[str(now)]=chat
				seen.append(chat)
		if r.speech in ["reply_yet","red","avert","eleven_clock","where","late_clock","nap","no_service","window","echo","wet","fringe","red_home","heels"] and r.speech_time>=.54:
			var line:="line_"+r.speech
			if line not in seen:
				frames[str(now)]=line
				seen.append(line)
		for beat in [1.27,2.12,2.86]:
			var hotel:="panel_%d"%roundi(beat*100)
			if r.lobby.choice>=beat and r.lobby.choice<Run.Lobby.LEAVE and hotel not in seen:
				frames[str(now)]=hotel
				seen.append(hotel)
		for mark in [520,1680,1860,2070,2240,2460,2920,4860,5890,6910,7430,8460,8820,9460,11166,12570,13220,13716,14200,15100,16244,17020,18110,19790,21250,22950,23100,25650,27000,28550,29750,30100,31200,31700,33120,35000,36850]:
			if r.x>=mark and not seen.has(mark):
				frames[str(now)]="x%05d"%mark
				seen.append(mark)
		for pair in [[Run.Action.BYE,1.85],[Run.Action.BAR_EXIT,.55],[Run.Action.BAR_EXIT,1.51],[Run.Action.STALL,2.2],[Run.Action.SEAT,1.4],[Run.Action.SEAT,4.4],[Run.Action.SEAT,6.4],[Run.Action.SEAT,7.9],[Run.Action.SEAT,14.3],[Run.Action.CHASE,6.28],[Run.Action.DINNER,6.26],[Run.Action.BATH,2.12],[Run.Action.BATH,6.67],[Run.Action.VANITY,1.01],[Run.Action.VANITY,3.41]]:
			var marker:="%s_%d"%[Run.Action.keys()[pair[0]],roundi(pair[1]*100)]
			if r.action==pair[0] and r.age>=pair[1] and marker not in seen:
				frames[str(now)]=marker
				seen.append(marker)
	if look_back:
		for cue in ["wet","fringe","red_home","heels"]:
			if not seen.has("line_"+cue):
				printerr("missing optional look ",cue);quit(1);return
	var quick:=args.has("--quick")
	if r.mode!=(Run.Mode.DREAM if quick else Run.Mode.LIGHT) or (not quick and r.retries!=accidents.size()) or r.memory.has_key==quick:
		printerr("planner did not reach ending with all expected failures");quit(1);return
	for why in accidents:
		if not ("lost_"+why in frames.values() and "retry_"+why in frames.values()):
			printerr("missing failure capture for ",why);quit(1);return
	if quick:
		frames[str(now+rate*2)]="wake"
		frames[str(now+rate*5)]="drink"
		# Wait until the first interactive greeting is stable.
		now+=rate*roundi(9+Run.Thoughts.REPRISE)
	else:
		frames[str(now+roundi(rate*3.6))]="messages"
		frames[str(now+roundi(rate*6.4))]="tomorrow"
		frames[str(now+roundi(rate*10.4))]="soonish"
		now+=rate*roundi(Run.EPILOGUE)
	frames[str(now+rate*5)]="again" if quick else "LIGHT"
	print(JSON.stringify({"fps":rate,"input":edges,"samples":frames,"last":now+rate*5}))
	quit()
