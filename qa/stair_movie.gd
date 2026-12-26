extends SceneTree
const Controls=preload("controls.gd")
const Game=preload("res://scripts/main.gd")
var game:=Game.new()
func _initialize():call_deferred("start")
func start():
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.run.begin()
	game.sound.muted=true
	while game.run.x<1124:
		game.down=Controls.hold(game.run)
		game._physics_process(1./60)
	game.sound.muted=false
	while game.run.x<3240:
		for i in 2:
			game.down=Controls.hold(game.run)
			game._physics_process(1./60)
		game.render_state()
		await process_frame
	game.sound.shutdown()
	quit()
