extends "res://scripts/mesh_art.gd"
## Objects that travel in front of the story. Nothing in this file advances
## the simulation. The same masked frame can be redrawn after tab recovery.
const Run=preload("res://scripts/journey.gd")
const A=Run.Action
var stage
var run:Run
var props:Dictionary
var people:Dictionary
var paper:Dictionary
var t:=0.0
var x:=0.0
var cx:=0.0

func refresh():
	run=stage.run
	props=stage.props
	people=stage.people
	paper=stage.actor.parts
	t=run.clock
	x=run.x
	cx=stage.cx
	queue_redraw()

func _draw():
	if run==null:return
	if run.cause=="gaze":stage.stranger.hooked_arm(self)
	if x<Run.DARK: joins()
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

func tiled_corner(edge:float,count:int,dir:int,tone:Color):
	for i in count:
		var p:=Vector2(edge+dir*(48+i*96),357)
		var col:=tone*pow(.51,i)
		col.a=1
		sprite(props.partition,p,Vector2(97,762),Vector2(.5,.5),0,col)
	var span:=count*96
	var start:=edge-span if dir<0 else edge
	draw_texture_rect(props.grad,Rect2(start,-5,-dir*span,750),false,Color(.01,.015,.022,.72))

# Keep solid scenery behind the actor when a stationary look would
# otherwise be completely masked. Story reveals (blossom, WC, mirror,
# train) always retain their original, opaque foreground.
const POLES:=[3360,4640,28960]

func pole(layer,seam:int,amount:float):
	var pos:=Vector2(seam+.035*(seam-run.x),357)
	var dark:=smoothstep(28750,30560,run.x) if seam>28200 else .0
	var tone:=Color("98818d").lerp(Color.BLACK,dark)
	var width:=58. if seam==3360 else 84.
	layer.sprite(props.pole,pos,Vector2(width,760),Vector2(.5,.5),0,Color(tone,amount))

func joins():
	# All architectural joins have different widths and profiles. With
	# perspective the near edge arrives earlier, without stretching a plate.
	for seam in [800,2080,3360,4640,12320,13600,14880,16160,17440,18720,20000,21280,22560,23840,25120,26400,27680,28960]:
		if not stage.on_screen(seam,179):continue
		var parallax:=.035
		var pos:=Vector2(seam+parallax*(seam-x),357)
		if seam==22560 or (seam==21280 and run.mirror.laps>0):
			var cut:=float(Run.Mirror.SEAM if seam==22560 else Run.Mirror.SEAM-Run.Mirror.SPAN)
			pos.x=cut+parallax*(cut-x)
			sprite(props.cloaks,pos,Vector2(176,780),Vector2(.5,.5),0,Color("927c71"))
		elif seam in [800,2080,21280]:
			var light:=Color("d9986b") if seam<2300 else Color("875858")
			sprite(props.lintel,pos+Vector2(26,0),Vector2(130,821),Vector2(.5,.5),0,light)
		elif seam in [14880,16160]:
			var wind:=sin(t*1.49+seam*.046)*.42
			drape(props.curtain,pos-Vector2(0,383),142,783,wind,.06,Color("674646"))
		elif seam in POLES:
			var overlap:=1.-smoothstep(76.,157.,absf(x-seam))
			var stop:=smoothstep(.012,.39,1.-run.motion.walk)
			pole(self,seam,1.-.9*overlap*stop)
		elif seam==12320 and x>=12000:
			tiled_corner(pos.x+96,5,-1,Color("526660"))
		elif seam==13600:
			# Walk around a blind corner. The warm edge of the wall
			# anticipates the booth, while the green edge follows us out.
			var left:=13560-535*smoothstep(13519,13672,x)
			var right:=13643+640*(1-smoothstep(13524,13670,x))
			draw_rect(Rect2(left,0,right-left,720),Color("060609"))
			tiled_corner(left,3,1,Color("45574f"))
			tiled_corner(right,3,-1,Color("8b5640"))
			light(Vector2(right,270),Vector2(226,683),Color(1,.48,.24,.14))
			draw_line(Vector2(right,0),Vector2(right,720),Color("966341"),2.5)
		elif seam in [23840,25120,26400,27680]:
			# Continue the platform or compartment as far as the edge.
			# Only an opaque passing coach can reveal the next location.
			if x<Run.ABOARD and seam==25120 and stage.plates.has(19):
				draw_texture_rect_region(stage.plates[19],Rect2(seam-7,-5,541,730),Rect2(78,0,558,720),Color("968fa3"))
			if x<Run.HOME and seam==27680 and stage.plates.has(21):
				draw_texture_rect_region(stage.plates[21],Rect2(seam-15,-5,458,730),Rect2(799,0,481,720),Color("dad4ce"))
			sprite(props.girder,pos,Vector2(101 if seam==23840 else 76,789),Vector2(.5,.5),0,Color("948386"))
		elif seam==17440:
			sprite(props.sconce,pos,Vector2(151,777),Vector2(.5,.5),0,Color("ae8277"))
			light(pos-Vector2(0,240),Vector2(320,317),Color(1,.32,.062,.21*stage.power))
		elif seam in [18720,20000]:
			sprite(props.hotel_door,pos,Vector2(156 if seam==18720 else 196,763),Vector2(.5,.5),0,Color("60444b") if seam==18720 else Color("7f6262"))
			# The same number is stamped on both sides of the room.
			light(pos-Vector2(0,136),Vector2(68,88),Color(1,.54,.17,.26*stage.power))

func reflecting():
	var m:=run.mirror
	var rush:=run.lunge() if run.cause=="glass" else .0
	var pressure:=maxf(m.pressure(),rush)
	var creep:=smoothstep(.25,.64,pressure)
	if creep<=0:return
	# The cuff stays behind the glass. The fingers cross the silver
	# rail first, then lengthen until just short of the turned shoulder.
	var base:Vector2=stage.glass.elbow
	var length:=maxf(25,x-79-base.x)
	var tip:=lerpf(base.x+18,base.x+length,smoothstep(.31,1,pressure))
	tip=lerpf(tip,x+53,rush)
	var width:=32+22*creep+16*rush
	var points:=PackedVector2Array()
	var colours:=PackedColorArray()
	for j in 6:
		var v:=j/5.0
		for i in 15:
			var u:=i/14.0
			var finger:=smoothstep(.54,1,u)
			var y:=(v-.5)*width-9*sin(PI*u)*pressure+u*(323-base.y)+finger*(8+6*cos(t*5+v*.63))
			var dx:=u*(tip-base.x+31)-31
			var a:=creep*smoothstep(-17,18,dx)
			points.append(base+Vector2(dx,y))
			colours.append(Color(.96,.87,.86,a))
	strip(people.hand4,points,colours,15)

func city():
	if x>1940:
		# Suppress the last part of the rain where petals take its place.
		var rain:float=stage.window(x,1880,2390,5060,5790)
		for i in 66:
			var px:=cx+fposmod(i*134.73-73*t-cx*1.14,1297)
			var py:=fposmod(i*91.88+t*(519.5+17*(i%13)),751)-20
			var p:=Vector2(px,py)
			if px<2087:continue
			draw_line(p,p+Vector2(-2,14+.4*(i%13)),Color(.86,.94,1,rain*(.042+.022*(i%5))),.82,true)
	if x>3540 and x<4760:
		# Foreground taxi and its beams follow the same experience clock
		# even while walking stops.
		var age:float=run.taxi_age
		if age>=0 and age<4.37:
			var car:=Vector2(5450-752*age,733+1.6*sin(14*age))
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
			var lean:=.153*sin(u*.67)+.48*slack
			if upper:lean+=.37+.11*sin(u)
			if low:lean-=.41+.12*cos(u)
			var image:Texture2D=people["hand"+str(index)]
			var curl:=sin(u+1.2)*.76+.43*surge
			arm(image,tip,w,lean,curl,depth,before*(1-drop),slack)
	# Detachment and free flight are separate from the fixed-time chase.
	# Keep the first frames at body scale. A loose strap twists out last.
	if run.no_bag and not run.memory.stolen:
		var u:=age-Run.PURSE_LOSS
		if u>=0 and u<=2.38:
			var rotate:=minf(u,.88)*2.31+.28
			var p:=Vector2(x-68-331*u,minf(606,431-34*u+433*u*u))
			var color:=Color("c3a990").darkened(.91*smoothstep(.56,2.38,u))
			var strap:=PackedVector2Array()
			for k in 31:
				var f:=k/30.0
				var h:=lerpf(107,39,smoothstep(0,.46,u))
				var off:=Vector2(21*cos(PI*f),-7-h*sin(PI*f))
				off.x+=sin(PI*f)*(22.0+12*sin(u*14))
				strap.append(p+off.rotated(rotate-.53*minf(u,.44)))
			draw_polyline(strap,color.darkened(.8),3.15,true)
			draw_polyline(strap,color.darkened(.36),1.14,true)
			sprite(paper.bag,p,Vector2(49,35),Vector2(.5,.5),rotate,color)
	for i in run.fallen_shoes.size():
		var u:=maxf(0,age-(Run.HEEL_LOSS if i==0 else Run.OTHER_LOSS))
		if u>2.5:continue
		var origin:=run.fallen_shoes[i]
		var vy:=(-183.0 if i==0 else -160.0)
		var floor_y:=609.0
		var impact:=(-vy+sqrt(vy*vy+4*546*(floor_y-origin.y)))/(2*546)
		var v:=maxf(0,u-impact)
		var bounce:=25.0*absf(sin(13.12*v))*exp(-5.3*v)
		var drift:=-144.0*(minf(impact,u)+.14*(1.0-exp(-7*v)))
		var p:=Vector2(origin.x+drift,minf(floor_y,origin.y+vy*u+546*u*u)-bounce)
		var rot:=origin.z+(-8.4 if i==0 else 6.42)*(minf(u,impact)+.075*(1.0-exp(-13*v)))
		var color:=(Color("aea2a3") if i==0 else Color("dbcbbe")).lerp(Color("fff1dd"),smoothstep(.0,.12,u))
		color=color.darkened(.91*smoothstep(.66,2.4,u))
		sprite(paper.pump,p,Vector2(69,40)*preload("res://scripts/terrain.gd").SIZE,Vector2(.5,.5),rot,color)
	if run.no_hairpiece:
		var u:=age-Run.WIG_LOSS
		if u>=0 and u<2.6:
			var p:=Vector2(x+14-353*u,minf(598,276-181*u+455*u*u))
			var rot:=.23-2.63*minf(1.24,u)+.15*sin(12*u)
			var color:=Color("958281").darkened(.93*smoothstep(.76,2.6,u))
			var points:=PackedVector2Array()
			for h in 9:
				var f:=h/8.0
				var sweep:=(4+5.6*sin(10*u-f*4))*f*f
				for k in 2:
					var off:=Vector2((k-.5)*(76+f*5)-sweep,(f-.5)*62)
					points.append(p+off.rotated(rot))
			strip(paper.wig,points,PackedColorArray([color]))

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
