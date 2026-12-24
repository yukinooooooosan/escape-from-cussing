extends "res://scripts/encounters/positions.gd"

func prompt(r)->String:
	if r.x>BENCH-640 and r.x<BENCH-200:
		var b=r.beat("bench")
		if b.resolved: return "指を離して、通り抜ける" if r.pressed else ""
		if b.t<0:
			if r.motion.press_time>.65: return "離して、もう少し近づく"
			return "腰が浮いたら、長押しで止まる"
		if r.pressed:return "そのまま、待つ"
	return ""

func draw_actor(stage,b):
	if b.spent:stage.reader(BENCH-25,592,268)
	else:stage.reach(b)

func advance(r,b,dt:float):
	if r.x<b.start and b.t<0:
		if b.start-r.x<119 and not b.warn:
			b.warn=true
			r.cue("creak",BENCH)
		if b.start-r.x>33 or r.motion.press_time<.175:return
	b.t=0 if b.t<0 else b.t+dt
	if b.t>=.55 and b.t<.75 and absf(r.x-b.target)<=.10*r.SPEED+.01:
		r.lose("bench")
		return
	if b.t>=.75 and not b.resolved:
		b.resolved=true
		r.cue("cloth",b.target)
		r.misses+=1
	if b.t>=2.30: b.spent=true
