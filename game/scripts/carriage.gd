extends Node2D
## Each pane clips its own passenger. The sash, straps and coach lights
## belong to the room and pass in front of the reflections.
const Run=preload("res://scripts/journey.gd")
const Actor=preload("res://scripts/actor.gd")
const Man=preload("res://scripts/stranger.gd")
var pane:=Control.new()
var other:=Control.new()
var double:=Actor.new()
var follower:=Man.new()

func _ready():
	for window in [pane,other]:
		window.clip_contents=true
		window.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(window)
	pane.add_child(double)
	other.add_child(follower)

func show_passengers(r:Run,stage):
	var x:=r.x
	visible=x>25100 and x<27680
	if not visible:return
	var second:=x>26320
	var t:=r.clock
	var stay:=maxf(0,r.coach_time)
	var face:=r.motion.look
	var dark:float=stage.window(x,26433,26782,27167,27348)
	var pos:=27075. if second else 25704.
	var weight:float=stage.window(x-pos,-642,-295,287,535)
	var progress:=smoothstep(26440,26920,x)
	# Look into the first window and the reflection turns with her.
	# In the second it turns on its own, one bay ahead.
	var stare:=maxf(face,progress) if second else .0
	var phase:=r.x if not second else minf(r.x,26860)
	pane.position=Vector2(26888 if second else 25559,143)
	pane.size=Vector2(356,206)
	for channel in Run.Memory.CHANNELS:double.motion.set(channel,r.motion.get(channel))
	double.motion.look=lerpf(face,.51,stare)
	double.motion.eyes=lerpf(r.motion.eyes,.51,maxf(stare,smoothstep(26415,26811,x)) if second else 0.)
	double.motion.head_speed*=1.-stare
	double.motion.walk*=1-stare
	double.motion.waist=lerpf(r.motion.waist,.71,stare)
	double.motion.shoulder=lerpf(r.motion.shoulder,.94,stare)
	double.ground_x=phase
	double.edge_light=.22
	double.dress=Run.WEAR_PRIVATE
	# Start with the same weary posture and train sway. Only the
	# reflection in the second pane slowly stops imitating her.
	double.acting.evaluate(r)
	double.acting.carriage*=1.-stare
	double.acting.lean*=1.-stare
	double.acting.shoulder_sag*=1.-stare
	double.acting.chin*=1.-stare
	double.acting.eyes*=1.-stare
	double.look_down=.075*stare
	# The second wave runs on the sound of the cloth, even if the
	# passenger has stopped dead to watch her reflection.
	double.wave=r.pane_wave if second else -1.
	double.nod=.51*exp(-pow((double.wave-.46)/.19,2))
	double.pose()
	var dx:=clampf((x-pos)*.28,-89,84)
	if second:dx=lerpf(dx,35,progress)
	double.position=Vector2(pos-pane.position.x+dx,373+.45*sin(t*3.96))
	double.scale=Vector2(-.679 if second else .679,.679)
	var reveal:=smoothstep(.04,1.13,r.window_look)
	var opacity:=weight*(.38+.34*dark)*(1-reveal*.76)
	double.modulate=Color(.89,.81,.92,opacity)
	# The person on the far platform has never got on. He is waiting
	# beyond the glass and does not sway with the other passengers.
	other.visible=second and r.gaze_side
	if not other.visible:return
	other.position=Vector2(27268,143)
	other.size=Vector2(333,206)
	follower.face=stage.parallel.face
	follower.mask=stage.parallel.mask
	follower.arm=stage.parallel.arm
	follower.shirt=stage.parallel.shirt
	follower.time=stay
	follower.phase=stay*3.7
	follower.stride=1-progress
	follower.reaching=.38*reveal
	follower.stare=smoothstep(26660,26921,x)
	follower.scale=Vector2(-.79,.79)*(.89+reveal*.22)
	follower.position=Vector2(218-114*progress-32*reveal,390+41*reveal)
	follower.modulate=Color(1.18,1.16,1.24,dark*(.76+.19*reveal))
	follower.queue_redraw()
