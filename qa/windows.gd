extends SceneTree
## Test boundaries that a nominal successful trace would miss.
const Run=preload("res://scripts/journey.gd")
const DT:=1./60
var failures:=0
var tests:=0

func check(ok:bool,label:String):
	tests+=1
	if not ok:
		printerr("FAIL ",label)
		failures+=1

func timed(kind:String,offset:float,hold:float)->bool:
	var r:=Run.new()
	r.begin()
	var where:float=r.beat(kind).start-120.0
	r.begin(where)
	var b:=r.beat(kind)
	var pressed_at:=-1
	for f in 900:
		if b.t>=offset and pressed_at<0: pressed_at=f
		r.tick(DT,pressed_at>=0 and (f-pressed_at)*DT<hold)
		if r.mode!=Run.Mode.WALK: return false
		if r.x>b.target+206.0: return true
	return false

func beam(distance:float,release:float)->bool:
	var r:=Run.new()
	r.begin(14775)
	var b:=r.beat("beam")
	for f in 960:
		r.tick(DT,r.x>=Run.PROJECTOR+distance and b.t<=release)
		if r.mode!=Run.Mode.WALK: return false
		if r.x>b.target+216.0: return true
	return false

func _init():
	for name in ["fitting","locker","bench","swing","wc","fingers","gaze","double","gate"]:
		var success:=[]
		for n in 43:
			if timed(name,n/30.0,1.95):
				success.append(n)
		if not success.is_empty():
			print(name," warning reaction tested from ",snappedf(success.front()/30.0,.01),"s to ",snappedf(success.back()/30.0,.01),"s in steps of 1/30 s")
		check(success.size()>=15 and 10 in success and 14 in success,"window: "+name)
		check(not timed(name,0.0,.05),"very short tap: "+name)
	for item in [[-160.0,false],[-86.0,false],[-74.0,true],[-32.0,true],[0.0,true],[21.0,true],[64.0,false],[127.0,false]]:
		var ok:=beam(item[0],3.98)
		print("projector requested stop ",item[0]," px, clear=",ok)
		check(ok==item[1],"projector at %s"%item[0])
	check(not beam(-41.,2.93),"release under beam")
	check(beam(-41.,3.61),"release after beam")
	check(not timed("gaze",.08,.30),"a glimpse is not a stare")
	check(timed("gaze",.52,1.02),"a stare is enough")
	check(not timed("double",.35,.33),"a brief glance cannot drive the pursuer away")
	check(not timed("double",1.15,1.6),"a delayed stare is caught by the locker")
	check(timed("double",.35,1.55),"a stare through the close cue")
	for item in [[0.,false],[.2,false],[.42,false],[.9,true]]:
		var r:=Run.new()
		r.begin(Run.CHOICE)
		for i in 600:
			r.tick(DT,i*DT<item[0])
			if r.mode!=Run.Mode.WALK:break
		check(r.mode==(Run.Mode.MIRROR if item[1] else Run.Mode.DAWN),"invitation "+str(item))
	print("timing checks=",tests," failures=",failures)
	quit(int(failures>0))
