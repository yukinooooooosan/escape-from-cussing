extends "res://scripts/encounters/positions.gd"
## The phone first goes dark, then the man raises his chin. The lunge
## can be provoked at any point from the first *visible* warning.
const TELL:=166.0

func prompt(r)->String:
	if r.x>BENCH-640 and r.x<BENCH-200:
		var b=r.beat("bench")
		if b.resolved:
			return "指を離して、通り抜ける" if r.motion.press_time>2.85 and b.spent else ""
		if b.t<0:
			if not b.warn and r.motion.press_time>.99:return "離して、もう少し近づく"
			if r.lessons.has("bench") and not r.pressed:return "男が顔を上げたら、長押し"
	return ""

func draw_actor(stage,b):
	if b.spent:stage.reader(BENCH-25,592,254)
	else:stage.bench_actor.draw(stage,b)

func advance(r,b,dt:float):
	if b.t<0:
		if b.start-r.x>TELL:return
		b.warning_age+=dt
		if not b.warn:
			b.warn=true
			r.say("watch",1.14)
			r.cue("creak",BENCH)
		if r.x<b.start and r.motion.press_time<.175:return
		if r.speech=="watch":r.speech=""
		b.lead=clampf(b.start-r.x,0,TELL)
	b.t=0 if b.t<0 else b.t+dt
	if b.t>=.55 and b.t<.75 and absf(r.x-b.target)<=.10*r.SPEED+.01:
		r.lose("bench")
		return
	if b.t>=.75 and not b.resolved:
		b.resolved=true
		r.cue("cloth",b.target)
		r.misses+=1
	if b.t>.87 and r.once("phone"):r.cue("key",b.target,-8)
	if b.t>=2.38:b.spent=true
