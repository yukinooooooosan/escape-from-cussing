extends Node2D
## Input edges are shared by touch, mouse and keyboard. A release from the
## incident itself can never confirm retry or skip an ending.
const Run=preload("res://scripts/journey.gd")
const Stage=preload("res://scripts/stage.gd")
const Cards=preload("res://scripts/cards.gd")
const Menu=preload("menu.gd")
var menu:=Menu.new()
var run:=Run.new()
# The suspended run owns its thrown props, even during another chase.
var flights:={}

var stage:=Stage.new()
var sound:=preload("res://scripts/sound.gd").new()
var window_scene:=preload("res://scripts/carriage.gd").new()
var coach:=Sprite2D.new()
var exposure:=ShaderMaterial.new()
var cinema:=preload("res://scripts/cinema.gd").new()
var shade:=ColorRect.new()
var lens:=ShaderMaterial.new()
var cards:=Cards.new()
var aftermath:=preload("res://scripts/after/direction.gd").new()
var street:=preload("rain_title.gd").new()
var down:=false
var held:={}
var confirm:=-1
var suspended:=false
var pending_frame:=false
var tap:=false
var portrait:=false
var was_holding:=false
var closing:=false
var orientation: JavaScriptObject
var page: JavaScriptObject
var interrupt_epoch:=0

func _ready():
	add_child(sound)
	if OS.has_feature("pc"):
		get_tree().auto_accept_quit=false
	run.title()
	menu.game=self
	menu.book.load_progress(run,not scene_file_path.is_empty())
	flights[run]=stage.rooms.drops
	stage.run=run
	add_child(stage)
	lens.shader=preload("res://scripts/vision.gdshader")
	shade.material=lens
	shade.size=Vector2(1280,720)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	add_child(window_scene)
	exposure.shader=preload("res://scripts/coach.gdshader")
	coach.material=exposure
	coach.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
	add_child(coach)
	add_child(cinema)
	cards.run=run
	cards.stage=stage
	add_child(street)
	add_child(aftermath)
	add_child(cards)
	add_child(menu)
	menu.open(Menu.Page.HOME)
	# A stretch-mode viewport stays 1280 x 720 when CSS rotates. Observe
	# the very same media query as the HTML curtain instead of its pixels.
	if OS.has_feature("web"):
		var window:=JavaScriptBridge.get_interface("window")
		orientation=window.matchMedia("(orientation: portrait)")
		page=JavaScriptBridge.get_interface("document")
		if page.cruisingPause!=null:interrupt_epoch=int(page.cruisingPause)
	get_viewport().size_changed.connect(on_resize)
	on_resize()
	render_state()

func switch_run(next:Run):
	if run==next:return
	clear_buttons()
	sound.flush()
	sound.pause(false)
	for old in flights.keys():
		if old!=menu.saved and old!=menu.original and old!=next:flights.erase(old)
	if not flights.has(next):
		flights[next]=preload("wardrobe_flight.gd").new()
		next.shedding.connect(flights[next].capture)
	run=next
	stage.rooms.drops=flights[next]
	stage.run=next
	cards.run=next
	menu.book.previous=-1

func on_resize():
	# Small Web windows draw at the backing canvas size. Keep the
	# stage coordinates at 1280x720 on all devices, including Retina.
	if OS.has_feature("web"):
		var pixels:=DisplayServer.window_get_size()
		var compact:=minf(pixels.x/1280.0,pixels.y/720.0)<0.86
		var mode:=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if compact else Window.CONTENT_SCALE_MODE_VIEWPORT
		if get_window().content_scale_mode!=mode:
			get_window().content_scale_mode=mode
		if compact and stage.actor.material==null:
			var face_filter:=ShaderMaterial.new()
			face_filter.shader=preload("res://scripts/compact.gdshader")
			stage.actor.material=face_filter
		elif not compact:
			stage.actor.material=null
	portrait=orientation!=null and orientation.matches
	if portrait:
		enter_portrait()

func clear_buttons():
	held.clear()
	tap=false
	down=false
	confirm=-1

func in_story()->bool:
	return run.mode in [Run.Mode.WALK,Run.Mode.HIT,Run.Mode.DREAM,Run.Mode.HANDS_CUTIN] or (run.mode==Run.Mode.LIGHT and run.mode_time<Run.EPILOGUE)

func interrupt_menu()->bool:
	menu.cancel()
	if menu.view==Menu.Page.REPLAY:
		menu.stopped=true
		menu.queue_redraw()
		sound.pause(true)
	return menu.view!=Menu.Page.PLAY

func enter_portrait():
	if interrupt_menu():return
	if in_story():
		if not suspended:interrupt()
	else:
		# The release can happen over the orientation notice instead of
		# the canvas. It must not confirm a menu card after rotation.
		clear_buttons()
		render_state()

func interrupt(during_hold:=false):
	if interrupt_menu():return
	if not suspended:
		was_holding=down or during_hold
		suspended=in_story()
		sound.pause(true)
	clear_buttons()
	render_state()

func _notification(what:int):
	if closing: return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and OS.has_feature("pc"):
		close_window()
	elif what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
		if not is_node_ready(): return
		interrupt()
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN or what==NOTIFICATION_APPLICATION_RESUMED:
		if is_node_ready() and not suspended and not menu.blocks(): sound.pause(false)

func close_window():
	# The audio mixer releases its playbacks on its own thread. Let it
	# complete the stop before the main scene and the audio server exit.
	closing=true
	set_process_input(false)
	set_physics_process(false)
	set_process(false)
	sound.shutdown()
	await get_tree().create_timer(.17,true,false,true).timeout
	get_tree().quit()

func check_background():
	if page==null:return
	var epoch=page.cruisingPause
	if epoch!=null and int(epoch)!=interrupt_epoch:
		interrupt_epoch=int(epoch)
		if interrupt_menu():return
		if in_story():
			interrupt()
		else:
			# Do not let a touch from a hidden title/loss card confirm.
			clear_buttons()
			if not page.hidden:sound.pause(false)

func _input(event:InputEvent) -> void:
	check_background()
	if orientation!=null and orientation.matches: return
	if menu.view==Menu.Page.HOME and run.mode!=Run.Mode.TITLE:menu.open(Menu.Page.PLAY)
	if menu.handle(event):return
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
	if cancelled:
		if not down:confirm=-1
		if prev and not down and run.mode==Run.Mode.WALK:
			interrupt(true)
			return
	if suspended:
		# Resume the old hold on touch-down, the old walk on release.
		if not cancelled and ((down and was_holding) or (not was_holding and prev and not down)):
			suspended=false
			sound.pause(false)
		return
	if not prev and down:
		if sound.muted and page!=null and not page.hidden: sound.pause(false)
		if run.mode==Run.Mode.WALK: tap=true
		if (run.showing_loss() and run.loss.can_skip()) or run.mode==Run.Mode.LOST or (run.mode==Run.Mode.LIGHT and run.mode_time>Run.RETURN_TITLE):
			confirm=run.mode
	if prev and not down:
		if confirm==run.mode and (not run.showing_loss() or run.loss.can_skip()):
			sound.flush()
			match run.mode:
				Run.Mode.HIT,Run.Mode.HANDS_CUTIN:run.skip_loss()
				Run.Mode.LOST: run.retry()
				Run.Mode.LIGHT:
					if menu.original:
						menu.restore()
						if not suspended:menu.pause_game()
					else:
						run.title()
						menu.home()
		confirm=-1

func _physics_process(dt:float):
	if orientation!=null:
		check_background()
		if portrait!=orientation.matches: on_resize()
		if page.hidden and not suspended and in_story():
			interrupt()
	if suspended or portrait or menu.blocks():
		return
	run.tick(dt,down or tap)
	if menu.view==Menu.Page.REPLAY:
		if run.loss.time>=run.loss.finish+2.15:
			menu.back()
			return
	elif menu.view==Menu.Page.PLAY:
		menu.book.observe(run)
	tap=false
	sound.tick(run,dt)
	pending_frame=true

func _process(_dt:float):
	# Rendering can skip a physics tick without losing input or a sound cue.
	if pending_frame:
		pending_frame=false
		render_state()

# One foreground layer spans the platform and window cuts.
func refresh_coach(live:bool):
	if not live or run.action not in [Run.Action.BOARD,Run.Action.ARRIVE]:
		if coach.texture:coach.texture=null
		return
	if not coach.texture:
		coach.texture=stage.coach if stage.coach else Stage.Plates.picture("coach")
		coach.scale=Vector2(1444,819)/coach.texture.get_size()
	var age:=run.age
	coach.position=Vector2(Run.coach_center(age),364.5)
	# Fixed shutter interval keeps the blur independent of frame rate.
	var distance:=absf(Run.coach_center(age+.04)-Run.coach_center(age-.04))
	exposure.set_shader_parameter("travel",distance/1444.)

func render_state():
	if menu.view==Menu.Page.HOME and run.mode!=Run.Mode.TITLE:menu.open(Menu.Page.PLAY)
	menu.queue_redraw()
	aftermath.replaying=menu.view==Menu.Page.REPLAY
	var live:=run.mode!=Run.Mode.TITLE
	street.visible=not live
	if street.visible:street.update_lights(run.clock)
	window_scene.refresh(run,stage,live)
	var covered:=aftermath.covers_world(run)
	# A gallery clip or another chapter may have evicted the room used by
	# an already frozen loss. Restore its scenery before the first redraw.
	if covered and run.cause in ["late","early","room","glass"]:
		var tile:=10 if run.cause in ["late","early"] else (15 if run.cause=="room" else 17)
		if not stage.plates.has(tile):stage.refresh()
	stage.visible=live and not covered and not window_scene.visible and run.action!=Run.Action.STOOL
	shade.visible=stage.visible
	if stage.visible:
		stage.refresh()
		lens.set_shader_parameter("sight",run.motion.sight)
		var pivot:=stage.actor.global_position.x/1280.0
		lens.set_shader_parameter("pivot",pivot)
		lens.set_shader_parameter("eyes",Vector2(pivot,.41+run.motion.crouch*.095))
		lens.set_shader_parameter("tick",run.clock)
		var physical:=run.cause in ["bench","late","early","hands"]
		var pressure:=smoothstep(.0,.16,run.aftershock())*(1-smoothstep(.23,1.13,run.aftershock()))
		lens.set_shader_parameter("threat",pressure if physical else .0)
		lens.set_shader_parameter("cold",pressure if not physical else .0)
		lens.set_shader_parameter("veil",maxf(run.entry_dim(),.64*smoothstep(.92,1.28,run.aftershock())))
		lens.set_shader_parameter("dawn",stage.ambient())
		if run.cause=="cab":
			lens.set_shader_parameter("dawn",.91*smoothstep(.0,.92,run.loss.time))
			lens.set_shader_parameter("cold",0.)
			lens.set_shader_parameter("veil",0.)
		if run.loss.at_bridge():
			lens.set_shader_parameter("dawn",.48)
			lens.set_shader_parameter("sight",.32)
			lens.set_shader_parameter("pivot",.405)
			lens.set_shader_parameter("eyes",Vector2(.51,.29))
			lens.set_shader_parameter("cold",.0)
			lens.set_shader_parameter("veil",.0)
	refresh_coach(live and not covered)
	if covered:cinema.hide()
	else:cinema.refresh(run,stage)
	aftermath.refresh(run,stage,down and confirm==run.mode)
	cards.paused=menu.view==Menu.Page.PAUSE
	cards.waiting=suspended
	cards.resume_hold=was_holding
	cards.hand=down and confirm==run.mode
	cards.queue_redraw()
