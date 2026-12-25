extends "res://scripts/mesh_art.gd"
## Objects that travel in front of the story. Nothing in this file advances
## the simulation. The same masked frame can be redrawn after tab recovery.
const Run=preload("res://scripts/journey.gd")
const A=Run.Action
var stage
var bark_shadow:=preload("res://scripts/actor.gd").new()
var run:Run
var props:Dictionary
var people:Dictionary
var paper:Dictionary
var t:=0.0
var x:=0.0
var cx:=0.0

func _ready():
	add_child(bark_shadow)
	bark_shadow.visible=false

func refresh():
	run=stage.run
	props=stage.props
	people=stage.people
	paper=stage.actor.parts
	t=run.clock
	x=run.x
	cx=stage.cx
	# Neither the neckerchief nor the new shoe should appear through
	# the tree when a tap ends exactly on the costume change.
	var cast:=tree_shadow()
	bark_shadow.visible=cast>.001
	if bark_shadow.visible:
		bark_shadow.motion=run.motion
		bark_shadow.ground_x=x
		bark_shadow.position=stage.actor.position
		bark_shadow.modulate=Color(.038,.012,.035,.96*cast)
		bark_shadow.pose()
	queue_redraw()

func _draw():
	if run==null:return
	if run.cause=="gaze":stage.stranger.hooked_arm(self)
	if x<Run.DARK: joins(self)
	if x>22000 and x<22600:reflecting()
	if x<5880: city()
	if x>5090 and x<6830: blossom()
	if x<12000 and stage.on_screen(11372,611):
		low_bough()
	for rule in run.slots.holds.values():
		rule.draw_front(self)
	if stage.coach:carriages()
	if run.action==A.CHASE: finale()

func low_bough():
	# The bent tip hangs at the point where the raised fingers pass.
	# The wood has a shorter travel than the twig hanging below it.
	sprite(props.branch,Vector2(11245,7),Vector2(722,263),Vector2(.45,.38),-.11+.016*sin(1.84*t),Color("ab99a5"))
	var brush:float=stage.window(x,11277,11320,11346,11386)
	var released:=run.bough_age
	var phase:=maxf(0.,released)
	var fling:=sin(phase*11.9)*exp(-3.86*phase)
	var tip:=sin(t*1.51)*2.1-10.*brush+7.8*fling
	var points:=PackedVector2Array()
	for i in 11:
		var v:=i/10.
		for j in 19:
			var u:=j/18.
			var bend:=smoothstep(.0,.42,u)
			var edge:=smoothstep(.48,.83,u)
			var height:=60.*(1.-smoothstep(.19,.42,u))+102.*edge
			var d:=Vector2(11029.+u*753.,-19.+v*414.-height)
			d.y+=bend*(tip*(.45+.67*v)+1.85*sin(t*2.64-6.6*u))
			d.x+=bend*pow(v,2.)*(11.*brush+9.2*fling+3.*cos(t*2.+7.*u))
			points.append(d)
	strip(props.bough,points,PackedColorArray([Color("d5b8bc")]),19)
	if released<.08 or released>3.15:return
	for j in 10:
		var age:=released-.08-.043*j
		if age<0.:continue
		var wind:=t*2.4+2.7*j
		var p:=Vector2(11384.+32.*cos(4.74*j),272.+34.*sin(3.68*j))
		p.x+=32.*age+14.*sin(wind)*minf(age*5.,1.)
		p.y+=minf(5.*age*age,59.)+92.*age+5.*cos(wind)
		var col:=Color(.91,.62+.1*sin(j*.74),.64,.86*(1.-smoothstep(1.9,2.68,age)))
		draw_line(p,p+Vector2(7*cos(wind),6.2*sin(.75*wind)),col,2.2+1.4*sin(1.72*wind),true)

func light(p:Vector2,size:Vector2,c:Color):
	draw_texture_rect(props.glow,Rect2(p-size*.5,size),false,c)

func tiled_corner(layer,edge:float,count:int,dir:int,tone:Color,opacity:float):
	for i in count:
		var p:=Vector2(edge+dir*(48+i*96),357)
		var col:=tone*pow(.51,i)
		col.a=opacity
		layer.sprite(props.partition,p,Vector2(97,762),Vector2(.5,.5),0,col)
	var span:=count*96
	var start:=edge-span if dir<0 else edge
	layer.draw_texture_rect(props.grad,Rect2(start,-5,-dir*span,750),false,Color(.01,.015,.022,.72*opacity))

# Keep the moving cover intact across cuts. During an optional stop
# paint the same join behind the figure, then lift the front layer.
# Both masks share a position, right down to the sway of the velvet.
func reveal()->float:
	if run.action!=A.FREE:return 0.
	return smoothstep(.013,.57,1.-run.motion.walk)

func behind(layer):
	if run==null or x>=Run.DARK:return
	if stage.on_screen(13600,571):
		# The return walls recede *behind* the actor. Only the tiled nose
		# crosses in front, so the exit no longer swallows a full stride.
		var left:=13550.-515.*smoothstep(13556.,13782.,x)
		var right:=13650.+657.*(1.-smoothstep(13402.,13640.,x))
		layer.draw_rect(Rect2(left,-6,right-left,737),Color("0b090e"))
		for edge in [left,right]:
			var dir:=1 if edge==left else -1
			var width:=minf(96.,absf(13600.-edge))
			var tint:=Color("45574f") if dir>0 else Color("824c3c")
			layer.draw_set_transform(Vector2(edge,-6),0.,Vector2(dir,1))
			layer.draw_texture_rect(props.partition,Rect2(0,0,width,737),false,tint)
			layer.draw_texture_rect(props.grad,Rect2(0,0,width,737),false,Color(.015,.02,.03,.43))
			layer.draw_set_transform(Vector2.ZERO)
		layer.draw_line(Vector2(right,0),Vector2(right,725),Color("966341"),2.5)
		layer.draw_texture_rect(props.glow,Rect2(right-280.,54.,561.,710.),false,Color(.96,.25,.14,.22))
		layer.draw_texture_rect(props.glow,Rect2(right-372.,550.,712.,179.),false,Color(.86,.29,.15,.27))
		layer.draw_texture_rect(props.glow,Rect2(left-195.,0.,391.,610.),false,Color(.31,.67,.58,.12))
	if reveal()>0.:joins(layer)

func tree_shadow()->float:
	var lift:=smoothstep(.018,.28,run.motion.look)
	return lift*(1.-smoothstep(66.,173.,absf(x-Run.TREE)))

func joins(layer):
	var under:bool=layer!=self
	var stop:=reveal()
	# All architectural joins have different widths and profiles. With
	# perspective the near edge arrives earlier, without stretching a plate.
	for seam in [800,3360,4640,12320,13600,14880,16160,17440,18720,20000,21280,22560,23840,25120,26400,27680,28960]:
		if not stage.on_screen(seam,179):continue
		var parallax:=.035
		var pos:=Vector2(seam+parallax*(seam-x),357)
		var lift:=stop*(1.-smoothstep(96.,161.,absf(x-seam)))
		if seam in [12320,25120,27680]:lift=0.
		if under and lift<=0.:continue
		var alpha:=1. if under else 1.-lift*.946
		if seam==22560 or (seam==21280 and run.mirror.laps>0):
			var cut:=float(Run.Mirror.SEAM if seam==22560 else Run.Mirror.SEAM-Run.Mirror.SPAN)
			pos.x=cut+parallax*(cut-x)
			layer.sprite(props.cloaks,pos,Vector2(176,780),Vector2(.5,.5),0,Color(Color("927c71"),alpha))
		elif seam in [800,21280]:
			var light:=Color("d9986b") if seam<2300 else Color("875858")
			layer.sprite(props.lintel,pos+Vector2(26,0),Vector2(130,821),Vector2(.5,.5),0,Color(light,alpha))
		elif seam in [14880,16160]:
			var wind:=sin(t*1.49+seam*.046)*.42
			layer.drape(props.curtain,pos-Vector2(0,383),142,783,wind,.06,Color(Color("674646"),alpha))
		elif seam in [3360,4640,28960]:
			var dark:=smoothstep(28750,30560,x) if seam>28200 else .0
			var tone:=Color("98818d").lerp(Color.BLACK,dark)
			var width:=58. if seam==3360 else 84.
			layer.sprite(props.pole,pos,Vector2(width,760),Vector2(.5,.5),0,Color(tone,alpha))
		elif seam==12320 and x>=12000:
			tiled_corner(layer,pos.x+96,5,-1,Color("526660"),alpha)
		elif seam==13600:
			var turn:=smoothstep(13518.,13682.,x)
			pos.x=13600.+(0.5-turn)*24.
			layer.sprite(props.partition,pos,Vector2(62,757),Vector2(.5,.5),0,Color(Color("44514a").lerp(Color("834e40"),turn),alpha))
			layer.draw_line(pos+Vector2(30,-360),pos+Vector2(30,370),Color(.65,.43,.28,.7*alpha),2.5)
		elif seam in [23840,25120,26400,27680]:
			# Continue the platform or compartment as far as the edge.
			# Only an opaque passing coach can reveal the next location.
			if x<Run.ABOARD and seam==25120 and stage.plates.has(19):
				layer.draw_texture_rect_region(stage.plates[19],Rect2(seam-7,-5,541,730),Rect2(78,0,558,720),Color("968fa3"))
			if x<Run.HOME and seam==27680 and stage.plates.has(21):
				layer.draw_texture_rect_region(stage.plates[21],Rect2(seam-15,-5,458,730),Rect2(799,0,481,720),Color("dad4ce"))
			layer.sprite(props.girder,pos,Vector2(101 if seam==23840 else 76,789),Vector2(.5,.5),0,Color(Color("948386"),alpha))
		elif seam==17440:
			layer.sprite(props.sconce,pos,Vector2(151,777),Vector2(.5,.5),0,Color(Color("ae8277"),alpha))
			if not under:light(pos-Vector2(0,240),Vector2(320,317),Color(1,.32,.062,.21*stage.power))
		elif seam in [18720,20000]:
			# See the numbered leaf edge-on as we walk past its hinge.
			var open:float=stage.window(x-seam,-282.,-45.,55.,284.)
			var width:=lerpf(156. if seam==18720 else 185.,94.,open)
			var tint:=Color("60444b") if seam==18720 else Color("7f6262")
			layer.sprite(props.hotel_door,pos,Vector2(width,763),Vector2(.5,.5),0,Color(tint.darkened(.19*open),alpha))
			# The same number is stamped on both sides of the room.
			if not under:light(pos-Vector2(0,136),Vector2(68,88),Color(1,.54,.17,.26*stage.power))

func reflecting():
	var m:=run.mirror
	var rush:=run.lunge() if run.cause=="glass" else .0
	var pressure:=maxf(m.pressure(),rush)
	var creep:float=stage.glass.twin.glass_cross
	if creep<=0:return
	# A sleeve can keep unravelling from the glass. The palm always
	# remains a hand's breadth across, even on the room's second lap.
	var base:Vector2=stage.glass.elbow
	var shoulder:Vector2=stage.actor.transform*stage.actor.shoulder
	var spread:=smoothstep(.32,.96,pressure)
	var stretch:=smoothstep(.33,1.,pressure)
	var width:=29.+29.*creep+9.*rush
	var palm:=clampf((shoulder.x-base.x)/94.,.54,1.)
	var reach:=(51.+13.*rush)*palm
	var gap:=maxf(0.,shoulder.x-base.x-reach)
	var mark:=Vector2(shoulder.x-34.-8.*smoothstep(25.,118.,gap),shoulder.y-19.)
	var target:=mark.lerp(shoulder+Vector2(19.,15.),rush)
	var finger_x:=maxf(base.x+24.*palm,lerpf(base.x+41.*palm,target.x,stretch))
	var cuff:=finger_x-reach
	var inner:=minf(base.x-29.,cuff-32.)
	var unfold:=smoothstep(-8.,71.,cuff-base.x)
	var wrist_y:=lerpf(base.y-1.,target.y-23.,spread*(.18+.82*unfold))
	var points:=PackedVector2Array()
	var colours:=PackedColorArray()
	for j in 9:
		var v:=j/8.
		for i in 25:
			var u:=i/24.
			var sleeve:=minf(u*2.,1.)
			var hand:=maxf(0.,u*2.-1.)
			var bend:=smoothstep(.28,1.,hand)*smoothstep(.32,.96,v)
			var px:=lerpf(inner,cuff,sleeve)+reach*hand
			var out:=smoothstep(base.x-13.,maxf(base.x+6.,cuff),px)
			var py:=lerpf(base.y,wrist_y,out)+(v-.31)*width
			py-=sin(PI*out)*(1.+13.*unfold)
			py+=9.*hand+5.*bend*cos(6.*t+hand*3.4)*(1.-rush)
			px-=bend*(4.+13.*rush)
			var alpha:=creep*smoothstep(-22.,-10.,px-base.x)
			points.append(Vector2(px,py))
			colours.append(Color(.96,.87,.86,alpha))
	strip(people.hand4,points,colours,25)

func city():
	if not run.in_bar():
		# Suppress the last part of the rain where petals take its place.
		var rain:float=stage.window(x,1880,2390,5060,5790)
		for i in 66:
			var px:=cx+fposmod(i*134.73-73*t-cx*1.14,1297)
			var py:=fposmod(i*91.88+t*(519.5+17*(i%13)),751)-20
			var p:=Vector2(px,py)
			if px<stage.Hall.EDGE:continue
			draw_line(p,p+Vector2(-2,14+.4*(i%13)),Color(.86,.94,1,rain*(.042+.022*(i%5))),.82,true)
	if x>3540 and x<4760:
		# Foreground taxi and its beams follow the same experience clock
		# even while walking stops.
		var age:float=run.taxi_age
		if age>=0 and age<4.37:
			var car:=Vector2(run.taxi_x(),733+1.6*sin(14*age))
			light(car-Vector2(538,138),Vector2(643,264),Color(1,.77,.39,.40))
			sprite(props.taxi0,car,Vector2(1000,350),Vector2(.5,1))
			# The same coat is at the entrance and in the back seat.
			# Keep the head between the two window pillars, under the rain.
			var at:=car+Vector2(136,-294)
			draw_texture_rect_region(people.red,Rect2(at.x-41,at.y,82,91),Rect2(0,0,154,171),Color(1.1,.92,.71,.84))
			light(at+Vector2(24,39),Vector2(147,130),Color(1,.59,.22,.18))
			for k in 7:
				var drop:=Vector2(106+k*12,34+fposmod(25*k+age*19,74))
				draw_line(car+drop-Vector2(0,318),car+drop-Vector2(1,307),Color(.96,.82,.64,.19),.97,true)
			light(car+Vector2(459,-114),Vector2(168,106),Color(1,.08,.12,.52))
			light(car-Vector2(466,122),Vector2(141,89),Color(1,.82,.46,.76))

func blossom():
	var p:=Vector2(Run.TREE+(.21*(Run.TREE-x)),360)
	sprite(props.trunk_front,p,Vector2(587,894),Vector2(.48,.5),.0,Color("9c96a4"))
	if bark_shadow.visible:
		var face:=bark_shadow.transform*bark_shadow.head_center
		light(face+Vector2(0.,66.),Vector2(279.,394.),Color(1.,.45,.43,.5*tree_shadow()))
	sprite(props.branch,p+Vector2(59,-376),Vector2(729,249),Vector2(.32,.02),sin(t*.87)*.023,Color("b6a4b7"))
	for i in 22:
		var a:=t*.81+i*39
		var petal:=Vector2(p.x+236*sin(1.61*i+a*.31),-27+fposmod(i*31.75+54*a,779))
		draw_line(petal,petal+Vector2(7*cos(2.4*a),6*sin(2*a)),Color(.97,.66,.67,.68),3.6,true)

func edge_row():
	var h:=run.projection_time()
	if h<10.8:return
	var close:=run.lunge() if run.cause=="row" else 0.0
	for i in 5:
		var at:float=[12.14,14.45,16.77,11.26,15.28][i]
		var a:=smoothstep(at-.31,at+1.29,h)
		if a<=0:continue
		var p:=Vector2(15045+i*237+(14880-cx)*.21,977-158*a-49*close)
		var face:Texture2D=people["rear"+str(i)]
		var tall:=220+23*cos(3.81*i)
		var lock:=run.audience_stare()
		var turn:=clampf((stage.actor.position.x-p.x)/210,-1,1)*lock
		var lean:=.05*sin(i*3.12+1.61*t)*(1-lock)
		var width:=tall*face.get_width()/face.get_height()
		var tint:=Color(.47,.37,.42,1)
		if lock<=0:
			sprite(face,p,Vector2(width,tall),Vector2(.5,1),lean,tint)
			continue
		# In the extreme foreground the audience is seen from behind.
		# Their necks turn inwards but their coat collars stay put.
		var pts:=PackedVector2Array()
		for j in 10:
			var v:=j/9.
			var amount:=1-smoothstep(.29,.84,v)
			var mid:=Vector2(38*turn*amount,tall*(v-1)-16*lock*a*amount)
			var half_span:=Vector2(width*.5*(1-.09*amount*absf(turn)),0).rotated(.21*turn*amount)
			if i==1 and turn<-.18:half_span=-half_span
			pts.append(p+(mid-half_span).rotated(lean))
			pts.append(p+(mid+half_span).rotated(lean))
		strip(face,pts,PackedColorArray([tint]))

func glass():
	if run.action!=A.BATH or not stage.plates.has(15):return
	var open:=run.shower_open()
	var a:=(1-open)*float(run.behind_glass())
	var water:=run.progress_in(.30,.83)*(1-smoothstep(.21,1.27,run.release_progress()))
	if a<=0 and water<=0:return
	# Repaint the glass only while the figure is behind the sill. The
	# costume changes in deep steam with the doors completely closed.
	var dest:Rect2=stage.special.GLASS
	if run.behind_glass():stage.special.panels(self,Color(.8,.96,1,.67+.33*open))
	draw_rect(dest,Color(.76,.87,.92,.18*water))
	for i in 18:
		var v:=i/18.0
		var veil:=a*(.15+.835*smoothstep(.0,.87,v))
		var low:=Rect2(dest.position.x,325+12*i,dest.size.x,12.3)
		var src:=Run.Marks.GLASS_SOURCE
		src.position.y+=224.48+11.836*i
		src.size.y=12.13
		draw_texture_rect_region(stage.plates[15],low,src,Color(.81,.98,1,veil))
	light(Vector2(18940,419),Vector2(541,257),Color(.82,.97,.98,.32*water))
	light(Vector2(19011,252),Vector2(390,443),Color(.68,.88,.86,.18*water))
	for i in 38:
		var k:=.28*float(i)
		var f:=fposmod(t*(.51+.54*cos(k)),1)
		var p:=Vector2(18805+fposmod(i*21.34,394),143+f*344)
		draw_line(p,p+Vector2(.6,12+21*sin(k)),Color(.88,1,1,.23*sin(PI*f)*water),1.4,true)
		draw_circle(p,1.75,Color(.68,.93,1,.36*water))
	for i in 6:
		var p:=Vector2(18990+106*sin(t*.6+i),510-fposmod(t*47+i*36.5,318))
		light(p,Vector2(260,166),Color(.78,1,1,.093*water))

	# The second time the water warms, something has already been
	# pressing against the inside of the opposite pane.
	if run.bath_time>Run.Marks.BED_REPEAT:
		var cycle:=run.shower_cycle()
		var mark:float=stage.window(cycle,.34,1.61,4.8,6.98)*water
		if mark>.001:
			var pos:=Vector2(19126,273+52*smoothstep(1.63,5.5,cycle))
			light(pos,Vector2(196,242),Color(.018,.042,.08,.29*mark))
			var hand:Texture2D=paper.wave
			var points:=PackedVector2Array()
			var tint:=PackedColorArray()
			for j in 11:
				var v:=j/10.0
				for side in [-1,1]:
					points.append(pos+Vector2(side*43+3.4*sin(v*2.12+cycle),143*(v-.5)).rotated(-.41))
					tint.append(Color(.025,.066,.14,mark*.65*(1-smoothstep(.45,.91,v))))
			strip(hand,points,tint)
			for j in 4:
				var q:=pos+Vector2(-17+13*j,-29+6*cos(j*1.82))
				var length:=38*smoothstep(2.06,4.32,cycle)
				draw_line(q-Vector2(0,length),q,Color(.11,.19,.26,.21*mark),3.4,true)

func carriages():
	if run.action not in [A.BOARD,A.ARRIVE]:return
	var old:=run.age<1.49
	var travel:=run.age
	var dist:=1.0-smoothstep(.05,1.28,travel)
	if not old:dist=-smoothstep(1.63,3.0,travel)
	var mid:=cx+640+dist*1461
	draw_texture_rect(stage.coach,Rect2(mid-722,-45,1444,819),false)
	light(Vector2(mid-624,188),Vector2(323,213),Color(1,.7,.31,.21))
	light(Vector2(mid+606,183),Vector2(305,206),Color(.98,.73,.38,.18))

func finale():
	var age:=run.age
	if age<18.0:
		# Several ranks stagger their attempts. Most hang back. A few
		# reach all the way to the shoulder, then lower one by one.
		var lost:=run.lunge()
		var hesitation:=run.motion.look*(1-lost)
		var hush:=run.reprise()*(1-lost)*(1-hesitation*.6)
		if run.mode==Run.Mode.LOST:lost=1
		for i in 27:
			var z:=fposmod(i*.618+.337,1)
			var depth:=float(i)/26
			var index:int=[2,1,0,3,2,5,0,4,3][i%9]
			var arrival:=.12+.108*i+z*.73
			if i==0:arrival=-.13
			if i==2:arrival=.005
			var before:=smoothstep(arrival,arrival+.67+.53*z,age)
			if before<=.0:continue
			var give:=13.28+2.27*z+depth*.39
			var slack:=smoothstep(give-.29,give+.75,age)
			var drop:=smoothstep(give+.04,give+1.57,age)
			if drop>=1:continue
			var u:=t*(1.57+.89*z)+i*3.84
			var surge:=pow(maxf(.0,sin(u*.97)),2.7)*(1-slack)
			var upper:=i%6==3
			var low:=i%7==0 or i%9==5
			var target_y:float=179+fposmod(i*139.4,395) if not upper and not low else (106 if upper else 641)
			var line_y:=target_y+59*sin(.82*u)-surge*(target_y-394)*.49
			var near:=.57+.43*cos(i*1.48)
			var close:=(152+near*232+115*surge+69*sin(u*.68))*lerpf(1.0,.78,smoothstep(8.3,13.7,age))
			if i in [2,5,11,15,19,22]:close+=87+60*surge
			if age<4:close*=lerpf(.75,1,smoothstep(0,4,age))
			# Even the longest fingers stop short of her clothes on a
			# successful run. Only turning back can close this gap.
			var reach:=minf(x-127,cx-244+before*(close+244))
			# Leave an opening the size of the bar stool, then close
			# ranks again. A half-turn draws the fingertips towards her.
			var opening:=hush*(1-smoothstep(256,386,absf(line_y-398)))
			reach=lerpf(reach,cx-126+184*z,opening)
			reach+=hesitation*(92+49*surge)
			var end_x:=reach+lost*(341+232*z)-drop*(643+192*z)
			var tip:=Vector2(end_x,line_y+251*drop+47*slack)
			# A fully withdrawn sleeve is outside the masked frame.
			if end_x<cx-132:continue
			var w:=411+minf(291,maxf(0,end_x-cx-232))+81*z
			var orbit:=smoothstep(3.36,5.69,age)
			var hook:=Vector2(cx+64+fposmod(i*90.7,419)+72*surge+90*hesitation,409.+fposmod(i*117.4,272)-54*surge)
			hook.x-=opening*314.+drop*583.
			hook.y+=drop*273.+lost*(-162.)
			hook.x+=lost*(294.+136*z)
			tip=tip.lerp(hook,orbit)
			var lean:=.153*sin(u*.67)+.48*slack
			if upper:lean+=.37+.11*sin(u)
			if low:lean-=.41+.12*cos(u)
			lean=lerpf(lean,-.24-.62*z+.13*sin(u)+slack*.37,orbit)
			w=lerpf(w,432.+depth*98.+z*68.,orbit)
			var image:Texture2D=people["hand"+str(index)]
			var curl:=sin(u+1.2)*.76+.43*surge
			arm(image,tip,w,lean,curl,depth,before*(1-drop),slack)

		# One sleeve is her own. The reaching wrist slowly turns into the
		# small goodbye from the bar as the other arms give up.
		var presence:float=stage.window(age,10.91,12.27,15.63,16.91)*(1.-lost)
		if presence>0.:
			var wave:=smoothstep(13.71,15.13,age)
			var wrist:=Vector2(cx+211+188*presence+19*sin(age*2.8),705-229*presence+67*wave)
			var elbow:=Vector2(cx+16,747)
			var dir:=wrist-elbow
			var tint:=Color(Color("d0a290"),presence)
			sprite(paper.blouse_cuff,wrist,Vector2(113,dir.length()+58),Vector2(.5,.956),dir.angle()-PI*.5,tint)
			var tilt:=.96-.94*wave+.24*wave*sin(10.3*age)
			var pivot:=Vector2(.29,.96)
			var size:=Vector2(73,119)
			sprite(paper.wave,wrist,size,pivot,tilt,tint)
			for nail:Vector2 in [Vector2(.57,.046),Vector2(.79,.054),Vector2(.91,.22)]:
				var point:=wrist+((nail-pivot)*size).rotated(tilt)
				draw_circle(point,3.46,Color(.52,.094,.111,.83*presence),true,-1.,true)

func arm(img:Texture2D,tip:Vector2,w:float,lean:float,f:float,z:float,a:float,slack:float):
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	var h:=img.get_height()*minf(435,w)/img.get_width()*(.55+.62*z)
	# Keep the proximal end off screen. Knuckles, fingertips and wrist
	# curl at slightly different rates, including the final relaxing hand.
	var value:=(.34+z*.66)*(1-.49*slack)
	var world:=Transform2D(lean,tip)
	var palette:=PackedColorArray()
	for i in 13:
		var u:=i/12.0
		var shade:=value*(.49+.84*u)
		palette.append(Color(shade,shade*.88,shade*.86,a*smoothstep(.04,.44,u)))
	for j in 8:
		var v:=j/7.0-.5
		var arc:=cos(v*7.6+f)*f
		var bend:=v*f*19+27*slack+10*arc
		var fold:=f*f*18*absf(v)+13*arc+19*slack
		colors.append_array(palette)
		for i in 13:
			var u:=i/12.0
			var offset:=Vector2(-(1-u)*w,v*h)
			var stretch:=smoothstep(.34,.7,u)
			var fingers:=smoothstep(.66,.99,u)
			offset.y+=f*17*stretch+bend*fingers
			offset.x-=fold*fingers
			points.append(offset)
	strip(img,world*points,colors,13)
