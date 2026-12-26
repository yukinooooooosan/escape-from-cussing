extends "res://scripts/mesh_art.gd"
## One pane of glass between the player and the outside. A single clock
## drives the rail joints, reflected straps and passenger inertia.
const Run=preload("res://scripts/journey.gd")
const Plates=preload("res://scripts/plates.gd")
const Actor=preload("res://scripts/actor.gd")
const FULL=Rect2(0,0,1280,720)
const LAYERS:=["night","self","gaze","guest","frame","crowd"]
var glass:=Sprite2D.new()
var lens:=ShaderMaterial.new()
var echo:=Actor.new()
var front:=Node2D.new()
var textures:={}
var props:Dictionary
var still:Texture2D
var coach:Texture2D
var state:Run
var t:=0.
var roll:=0.
var tunnel:=0.
var signal_light:=0.
var brake:=0.
var portrait:=0.

func _ready():
	lens.shader=preload("res://scripts/window.gdshader")
	glass.material=lens
	glass.centered=false
	glass.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(glass)
	add_child(echo)
	echo.dress=Run.WEAR_SAILOR
	echo.motion.reset_still()
	echo.motion.look=.5
	echo.motion.eyes=.5
	echo.motion.shoulder=.5
	echo.motion.waist=.5
	echo.ground_x=8660.
	echo.bag=false
	echo.position=Vector2(1011,1074)
	echo.scale=Vector2(1.92,1.92)
	add_child(front)
	front.draw.connect(reflections)

func refresh(r:Run,stage,live:bool):
	visible=live and r.on_train()
	# Decode one plate at a time on approach, release after alighting.
	if not live or r.x<22400 or r.x>=Run.HOME:
		if not textures.is_empty():
			for key in textures:
				if key!="crowd":lens.set_shader_parameter("rail_"+key,null)
			textures.clear()
			coach=null
			still=null
			glass.texture=null
		return
	for key in LAYERS:
		if textures.has(key):continue
		textures[key]=Plates.picture("rail_"+key)
		if key!="crowd":lens.set_shader_parameter("rail_"+key,textures[key])
		if not visible:break
	if not visible:return
	if not still:still=Plates.picture("last_stop")
	if not coach:coach=stage.coach if stage.coach else Plates.picture("coach")
	# Use the sprite's own sampler for the crowd. The frame already has
	# a dedicated sampler, so it need not occupy the main slot as well.
	var has_crowd:=textures.crowd!=null
	var plate:Texture2D=textures.crowd if has_crowd else textures.frame
	if glass.texture!=plate:
		glass.texture=plate
		glass.scale=FULL.size/plate.get_size()
	props=stage.props
	state=r
	t=r.window_time()
	var extra:=r.ride_end()-Run.RIDE_LENGTH
	var late:=t-extra
	var look:=r.motion.sight
	var seen:=smoothstep(0.,.23,r.glance_age)
	# Passenger groups remain after release. A long glance brings the
	# front row closer sooner. The tunnel hides the change of pose.
	var growth:=smoothstep(.35,5.7,r.glance_age)
	# Cap the reveal independently of the input bonus and platform choice.
	# Even a sustained first press should reveal the back row on its own.
	var reveal:=.24*smoothstep(0.,.62,r.glance_age)+.76*smoothstep(.54,2.94,r.glance_age)
	var audience:=minf(reveal,.24+.42*growth+.48*r.attention+.12*float(r.gaze_side))
	var cut:=9.68-.22*r.attention
	if not has_crowd:audience=0.
	portrait=seen*interval(cut,cut+.46,12.05,12.64) if has_crowd else 0.
	if extra>0.:
		look=maxf(look,seen*(1.-smoothstep(12.,12.6,t)))
		look*=1.-smoothstep(12.05,12.54,t)
		audience*=1.-smoothstep(12.05,12.54,t)
	var shadow:=0.
	if extra>0. and has_crowd:
		shadow=maxf(pulse(cut+.23,.158),pulse(12.35,.19))
	lens.set_shader_parameter("crowd",Vector4(audience,portrait,shadow,extra))
	var jolt:=pulse(7.81,.27)-.73*pulse(8.27,.3)
	brake=pulse(9.91+extra,.46)-.32*pulse(10.56+extra,.24)
	roll=.44*sin(2.57*t)+.19*sin(4.01*t+.7)+.99*jolt-1.3*brake
	tunnel=interval(5.86,6.65,8.46+extra,8.98+extra)
	signal_light=pulse(3.43,.17)
	var glimpse:=interval(3.14,3.31,3.71,3.97)
	var last:=interval(9.28,9.71,10.48,10.74) if extra==0. else 0.
	var face:=(interval(7.26,7.86,8.24,8.72)*.49+.79*last) if r.gaze_side else 0.
	var hand:=maxf(glimpse,maxf(tunnel,last))
	if extra>0.:face=0.
	if r.thoughts.again:
		face=maxf(face,.47*(1.-smoothstep(2.68,3.26,t)))
		hand=maxf(hand,.83*(1.-smoothstep(2.68,3.44,t)))
	var eye:=maxf(look,interval(8.89,9.04,10.53,10.69)) if extra==0. else look
	var coast:=maxf(0.,late-9.41)
	var track:=minf(t,10.76+extra)-.37*pow(minf(coast,1.35),2.)
	lens.set_shader_parameter("run",Vector4(t,track,roll,brake))
	lens.set_shader_parameter("lights",Vector4(tunnel,signal_light,look,eye))
	lens.set_shader_parameter("passenger",Vector2(hand,face))
	var flash:=interval(5.,5.18,5.51,5.78)
	echo.visible=r.memory.has_key and flash>0.
	if echo.visible:
		echo.motion.clock=t
		echo.modulate=Color(.65,.72,.84,.45*flash)
		echo.pose()
	front.queue_redraw()

func pulse(at:float,width:float)->float:
	return exp(-pow((t-at)/width,2.))

func interval(a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func reflections():
	# Only the free straps follow the car. The occupied ring on the
	# right gradually stops moving, hanging completely still at the jolt.
	for i in (0 if portrait>.55 else 3):
		var angle:=.066*sin((t-.18)*2.57+i*.09)+.029*sin(t*4.01)+.076*roll
		var anchor:=Vector2([121,666,1223][i],-24)
		front.draw_set_transform(anchor,angle)
		front.draw_texture_rect(props.strap,Rect2(-42,0,84,179),false,Color(.71,.75,.78,.16+.035*tunnel if i<2 else .09*(1.-tunnel)))
	front.draw_set_transform(Vector2.ZERO)
	if state.action in [Run.Action.DOZE,Run.Action.ARRIVE]:
		sleep_cut(state.age+(Run.Terminus.WAKE_END if state.action==Run.Action.ARRIVE else 0.))
	if state.action in [Run.Action.BOARD,Run.Action.ARRIVE]:
		var mid:=Run.coach_center(state.age)
		front.draw_texture_rect(coach,Rect2(mid-722,-45,1444,819),false)

func sleep_cut(age:float):
	if age<1.42:return
	if age<2.02:
		front.draw_rect(FULL,Color(0,0,0,smoothstep(1.42,2.02,age)))
		return
	var asleep:=age<6.63
	var crop:=Rect2(4.,2. if asleep else 630.,1246.,620.)
	var push:=smoothstep(2.,4.48,age) if asleep else 1.-smoothstep(6.65,8.86,age)
	var height:=736.+38.*push
	var width:=height*crop.size.aspect()
	var drift:=3.*sin(age*3.45) if asleep else 8.*exp(-8.*(age-6.63))*sin(42.*age)
	front.draw_texture_rect_region(still,Rect2(636.-width*.5+drift,360.-height*.5,width,height),crop)
	var blink:=(1.-smoothstep(2.,2.45,age))+smoothstep(3.18,4.45,age) if asleep else 1.-smoothstep(6.63,6.79,age)
	front.draw_rect(FULL,Color(0,0,0,blink))
