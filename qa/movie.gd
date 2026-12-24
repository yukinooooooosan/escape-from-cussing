extends SceneTree
## A real-time input driver. SceneTree runs all production processing,
## audio and drawing. For a full run no simulation state is written.
const Play=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
var game:=Play.new()
var r:=game.run
var args:=OS.get_cmdline_user_args()
var btn:=false
var ready:=false
var tick:=0
var presses:=0
var prev:=Run.Mode.TITLE
var mirror:=false
var play_from:=0.0
var finish_at:=31000.0
var fail_at:=""
var hold_test:=false

func _initialize():
	mirror=args.has("--mirror")
	if args.has("--section"):
		var i:=args.find("--section")
		play_from=float(args[i+1])
		finish_at=float(args[i+2])
	if args.has("--fail"):
		fail_at=args[args.find("--fail")+1]
	hold_test=args.has("--turn")
	call_deferred("begin")

func begin():
	Input.use_accumulated_input=false
	root.add_child(game)
	if play_from>0: r.begin(play_from)
	ready=true

func finish(status:int):
	ready=false
	game.set_physics_process(false)
	game.sound.flush()
	for loop in game.sound.loops.values(): loop.stop()
	# Allow the mixer to release streams before destroying the context.
	await create_timer(.16).timeout
	quit(status)

func _physics_process(_delta:float) -> bool:
	if not ready:return false
	tick+=1
	if prev!=r.mode:
		print("Mode ",Run.Mode.keys()[r.mode]," at ",tick," x ",r.x," clock ",r.alive_time)
		prev=r.mode
	var action:=false
	match r.mode:
		Run.Mode.TITLE:
			action=tick>=116 and tick<137
		Run.Mode.WALK:
			action=Controls.hold(r,mirror,.35,fail_at)
			if hold_test and tick<704: action=(tick>147 and tick<227) or (tick>327 and tick<347) or (tick>420 and tick<427)
			if r.x>finish_at:
				print("Section done, ",presses," presses")
				finish(0)
		Run.Mode.LOST:
			if fail_at!="":
				if r.mode_time>2.2: finish(0 if r.cause==fail_at else 1)
			else:
				printerr("unexpected failure at ",r.x," ",r.cause)
				finish(1)
		Run.Mode.DAWN,Run.Mode.MIRROR:
			if r.mode_time>6.3:
				print("Complete ",Run.Mode.keys()[r.mode]," ",presses-1," presses, ",r.alive_time," s")
				finish(0 if (r.mode==Run.Mode.MIRROR)==mirror else 1)
	if action!=btn:
		var ev:=InputEventScreenTouch.new()
		ev.position=Vector2(400,185)
		ev.index=0
		ev.pressed=action
		Input.parse_input_event(ev)
		btn=action
		if action:
			presses+=1
			print("Press ",tick," ",r.moment," x ",snappedf(r.x,.1)," at ",snappedf(r.alive_time,.01))
	if tick>18000: finish(2)
	return false
