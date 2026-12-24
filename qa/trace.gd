extends SceneTree
## Emit a list of input edges. 6 fixed physics ticks correspond to one of
## the Web test's render frames. Playwright replays only these input edges.
const Run=preload("res://scripts/journey.gd")
const Controls=preload("controls.gd")

func _init():
	var args:=OS.get_cmdline_user_args()
	var mirror:=args.has("--mirror")
	var rate:=10
	if args.has("--fps"): rate=int(args[args.find("--fps")+1])
	assert(60%rate==0 and rate>=10)
	var r:=Run.new()
	r.begin()
	var start:=rate*2
	var now:=0
	var down:=false
	var previous:=-1
	var edges:=[[rate,true,"title"],[start,false,"start"]]
	var frames:={}
	var seen:=[]
	for n in 320*rate:
		now=start+n
		down=Controls.hold(r,mirror,.334)
		if int(down)!=previous and n>0:
			edges.append([now,down,r.moment])
		previous=int(down)
		for i in int(60/rate): r.tick(1./60,down)
		if r.mode!=Run.Mode.WALK:
			if r.mode!=Run.Mode.MIRROR and r.mode!=Run.Mode.DAWN:
				printerr("planner failed ",r.cause)
				quit(1)
				return
			break
		for mark in [520,2850,4760,7450,9100,11835,13555,15555,18400,19710,22950,26000,28100,29000]:
			if r.x>=mark and not seen.has(mark):
				frames[str(now)]="x%05d"%mark
				seen.append(mark)
	frames[str(now+rate*5)]=Run.Mode.keys()[r.mode]
	print(JSON.stringify({"fps":rate,"input":edges,"samples":frames,"last":now+rate*5}))
	quit()
