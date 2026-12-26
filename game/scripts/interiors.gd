extends "res://scripts/mesh_art.gd"
## Continuous gestures in public and private rooms. Front faces of doors
## and partitions are drawn by Screens after the actor, before the visitor.
const Run=preload("res://scripts/journey.gd")
const FACE=preload("res://ui/inscription.otf")
const DOOR=Run.Marks.STALL_DOOR
const DOOR_SRC=Run.Marks.STALL_SOURCE
var stage
var run:Run
var props:Dictionary
var people:Dictionary
var t:=0.0
var vx:=0.0
const Late=preload("res://scripts/late_show.gd")
const Audience=preload("res://scripts/audience.gd")
const Projector=preload("res://scripts/projector.gd")
var projector:Projector

func refresh():
	run=stage.run
	props=stage.props
	people=stage.people
	t=run.clock
	vx=run.x
	if stage.on_screen(Run.SEAT,344) and run.slots.holds[Run.Action.SEAT].project:
		if not projector:
			projector=Projector.new()
			# Behind the occupants, in front of the curtain.
			projector.show_behind_parent=true
			add_child(projector)
		projector.show_film(run,stage)
	elif projector:
		projector.queue_free()
		projector=null
	queue_redraw()

func glow(p:Vector2,size:Vector2,col:Color):
	draw_texture_rect(props.glow,Rect2(p-size*.5,size),false,col)

func _draw():
	if run==null:return
	for rule in run.slots.holds.values():
		rule.draw_room(self)

func openness()->float:
	if run.action!=Run.Action.STALL:
		return .0 if run.handoff else .22
	var inside:=run.progress_in(.035,.27)
	var close:=run.progress_in(.71,.46)
	var out:=smoothstep(.0,.44,run.release_progress())*(1-smoothstep(.83,1.28,run.release_progress()))
	return clampf(.22+.78*inside-close+.97*out,0,1)

func toilet():
	var opacity:float=.14*stage.power+.064*cos(t*22)
	for x in [12937,13451]:
		glow(Vector2(x,38),Vector2(563,229),Color(.54,1,.83,opacity))
		glow(Vector2(x,637),Vector2(366,128),Color(.42,.92,.78,opacity*.76))
	var u:=openness()
	glow(Vector2(13072,584),Vector2(324,46),Color(.014,.038,.023,.77))
	draw_rect(DOOR,Color("101b1b"))
	draw_rect(Rect2(12986,181,184,365),Color("192a29"))
	for j in 9:
		draw_line(Vector2(12985,202+j*39),Vector2(13174,202+j*39),Color(.014,.05,.06,.31),1.8)
	glow(Vector2(13077,509),Vector2(197,82),Color(.14,.36,.33,.17))
	if u>.001:
		draw_line(Vector2(12988,176),Vector2(12988,550),Color("484d3a"),3.0)
	if run.action!=Run.Action.STALL or run.age<.63 or run.release_progress()>.63:
		draw_panel(self,u)
	for i in 3:
		var x:=12706+i*277
		var p:=Vector2(x+8,346)
		var safe:=i==1 and run.action!=Run.Action.STALL and not run.handoff
		if i==1: p.x+=u*176
		if i!=1 or run.action!=Run.Action.STALL:
			draw_rect(Rect2(p-Vector2(7,5),Vector2(14,10)),Color("403f37"))
			draw_rect(Rect2(p-Vector2(5,3),Vector2(10,6)),Color("6ed39d") if safe else Color("9a473f"))
		if safe:
			glow(p,Vector2(94,86),Color(.4,1,.63,.49))
			var pos:=Vector2(13084,267)
			draw_rect(Rect2(pos-Vector2(32,18),Vector2(64,36)),Color("21423a"))
			draw_rect(Rect2(pos-Vector2(29,15),Vector2(58,30)),Color("a0bfab"),false)
			draw_string(FACE,pos+Vector2(-30,8),"空室",HORIZONTAL_ALIGNMENT_CENTER,60,22,Color("e4e9c2"))
	if run.action==Run.Action.STALL:
		threshold_light()
		waiting_feet()
	elif run.handoff and vx>=13092 and vx<13600:
		# The pair she wore on the bridge is still planted inside the
		# cubicle. One heel rises a moment after she looks back.
		var age:=run.glances.loafers
		var a:=smoothstep(13092.,13141.,vx)*(.53+.46*smoothstep(.0,.29,age))
		var step:float=stage.window(age,.06,.37,.61,.85)
		glow(Vector2(13080,564),Vector2(215,61),Color(.57,.94,.78,.27*a))
		for i in 2:
			var heel:=Vector2(13052+i*48.,568+3*i)
			ellipse(heel+Vector2(2,1),Vector2(23,4),Color(.012,.006,.009,.95*a))
			sprite(stage.actor.parts.shoe_in,heel+Vector2(3,-3)*step*i,Vector2(43,24),Vector2(.45,.95),-.18*step*i,Color(.88,.97,.93,a))

func threshold_light():
	# A single silhouette crosses the light from the occupied stall.
	# The thin yellow strip comes back when the latch can be opened.
	var dark:=run.progress_in(.89,.63)*(1-smoothstep(Run.STALL_SAFE-.05,Run.STALL_SAFE+.25,run.age))
	var close:=run.progress_in(.28,.57)*(1-smoothstep(.28,.98,run.release_progress()))
	var p:=Vector2(Run.STALL+18,568)
	glow(p,Vector2(228,71),Color(.69,.89,.73,.41*close))
	glow(p,Vector2(288,119),Color(.0,.019,.02,.68*dark*close))
	var safe:=run.progress_in(Run.STALL_SAFE-.01,.25)*close
	if safe>0:
		glow(p,Vector2(257,75),Color(1,.81,.51,.42*safe))
		for k in 8:
			var line:=p+Vector2(sin(231*k+2*t)*8,21+k*9)
			glow(line,Vector2(129+28*sin(k*7.38+t),7),Color(.92,.79,.52,safe*(.20-.018*k)))
	# The washstand mirror sees him leave a beat after he is gone.
	if run.age>4.15:
		var face:=Vector2(12538,292)
		var a:float=stage.window(run.age,4.45,5.3,6.31,6.86)
		var tint:=Color(.48,.65,.56,.78*a)
		var shirt:Texture2D=stage.stranger.shirt
		draw_texture_rect_region(shirt,Rect2(face+Vector2(-36,23),Vector2(72,39)),Rect2(Vector2.ZERO,shirt.get_size()*Vector2(1,.30)),tint)
		sprite(stage.stranger.mask,face,Vector2(63,84),Vector2(.5,.5),.08,tint)

func waiting_feet():
	for j in 2:
		var weight:=run.progress_in(2.24+j*.88,.39)
		var step:=run.progress_in(4.40+j*.73,.54)
		var p:=Vector2(12804+j*551,581)
		var boot:Texture2D=stage.stranger.boot
		var rise:=smoothstep(.05,.22,run.release_progress())
		var toward:=(1-2*j)*(36*step+6*rise)
		# One person in each side stall steps into the light, then
		# both pairs of shoes turn inwards, toward the centre stall.
		for k in 2:
			var move:=run.progress_in(4.14+j*.72+k*.44,.39)
			var foot:=p+Vector2(-18+36*k+toward,-10+6*weight-5*sin(PI*move)+4*k)
			var across:=1-2*j
			var turn:=(1-2*move)*-across
			var alpha:float=weight*(.74+.26*step)
			ellipse(foot,Vector2(29,3),Color(.018,.008,.009,alpha))
			var pants:Texture2D=stage.stranger.pants
			var cuff:=Vector2(foot.x-7*turn-13,549)
			var source:=Rect2(Vector2(0,.65)*pants.get_size(),Vector2(1,.35)*pants.get_size())
			draw_texture_rect_region(pants,Rect2(cuff,Vector2(26,foot.y-556)),source,Color(.48,.53,.46,alpha))
			draw_set_transform(foot,-.14*sin(move*PI)*across,Vector2(signf(turn),1))
			var w:=26+20*absf(turn)
			draw_texture_rect(boot,Rect2(-w*.50,-18,w,19),false,Color(.69,.75,.70,alpha))
			draw_set_transform(Vector2.ZERO)

func draw_panel(target:Node2D,u:float):
	var rect:=DOOR
	rect.size.x*=1.0-u*.958
	rect.position.x=DOOR.end.x-rect.size.x
	var rattle:float=run.slots.holds[Run.Action.STALL].rattle(run)
	rect.position.x+=rattle
	var tint:=Color.WHITE.lerp(Color("57605e"),u)
	target.draw_texture_rect_region(stage.plates[10],rect,DOOR_SRC,tint)
	target.draw_line(rect.position,Vector2(rect.position.x,rect.end.y),Color("778073"),3)
	target.draw_line(Vector2(rect.position.x,rect.end.y),rect.end,Color("493d33"),3)
	if run.action==Run.Action.STALL:
		if u>.71:return
		var clear:=run.progress_in(Run.STALL_SAFE-.01,.12)
		var knob:=rect.position+Vector2(22*(1-u),176)
		var turn:=run.progress_in(1.46,.37)*(1-clear)
		var hot:=Color("a24032").lerp(Color("ffdfa1"),clear)
		target.draw_rect(Rect2(knob-Vector2(20,10),Vector2(13,8)),hot)
		target.draw_texture_rect(props.glow,Rect2(knob-Vector2(83,63),Vector2(145,102)),false,Color(hot,(.36+.33*clear)*(1-u)))
		target.draw_set_transform(knob,turn*.85+rattle*.081,Vector2(1-u,1))
		target.draw_circle(Vector2.ZERO,11,Color("202724"))
		target.draw_circle(Vector2.ZERO,9,Color("595c53"))
		target.draw_circle(Vector2(-2,-2),6,Color("66685d"))
		target.draw_arc(Vector2.ZERO,10,.53,2.73,21,Color("1e2826"),2.1,true)
		target.draw_arc(Vector2.ZERO,9,-2.1,.42,22,Color("cdc7a7"),1.83,true)
		target.draw_line(Vector2(-3,0),Vector2(19,0),Color("1b2922"),7.5,true)
		target.draw_line(Vector2(-3,-1),Vector2(18,-1),Color("928e7c"),3.9,true)
		target.draw_line(Vector2(-1,-2),Vector2(16,-2),Color("dfd6ae"),1.1,true)
		target.draw_set_transform(Vector2.ZERO)

func theater():
	if stage.in_lobby_shot():return
	if stage.on_screen(14224,792):
		glow(Vector2(14245,251),Vector2(243,272),Color(.97,.48,.21,.17*stage.power))
		glow(Vector2(14793,126),Vector2(149,98),Color(.28,.93,.46,.21*stage.power))
		var center:=Vector2(14579,85)
		for i in 2:
			var needle:=Vector2.from_angle(-1.54+(t*.17 if i else -t*.016))*(38.0 if i else 24.0)
			draw_line(center,center+needle,Color("301b19"),1.75,true)
		Late.foyer(self)
	if stage.on_screen(15520,760): auditorium()
	if stage.on_screen(16800,717):
		Late.exit_wall(self)
		var flick:=.18+.062*sin(t*26)
		glow(Vector2(16923,147),Vector2(203,178),Color(.93,.94,1,flick))
		var beam:=PackedVector2Array([Vector2(16928,142),Vector2(16928,156),Vector2(16194,489),Vector2(16194,82)])
		draw_polygon(beam,PackedColorArray([Color(.84,.9,1,flick),Color(.84,.92,1,flick),Color(.64,.68,1,0),Color(.71,.78,1,0)]))
		# The same front row resumes after the side aisle. Both halves
		# share cushion height, pitch and the line of contact on the floor.
		for i in 8:
			var chair:=Vector2(16341+141*i,616)
			if stage.on_screen(chair.x,89):front_chair(chair,Color("82717b"))
		# One patron remains after the film. The other seats are empty.
		if run.triggered.has(Run.Action.SEAT):
			var back:=Vector2(16623,615)
			Audience.seated(self,2,back,Vector2(139,286),0,Color("5e5357"),run.audience_stare())
			if vx>16700 and vx<17120 and run.motion.sight>.65:
				Audience.seated(self,0,Vector2(17046,615),Vector2(139,286),0,Color("858382"),run.audience_stare())

func front_chair(base:Vector2,color:Color):
	glow(base-Vector2(0,6),Vector2(233,34),Color(.011,.012,.02,.91))
	sprite(props.seat,base,Vector2(152,231),Vector2(.5,1),0,color)

func auditorium():
	var in_seat:=run.action==Run.Action.SEAT
	var held:=run.projection_time()
	var u:=run.seat_weight()
	var center:=Vector2(15515,215)
	var lock:=run.audience_stare()
	var flick:=.026*sin(t*27.4)+.018*cos(t*47)
	glow(center,Vector2(901,434),Color(.88,.92,1,(.27+flick)*(1-.78*lock)))
	var shutter:=projector.reel.shutter if projector else 0.0
	var film_frame:=floorf(t*18)
	var area:=Rect2(15194,80,645,279)
	for i in 5:
		var scratch:float=area.position.x+fposmod(53+film_frame*(.5+i*8),638)
		draw_line(Vector2(scratch,80),Vector2(scratch+3,359),Color(.98,.9,.78,.034+.08*pow(sin(i+t*24),8)),.74,true)
	glow(center,Vector2(684,318),Color(.93,.96,1,(.074+shutter*.22)*(1-lock)))
	var rush:=run.lunge() if run.cause=="row" else 0.0
	if rush>0:
		glow(center,Vector2(940,528),Color(.027,.014,.039,rush*.57))
		glow(Vector2(15548,552),Vector2(379,125),Color(.9,.06,.0,.29*rush))
	var impending:=smoothstep(14.9,17.52,held)*(1-smoothstep(0,.46,run.left_seat))
	var lean_in:=impending+.87*rush
	# Front and rear rows have separate parallax and lighting. At first
	# there is an obvious empty path out to the right.
	for j in 10:
		var k:=j-5
		var base:=Vector2(15563+104*k,534)
		sprite(props.seat,base,Vector2(104,158),Vector2(.5,1),0,Color("6b606b"))
		var start:float=[16.26,3.71,10.86,5.31,11.4,13.90,10.65,-1.,-1.,9.22][j]
		# The far seats are already occupied on a quick exit. Leave
		# the seats immediately beside her empty until the film fills them.
		var a:=1.0 if start<0 else arrival(held,start,start+.68)
		if a>.01:
			base.x+=36*signf(k)*(1-a)-9*signf(k)*rush
			base.y+=11*sin(PI*a)
			var tilt:=.038*sin(.88*t+j)*(1-lock)-.14*rush*signf(k)
			if j in [7,8]:
				# Keep the whispering pair together in the side view too.
				var close:=(1.-lock)*(1.-smoothstep(4.19,5.94,held))
				tilt+=(.176+.026*sin(4.*t+j))*close*(1 if j==7 else -1)
			crowd((j+1)%5,base,230+13*sin(j*4.17),a,tilt,Color(.65,.64,.74,smoothstep(.0,.43,a)))
	for j in 9:
		var k:=j-4
		var x:=Run.SEAT-24+141*k
		var base:=Vector2(x,616)
		var color:=Color("f3c6a9") if k==0 else Color("90808a")
		front_chair(base,color)
		if k==0:
			var depth:=smoothstep(.14,1.08,run.film_length)
			var spring:=maxf(0,run.left_seat-.32*depth)
			var bounce:=depth*sin(spring*15)*exp(-spring*3.2)
			draw_texture_rect_region(props.seat,Rect2(x-53,542+u*7-bounce*8,109,31+5*bounce),Rect2(26,125,99,40),color)
			if not in_seat and not run.triggered.has(Run.Action.SEAT):
				glow(Vector2(x,468),Vector2(217,321),Color(.94,.76,.53,.18+.046*sin(t*2.61)))
	# Do not dissolve the audience when she stands. The man finishes the
	# step he has already started. No further seats can fill on release.
	var move:=held
	if run.left_seat>=0 and held>2.81:
		move=minf(3.96 if held<4.63 else 6.26,held+run.left_seat)
	if move>=2.81:neighbor(move,lean_in)
	for j in 7:
		var start:float=[7.56,9.14,11.51,13.1,14.8,15.8,16.52][j]
		var p:float=[-1,-3,2,-2,3,-4,4][j]
		var arrive:=arrival(held,start-.45,start+.33)
		if arrive>.0:
			var dx:=p*141-24+signf(p)*(52*(1-arrive)-lean_in*20)
			crowd([0,4,2,1,3,0,1][j],Vector2(Run.SEAT+dx,615+8*sin(j*21)),291+12*cos(j*2.3),arrive,-(.055+.095*lean_in)*signf(p),Color(.91,.79,.74,smoothstep(.0,.51,arrive)))

func arrival(held:float,start:float,end:float)->float:
	# Once someone has begun to sit, finish settling even on a quick exit.
	if held<=start:return 0
	return smoothstep(start,end,held+maxf(0,run.left_seat))

# Painted eye sockets and shoe centres constrain the sideways gait.
# Two separate shuffles: leave the occupied seat, toe out into the
# aisle, load that leg, drag the other foot in and collapse onto vinyl.
const SHOES:=[Vector2(.258,.747),Vector2(.236,.673),Vector2(.139,.659),Vector2(.31,.56),
	Vector2(.158,.592),Vector2(.112,.888),Vector2(.27,.542),Vector2(.181,.766)]
const WIDTH:=[155.,157.,213.,152.,176.,250.,183.,176.]
func neighbor(held:float,close:float):
	var first:=held<4.63
	var u:=clampf((held-2.81)/1.15 if first else (held-4.63)/1.63,0.,1.)
	var start:=Run.SEAT+(399. if first else 254.)
	var span:=145. if first else 137.
	var lock:=run.audience_stare()
	var lean:=-.043*(0. if first else smoothstep(.44,.95,u))-.105*close
	var tint:=Color("ebcfb6")
	if u<.072 or u>.944:
		var base:=Vector2(start-(span if u>.5 else .0)-13.*close,610)
		var urge:float=stage.window(held,2.35,2.73,2.94,3.13) if first else stage.window(held,4.02,4.44,4.69,4.8)
		if u>.944:urge=.0
		var settle:=sin(PI*smoothstep(.944,1.,u))
		crowd(1,base,302.+3.6*settle,1.,lean-.049*urge*(1.-lock),tint)
		return
	var index:=0
	for change in [[.191,1],[.307,4],[.4,2],[.495,5],[.698,6],[.81,7]]:
		if u>change[0]:index=change[1]
	var img:Texture2D=people["rise"+str(index)]
	var swell:float=stage.window(u,.066,.395,.596,.896)
	var crossing:=smoothstep(.243,.783,u)
	var plant:=smoothstep(.272,.528,u)
	var drag:=smoothstep(.538,.811,u)
	var shoes:=Vector2(-44.-span*(.785*plant+.215*smoothstep(.811,.927,u)),45.-span*drag)
	var lift:=Vector2(24.*sin(PI*plant)+5.*sin(PI*smoothstep(.811,.927,u)),13.*sin(PI*drag))
	var rock:=sin(PI*smoothstep(.048,.953,u))
	var pins:Vector2=SHOES[index]
	var mid:=Vector2(start-span*crossing+7.*sin(TAU*u),610.)
	var size:=Vector2(WIDTH[index],302.+58.*swell)
	var marks:Vector2=Audience.RISING[index]/img.get_size()
	var head:=mid+Vector2(-38.-22.*rock-14.*sin(PI*plant),-266.-51.*swell)
	head.x+=275.*lean-9.*lock-9.*sin(PI*smoothstep(.03,.24,u))
	head.y+=6.*sin(PI*smoothstep(.73,.961,u))-5.*lock+1.3*cos(t*2.4)*(1.-lock)
	var pitch:float=lean-.06*rock+.039*sin(u*TAU)
	var gaze:Vector2=(Audience.target(stage)-head).normalized()
	pitch-=.21*gaze.y*lock
	var col:=PackedColorArray()
	var points:=PackedVector2Array()
	glow(mid,Vector2(210,26),Color(.023,.011,.014,.85))
	for j in 19:
		var v:=j/18.
		var planted:=smoothstep(.495,.932,v)
		var collar:=1.-smoothstep(.18,.5,v)
		for k in 15:
			var z:=k/14.
			var uv:=Vector2(z,v)
			var pos:=mid+size*(uv-Vector2(.5,1.))
			pos.x+=12.*rock-13.*sin(PI*smoothstep(.43,.8,u))
			pos=pos.lerp(head+((uv-marks)*size).rotated(pitch),collar)
			var front:=smoothstep(pins.x+.06,pins.y-.06,z)
			var foot:=Vector2(start+lerpf(shoes.x,shoes.y,front),610.-lerpf(lift.x,lift.y,front))
			foot+=Vector2(z-lerpf(pins.x,pins.y,front),v-1.)*size
			points.append(pos.lerp(foot,planted))
			var light:=tint*Color(.89,.905,.93).lerp(Color.WHITE,z)
			col.append(light.lerp(Color("fff5e4"),lock*.39*collar))
	strip(img,points,col,15)
	if lock>0.:
		draw_set_transform(head,pitch,size/img.get_size())
		Audience.eye(self,Vector2.ZERO,gaze.rotated(-pitch),lock,12.,0.)
		draw_set_transform(Vector2.ZERO)

func crowd(id:int,p:Vector2,h:float,a:float,tilt:float,c:Color):
	var tx:Texture2D=people["crowd"+str(id)]
	var lock:=run.audience_stare()
	var wh:=Vector2(h*tx.get_width()/tx.get_height(),h+27*(1-a)+1.9*cos(2.48*t+id)*(1-lock))
	glow(p,Vector2(h*.71,24),Color(.015,.013,.011,c.a*.79))
	Audience.seated(self,id,p,wh,tilt+.011*sin(2.1*t+p.x)*(1-lock),c,lock)

# Use the exact plate transform on both sides of the actor. Crop each
# sliding panel at the frame instead of squashing the handles.
const GLASS:=Run.Marks.GLASS
func panels(target:CanvasItem,tint:Color):
	var travel:=run.shower_open()*169
	for right in [false,true]:
		var source:=Run.Marks.GLASS_SOURCE
		if right:source.position.x+=248
		source.size.x=232 if right else 248
		var view:=Rect2(GLASS.position.x+(255.75+travel if right else 0),GLASS.position.y,source.size.x*1.03125-travel,GLASS.size.y)
		if not right:source.position.x+=travel/1.03125
		source.size.x-=travel/1.03125
		target.draw_texture_rect_region(stage.plates[15],view,source,tint)

func shower_doors():
	var open:=run.shower_open()
	if open<=0:return
	# The revealed interior has a tiled back wall, a recessed wet floor
	# and a warm edge from the room. Preserve the frame around the glass.
	draw_texture_rect_region(stage.plates[15],GLASS,Rect2(61,122,206,400),Color("8cb7bb"))
	for j in 6:
		draw_line(Vector2(18755,144+j*73),Vector2(19240,144+j*73),Color(.08,.18,.20,.32),1.0)
	for i in 6:
		draw_line(Vector2(18821+i*73,98),Vector2(18821+i*73,509),Color(.08,.2,.22,.28),1.0)
	glow(Vector2(18956,162),Vector2(451,227),Color(.43,.94,.88,.46))
	draw_rect(Rect2(18750,509,487,30),Color(.12,.19,.19,.38))
	draw_line(Vector2(18750,510),Vector2(19237,510),Color(.08,.13,.14,.65),2.5)
	for i in 6:
		var z:=sin(3.95*t+4.51*i)
		glow(Vector2(19013+z*44,512+4*i),Vector2(184,4),Color(.37,.79,.85,.22+.07*z))
	glow(Vector2(19004,540),Vector2(461,38),Color(.76,.92,.85,.35))
	panels(self,Color.WHITE)

const HOTEL_ORIGIN:=Vector2(18700,-5)
const HOTEL_SIZE:=Vector2(1.03125,1.013889)
const SHEETS:=Rect2(692,390,421,173)

# Every seam, wrinkle and highlight scales linearly with the pressure.
# Prepare both states once so only the interpolation runs during the shower.
var cover_base:=PackedVector2Array()
var cover_drop:=PackedVector2Array()
var cover_tint:=PackedColorArray()

func fold_map():
	for j in 15:
		var v:=j/14.0
		for i in 21:
			var u:=i/20.0
			var pos:=SHEETS.position+Vector2(u,v)*SHEETS.size
			var d:=(u-.545)*2
			var broad:=exp(-6.9*d*d)
			var pressure:=broad*exp(-pow((v-.47)/.219,2))
			var edge:=sin(PI*v)*sin(PI*u)
			var seam:=1+cos(d*23-5*v)
			var wrinkle:=sin(d*50-8*v*signf(d))
			var drop:=Vector2(-d*edge*22*broad,edge*(pressure*(21+1.96*seam)+4.2*wrinkle*broad))
			var crease:=(wrinkle*.10+.098*cos(d*27+4*v))*broad
			var shadow:=.38*pressure+.05*broad
			var ridge:=smoothstep(.44,.72,v)*(1-smoothstep(.73,.94,v))
			var value:=1+edge*(crease-shadow+.14*ridge)
			cover_base.append(HOTEL_ORIGIN+pos*HOTEL_SIZE)
			cover_drop.append(drop*HOTEL_SIZE)
			cover_tint.append(Color(value,value,value+.02*pressure))

func sheets(weight:float):
	if weight<=.001:return
	if cover_base.is_empty():fold_map()
	var pts:=PackedVector2Array()
	var tint:=PackedColorArray()
	pts.resize(cover_base.size())
	tint.resize(cover_base.size())
	for i in pts.size():
		pts[i]=cover_base[i]+cover_drop[i]*weight
		tint[i]=Color.WHITE.lerp(cover_tint[i],weight)
	strip(stage.plates[15],pts,tint,21,SHEETS)

func painting(returned:float):
	if returned<=0:return
	var image:Texture2D=people.guest1
	var p:=Vector2(19627,192)
	var paper:=Rect2(p-Vector2(54,52),Vector2(109,104))
	draw_rect(paper,Color(.12,.047,.054,.82*returned))
	# Only the upper part fits under the original mat.
	var crop:=Rect2(1,0,166,159)
	draw_texture_rect_region(image,paper,crop,Color(.69,.52,.43,.94*returned))
	for i in 13:
		var q:=p+Vector2(-49,-48+8*i)
		draw_line(q,q+Vector2(98,1),Color(.19,.05,.07,.22*returned),1.6,true)
	glow(p,Vector2(111,131),Color(.91,.42,.31,.22*returned))

func lamp(x:float,amount:float):
	var p:=Vector2(x,337)
	if amount<1:
		glow(p,Vector2(371,405),Color(.046,.039,.081,(1-amount)*.62))
		var corners:=PackedVector2Array([p+Vector2(-23,-28),p+Vector2(23,-28),p+Vector2(35,27),p+Vector2(-35,27)])
		draw_colored_polygon(corners,Color(.108,.08,.13,.64*(1-amount)))
	glow(p,Vector2(164,129),Color(1,.67,.48,.37*amount))
	glow(p,Vector2(474,453),Color(1,.37,.25,.17*amount))
	glow(p+Vector2(.0,69),Vector2(98,26),Color(1,.65,.32,.26*amount))

# His eyes lift before the robe pulls taut at the knees. While he is
# gone the bed, not his opacity, carries the residue of the movement.
const GUEST_EYES:=[Vector2(.176,.16),Vector2(.397,.117),Vector2(.417,.114),
	Vector2(.197,.142),Vector2(.205,.135),Vector2(.335,.12),Vector2(.357,.128)]
const GUEST_FEET:=[Vector2(.26,.564),Vector2(.23,.68),Vector2(.284,.95),
	Vector2(.312,.569),Vector2(.29,.50),Vector2(.31,.83),Vector2(.238,.928)]
func guest(time:float):
	var shock:=run.aftershock() if run.cause=="room" else .0
	var rise:=smoothstep(.022,.281,shock)
	var dash:=smoothstep(.132,.47,shock)
	var up:=maxf(stage.window(time,.84,1.63,7.24,7.77),smoothstep(.0,.13,shock))
	var head:=maxf(stage.window(time,.71,1.31,7.33,7.78),smoothstep(.0,.086,shock))
	var listen:float=stage.window(time,1.57,2.39,2.64,3.12)*(1.-rise)
	var shift:float=maxf(stage.window(time,3.01,3.78,4.41,5.),stage.window(time,6.85,7.12,7.2,7.49))
	var lean:=maxf(shift,smoothstep(.016,.128,shock))
	var id:=0 if head<.28 else (3 if up<.66 else 1)
	if lean>.48:id=4
	if rise>.29:id=5
	if dash>.24:id=2
	if dash>.622:id=6
	var tex:Texture2D=people["guest"+str(id)]
	var step:=sin(PI*dash)
	var h:=256.+32.*up+84.*rise-8.*step
	var size:=Vector2(h*tex.get_width()/tex.get_height(),h)
	var marks:Vector2=GUEST_EYES[id]
	var pins:Vector2=GUEST_FEET[id]
	var base:=Vector2(19644.,596.)
	var target:Vector2=stage.actor.transform*(stage.actor.shoulder+Vector2(3.,5.))
	var travel:=base.x-target.x-116.
	base+=Vector2(-travel*dash,24.*dash)
	var mid:=Vector2(-35.+12.*up-17.*lean-9.*listen,-218.-45.*head+2.6*sin(t*2.41))
	mid+=Vector2(-2.,-66.)*rise+Vector2(-9.,-8.)*step
	var angle:=.08*(1.-head)-.073*head+.142*listen-.091*rise
	var pivot:=Vector2(0.,2.8*lean-4.*sin(PI*up)+3.*cos(t*2.41))
	var drive:=smoothstep(.15,.33,shock)
	var drag:=smoothstep(.32,.51,shock)
	# The room folds during his crossing. Only the first and last
	# footprints are fixed to the floor. Limit the projection of
	# either leg so the hotel distance never stretches the robe.
	var open:=rise*smoothstep(.0,.82,dash)
	var front:=clampf(travel*(dash-drive),-32.,12.)
	var rear:=clampf(travel*(dash-drag),.0,37.)
	var feet:=Vector2(-21.-16.*up-32.*open+front,17.+14.*up+55.*open+rear)
	var tuck:float=stage.window(time,2.93,3.58,7.28,7.64)*(1.-rise)
	feet.x+=20.*tuck
	feet.y-=17.*tuck
	var reach:=smoothstep(.288,.46,shock)
	var pts:=PackedVector2Array()
	for j in 19:
		var v:=j/18.
		var weight:=smoothstep(.57,.984,v)
		var jaw:=1.-smoothstep(.155,.434,v)
		for i in 15:
			var u:=i/14.
			var uv:=Vector2(u,v)
			var q:=size*(uv-Vector2(.5,1.))+pivot
			q.x+=15.*lean-17.*step-6.*listen
			if id==4:q.x+=8.*smoothstep(.24,.57,v)
			q=q.lerp(mid+(size*(uv-marks)).rotated(angle),jaw)
			var braced:float=smoothstep(.697,.911,u)*stage.window(v,.364,.52,.61,.724)
			if id in [4,5]:
				q.y+=braced*(4.*lean+3.*sin(PI*shift))
			var foot:=smoothstep(pins.x+.057,pins.y-.057,u)
			var lift:=lerpf(18.*sin(PI*drive),29.*sin(PI*drag),foot)
			var planted:=Vector2(lerpf(feet.x,feet.y,foot),-lift)
			planted+=size*(uv-Vector2(lerpf(pins.x,pins.y,foot),1.))
			q=q.lerp(planted,weight)
			if id in [2,6]:
				var fingers:=1.-smoothstep(.074,.41,uv.distance_to(Vector2(.04,.214)))
				var palm:=target-base+(uv-Vector2(.05,.214))*size
				q=q.lerp(palm,reach*fingers)
			pts.append(base+q)
	glow(base,Vector2(166,34),Color(.08,.022,.034,.75))
	strip(tex,pts,PackedColorArray([Color("ddbbaf")]),15)

func hotel():
	if not stage.in_lobby_shot():return
	for n in [[17509,245],[17931,231],[18070,349],[18232,117]]:
		var x:float=n[0]
		if stage.on_screen(x):
			glow(Vector2(x,n[1]),Vector2(311,303),Color(1,.27,.34,(.16+.047*cos(t*2+x))*stage.power))
	if not stage.plates.has(15) or not stage.on_screen(19400,784):return
	var shower:=run.action==Run.Action.BATH
	if shower:shower_doors()
	var time:=run.bed_clock()
	var man:=not run.bed_empty()
	if vx>=Run.BATH and vx<20000 and not shower and not run.triggered.has(Run.Action.BATH) and not run.waiting():man=false
	var freed:=run.leaving_bath>=0
	var warm:float=stage.power
	var cool:=0.0
	var weight:=.87+.027*sin(t*2.41) if man else .0
	if man:
		weight+=.12*stage.window(time,5.13,5.73,6.29,Run.Marks.BED_EMPTY)
		weight-=.12*sin(PI*smoothstep(.89,1.64,time))
		if run.cause=="room":weight*=1.-smoothstep(.07,.264,run.aftershock())
	if shower or freed:
		var empty:=Run.Marks.BED_EMPTY
		var back:=Run.Marks.BED_RETURN
		var hold:=run.shower_cycle()
		var tail:=1-smoothstep(0,1.82,run.leaving_bath)
		var dark:float=stage.window(hold,empty-.22,empty+.02,back-1.13,back-.08)
		cool=tail*stage.window(hold,empty-.05,empty+.33,back-1.33,back+.02)
		warm*=1-.912*dark*tail
		if not man:
			var recoil:=maxf(.0,hold-empty)
			var spring:=.119*sin(13.2*recoil)*exp(-3.2*recoil)
			weight=tail*(.89-.83*smoothstep(empty+.02,empty+1.66,hold)+.79*smoothstep(back-1.13,back,hold)-spring)
	if freed:
		painting(smoothstep(2.15,3.21,run.leaving_bath))
		var warmth:float=stage.window(run.glances.picture,.02,.21,1.3,1.68)
		glow(Vector2(19627,194),Vector2(251,236),Color(1.,.6,.23,.38*warmth))
	sheets(weight)
	if run.cause=="room":
		warm*=1-run.lunge()
		draw_rect(Rect2(19275,0,742,718),Color(.02,.02,.07,.53*run.lunge()))
	if cool>.001:
		glow(Vector2(19624,378),Vector2(901,833),Color(.069,.069,.179,.55*cool))
		glow(Vector2(19627,84),Vector2(623,574),Color(.56,.71,1,.27*cool))
	lamp(19402,warm)
	lamp(19832,warm)
	if man:guest(time)
	# A television flicker briefly lowers the room light. The two sconces
	# remain on, and the darkening never hides the man.
	var blink:=exp(-pow((time-2.6)/.23,2)) if shower and not freed else .0
	draw_rect(Rect2(19276,14,720,582),Color(.08,.02,.12,.26*blink))
	var tv:=Vector2(19960,330)
	glow(tv,Vector2(260,182),Color(.69,.8,1,.22*(1-blink)+.03*sin(18*t)))
	for i in 8:
		var a:=tv+Vector2(-24,cos(i*2.14+46*t)*23)
		draw_line(a,a+Vector2(48,0),Color(.92,.91,1,.17*(1-blink)),1.48)
