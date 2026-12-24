extends "res://scripts/encounters/hold.gd"

func _init():
	configure(STALL_OPEN,STALL_END,false,"","")

func prompt(r)->String:
	if r.action==action:
		if r.out_time>=0: return ""
		if r.age>=STALL_SAFE: return "離して、外へ"
		if r.age<1.55: return "そのまま、隠れる"
	elif r.action==r.Action.FREE and not r.handoff:
		if accepts(r):return "長押しで個室に入る"
		if r.x>start-256 and r.x<start and r.motion.press_time>.65:
			return "離して、個室の前まで進む"
	return ""

func approach(r,old:float):
	if r.cross_at(old,start-411): r.cue("heavy",STALL)
	elif r.cross_at(old,start-224): r.say("stall",2.65)

func entered(r):
	r.cue("creak",STALL)

func missed(r):
	if r.x>stop and r.x<13600 and not r.triggered.has(action):r.lose("late")

func advance(r,dt:float,use:bool):
	if r.out_time<0 and not use:
		if r.age-dt<STALL_SAFE-0.00001: r.lose("early");return
		r.depart()
		r.cue("creak",STALL,-3)
	if r.age>=.85 and r.once("click"): r.cue("key",STALL)
	if r.age>=1.73 and r.once("handle"):
		r.cue("latch",STALL+34)
		r.say("breath",1.64)
	if r.age>=SWITCH_SHOES: r.handoff=true
	if r.age>=STALL_SAFE and r.once("safe"):
		r.cue("heavy",STALL-278)
		r.say("gone",2.03)
	if r.out_time>=1.28:
		r.x=STALL+32
		r.last_step=floori(T.phase(r.x))
		r.finish()

func draw_room(view):
	if view.vx>11500 and view.vx<14000 and view.stage.plates.has(10):view.toilet()

func draw_front(view):
	if view.run.action==action and view.run.age>=.63 and view.run.release_progress()<=.63:
		view.stage.special.draw_panel(view,view.stage.special.openness())
