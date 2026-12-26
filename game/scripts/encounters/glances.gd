extends RefCounted
## These sightings belong to one walk. They never run on draw time, and a
## failed attempt, a dream or a new game all get a fresh set of eyes.
const DRESS:=4470.
const HANDLE:=1580.
const KNOCK:=1688.
const STREET_OPEN:=DRESS+63.
const STREET_STOP:=DRESS+307.
const CLOCK:=24398.
const CLOCK_OPEN:=CLOCK+9.
const CLOCK_STOP:=24596.
const MAIL_OPEN:=28695.
const MAIL_STOP:=28876.
const LAUNDRY:=29355.
const LAUNDRY_OPEN:=LAUNDRY+65.
const LAUNDRY_END:=LAUNDRY+319.
var stop:=""
var unlatched:=false
var waiting:=0.
var dress_glance:=-1.
var clock:=-1.
var pool:=-1.
var visitor:=-1.
var loafers:=-1.
var picture:=-1.
var envelope:=-1.
var glint:=-1.
var reflection:=-1.
var opened:=-1.

func _init(at:float):
	unlatched=at>KNOCK
	if at==KNOCK:stop="bar"
	if at==STREET_STOP:stop="street"
	if at==CLOCK_STOP:stop="clock"
	if at==MAIL_STOP:stop="mail"
	if at>STREET_STOP:dress_glance=10.
	if at>CLOCK_STOP:clock=10.
	if at>MAIL_STOP:opened=10.
	elif at>=MAIL_OPEN:envelope=0.

static func turning(r)->bool:
	return r.motion.look>=.9 and r.motion.sight>=.71

func blocking()->bool:
	return stop!=""

func halt(r,at:float,id:String):
	r.x=at
	stop=id
	waiting=0.

func arrive(r,old:float):
	if r.cross_at(old,KNOCK) and not unlatched:
		halt(r,KNOCK,"bar")
	if r.cross_at(old,STREET_OPEN) and dress_glance<0:
		r.cue("close",DRESS,-3)
	if r.cross_at(old,STREET_STOP) and dress_glance<0:
		halt(r,STREET_STOP,"street")
	if r.cross_at(old,CLOCK_OPEN) and clock<0:
		r.cue("bell",CLOCK,-6)
	if r.cross_at(old,CLOCK_STOP) and clock<0:
		halt(r,CLOCK_STOP,"clock")
	if r.cross_at(old,MAIL_OPEN) and opened<0:
		envelope=0.
	if r.cross_at(old,MAIL_STOP) and opened<0:
		halt(r,MAIL_STOP,"mail")
	if r.cross_at(old,LAUNDRY_OPEN):
		glint=0.
		r.cue("latch",LAUNDRY,-7)

func prompt(r)->String:
	if not unlatched and r.x>=HANDLE:return "タップで扉を開ける"
	if envelope>=0. and opened<0.:return "タップで通知を開く"
	if r.motion.press_time>2.62 and r.pressed and not r.require_up:
		var near_door:bool=not unlatched and r.x>=HANDLE-191.
		var near_street:bool=r.x>DRESS-144. and r.x<=STREET_STOP
		var near_clock:bool=r.x>CLOCK-131. and r.x<=CLOCK_STOP
		if near_door or near_street or near_clock:return "離すと、また歩き出す"
	if waiting<.74:return ""
	match stop:
		"street":return "長押しで、赤いドレスの人を振り返る"
		"clock":return "長押しで、時計を振り返る"
	return ""

func open(r):
	opened=0.
	stop=""
	# A tap opens the message. Keeping the finger down still turns
	# her head, without requiring a second press.
	r.phone.show("outfits",true)
	r.cue("cloth",r.x,-8)

func tick(r,dt:float,use:bool,pushed:bool):
	if blocking():waiting+=dt
	if dress_glance>=0.:dress_glance+=dt
	if clock>=0.:clock+=dt
	if pool>=0.:pool+=dt
	if glint>=0.:glint+=dt
	if reflection>=0.:reflection+=dt
	if visitor>=0.:visitor+=dt
	if loafers>=0.:loafers+=dt
	if picture>=0.:picture+=dt
	if opened>=0.:opened+=dt
	elif envelope>=0.:
		envelope+=dt
		if pushed:open(r)
		elif waiting>1.48 and stop=="mail" and r.once("buzz_again"):r.cue("cloth",r.x,-10)
	if r.action!=r.Action.FREE or not use or not turning(r):return
	var x:float=r.x
	if dress_glance<0. and x>=STREET_OPEN and x<=STREET_STOP:
		dress_glance=0.
		stop=""
		r.cue("cloth",DRESS,-2)
		r.say("red_again" if r.thoughts.again else "red",2.08)
	elif x>=6802 and x<=7200 and visitor<0.:
		visitor=0.
		r.cue("creak",6734,-7)
		r.thoughts.react(r,"recognise",1.94,7440.)
	elif x>=10590 and x<=10976 and r.swing_age>=0 and pool<0.:
		pool=0.
		r.cue("chain",10534,-5)
		r.thoughts.react(r,"wet",1.91,11240.)
	elif x>=13220 and x<=13480 and r.handoff and loafers<0.:
		loafers=0.
		r.cue("loafer",r.STALL,-3)
		r.thoughts.react(r,"loafers",1.64,13635.)
	elif x>=r.SEAT and x<16235 and r.audience_stare()>.85 and r.once("stalls"):
		r.cue("chair_up",x-280,-6)
		r.say("audience_key" if r.memory.has_key else "audience",1.88)
	elif x>=19664 and x<=19893 and r.leaving_bath>=0. and picture<0.:
		picture=0.
		r.cue("knock",19627,-6)
		r.say("portrait",1.82)
	elif x>=21824 and x<=22030 and r.mirror.laps==0 and r.once("wigs"):
		r.cue("cloth",21737,-8)
		r.thoughts.react(r,"fringe",1.64,22199.)
	elif clock<0. and x>=CLOCK_OPEN and x<=CLOCK_STOP:
		clock=0.
		stop=""
		r.cue("key",CLOCK,-5)
		r.say("eleven_again" if r.thoughts.again else "eleven_clock",1.65)
	elif x>=LAUNDRY_OPEN and x<=LAUNDRY_END and reflection<0.:
		reflection=0.
		r.cue("knock",LAUNDRY,-5)
		r.thoughts.react(r,"red_home",1.59,29995.)
	elif x>=29870 and x<30505 and r.once("foot_reply"):
		r.thoughts.react(r,"heels",1.82,30654.)
		r.cue("heel2",x-195,-7)

func latch(r,pushed:bool):
	if not unlatched and r.x>=HANDLE and pushed:
		unlatched=true
		stop=""
		r.cue("latch",1781,-6)
		r.require_up=true
