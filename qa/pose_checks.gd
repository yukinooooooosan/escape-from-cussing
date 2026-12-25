extends SceneTree
const G = preload("res://scripts/gait.gd")
const M = preload("res://scripts/motion.gd")
const T = preload("res://scripts/terrain.gd")
var errors := 0
var samples := 0
var dt := 1.0/60
var largest := {}
var details := {}
func measure(label: String, value: float, where: Array) -> void:
	if value>largest.get(label,-1.0):
		largest[label] = value
		details[label] = where

func check(ok: bool, message: String) -> void:
	if not ok:
		errors+=1
		if errors<6: print("FAIL ",message)

func simulate(start: float, heels: bool, low: bool, frames: int, tag: String) -> void:
	var m := M.new()
	var gait := G.new()
	m.reset(heels)
	var x := start
	var last_hip := Vector2.INF
	var last_pos := [Vector2.INF,Vector2.INF]
	for k in range(-16,frames+72):
		var hold := k>=0 and k<frames
		var was_x := x
		var prev := m.look
		var prev_sight := m.sight
		m.tick(dt,hold,T.phase(x)*PI,heels,float(low))
		var v := 72.0 if T.stair(x) else 144.0
		x += v*dt*m.walk_speed
		gait.drive_off=m.drive_off
		gait.settle=m.settle
		gait.brake_phase=m.brake_phase
		gait.place(x,m.walk,m.heel,m.crouch,m.waist,m.breath,m.brake)
		if hold: check(x==was_x,"root drift")
		if frames<10: check(m.sight<0.6,"tap should not repel")
		var what := [x,T.phase(x),k,frames,m.walk,heels,low]
		measure("head/frame",absf(m.look-prev),what)
		measure("sight/frame",absf(m.sight-prev_sight),what)
		var hip := Vector2(x,gait.floor_world)+gait.hip*T.SIZE
		if last_hip!=Vector2.INF: measure(tag+" hip/frame",hip.distance_to(last_hip),what)
		last_hip = hip
		for i in 2:
			var l: G.Leg = gait.legs[i]
			var p := fposmod(T.phase(x)+i,2.0)
			var foot := Vector2(x,gait.floor_world)+l.foot_origin*T.SIZE
			var knee := Vector2(x,gait.floor_world)+l.knee*T.SIZE
			measure(tag+" leg error",absf(l.knee.distance_to(l.ankle)-G.SHIN),what)
			if last_pos[i]!=Vector2.INF: measure(tag+" knee/frame",knee.distance_to(last_pos[i]),what)
			last_pos[i]=knee
			if l.planted:
				if T.stair(x):check(l.facing==0,"twisted foot on stair")
				var anchor := T.anchor(floori(T.phase(x)-p+0.5))
				var actual := Vector2(x,gait.floor_world)+l.contact*T.SIZE
				var target := Vector2(anchor+(l.pivot.x-31)*T.SIZE,T.height(anchor))
				var error := actual.distance_to(target)
				measure(tag+" contact px",error,what)
				check(error < 0.01,"plant %s px" % error)
		samples+=1
	check(m.look<0.001 and m.walk>0.99,"recovered")

func _init():
	for h in [true,false]:
		for t in [0.0,T.UP-104,T.DOWN-104]:
			for i in 24:
				for duration in [4,17,57,180]:
					simulate(t+i*T.STEP/8,h,false,duration,"flat" if t==0.0 else "stair")
		for i in 12: simulate(i*T.STEP/6,h,true,42,"low")
	check(largest["stair knee/frame"]<12.0,"stair knee discontinuity")
	check(largest["flat hip/frame"]<4.0,"pelvis discontinuity")
	check(largest["sight/frame"]<0.05,"sight discontinuity")
	for item in largest: print(item, " ", snappedf(largest[item],0.0001)," at ",details[item])
	print("checks=",samples," errors=",errors)
	quit(int(errors>0))
