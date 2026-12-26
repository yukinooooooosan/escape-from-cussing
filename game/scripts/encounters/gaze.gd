extends "res://scripts/encounters/positions.gd"
const T=preload("res://scripts/terrain.gd")

func prompt(r)->String:
	if r.lessons.has("gaze") and r.x>9780 and r.x<10580 and not r.beat("gaze").resolved:
		return "後ろの足音に、振り向く"
	return ""

func advance(r,b,dt:float):
	if r.x<b.start and b.t<0:
		if r.x>FIRST_FOOTSTEP:
			r.shade_x=r.x-385
			r.shade_opacity=.66*smoothstep(.06,.87,r.double_step)
			if r.double_step>.63 and not b.warn:
				b.warn=true
				r.cue("heavy",r.shade_x,-3)
		return
	b.t=0 if b.t<0 else b.t+dt
	var gap:float=385.0-b.t*103.0
	if b.t<=0 or (fposmod(b.t,.66)<dt and not b.resolved):
		r.cue("scrape",r.x-maxf(20,gap),2)
	if not b.resolved:
		r.shade_x=r.x-gap
		r.shade_opacity=maxf(r.shade_opacity,smoothstep(0,.34,b.t))
		if r.motion.sight>=.77 and r.motion.look>.92: b.stop+=dt
		else: b.stop=0
		# Meet the player's gaze before the recoil and its subtitle.
		r.shade_front=move_toward(r.shade_front,1.0 if b.stop>0 else 0.0,dt*6.25)
		if r.pulse<=0:
			r.pulse=.73
			r.cue("pulse",r.x,-2)
		if b.stop>.38:
			b.resolved=true
			b.stop=b.t
			# Remember exactly where he stopped. The player may have run
			# several strides beyond the start of the encounter by now.
			r.shade_rest=r.shade_x
			r.cue("cloth",r.shade_x)
			r.thoughts.react(r,"avert",1.79,10590.)
		elif gap<66: r.lose("gaze")
	else:
		var s:float=b.t-b.stop
		r.shade_recoil=smoothstep(0,.33,s)
		r.shade_front=1.0-smoothstep(.0,.22,s)
		r.shade_opacity=1.0-smoothstep(1.29,2.23,s)
		# Step back onto a real tread and finish in double support.
		var mark:=floori(T.phase(r.shade_rest-66.0))
		var tread:=T.anchor(mark)
		var width:=T.HALF if T.stair(tread) else T.STEP
		r.shade_x=lerpf(r.shade_rest,tread-width*.44,smoothstep(.07,1.18,s))
		if s>=2.31: b.spent=true
