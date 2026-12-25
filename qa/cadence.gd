extends SceneTree
## A constant presentation interval with every possible phase relative to
## 60 Hz physics. The controller sees only those samples and both edges are
## delivered late. This does not predict a person's attention or judgement.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
const DT:=1./60
var failures:=0
var cases:=0

func play(interval:int, offset:int, delay:int, whole:bool) -> Dictionary:
	var r:=Run.new()
	r.begin(0. if whole else 7300.)
	var bench:=r.beat("bench")
	var command:=false
	var down:=false
	var queue:=[]
	var seen:=-1
	var change:=-1
	var limit:=60*295 if whole else 60*12
	for i in limit:
		# Sample what the game has signalled since the last presentation.
		if i%interval==offset:
			var wanted:=Controls.hold(r,15.5,0.)
			if bench.t>=0. and seen<0: seen=i
			if wanted!=command:
				command=wanted
				queue.append([i+delay,wanted])
		if not queue.is_empty() and queue[0][0]<=i:
			down=queue.pop_front()[1]
			if down and seen>=0 and change<0: change=i
		r.tick(DT,down)
		if r.mode!=Run.Mode.WALK or (not whole and r.x>=Run.BENCH+65.): break
	var cleared:=r.mode==Run.Mode.LIGHT if whole else r.mode==Run.Mode.WALK and r.x>=Run.BENCH+65.
	if cleared and (r.misses!=1 or seen<0 or (change-seen)!=delay):
		printerr("Invalid delivery at ",interval," phase ",offset," lag ",delay)
		failures+=1
	cases+=1
	return {"clear":cleared,"cause":r.cause,"time":r.alive_time}

func _init():
	for whole in [false,true]:
		var since:=cases
		var label:="journey" if whole else "bench"
		var delays:=[12,21,27] if whole else [12,21,27,28,29,30,31,32,33,34,36]
		for delay in delays:
			var result:=[]
			var min_time:=999.
			var max_time:=0.
			for interval in [1,2,3,4,6]:
				var clear:=0
				for phase in interval:
					var outcome:=play(interval,phase,delay,whole)
					if outcome.clear:
						clear+=1
						min_time=minf(min_time,outcome.time)
						max_time=maxf(max_time,outcome.time)
					elif delay<=27 or outcome.cause!="bench":
						failures+=1
						printerr("Unexpected hit ",outcome.cause," delay ",delay," interval ",interval," phase ",phase)
				# At 60 Hz the hand closes 33 ticks after its first cue.
				# For each possible offset, one more tick of display lag
				# consumes one tick from the reaction window.
				if not whole and clear!=clampi(33-delay,0,interval):
					failures+=1
					printerr("Bench boundary shifted at ",interval," lag ",delay," clear ",clear)
				result.append("%dHz=%d/%d"%[60./interval,clear,interval])
			var duration:=" time %.2f to %.2f s"%[min_time,max_time] if whole else ""
			print(label," lag %.3f "%(delay*DT)," ".join(result),duration)
		print(label," cases=",cases-since)
	print("cadence cases=",cases," failures=",failures)
	quit(int(failures>0))
