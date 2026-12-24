extends "movie.gd"
## Short 30 Hz art review. Each cut starts a fresh run at its own mark.
const SHOTS=[
	[0,11.7],[2520,4.9],[3770,3.1],[5570,4.3],[7400,4.9],
	[8730,4.6],[12180,2.7],[15305,6.6],[18885,7.8],
	[20372,5.8],[21150,4.6],[22750,4.1],[25648,4.0],[29270,4.1]
]
var shot:=0
var frame:=0

func _physics_process(_delta:float)->bool:
	if not ready:return false
	tick+=1
	frame+=1
	if frame>roundi(SHOTS[shot][1]*60):
		shot+=1
		if shot==SHOTS.size():
			print("Cuts complete ",shot)
			finish(0)
			return false
		game.clear_buttons()
		game.sound.flush()
		btn=false
		r.begin(SHOTS[shot][0])
		r.alive_time=.15
		frame=1
	if r.mode in [Run.Mode.HIT,Run.Mode.LOST] or game.suspended:
		printerr("Unexpected interruption at ",r.x)
		finish(1)
		return false
	var hold:=tick>=94 and tick<112 if r.mode==Run.Mode.TITLE else Controls.hold(r,3.64)
	if hold!=btn:
		btn=hold
		var ev:=InputEventScreenTouch.new()
		ev.position=Vector2(400,185)
		ev.index=0
		ev.pressed=btn
		Input.parse_input_event(ev)
	print_verbose("cut ",shot," at ",r.x)
	return false
