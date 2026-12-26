extends "res://scripts/mesh_art.gd"
## The other body has the same joints and height as the player. As she
## takes a step towards the silver, the frame clips the lower hem first.
const Actor=preload("res://scripts/actor.gd")
const Run=preload("res://scripts/journey.gd")
const M=Run.Mirror
const SIZE=Vector2(172,434)
var twin:=Actor.new()
var glass:=Control.new()
var run:Run
var props:Dictionary
var stage
var t:=0.0
var tap:=0.0
var elbow:=Vector2.ZERO

func _ready():
	glass.position=Vector2(M.GLASS_X-86,115)
	glass.size=SIZE
	glass.clip_contents=true
	glass.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(glass)
	glass.add_child(twin)

func refresh():
	run=stage.run
	var m:=run.mirror
	t=run.clock
	props=stage.props
	visible=run.x>21400 and run.x<22700
	if not visible:return
	var watch:=smoothstep(21410,21820,run.x)
	var returned:=smoothstep(.12,1.28,m.retreat)
	var forward:=m.pressure()
	var rush:=run.lunge() if run.cause=="glass" else .0
	var near:=smoothstep(21915,22110,run.x)
	var flip:=run.saw_face or m.laps>0
	var weight:=maxf(forward,rush)
	var step:=sin(PI*smoothstep(.21,.91,m.contact))+sin(PI*smoothstep(1.26,1.93,m.contact))
	var dead:=.78 if flip else .58
	tap=near*exp(-pow((m.knock-.17)/.14,2))
	var stare:=smoothstep(.0,.52,m.contact)
	twin.dress=Run.WEAR_ROBE if flip else Run.WEAR_PRIVATE
	twin.bag=not flip
	twin.motion.heel=float(not flip)
	twin.motion.clock=t
	twin.motion.breath=1.23*cos(t*2.1)
	twin.motion.walk=.64*step
	twin.motion.look=lerpf(.92,.5,near)+.096*sin(t*.97)*(1-near)
	if run.thoughts.again and m.contact>=0.:twin.motion.look=.5
	twin.motion.eyes=lerpf(twin.motion.look,.5,smoothstep(21862,22026,run.x))+.27*near*(1.-stare)
	twin.motion.shoulder=.42+.56*near
	twin.motion.waist=.37+.54*near
	twin.motion.hair=1.6*sin(t*2.4)+3.1*step
	twin.ground_x=50+104*smoothstep(.21,.91,m.contact)+104*smoothstep(1.26,1.93,m.contact)
	# The wave seen on the screen continues even if we stop short.
	# An open hand can turn into a reach without going back to rest.
	var release:=smoothstep(.06,.73,m.retreat)
	twin.wave=m.contact if run.thoughts.again and m.contact>=0. else m.greeting
	twin.glass_lift=smoothstep(0.,.49,m.contact)*(1.-release)
	twin.glass_reach=smoothstep(.76,1.63,m.contact)*(1.-release)
	twin.glass_fold=(1.-smoothstep(M.OPEN,M.OPEN+94.,run.x))*near
	twin.glass_cross=smoothstep(.25,.55,weight)
	twin.acting.lip=maxf(smoothstep(.21,.74,m.contact),.93*stage.window(run.x,21804,21958,22032,22147))
	twin.acting.eyes=.19*weight
	twin.acting.lean=-.047*weight
	twin.look_down=-.08*near+.18*weight-.121*release
	twin.modest=.0
	twin.pose()
	twin.scale=Vector2(-1,1)*(.621+.096*near+.386*forward+.04*rush)
	var warp:=watch*(1.-returned)*(.035+.024*sin(t*2.13)+.054*tap)
	twin.scale.x*=1.-warp
	twin.skew=warp*.68*sin(1.48*t)
	twin.position=Vector2(71-16*near+305.*sin(twin.skew)*twin.scale.y+6*sin(t*1.82)*step-25*weight-24.*twin.glass_fold,418+138*weight+15*step)
	# Continue the reaching sleeve in front of the frame, from the
	# actual elbow joint. The two halves share the same step and breath.
	elbow=glass.position+twin.transform*twin.near.elbow
	twin.modulate=Color(Color("aa8e87").lerp(Color("fff2e8"),stare),watch*(dead+.18*near)*(1-returned))
	queue_redraw()

func _draw():
	if not visible:return
	var m:=run.mirror
	var near:=m.pressure()
	var bathe:=smoothstep(21511,21841,run.x)*(1-smoothstep(.0,1.12,m.retreat))
	var centre:=Vector2(M.GLASS_X,329)
	var warm:=Color("27141e").lerp(Color("100915"),near)
	draw_rect(Rect2(glass.position,SIZE),Color(warm,(.41+.45*near)*bathe))
	var luminance:=.12+.41*tap+.31*near+.13*m.laps
	var size:=Vector2(326,548)
	draw_texture_rect(props.glow,Rect2(centre-size*.5,size),false,Color(1,.64,.57,luminance*bathe))
	if tap>.001:
		for i in 2:
			draw_arc(centre+Vector2(46,-43),24+17*tap+9*i,-1.6,1.3,26,Color(1,.84,.7,tap*.58),1.7,true)
