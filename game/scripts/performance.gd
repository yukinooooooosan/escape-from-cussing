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
var brush:=0.
var gust:=0.
var collar:=0.
var straighten:=0.
var cheek:=0.
var lipstick:=0.
var tuck:=0.
var robe_tuck:=0.
var lip:=0.
var eyes:=0.
var slow_air:=0.
var arm_tone:=0.
var rail:=0.
var balance:=0.
var shadow:=0.
var tilt:=0.
var carriage:=0.
var stretch:=0.
var tired:=0.
var shoulder_sag:=0.
var bashful:=0.
var slipping:=0.
var release:=0.
var catch_hair:=0.
var fingers:=0.
var windup:=0.
var run_age:=-1.
var snatch:=-1.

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
	brush=0.
	gust=0.
	collar=0.
	straighten=0.
	cheek=0.
	lipstick=0.
	tuck=0.
	robe_tuck=0.
	lip=0.
	eyes=0.
	slow_air=0.
	arm_tone=0.
	rail=0.
	balance=0.
	shadow=0.
	tilt=0.
	carriage=0.
	stretch=0.
	tired=0.
	shoulder_sag=0.
	bashful=0.
	slipping=0.
	release=0.
	catch_hair=0.
	fingers=0.
	windup=0.
	run_age=-1.
	snatch=-1.
	if r.in_bar():at_bar(r)
	elif r.x<T.BOTTOM+160.:
		var attention:=1.-smoothstep(.01,.49,r.motion.look)
		var slope:=envelope(r.x,T.FIRST-104,T.FIRST+24,T.BOTTOM-26,T.BOTTOM+153)*attention
		rail=envelope(r.x,T.FIRST-64,T.FIRST+4,T.BOTTOM-130,T.BOTTOM-58)*attention
		balance=.51*slope
		chin=.157*slope
		eyes=.16*slope
		lean=-.046*slope
		shoulder_sag=.37*rail
		blink=envelope(r.x,2364.,2378.,2384.,2398.)
	elif r.x<5500.:
		if r.taxi_age>=0.:
			passing_car(r)
		if r.hawk_response==1:
			bashful=envelope(r.hawk_age-r.hawk_leave,.32,.63,.76,1.23)
	elif r.x<Run.ENTRY_X:park(r)
	elif r.x>=Run.BASINS and r.x<Run.STALL_OPEN:
		lean=-.024*envelope(r.x,12460.,12580.,12780.,12852.)
		chin=.104*envelope(r.x,12460.,12580.,12780.,12852.)*(1.-2.*r.motion.look)
	elif r.x>13630. and r.x<14460.:
		foyer(r)
	elif r.x>=Run.BATH-152 and r.x<Run.VANITY:hotel(r)
	elif r.x>=Run.VANITY and r.x<22600.:salon(r)
	elif r.x>=22600. and r.x<Run.CHASE:homeward(r)
	if r.action==Run.Action.CHASE:flight(r)
	if r.action==Run.Action.STALL:in_stall(r)
	if r.action==Run.Action.SEAT or r.left_seat>=0. and r.left_seat<5.:
		in_cinema(r)

func passing_car(r:Run):
	# First the light, then the air pulled along by the passing cab.
	# A player watching the other way still feels the gust.
	var time:=(r.x-r.taxi_x())/920.
	var glare:=1.-.84*r.motion.look
	blink=envelope(time,-.76,-.71,-.65,-.575)*glare
	chin=.146*glare*envelope(time,-.79,-.58,-.46,-.04)
	wince=.61*envelope(time,-.72,-.46,-.22,.36)
	lean=-.053*envelope(time,-.73,-.47,-.22,.21)+.036*envelope(time,-.08,.18,.46,1.04)
	arm_tone=.69*envelope(time,-.54,-.32,.19,.91)
	gust=envelope(time,-.52,-.14,.38,.98)*(.76+.24*sin(time*14.+2.))
	gust-=.23*envelope(time,.81,1.02,1.09,1.38)

func foyer(r:Run):
	var front:=1.-smoothstep(.014,.56,r.motion.shoulder)
	var glance:=envelope(r.x,13716.,13827.,13937.,14068.)*front
	# Notice the new office uniform. Feel the knot under the chin
	# briefly, then look up at the unmanned ticket booth.
	chin=.31*glance-.093*envelope(r.x,14084.,14192.,14258.,14456.)*front
	lean=.073*envelope(r.x,13756.,13885.,13937.,14074.)*front
	arm_tone=.48*glance
	blink=envelope(r.x,13933.,13941.,13949.,13962.)*front
	collar=envelope(r.x,13761.,13842.,13947.,14066.)*front
	straighten=smoothstep(13855.,13923.,r.x)

func in_stall(r:Run):
	var leave:=r.release_progress()
	var inside:=r.progress_in(.025,.26)*(1.-smoothstep(.62,1.16,leave))
	fold_in=r.progress_in(.0,.31)*(1.-smoothstep(.0,.33,leave))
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
		eyes=sat*(envelope(r.age,5.71,5.92,6.11,6.82)+envelope(r.age,6.88,7.18,8.12,8.75))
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

func at_bar(r:Run):
	if r.mode==Run.Mode.DREAM:
		var t:=r.mode_time
		var drowse:=1.-smoothstep(.98,1.65,t)
		chin=.48*drowse-.112*envelope(t,1.18,1.43,1.48,1.93)+.12*envelope(t,4.79,5.31,5.61,6.23)
		blink=maxf(1.-smoothstep(.92,1.15,t),envelope(t,1.47,1.52,1.61,1.76))
		eyes=envelope(t,1.24,1.68,4.8,5.33)
		lean=.34*(1.-smoothstep(1.16,2.11,t))-.08*envelope(t,1.82,2.23,2.28,2.77)
		return
	if r.action==Run.Action.STOOL:
		# Finish a word while still looking at the counter. Look at the
		# floor just before putting the front shoe down from the stool.
		lip=(.69+.29*sin(r.age*18.6))*envelope(r.age,.03,.12,.81,1.05)
		eyes=envelope(r.age,0.,.18,.41,.68)
		chin=.117*envelope(r.age,.68,1.04,1.17,1.54)
		blink=envelope(r.age,.79,.86,.92,1.0)
		lean=.035*envelope(r.age,.70,.95,1.12,1.49)
	if r.age<0. and r.action==Run.Action.STOOL:
		var u:=r.speech_time
		var talk:=envelope(u,.03,.15,.82,1.1) if r.speech!="" else 0.
		if r.speech in Run.Thoughts.FRIEND:
			chin=.068*sin(6.*u)*talk
		else:
			lip=(.55+.38*sin(19.*u))*talk
			lean=.042*talk
		blink=envelope(fposmod(r.clock,3.66),1.7,1.79,1.84,1.93)
		eyes=.17*sin(3.1*r.clock)
	var focus:=1.-smoothstep(.01,.71,r.motion.look)
	brush=envelope(r.x,908.,980.,1045.,1128.)*focus
	tuck=smoothstep(968.,1051.,r.x)
	lean-=.044*brush
	chin+=.078*brush-.056*envelope(r.x,1014.,1053.,1082.,1161.)*focus
	blink=maxf(blink,envelope(r.x,981.,990.,1000.,1014.)*r.motion.walk)
	tilt=.063*brush*(1.-2.*tuck)

func park(r:Run):
	var look:=1.-2.*r.motion.look
	var door:=envelope(r.x,5920.,6250.,6750.,7250.)
	var approach:=envelope(r.x,7280.,7610.,7710.,8120.)
	var tread:=envelope(r.x,T.UP-80,T.UP+260,T.DOWN+220,T.DOWN+T.FLIGHT+40)
	# Look at the new shoes once, then lose the loose swing of the hand.
	chin=(.14*door+.061*approach+.098*tread)*look
	arm_tone=.22*approach+.31*tread
	# Only the lower, steeper part of the first rail is within reach.
	# Shift toward it before touching. On the descent the hand opens
	# out for balance as the leading loafer searches for the step.
	var forward:=1.-smoothstep(.04,.66,r.motion.shoulder)
	rail=envelope(r.x,8495.,8570.,8726.,8826.)*forward
	var uphill:=envelope(r.x,8410.,8552.,8730.,8925.)*forward
	var down:=envelope(r.x,9145.,9275.,9600.,9730.)*forward
	var test:=.5+.5*cos(TAU*T.phase(r.x)-.31)
	balance=down*(.75+.25*test)
	lean=.021*tread+.089*uphill-.052*balance
	shoulder_sag=.51*rail
	chin+=.071*down+.05*uphill
	eyes=-.24*uphill+.13*balance
	if r.swing_age>=0.:
		chin-=.10*envelope(r.swing_age,.06,.34,.62,1.13)*look
	# Cover the hair at the low branch even on an interrupted step.
	brush=envelope(r.x,11135.,11291.,11400.,11560.)*(1.-.73*r.motion.look)
	tuck=.22
	tilt=-.084*brush
	if r.beat("bench").t>=0 and not r.beat("bench").spent:
		var t:float=r.beat("bench").t
		hug=.64*envelope(t,.12,.47,.77,1.62)
		wince=.83*envelope(t,.16,.41,.59,1.19)
		blink=envelope(t,.39,.45,.53,.62)
		shiver=sin(t*36.)*envelope(t,.31,.53,.59,.89)
	if r.double_step>=0. and r.x<11020.:
		var beat:=r.beat("gaze")
		var over:=beat.t-beat.stop if beat.resolved else -1.
		arm_tone=maxf(arm_tone,.61*smoothstep(.0,.26,r.double_step)*(1.-smoothstep(.18,1.66,over)))
		hug=.38*arm_tone

func hotel(r:Run):
	if r.action==Run.Action.BATH:
		var step_out:=r.release_progress()
		var raised:=envelope(r.age,.39,1.19,1.25,1.73)
		var cycle:=r.shower_cycle()
		var noise:=envelope(cycle,1.0,1.26,1.61,2.25)
		var peace:=envelope(cycle,4.28,4.95,5.86,6.4)
		var inside:=r.progress_in(.65,.43)*(1.-smoothstep(.05,.78,step_out))
		wince=(noise*.93+.44*(1.-peace))*inside
		chin=inside*(.095*peace-.117*noise)
		slow_air=peace*inside
		stretch=inside*(.5+.5*sin(r.clock*2.17))+.14*raised
		robe_tuck=smoothstep(.01,.55,step_out)
	if r.leaving_bath>=0.:
		var u:=r.leaving_bath
		robe_tuck=maxf(robe_tuck,envelope(u,.01,.55,1.76,2.79))
		var startle:=envelope(r.x,19385.,19424.,19461.,19580.)
		wince+=.56*startle
		chin+=(.12*envelope(u,1.06,1.89,2.22,3.14)-.083*startle)*(1.-2.*r.motion.look)
		blink=envelope(u,1.61,1.73,1.88,2.02)

func salon(r:Run):
	if r.action==Run.Action.VANITY:
		# The gesture from the bar returns on the opposite side of the
		# blackout. Feel the cheek, then look beyond the fingertips.
		cheek=envelope(r.age,2.49,2.98,3.48,4.04)
		tuck=smoothstep(3.09,3.84,r.age)
		eyes=-envelope(r.age,2.64,2.9,3.28,3.76)
		lipstick=cheek if r.thoughts.watched_pair else 0.
		lean=-.071*cheek
		chin=.070*cheek-.163*envelope(r.age,3.11,3.61,3.67,4.08)
		blink=envelope(r.age,3.49,3.59,3.71,3.81)
	else:
		var reach:=r.mirror.pressure()
		var jump:=envelope(r.mirror.knock,.016,.175,.24,.64)
		arm_tone=.39*envelope(r.x,21445.,21884.,22460.,22592.)
		chin=-.089*jump
		wince=.5*jump+.72*reach
		hug=.61*reach
		shiver=sin(r.clock*29.)*reach*.62

func homeward(r:Run):
	var facing:=1.-2.*r.motion.look
	var deck:=envelope(r.x,Run.ABOARD,Run.ABOARD+95.,Run.ALIGHT-84.,Run.ALIGHT)
	var late:=smoothstep(Run.HOME+115,Run.DARK,r.x)*(1.-smoothstep(Run.CHASE-210,Run.CHASE,r.x))
	tired=envelope(r.x,22600.,23500.,Run.DARK,Run.CHASE)
	carriage=deck*(sin(r.clock*2.5+.13)+.37*sin(r.clock*6.02-.5))
	snatch=r.echo.taken
	var shadow_near:=smoothstep(0,1,r.echo.reach)*(1.-smoothstep(.0,.26,snatch))
	shadow=envelope(r.x,Run.Footfalls.START,30100.,Run.DARK-82,Run.DARK+189.)*(1.-smoothstep(0,.32,r.echo.taken))
	var glance:=envelope(r.x,26634.,26871.,26950.,27090.)
	eyes=shadow*.61+glance*.53
	arm_tone=.51*tired+.31*late
	shoulder_sag=tired*.72+.23*late-.49*shadow
	lean=.047*tired-.052*shadow_near+.023*carriage
	chin=facing*(.072*tired+.071*late-.179*glance-.121*shadow)+.019*carriage
	slow_air=tired*.67
	wince=.43*shadow_near+.35*glance
	# Her eyes go to the clock first. After the last notification the
	# chin follows the phone while the other shoulder still faces home.
	if r.x>=Run.Glances.CLOCK_OPEN and r.x<Run.BOARD:
		chin+=.21*r.motion.look
		eyes-=.46*r.motion.look
	if r.glances.envelope>=0. and r.x<29530:
		var read:=smoothstep(0.,.36,r.glances.envelope)*(1.-smoothstep(.74,2.42,r.glances.opened))
		chin+=.17*read
		shoulder_sag+=.23*read
		eyes+=.4*read
	if snatch>=0.:
		# A late reach into the gap, then a look at the empty palm.
		var slip:=envelope(snatch,.025,.176,.201,.43)
		var check:=envelope(snatch,.48,.79,.94,1.32)
		lean-=.13*slip*(.32+.68*r.motion.look)
		lean+=check*.049
		wince+=.51*slip
		chin-=.16*check*r.motion.look
		blink=envelope(snatch,.08,.14,.22,.33)
		eyes-=.76*check

func flight(r:Run):
	run_age=r.age
	var t:=run_age
	# The hand tries twice to keep hold of the strap before letting go.
	# If the double already took it, there is nothing here to struggle with.
	if not r.memory.stolen:
		var u:=t-Run.PURSE_LOSS
		windup=envelope(u,-.98,-.74,-.71,-.52)+.67*envelope(u,-.5,-.38,-.31,-.13)
		slipping=smoothstep(-.39,.035,u)
		release=envelope(u,-.116,.046,.18,.49)
		lean-=.041*windup
		wince=.63*windup
		chin+=.093*envelope(u,-.52,-.24,.12,.61)
		blink=envelope(u,-.056,.028,.095,.158)
	# The first heel rolls. She puts out a hand, recovers, then the
	# second leg goes. Keep her gaze available to the player all along.
	var foot:=r.stumble()
	wince=maxf(wince,.44*foot)
	var echo:=envelope(t,8.19,8.56,8.93,9.27)
	eyes=-.95*echo
	blink=maxf(blink,envelope(t,9.04,9.12,9.18,9.26))
	var u:=t-Run.WIG_LOSS
	catch_hair=envelope(u,-.69,-.16,.014,.55)
	fingers=envelope(u,-.6,-.23,.20,.38)
	tilt=.078*catch_hair-.134*envelope(u,-.089,.123,.224,.57)
	wince+=.53*envelope(u,-.19,.076,.24,.61)
	# After the last fingertips fall away the head is the last part to
	# come upright. The shoulders rise and sink on two uneven breaths.
	slow_air=envelope(t,14.48,16.79,19.37,21.9)
	var air:=sin((t-16.)*4.98-.77*cos(t*2.17))
	shoulder_sag=slow_air*(.6-.57*air)
	lean+=slow_air*(.091+.034*air)
	chin+=slow_air*(.11-.042*air)-.238*smoothstep(19.26,21.66,t)
	blink=maxf(blink,maxf(envelope(t,17.61,17.72,17.93,18.06),envelope(t,20.98,21.3,22.3,22.48)))
