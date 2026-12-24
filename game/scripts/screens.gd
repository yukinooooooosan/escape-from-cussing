extends "res://scripts/mesh_art.gd"
## Objects that travel in front of the story. Nothing in this file advances
## the simulation. The same masked frame can be redrawn after tab recovery.
const Run=preload("res://scripts/journey.gd")
const A=Run.Action
const Plates=preload("res://scripts/plates.gd")
var stage
var run:Run
var props:Dictionary
var people:Dictionary
var paper:Dictionary
var t:=0.0
var x:=0.0
var cx:=0.0
var coach:Texture2D

func refresh():
	run=stage.run
	props=stage.props
	people=stage.people
	paper=stage.actor.parts
	t=run.clock
	x=run.x
	cx=stage.cx
	if x>22900 and x<29000:
		if coach==null:coach=Plates.picture("coach")
	else:coach=null
	queue_redraw()

func _draw():
	if run==null:return
	if x<Run.DARK: joins()
	if x<5880: city()
	if x>5090 and x<6830: blossom()
	if stage.on_screen(11372,611):
		var pivot:=Vector2(11412,85)
		sprite(props.branch,pivot,Vector2(653,311),Vector2(.45,.38),-.15+.022*sin(1.84*t),Color("ac9eaf"))
		sprite(props.branch,pivot+Vector2(-54,88),Vector2(566,183),Vector2(.36,.38),.071+.026*sin(1.52*t),Color("cfa6ad"))
	if run.action==A.STALL and run.age>=.63 and run.release_progress()<=.63:
		stage.special.draw_panel(self,stage.special.openness())
	if x>14880 and x<16880: edge_row()
	if x>18100 and x<20000: glass()
	if coach!=null:carriages()
	if run.action==A.CHASE: finale()

func light(p:Vector2,size:Vector2,c:Color):
	draw_texture_rect(props.glow,Rect2(p-size*.5,size),false,c)

func joins():
	# All architectural joins have different widths and profiles. With
	# perspective the near edge arrives earlier, without stretching a plate.
	for seam in [800,2080,3360,4640,12320,13600,14880,16160,17440,18720,20000,21280,22560,23840,25120,26400,27680,28960,30240]:
		if not stage.on_screen(seam,179):continue
		var parallax:=.035
		var dark:=0.0
		if seam>28200: dark=smoothstep(28750,30560,x)
		var pos:=Vector2(seam+parallax*(seam-x),357)
		if seam in [800,2080,21280]:
			var light:=Color("d9986b") if seam<2300 else Color("875858")
			sprite(props.lintel,pos+Vector2(26,0),Vector2(130,821),Vector2(.5,.5),0,light)
		elif seam in [14880,16160]:
			var wind:=sin(t*1.49+seam*.046)*.42
			drape(props.curtain,pos-Vector2(0,383),142,783,wind,.06,Color("674646"))
		elif seam in [3360,4640,28960,30240]:
			var tone:=Color("98818d").lerp(Color.BLACK,dark)
			var w:=58.0 if seam==3360 else 84.0
			sprite(props.pole,pos,Vector2(w,760),Vector2(.5,.5),0,tone)
		elif seam in [12320,13600]:
			var color:=Color("526660") if seam==12320 else Color("605a5c")
			for i in 2:
				sprite(props.partition,pos+Vector2(i*96-48,0),Vector2(97,762),Vector2(.5,.5),0,color)
			draw_texture_rect(props.grad,Rect2(pos.x-97,-5,194,750),false,Color(.01,.015,.022,.8))
		elif seam in [23840,25120,26400,27680]:
			if (x<Run.ABOARD and seam==25120) or (x<Run.HOME and seam==27680):
				draw_rect(Rect2(seam,-6,910,738),Color("151722"))
			sprite(props.girder,pos,Vector2(101 if seam==23840 else 76,789),Vector2(.5,.5),0,Color("948386"))
		elif seam==17440:
			sprite(props.sconce,pos,Vector2(151,777),Vector2(.5,.5),0,Color("ae8277"))
			light(pos-Vector2(0,240),Vector2(320,317),Color(1,.32,.062,.21*stage.power))
		elif seam==22560:
			sprite(props.cloaks,pos,Vector2(151,780),Vector2(.5,.5),0,Color("927c71"))
		elif seam in [18720,20000]:
			sprite(props.hotel_door,pos,Vector2(156 if seam==18720 else 196,763),Vector2(.5,.5),0,Color("60444b") if seam==18720 else Color("7f6262"))
			# The same number is stamped on both sides of the room.
			light(pos-Vector2(0,136),Vector2(68,88),Color(1,.54,.17,.26*stage.power))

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
	if x>3600 and x<4560:
		# Foreground taxi and its beams follow the same experience clock
		# even while walking stops.
		var age:float=run.taxi_age
		if age>=0 and age<3.37:
			var car:=Vector2(5510-1082*age,750)
			light(car-Vector2(538,138),Vector2(643,264),Color(1,.77,.39,.40))
			sprite(props.taxi0,car,Vector2(1000,350),Vector2(.5,1))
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
		sprite(face,p,Vector2(tall*face.get_width()/face.get_height(),tall),Vector2(.5,1),.05*sin(i*3.12+1.61*t),Color(.47,.37,.42,1))

func glass():
	if run.action!=A.BATH or not stage.plates.has(15):return
	var a:=run.progress_in(.0,.65)*(1-smoothstep(.06,1.44,run.release_progress()))
	var water:=a*smoothstep(.32,1.22,run.age)
	if a<=0:return
	# Repaint etched glass over the dark, fully clothed figure. Never
	# reveal the costume during the transition behind the steam.
	var dest:=Rect2(18749,94,471,449)
	var plate:Texture2D=stage.plates[15]
	draw_texture_rect_region(plate,dest,Rect2(48,99,457,440),Color(.8,.96,1,a*.67))
	draw_rect(dest,Color(.76,.87,.92,.18*water))
	# Opacity increases towards the limestone deposit along the lower
	# frame. The shoe and skirt contours are lost inside the steam.
	for i in 18:
		var v:=i/18.0
		var veil:=a*smoothstep(.31,.79,run.age)*(.15+.835*smoothstep(.0,.87,v))
		var low:=Rect2(dest.position.x,325+12*i,dest.size.x,12.3)
		var src:=Rect2(48,325+12*i,457,12.3)
		draw_texture_rect_region(plate,low,src,Color(.81,.98,1,veil))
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

func carriages():
	if run.action not in [A.BOARD,A.ARRIVE]:return
	var old:=run.age<1.49
	var travel:=run.age
	var dist:=1.0-smoothstep(.05,1.28,travel)
	if not old:dist=-smoothstep(1.63,3.0,travel)
	var mid:=cx+640+dist*1461
	draw_texture_rect(coach,Rect2(mid-722,-45,1444,819),false)
	light(Vector2(mid-624,188),Vector2(323,213),Color(1,.7,.31,.21))
	light(Vector2(mid+606,183),Vector2(305,206),Color(.98,.73,.38,.18))

func finale():
	var age:=run.age
	if age<18.0:
		# Several ranks stagger their attempts. Most hang back. A few
		# reach all the way to the shoulder, then lower one by one.
		var lost:=smoothstep(.0,.6,run.chase_press+run.mode_time*float(run.cause=="hands"))
		if run.mode==Run.Mode.LOST:lost=1
		for i in 27:
			var z:=fposmod(i*.618+.337,1)
			var depth:=float(i)/26
			var index:int=[2,1,0,3,2,5,0,4,3][i%9]
			var arrival:=.17+.108*i+z*.73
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
			var end_x:=cx-244+before*(close+244)+lost*(341+232*z)-drop*(643+192*z)
			var tip:=Vector2(end_x,line_y+251*drop+47*slack)
			var w:=411+minf(291,maxf(0,end_x-cx-232))+81*z
			var lean:=.153*sin(u*.67)+.48*slack
			if upper:lean+=.37+.11*sin(u)
			if low:lean-=.41+.12*cos(u)
			var image:Texture2D=people["hand"+str(index)]
			var curl:=sin(u+1.2)*.76+.43*surge
			arm(image,tip,w,lean,curl,depth,before*(1-drop),slack)
	for i in 4:
		var at:float=[Run.PURSE_LOSS,Run.HEEL_LOSS,Run.OTHER_LOSS,Run.WIG_LOSS][i]
		var elapsed:=age-at
		if elapsed<0 or elapsed>3.42:continue
		var item:Texture2D=[paper.bag,paper.pump,paper.pump,paper.wig][i]
		var size:Vector2=[Vector2(51,37),Vector2(53,31),Vector2(53,31),Vector2(96,75)][i]
		var start:Vector2=[Vector2(-60,-175),Vector2(-13,-28),Vector2(-21,-39),Vector2(48,-329)][i]
		var v:float=[-32,-215,-218,-134][i]
		var bounce:=maxf(0.0,-(start.y+v*elapsed+457*elapsed*elapsed))
		if bounce<=0:bounce=absf(sin(12*elapsed))*18.0*exp(-2*elapsed)
		var p:=Vector2(x+start.x-318*elapsed,615-bounce)
		var rot:float=minf(elapsed,1.25)*[2.41,-7.51,5.14,-3.34][i]
		var color:=Color("fff1dc").lerp(Color("251f2a"),smoothstep(.48,2,elapsed))
		if i==0:draw_arc(p,27,rot+PI,rot+TAU,13,color,2,true)
		sprite(item,p,size,Vector2(.5,.5),rot,color)

func arm(img:Texture2D,tip:Vector2,w:float,lean:float,f:float,z:float,a:float,slack:float):
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	var h:=img.get_height()*minf(435,w)/img.get_width()*(.55+.62*z)
	# Keep the proximal end off screen. Knuckles, fingertips and wrist
	# curl at slightly different rates, including the final relaxing hand.
	for j in 8:
		var v:=j/7.0-.5
		for i in 13:
			var u:=i/12.0
			var offset:=Vector2(-(1-u)*w,v*h)
			var stretch:=smoothstep(.34,.7,u)
			var fingers:=smoothstep(.66,.99,u)
			var arc:=cos(v*7.6+f)*f
			offset.y+=f*17*stretch+(v*f*19+27*slack+10*arc)*fingers
			offset.x-=(f*f*18*absf(v)+13*arc+19*slack)*fingers
			points.append(tip+offset.rotated(lean))
			var value:=(.34+z*.66)*(.49+.84*u)*(1-.49*slack)
			colors.append(Color(value,value*.88,value*.86,a*smoothstep(.04,.44,u)))
	strip(img,points,colors,13)
