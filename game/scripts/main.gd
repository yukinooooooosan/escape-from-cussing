extends Node2D
## Input edges are shared by touch, mouse and keyboard. A release from the
## incident itself can never confirm retry or skip an ending.
const Run=preload("res://scripts/journey.gd")
const Stage=preload("res://scripts/stage.gd")
const Cards=preload("res://scripts/cards.gd")
var run:=Run.new()
var stage:=Stage.new()
var sound:=preload("res://scripts/sound.gd").new()
var shade:=ColorRect.new()
var lens:=ShaderMaterial.new()
var cards:=Cards.new()
var down:=false
var held:={}
var confirm:=-1
var suspended:=false
var pending_frame:=false
var portrait:=false
var was_holding:=false
var orientation: JavaScriptObject
var page: JavaScriptObject

func _ready():
	add_child(sound)
	run.title()
	stage.run=run
	add_child(stage)
	lens.shader=preload("res://scripts/vision.gdshader")
	shade.material=lens
	shade.size=Vector2(1280,720)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	cards.run=run
	add_child(cards)
	# A stretch-mode viewport stays 1280 x 720 when CSS rotates. Observe
	# the very same media query as the HTML curtain instead of its pixels.
	if OS.has_feature("web"):
		var window:=JavaScriptBridge.get_interface("window")
		orientation=window.matchMedia("(orientation: portrait)")
		page=JavaScriptBridge.get_interface("document")
	get_viewport().size_changed.connect(on_resize)
	on_resize()
	render_state()

func on_resize():
	portrait=orientation!=null and orientation.matches
	if portrait and run.mode in [Run.Mode.WALK,Run.Mode.HIT] and not suspended:
		interrupt()

func interrupt():
	if not suspended:
		was_holding=down
		suspended=run.mode in [Run.Mode.WALK,Run.Mode.HIT]
		sound.pause(true)
	held.clear()
	down=false
	confirm=-1
	render_state()

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		if not is_node_ready(): return
		interrupt()
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN or what==NOTIFICATION_APPLICATION_RESUMED:
		if is_node_ready() and not suspended: sound.pause(false)

func _input(event:InputEvent) -> void:
	if orientation!=null and orientation.matches: return
	var key:=-1
	if event is InputEventScreenTouch: key=event.index
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT: key=-2
	elif event is InputEventKey and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] and not event.echo: key=-int(event.keycode)-100
	if key==-1: return
	var cancelled:=false
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		cancelled=event.canceled
	if event.pressed and not cancelled: held[key]=true
	else: held.erase(key)
	var prev:=down
	down=!held.is_empty()
	if cancelled: confirm=-1
	if suspended:
		# Resume the old hold on touch-down, the old walk on release.
		if not cancelled and ((down and was_holding) or (prev and not down)):
			suspended=false
			sound.pause(false)
		return
	if not prev and down:
		if run.mode in [Run.Mode.TITLE,Run.Mode.LOST] or (run.mode in [Run.Mode.DAWN,Run.Mode.MIRROR] and run.mode_time>3.4):
			confirm=run.mode
	if prev and not down:
		if confirm==run.mode:
			sound.flush()
			match run.mode:
				Run.Mode.TITLE:
					run.begin()
					sound.play("cloth",0,-6)
				Run.Mode.LOST: run.retry()
				Run.Mode.DAWN, Run.Mode.MIRROR: run.title()
		confirm=-1

func _physics_process(dt:float):
	if orientation!=null:
		if portrait!=orientation.matches: on_resize()
		if page.hidden and not suspended and run.mode in [Run.Mode.WALK,Run.Mode.HIT]:
			interrupt()
	if suspended or portrait:
		return
	run.tick(dt,down)
	sound.tick(run,dt)
	pending_frame=true

func _process(_dt:float):
	# Rendering can skip a physics tick without losing input or a sound cue.
	if pending_frame:
		pending_frame=false
		render_state()

func render_state():
	var live:=run.mode!=Run.Mode.TITLE
	stage.visible=live
	shade.visible=live
	if live:
		stage.refresh()
		lens.set_shader_parameter("sight",run.motion.sight)
		lens.set_shader_parameter("pivot",(run.x-stage.cx)/1280)
		lens.set_shader_parameter("eyes",Vector2((run.x-stage.cx)/1280,.41+run.motion.crouch*.095))
		lens.set_shader_parameter("tick",run.clock)
		lens.set_shader_parameter("threat",1.0 if run.mode==Run.Mode.HIT else 0.0)
		lens.set_shader_parameter("veil",.64 if run.mode==Run.Mode.LOST else 0.0)
		lens.set_shader_parameter("dawn",smoothstep(29080,30160,run.x))
	cards.waiting=suspended
	cards.hand=down and confirm==run.mode
	cards.queue_redraw()
