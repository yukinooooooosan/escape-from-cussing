extends Node2D
const Run=preload("res://scripts/journey.gd")
const Stage=preload("res://scripts/stage.gd")
var run:=Run.new()
var stage:=Stage.new()
var down:=false
var sound:=preload("res://scripts/sound.gd").new()
var shade:=ColorRect.new()
var lens:=ShaderMaterial.new()
var held:={}

func _ready():
	add_child(sound)
	run.begin()
	stage.run=run
	add_child(stage)
	lens.shader=preload("res://scripts/vision.gdshader")
	shade.material=lens
	shade.size=Vector2(1280,720)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	render_state()

func _input(event:InputEvent) -> void:
	var key:=-1
	if event is InputEventScreenTouch: key=event.index
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT: key=-2
	elif event is InputEventKey and event.keycode in [KEY_SPACE,KEY_ENTER] and not event.echo: key=-int(event.keycode)-100
	if key==-1: return
	if event.pressed: held[key]=true
	else: held.erase(key)
	var prev:=down
	down=!held.is_empty()
	if prev and not down and run.mode==Run.Mode.LOST: run.begin(run.checkpoint)

func _physics_process(dt:float):
	run.tick(dt,down)
	sound.tick(run,dt)
	render_state()

func render_state():
	stage.refresh()
	lens.set_shader_parameter("sight",run.motion.sight)
	lens.set_shader_parameter("pivot",(run.x-stage.cx)/1280)
	lens.set_shader_parameter("eyes",Vector2((run.x-stage.cx)/1280,.41+run.motion.crouch*.095))
	lens.set_shader_parameter("tick",run.clock)
	lens.set_shader_parameter("threat",1.0 if run.mode==Run.Mode.HIT else 0.0)
	lens.set_shader_parameter("veil",.62 if run.mode==Run.Mode.LOST else 0.0)
