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
	if run.action==A.STALL and run.age>=.63 and run.out_time<=.63:
		stage.special.draw_panel(self,stage.special.openness())
	if run.action==A.SEAT: edge_row()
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
		if seam in [800,21280]:
			sprite(props.pillar,pos,Vector2(82,782),Vector2(.5,.5),0,Color("805453"))
		elif seam in [14880,16160]:
			var wind:=sin(t*1.49+seam*.046)*.42
			drape(props.curtain,pos-Vector2(0,383),142,783,wind,.06,Color("674646"))
		elif seam in [3360,4640,28960,30240]:
			# A concrete utility pole, clips, rings of tape and a stapled
			# remnant of an old handbill.
			var tone:=Color("25222a").lerp(Color.BLACK,dark)
			var w:=35.0 if seam==3360 else 47.0
			var q:=pos-Vector2(w*.5,372)
			draw_rect(Rect2(q,Vector2(w,765)),tone)
			draw_texture_rect(props.grad,Rect2(q,Vector2(w,763)),false,Color(.031,.029,.049,.8))
			draw_line(q+Vector2(w-1,0),q+Vector2(w-1,770),Color(.59,.43,.37,.51*(1-dark)),2.7,true)
			for i in 6:
				var off:=q+Vector2(-1,85+i*118)
				draw_rect(Rect2(off,Vector2(w+2,9)),Color(.21,.18,.15,.69*(1-dark)))
			draw_rect(Rect2(q+Vector2(7,299),Vector2(w*.65,75)),Color(.53,.43,.33,.45*(1-dark)))
		elif seam in [12320,13600]:
			# Return wall of the tiled vestibule. A small band of the
			# cinema's scarlet carpet appears behind the final grout line.
			var q:=pos-Vector2(106,375)
			draw_rect(Rect2(q,Vector2(212,770)),Color("142021"))
			for i in 5:
				for j in 19:
					var tile:=Rect2(q+Vector2(i*42+1,j*41),Vector2(40,39))
					var shade:=.55+.17*cos(i*2+j*.87)
					draw_rect(tile,Color("335151")*Color(shade,shade,shade))
			draw_texture_rect(props.grad,Rect2(pos.x-106,-5,219,748),false,Color(.01,.02,.03,.97))
			draw_rect(Rect2(pos.x-7,-5,32,746),Color("15191b"))
		elif seam in [23840,25120,26400,27680]:
			if seam in [25120,27680]:
				if x<Run.ABOARD and seam==25120 or x<Run.HOME and seam==27680:
					draw_rect(Rect2(seam,-6,910,738),Color("151722"))
			draw_rect(Rect2(pos.x-24,-6,50,738),Color("1b1515"))
			for i in [-1,1]:
				draw_line(pos+Vector2(i*24,-382),pos+Vector2(i*24,382),Color("45372e"),4.6)
				for j in 9: draw_circle(pos+Vector2(19*i,j*96-365),2.1,Color("755944"))
		else:
			var wide:bool=seam in [2080,17440,20000,22560]
			var w:=192 if wide else 113
			var tint:=Color("281a1e") if seam<22100 else Color("15191c")
			draw_rect(Rect2(pos.x-w*.5,-9,w,745),tint)
			draw_texture_rect(props.grad,Rect2(pos.x-w*.5,-7,w,738),false,Color(.014,.009,.012,.93))
			for i in [-1,1]:
				var edge:=pos+Vector2((.5*w-7)*i,0)
				draw_line(edge-Vector2(0,370),edge+Vector2(0,370),Color("453029"),4.0)
				draw_line(edge-Vector2(i*7,370),edge+Vector2(-i*7,370),Color("170e13"),1.6)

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
	var a:=smoothstep(10.8,16.8,run.age)*(1-smoothstep(.0,.56,run.out_time))
	if a<=0:return
	for i in 4:
		var p:=Vector2(15080+235*i,1025-106*a)
		var face:Texture2D=people["crowd"+str(i)]
		sprite(face,p,Vector2(193,419),Vector2(.5,1),.05*sin(i),Color(.28,.21,.32,a))

func glass():
	if run.action!=A.BATH or not stage.plates.has(15):return
	var a:=run.progress_in(.0,.65)*(1-smoothstep(.06,1.44,run.out_time))
	var water:=a*smoothstep(.32,1.22,run.age)
	if a<=0:return
	# Repaint etched glass over the dark, fully clothed figure. Never
	# reveal the costume during the transition behind the steam.
	var dest:=Rect2(18749,94,471,449)
	var plate:Texture2D=stage.plates[15]
	draw_texture_rect_region(plate,dest,Rect2(48,99,457,440),Color(.8,.96,1,a*.67))
	draw_rect(dest,Color(.76,.87,.92,.21*water))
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
		for i in 29:
			var z:=fposmod(i*.618,1)
			var index:=i%4
			var before:=smoothstep(.08+.138*i,.92+.154*i,age)
			if before<=.0:continue
			var drop:=smoothstep(13.9+2*z,15.56+1.92*z,age)
			if drop>=1: continue
			var lost:=smoothstep(0,.53,run.chase_press+run.mode_time*float(run.cause=="hands"))
			var lift:=.77+.35*z
			var u:=t*2.71+i*3.84
			var h:=sin(u)
			var surge:=.8*maxf(0,sin(u*.62))*cos(u*.52)
			var line_y:=127+fposmod(i*87.12,484)
			var close:=lerpf(101+387*z,477+h*48,1.0-smoothstep(3.22,15.0,age))
			var end_x:=cx-205+before*(close+203+77*surge)+lost*(381+200*z)-drop*(705+102*z)
			var tip:=Vector2(end_x,line_y+43*sin(.82*u)+213*drop)
			var w:=362*lift+maxf(.0,end_x-cx-208)
			var lean:=.19*sin(u*.51)+drop*.41+.23*z-.12
			var image:Texture2D=people["hand"+str(index)]
			if drop>.35: image=people.hand4
			elif h>0.95 and index==2:image=people.hand5
			arm(image,tip,w,lean,h,z,before*(1-drop))
	for i in 4:
		var at:float=[Run.PURSE_LOSS,Run.HEEL_LOSS,Run.OTHER_LOSS,Run.WIG_LOSS][i]
		var elapsed:=age-at
		if elapsed<0 or elapsed>3.42:continue
		var item:Texture2D=[paper.bag,paper.pump,paper.pump,paper.wig][i]
		var size:Vector2=[Vector2(48,36),Vector2(53,31),Vector2(53,31),Vector2(104,76)][i]
		var start:Vector2=[Vector2(-62,-171),Vector2(-13,-28),Vector2(5,-47),Vector2(34,-315)][i]
		var v:float=[-32,-178,-167,-137][i]
		var bounce:=maxf(0.0,-(start.y+v*elapsed+457*elapsed*elapsed))
		if bounce<=0:bounce=absf(sin(12*elapsed))*18.0*exp(-2*elapsed)
		var p:=Vector2(x+start.x-318*elapsed,615-bounce)
		var rot:float=minf(elapsed,1.25)*[2.41,-7.51,5.14,-3.34][i]
		var color:=Color("cfb1ac").lerp(Color("251f2a"),smoothstep(.48,2,elapsed))
		if i==0:draw_arc(p,27,rot+PI,rot+TAU,13,color,2,true)
		sprite(item,p,size,Vector2(.5,.5),rot,color)

func arm(img:Texture2D,tip:Vector2,w:float,lean:float,f:float,z:float,a:float):
	var points:=PackedVector2Array()
	var colors:=PackedColorArray()
	var h:=img.get_height()*minf(485,w)/img.get_width()
	# Keep the proximal end off screen. Knuckles, fingertips and wrist
	# curl at slightly different rates, including the final relaxing hand.
	for j in 5:
		var v:=j*.25-.5
		for i in 11:
			var u:=i*.1
			var offset:=Vector2(-(1-u)*w,v*h)
			var stretch:=smoothstep(.34,.7,u)
			offset.y+=f*17*stretch+v*f*19*smoothstep(.74,.98,u)
			offset.x-=f*f*17*absf(v)*smoothstep(.67,.99,u)
			points.append(tip+offset.rotated(lean))
			var value:=(.51+z*.59)*(.59+.57*u)
			colors.append(Color(value,value*.88,value*.86,a*smoothstep(.04,.44,u)))
	strip(img,points,colors,11)
