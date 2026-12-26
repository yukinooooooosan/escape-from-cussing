extends RefCounted
## The new walk joins HOME at a stride boundary. Keep the original save
## positions and the last chase independent of the length of the station.
const LENGTH:=5200.
# The empty rear seat is just to the left of the blue taxi sign.
const DISPATCH:=4150.
const RANK:=4650.
const DOOR:=5020.
const OFFER:=DOOR-284.
const PASS:=DOOR+88.
const CLOCK:=2670.
const STOP:=CLOCK+198.
const REPLY:=6.56
const WAKE_END:=8.97
var d:=0.
var watch:=-1.
var waiting:=0.
var friend:=-1.
var sent:=-1.
var taxi:=-1.
var screen:=0.
var previous:=""
var chosen:=false

func offered()->bool:
	return not chosen and d>=OFFER and d<=PASS

static func door_open(d:float)->float:
	return smoothstep(OFFER-68.,OFFER+21.,d)*(1.-smoothstep(PASS,PASS+95.,d))

func retry_at_rank(r):
	# Between the reply and the cab. Keep the key and the night number.
	d=RANK
	watch=19.
	friend=16.
	sent=9.
	taxi=6.
	r.start_action(r.Action.TERMINUS)
	r.last_step=floori(r.T.phase(r.footing()))
	for id in ["where","overslept","tick","late_clock","awake","worry","lied","week","no_service"]:
		r.triggered[id]=true

func locked()->bool:
	return (watch<0. and d>=STOP) or (watch>=0. and watch<2.62) or (d>=3540. and sent<.83)

func prompt(holding:bool)->String:
	if offered():return "タップで乗る"
	if holding and watch>=2.62 and friend<0. and d<=STOP:return "離すと、また歩き出す"
	if watch<0. and waiting>=.6:return "長押しで、時計を振り返る"
	if sent<0. and friend>=REPLY:return "タップで返信する"
	return ""

func sleep_in(r):
	var t:float=r.age
	if t>=1.6:r.phone.page=""
	if t>=1.87 and r.once("sleep"):r.cue("cloth",r.x,-7)
	if t>=4.58 and r.once("terminal_bell"):r.cue("bell",r.x+106,-2)
	if t>=4.96 and r.once("announcement"):r.say("announcement",1.76)
	if t>=6.64 and r.once("jolt"):r.cue("exhale",r.x,-5)
	if t>=7.07 and r.once("nap"):r.say("nap",1.64)
	if t>=WAKE_END:r.start_action(r.Action.ARRIVE)

func walk(r,dt:float,use:bool,pushed:bool):
	if offered() and pushed:chosen=true
	if chosen and d>=DOOR-14.:
		r.checkpoint=r.HOME
		r.lose("cab")
		return
	if not locked():
		d+=r.speed()*r.motion.walk_speed*dt
		if watch<0.:d=minf(d,STOP)
		if sent<.83:d=minf(d,3540.)
	if d>=54. and r.once("where"):r.say("where",1.83)
	if d>=634. and r.once("overslept"):r.say("overslept",2.12)
	if d>=CLOCK-218. and r.once("tick"):r.cue("key",r.x+218.,-8)
	if watch<0.:
		if d>=STOP:waiting+=dt
		if d>=CLOCK-94. and use and r.Glances.turning(r):
			watch=0.
			r.cue("key",r.x-79.,-3)
	else:
		watch+=dt
		if watch>=.34 and r.once("late_clock"):
			r.say("eleven_again" if r.thoughts.again else "late_clock",2.05)
		if watch>=1. and watch-dt<1.:r.cue("latch",r.x,-9)
		if watch>=2. and watch-dt<2.:r.cue("latch",r.x,-9)
	if d>=3060.:
		if friend<0.:
			friend=0.
			r.phone.show("home_safe")
		friend+=dt
		if friend>=1.04 and r.once("awake"):r.say("awake",2.26)
		if friend>=3.54 and r.once("worry"):r.say("worry",1.38)
		if friend>=5.09 and r.once("lied"):r.say("lied",1.98)
		if sent<0.:
			if pushed and friend>=REPLY:
				sent=0.
				r.require_up=true
				r.cue("panel",r.x,-4)
		else:
			sent+=dt
			if sent>=1.15 and r.once("week"):r.phone.show("week")
	if d>=OFFER-83. and r.once("cab_unlock"):r.cue("latch",r.x+264.,-4)
	if d>=DISPATCH and taxi<0.:
		# Change apps in the raised hand, even if she paused after replying.
		r.phone.page=""
		taxi=0.
		r.say("call_taxi",1.46)
		r.cue("cloth",r.x,-6)
	if d>=LENGTH:
		d=LENGTH
		r.finish()

# Lower the handset completely before the rank. The next message brings it back.
func update_screen(r,dt:float):
	if taxi>=0.:
		taxi+=dt
		if taxi>=1.48 and r.once("no_service"):r.say("no_service",1.18)
		if r.x>=r.HOME+137. and r.once("main_road"):r.say("main_road",1.57)
	var mail:bool=r.glances.envelope>=0. and r.glances.opened<0.
	if r.phone.page!="":previous=r.phone.page
	var active:bool=r.phone.page!="" or mail or (taxi>=0. and taxi<2.34 and d<RANK-74.)
	screen=move_toward(screen,float(active),dt*2.99)
