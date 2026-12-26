extends SceneTree
## Test the first noticeable step, a glance and the last possible stare on the bridge.
const Run=preload("res://scripts/journey.gd")
const T=preload("res://scripts/terrain.gd")
const Man=preload("res://scripts/stranger.gd")
const DT:=1./60
var failed:=0
var samples:=0
var speed:=0.0
var jump:=0.0
var slip:=0.0

func check(ok:bool,reason:String):
	samples+=1
	if not ok:
		if failed<10:printerr("FAIL ",reason)
		failed+=1

func test(start:float,delay:float,expected:bool) -> void:
	var r:=Run.new()
	r.begin(9530)
	var b:=r.beat("gaze")
	var person:=Man.new()
	var last:=Vector2.ZERO
	var prior:Array[Vector2]=[Vector2.ZERO,Vector2.ZERO]
	var cause:=0
	var gaze_start:=-1
	var reveal:=false
	var eye_contact:=false
	var averted:=false
	var drift:=0.0
	for tick in 680:
		if r.x>=start and gaze_start<0:gaze_start=tick
		var stare:=gaze_start>=0 and (tick-gaze_start)*DT<delay
		r.tick(DT,stare)
		if r.mode!=Run.Mode.WALK:break
		if r.speech=="follower" and not b.resolved: cause+=1
		if r.shade_opacity<=.001:
			if b.spent:break
			continue
		if r.shade_opacity>.94:reveal=true
		if b.stop>0 and not b.resolved and r.shade_front>.82:eye_contact=true
		if b.resolved and r.shade_recoil>.75 and r.shade_front<.1:averted=true
		if b.resolved and r.shade_opacity>.33:drift=maxf(drift,absf(r.shade_x-r.shade_rest))
		person.follow(r.shade_x,r.shade_recoil)
		var where:=person.position
		if last!=Vector2.ZERO:
			speed=maxf(speed,absf(where.x-last.x))
			jump=maxf(jump,absf(where.y-last.y))
		last=where
		for i in 2:
			var leg=person.path.legs[i]
			var sole:Vector2=leg.contact*T.SIZE+where
			if leg.planted:
				var unit:Vector2=sole-Vector2((leg.pivot.x-31)*T.SIZE,0)
				check(absf(unit.y-T.FLOOR-T.height(unit.x))<.005,"tread %f"%unit.x)
				if prior[i]!=Vector2.ZERO:slip=maxf(slip,unit.distance_to(prior[i]))
				prior[i]=unit
			else:prior[i]=Vector2.ZERO
	check(reveal and b.resolved==expected,"early turn at %f, hold %f expected %s"%[start,delay,expected])
	if expected:
		check(eye_contact and averted and drift>=55 and drift<167,"avert gaze after contact %f, retreat %f"%[start,drift])
		check(b.spent and r.shade_opacity==0 and cause>0 and r.mode==Run.Mode.WALK,"release %f"%start)
	else:check(r.cause=="gaze" and r.mode==Run.Mode.HIT,"no accidental safety %f"%start)
	person.free()

func _init():
	for x in [9631,9640,9672,9722,9779,9780,9782,9951,10062,10094,10171,10303,10380]:
		test(x,1.56,true)
		test(x,.22,false)
	test(9642,14,true)
	test(9591,3,false)
	test(10399,.94,false)
	test(10600,0,false)
	check(speed<4.4,"large horizontal jump")
	check(jump<2.1,"large vertical jump")
	check(slip<.007,"foot slip")
	print("pursuit 30 cases, samples=",samples," speed=",speed," rise=",jump," slip=",slip," failures=",failed)
	quit(int(failed>0))
