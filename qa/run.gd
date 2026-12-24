extends SceneTree
const Run = preload("res://scripts/journey.gd")
const Inputs = preload("controls.gd")
var faults:=0

func check(value:bool,label:String):
	if not value:
		faults+=1
		printerr("FAIL ",label)

func replay(mirror:bool,delay:float,dt:float,verbose:bool):
	var r:=Run.new()
	r.begin()
	var count:=0
	var was:=false
	var stamps:=[]
	for i in int(300/dt):
		var down:=Inputs.hold(r,mirror,delay)
		if down and not was:
			count+=1
			stamps.append([r.moment,snappedf(r.alive_time,.1),roundi(r.x)])
		r.tick(dt,down)
		was=down
		if r.mode!=Run.Mode.WALK:break
	print("finish=",Run.Mode.keys()[r.mode]," cause=",r.cause," time=",snappedf(r.alive_time,.01)," presses=",count," x=",roundi(r.x)," dt=",dt," delay=",delay)
	if verbose: print(stamps)
	check(r.mode==(Run.Mode.MIRROR if mirror else Run.Mode.DAWN),"ending "+r.cause)
	check(r.alive_time>=180 and r.alive_time<=300,"duration")
	check(r.misses==1,"bench clear")

func _init():
	replay(false,.35,1.0/60,true)
	replay(true,.42,1.0/60,false)
	for dt in [1.0/30,1.0/60,1.0/120]:
		for delay in [.16,.47]:
			replay(false,delay,dt,false)
	for how in ["walk","spam","hold"]:
		var r:=Run.new()
		r.begin()
		for k in 60*290:
			r.tick(1.0/60,how=="hold" or (how=="spam" and k%12<6))
			if r.mode!=Run.Mode.WALK: break
		print(how," cause=",r.cause," x=",roundi(r.x))
		check(r.x<Run.CHOICE,"no trivial win")
	var chart:=Run.new()
	chart.begin()
	for b in chart.events:
		if b.kind=="demo": continue
		var r:=Run.new()
		var start:=0.0
		for save in Run.SAVES:
			if save<=b.start: start=save
		r.begin(start)
		for i in 60*25:
			var bad:bool=b.kind=="heavy" or b.kind=="lift" or b.kind=="guest"
			r.tick(1./60,bad and r.x>=b.target-4 if b.kind!="heavy" else r.x>=b.start+3)
			if r.mode==Run.Mode.LOST:break
		check(r.cause==b.kind and r.mode==Run.Mode.LOST,"die at "+b.kind)
		# Fresh checkpoint must leave enough runway and all triggers armed.
		var cp:=r.checkpoint
		check(cp==start,"save point for "+b.kind+" %d != %d" % [cp,start])
		r.retry()
		check(r.mode==Run.Mode.WALK and r.x==cp and r.cause=="","retry "+b.kind)
		for i in 60*25:
			r.tick(1./60,Inputs.hold(r))
			if r.x>b.target+150 or r.mode!=Run.Mode.WALK: break
		check(r.mode==Run.Mode.WALK and r.x>b.target+150,"resume "+b.kind)
	print("failures=",faults)
	quit(int(faults>0))
