extends RefCounted
## Secondary acting. These cues only read the fixed-clock scene and joints.
## They never stop the walk, turn the camera, or change an encounter.
## A replay or a skipped draw can reconstruct the same pose without a tween.
const Run=preload("res://scripts/journey.gd")
const T=Run.T
const JAMB=Vector2(Run.Marks.STALL_DOOR.end.x-9.,352.)
const REST=Vector2(Run.SEAT-84.,465.)
var hug:=0.
var wince:=0.
var chin:=0.
var lean:=0.
var shiver:=0.
var blink:=0.
var brace:=0.
var palm:=Vector2.ZERO
var chair:=0.
var fold_in:=0.
var watch:=0.
var startled:=0.

static func envelope(t:float,a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func evaluate(r:Run):
	hug=0.
	wince=0.
	chin=0.
	lean=0.
	shiver=0.
	blink=0.
	brace=0.
	chair=0.
	fold_in=0.
	watch=0.
	startled=0.
	if r.action==Run.Action.STALL:in_stall(r)
	if r.action==Run.Action.SEAT or r.left_seat>=0. and r.left_seat<5.:
		in_cinema(r)

func in_stall(r:Run):
	var leave:=r.release_progress()
	var inside:=r.progress_in(.025,.26)*(1.-smoothstep(.62,1.16,leave))
	fold_in=r.progress_in(.0,.31)*(1.-smoothstep(-.1,.21,leave))
	# Leave room for the man on the right. She pulls the bag in
	# before she moves, closes her eyes and listens through the door.
	hug=.96*inside
	wince=.72*inside
	blink=envelope(r.age,.33,.39,.47,.53)
	chin=-.085*inside+.12*envelope(leave,.45,.73,.79,1.15)
	brace=envelope(leave,.10,.39,.73,1.01)
	if brace>0.:
		var depth:=smoothstep(0,1,r.threshold())
		var base:=Vector2(r.outside(),T.FLOOR)+r.recess()*depth
		palm=(JAMB-base)/(T.SIZE*(1.-.128*depth))

func in_cinema(r:Run):
	var rise:=r.left_seat
	var sat:=r.seat_weight()
	var depth:=smoothstep(.14,1.08,r.film_length)
	if r.action==Run.Action.SEAT:
		var arrival:=minf(r.age,r.film_length) if rise>=0. else r.age
		var land:=envelope(arrival,.43,.93,1.08,1.65)
		chair=land
		if rise>=0.:
			# Interrupt either the descent or the return to her lap.
			# Don't reach behind if she only brushed the seat.
			chair=lerpf(land,smoothstep(.45,.92,depth),smoothstep(.0,.219,rise))
			chair*=1.-smoothstep(.301,.675,rise)
		palm=(REST-Vector2(r.x+r.seat_slide(),T.FLOOR))/T.SIZE
		var near:=envelope(r.age,5.79,5.98,6.1,6.51)
		var lean_in:=envelope(r.age,7.16,7.78,8.4,9.22)
		wince=sat*(.57*near+.51*lean_in+.51*r.progress_in(10.59,.65))
		blink=sat*envelope(r.age,5.83,5.91,5.96,6.07)
		hug=sat*(.53*near+.66*lean_in+.43*r.progress_in(10.58,.74))
		lean-=sat*(.036*near+.048*lean_in)
	if rise<0.:return
	# Take the stare one beat after the patrons. The first step is
	# still available immediately, even when the input was a tap.
	var t:=rise-(.16+.28*depth)
	startled=envelope(t,.0,.16,.35,.83)
	watch=envelope(t,.01,.29,.71+.71*depth,2.16+1.32*depth)
	wince+=.74*startled+.28*watch
	hug=maxf(hug,watch)
	chin+=(-.129*startled+.127*watch*smoothstep(.26,.65,t))*(1.-2.*r.motion.look)
	lean+=-.068*startled+.077*watch*smoothstep(.18,.74,t)
	shiver=watch*exp(-maxf(t,.0)*1.36)*sin(t*28.)
