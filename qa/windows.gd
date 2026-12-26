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
		for tick in [1,156,388,389,390,558,559,560,595]:
			var r:=Run.new()
			r.begin(Run.BATH)
			for i in tick+cycle*596:r.tick(DT,true)
			var phase:=fposmod((tick+cycle*596)*DT,9.93)
			var ok:bool=phase>=6.48 and phase<9.31
			check(r.bed_empty()==ok and r.absent()==ok,"bed %d,%d before release"%[cycle,tick])
			r.tick(DT,false)
			check(r.mode==(Run.Mode.WALK if ok else Run.Mode.HIT),"bath %d,%d"%[cycle,tick])
			check(Text.line(r)=="" and Text.guide(r)=="","bath caption cleared")
			if ok:
				for i in 235:r.tick(DT,false)
				check(r.mode==Run.Mode.WALK and r.action==A.FREE and r.x>Run.BATH and r.bed_empty(),"no second guest in the exit path")
			else:check(r.cause=="room","correct room hint")
	var r:=Run.new()
	r.begin(Run.BATH)
	for k in 60*148:r.tick(DT,true)
	check(r.mode==Run.Mode.WALK and r.action==A.BATH and r.x==Run.BATH,"no shower timeout")
	while not r.absent():r.tick(DT,true)
	r.tick(DT,false)
	check(r.mode==Run.Mode.WALK and r.out_time==0,"late release accepted")

func park_entrance():
	for hold in [false,true]:
		var r:=Run.new()
		r.begin(Run.ENTRY_X-1)
		r.tick(DT,false)
		check(r.entering_park_wc(),"automatic entrance")
		var steps:=0
		var cut:=false
		for i in 160:
			var outside:=r.entering_park_wc()
			r.tick(DT,hold)
			for cue in r.cue_queue:
				if cue[0]=="loafer":steps+=1
			if outside and not r.entering_park_wc():
				cut=true
				check(r.entry_dim()==1 and r.x==Run.BASINS,"cut under dark tube")
			if r.action==A.FREE:break
		check(steps==4 and cut and r.require_up==hold,"single passage, no carried press")
		var heard:=false
		for i in 240:
			r.tick(DT,false)
			for cue in r.cue_queue:
				if cue[0]=="heavy":heard=true
			if r.x>=Run.STALL_OPEN:break
		check(heard and r.checkpoint==Run.BASINS,"visitor audible after entrance")
		r.tick(DT,true)
		check(r.action==A.STALL and not r.handoff,"first valid press enters stall")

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
			check(r.speech=="" and Text.guide(r)=="","quiet release")
			if ok:
				for i in 110:r.tick(DT,false)
				check(r.dress==Run.WEAR_OFFICE and r.handoff and r.x>Run.STALL_END,"leave in office clothes")
			else:check(r.cause=="early","correct early hint")
	var r:=Run.new()
	r.begin(Run.STALL_OPEN-100)
	for i in 490:r.tick(DT,false)
	check(r.cause=="late" and r.mode==Run.Mode.LOST,"walked past stall")
	r.retry()
	check(not r.handoff and r.dress==Run.WEAR_SAILOR and r.speech=="","retry before change")

func cinema():
	for frames in [1,5,17,45,73,76,105,225,360,635,809,810,811,996,1055,1056,1057]:
		var r:=Run.new()
		r.begin(Run.SEAT)
		for k in frames:r.tick(DT,true)
		var holds:bool=frames<1056
		check((r.mode==Run.Mode.WALK)==holds,"cinema timer %d"%frames)
		check(r.audience_stare()==0,"no stare while seated or on capture")
		if frames<122:
			check(r.speech=="" and Text.guide(r)=="指を離して席を立つ","seat cue then silence before the film")
		r.tick(DT,false)
		check(not r.memory.has_key and r.left_seat<0,"no reward on a tentative lift")
		for k in 30:r.tick(DT,false)
		check(Text.line(r)=="" and Text.guide(r)=="","left no dialogue")
		check(r.memory.has_key==(frames>=810 and holds),"film key frame %d"%frames)
		for k in 130:r.tick(DT,false)
		if holds:
			check(r.mode==Run.Mode.WALK and r.action==A.FREE and r.x>Run.SEAT and r.seat_weight()==0,"stand up")
			check(r.audience_stare()==1,"even a short visit draws every gaze")
			for j in 75:r.tick(DT,true)
			check(r.audience_stare()==1 and r.motion.sight>.95,"looking back cannot break the stare")
			check(absf(r.memory.watched-frames*DT)<.0001,"memory of the release frame")
		else:
			for i in 310:r.tick(DT,false)
			check(r.mode==Run.Mode.LOST and r.cause=="row","unable to leave")
			r.retry()
			check(r.left_seat<0 and r.audience_stare()==0,"no eyes carried into retry")
			check(not r.memory.has_key,"darkness yields no key")
		if holds:
			var awarded:=r.memory.has_key
			for save in [17600,18560,21590,31660]:
				r.checkpoint=save
				r.retry()
				check(r.memory.has_key==awarded,"key at %d"%save)
			r.title()
			check(not r.memory.has_key,"another night starts without a key")
	var r:=Run.new()
	r.begin(Run.SEAT-92)
	for j in 90:r.tick(DT,j%2==0)
	check(r.mode==Run.Mode.WALK and r.age>=0,"taps don't skip or trap the user")

func reseat():
	for hz:int in [30,60,120]:
		var dt:=1./hz
		var half:=roundi(hz*.5)
		for gap in [1,half-1,half,half+1]:
			var r:=Run.new()
			r.begin(Run.SEAT)
			for i in 4*hz:r.tick(dt,true)
			for i in gap:r.tick(dt,false)
			check((r.left_seat<0)==(gap<=half),"grace at %d Hz for %d frames"%[hz,gap])
			if gap<=half:
				check(r.audience_stare()==0 and r.memory.watched==0 and r.out_time<0,"reversible lift")
				if gap==half:check(r.half_rise()>.99,"fully braced")
			for i in hz:r.tick(dt,true)
			if gap>half:
				check(r.left_seat>0 and r.audience_stare()==1,"too late to undo exit")
			else:
				check(r.half_rise()==0 and r.seat_weight()==1 and r.left_seat<0,"settle")
				check(absf(r.projection_time()-5.-gap*dt)<.0001,"no rewind")
	# Repeated interruptions must not save an earlier reading or win a key.
	var r:=Run.new()
	r.begin(Run.SEAT)
	for i in 930:
		r.tick(DT,not ((i>=420 and i<447) or (i>=852 and i<882)))
	check(not r.memory.has_key and r.memory.watched==0 and r.seat_weight()==1,"key stays on the screen")
	var catches:=0
	for i in 170:
		r.tick(DT,false)
		for cue in r.cue_queue:
			if cue[0]=="key":catches+=1
	check(catches==1 and r.memory.has_key and absf(r.memory.watched-15.5)<.00001,"last release wins once")
	r.begin(Run.SEAT)
	for i in 1060:r.tick(DT,i<1050)
	r.tick(DT,true)
	check(r.cause=="row" and not r.memory.has_key,"re-press after the blackout")
	for i in 120:r.tick(DT,false)
	r.retry()
	check(r.half_rise()==0 and r.seat_gap==0 and r.seat_release<0,"clear pending exit on retry")

func mirrors():
	var r:=Run.new()
	r.begin(Run.VANITY-1)
	for tick in 280:
		r.tick(DT,false)
		if tick==126:check(r.dress==Run.WEAR_ROBE and r.mirror_black()==1,"robe concealed")
		if tick==127:check(r.dress==Run.WEAR_PRIVATE and r.mirror_black()==1,"blouse concealed")
	check(r.x>Run.VANITY and r.dress==Run.WEAR_PRIVATE and not r.saw_face,"salon is safe")
	for start in [20659,20661,21250,21589,21591]:
		r.begin(start)
		for tick in 5:r.tick(DT,true)
		check(not r.saw_face,"a glance leaves the mirror empty")
		for tick in 60:r.tick(DT,true)
		check(r.saw_face==(start>20660 and start<21590),"salon look %d"%start)
		check((r.recording>0)==r.saw_face,"recording only when seen")
		for tick in 64:r.tick(DT,false)
		check(r.dress==Run.WEAR_PRIVATE and r.x>start and r.mode==Run.Mode.WALK,"rejoin from mirror")
	# A reflection finishes its own gesture during a stationary hold.
	for watch in [13.2,13.3,15.]:
		r.begin(21869)
		r.memory.watched=watch
		for tick in 117:r.tick(DT,tick>=12)
		check((r.mirror.greeting>1.8)==(watch>=13.3) and r.x<21920.,"early wave")
	for saw in [false,true]:
		r.begin(Run.ABOARD)
		r.gaze_side=saw
		var heard_steps:=false
		for tick in 122:
			r.tick(DT,tick>=11)
			for cue in r.cue_queue:
				if cue[0] in ["heel","loafer","heel_tail"]:heard_steps=true
		check(not heard_steps and r.motion.walk==0. and r.motion.sight>.9,"look into window without walking")
		check(r.x>Run.ABOARD+350 and r.gaze_side==saw,"train keeps moving through a hold")
		for tick in 1300:r.tick(DT,true)
		check(r.action==A.TERMINUS and r.x==Run.HOME and r.require_up,"train arrives with finger held")
		for tick in 40:r.tick(DT,false)
		check(r.terminal.d>70 and not r.require_up,"walk after arrival")
	for taps in [0,1,120]:
		r.begin(Run.ABOARD)
		for frame in 60:r.tick(DT,false)
		check(Text.guide(r)=="タップで窓を見る","invitation to look")
		for frame in 140:r.tick(DT,frame<taps)
		check((r.glance_age>2.)==(taps>0) and (r.attention>.9)==(taps>1),"latch short tap, accumulate hold")
		check((Text.guide(r)=="")== (taps>0),"prompt disappears after the first tap")
		for frame in 320:r.tick(DT,false)
		check((r.action==A.RIDE)==(taps>0),"silent beat only after a glance")
		for frame in 904:r.tick(DT,false)
		check(r.terminal.d>0. and not r.on_train(),"arrives at terminus")
	# Missing the glass costs one pass, never a life. The fallback waits
	# indefinitely, including after an incomplete turn.
	r.begin(21590)
	for tick in 962:r.tick(DT,false)
	check(r.mirror.laps==1 and r.mirror.waiting() and r.x==Run.Mirror.WAIT,"second chance at glass")
	check(not Text.guide(r).is_empty(),"hint after waiting")
	for tick in 64:r.tick(DT,tick<14)
	check(r.mirror.contact<0 and r.mirror.waiting(),"short glance")
	for tick in 95:r.tick(DT,true)
	check(r.mirror.contact>0 and r.mirror.door()>.9,"station visible")
	for tick in 250:r.tick(DT,false)
	check(r.x>22700 and r.mirror.passed and r.mode==Run.Mode.WALK,"left mirror")
	r.begin(21590)
	r.memory.watched=14
	r.saw_face=true
	for tick in 960:r.tick(DT,r.x>=22235)
	check(r.mode==Run.Mode.LOST and r.cause=="glass","held too long")
	r.retry()
	check(r.x==21590 and r.saw_face and r.memory.watched==14 and r.mirror.contact<0,"retry retains earlier choices")
	for tick in 620:r.tick(DT,r.x>22235 and not r.mirror.passed and r.mirror.contact<.31)
	check(r.x>22700 and r.mirror.laps==0 and r.mirror.passed,"first-pass exit")
	r.begin()
	check(not r.saw_face and r.memory.watched==0 and r.mirror.laps==0 and r.mirror.greeting<0 and not r.on_train() and not r.gaze_side,"new game clears memory")
	for start in [22485,22890,23070,23410,24420]:
		r.begin(start)
		for tick in 67:r.tick(DT,true)
		check(r.gaze_side==(start in [23070,23410]),"only when behind her and still visible %d"%start)
	r.begin(23410)
	for tick in 88:r.tick(DT,false)
	for tick in 80:r.tick(DT,true)
	check(not r.gaze_side,"cannot meet the man after his train passes")
	r.begin(Run.BATH)
	for tick in 66:
		r.tick(DT,true)
		if tick in [16,19,24,29,41,51,52,53,55]:
			if tick<=29:check(r.shower_open()>.91,"door opens before threshold")
			if tick>=51:check(r.shower_open()==0 and r.behind_glass(),"shower change hidden")

func assistance():
	for mark in [Run.SEAT,Run.BATH]:
		var r:=Run.new()
		r.begin(mark-3 if mark==Run.SEAT else mark-180)
		# The bath line starts in the corridor. Do not restart it at the tap.
		for i in 140:
			r.tick(DT,false)
			if r.waiting():break
		check(r.waiting() and r.speech==("" if mark==Run.SEAT else "water"),"arrival cue")
		for i in 73:r.tick(DT,false)
		check(Text.guide(r)=="" and r.speech=="","no repeated arrival cue")
		for i in 64:r.tick(DT,false)
		check(Text.line(r)=="" and Text.guide(r)!="","instructions after waiting")
	var r:=Run.new()
	r.begin(7310)
	for i in 395:r.tick(DT,false)
	r.retry()
	for i in 92:r.tick(DT,false)
	check(r.lessons.has("bench") and not r.lessons.has("gaze"),"only the failed encounter explains itself")
	r.begin()
	check(r.lessons.is_empty(),"clear hints with new run")

func footsteps():
	for watch in [0,84,264]:
		var r:=Run.new()
		r.begin(30190)
		var clicks:=0
		var took:=-1
		for tick in 1400:
			r.tick(DT,tick>=84 and tick<84+watch)
			for cue in r.cue_queue:
				if cue[0]=="heel2":clicks+=1
			if r.no_bag and took<0:took=tick-84
			if r.action==A.CHASE:break
		check(clicks>2 and r.mode==Run.Mode.WALK and r.action==A.CHASE,"audible echo and clear path")
		check(not r.no_bag and r.memory.stolen==r.no_bag,"bag stays on her shoulder")
		check(took<0,"no visible pursuer")
		for tick in 160:r.tick(DT,tick>55)
		check(r.cause=="hands","last turn")
		r.retry()
		check(r.x==31660 and not r.no_bag,"last checkpoint keeps bag choice")
		r.begin()
		check(not r.no_bag and not r.memory.stolen and not r.echo.present(),"no leakage into next run")

func final_run():
	for tick in [0,1,17,41,42,43,44,101,303,478,863,882,883,884,885,904,905,906,929,1050,-1]:
		var r:=Run.new()
		r.begin(Run.CHASE-1)
		r.tick(DT,false)
		check(r.action==A.CHASE,"reached chase")
		for k in 1800:
			r.tick(DT,tick>=0 and k>=tick and k<tick+44)
			if r.mode!=Run.Mode.WALK and not r.loss.wake:break
		var danger:bool=tick>=43 and tick<884
		check(r.mode==(Run.Mode.HANDS_CUTIN if danger else Run.Mode.DREAM),"turn at chase frame %d"%tick)
		if danger:check(r.cause=="hands","correct final hint")
		else:check(r.shoe_count==2 and not r.no_hairpiece and r.x==0,"items restored after waking")
	for stamp in [92,187,337,411,502,608,825]:
		for duration in [1,7,15,20]:
			var a:=Run.new()
			a.begin(Run.CHASE-1)
			a.tick(DT,false)
			for k in 1800:
				a.tick(DT,k>=stamp and k<stamp+duration)
				if a.mode!=Run.Mode.WALK and not a.loss.wake:break
			check(a.mode==Run.Mode.DREAM and a.fallen_shoes.is_empty() and not a.no_hairpiece and not a.no_bag,"take back a partial turn %d for %d"%[stamp,duration])
	var r:=Run.new()
	r.begin(Run.CHASE-1)
	r.tick(DT,false)
	for k in 1787:r.tick(DT,true)
	check(r.mode==Run.Mode.DREAM and not r.chased,"held through the onset")
	r.begin(Run.DARK+85)
	var p:=r.x
	for k in 192:r.tick(DT,true)
	check(r.x==p and r.action==A.FREE and r.mode==Run.Mode.WALK and r.motion.sight>.99,"ordinary turn in darkness")

func walking():
	var r:=Run.new()
	for pair in [[4300.,193.2],[6030.,177.],[Run.BENCH-250.,150.],
			[8540.,81.],[Run.STALL_OPEN,150.],[19350.,165.],[Run.Mirror.OPEN,168.],[31200.,153.]]:
		r.begin(pair[0])
		r.tick(DT,false)
		check(is_equal_approx(r.speed(),pair[1]),"walking speed at %s"%pair[0])
	r.begin(4500.)
	for i in 72:r.tick(DT,true)
	check(r.x==4500.,"stationary throughout turn")
	for i in 9:r.tick(DT,false)
	check(r.x==4500.,"weight transfer before first step")
	r.tick(DT,false)
	check(r.x>4500.,"step begins on release tick 10")
	for i in 20:r.tick(DT,false)
	check(r.motion.walk_speed>=.99,"back at pace within half a second")

func _init():
	walking()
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
	park_entrance()
	stall()
	cinema()
	reseat()
	mirrors()
	assistance()
	footsteps()
	final_run()
	print("timing checks=",tests," failures=",failures)
	quit(int(failures>0))
