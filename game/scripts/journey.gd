extends RefCounted
## Fixed-step, headless-playable rules. Rendering is a consumer of these
## facts, never a source of hit detection.
const T = preload("res://scripts/terrain.gd")
const Motion = preload("res://scripts/motion.gd")
const BENCH := 8032.0
const SPEED := 150.0
const END := 30160.0
const CHOICE := 29420.0
const PROJECTOR := 15614.0
const DOUBLE := 25715.0
const SAVES := [0,1880,4660,5955,7300,8430,9675,12380,13640,14775,17490,19600,23150,24920,27580]
const OUTFITS := [3360,5920,12320,17440,22560,27680]
enum Mode {TITLE, WALK, HIT, LOST, DAWN, MIRROR}
class Beat:
	var kind: String
	var start: float
	var target: float
	var t := -1.0
	var spent := false
	var warn := false
	var resolved := false
	var stop := 0.0
	var option := 0
	func _init(k: String, x: float, goal: float):
		kind=k
		start=x
		target=goal

var x := 0.0
var mode := Mode.TITLE
var clock := 0.0
var alive_time := 0.0
var mode_time := 0.0
var motion := Motion.new()
var pressed := false
var checkpoint := 0.0
var events: Array[Beat] = []
var cause := ""
var dress := 1
var dark_lamp := -1.0
var cue_queue := []
var last_step := -1
var shade_x := 0.0
var shade_opacity := 0.0
var shade_walk := 0.0
var shade_recoil := 0.0
var shade_front := 0.0
var sign := 0
var look_away := false
var chair_filled := false
var eye_contact := 0.0
var invitation := 0.0
var moment := ""
var accent := 0.0
var spectators := 0.0
var cut_age := -1.0
var memory := false
var heartbeat := 0.0
var ambient_eye := false
var last_hint := ""
var retries := 0
var misses := 0

func setup():
	events = [
		Beat.new("fitting",2410,2580),
		Beat.new("demo",3540,4040),
		Beat.new("locker",5015,5180),
		Beat.new("heavy",6230,6950),
		Beat.new("bench",BENCH-240-0.65*SPEED,BENCH-240),
		Beat.new("swing",8910,9052),
		Beat.new("wc",10202,10392),
		Beat.new("fingers",12800,12960),
		Beat.new("guest",14110,14304),
		Beat.new("beam",PROJECTOR-247,PROJECTOR),
		Beat.new("lift",17860,18080),
		Beat.new("gaze",20235,20580),
		Beat.new("gaze",23710,24030),
		Beat.new("double",DOUBLE-177,DOUBLE),
		Beat.new("gate",28065,28258),
	]

func title() -> void:
	begin(0.0)
	mode=Mode.TITLE
	motion=Motion.new()
	dress=0

func retry() -> void:
	var previous := cause
	var count := retries
	begin(checkpoint)
	retries=count+1
	last_hint=previous

func beat(kind:String, occurrence:=0) -> Beat:
	for b in events:
		if b.kind==kind:
			if occurrence<=0: return b
			occurrence-=1
	return null

func begin(at := 0.0) -> void:
	setup()
	mode=Mode.WALK
	clock=0
	alive_time=0
	mode_time=0
	x=at
	checkpoint=at
	pressed=false
	motion=Motion.new()
	dress=costume(x)
	motion.reset(heels())
	dark_lamp=-1
	cause=""
	misses=0
	last_step=floori(T.phase(x))
	shade_opacity=0
	shade_recoil=0
	sign=0
	look_away=false
	chair_filled=false
	eye_contact=0
	invitation=0
	moment=""
	accent=0
	spectators=0
	cut_age=-1.0
	memory=false
	heartbeat=0
	ambient_eye=false
	last_hint=""
	retries=0
	cue_queue.clear()
	for b in events:
		if b.start < at:
			b.spent=true
			b.resolved=true

func costume(at: float) -> int:
	var index := 0
	while index<OUTFITS.size() and at>=OUTFITS[index]:
		index+=1
	return [0,2,1,3,4,5,0][index]

func duck() -> float:
	return smoothstep(PROJECTOR-416,PROJECTOR-151,x)*(1.0-smoothstep(PROJECTOR+215,PROJECTOR+435,x))


func heels() -> bool:
	return dress!=1 and dress!=4

func speed() -> float:
	if T.stair(x): return 72.0
	return (137.0 if heels() else SPEED)*(1.0-0.31*duck())

func cue(id: String, source: float, db := 0.0) -> void:
	cue_queue.append([id,source,db])

func lose(reason: String) -> void:
	if mode!=Mode.WALK: return
	mode=Mode.HIT
	mode_time=0
	cause=reason
	cue("sting",x)

func tick(dt: float, hold: bool) -> void:
	clock+=dt
	mode_time+=dt
	pressed=hold
	cue_queue.clear()
	if mode==Mode.TITLE:
		motion.tick(dt,false,0,true,0,true)
		return
	if mode==Mode.DAWN or mode==Mode.MIRROR:
		motion.tick(dt,mode==Mode.MIRROR,T.phase(x)*PI,true,0,true)
		return
	if mode==Mode.HIT:
		if mode_time>1.1:
			mode=Mode.LOST
			mode_time=0
		return
	if mode!=Mode.WALK: return
	alive_time+=dt
	dress=costume(x)
	motion.tick(dt,pressed,T.phase(x)*PI,heels(),duck())
	x+=dt*speed()*motion.walk_speed
	var phase := floori(T.phase(x))
	if phase!=last_step:
		last_step=phase
		cue("heel" if heels() else "loafer",x)
	for save in SAVES:
		if save>x: break
		checkpoint=maxf(checkpoint,save)
	if motion.sight>.87 and not look_away:
		look_away=true
		if x<343 or (x>22560 and x<23060): sign=mini(sign+1,2)
		if x>10740 and x<11148: chair_filled=true
		if x>6650 and x<7110: ambient_eye=true
	if motion.sight<.16: look_away=false
	if x>=1470 and x<1740: memory=true
	if x>14031 and x<15300: cut_age=0 if cut_age<0 else cut_age+dt
	if x>=CHOICE:
		if invitation==0:
			cue("heel",x-356,-6)
			cue("cloth",x-295,-1.5)
		invitation+=dt
		if motion.sight>.79:
			eye_contact+=dt
			if eye_contact>.15:
				mode=Mode.MIRROR
				mode_time=0
				cue("buzz",x-153)
				return
	moment=""
	accent=move_toward(accent,0,dt*1.35)
	spectators=move_toward(spectators,0,dt)
	heartbeat=move_toward(heartbeat,0,dt)
	if dark_lamp>=0: dark_lamp+=dt
	shade_opacity=0
	shade_recoil=0
	shade_front=0
	if x>7150 and x<7700:
		if motion.sight>0.49 and dark_lamp<0:
			dark_lamp=0
			cue("buzz",7270)
		shade_x=7230.0 - 128.0 + (120 if dark_lamp>0.29 else 0)
		shade_opacity=smoothstep(7150,7300,x)*(1.0-smoothstep(7465,7630,x))*(1.0-blackout())
		shade_walk=0
		shade_front=smoothstep(0.35,0.57,dark_lamp)
	for b in events:
		if b.spent: continue
		if x<b.start:
			if b.kind=="bench" and b.start-x<117 and not b.warn:
				b.warn=true
				cue("creak",BENCH)
			continue
		if b.t<0: b.t=0.0
		else: b.t+=dt
		resolve(b,dt)
		if mode!=Mode.WALK: return
	if x>=END:
		cue("cloth",x,-5.0)
		mode=Mode.DAWN
		mode_time=0

func blackout() -> float:
	return smoothstep(0.0,0.12,dark_lamp)*(1.0-smoothstep(0.39,0.64,dark_lamp))

func resolve(b: Beat, dt: float) -> void:
	if b.t==0.0:
		accent=1.0
	if not b.resolved:
		moment=b.kind
	match b.kind:
		"fitting","fingers","gate":
			var gate := b.kind=="gate"
			var reach := 56.0 if gate else 42.0
			var end := 2.12 if gate else 1.56
			if b.t==0: cue("bell" if gate else "creak",b.target)
			if b.t>.47 and b.option<1:
				cue("cloth",b.target)
				b.option=1
			if b.t>=.71 and b.t<end and absf(b.target-x)<reach:
				lose(b.kind)
			if b.t>=end and not b.resolved:
				cue("close" if gate else "cloth",b.target,-2)
				b.resolved=true
			if b.t>=end+.85: b.spent=true
		"demo","locker","double":
			if b.t==0: cue("key",b.target,0)
			if b.t>=.62 and b.option==0:
				b.option=1
				cue("bang",b.target,-5 if b.kind=="demo" else 0)
			if b.kind!="demo" and b.t>=.76 and b.t<1.74 and absf(x-b.target)<50:
				lose("locker" if b.kind!="double" else "double")
				return
			if b.t>=1.74 and b.option==1:
				b.option=2
				cue("close",b.target)
			if b.kind=="double":
				pursuit(b,dt,true)
			else:
				if b.t>=1.74: b.resolved=true
				if b.t>=2.60: b.spent=true
		"guest","lift":
			if b.t==0: cue("bell" if b.kind=="lift" else "creak",b.target,-1)
			var hazard_area := 93.0 if b.kind=="lift" else 66.0
			if absf(b.target-x)<hazard_area and pressed:
				b.stop+=dt
				if b.stop>.37: lose(b.kind)
			else: b.stop=move_toward(b.stop,0,dt*.65)
			if x>b.target+hazard_area and not b.resolved:
				b.resolved=true
				cue("close" if b.kind=="lift" else "cloth",b.target)
			if x>b.target+548: b.spent=true
		"beam":
			if b.t==0: cue("bell",b.target+230)
			if b.t>=2.93 and b.t<=3.54:
				if not held_in_cover():
					spectators=1.0
					lose("beam")
			if b.t>=3.58 and not b.resolved:
				cue("buzz",b.target+170)
				b.resolved=true
			if b.t>=4.65: b.spent=true
		"gaze":
			pursuit(b,dt,false)
		"heavy":
			# A slow stranger is dangerous only if you let him catch up.
			shade_x=b.start-228.0+b.t*104.0
			shade_opacity=smoothstep(0.0,0.75,b.t)*(1.0-smoothstep(b.target-180,b.target,x))
			shade_walk=b.t*2.87
			if fposmod(b.t,1.02)<dt: cue("heavy",shade_x)
			if x-shade_x<65: lose(b.kind)
			if x>b.target: b.spent=true
		"bench":
			# Fixed point. The hand never follows a stopped player.
			if b.t>=0.55 and b.t<0.75 and absf(x-b.target)<=0.1*SPEED+0.01:
				lose(b.kind)
				return
			if b.t>=0.75 and not b.resolved:
				b.resolved=true
				cue("cloth",b.target)
				misses+=1
			if b.t>=1.38: b.spent=true
		"swing":
			if b.t==0: cue("chain",b.target)
			if b.t>=0.74 and b.t<1.30 and absf(x-b.target)<=33: lose(b.kind)
			if b.t>=1.3: b.resolved=true
			if b.t>=3.0: b.spent=true
		"wc":
			if b.t==0: cue("buzz",b.target)
			if b.t>=0.86 and b.t<1.54 and absf(x-b.target)<=49: lose(b.kind)
			if b.t>=1.54: b.resolved=true
			if b.t>=2.35: b.spent=true

func held_in_cover() -> bool:
	return absf(x-PROJECTOR)<=77.0 and motion.crouch>.92 and (pressed or motion.sight>.4)

func pursuit(b: Beat, dt: float, combined: bool):
	# A stare must be sustained. Once seen, the pursuer leaves the path.
	var gap := 337.0-b.t*(136.0 if combined else 115.0)
	if b.t==0 or (b.t>0 and fposmod(b.t,.77)<dt and not b.resolved):
		cue("scrape",x-maxf(20,gap),2)
	if not b.resolved:
		shade_x=x-gap
		shade_opacity=smoothstep(0.0,.24,b.t)
		shade_walk=b.t*5.8
		if motion.sight>=.77 and motion.look>.92:
			b.stop+=dt
		else: b.stop=0
		if heartbeat<=0:
			heartbeat=.73
			cue("pulse",x,-2)
		if b.stop>.21:
			b.resolved=true
			b.stop=b.t
			cue("cloth",shade_x)
		elif gap<64:
			lose("double" if combined else "gaze")
	else:
		var s:=b.t-b.stop
		shade_recoil=smoothstep(0,.3,s)
		shade_front=1.0
		shade_opacity=1.0-smoothstep(.61,1.37,s)
		shade_x=x-(337.0-b.stop*(136.0 if combined else 115.0))-147.0*smoothstep(0,.94,s)
		shade_walk=b.stop*5.8-4.2*s
		if s>=1.42 and (not combined or b.t>2.42): b.spent=true
