extends SceneTree
## Cut between three runs for a short Godot movie. Record with --fixed-fps 30.
## Travel between shots uses the same inputs, skipping audio and rendering.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
var game:=preload("res://scripts/main.gd").new()
var r:=game.run
var shot:=-1
var watch:=0.
var started:=false

func _initialize():
	call_deferred("begin")

func begin():
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	next_shot()
	started=true

func next_shot():
	shot+=1
	game.clear_buttons()
	game.sound.flush()
	match shot:
		0:
			r.begin()
			watch=15.82
		2:
			r.begin()
			watch=18.2
		3:
			r.begin()
			watch=5.
	for i in 60*300:
		if r.mode!=Run.Mode.WALK:break
		if (shot==0 and r.x>=15366) or (shot==1 and r.x>=Run.CHASE-97) or (shot==2 and r.action==Run.Action.SEAT and r.age>=16.3) or (shot==3 and r.action==Run.Action.CHASE and r.age>=16.18):
			print("Shot ",shot," at ",r.x," key ",r.memory.has_key)
			return
		r.tick(1./60,Controls.hold(r,watch))
	printerr("Could not cue shot ",shot," at ",r.x)
	quit(1)

func _process(_dt:float)->bool:
	if not started:return false
	if (shot==0 and r.left_seat>3.2) or (shot==1 and r.mode==Run.Mode.LIGHT and r.mode_time>=4.7) or (shot==2 and r.mode==Run.Mode.LOST and r.mode_time>=1.24):
		next_shot()
	if shot==3 and r.mode==Run.Mode.WALK and r.action==Run.Action.FREE and r.x>510. and r.x<1200.:
		game.sound.shutdown()
		quit()
		return true
	for i in 2:
		game.down=Controls.hold(r,watch)
		game._physics_process(1./60)
	game.render_state()
	return false
