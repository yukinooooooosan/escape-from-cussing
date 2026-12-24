extends SceneTree
const Run=preload("res://scripts/journey.gd")
var failures:=0
var dt:=1.0/60
func check(ok: bool, msg: String):
	if not ok:
		printerr("FAIL ",msg)
		failures+=1
func _init():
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
			if delay==-0.5 and r.x>b.start-55 and early<1.1:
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
