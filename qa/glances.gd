extends SceneTree
## A player can wait, look and reconsider. A short tap must not count as
## seeing an apparition, and its line should not repeat on a second look.
const Run=preload("res://scripts/journey.gd")
const Text=preload("res://scripts/dialogue.gd")
const Pilot=preload("controls.gd")
const Eye=Run.Glances
const DT:=1./60.
var checks:=0
var errors:=0

func verify(condition:bool,detail:String):
	checks+=1
	if not condition:
		errors+=1
		printerr("FAIL ",detail)

func walk(r:Run,frames:int,use:=false)->Array:
	var said:=[]
	var before:=r.speech
	for i in frames:
		r.tick(DT,use)
		if r.speech!=before and r.speech!="":said.append(r.speech)
		before=r.speech
	return said

func waiting():
	var r:=Run.new()
	r.begin()
	walk(r,440)
	verify(r.action==Run.Action.STOOL and r.speech=="reply_yet" and Text.guide(r)!="","the question waits for a tap")
	walk(r,1,true)
	walk(r,41)
	verify(r.phone.page=="read" and r.speech=="read","read receipt and reply")
	for spec in [[Eye.KNOCK,"bar"],[Eye.STREET_STOP,"street"],[Eye.CLOCK_STOP,"clock"],[Eye.MAIL_STOP,"mail"]]:
		var point:float=spec[0]
		r.begin(point-154.)
		walk(r,5*60)
		verify(r.x==point and r.glances.stop==spec[1] and Text.guide(r)!="","wait at "+str(point))
		if point==Eye.KNOCK:verify(is_zero_approx(r.bar_open()),"door remains shut")
		walk(r,1,true)
		walk(r,45)
		if spec[1] in ["clock","street"]:
			verify(r.x==point and r.glances.blocking(),"tap cannot bypass a full turn")
			var line:="red" if spec[1]=="street" else "eleven_clock"
			verify(walk(r,70,true).has(line) and not r.glances.blocking(),"see "+line)
			verify(not walk(r,150,true).has(line),"one line per hold "+line)
			walk(r,76)
			verify(r.x>point,"walk again "+line)
		else:
			verify(not r.glances.blocking() and r.x>point,"tap can proceed "+str(point))
			if spec[1]=="mail":verify(r.phone.page=="outfits","open anonymous message")
	r.begin(Run.DINNER_ENTRY-60.)
	r.left_seat=8.
	var table:=walk(r,480)
	verify(table.slice(0,3)==["long_time","really","glad"],"the greeting starts the meal")
	verify(Text.speaker("long_time")==Run.Phone.DINNER_NAME and Text.speaker("outfit")==Run.Phone.DINNER_NAME,"same speaker at dinner and in the lobby")
	verify(r.x==Run.Lobby.START and r.speech=="expecting","dinner conceals the move to the lobby")
	verify(r.action==Run.Action.DINNER and table.has("expecting") and not r.thoughts.hidden,"the lit phone draws a comment")
	walk(r,1,true)
	var response:=walk(r,1200)
	verify(r.thoughts.hidden and r.lobby.locked() and response.has("second_thought"),"he waits, his voice follows")
	walk(r,260,true)
	verify(r.lobby.consent and r.triggered.has("select") and r.x>Run.Lobby.PANEL and r.lobby.pressure==0,"holding a nod is not a second turn")

func reactions():
	var r:=Run.new()
	for spec in [[6908,"recognise"],[10763,"wet"],[13285,"loafers"],[19780,"portrait"],[21280,"angle"],[21866,"fringe"],[29480,"red_home"],[30275,"heels"]]:
		r.begin(float(spec[0]))
		if spec[1]=="wet":r.swing_age=.4
		if spec[1]=="loafers":
			r.handoff=true
			r.triggered[Run.Action.STALL]=true
		if spec[1]=="portrait":r.leaving_bath=.7
		if spec[1]=="heels":r.thoughts.ask("doubt")
		var line:String=spec[1]
		verify(not walk(r,3,true).has(line) and not walk(r,34).has(line),"small motion "+line)
		var said:=walk(r,175,true)
		verify(said.count(line)==1,"look "+line+" "+str(r.x)+" "+str(said))
		if line=="heels":verify(r.thoughts.answer==1,"choice waits for the same gesture")
		walk(r,4)
		verify(not walk(r,75,true).has(line),"look again "+line)
	for offset in [20661.,20785.,21109.,21584.]:
		r.begin(Run.VANITY-1.)
		var lines:=[]
		var prev:=""
		for i in 60*23:
			r.tick(DT,r.x>=offset and not r.saw_face)
			if r.speech!=prev and r.speech!="":lines.append(r.speech)
			prev=r.speech
			if r.x>=22170.:break
		for id in ["hundred","pretty","angle","forgotten","annoyed"]:
			verify(lines.count(id)==1,"salon "+str(offset)+" "+id+" "+str(lines))
		verify(lines.find("hundred")<lines.find("pretty") and lines.find("pretty")<lines.find("angle"),"memory before reaction")
	# A turn just as the invitation arrives must not swallow her reply.
	r.begin(21271.)
	r.saw_face=true
	var salon:=[]
	for i in 540:
		r.tick(DT,r.x>=21866 and not r.triggered.has("wigs"))
		if r.speech!="" and r.speech not in salon:salon.append(r.speech)
		if r.x>=22230:break
	verify(salon==["forgotten","annoyed","fringe"],"invitation before the wigs "+str(salon))
	for t in [-1.,.76,4.85,5.52,6.48,7.65]:
		r.begin(Run.ABOARD)
		var down:=false
		var said:=[]
		var prev:=""
		for n in 60*24:
			var press:bool=t>=0. and not down and r.age>=t
			r.tick(DT,press)
			down=down or press
			if r.speech!="" and prev!=r.speech:said.append(r.speech)
			prev=r.speech
			if r.action==Run.Action.RIDE and r.age>7.89 and r.speech!="":verify(false,"silent reflection")
		verify(said.count("window")==int(t>=0) and "lied" not in said and said.count("announcement")==1 and said.count("nap")==1,"one train response at "+str(t)+" "+str(said))

func terminus():
	var r:=Run.new()
	for again in [false,true]:
		r.begin(Run.ABOARD)
		r.thoughts.again=again
		var speech:=walk(r,60*42)
		verify("announcement" in speech and "nap" in speech and "overslept" in speech,"wake before arrival")
		verify(r.terminal.d==r.terminal.STOP and r.phone.page=="" and Text.guide(r)!="","wait for a second look")
		walk(r,1,true)
		walk(r,60)
		verify(r.terminal.watch<0.,"a tap does not read the clock")
		var clock:=walk(r,60*4,true)
		verify(clock==["eleven_again" if again else "late_clock"] and r.terminal.friend<0.,"clock for this night")
		walk(r,60*3)
		walk(r,60*12,true)
		verify(r.phone.page=="home_safe" and r.terminal.sent<0. and Text.guide(r)!="","holding before the prompt never replies")
		walk(r,2)
		walk(r,1,true)
		walk(r,84)
		verify(r.phone.page=="week" and r.terminal.taxi<0.,"reply arrives before the signal fails")
		var street:=walk(r,60*16)
		verify("no_service" in street and r.glances.stop=="mail" and r.terminal.screen==1.,"a notification arrives out of coverage")
		walk(r,1,true)
		verify(r.phone.page=="outfits" and r.terminal.taxi>5.,"read messages without signal")

func rank():
	var r:=Run.new()
	for offset:float in [-1.,0.,.5,1.]:
		r.begin(Run.ABOARD)
		r.thoughts.again=true
		r.memory.has_key=true
		var sign:=r.terminal
		var visible:=0
		var clear:=true
		var held:=offset<0.
		var limit:=lerpf(sign.OFFER,sign.PASS,offset)
		for i in 4800:
			var down:=Pilot.hold(r)
			if held and sign.sent>=0.:down=true
			if sign.sent>=1.15 and sign.taxi<=1. and sign.d<sign.RANK:
				clear=clear and sign.screen==1.
			if sign.offered():
				visible+=1
				clear=clear and sign.screen==0. and r.phone.page=="" and Text.guide(r)=="タップで乗る"
				if not held and sign.d+r.speed()*DT>limit:down=true
			r.tick(DT,down)
			if r.showing_loss() or r.x>Run.HOME+300.:break
		verify(visible>0 and clear,"readable cab, no phone")
		if held:
			verify(visible>105 and r.cause=="" and r.triggered.has("main_road"),"holding the reply walks past the cab")
			continue
		verify(r.cause=="cab" and sign.d>=sign.DOOR-14. and sign.d<=sign.PASS,"board at "+str(offset))
		var audio:=[]
		for i in 510:
			r.tick(DT,false)
			for cue in r.cue_queue:
				audio.append(cue[0])
				if r.loss.time>=5. and r.loss.time<6.:verify(false,"quiet yellow")
				if cue[0]=="wax":verify(absf(r.loss.time-6.08)<DT,"brush timing")
		verify(audio==["cloth","close","tread","wax","cloth"] and r.mode==Run.Mode.LOST,"cab foley "+str(audio))
		r.retry()
		verify(r.memory.has_key and r.thoughts.again and r.in_terminal() and r.terminal.d==sign.RANK and r.terminal.screen==0.,"restart before rank with key and night")
		var lines:=walk(r,60*12)
		verify(r.glances.stop=="mail" and "main_road" in lines and "no_service" not in lines and r.terminal.screen==1.,"no second reply before next notice")

func measured():
	var r:=Run.new()
	r.begin()
	var edges:=0
	var quiet:=0.
	var longest:=0.
	var seen:=[]
	for i in 60*400:
		var down:=Pilot.hold(r,15.8,.35,"",false)
		if down and not r.pressed:edges+=1
		if r.action!=Run.Action.CHASE:
			quiet=0. if down else quiet+DT
			longest=maxf(longest,quiet)
		r.tick(DT,down)
		if r.speech!="" and r.speech not in seen:seen.append(r.speech)
		if r.mode!=Run.Mode.WALK:break
	verify(r.mode==Run.Mode.LIGHT and r.memory.has_key,"minimal input reaches light")
	verify(edges==16 and longest<42. and r.clock<390.,"input pacing")
	for id in ["red","avert","eleven_clock","echo"]:verify(id in seen,"route includes "+id)
	for id in ["recognise","wet","loafers","portrait","angle","fringe","red_home","heels","audience_key","window"]:
		verify(id not in seen,"walking past "+id)
	print("To LIGHT ",snappedf(r.clock,.01),"s, presses ",edges,", longest free stretch before chase ",snappedf(longest,.01),"s")

func _init():
	waiting()
	reactions()
	terminus()
	rank()
	measured()
	for id in Text.WORDS:
		verify(Text.WORDS[id].begins_with("「")==(Text.speaker(id)!=""),"voice "+id)
	verify(Text.speaker("bye")=="友人" and Text.speaker("echo")=="背後の声","same words, different sources")
	print("glance checks=",checks," failures=",errors)
	quit(int(errors>0))
