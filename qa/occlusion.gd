extends SceneTree
## Inspect the actual rendered pixels, not a bounding-box approximation. The
## negative controls must show the shoes clearly before and after the walk-by.
const Game=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
const DT=1.0/60.0
var game:=Game.new()
var r:=game.run
var out:=OS.get_environment("TEST_OUT")
var bad:=0
var notes:FileAccess

func _initialize():call_deferred("check")

func pixels(label:String,box:Rect2i,concealed:bool):
	game.render_state()
	game.stage.actor.visible=true
	await RenderingServer.frame_post_draw
	var original:=root.get_texture().get_image().get_region(box)
	original.save_png(out+"/"+label+".png")
	game.stage.actor.visible=false
	await RenderingServer.frame_post_draw
	var empty:=root.get_texture().get_image().get_region(box)
	game.stage.actor.visible=true
	var count:=0
	var region:=Rect2i()
	var a:=original.get_data()
	var b:=empty.get_data()
	if a!=b:
		var stride:=a.size()/int(box.get_area())
		for i in range(0,a.size(),stride):
			if a[i]==b[i] and a[i+1]==b[i+1] and a[i+2]==b[i+2]:continue
			var index:=i/stride
			var point:=Vector2i(index%box.size.x,index/box.size.x)
			region=region.expand(point) if count>0 else Rect2i(point,Vector2i.ONE)
			count+=1
	var ok:bool=count==0 if concealed else count>180
	if not ok:bad+=1
	var message:="%s\t%.5f\t%d\t%d\t%s\t%s"%[label,r.age,r.dress,count,region,"pass" if ok else "FAIL"]
	print(message)
	notes.store_line(message)

func check():
	if out=="":out=ProjectSettings.globalize_path("res://../outputs/cover")
	DirAccess.make_dir_recursive_absolute(out)
	notes=FileAccess.open(out+"/cover.tsv",FileAccess.WRITE)
	notes.store_line("frame\tage\tdress\tvisible_pixels\tlocal_bounds\tresult")
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.sound.muted=true
	for entry in [Run.STALL_OPEN,Run.STALL-61,Run.STALL_END]:
		r.begin(entry)
		for n in range(1,243):
			r.tick(DT,true)
			if n in [106,160,164,165,168,234]:
				await pixels("stall%d_%03d"%[int(entry),n],Rect2i(630,531,220,83),n in [160,164,165,168])
			if n==164 and r.dress!=Run.WEAR_SAILOR:bad+=1
			if n==165 and r.dress!=Run.WEAR_OFFICE:bad+=1
	r.begin(Run.TREE-431)
	for n in 330:
		var before:=r.x
		r.tick(DT,false)
		if absf(r.x-Run.TREE)<5 or (before<Run.TREE-350 and r.x>=Run.TREE-350) or (before<Run.TREE+350 and r.x>=Run.TREE+350):
			await pixels("tree%05d"%int(r.x),Rect2i(306,146,396,512),absf(r.x-Run.TREE)<5)
	r.begin(Run.VANITY-128)
	for n in 295:
		r.tick(DT,false)
		if r.action==Run.Action.VANITY and roundi(r.age*60) in [87,126,127,183]:
			await pixels("salon%03d"%roundi(r.age*60),Rect2i(306,146,396,512),r.age>2 and r.age<2.15)
	notes.close()
	game.sound.shutdown()
	print("Occlusion failures ",bad)
	quit(0 if bad==0 else 1)
