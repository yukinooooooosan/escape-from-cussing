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
			var old:float=r.shower_cycle()
			var was:bool=r.absent()
			r.bath_time+=dt
			var u:float=r.shower_cycle()
			if r.bath_time>=.58 and r.once("bed"):r.say("paid",1.91)
			if r.bath_time>=2.58 and r.once("but"):r.say("trouble",1.44)
			if r.bath_time>=4.13 and r.once("wait_guest"):r.say("wait_guest",2.17)
			if old<1.07 and u>=1.07:
				if r.bath_time>BED_REPEAT:r.cue("knock",BATH+48,-6)
				else:r.cue("cloth",BATH+618,-4)
			if old<BED_RETURN-1.08 and u>=BED_RETURN-1.08:r.cue("creak",BATH+618,-3)
			if was!=r.absent():
				r.cue("buzz" if not was else "softstep",r.x+465,-3)
				r.speech=""
	if r.out_time>=1.77: r.finish()

func approach(r,old:float):
	super.approach(r,old)
	if r.cross_at(old,18902):r.say("water",1.48)
	if r.leaving_bath>0 and r.cross_at(old,19400):r.cue("creak",19644,-6)

func draw_room(view):
	if view.vx>16670 and view.vx<20500:view.hotel()

func draw_front(view):
	if view.x>18100 and view.x<20000:view.glass()
