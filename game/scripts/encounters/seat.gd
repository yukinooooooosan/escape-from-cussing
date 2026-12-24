extends "res://scripts/encounters/hold.gd"

func _init():
	project=true
	configure(SEAT-80,SEAT,true,"stand","長押しで空席に座る")

func advance(r,dt:float,use:bool):
	if r.out_time<0:
		if not use:
			r.depart()
			r.film_length=r.age-dt
			r.memory.watched=r.film_length
			r.left_seat=0
			if r.film_length>.39: r.cue("chair_up",r.x,-1)
		elif r.age>=LIMIT-.0000001: r.lose("row")
		elif r.age>=3.75 and r.once("camera"): r.say("movie",2.38)
		elif r.age>=8.64 and r.once("close"): r.say("strange",1.89)
		elif r.age>=13.6 and r.once("notice"): r.say("eyes",1.79)
		if use and r.age>=.35 and r.once("seat"): r.cue("chair",r.x,-2)
		if use and r.age>=1.02 and r.once("doorbell"): r.cue("bell",SEAT-245,-6)
		if use and r.age>=10.59 and r.once("slip"): r.cue("scrape",SEAT-480,-1)
		if use and r.age>=15.47 and r.once("flare"): r.cue("latch",SEAT+70,-6)
		for i in [3.6,6.3,8.7,11.2,13.1,15.0,16.7]:
			if use and r.age>=i and r.once("seat_"+str(i)): r.cue("chair_up" if i<5 or i>15 else "chair",r.x+375*cos(i*3),-1.5)
	elif r.out_time>.29+.83*smoothstep(.0,1.1,r.age-r.out_time):
		r.finish()

func draw_room(view):
	if view.vx>12800 and view.vx<18020:view.theater()

func draw_front(view):
	if view.x>14880 and view.x<16880:view.edge_row()
