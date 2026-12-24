extends Node2D
const Actor = preload("res://scripts/actor.gd")
var actor := Actor.new()
var down := false

func _ready() -> void:
	actor.position=Vector2(496,622)
	actor.dress=1
	actor.motion.reset(false)
	add_child(actor)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch or e is InputEventMouseButton or (e is InputEventKey and e.keycode==KEY_SPACE):
		down=e.pressed

func _physics_process(dt: float) -> void:
	actor.motion.tick(dt,down,actor.gait.cycle,false,0)
	actor.ground_x += 144.0*dt*actor.motion.walk_speed
	actor.pose()
