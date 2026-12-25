extends SceneTree
const Guides=preload("res://scripts/dialogue.gd")
const Run=preload("res://scripts/journey.gd")
var failures:=0
var dt:=1.0/60
func check(ok: bool, msg: String):
	if not ok:
		printerr("FAIL ",msg)
		failures+=1
func _init():
	for gap in [178,167,166,146,126,94,55,34,33,14,1]:
		var r:=Run.new()
		r.begin()
		r.begin(r.beat("bench").start-gap)
		var b:=r.beat("bench")
		for i in 73: r.tick(dt,true)
		if gap<=166:
			check(b.resolved and b.t>0.9 and r.misses==1,"waist lifted")
			check(Guides.guide(r)=="","let the movement communicate the miss")
			if gap==166:
				for i in 115:r.tick(dt,true)
				check("通り抜ける" in Guides.guide(r),"help after hesitation")
			for i in 230:r.tick(dt,false)
			check(b.spent and r.mode==Run.Mode.WALK,"safely past the bench")
		else:
			check(b.t<0 and "近づく" in Guides.guide(r),"too early")
	for delay in [-1.0,-0.5,0.35,0.53,0.55,0.60,0.0]:
		var r:=Run.new()
		r.begin(7330.0)
		var b: Run.Beat=r.beat("bench")
		var early:=0.0
		var target:=b.target
		var rechecked:=false
		var paused:=false
		for k in 600:
			var hold:=false
			if delay==-0.5 and r.x>b.start-194 and early<1.1:
				early+=dt
				hold=true
				check(b.t<0,"early hold fired")
			if delay>=0 and b.t>=delay and not b.spent:
				hold=true
			if b.spent and r.x>Run.BENCH-12 and not rechecked:
				if paused and r.motion.press_time>0.85: rechecked=true
				else:
					hold=true
					paused=true
			r.tick(dt,hold)
			if r.mode==Run.Mode.HIT: break
		var failed:=r.mode==Run.Mode.HIT
		print("delay=",delay," caught=",failed," t=",b.t," misses=",r.misses," retest=",rechecked)
		check(failed==(delay<0 or delay>=0.55),"timing")
		check(b.target==target,"moving target")
		if not failed: check(b.spent and r.misses==1 and rechecked,"single activation")
	print("bench tests failures=",failures)
	quit(int(failures>0))
