extends RefCounted
## One transient pair of thoughts. The walk, never the UI, decides the answer.
const PAIR_START:=8365.
const PAIR_END:=8715.
const PLATFORM:=23030.
var question:=""
var since:=0.
var answer:=0
var fade:=0.
var watched_pair:=false
var again:=false
var last_answer:=false
var last_pair:=false
var last_exit:=-1.

func next_night(r):
	again=true
	last_answer=r.memory.answered
	last_pair=r.thoughts.watched_pair
	last_exit=r.memory.watched

func restore(old,checkpoint:float):
	again=old.again
	last_answer=old.last_answer
	last_pair=old.last_pair
	last_exit=old.last_exit
	watched_pair=old.watched_pair and checkpoint>=9530.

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
	if fade>0.:
		fade=maxf(0.,fade-dt)
		if fade==0.:question=""
	if r.action==r.Action.SEAT:
		if r.out_time>=0.:
			question=""
		elif r.age>=7.26 and r.age<9.20 and question!="film":ask("film")
		elif r.age>=9.20:question=""
		return
	if r.action!=r.Action.FREE:return
	if r.hawk_age>=0 and r.x<5300:
		if r.hawk_response==0 and question=="":
			ask(("repeat" if last_answer else "missed") if again else "street")
		if r.hawk_response!=0:
			var yes:bool=r.hawk_response==1
			if question!="" and answer==0:settle(yes)
			var age:float=r.hawk_age-r.hawk_leave
			if age>=1.94 and r.once("reply"):r.say("loud" if yes else "safe",1.85)
			if age>=4.32 and r.once("regret"):r.say("left" if yes else "follow",2.38)
	if r.x>=PAIR_START and r.x<PAIR_END and r.once("pair_question"):ask("pair")
	if question=="pair" and answer==0:
		if use and r.motion.look>=.9:
			watched_pair=true
			settle(true)
			r.say("together",2.36)
		elif r.x>=PAIR_END:
			settle(false)
			r.say("nearby",2.24)
	if watched_pair and r.x<9400 and r.speech=="together" and r.speech_time+dt>=r.speech_life:
		r.say("wish",1.76)
	if r.x>=PLATFORM and r.x<24000 and r.sees_commuter() and r.once("platform_question"):ask("platform")
	if question=="platform" and answer==0:
		if r.gaze_side:
			settle(true)
			r.say("stopped",1.63)
		elif not r.sees_commuter():
			settle(false)
			r.say("go",2.05)
	if question=="doubt" and since>=2.28:question=""

func walk(r,old:float):
	# Use crossings, not a backlog of captions. A retry begins at its own mark.
	if r.x<r.CALL:
		if r.cross_at(old,404):r.say("textme",2.25)
		if r.cross_at(old,1880):r.say("sent" if again else "makeup",2.17)
		if r.cross_at(old,2130):r.say("fresh" if again else "waste",2.64)
		if r.cross_at(old,2420):r.say("short",2.18)
	elif r.x<r.TREE:
		if r.cross_at(old,5060):r.say("want",1.96)
		if r.cross_at(old,5468):r.say("anyone",2.22)
	elif r.x<12000:
		if r.cross_at(old,6510):r.say("phone",2.08)
		if r.cross_at(old,8030):r.say("public",1.85)
		if r.cross_at(old,8965) and not watched_pair:r.say("vacancy",1.93)
	elif r.x<r.SEAT:
		if r.cross_at(old,13112):r.say("sister" if r.memory.answered else "voice",2.82)
		if again:
			if r.cross_at(old,13735):r.say("seen",2.41)
			if r.cross_at(old,14236):r.say("after",2.45)
		else:
			if r.cross_at(old,13735):r.say("message",2.49)
			if r.cross_at(old,14245):r.say("age",2.13)
		if r.cross_at(old,14745):r.say("date",2.67)
	elif r.x<r.BATH:
		if r.cross_at(old,17315):r.say("still" if watched_pair else "came",2.08)
		if r.cross_at(old,17764):
			r.say("kiss" if watched_pair else "rubber",2.04)
			if not watched_pair:r.cue("nextdoor",18120,-2)
		if r.cross_at(old,18180):r.say("nothing" if watched_pair else "laugh",1.98)
		if r.cross_at(old,18607):r.say("teeth" if watched_pair else "bring",2.02)
	elif r.x<22560:
		if r.cross_at(old,20075):r.say("belong",2.09)
		if r.cross_at(old,20646):r.say("pretty",2.81)
	elif r.x<r.BOARD:
		if r.cross_at(old,22598):r.say("test",2.47)
	elif r.x<r.ALIGHT:
		if not r.gaze_side and r.cross_at(old,25698):r.cue("creak",25630,-4)
		if r.cross_at(old,26214):r.say("aboard" if r.gaze_side else "search",2.68)
		if r.cross_at(old,26790):r.say("lied",2.44)
	elif r.x>=r.HOME:
		if r.cross_at(old,28780):r.say("phonehome",2.42)
		if r.cross_at(old,29966):ask("doubt")
		if r.cross_at(old,30560):r.say("sorry",3.06)
