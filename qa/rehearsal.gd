extends SceneTree
## Compare joint and costume continuity in 4-up stage rehearsals.
const Actor=preload("res://scripts/actor.gd")
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")
const T=preload("res://scripts/terrain.gd")
const RATE=60.0
var output:=OS.get_environment("TEST_OUT")
var company:Array[Actor]=[]
func _initialize(): call_deferred("start")
func start():
	if output=="": output=ProjectSettings.globalize_path("res://../outputs/rehearsal")
	DirAccess.make_dir_recursive_absolute(output)
	root.size=Vector2i(1280,720)
	var sheet:=ColorRect.new()
	sheet.color=Color("837974")
	sheet.size=Vector2(1280,720)
	root.add_child(sheet)
	for i in 4:
		var a:=Actor.new()
		company.append(a)
		a.position=Vector2(142+i*324,583)
		a.show_bones=OS.get_cmdline_user_args().has("--ik")
		root.add_child(a)
		var line:=ColorRect.new()
		line.size=Vector2(294,1.2)
		line.color=Color("ecd2c6")
		line.position=Vector2(146+i*324-144,583)
		root.add_child(line)
	for point in [[0,0.0],[5,330.0],[10,2600.0],[11,6270.0],[12,13990.0],[13,19500.0],[15,15500.0],[16,19065.0],[20,32247.0]]:
		var n:int=point[0]
		var r:=Run.new()
		r.begin(point[1])
		var dt:=1.0/RATE
		var previous:=false
		var frames=range(0,193,8)
		if n==15: frames=range(0,321,8)
		if n==16: frames=range(0,481,8)
		if n==20: frames=range(0,1281,6)
		var index:=0
		for k in frames[-1]+1:
			var held:=Controls.hold(r,2.47)
			if n>=10 and n<=13: held=k>68 and k<128
			r.tick(dt,held)
			if not frames.has(k):continue
			var a:=company[index%4]
			a.act(r)
			if index%4==3 or k==frames[-1]:
				await RenderingServer.frame_post_draw
				var screen:=root.get_texture().get_image()
				screen.get_region(Rect2i(0,153,1280,454)).save_png(output+"/p%02d_%04d.png"%[n,k])
			index+=1
	quit()
