extends "res://scripts/encounters/hold.gd"

func _init():
	project=true
	configure(SEAT-80,SEAT,true,"stand","長押しで空席に座る")

func approach(r,old:float):
	super.approach(r,old)
	if r.cross_at(old,16867): r.cue("latch",17169,-9)

func entered(r):
	if not r.triggered.has("seat_line"):r.say("stand",1.23)

func advance(r,dt:float,use:bool):
	if r.out_time<0:
		if not use:
			if r.seat_release<0.:r.seat_release=r.age-dt
			# A tap can interrupt the side-view sit before the cut to the film.
			if r.seat_release<.91:r.age-=dt
			r.seat_lift=minf(RESEAT,r.seat_lift+dt)
			if r.seat_gap>=RESEAT-.0000001:
				r.film_length=r.projection_time()
				r.memory.watched=r.seat_release
				r.memory.has_key=key_visible(r.seat_release)
				r.depart()
				r.left_seat=0.
				if r.film_length>.39:r.cue("chair_up",r.x,-1)
				return
			r.seat_gap+=dt
		else:
			r.seat_release=-1.
			r.seat_gap=0.
			r.seat_lift=move_toward(r.seat_lift,0.,dt*1.45)
			if r.age>=LIMIT-.0000001:
				r.lose("row")
				return
		if r.age>=2.04 and r.once("camera"): r.say("stay" if r.thoughts.again else "movie",2.07)
		elif r.age>=4.14 and r.once("filmed") and not r.thoughts.again:r.say("filmed",1.69)
		elif r.age>=5.89 and r.once("close"):
			var changed:bool=r.thoughts.again and r.thoughts.last_answer!=r.memory.answered
			r.say("other" if changed else "strange",1.34)
		elif r.age>=9.21 and r.once("notice"): r.say("more" if r.thoughts.again else "eyes",1.27)
		if r.age>=.35 and r.once("seat"): r.cue("chair",r.x,-2)
		if r.age>=1.96 and r.once("doorbell"): r.cue("bell",SEAT-245,-6)
		if r.age>=4.27 and r.once("whisper"): r.cue("cloth",SEAT+378,-4)
		if r.age>=10.59 and r.once("slip"): r.cue("scrape",SEAT-480,-1)
		if r.age>=10.98 and r.once("flare"): r.cue("latch",SEAT+70,-6)
		for i in [3.65,5.3,6.3,8.05,9.22,10.5,12.2,13.5,15.0,16.7]:
			if r.age>=i and r.once("seat_"+str(i)): r.cue("chair_up" if i<5 or i>15 else "chair",r.x+375*cos(i*3),-1.5)
	elif r.memory.has_key:
		if r.out_time>=KEY_CATCH and r.once("catch_key"):r.cue("key",r.x+80,1)
		if r.out_time>=1.68:r.finish()
	elif r.out_time>.29+.83*smoothstep(.0,1.1,r.age-r.out_time):
		r.finish()

static func key_visible(t:float)->bool:
	return t>=KEY_FRAME-.0000001 and t<LIMIT-.0000001

func draw_room(view):
	if view.vx>12800 and view.vx<18020:view.theater()

func draw_front(view):
	if view.x>14880 and view.x<16880:view.edge_row()
