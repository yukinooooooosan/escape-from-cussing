extends SceneTree
## Check shoes against the drawn pose at each loss and sample the path
## of each loaded leg when descending into a seat or getting up again.
const Run=preload("res://scripts/journey.gd")
const Actor=preload("res://scripts/actor.gd")
const Drops=preload("res://scripts/wardrobe_flight.gd")
const T=preload("res://scripts/terrain.gd")
const DT:=1.0/60
var errors:=0
var samples:=0
var a:=Actor.new()
var r:=Run.new()
var max_slip:=.0
var max_jump:=.0
var passing:=0
var wrist_slip:=0.
var wrist_speed:=0.
var on_wood:=0
var on_jamb:=0

func check(ok:bool,label:String):
	if not ok:
		errors+=1
		if errors<=5:printerr("FAIL ",label)

func rail():
	var touched:=0
	var stretch:=0.
	var travel:=0.
	var slip:=0.
	for at in [8410.,8551.,8590.,8631.,8696.,9194.,9423.]:
		r.begin(at)
		var tip:=Vector2.INF
		for n in 410:
			r.tick(DT,(n>=17 and n<84 or n>=114 and n<126) and at!=8410.)
			a.act(r)
			if a.far.hand!="hang":continue
			samples+=1
			var base:=Vector2(r.x,T.FLOOR+a.gait.floor_world)
			var point:=base+(a.swing_tip+Actor.LEADING_FINGER.rotated(a.far.lower+a.wrist_flex))*T.SIZE
			if tip.is_finite():travel=maxf(travel,point.distance_to(tip))
			tip=point
			if a.acting.rail>.99999:
				var target:=Vector2(r.x+61.,Actor.railing(r.x+61.)+6.)
				slip=maxf(slip,target.distance_to(point))
				touched+=1
			stretch=maxf(stretch,maxf(a.far.origin.distance_to(a.far.elbow)/95.,a.far.elbow.distance_to(a.swing_tip)/106.))
	check(touched>=300 and slip<.01 and stretch<1.09 and travel<17.,"fingertips on parapet")
	print("rail touch ",touched," error ",slip," stretch ",stretch," tip px/tick ",travel)

func seat(gap:int,press:int):
	r.begin(Run.SEAT-gap)
	var last:=[Vector2.INF,Vector2.INF]
	var hip:=Vector2.INF
	var wrist:=Vector2.INF
	var support:=0
	for n in press+110:
		r.tick(DT,n<press)
		a.act(r)
		var planted:=0
		var origin:=Vector2(r.x+r.seat_slide(),0)
		if r.action!=Run.Action.SEAT:break
		samples+=1
		var palm:=origin+(a.near.wrist+Vector2(15,8))*T.SIZE
		if wrist!=Vector2.INF:wrist_speed=maxf(wrist_speed,wrist.distance_to(palm))
		wrist=palm
		if is_equal_approx(a.acting.chair,1.):
			on_wood+=1
			wrist_slip=maxf(wrist_slip,palm.distance_to(a.acting.REST-Vector2(0,T.FLOOR)))
		elif press<28:check(a.acting.chair==0.,"short tap tried to plant a palm")
		var waist:=a.gait.hip*T.SIZE+origin
		if hip!=Vector2.INF:max_jump=maxf(max_jump,waist.distance_to(hip))
		hip=waist
		if a.sit==0:continue
		for i in 2:
			var foot=a.gait.legs[i]
			var pt:Vector2=origin+foot.contact*T.SIZE
			if foot.planted:
				planted+=1
				if last[i]!=Vector2.INF:
					max_slip=maxf(max_slip,absf(pt.x-last[i].x))
				last[i]=pt
			else:last[i]=Vector2.INF
			check(foot.ankle.distance_to(foot.knee)<115.02,"shin")
		if a.sit>=.001:check(planted>=1,"no support at %.3f"%a.sit)
		support+=1
	check(r.mode==Run.Mode.WALK and r.action==Run.Action.FREE and a.sit==0,"release")
	check(support>0 or press<10,"never sat")

func stall():
	for start in [Run.STALL_OPEN, Run.STALL-80, Run.STALL_END]:
		r.begin(start)
		for i in 333:
			r.tick(DT,i<247)
			a.act(r)
			if not is_equal_approx(a.acting.brace,1.):continue
			on_jamb+=1
			var depth:=smoothstep(0.,1.,r.threshold())
			var base:=Vector2(r.outside(),T.FLOOR)+r.recess()*depth
			var fingers:=base+(a.far.wrist+Vector2(34,0))*T.SIZE*(1.-.128*depth)
			wrist_slip=maxf(wrist_slip,fingers.distance_to(a.acting.JAMB))

func transfer():
	var shadow:=preload("res://scripts/other_self.gd").new()
	var drops:=Drops.new()
	r.shedding.connect(drops.capture)
	shadow.add_child(shadow.twin)
	shadow.twin.hands_free=1.
	var max_gap:=.0
	var slide:=.0
	var count:=0
	for start in [30193,30250,30321,30447]:
		r.begin(start)
		var old:=Vector2.INF
		for k in 331:
			r.tick(DT,k>=83 and k<309)
			if k<210:continue
			a.position=Vector2(r.x,T.FLOOR)
			a.act(r)
			shadow.pose(r,a,drops)
			if r.echo.taken>=0.:
				var real:=shadow.base+(shadow.twin.far.wrist+Vector2(28,16))*T.SIZE
				max_gap=maxf(max_gap,real.distance_to(shadow.handle))
				if r.echo.taken==0:
					slide=maxf(slide,old.distance_to(drops.crest()))
					count+=1
			old=a.position+a.strap()[2]*T.SIZE
			samples+=1
	r.shedding.disconnect(drops.capture)
	shadow.free()
	print("stolen bags ",count," first jump ",slide," grip error ",max_gap," px")
	check(count==4 and slide<1. and max_gap<.005,"lost shoulder mark during theft")

func flight():
	# No viewport or presentations between physics ticks. Include two
	# interrupted turns and the branch that has already lost the bag.
	var drops:=Drops.new()
	r.shedding.connect(drops.capture)
	var checked:=0
	var gap:=0.
	for taken in [false,true,false]:
		r.begin(Run.CHASE-1.)
		r.memory.stolen=taken
		r.no_bag=taken
		drops.bag_time=-1.
		drops.wig_time=-1.
		for k in 730:
			var bare:=r.no_hairpiece
			var empty:=r.no_bag
			r.tick(DT,k in range(184,197) or k in range(613,628))
			samples+=1
			if r.no_bag and not empty:
				a.act(r)
				var root:=Vector2(r.x,T.FLOOR)
				check(drops.bag_time==r.age,"missed falling bag")
				gap=maxf(gap,drops.bag.distance_to(root+a.purse_center*T.SIZE))
				var path:=a.strap()
				for i in path.size():
					var pt:=drops.bag+drops.line[i].rotated(drops.bag_tilt)
					gap=maxf(gap,pt.distance_to(root+path[i]*T.SIZE))
				checked+=1
			if r.no_hairpiece and not bare:
				a.act(r)
				a.cropped=false
				a.place_head()
				var p:=a.head_center+Vector2(-13.,-5.).rotated(a.head_tilt)
				check(drops.wig_time==r.age,"missed hairpiece")
				gap=maxf(gap,drops.wig.distance_to(Vector2(r.x,T.FLOOR)+p*T.SIZE))
				checked+=1
		check((drops.bag_time<0.)==taken,"bag dropped twice")
		check(r.mode==Run.Mode.WALK,"unintentional turn during loss")
	r.shedding.disconnect(drops.capture)
	print("falling props ",checked," max release error ",gap," px")
	check(gap<.005 and checked==5,"body and dropped prop disagree")

func sprint():
	r.begin(Run.CHASE-1)
	r.memory.has_key=true
	var strikes:=[]
	var lost:=0
	var ankle_sep:=0.0
	var max_tilt:=0.0
	var max_knee:=0.0
	var prev:=[Vector2.INF,Vector2.INF]
	for tick in 1460:
		r.tick(DT,false)
		if r.mode!=Run.Mode.WALK:break
		a.act(r)
		samples+=1
		var current:=r.fallen_shoes.size()
		if lost<current:
			var shoe:=r.fallen_shoes[lost]
			var l=a.gait.legs[1-lost]
			var expected:Vector2=Vector2(r.x,T.FLOOR)+(l.foot_origin+Vector2(34.5,-20).rotated(l.foot_angle))*T.SIZE
			var diff:=expected.distance_to(Vector2(shoe.x,shoe.y))
			print("shoe ",current," at ",snappedf(r.age,.0001)," diff ",diff," angle ",snappedf(shoe.z,.01))
			check(diff<.005 and absf(l.foot_angle-shoe.z)<.0001,"shoe teleported at release")
			check(l.foot_origin.x<0 and l.foot_origin.y<0,"not detached during swing")
			lost=current
		if r.shoe_count==1:
			check(a.gait.soles==Vector2(1,0),"incorrect remaining shoe")
			for cue in r.cue_queue:
				if cue[0] in ["heel","softstep"] and cue[2]<0:
					strikes.append(cue[0])
		if a.sprint>.99:
			for i in 2:
				var leg:=a.gait.legs[i]
				var joint:=Vector2(r.x,0)+leg.knee*T.SIZE
				if prev[i]!=Vector2.INF:max_knee=maxf(max_knee,prev[i].distance_to(joint))
				prev[i]=joint
				check(absf(leg.knee.distance_to(leg.ankle)-115)<.03,"sprint shin")
				if leg.planted:
					check(absf((leg.foot_origin+leg.pivot.rotated(leg.foot_angle)).y)<.01,"sprint contact %.3f at %.3f drive %.5f" % [leg.contact.y,r.age,a.sprint])
					passing+=1
			ankle_sep=maxf(ankle_sep,absf(a.gait.legs[0].ankle.x-a.gait.legs[1].ankle.x))
			max_tilt=maxf(max_tilt,a.roll)
	print("single-shoe steps ",strikes," longest stride ",snappedf(ankle_sep*T.SIZE,.1)," lean ",snappedf(rad_to_deg(max_tilt),.1)," knee max px/tick ",snappedf(max_knee,.1))
	check(lost==2 and r.no_hairpiece and r.mode==Run.Mode.LIGHT,"finish")
	check(strikes.size()>=3 and "heel" in strikes and "softstep" in strikes,"step types")
	for i in range(1,strikes.size()):check(strikes[i-1]!=strikes[i],"alternate")
	check(max_tilt>.58 and ankle_sep>100 and passing>450,"stumble and contacts")
	r.begin(Run.CHASE-40)
	check(r.fallen_shoes.is_empty() and r.shoe_count==2 and not r.no_hairpiece,"retry belongings")

func _init():
	for i in range(0,81,4):
		for n in [1,9,20,31,42,59,80,125]:
			seat(i,n)
	check(max_slip<.01 and max_jump<5.1,"seat transition")
	print("seat support horizontal max ",snappedf(max_slip,.001)," hip max px/tick ",snappedf(max_jump,.001))
	rail()
	stall()
	print("palms on armrest ",on_wood,", jamb ",on_jamb," max error ",wrist_slip," px, wrist speed ",wrist_speed)
	check(on_wood>300 and on_jamb>45 and wrist_slip<.005 and wrist_speed<14.,"hand marks")
	sprint()
	flight()
	transfer()
	a.free()
	print("gesture samples=",samples," errors=",errors)
	quit(int(errors>0))
