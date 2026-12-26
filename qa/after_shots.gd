extends "gallery.gd"
## Reach each failure by playing from its checkpoint. No direct camera or
## outcome overrides. --clip records 30 fps and --only selects one incident.
const CASES:={"cab":Run.ABOARD,"bench":7300.,"gaze":8610.,"late":Run.BASINS,"early":Run.BASINS,"row":15000.,
	"room":18560.,"glass":21590.,"hands":31660.,"short":31660.,"wake":31660.}
var video:=false
var frame:=0
var output_frame:=0
var result:=0

func photo(label:String):
	game.render_state()
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_jpg(output+"/"+label+".jpg",.95)!=OK:result=1
	else:output_frame+=1

func test():
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	video=args.has("--clip")
	var titles:=args.has("--titles")
	var again:=args.has("--repeat")
	DirAccess.make_dir_recursive_absolute(output)
	for id:String in CASES:
		if args.has("--only") and id!=args[args.find("--only")+1]:continue
		r.begin(CASES[id])
		r.loss.seen.clear()
		if again and id!="wake":
			r.loss.seen["bob" if id=="hands" else id]=true
		frame=-1
		var chase:=id in ["short","hands","wake"]
		var entered:=false
		var end:=false
		for step in 4500:
			var active:=Controls.hold(r,8.8,.35,id)
			if id=="cab" and r.terminal.offered() and r.terminal.d<4970.:active=false
			if id=="short":active=r.action==Run.Action.CHASE and r.age>=11.56 and r.mode==Run.Mode.WALK
			if not video and not titles and id=="gaze" and r.x>9080. and r.x<9081.4 and r.mode==Run.Mode.WALK:await photo("walk")
			var was:float=r.terminal.d
			r.tick(DT,active)
			if id=="cab" and not video and not titles:
				for mark in [4220,4500,4700,4840,4940,5000]:
					if was<mark and r.terminal.d>=mark:await photo("rank%d"%mark)
			if r.mode==Run.Mode.DREAM:
				if id!="wake":break
				if r.mode_time>1.62:
					if not video:await photo("wake_bar")
					end=true
					break
			if r.showing_loss() and not entered:
				print(id," ",r.cause," ",r.loss.shot_key," ",r.x," first frame=",output_frame)
				entered=true
				# The title-only pass jumps over the entire walk and cut.
				# Load the current stage before a loss borrows its textures.
				if titles:game.render_state()
				if r.loss.shot_key!=("bob" if id=="hands" else id):break
			if not entered:continue
			frame+=1
			if video and frame%2==0:
				await photo("%05d"%output_frame)
			if titles and not r.loss.wake:
				var beat:=r.loss.time-r.loss.ink
				for mark in [0.85,1.16,1.45]:
					if beat>=mark and beat-DT<mark:await photo(id+"_title_%03d"%roundi(mark*100.))
			elif not video and not titles:
				var marks:=[5,43,106,137,154,180,211,247,288] if not chase else [1,57,117,162,191,217,358,430,473,563]
				if id=="cab":marks=[1,11,20,29,36,41,45,51,58,64,89,123,153,189,210,237,263,285,302,318,354,375,400,449,465]
				if frame in marks:await photo(id+"_%03d"%frame)
			if r.mode==Run.Mode.LOST and r.mode_time>(3.72 if again else .81):
				if not video:await photo(id+"_retry")
				end=true
				break
		if not end:
			printerr("failed to reach ",id,": ",r.x," ",r.cause)
			result=1
	print("captured ",output_frame," frames")
	quit(result)
