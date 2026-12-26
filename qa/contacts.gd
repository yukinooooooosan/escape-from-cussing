extends SceneTree
## Compare actual joint positions and world-space support points. No frame
## history is needed by the game when it redraws after an interruption.
const Actor=preload("res://scripts/actor.gd")
const T=preload("res://scripts/terrain.gd")
const Run=preload("res://scripts/journey.gd")
const DT:=1.0/60
var a:=Actor.new()
var r:=Run.new()
var errors:=0
var samples:=0
var held:=0
var checks:=0
var slip:=.0
var grip:=.0
var peak:=.0
var jump:=.0
var face:=.0
var shoe:=.0
var worst:=""

func verify(ok:bool,text:String):
	checks+=1
	if not ok:
		errors+=1
		if errors<9:printerr("FAIL ",text)

func crossing(stall:bool,start:float,delay:=0):
	var last:=[Vector2.INF,Vector2.INF]
	var prev:=[Vector2.INF,Vector2.INF]
	var hip:=Vector2.INF
	var head:=Vector2.INF
	var out:=false
	var footfalls:=Vector2i.ZERO
	r.begin(start)
	for n in 610+delay:
		if r.age>(4.02 if stall else Run.Marks.BED_EMPTY+.26) and n>=delay:out=true
		r.tick(DT,n>=delay and not out)
		a.act(r)
		if n<delay:continue
		for cue in r.cue_queue:
			if cue[0] in ["loafer","heel","softstep"]:
				footfalls[int(out)]+=1
				var expected:=("heel" if out else "loafer") if stall else ("softstep" if out else "heel")
				verify(cue[0]==expected,"wrong shoe sound")
		var origin:=Vector2(r.x,T.FLOOR)
		var size:=T.SIZE
		if r.action!=Run.Action.FREE:
			var depth:=smoothstep(0,1,r.threshold())
			origin=Vector2(r.outside(),T.FLOOR)+r.recess()*depth
			size*=1-.128*depth
		var pelvis:=origin+size*a.gait.hip
		var chin:=origin+size*a.neck
		if hip!=Vector2.INF:
			var speed:=hip.distance_to(pelvis)
			if peak<speed:
				peak=speed
				worst="%d %.3f %.3f"%[start,r.age,r.out_time]
			face=maxf(face,head.distance_to(chin))
			if r.action==Run.Action.FREE:jump=maxf(speed,jump)
		hip=pelvis
		head=chin
		var support:=0
		for i in 2:
			var leg:=a.gait.legs[i]
			var world:=origin+size*leg.contact
			var toe:=origin+size*(leg.foot_origin+Vector2(60,0).rotated(leg.foot_angle))
			if prev[i]!=Vector2.INF:shoe=maxf(shoe,toe.distance_to(prev[i]))
			prev[i]=toe
			var msg:="%d %.3f %.3f %d"%[start,r.age,r.out_time,i]
			verify(leg.knee.distance_to(leg.ankle)<=115.02,"shin length "+msg)
			if leg.planted:
				support+=1
				if last[i]!=Vector2.INF:
					var dist:=world.distance_to(last[i])
					slip=maxf(slip,dist)
					verify(dist<.005,"skate "+msg+" "+str(dist))
				last[i]=world
			else:last[i]=Vector2.INF
		verify(support>=1,"no support at %d %.3f %.3f"%[start,r.age,r.out_time])
		samples+=1
		if r.action==Run.Action.FREE:break
	verify(out and r.mode==Run.Mode.WALK and r.action==Run.Action.FREE and r.handoff,"release")
	verify(r.dress==(Run.WEAR_OFFICE if stall else Run.WEAR_ROBE),"costume")
	var path:=Vector2((Run.STALL if stall else Run.BATH-138)-start,43 if stall else 94).length()
	var count:=4 if path>135 else (3 if path>64 else 2)
	verify(footfalls==Vector2i(count,2 if stall else count),"footfall count %s %d %d"%[footfalls,count,start])

func handles(salon:bool):
	r.begin(Run.VANITY-110 if salon else 1410)
	var count:=0
	for n in 275:
		r.tick(DT,not salon and r.glances.waiting>.15 and not r.glances.unlatched)
		a.act(r)
		var active:=r.age>=1.2 and r.age<=1.96 and r.action==Run.Action.VANITY if salon else r.x>=1674 and r.x<=1730
		if not active:continue
		verify(is_equal_approx(a.fetch,1),"arm influence")
		var angles:=a.fetch_angles()
		var wrist:=a.far_shoulder+Vector2(0,76).rotated(angles.x)+Vector2(0,68).rotated(angles.y)
		var hand:=Vector2(r.x,T.FLOOR)+(wrist+Vector2(28,16))*T.SIZE
		var error:=hand.distance_to(r.handle() if salon else r.knob())
		verify(error<.005,"grip x=%f at %f distance %f"%[r.x,r.age,error])
		grip=maxf(error,grip)
		count+=1
	verify(count>=20,"short hold")
	if not salon:verify(r.x>Run.SILL,"bar door released")
	held+=count

func _initialize():
	handles(false)
	handles(true)
	for n in range(-208,35,2): crossing(true,Run.STALL+n)
	for n in range(-50,1,2):crossing(false,Run.BATH+n)
	for delay in [2,9,21,47,116]:crossing(false,Run.BATH,delay)
	verify(peak<7 and face<7 and jump<.01,"loads stay continuous")
	verify(shoe<17,"toe jump")
	print("contacts ",held," held, max error ",grip," px | ",samples," samples, slip ",slip," px, release jump ",jump)
	print("peak hip ",peak," ",worst,", neck ",face,", toe ",shoe," px/frame")
	print("contact checks=",checks," errors=",errors)
	a.free()
	quit(1 if errors else 0)
