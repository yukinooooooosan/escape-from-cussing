extends SceneTree
## Boundaries are sampled on the same 60 Hz clock as the release. Do not
## round times from guide text in lieu of checking the adjacent frames.
const Run=preload("res://scripts/journey.gd")
const Text=preload("res://scripts/dialogue.gd")
const A=Run.Action
const DT:=1./60
var failures:=0
var tests:=0

func check(ok:bool,label:String):
	tests+=1
	if not ok:
		if failures<16:printerr("FAIL ",label)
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
		if r.mode!=Run.Mode.WALK:return false
		if r.x>b.target+206.0:return b.resolved
	return false

func bath():
	for cycle in [0,1,5]:
		for tick in [1,156,260,261,262,430,431,432,467]:
			var r:=Run.new()
			r.begin(Run.BATH)
			for i in tick+cycle*468:r.tick(DT,true)
			var ok:bool=tick>=261 and tick<=430
			check(r.bed_empty()==ok and r.absent()==ok,"bed %d,%d before release"%[cycle,tick])
			r.tick(DT,false)
			check(r.mode==(Run.Mode.WALK if ok else Run.Mode.HIT),"bath %d,%d"%[cycle,tick])
			check(Text.line(r)=="" and Text.guide(r)=="","bath caption cleared")
			if ok:
				for i in 235:r.tick(DT,false)
				check(r.mode==Run.Mode.WALK and r.action==A.FREE and r.x>Run.BATH and not r.bed_empty(),"safe despite reappearance")
			else:check(r.cause=="room","correct room hint")
	var r:=Run.new()
	r.begin(Run.BATH)
	for k in 60*148:r.tick(DT,true)
	check(r.mode==Run.Mode.WALK and r.action==A.BATH and r.x==Run.BATH,"no shower timeout")
	while not r.absent():r.tick(DT,true)
	r.tick(DT,false)
	check(r.mode==Run.Mode.WALK and r.out_time==0,"late release accepted")

func stall():
	for start in [Run.STALL_OPEN-1,Run.STALL_OPEN,Run.STALL-113,Run.STALL_END]:
		for frames in [1,80,163,164,230,231,232,480]:
			var r:=Run.new()
			r.begin(start)
			for k in frames:r.tick(DT,true)
			if start<Run.STALL_OPEN:
				check(r.action==A.FREE and r.x==start,"too far from stall")
				continue
			var switched:bool=frames>=164
			check(r.handoff==switched and (r.dress==Run.WEAR_OFFICE)==switched,"stall shoes")
			var ok:bool=frames>=231
			r.tick(DT,false)
			check(r.mode==(Run.Mode.WALK if ok else Run.Mode.HIT),"stall %d"%frames)
			check(Text.line(r)=="" and Text.guide(r)=="","stall speech cleared")
			if ok:
				for i in 110:r.tick(DT,false)
				check(r.dress==Run.WEAR_OFFICE and r.handoff and r.x>Run.STALL_END,"leave in office clothes")
			else:check(r.cause=="early","correct early hint")
	var r:=Run.new()
	r.begin(Run.STALL_OPEN-100)
	for i in 220:r.tick(DT,false)
	check(r.cause=="late" and r.mode==Run.Mode.LOST,"walked past stall")
	r.retry()
	check(not r.handoff and r.dress==Run.WEAR_SAILOR and r.speech=="","retry before change")

func cinema():
	for frames in [1,5,17,45,105,225,360,635,1055,1056,1057]:
		var r:=Run.new()
		r.begin(Run.SEAT)
		for k in frames:r.tick(DT,true)
		var holds:bool=frames<1056
		check((r.mode==Run.Mode.WALK)==holds,"cinema timer %d"%frames)
		if frames<220:check(r.speech=="","early screening")
		r.tick(DT,false)
		check(Text.line(r)=="" and Text.guide(r)=="","left no dialogue")
		for k in 130:r.tick(DT,false)
		if holds:
			check(r.mode==Run.Mode.WALK and r.action==A.FREE and r.x>Run.SEAT and r.seat_weight()==0,"stand up")
			check(absf(r.projection_time()-frames*DT)<.0001,"seated audience remains")
		else:check(r.mode==Run.Mode.LOST and r.cause=="row","unable to leave")
	var r:=Run.new()
	r.begin(Run.SEAT-92)
	for j in 90:r.tick(DT,j%2==0)
	check(r.mode==Run.Mode.WALK and r.age>=0,"taps don't skip or trap the user")

func final_run():
	for tick in [0,1,17,41,42,43,44,101,303,478,863,904,905,906,929,1050,-1]:
		var r:=Run.new()
		r.begin(Run.CHASE-1)
		r.tick(DT,false)
		check(r.action==A.CHASE,"reached chase")
		for k in 1500:
			r.tick(DT,k==tick)
			if r.mode!=Run.Mode.WALK:break
		var danger:bool=tick>=43 and tick<905
		check(r.mode==(Run.Mode.HIT if danger else Run.Mode.LIGHT),"turn at chase frame %d"%tick)
		if danger:check(r.cause=="hands","correct final hint")
		else:check(r.shoe_count==0 and r.no_hairpiece,"both shoes and wig")
	var r:=Run.new()
	r.begin(Run.CHASE-1)
	r.tick(DT,false)
	for k in 1420:r.tick(DT,true)
	check(r.mode==Run.Mode.LIGHT and not r.chased,"held through the onset")
	r.begin(Run.DARK+85)
	var p:=r.x
	for k in 192:r.tick(DT,true)
	check(r.x==p and r.action==A.FREE and r.mode==Run.Mode.WALK and r.motion.sight>.99,"ordinary turn in darkness")

func _init():
	for name in ["bench","gaze"]:
		var success:=[]
		for n in 110:
			if timed(name,n/30.0,1.95):success.append(n)
		if not success.is_empty():print(name," sampled success ",success.front(),"..",success.back()," in steps of 1/30 s")
		check(success.size()>=15 and 10 in success and 14 in success,"window "+name)
		check(not timed(name,0.0,.05),"very short tap "+name)
	check(not timed("gaze",.08,.30),"a glimpse is not a stare")
	check(timed("gaze",.52,1.02),"a stare is enough")
	bath()
	stall()
	cinema()
	final_run()
	print("timing checks=",tests," failures=",failures)
	quit(int(failures>0))
