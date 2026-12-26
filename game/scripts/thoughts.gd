extends RefCounted
## The walk, never the UI, decides the answer. A phone page runs separately
## from speech. Neither may defer a trigger to the next room.
const PAIR_START:=8365.
const PAIR_END:=8715.
const PLATFORM:=23030.
const OPENING:=14.35
const REPRISE:=8.95
const COUNTER:=[
	[1.82,"bye",1.65],[3.58,"reply_yet",1.24],[4.94,"read",1.74],
	[6.79,"send_again",1.64],[8.54,"lose_face",1.82],[10.47,"meal",1.37],
	[11.96,"weeks",1.59],[13.66,"decline",1.09],[14.87,"invite",2.66]
]
const REPEAT_COUNTER:=[
	[1.79,"yet",1.23],[3.14,"what_is",1.14],[4.38,"nothing",1.26],
	[5.82,"leaving",1.49],[7.43,"bye",1.59],[9.13,"already",2.21]
]
const FRIEND:=["bye","reply_yet","send_again","meal","decline","cute","always","textme","eleven","what_is"]
var glance:=-1.
var question:=""
var since:=0.
var answer:=0
var fade:=0.
var watched_pair:=false
var again:=false
var last_answer:=false
var last_pair:=false
var last_exit:=-1.
var last_take
var counter_index:=0
var platform_wave:=-1.

func next_night(r):
	again=true
	last_answer=r.memory.answered
	last_pair=r.thoughts.watched_pair
	last_exit=r.memory.watched
	last_take=r.memory.street

func restore(old,checkpoint:float):
	again=old.again
	last_answer=old.last_answer
	last_pair=old.last_pair
	last_exit=old.last_exit
	last_take=old.last_take
	watched_pair=old.watched_pair and checkpoint>=9530.

func counter(r):
	var scene:=REPEAT_COUNTER if again else COUNTER
	var time:float=r.age+(REPRISE if again else OPENING)
	if time>=(.91 if again else 2.69) and r.once("read"):
		r.phone.show("check" if again else "read",true)
	if counter_index<scene.size() and time>=scene[counter_index][0]:
		var beat:Array=scene[counter_index]
		r.say(beat[1],beat[2])
		counter_index+=1

func ask(id:String):
	question=id
	since=0.
	fade=0.
	answer=0

func settle(turned:bool):
	answer=1 if turned else -1
	fade=.5

func tick(r,dt:float,use:bool):
	since+=dt
	if platform_wave>=0:platform_wave+=dt
	if fade>0.:
		fade=maxf(0.,fade-dt)
		if fade==0.:question=""
	if r.wave_age>=0 and r.x<1600:
		if r.wave_age>=1.08 and r.once("always"):r.say("always",1.11)
		if r.wave_age>=2.24 and r.once("wave"):r.say("wave",1.61)
		if r.wave_age>=3.95 and r.once("textme"):r.say("textme",2.08)
	if glance>=0:glance+=dt
	if r.action!=r.Action.FREE:return
	if r.hawk_age>=0 and r.x<5300:
		if r.hawk_response==0 and question=="":
			ask(("repeat" if last_answer else "missed") if again else "street")
		if r.hawk_response!=0:
			var yes:bool=r.hawk_response==1
			if question!="" and answer==0:settle(yes)
			var age:float=r.hawk_age-r.hawk_leave
			if age>=1.94 and r.once("reply"):r.say("predicted" if again else ("loud" if yes else "safe"),1.56)
			if yes and age>=3.61 and r.once("regret"):r.say("left",2.37)
	if r.x>=PAIR_START and r.x<PAIR_END and r.once("pair_question"):ask("pair")
	if question=="pair" and answer==0:
		if use and r.motion.look>=.9:
			watched_pair=true
			glance=0.
			settle(true)
			r.say("staring" if again else "together",2.24)
		elif r.x>=PAIR_END:
			settle(false)
			r.say("nearby",1.51)
	if r.x<9220 and r.speech_time+dt>=r.speech_life and r.speech!="":
		match r.speech:
			"together":r.say("wish",1.53)
			"wish":r.say("unwanted",1.96)
			"nearby":r.say("done",2.14)
	if r.x>=PLATFORM and r.x<24000 and r.sees_commuter() and r.once("platform_question"):
		ask("again_platform" if again else "platform")
	if question in ["platform","again_platform"] and answer==0:
		if r.gaze_side:
			settle(true)
			if again:platform_wave=0.
			if again:r.say("polite",1.63)
		elif not r.sees_commuter():
			settle(false)
			r.say("go",1.93)
	if question=="doubt" and answer==0:
		if use and r.motion.look>.88:
			settle(true)
			r.phone.show("met",true)
		elif r.x>=30505:
			settle(false)
			r.phone.show("knew",true)

func walk(r,old:float):
	# Crossings may repeat in the mirror corridor, but a message never does.
	if r.x<r.CALL:
		if r.cross_at(old,1265) and r.wave_age>=0:r.say("sent" if again else "makeup",2.52)
		if r.cross_at(old,1832):r.say("fresh" if again else "waste",2.71)
		if r.cross_at(old,2070):r.phone.show("invite")
		if r.cross_at(old,2172):r.say("knew" if again else "wrong",1.19)
		if r.cross_at(old,2344):r.say("shorter" if again else "short",2.18)
	elif r.x<r.TREE:
		if r.cross_at(old,3940):r.phone.show("reply",true)
		if r.cross_at(old,4678) and r.speech=="":r.say("handy",1.63)
		if r.cross_at(old,4930):r.phone.show("work")
		if again and r.cross_at(old,4980):r.say("same",1.94)
		if r.cross_at(old,5380):r.say("kind" if again else "want",2.55)
	elif r.x<12000:
		if r.cross_at(old,6070):r.phone.show("wear")
		if r.cross_at(old,6350):r.say("sailor",2.71)
		if r.cross_at(old,7810):r.say("close_call",1.65)
		if r.cross_at(old,8090):r.say(("still_here" if last_pair else "which_face") if again else "public",1.87)
		if r.cross_at(old,9160):r.phone.show("suit")
		if r.cross_at(old,9210):r.say("suit_fit",2.19)
		if r.cross_at(old,9430):r.say("expensive",1.98)
		if r.cross_at(old,10680):r.phone.show("where")
	elif r.x<r.SEAT:
		if r.cross_at(old,13160):r.say("shoes" if again else "tight",1.98)
		if r.cross_at(old,13410):r.phone.show("eta")
		if r.cross_at(old,13590):r.say("easier",2.10)
		if again and r.cross_at(old,14020):r.say("seen",2.03)
		if r.cross_at(old,14456):r.say("after" if again else "age",2.41)
		if r.cross_at(old,14538):r.phone.show("meeting")
		if r.cross_at(old,14930):r.say("sure" if again else "come_here",1.94)
		if r.cross_at(old,14948):r.phone.show("chair")
	elif r.x<r.BATH:
		if r.left_seat<0 and r.checkpoint<17600:return
		if r.cross_at(old,16385):r.phone.show("dinner")
		if r.cross_at(old,16610):r.say("hungry",2.26)
		if r.cross_at(old,17102):r.say("long_time",1.67)
	elif r.x<22560:
		if r.cross_at(old,20075):r.say("back" if again else "belong",2.29)
		if r.cross_at(old,20790) and not again:r.say("pretty",2.85)
		if r.cross_at(old,20960) and again:r.say("pose_again",1.71)

		if r.mirror.laps==0:
			if r.cross_at(old,21310) and not again:r.phone.show("yesterday")
			if r.cross_at(old,21455):r.say("twin" if again else "forgotten",1.98)
			if r.cross_at(old,21838) and not again:
				r.phone.show("sorry")
				r.say("annoyed",1.48)
	elif r.x<r.BOARD:
		if r.cross_at(old,22598):r.say("found" if again else "test",2.41)
		if r.cross_at(old,23935):r.say("last_train" if again else "feet",2.13)
		if r.cross_at(old,24103):r.phone.show("check",true)
		if r.cross_at(old,24383):r.say("forget",1.18)
	elif r.x<r.ALIGHT:
		if not r.gaze_side and r.cross_at(old,25698):r.cue("creak",25630,-4)
		if r.cross_at(old,25886):
			r.phone.show("check",true)
			r.say("persistent" if again else "answer",2.0)
		if r.cross_at(old,26684):r.say("later" if again else "busy",2.48)
		if r.cross_at(old,26700):r.phone.show("unread")
	elif r.x>=r.HOME:
		if r.cross_at(old,28155):r.phone.show("week")
		if r.cross_at(old,28223):r.say("cute_today",2.48)
		if r.cross_at(old,28695):r.phone.show("outfits")
		if r.cross_at(old,29620):r.say("who",1.48)
		if r.cross_at(old,29765):r.phone.show("remember",true)
		if r.cross_at(old,30235):ask("doubt")
		if r.cross_at(old,30802):r.phone.show("crowd",true)
		if r.cross_at(old,r.DARK):r.phone.page=""
		if r.cross_at(old,31810):
			r.once("tempted")
			r.say("echo",2.39)
