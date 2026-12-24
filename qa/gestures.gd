extends SceneTree
## Check shoes against the drawn pose at each loss and sample the path
## of each loaded leg when descending into a seat or getting up again.
const Run=preload("res://scripts/journey.gd")
const Actor=preload("res://scripts/actor.gd")
const T=preload("res://scripts/terrain.gd")
const DT:=1.0/60
var errors:=0
var samples:=0
var a:=Actor.new()
var r:=Run.new()
var max_slip:=.0
var max_jump:=.0
var passing:=0

func check(ok:bool,label:String):
	if not ok:
		errors+=1
		if errors<=5:printerr("FAIL ",label)

func seat(gap:int,press:int):
	r.begin(Run.SEAT-gap)
	var last:=[Vector2.INF,Vector2.INF]
	var hip:=Vector2.INF
	var support:=0
	for n in press+110:
		r.tick(DT,n<press)
		a.act(r)
		var planted:=0
		var origin:=Vector2(r.x+r.seat_slide(),0)
		if r.action!=Run.Action.SEAT:break
		samples+=1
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

func sprint():
	r.begin(Run.CHASE-1)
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
		for n in [1,9,20,31,42,59,80]:
			seat(i,n)
	check(max_slip<.01 and max_jump<5.1,"seat transition")
	print("seat support horizontal max ",snappedf(max_slip,.001)," hip max px/tick ",snappedf(max_jump,.001))
	sprint()
	a.free()
	print("gesture samples=",samples," errors=",errors)
	quit(int(errors>0))
