extends SceneTree
const R=preload("res://scripts/journey.gd")
const Actor=preload("res://scripts/actor.gd")
const T=R.T
var failed:=false
var peak:=0.
var stretch:=0.
var cases:=0

func verify(ok:bool,message:String):
	if not ok and not failed:
		printerr("FAIL ",message)
		failed=true

func walk(rate:int,pause:float):
	var r:=R.new()
	var a:=Actor.new()
	r.begin(1490.)
	var cues:={}
	var steps:={}
	var clock:=-1.
	var hold:=-1
	var marked:=false
	var last:=0.
	var planted:=0
	var lines:=[]
	for tick in rate*20:
		if pause>0 and r.x>=pause and not marked:
			hold=rate
			marked=true
		var door:=r.x>=R.Glances.HANDLE+47 and not r.glances.unlatched
		var down:=door or hold>0 or (pause==0 and r.action==R.Action.BAR_EXIT)
		hold-=1
		var old:=r.x
		r.tick(1./rate,down)
		if hold==0 and pause>0:verify(r.motion.look>.94 and old==r.x,"hold at "+str(pause))
		if r.action==R.Action.BAR_EXIT:
			var open:=r.bar_open()
			verify(open>=last if r.in_bar() else open<=last,"hinge reversed")
			last=open
			if r.in_bar():clock=r.clock
			elif clock>0:
				verify(r.entry_dim()>.96,"reverse view exposed")
				clock=-1
		for cue in r.cue_queue:cues[cue[0]]=cues.get(cue[0],0)+1
		if r.speech!="" and r.speech not in lines:lines.append(r.speech)
		if r.x>=T.LANDING and r.action==R.Action.FREE and r.x<=2670:
			a.act(r)
			var base:=Vector2(r.x,T.FLOOR+a.gait.floor_world)
			for leg in a.gait.legs:
				if not leg.planted:continue
				var sole:Vector2=base+leg.contact*T.SIZE
				var level:=floori(clampf((sole.x-T.FIRST)/T.HALF,0,T.STEPS))
				var error:=absf(sole.y-(T.FLOOR-(T.STEPS-level)*T.RISE))
				peak=maxf(peak,error)
				verify(error<.01,"contact x=%f %f"%[r.x,error])
				if sole.x>=T.FIRST and sole.x<T.BOTTOM:steps[level]=true
				planted+=1
			if a.acting.rail>.0:
				stretch=maxf(stretch,a.far.elbow.distance_to(a.swing_tip)/106.)
		if r.hawk_age>=0:break
	verify(cues.get("close")==1 and cues.get("bell")==1 and cues.get("latch")==1,"one door")
	verify(steps.size()==8 and planted>0,"eight treads")
	verify(lines==["waste","wrong","short","hello"],"missed cue "+str(lines))
	if pause>2900:print(rate," Hz, seconds to call ",r.clock," | ",cues)
	a.free()
	cases+=1

func _init():
	for rate in [30,60,120]:
		walk(rate,3000)
		walk(rate,0)
		for i in 8:walk(rate,T.FIRST+T.HALF*(i+.43))
	verify(stretch<1.09,"reach exceeds sleeve length")
	print(cases," walks, max contact error ",peak," px, forearm stretch ",stretch)
	quit(int(failed))
