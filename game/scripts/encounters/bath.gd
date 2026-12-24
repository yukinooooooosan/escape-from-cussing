extends "res://scripts/encounters/hold.gd"

func _init():
	configure(BATH-50,BATH,true,"water","長押しでシャワーを浴びる",1.8)

func advance(r,dt:float,use:bool):
	if r.out_time<0:
		# Judge the last displayed fixed state, before advancing time.
		if not use:
			if r.absent():
				r.leaving_bath=0
				r.depart()
				r.cue("cloth",r.x,-2)
			else:
				r.lose("room")
		else:
			var was:bool=r.absent()
			r.bath_time+=dt
			if was!=r.absent():
				r.cue("buzz",r.x+465,-1)
				if r.absent() and r.once("dent"): r.say("dent",1.88)
				if not r.absent(): r.speech=""
	if r.out_time>=1.77: r.finish()

func draw_room(view):
	if view.vx>16670 and view.vx<20500:view.hotel()

func draw_front(view):
	if view.x>18100 and view.x<20000:view.glass()
