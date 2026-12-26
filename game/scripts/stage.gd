extends "res://scripts/mesh_art.gd"
## World layout and camera. ROSE spans both of the first two camera tiles.
const T=preload("res://scripts/terrain.gd")
const Run=preload("res://scripts/journey.gd")
const A=preload("res://scripts/actor.gd")
const S=preload("res://scripts/stranger.gd")
const BENCH:=Run.BENCH
const Pavement=preload("res://scripts/pavement.gd")
const Sumire=preload("res://scripts/sumire.gd")
var parked:=preload("after/yellow_cab.gd").new()
var terminal:=preload("terminal_view.gd").new()
var sumire:=Sumire.new()
const Hall=preload("res://scripts/stairwell.gd")
var hall:Hall
const Visitors=preload("res://scripts/visitors.gd")
const Duet=preload("res://scripts/park_duet.gd")
const Plates=preload("res://scripts/plates.gd")
const WALLS:=[
	"sumire","sumire","alley","crossing","konbini",
	"park_b","park_a","pond","park_d","park_c",
	"wc","cinema_c","cinema_b","cinema_a",
	"hotelhall","hotel","salon_a","salon_b",
	"station","station_b","train","return","rank","shutters","fence"
]
const ORIGIN:=-480.0
const SIGN_FONT=preload("res://ui/inscription.otf")
var run:Run
var stone_bridge:=preload("res://scripts/after/bridge.gd").new()
var drowned:=preload("res://scripts/after/pond.gd").new()
var actor:=A.new()
var bench_actor:=preload("res://scripts/bench_actor.gd").new()
var glass:=preload("res://scripts/looking_glass.gd").new()
var rooms:=preload("res://scripts/rooms.gd").new()
var special:=preload("res://scripts/interiors.gd").new()
var backing:=preload("res://scripts/mesh_art.gd").new()
var masking:=preload("res://scripts/screens.gd").new()
var parallel:=S.new()
var commuter:=S.new()
var runner:=S.new()
var stranger:=S.new()
var props:={}
var plates:={}
var coach:Texture2D
var film_walls:={}
var static_plates:={}
var people:={}
var foreground:=preload("res://scripts/mesh_art.gd").new()
var cx:=0.0
var cy:=0.0
var vx:=0.0
var now:=0.0
var focus:=0.0
var power:=1.0
var dark:=0.0
var cold:=0.0

func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["bench","seat","trunk","trunk_front","branch","bough","leaves","curtain","glow","pool","grad","grain","mist","filmpark","film_a","film_b","taxi0","taxi1","stool","filmnight","filmtaxi","filmrow","strap","sconce","hotel_door","cloaks","lintel","partition","girder","pole","bank","door","key","frock"]:
		props[n]=load("res://art/props/"+n+".png")
	for i in 12: people[i]=load("res://art/people/reach%d.png"%i)
	for name in ["friend0","friend1","friend2","dress","red","hawk0","hawk1","hawk2","hawk3","hawk4","hawk5","hawk6","crowd0","crowd1","crowd2","crowd3","crowd4","rise0","rise1","rise2","rise3","rise4","rise5","rise6","rise7","guest0","guest1","guest2","guest3","guest4","guest5","guest6","hand0","hand1","hand2","hand3","hand4","hand5","rear0","rear1","rear2","rear3","rear4","cross_face","cross_mask","cross_shirt","cross_arm","cross_leg","cross_boot"]:
		people[name]=load("res://art/people/"+name+".png")
	glass.stage=self
	rooms.stage=self
	special.stage=self
	masking.stage=self
	parallel.face=people.cross_face
	parallel.mask=people.cross_mask
	parallel.shirt=people.cross_shirt
	parallel.arm=people.cross_arm
	parallel.pants=people.cross_leg
	parallel.boot=people.cross_boot
	stone_bridge.s=self
	add_child(stone_bridge)
	add_child(parallel)
	add_child(commuter)
	add_child(rooms)
	add_child(glass)
	add_child(special)
	add_child(stranger)
	add_child(backing)
	backing.draw.connect(masking.behind.bind(backing))
	add_child(parked)
	add_child(actor)
	add_child(parked.front_door())
	add_child(masking)
	if run:run.shedding.connect(rooms.drops.capture)
	add_child(runner)
	# Fingers and scarf hang over the rail. The whole torso and every
	# walking character pass behind the same uninterrupted railing.
	add_child(drowned.torso)
	add_child(stone_bridge.front)
	add_child(drowned)
	add_child(foreground)
	foreground.draw.connect(front)

func window(x:float,a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,x)*(1-smoothstep(c,d,x))

func ambient()->float:
	# In fixed rooms both edges matter. Keep the bed, other spectators and
	# the visitor readable behind the reflected pool of light.
	if not run.in_bar() and vx<2375:return .54*(1.-smoothstep(2010,2375,vx))
	if vx>7350 and vx<8270:
		return .38*window(vx,7350,7550,7860,8270)
	if vx>9500 and vx<11300:
		return .12*window(vx,9500,9730,10560,11300)
	if vx>2375 and vx<3540:
		return .26*window(vx,2375,2710,3140,3540)
	# Both sides of the cut must show the same fully lit carriage.
	if run.action in [Run.Action.BOARD,Run.Action.ARRIVE]:
		return 1.21*window(run.age,.28,1.22,1.64,2.89)
	if vx>21100 and vx<22600:
		var glow_back:=window(vx,21420,21990,22389,22600)
		return (.38+run.mirror.pressure()*.28)*glow_back
	return maxf(.28*window(vx,-610,-320,1720,2080),maxf(.73*window(vx,12130,12700,13170,13600),maxf(.77*window(vx,14850,15280,15740,16220),maxf(.91*window(vx,18300,18980,19570,20050),smoothstep(30650,32250,vx)*.86))))

# The dinner insert is opaque at the cut, including on the shorter second night.
# Derive the shot from the run so a retry or a turn cannot reveal the other set.
func in_lobby_shot()->bool:
	return vx>=Run.Lobby.START and (run.action!=Run.Action.DINNER or run.age>=1.)

func dinner_camera(track:float)->float:
	# Ease out of tracking at the exit and pick it back up inside the lobby.
	var lobby:=in_lobby_shot()
	var limit:=Run.Lobby.START - (265. if lobby else 1015.)
	var direction:=1. if lobby else -1.
	var offset:=(track-limit)*direction
	if offset>=220.:return track
	return limit+direction*pow(maxf(0.,offset+220.),2.)/880.

func refresh() -> void:
	now=run.clock
	vx=run.x
	focus=run.motion.sight
	var center:=482.0+96*focus+111*smoothstep(31450,32250,vx)+84*run.running()
	center-=73.*smoothstep(.0,1.,run.terminal.screen)
	center+=112*window(vx,28,301,395,916)
	if vx>2420 and vx<3680:
		# The late reply still needs the man's face at the left edge.
		var call:=window(vx,2490,2790,3420,3680)
		center+=call*(52+focus*(68+maxf(0,vx-run.caller()-518)))
	if vx>21700 and vx<22650:
		center+=88*window(vx,21730,22015,22380,22648)*focus
	if vx>24250 and vx<Run.BOARD:
		center+=85*window(vx,24250,24431,24550,Run.BOARD)*focus
	if run.action==Run.Action.CHASE and run.age>=3.36:center=A.Flight.foot(run.age).x+96*focus
	var approach:=window(vx,11002,Run.ENTRY_X,11750,12000)
	center+=131*approach
	cx=maxf(ORIGIN,vx-center)
	if run.in_bar():
		cx-=173.*smoothstep(1120.,Run.SILL,vx)
	elif vx<T.BOTTOM+200.:
		cx-=221.*(1.-smoothstep(T.LANDING,T.BOTTOM+200.,vx))
		cx=maxf(1112,cx)
	for shot in Run.Marks.SHOTS:
		var bounds:Vector4=shot[0]
		cx=lerpf(cx,shot[1],window(vx,bounds.x,bounds.y,bounds.z,bounds.w))
	if vx>Run.SEAT and vx<Run.Lobby.LIFT:
		cx=dinner_camera(cx)
	if vx>=12000 and vx<=12840:
		cx=lerpf(12052,12320,smoothstep(Run.BASINS,12840,vx))
	# Let the camera descend a little later than the leading foot. On a
	# prompt turn the upper landing and the pursuer's face stay in frame.
	cy=-T.level(vx-135*smoothstep(T.DOWN-84,T.DOWN+260,vx))*T.RISE*.32
	if not run.in_bar() and vx<T.BOTTOM+200.:
		cy=-151.*(1.-smoothstep(T.FIRST-42.,T.BOTTOM+70.,vx))
	if run.mode==Run.Mode.HIT and run.cause in ["bench","late","early","hands"]:
		var strength:=exp(-run.mode_time*7.6)*(.56 if run.cause!="hands" else .91)
		cx+=sin(run.mode_time*95.0)*11.0*strength
		cy+=cos(run.mode_time*64.0)*8.0*strength
	scale=Vector2.ONE
	position=Vector2(-cx,-cy)
	if run.in_bar() and vx>1110.:
		var push:=smoothstep(1110.,Run.SILL,vx)
		var inside:=smoothstep(.0,1.25,run.age) if run.action==Run.Action.BAR_EXIT else .0
		scale*=1.+.13*push+.15*inside
		position=position*scale+Vector2(730,363)*(Vector2.ONE-scale)
	if run.action==Run.Action.STOOL and run.mode==Run.Mode.WALK:
		var push:float=smoothstep(.0,4.,run.mode_time)*(1.-smoothstep(-3.,1.,run.age))
		scale*=1.+.29*push
		position=position*scale+Vector2(434,377)*(Vector2.ONE-scale)+Vector2(89,0)*push
	if run.mode==Run.Mode.DREAM:
		var close:=1.-smoothstep(3.93,6.38,run.mode_time)
		scale*=1.+.46*close
		position=position*scale+Vector2(-cx-49.,370.)*(Vector2.ONE-scale)+Vector2(130,0)*close
	if approach>0:
		var push:=smoothstep(.0,Run.ENTRY_CUT,run.age) if run.entering_park_wc() else 0.
		scale*=1+.15*approach+.39*push
		var door:=Vector2(Run.ENTRY_X+Run.ENTRY_PATH.x-cx,370)
		position=position*scale+door*(Vector2.ONE-scale)-Vector2(69*push,0)
	if run.lobby.choice>=0. and run.lobby.choice<run.Lobby.LEAVE:
		var push:=window(run.lobby.choice,.02,1.86,2.94,run.Lobby.LEAVE)
		scale*=1.+.24*push
		position=position*scale+Vector2(run.Lobby.ROOM_207.get_center().x-cx,452)*(Vector2.ONE-scale)+Vector2(107,0)*push
	if run.left_seat>=0 and run.left_seat<3.66:
		# Hold on the line of faces while the seat springs up. Ease
		# back to the tracking shot as she passes the first spectator.
		var pressure:=window(run.left_seat,.04,.85,1.43,3.66)
		var pivot:=Vector2(Run.SEAT-cx,362)
		scale*=1+.129*pressure
		position=position*scale+pivot*(Vector2.ONE-scale)
	if run.action==Run.Action.STALL:
		# Push in on the bottom edge while his hand tests the lock.
		# A fixed pivot leaves the strip of visible shoes in the frame.
		var inset:=smoothstep(.68,3.12,run.age)*(1-smoothstep(.0,1.19,run.release_progress()))
		var pivot:=Vector2(Run.STALL-cx,540)
		scale*=1+.275*inset
		position=position*scale+pivot*(Vector2.ONE-scale)
	if run.cause in ["bench","gaze","glass","row","room"]:
		var p:=Vector2(vx-cx,356)
		var amount:=.226 if run.cause in ["bench","gaze"] else .142
		if run.cause=="glass":p.x-=118
		if run.cause=="row":p.y=462
		scale*=1+amount*smoothstep(0,.84,run.aftershock())
		position=position*scale+p*(Vector2.ONE-scale)
	var return_to_pond:=run.loss.at_bridge()
	foreground.position.y=98. if return_to_pond else 0.
	if return_to_pond:
		cx=drowned.SUNK-640.
		cy=59.
		scale=Vector2.ONE
		position=Vector2(-cx,-cy)
		vx=drowned.SUNK+233.
	var tile:=floori((cx-ORIGIN)/1280)
	# Keep one preceding and one upcoming plate. No GPU cost proportional
	# to the number of locations, even after a restart from the last train.
	for i in plates.keys():
		if i<tile-1 or i>tile+2: plates.erase(i)
	for i in range(tile-1,tile+3):
		if i>=0 and i<WALLS.size() and i not in plates:
			if film_walls.has(WALLS[i]):
				plates[i]=film_walls[WALLS[i]]
			elif i>0 and WALLS[i]==WALLS[i-1] and plates.has(i-1):
				plates[i]=plates[i-1]
			else: plates[i]=Plates.picture(WALLS[i])
			# Reuse the textures already on screen for the two filmed
			# gestures. Never decode a full backdrop on a cut in the reel.
			if i in [0,2] and run.slots.holds[Run.Action.SEAT].project:
				film_walls[WALLS[i]]=plates[i]
	terminal.prepare(run)
	if vx>1300 and cx<Hall.EDGE+50:
		if hall==null:hall=Hall.new()
	elif hall!=null:hall=null
	if vx>16560:film_walls.clear()
	if vx>22900 and vx<29000:
		if not coach:coach=Plates.picture("coach")
	else:coach=null
	power=1.0-.22*pow(maxf(0.0,sin(now*1.43)),35.0)*(.5+.5*cos(now*27.5))
	dark=smoothstep(28110,Run.DARK,vx)
	cold=window(vx,5870,6250,12300,12700)+window(vx,22250,22660,24000,24550)
	actor.position=Vector2(vx,T.FLOOR-T.level(run.footing())*T.RISE)
	actor.scale=Vector2.ONE*T.SIZE
	if run.action==Run.Action.CHASE:
		actor.position.y=A.Flight.foot(run.age).y
		actor.scale*=A.Flight.zoom(run.age)
	var shade:=0.0
	if run.action==Run.Action.BAR_EXIT:
		var depth:=smoothstep(0.,1.,run.threshold())
		actor.position+=run.recess()*depth
		actor.scale*=1.-(.20 if run.in_bar() else .095)*depth
		shade=.62*depth if run.in_bar() else .27*depth
	if run.entering_park_wc():
		var depth:=smoothstep(0,1,run.threshold())
		actor.position+=Run.ENTRY_PATH*depth
		actor.scale*=1-Run.ENTRY_SHRINK*depth
		shade=.81*smoothstep(.45,1,depth)
	if run.action in [Run.Action.STALL,Run.Action.BATH]:
		var inside:=smoothstep(0,1,run.threshold())
		actor.position=Vector2(run.outside(),T.FLOOR)+run.recess()*inside
		actor.scale*=1-.128*inside
		shade=inside*.06 if run.action==Run.Action.STALL else .91*inside*(1-.84*run.shower_open())
	if run.action==Run.Action.SEAT:
		actor.position.x+=run.seat_slide()
	var warm:=0.0
	for lamp in [-78,199,777,1201,1620,1825,2720,4014,5275,7994,8721,10931,11833,13100,14240,15665,16850,18120,19150,20630,22200,22900,24510,25770,27125,28320]:
		warm=maxf(warm,maxf(0.0,1.0-absf(lamp-vx)/354.0)*power)
	if run.in_terminal():
		warm=.09+.36*window(run.terminal.d,1530,1810,3530,3800)
		cold=.98-warm
	actor.edge_light=warm+.48*dark
	actor.modulate=Color("dad4d8").lerp(Color("fff4e5"),warm)
	if run.in_bar():actor.modulate*=Color("ffede1")
	elif vx<3440:actor.modulate*=Color("bcbfca").lerp(Color("ffede1"),smoothstep(2270.,2550.,vx))
	if vx>13320. and vx<13880.:
		var bounce:=Color("93bdab").lerp(Color("f99378"),smoothstep(13485.,13669.,vx))
		actor.modulate=actor.modulate.lerp(bounce,.42*window(vx,13320.,13553.,13655.,13880.))
	if vx>19752. and vx<20275.:
		actor.modulate=actor.modulate.lerp(Color("f4eddd"),.6*window(vx,19752.,19976.,20113.,20275.))
	actor.modulate=actor.modulate.lerp(Color("d4e3fd"),cold*.46)
	actor.modulate=actor.modulate.lerp(Color("fff2de"),dark*.6)
	if shade>0: actor.modulate=actor.modulate.lerp(Color("091521"),shade)
	actor.fallen=smoothstep(0,.32,run.aftershock())
	if run.cause=="row":actor.fallen*=.39
	if run.cause=="bench":actor.fallen*=.28
	if run.cause=="glass":
		# The one in the glass keeps the colour and the clothes.
		actor.fallen*=.48
		actor.modulate.a*=1-.97*smoothstep(.36,1.13,run.aftershock())
	parked.parked(run)
	if run.cause=="cab":
		var t:=run.loss.time
		var step:=smoothstep(.01,.6,t)
		actor.position.x+=step*(run.terminal.DOOR-run.terminal.d+17.)
		actor.position.y-=27.*step+6.*sin(step*PI)
		actor.scale*=1.-.085*step
		actor.modulate=Color("e3d6cb").lerp(Color("876449"),step)
		actor.modulate.a=1.-smoothstep(.68,.8,t)
	actor.act(run)
	actor.visible=not Visitors.at_board(run.lobby.choice)
	population()
	stone_bridge.refresh(return_to_pond)
	drowned.refresh(run.loss)
	for layer in [backing,masking,rooms,special]:layer.visible=not return_to_pond
	if return_to_pond:
		actor.hide()
		stranger.hide()
	rooms.refresh()
	glass.refresh()
	special.refresh()
	masking.refresh()
	backing.queue_redraw()
	queue_redraw()
	foreground.queue_redraw()

func population():
	# The man on the far platform is almost perfectly in step. He stops
	# when she does. The passing coach takes him out of the picture.
	parallel.visible=run.mirror.passed and vx>22100 and vx<24000 and run.train_time<1.24
	if parallel.visible:
		var across:=run.commuter_x()
		parallel.position=Vector2(across,462)
		parallel.scale=Vector2(.463,.463)
		parallel.phase=run.motion.clock*.015+T.phase(vx)*PI+.46
		parallel.stride=run.motion.walk
		var wave:=run.thoughts.platform_wave
		parallel.grasp=window(wave,.18,.56,1.32,1.77) if run.thoughts.again else 0.
		parallel.handle=Vector2(-80+12*sin(9*wave),-383)
		if run.thoughts.again and not run.gaze_side:
			parallel.position.x=minf(across,22958.)
			parallel.stride*=1.-smoothstep(22914.,22958.,across)
			parallel.phase=run.motion.clock*.015+T.phase(minf(vx,23081.))*PI+.46
		parallel.stare=1. if run.gaze_side else run.motion.sight if run.sees_commuter() else 0.
		parallel.time=now
		parallel.modulate=Color(1.5,1.53,1.62,window(across,22620,22720,23748,24031)*smoothstep(22100,22270,vx)*run.mirror.door())
		parallel.queue_redraw()
	# The commuters ignore the player. The walkers cross separately,
	# behind the taxi and under the red lights before the park.
	commuter.visible=vx>2260 and vx<5430
	if commuter.visible:
		var crossing:=fposmod(now*99.0+650,1700)
		var opacity:=window(crossing,82,329,1291,1598)
		commuter.position=Vector2(4820-crossing,503)
		commuter.scale=Vector2(-.432,.43)
		commuter.phase=PI*crossing/55
		commuter.stride=.92
		commuter.time=now
		commuter.modulate=Color(.77,.62,.69,opacity)
		commuter.queue_redraw()
		if vx<4140:
			var passage:=fposmod(now*120.0+143,1580)
			parallel.visible=true
			parallel.position=Vector2(2210+passage,557)
			parallel.scale=Vector2(.594,.614)
			parallel.phase=PI*passage/77
			parallel.stride=.98
			parallel.stare=.0
			parallel.time=now
			parallel.modulate=Color(.61,.48,.52,window(passage,312,456,1278,1521)*.93)
			parallel.queue_redraw()
	stranger.visible=run.shade_opacity>.001
	if stranger.visible:
		stranger.follow(run.shade_x,run.shade_recoil)
		stranger.stare=run.shade_front
		stranger.time=now
		stranger.recoil=run.shade_recoil
		var gaze:=run.beat("gaze")
		stranger.withdraw=smoothstep(.43,1.08,gaze.t-gaze.stop) if gaze.resolved else 0.
		stranger.reaching=smoothstep(1.25,3.02,gaze.t)*(1-run.shade_recoil)*(1-.8*run.shade_front)
		stranger.modulate=Color(1.38,1.38,1.27,run.shade_opacity)
		stranger.grasp=smoothstep(.0,.28,run.aftershock()) if run.cause=="gaze" else .0
		stranger.handle=(actor.position+actor.shoulder*actor.scale+Vector2(-2,10)-stranger.position)/stranger.scale
		stranger.grip_in_front=run.cause=="gaze"
		stranger.queue_redraw()
	# The visitor walks across the foreground. Both trouser cuffs are in
	# front of the gap when the journey clock changes shoes.
	var stall:=run.action==Run.Action.STALL
	runner.visible=vx>=12445 and vx<13350 and (stall or not run.handoff)
	if runner.visible:
		var u:=run.age if stall else -.5
		var x:=run.stall_x()
		var looking:=window(u,.72,1.31,1.92,2.27)
		var mask:=window(u,2.29,2.62,2.94,3.29)
		runner.position=Vector2(x-33+mask*6,651)
		var leap:=run.lunge()
		# After he crosses her door he has to turn back to catch her.
		# Don't slide a full figure through the player to stage the hit.
		var behind:=stall and u>=Run.SWITCH_SHOES+.06 and leap>0
		var side:=-1 if behind else 1
		if leap>0:
			runner.position.x=lerpf(runner.position.x,actor.position.x+side*197,leap)
		var turned:=behind and leap>.24
		runner.scale=Vector2(1.28 if turned else -1.28,1.21)
		runner.phase=(x-Run.STALL)/47.0+1.56
		runner.stride=(1-.91*looking)*(1-.86*leap)
		# First the handle, then a cocked head. He holds his breath until
		# the last rattle and withdraws his shoulder before his hand.
		var check:=window(u,.91,1.35,1.989,2.34)
		runner.listen=window(u,1.18,1.62,1.83,2.11)*(1.-leap)
		runner.stare=maxf(check*(1-leap),window(leap,0,.19,.32,.53) if behind else .0)
		runner.time=now
		runner.reaching=lerpf(.85*looking,.774,leap)
		runner.mask_feet=mask*(1-leap)
		runner.grasp=window(u,.73,1.48,2.01,2.42)*(1-leap)
		var handle:Vector2=run.slots.holds[Run.Action.STALL].lock_pos(run)
		if leap>.34:
			runner.grasp=smoothstep(.34,.89,leap)
			handle=actor.position+actor.shoulder*actor.scale+Vector2(22*side,15)
		runner.handle=(handle-runner.position)/runner.scale
		runner.modulate=Color(.91,.91,.98,smoothstep(12445,12675,vx))
		runner.queue_redraw()

func _draw() -> void:
	if run==null:return
	if dark>.0: draw_rect(Rect2(cx-40,-10,1360,750),Color.BLACK)
	if dark>=1: return
	if run.in_bar():
		sumire.paint(self,plates[1])
		return
	if run.in_terminal():
		terminal.paint(self)
		if cx+1280>28940.:plate(plates[23],28960.,23)
		return
	if vx>=Run.HOME and plates.has(22):terminal.paint(self)
	for i in range(2,WALLS.size()):
		if vx>=Run.HOME and i<23:continue
		if i in plates:
			if (i==14 and not in_lobby_shot()) or (i==13 and in_lobby_shot()):continue
			var px:=ORIGIN+1280*i
			if on_screen(px+640,680):
				plate(plates[i],px,i)
				if i==14:hotel_sign(Vector2(px+516,154))
				if i==16:salon_name(Vector2(px+638,127))
	if plates.has(3) and on_screen(4000,930):Pavement.street(self)
	if vx>5090 and vx<12000:Pavement.park(self)
	if on_screen(Run.Lobby.START,110):dinner_walls()
	if in_lobby_shot() and vx<Run.Lobby.ROOM:Visitors.lobby(self,run)
	if hall!=null:
		if cy<0:
			# Reflect the top strip into the headroom above the street.
			draw_set_transform(Vector2(0,-5),0,Vector2(1,-1))
			draw_texture_rect_region(plates[2],Rect2(2410,0,945,160),Rect2(339,0,916,158),Color("989399"))
			draw_set_transform(Vector2.ZERO)
		hall.paint(self,now,power)
	if vx>5090 and vx<12000:park()
	if parallel.visible and vx>22100 and vx<24000:
		var light:=parallel.modulate.a
		glow(parallel.position-Vector2(0,131),Vector2(288,333),Color(.65,.81,.91,.39*light))

# Each shot sees its own end wall. Keep both wall extensions behind the actor.
func dinner_walls():
	var x:=Run.Lobby.START
	if in_lobby_shot():
		# Continue the reception counter in shadow up to the entrance lamp.
		draw_set_transform(Vector2(x+30,0),0.,Vector2(-1.,1.))
		var shadow:=Color("b4a6b0")
		var fade:=Color(shadow,0.)
		var join:=PackedVector2Array([Vector2(-72,-5),Vector2(0,-5),Vector2(-72,725),Vector2(0,725)])
		strip(plates[14],join,PackedColorArray([fade,shadow,fade,shadow]),2,Rect2(0,0,48,720))
		draw_texture_rect_region(plates[14],Rect2(0,-5,316,730),Rect2(48,0,292,720),shadow)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(props.grad,Rect2(x-280,-5,310,730),false,Color(.04,.015,.027,.88))
	else:
		# A second identical fire door on the opposite side of the auditorium.
		var edge:=PackedVector2Array([Vector2(x-68,-5),Vector2(x-12,-5),Vector2(x-68,725),Vector2(x-12,725)])
		var clear:=Color(1,1,1,0)
		strip(plates[13],edge,PackedColorArray([clear,Color.WHITE,clear,Color.WHITE]),2,Rect2(0,0,54,720))
		draw_texture_rect_region(plates[13],Rect2(x-12,-5,294,730),Rect2(54,0,286,720))
		draw_texture_rect_region(plates[12],Rect2(x+28,130,78,39),Rect2(48,234,59,30))
		glow(Vector2(x+67,149),Vector2(215,143),Color(.25,.89,.55,.19*power))

# Lettering belongs to the wall, behind visitors, reflections and door frames.
func hotel_sign(center:Vector2):
	const NAME:="ホテル白鳥苑"
	glow(center,Vector2(342,91),Color(.96,.46,.34,.19))
	for side in [-1,1]:
		draw_line(center+Vector2(side*115,0),center+Vector2(side*149,0),Color("dcb383"),1.5,true)
		draw_circle(center+Vector2(side*110,0),2.4,Color("f6d998"))
	var base:=center+Vector2(-108,11)
	draw_string(SIGN_FONT,base+Vector2(2,3),NAME,HORIZONTAL_ALIGNMENT_CENTER,216,32,Color("301318"))
	draw_string(SIGN_FONT,base,NAME,HORIZONTAL_ALIGNMENT_CENTER,216,32,Color("ffdfac"))

func salon_name(center:Vector2):
	var plaque:=Rect2(center-Vector2(123,31),Vector2(246,62))
	draw_rect(Rect2(plaque.position+Vector2(2,4),plaque.size),Color("38232985"))
	draw_rect(plaque,Color("62424a"))
	draw_rect(plaque.grow(-2),Color("e2cabe"))
	draw_rect(plaque.grow(-6),Color("97576b"),false,1.2)
	for side in [-1,1]:
		var pin:=center+Vector2(side*103,0)
		draw_circle(pin,3.2,Color("754633"))
		draw_circle(pin-Vector2.ONE,1.6,Color("ffdca5"))
	draw_string(SIGN_FONT,center+Vector2(-94,10),"すみれの部屋",HORIZONTAL_ALIGNMENT_CENTER,188,28,Color("603346"))

func plate(tex:Texture2D,px:float,index:int) -> void:
	# Rigid rooms have exactly the same feathered seam. Keep it in
	# local coordinates. Trees and the final road deform every frame.
	var still:=(index<5 or index>9) and index<22
	var key:=21 if index==21 else 1
	if still and static_plates.has(key):
		var mesh:Array=static_plates[key]
		draw_set_transform(Vector2(px,0))
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),mesh[0],mesh[1],mesh[2],mesh[3],[],[],tex.get_rid())
		draw_set_transform(Vector2.ZERO)
		return
	var p:=PackedVector2Array()
	var c:=PackedColorArray()
	var uv:=PackedVector2Array()
	var ids:=PackedInt32Array()
	for j in 16:
		var t:=j/15.0
		var tree:=index>=5 and index<=9
		var dx:=(1.0-smoothstep(0.0,.31,t))*sin(now*.82+j*.78)*2.9 if tree else .0
		var l:=-16.0+3.6*sin(j*2.3)
		var edges:=[l,28.0,1252.0,1300.0]
		for k in 4:
			var x:float=edges[k]
			var y:=t*730.0-5.0
			if index in [6,7,8]:y=t*796.0-69.0
			# Align the back edge of the paving behind each tree.
			if index==5:y+=11.*smoothstep(.46,.75,t)*(1.-smoothstep(.83,1.,t))
			if index==9:y+=18.*smoothstep(.51,.75,t)*(1.-smoothstep(.83,1.,t))*(1.-smoothstep(30.,910.,x))
			p.append(Vector2(x+dx,y))
			var u:=(x+20)/1320
			# Distant apartments move more slowly than the bank. Hold
			# the tree seams and walkable ground in world space.
			if index in [5,6,7,8] and k in [1,2]:
				var depth:float=[.34,.18,1.0,.22][index-5]
				var drift:=clampf((cx+640-(px+640))*.032,-26,26)
				u-=depth*drift*(1.0-smoothstep(.25,.72,t))/1320
			uv.append(Vector2(1.0-u if index==21 else u,t))
			var alpha:=0.0 if k==0 else 1.0
			var tint:=Color.WHITE
			if index==22: tint=Color("b8c6e5")
			if index>=22:
				# From the platform to the last lamp the sky goes first.
				# The road retains specular highlights for a few more steps.
				var sky:=smoothstep(28130,30740,vx)
				var face:=smoothstep(29033,31380,vx)
				var road:=smoothstep(30035,Run.DARK,vx)
				var loss:=lerpf(lerpf(sky,face,smoothstep(.22,.54,t)),road,smoothstep(.71,.89,t))
				tint*=Color(1-loss,1-loss*.98,1-loss*.92)
				alpha*=1-smoothstep(30980,Run.DARK,vx)
			c.append(Color(tint,alpha))
			var a:int=j*4+k
			if k<3 and j<15: ids.append_array([a,a+1,a+4,a+4,a+1,a+5])
	if still:static_plates[key]=[ids,p,c,uv]
	draw_set_transform(Vector2(px,0))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),ids,p,c,uv,[],[],tex.get_rid())
	draw_set_transform(Vector2.ZERO)


func on_screen(x: float, margin := 230.0) -> bool:
	return x>cx-margin and x<cx+1280+margin

func glow(where: Vector2, size: Vector2, tint: Color, kind := "glow") -> void:
	draw_texture_rect(props[kind],Rect2(where-size*.5,size),false,tint)

func park():
	for x in [7200,8480,9760,11040]:
		if on_screen(x):
			sprite(props.trunk,Vector2(x-20,580),Vector2(360,681),Vector2(.44,1),.045,Color("77767b"))
	if vx>7750 and on_screen(Duet.X,104.):
		Duet.park(self,now,smoothstep(7750.,7980.,vx),run.thoughts.again,run.thoughts.glance)
	if on_screen(6000):
		glow(Vector2(6000,321),Vector2(391,438),Color(.65,.85,1,.13*power))
		glow(Vector2(6000,619),Vector2(367,137),Color(.6,.79,1,.13*power))
	if on_screen(6734):
		# The first visitor sits closer to the map, beyond the path.
		glow(Vector2(6754,554),Vector2(347,24),Color(.02,.026,.04,.85))
		sprite(props.bench,Vector2(6754,555),Vector2(269,181),Vector2(.5,1),0,Color("9698ac"))
		Visitors.watcher(self,vx,now)
	if on_screen(11954):
		var t:=fposmod(now*.74,1.0)
		var y:=441+19*t*t
		ellipse(Vector2(11954,y),Vector2(1.5,3.0),Color("97b2baca"))
		glow(Vector2(11954,460),Vector2(21,4),Color(.86,.94,1,.62*(1-smoothstep(0,.19,t))))
	for lamp in [[8068,69],[9890,64],[11236,103]]:
		if on_screen(lamp[0]):streetlight(lamp[0],lamp[1],power)
	if on_screen(BENCH,580):
		bench(BENCH)
		run.slots.park.bench.draw_actor(self,run.beat("bench"))
	if on_screen(9170,660):
		for i in 24:
			var w:=sin(i*4.51+now*2.34)
			glow(Vector2(9250+w*22,355+i*3),Vector2(88+47*w,2+i%4),Color(.67,.82,.96,.24+.12*w))
		glow(Vector2(9268,143),Vector2(275,271),Color(.96,.91,.65,.11))
		# A further shadow walks on the far side of the pond, then
		# remains in the water for a moment after its owner has gone.
		var glimpse:=window(vx,8600,8760,8990,9270)
		var other:=window(vx,8690,8820,9250,9500)
		var px:=8795+(vx-8560)*.40
		var tint:=Color(.32,.33,.43,glimpse)
		sprite(people.hawk2,Vector2(px,345),Vector2(18,61),Vector2(.5,1),.04*sin(now*4.8),tint)
		for i in 7:
			var y:=346+i*10.0
			draw_texture_rect_region(people.hawk2,Rect2(px-9+sin(i*2+now*2.17)*3,y,18,-9),Rect2(0,i*64,138,64),Color(.08,.1,.11,.77*other))
	if run.shade_opacity>0 and not run.loss.at_bridge():
		var other:=Vector2(run.shade_x,T.FLOOR+T.height(run.shade_x))
		# A second pool of light moves down the treads. The wet
		# silhouette is readable in the periphery even with sound off.
		var behind:=run.shade_opacity*(1-.84*focus)
		glow(other-Vector2(0,192),Vector2(319,549),Color(.55,.73,.94,.72*behind))
		glow(other,Vector2(217,54),Color(.62,.86,1,.25*behind))
		for i in 3:
			var k:=floori(T.phase(run.shade_x))
			var foot:=T.anchor(k-i)
			var age:=T.phase(run.shade_x)-k+i
			var point:=Vector2(foot,T.FLOOR+T.height(foot)+2)
			var a:=run.shade_opacity*(1-smoothstep(.18,2.75,age))
			ellipse(point,Vector2(16+4*age,2.5),Color(.027,.042,.048,a))
			draw_set_transform(point,.0,Vector2(1,.16))
			draw_arc(Vector2.ZERO,14+age*27,0,TAU,22,Color(.73,.88,1,.61*a),1.9,true)
			draw_set_transform(Vector2.ZERO)
	if on_screen(10534,480):swing(10534)
	if on_screen(11680):
		# Keep the enamel sign legible through the push-in. Borrow the
		# concrete next to the sign for its worn surface.
		var sign_box:=Rect2(11610,152,166,46)
		draw_rect(sign_box,Color("ad9f95"))
		draw_texture_rect_region(plates[9],sign_box,Rect2(790,156,155,42),Color(1,1,1,.5))
		draw_rect(sign_box,Color("514949"),1.6)
		draw_string(SIGN_FONT,Vector2(11610,180),"ト イ レ",HORIZONTAL_ALIGNMENT_CENTER,166,26,Color("211c21"))
		draw_string(SIGN_FONT,Vector2(11610,194),"PUBLIC TOILET",HORIZONTAL_ALIGNMENT_CENTER,166,12,Color("312a26"))
		for dx in [11616,11770]:
			for dy in [158,192]:draw_circle(Vector2(dx,dy),1.5,Color("544d47"))
		var light:=smoothstep(11397,11445,vx)
		if run.entering_park_wc():
			light*=1-.72*window(run.age,1.29,1.34,1.37,1.42)-run.entry_dim()
			var feet:=actor.position
			glow(feet+Vector2(-14,21),Vector2(113,80),Color(.009,.008,.022,.8),"pool")
		glow(Vector2(11680,363),Vector2(423,510),Color(.014,.029,.032,.86*(1-light)),"pool")
		glow(Vector2(11680,255),Vector2(428,231),Color(.83,1,.7,.26*light*power))
	for k in range(-1,4):
		var x:float=floorf((cx-now*12)/638.0)*638+638*k+now*12
		if x>5550 and x<12400:
			draw_texture_rect(props.mist,Rect2(x,439+23*sin(now*.39),640,181),false,Color(.66,.78,.79,.075))


func streetlight(x:float, y:float, intensity:float) -> void:
	var p := Vector2(x,y)
	var fleck := 0.016*sin(now*5.79+x)
	if intensity<0.99:
		glow(p,Vector2(520,524),Color(.005,.013,.014,(1.0-intensity)*.99),"pool")
		glow(Vector2(x,604),Vector2(367,210),Color(.025,.035,.045,(1.0-intensity)*.84),"pool")
	glow(p,Vector2(387,345),Color(.72,.88,1,(.165+fleck)*intensity))
	glow(Vector2(x,593),Vector2(617,215),Color(.62,.82,1,.08*intensity))
	for i in 7:
		var ripple := sin(i*46.5+now*2.2)
		var pt:=Vector2(x+sin(i*2.31)*31,562+i*13.8)
		glow(pt,Vector2(75+ripple*49,6),Color(.7,.86,1,intensity*(.24+.13*ripple)))
	for k in 4:
		var f:=now*(1.34+k*.15)+x+k*5.41
		var a:=p+Vector2(66*sin(f)+22*cos(f*3.3),28+57*cos(f*.8)+11*sin(f*2.0))
		var span := 2.1+1.9*sin(now*33+k)*sin(f)
		for side in [-1,1]:
			draw_line(a,a+Vector2(span*side,-2.55),Color(1,.81,.57,.82*intensity),1.65,true)

func bench(x: float) -> void:
	glow(Vector2(x,584),Vector2(469,35),Color(.045,.023,.027,.97))
	sprite(props.bench,Vector2(x,584),Vector2(338,227),Vector2(.5,1))

func seat(x: float) -> void:
	glow(Vector2(x,584),Vector2(182,27),Color(.034,.018,.02,.92))
	sprite(props.seat,Vector2(x,584),Vector2(122,186),Vector2(.5,1))

func reader(x:float,base:float,h:float,lit:=1.0,amount:=1.0):
	# He has the same coat as the one on the bench, but the hands
	# stay on the telephone. Only his screen lights up.
	var p:=Vector2(x,base)
	var light:=(.92+.07*sin(now*3.8)+.06*sin(now*10.3))*lit*amount
	var scr:=p+Vector2(-h*.106,-h*.628)
	glow(p,Vector2(h*.8,27),Color(.02,.01,.01,.9*amount))
	sprite(people[7],p,Vector2(h*.649,h+1.3*sin(now*2.3)),Vector2(.5,1),0,Color(Color("c4bdbe").lerp(Color("5f5d62"),1-lit),amount))
	glow(scr-Vector2(0,21),Vector2(115,133),Color(.42,.71,1,.61*light))
	glow(scr-Vector2(3,49),Vector2(49,45),Color(.54,.83,1,.48*light))
	glow(scr,Vector2(48,18),Color(.76,.91,1,.88*light))
	draw_line(scr-Vector2(9,1),scr+Vector2(13,2),Color(.72,.92,1,light),3.8,true)

func swing_reflection(bob:Vector2,width:float,t:float):
	# Only the puddle remembers the reader on the bench. The reflection
	# touches the pavement at the shoes, then breaks up from the head.
	var weight:=window(t,.09,.52,1.23,1.84)
	if weight<=0:return
	var edge:=566.+.25*(bob.y-490)
	var h:=74.+.48*width
	var p:=Vector2(bob.x,edge)
	var colors:=PackedColorArray()
	var points:=PackedVector2Array()
	glow(p+Vector2(0,h*.53),Vector2(310,h*1.58),Color(.28,.42,.57,.68*weight),"pool")
	for i in 43:
		var z:=i/42.
		var ripple:=sin(47*z+6.7*t)+.72*sin(144*z-13*t)
		var blur:=.53+1.12*(1-z)+14*smoothstep(1.12,1.84,t)
		var q:=p+Vector2(blur*ripple,h*(1-z))
		var tint:=Color(1.11,1.3,1.51,weight*(.86+.07*ripple)*smoothstep(0,.09,z))
		for s in [-1,1]:
			points.append(q+Vector2(s*width*(.94-.11*z),.63*s*ripple))
			colors.append(tint)
	strip(people[7],points,colors)
	var screen:=p+Vector2(-.28*width,h*.62)
	var light:=window(t,.22,.6,1.,1.34)
	glow(screen+Vector2(4,10),Vector2(77,53),Color(.46,.74,1,.55*light))
	for i in 3:
		var d:=Vector2(2*sin(11*t+i),i*3.8)
		draw_line(screen+d-Vector2(9-i,0),screen+d+Vector2(8-i,0),Color(.7,.89,1,light*(.93-.35*i)),2.1)

func swing(x:float):
	var t:=run.swing_age
	for s in [-1,1]:
		var a:=Vector2(x+s*152,222)
		for b in [-1,1]:
			var foot:=a+Vector2(58*b,339)
			draw_line(a,foot,Color("231919"),14,true)
			draw_line(a,foot,Color("583731"),10,true)
			draw_line(a-Vector2(4,0),foot-Vector2(4,0),Color("91654a"),1.7,true)
	var crossbar:=Vector2(x,225)
	sprite(props.grain,crossbar,Vector2(321,13),Vector2(.5,.5),0,Color("bb9a82"))
	for i in 2:
		var center:=x-66+i*137
		var theta := 0.066*sin(now*2.4+2.1*i)
		if i==0 and t>0:
			theta-=1.05*sin(t*PI*.53)*exp(-maxf(t-1.03,0)*1.55)
		var rush:=smoothstep(0,.13,t)*(1.0-smoothstep(1.24,1.79,t)) if i==0 else 0.0
		var flash:=rush*(.54+.46*pow(cos(6.4*t),2))
		var bob:=Vector2(center-26*sin(theta),225+244*cos(theta*.62)+105*absf(theta))
		var width:=46.0+42.0*absf(theta)
		glow(Vector2(bob.x,519+95*rush),Vector2(212+111*rush,94+31*rush),Color(.042,.012,.017,.77*rush),"pool")
		if i==0:
			var echo:=run.glances.pool
			swing_reflection(bob,width+19.*window(echo,.0,.36,1.43,1.84),echo if echo>=0. else t)
		for j in [-1,1]:
			var a := Vector2(center+45*j,226)
			var end:=bob+Vector2(width*j,3*sin(theta)*j)
			draw_line(a,end,Color("191315"),5,true)
			draw_dashed_line(a,end,Color("998064"),1.8,3.5)
			draw_circle(a,6,Color("574337"))
			if rush>0:
				var dot:=a.lerp(end,fposmod(.23*t+.11*j+.32,1.0))
				glow(dot,Vector2(39,66),Color(.96,.69,.41,.59*flash))
				draw_dashed_line(a,end,Color(.96,.84,.66,flash),2.25,5.2)
		var seat_box:=Vector2(width*2+9,16+18*absf(theta))
		var tilt:=theta*.068
		sprite(props.grain,bob,seat_box,Vector2(.5,.5),tilt,Color("a9816c").lerp(Color("ffd2a4"),rush*.81))
		draw_line(bob+Vector2(-width,-seat_box.y*.43).rotated(tilt),bob+Vector2(width,-seat_box.y*.43).rotated(tilt),Color(1,.77,.5,.16+.65*flash),2,true)
		if i==0 and t>1.1 and t<2.3:
			# The empty seat cuts through petals on the path.
			for j in 9:
				var z:float=clampf((t-1.1)*(.78+.043*j),0,1)
				var p:=Vector2(x-56+(23+17*j)*sin(j*1.7)*z,606-(84+j*11)*sin(z*PI)*.75)
				draw_line(p,p+Vector2(5.5*cos(j+7*z),5.3*sin(j+9*z)),Color(.98,.68,.62,(1-z)*.93),2.9,true)
		glow(Vector2(bob.x,564+absf(theta)*51),Vector2(177+absf(theta)*70,23),Color(.05,.04,.06,.95))

func front() -> void:
	if vx>5150 and vx<12000:
		for i in 56:
			var v:=float(i)
			var z:=fposmod(i*0.735,1.0)
			var t:=now*(.91+z*.29)+i*34
			var x:=fposmod(i*547.67+now*13.0-cx*(.93+.25*z),1440)-80+cx
			if x<5900 or x>12390: continue
			var point:=Vector2(x+41.0*sin(t*.74),fposmod(41.0*t,718)-62)
			var direction:=Vector2(cos(t*2.5)*4.1,sin(t*1.8)*4.7)
			foreground.draw_line(point,point+direction,Color(.99,.67,.64,.27+.58*z),1.6+1.94*z,true)
		for i in range(-1,6):
			var id := floori(cx*1.19/463.0)+i
			var x := id*463.0-cx*.19
			var y := 729.0+21*sin(id*7.3)
			if x<5800 or x>12400: continue
			var size := 320.0 + 70.0*cos(id*3.7)
			# The leaf painting is a crop. Bend the cut ends down below
			# the frame so they don't slide over the path as vertical bars.
			var colors:=PackedColorArray()
			var pts:=PackedVector2Array()
			var low:=window(x,9860,10300,10730,11080)
			for j in 2:
				for k in 7:
					var u:=k/6.
					var end:=pow(2*u-1,4.)
					pts.append(Vector2((u-.5)*size,-95+sin(id*2.5)*18+160*j+end*85+low*47))
					colors.append(Color(.64,.64,.68,.92*(1-end)))
			foreground.draw_set_transform(Vector2(x,y),sin(now*.76+id)*.028)
			foreground.strip(props.leaves,pts,colors,7)
		foreground.draw_set_transform(Vector2.ZERO)
