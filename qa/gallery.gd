extends SceneTree
## Real input for menu transitions, fixed-rate stepping between captures.
## No test script is included in a shipping Godot build.
const Game=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
const DT:=1.0/60.0
const MARKS:=[1,196,491,865,1150,1450,1690,2110,2320,2780,3170,3362,3530,3770,4260,4690,4880,5240,5570,5924,6170,6580,7210,7520,7810,8140,8630,9230,9650,10100,10600,10970,11500,12090,12332,12580,13210,13680,14100,14550,14910,15255,15488,15760,16020,16380,16950,17390,17730,18280,18650,19000,19390,19605,19740,19952,20200,20760,21190,21490,21780,22050,22300,22560,22850,23330,23890,24300,24870,25280,25820,26180,26500,26820,27100,27460,27750,27970,28330,28600,28910,29150,29450,29765,30010]
const SELECTED:=[
	"title","x00196","x00491","x01150","x01450","02410_fitting_029",
	"x03770","x04690","05015_locker_058","x06580","x07210","x07520",
	"07695_bench_007","07695_bench_029","07695_bench_058","07695_bench_082",
	"x07810","x08630","08910_swing_058","10202_wc_058","x11500",
	"x12580","12800_fingers_058","x13680","14110_guest_082","x15255",
	"15367_beam_153","15367_beam_188","17860_lift_058","x19740",
	"20235_gaze_058","20235_gaze_082","x21780","x22850","23710_gaze_058",
	"25538_double_058","x26820","x27460","28065_gate_058","x29150",
	"x29450","x30010","morning","dawn","mirror090","mirror303","hit","retry","retried"
]
var game:=Game.new()
var run:=game.run
var out:=OS.get_environment("TEST_OUT")
var args:=OS.get_cmdline_user_args()
var snaps:=0

func _initialize(): call_deferred("test")
func snap(label:String):
	if args.has("--selected") and label not in SELECTED: return
	game.render_state()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.save_png(out+"/"+label+".png")
	snaps+=1

func key(down:bool):
	var e:=InputEventScreenTouch.new()
	e.position=Vector2(241,165)
	e.index=0
	e.pressed=down
	game._input(e)

func tick(down:bool):
	if game.down!=down: key(down)
	run.tick(DT,game.down)

func test():
	if out=="": out=ProjectSettings.globalize_path("res://../outputs/gallery")
	DirAccess.make_dir_recursive_absolute(out)
	root.add_child(game)
	game.set_physics_process(false)
	game.sound.muted=true
	for i in 107: tick(false)
	await snap("title")
	key(true)
	await snap("down")
	key(false)
	if run.mode!=Run.Mode.WALK:
		printerr("title failed")
		quit(1)
		return
	if args.has("--title"):
		await snap("walk")
		quit(0)
		return
	var index:=0
	var last:=""
	var stop_at:=999999.0
	if args.size()>=2:
		run.begin(float(args[0]))
		stop_at=float(args[1])
		while index<MARKS.size() and MARKS[index]<run.x: index+=1
	for i in 18500:
		tick(Controls.hold(run))
		if run.mode!=Run.Mode.WALK: break
		if run.x>stop_at:
			print("section: ",run.x," captures: ",snaps)
			quit(0)
			return
		if index<MARKS.size() and run.x>=MARKS[index]:
			await snap("x%05d"%MARKS[index])
			index+=1
		for b in run.events:
			if b.spent or b.t<0 or b.t>4.2: continue
			var frame:=roundi(b.t*60)
			if frame in [7,29,58,82,116] or (b.kind=="beam" and frame in [153,188,203,223]):
				await snap("%05d_%s_%03d"%[roundi(b.start),b.kind,frame])
	if run.mode!=Run.Mode.DAWN:
		printerr("replay failed ",run.x," ",run.cause)
		quit(1)
		return
	await snap("morning")
	for i in 321: tick(false)
	await snap("dawn")
	key(true)
	key(false)
	print("after ending: ",run.mode)
	run.begin(29200)
	for i in 601:
		tick(Controls.hold(run,true))
		if run.mode==Run.Mode.MIRROR and roundi(run.mode_time*60) in [7,90,303]:
			await snap("mirror%03d"%roundi(run.mode_time*60))
	run.begin(7300)
	for i in 375:
		tick(false)
		if run.mode==Run.Mode.HIT and roundi(run.mode_time*60)==10: await snap("hit")
	await snap("retry")
	key(true)
	key(false)
	await snap("retried")
	print("retry: ",run.mode," ",run.x," captures: ",snaps)
	quit(0 if run.mode==Run.Mode.WALK and run.x==7300 else 1)
