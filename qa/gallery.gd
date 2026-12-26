extends SceneTree
## Draw the exact same game that ships. Simulate between frames, submitting
## touch down/up pairs to the game, then save the real Godot framebuffer.
const Game=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
const Text=preload("res://scripts/dialogue.gd")
const Controls=preload("controls.gd")
const DT:=1.0/60
const MARKS:=[52,300,580,820,1180,1460,1650,1740,1990,2160,2460,2670,2950,3310,3570,3860,4020,4450,4870,5280,5610,5830,5920,6020,6290,6610,6950,7160,7440,7610,7830,8130,8460,8820,9240,9570,9830,10100,10600,10920,11290,11598,12470,12750,12942,13144,13350,13593,13863,14200,14533,14912,15228,15439,15660,15920,16200,16658,17000,17330,17660,18120,18536,18818,19230,19633,19980,20341,20531,20770,21064,21359,21740,22030,22352,22680,22928,23200,23580,24080,24420,25730,26010,26390,26730,27150,28122,28510,29008,29400,29930,30230,30540,30760,31010,31328,31540,31891,32201]
const MOMENTS:={
	"STOOL":[.57,1.43,1.94],"BYE":[.32,1.29,1.47,1.89,2.61,3.34],
	"ENTRY":[.32,.94,1.46,2.25],
	"STALL":[.19,.54,.82,1.24,1.84,2.50,2.67,2.716,2.73,2.75,2.82,3.13,3.57,3.95,4.42,4.89,5.24],
	"SEAT":[.21,.58,.98,1.39,2.27,2.91,3.14,3.41,3.62,3.83,4.59,5.04,5.34,5.72,5.92,7.54,9.38,10.95,12.72,14.19,15.92,16.62,17.11,17.5],
	"BATH":[.22,.72,1.12,2.6,3.47,4.21,4.43,4.98,5.42,6.04,6.61],
	"VANITY":[.32,1.34,1.81,2.11,2.49,2.8,3.31,3.96],
	"BOARD":[.35,1.09,1.48,1.51,2.1,2.51,2.94],
	"ARRIVE":[.73,1.47,1.52,2.3,2.64],
	"CHASE":[.23,.72,1.42,2.57,3.51,4.72,5.69,5.96,6.18,6.63,7.5,8.58,9.73,10.16,10.42,10.76,11.25,12.34,13.17,14.23,15.06,15.63,16.38,16.84,17.38,18.54,19.66,20.38,21.32,21.84]
}
var game:=Game.new()
var r:=game.run
var output:=OS.get_environment("TEST_OUT")
var args:=OS.get_cmdline_user_args()
var marks:={}
var frames:=0
var tab:FileAccess
var prefix:=""

func _initialize():call_deferred("test")

func snap(label:String):
	if marks.has(label):return
	marks[label]=true
	if args.has("--selected") and label not in [
		"start_read","wait_bar","wait_street","wait_clock","wait_receive","confirm_red","confirm_clock","wait_dinner","wait_panel",
		"title","x00052","x00580","BYE_0032","BYE_0189","hawk_0160","x03860","x04020","x05280","x05920",
		"x06610","x07440","x07610","bench_0047","bench_0119","x08460","x08820","x09240","x09570","x09830","gaze_0162",
		"ENTRY_0094","x12942","STALL_0184","STALL_0273","STALL_0395","x13144","x14200","standing","SEAT_0139","SEAT_0227","SEAT_0459","SEAT_0938","SEAT_1419","stare_0088",
		"x18120","vacant","BATH_0260","BATH_0421","BATH_0443","BATH_0661","x19633","VANITY_0134","VANITY_0331",
		"x21740","glass_0065","glass_0106","mirror_help","x22680","x23200","x23580","x24080",
		"x25730","x26010","x26730","x28510","x29930","x30760","x31891","CHASE_0618","CHASE_0858","CHASE_1125",
		"CHASE_1506","CHASE_1854","LIGHT_0250","LIGHT_1591","lost_room","lost_hands"]:return
	if args.has("--acting") and not (label.begins_with("hit_") or label.begins_with("SEAT") or label.begins_with("BATH") or label in ["x11290","ENTRY_0094","x15228","standing","x15660","x15920","x19230","x19633","x19980","x20341","VANITY_0032","x12942","x13144"]):return
	if args.has("--wardrobe") and not ("STALL" in label or "VANITY" in label or "BATH" in label or label in ["x05830","x05920","x06020"]):return
	prefix=label
	game.render_state()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	tab.store_line("%d\t%s\t%.4f\t%.4f\t%d\t%s\t%s\t%s\t%.3f"%[frames,label,r.x,r.alive_time,r.dress,Run.Action.keys()[r.action],Text.line(r),Text.guide(r),r.age])
	frames+=1
	if args.has("--jpg"):im.save_jpg(output+"/"+label+".jpg",.95)
	else:im.save_png(output+"/"+label+".png")
	if frames%25==0: print("Saved ",frames," ",label)

func press(down:bool):
	var e:=InputEventScreenTouch.new()
	e.index=0
	e.position=Vector2(390,387)
	e.pressed=down
	game._input(e)

func tick(down:bool):
	if down!=game.down:press(down)
	game._physics_process(DT)

func series(label:String,t:float,points:Array):
	for n in points:
		if t<n:break
		var key:="%s_%04d"%[label,roundi(n*100)]
		if not marks.has(key):await snap(key)

func test():
	if output=="": output=ProjectSettings.globalize_path("res://../outputs/gallery")
	DirAccess.make_dir_recursive_absolute(output)
	tab=FileAccess.open(output+"/frames.tsv",FileAccess.WRITE)
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	for k in 96: tick(false)
	await snap("title")
	press(true)
	await snap("down")
	press(false)
	var next:=0
	for step in 60*410:
		var hold:=Controls.hold(r,16.49)
		# Leave enough time to read each prompt in the screen-only dictionary.
		# Keep the normal cadence of the general-purpose gallery unchanged.
		if args.has("--selected"):
			var eye:=r.glances
			if r.action==Run.Action.STOOL and not r.thoughts.checked:
				hold=r.clock>=5.16
				if r.clock>=4.95:await snap("start_read")
			if r.action==Run.Action.DINNER and not r.thoughts.hidden:
				hold=r.thoughts.table_wait>=.6
				if r.thoughts.table_wait>=.44:await snap("wait_dinner")
			if r.action==Run.Action.FREE:
				if r.lobby.choice>=0 and not r.lobby.consent:
					hold=r.lobby.wait_time>=.57
					if r.lobby.wait_time>=.47:await snap("wait_panel")
				if eye.stop!="":
					hold=eye.waiting>=1.21
					if eye.waiting>1.09:await snap("wait_receive" if eye.stop=="mail" else "wait_"+eye.stop)
				elif ((not eye.unlatched and r.x>=eye.HANDLE)
						or (eye.dress_glance<0 and r.x>=eye.STREET_OPEN)
						or (eye.clock<0 and r.x>=eye.CLOCK_OPEN)
						or (eye.envelope>=0 and eye.opened<0)):
					hold=false
			if r.speech_time>=.33:
				if r.speech=="red":await snap("confirm_red")
				if r.speech=="eleven_clock":await snap("confirm_clock")
		if r.waiting() and r.age<2.45:hold=false
		if r.action==Run.Action.STALL: hold=r.age<4.29
		if r.action==Run.Action.BATH: hold=r.out_time<0. and r.bath_time<Run.Marks.BED_EMPTY+.47
		tick(hold)
		if next<MARKS.size() and r.x>=MARKS[next]:
			await snap("x%05d"%int(MARKS[next]))
			next+=1
		var name:String=Run.Action.keys()[r.action]
		if MOMENTS.has(name):await series(name,r.age,MOMENTS[name])
		if r.left_seat>=0 and r.left_seat<4:await series("stare",r.left_seat,[.42,.88,2.45,3.44])
		if r.mirror.contact>=0 and not r.mirror.passed:await series("glass",r.mirror.contact,[.12,.65])
		if r.waiting() and r.age>=2.35:await snap("standing" if r.x==Run.SEAT else "vacant")
		if r.hawk_age>=0 and r.hawk_age<3.6:await series("hawk",r.hawk_age,[.22,1.6,2.9])
		if r.beat("bench").t>=0 and not r.beat("bench").spent:await series("bench",r.beat("bench").t,[.01,.14,.29,.47,.61,.81,1.19,1.42,1.74,2.17])
		if r.beat("gaze").t>=0 and not r.beat("gaze").spent:await series("gaze",r.beat("gaze").t,[.13,.64,1.10,1.62,2.02,2.52])
		if r.mode==Run.Mode.LIGHT:
			await series("LIGHT",r.mode_time,[.04,.89,2.50,5.82,7.66,11.5,15.91])
			if r.mode_time>=Run.EPILOGUE+7:break
		if r.showing_loss() or r.mode==Run.Mode.LOST:
			printerr("Unexpected ",r.cause," after ",prefix," ",r.x)
			quit(1)
			return
	print("end=",Run.Mode.keys()[r.mode]," time=",r.alive_time)
	if r.mode!=Run.Mode.LIGHT: quit(1);return
	if not args.has("--wardrobe"):
		for sample in [["bench",7430],["gaze",9640],["late",Run.BASINS],["early",Run.BASINS],["row",15000],["room",18560],["glass",21590],["hands",31800]]:
			press(false)
			r.begin(float(sample[1]))
			# The selected pass may skip every frame before the retry screen.
			# Load the backdrop that the incident borrows from the live stage.
			game.render_state()
			var reason:String=sample[0]
			for frame in 2250:
				tick(Controls.hold(r,1.0,.23,reason))
				if r.showing_loss() and r.mode_time>.42:await snap("hit_"+reason)
				if r.mode==Run.Mode.LOST and r.mode_time>.56:
					await snap("lost_"+reason)
					press(true)
					press(false)
					for k in 32: tick(false)
					await snap("retry_"+reason)
					break
			if r.retries!=1:printerr("missing ",reason);quit(1);return
		# The screen-only Web run leaves the mirror alone on its first lap.
		press(false)
		r.begin(21590)
		for i in 1360:
			tick(r.mirror.stopped>2.6 or r.mirror.contact>=0)
			if r.mirror.stopped>2.4:await snap("mirror_help")
			if r.mirror.contact>=1.06:await snap("glass_0106");break
	tab.close()
	print("Gallery ",frames," frames")
	game.sound.shutdown()
	quit(0)
