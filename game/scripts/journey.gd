extends RefCounted
## Fixed-step, headless-playable rules. Rendering is a consumer of these
## facts, never a source of hit detection.
const T = preload("res://scripts/terrain.gd")
const Motion = preload("res://scripts/motion.gd")
const BENCH := 8032.0
const SPEED := 150.0
const END := 12340.0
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
var sight_flag := false
var misses := 0

func setup():
	events = [
		Beat.new("heavy",6230,6950),
		Beat.new("bench",BENCH-240-0.65*SPEED,BENCH-240),
		Beat.new("swing",8910,9052),
		Beat.new("wc",10202,10392),
	]

func begin(at := 5960.0) -> void:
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
	sight_flag=false
	cue_queue.clear()
	for b in events:
		if b.start < at:
			b.spent=true
			b.resolved=true

func costume(_at: float) -> int:
	return 1

func heels() -> bool:
	return dress!=1 and dress!=4

func speed() -> float:
	if T.stair(x): return 72.0
	return 137.0 if heels() else SPEED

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
	if mode==Mode.HIT:
		if mode_time>1.1:
			mode=Mode.LOST
			mode_time=0
		return
	if mode!=Mode.WALK: return
	alive_time+=dt
	dress=costume(x)
	motion.tick(dt,pressed,T.phase(x)*PI,heels(),0.0)
	x+=dt*speed()*motion.walk_speed
	var phase := floori(T.phase(x))
	if phase!=last_step:
		last_step=phase
		cue("heel" if heels() else "loafer",x)
	if x>=7330: checkpoint=maxf(checkpoint,7330)
	if x>=8485: checkpoint=maxf(checkpoint,8485)
	if x>=9710: checkpoint=maxf(checkpoint,9710)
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
		mode=Mode.DAWN
		mode_time=0

func blackout() -> float:
	return smoothstep(0.0,0.12,dark_lamp)*(1.0-smoothstep(0.39,0.64,dark_lamp))

func resolve(b: Beat, dt: float) -> void:
	match b.kind:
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
