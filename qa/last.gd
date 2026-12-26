extends SceneTree
const Run=preload("res://scripts/journey.gd")
const C=preload("controls.gd")
var game=preload("res://scripts/main.gd").new()
var r=game.run
var ready=false
func _initialize():call_deferred("begin")
func begin():
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	r.begin()
	for i in 60*333:
		if r.mode==Run.Mode.LIGHT:
			ready=true
			game.sound.flush()
			return
		r.tick(1./60,C.hold(r,15.8,.35,"",false))
	quit(1)
func _process(_dt:float)->bool:
	if not ready:return false
	for i in 3:game._physics_process(1./60)
	game.render_state()
	if r.mode_time>=16.2:
		game.sound.shutdown()
		quit()
		return true
	return false
