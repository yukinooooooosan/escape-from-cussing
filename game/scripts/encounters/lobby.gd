extends RefCounted
## The two people share a path, but only the guest stops at the touch.
## All coordinates are in the lobby painting. The shutter cut hides the
## move across the door jamb, including the change of the man's clothes.
const START:=17440.
const PANEL:=17891.
const TOUCH:=2.74
const LEAVE:=3.74
const NOD:=1.48
const ROOM_207:=Rect2(17882,308,79,67)
const LIFT:=18508.
const STEP_OUT:=4.86
const ROOM:=18870.
const APPEAL:=["lost_item","vacant","seen_here","hurry"]
var man:=START+106.
var stride:=0.
var walking:=0.
var hesitation:=0.
var pressure:=0
var pause:=0.
var choice:=-1.
var consent:=false
var wait_time:=0.
var lift:=-1.
var look:=0.
var lead:=0.
var line:=""
var remaining:=0.

func _init(at:=0.):
	man=maxf(START,at)+106.
	if at>PANEL:choice=5.
	if at>LIFT:lift=7.

func active(x:float)->bool:
	return x>=START and x<ROOM

func locked()->bool:
	return pause>0. or (choice>=0. and choice<LEAVE) or (lift>=0. and lift<STEP_OUT)

func arrive(r,old:float):
	if r.cross_at(old,PANEL):
		r.x=PANEL
		choice=0.
		r.say("cheap",2.39)
	elif r.cross_at(old,LIFT):
		r.x=LIFT
		lift=0.
		r.cue("bell",LIFT+65,-8)

func fade()->float:
	return smoothstep(.65,1.23,lift)*(1.-smoothstep(1.43,2.13,lift))

func tick(r,dt:float,use:bool,pushed:bool):
	if not active(r.x):return
	if choice>=0:
		if choice<LEAVE and pushed and not consent:
			consent=true
			r.require_up=true
		if choice>=NOD and choice<LEAVE and not consent:
			wait_time+=dt
			if wait_time>2.3 and r.once("hesitate"):r.say("second_thought",2.15)
		elif choice<NOD or r.speech!="second_thought" or r.speech_time>=.94:choice+=dt
	if lift>=0:lift+=dt
	if r.x==START and r.once("arrival_rest"):
		pause=1.49
		r.say("me_too" if r.thoughts.again else "rest",1.43)
	if pause>0:pause-=dt
	elif choice<0 and not use:
		lead+=dt
		if lead>=.05 and r.once("outfit"):r.say("outfit",2.62)
		if lead>=2.8 and r.once("dining"):r.say("dining",2.92)
	if choice>=2.48 and choice<4. and r.once("silence"):r.say("silence",1.33)
	if choice>=TOUCH and choice<LEAVE and r.once("select"):r.cue("panel",ROOM_207.get_center().x)
	if lift>=1.24 and r.x==LIFT:
		r.x=ROOM-1
		r.last_step=floori(r.T.phase(r.x))
		r.cue("close",r.x-83,-4)
	if lift>=1.71 and lift<STEP_OUT and r.once("ready"):r.say("ready",1.63)
	if lift>=3.43 and lift<STEP_OUT and r.once("promise"):r.say("promised",1.96)
	var waiting:=use and not locked() and lift<0
	if waiting:
		hesitation+=dt
		if pressure<APPEAL.size() and hesitation>=1.+pressure*3.:
			if pressure==0 and r.speech!="" and r.speech not in APPEAL:
				line=r.speech
				remaining=r.speech_life-r.speech_time
			r.say(APPEAL[pressure],2.24)
			pressure+=1
	elif hesitation>0.:
		hesitation=0.
		pressure=0
		if line!="":
			r.say(line,maxf(1.42,remaining))
			line=""
		elif r.speech in APPEAL:r.speech=""
	look=move_toward(look,float(hesitation>.41 or lift>=0),dt*4.1)
	var goal:float=maxf(man,r.x+106.+59.*smoothstep(.0,.51,hesitation))
	if choice<0:goal=minf(goal,PANEL+106.)
	goal=minf(goal,LIFT+106.)
	var before:=man
	man=move_toward(man,goal,dt*maxf(136.,r.speed()+28.))
	stride+=absf(man-before)
	walking=move_toward(walking,minf(1.,absf(man-before)/dt/58.),dt*5.6)
