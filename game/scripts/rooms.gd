extends "res://scripts/mesh_art.gd"
## All coordinates in this layer are on the far side of the puppet.
const Companion=preload("res://scripts/companion.gd")
const Run=preload("res://scripts/journey.gd")
const LETTERS=preload("res://ui/inscription.otf")
var stage
var drops:=preload("res://scripts/wardrobe_flight.gd").new()
var props:Dictionary
var people:Dictionary
var paper:Dictionary
var express:Texture2D
var run:Run
var now:=0.0
var vx:=0.0
var power:=1.0

func refresh():
	run=stage.run
	props=stage.props
	people=stage.people
	paper=stage.actor.parts
	vx=run.x
	now=stage.now
	power=stage.power
	express=stage.coach if run.train_time>=0 and run.train_time<3.3 else null
	queue_redraw()

func glow(p:Vector2,wh:Vector2,c:Color,kind:="glow"):
	draw_texture_rect(props[kind],Rect2(p-wh*.5,wh),false,c)

func _draw():
	if run==null:return
	if run.action==Run.Action.CHASE:
		preload("res://scripts/flight_view.gd").corridor(self,run,stage.cx)
		# The released strap and hair pass behind her open fingers.
		drops.draw(self,run,paper)
	if vx>=Run.DARK:return
	if run.in_bar():bar()
	elif vx<6590:
		if stage.hall!=null and stage.on_screen(1816,110):stage.hall.outer_leaf(self,run.bar_open())
		street()
	if vx>=19410 and vx<23100: salon()
	if vx>21810 and vx<Run.DARK and run.mirror.passed: rail()
	if vx>16040 and vx<23650:passages()
	if vx<1880 or vx>13470 and vx<22880:
		for i in 27:
			var t:=now+i*3.37
			var x:float=stage.cx+fposmod(i*44.31+18*cos(t*.67)-stage.cx*1.07,1290)
			var p:=Vector2(x,fposmod(i*31.4+now*8+27*cos(.85*t),572))
			draw_circle(p,1.3+.44*cos(t),Color(1,.85,.7,.27+.12*sin(t)))

# Let both rooms light the floor as the door opens between them.
func passages():
	for edge in [18720,20000,21280,Run.Mirror.SEAM]:
		if not stage.on_screen(edge,365):continue
		if edge==21280 and run.mirror.laps>0:continue
		var light:=run.mirror.door() if edge==Run.Mirror.SEAM else 1.
		if light<=0.:continue
		var outside:bool=edge==Run.Mirror.SEAM
		var left:=Color("c85b3a") if edge<20000 else Color("e19870")
		var right:=Color("668fbb") if outside else (Color("c3aa93") if edge>=20000 else Color("aa5b78"))
		var openness:float=stage.window(vx-edge,-302.,-54.,61.,316.)
		var intensity:=.17+.15*openness
		# A soft cast shadow on both walls and a narrow strip of
		# reflected light from the next room along the jamb.
		for side in [-1,1]:
			var spill:=right if side<0 else left
			var origin:=Vector2(edge+side*12,355)
			var w:=292.-64.*openness
			draw_set_transform(Vector2(edge,-8),0.,Vector2(side,1))
			draw_texture_rect(props.grad,Rect2(0,0,w,744),false,Color(.018,.012,.026,.84*light))
			draw_set_transform(Vector2.ZERO)
			glow(origin+Vector2(side*133,28),Vector2(434,701),Color(spill,intensity*.55*light))
			glow(origin+Vector2(side*101,267),Vector2(513,123),Color(spill,intensity*light))
		if edge==21280:continue
		glow(Vector2(edge,619),Vector2(268,61),Color(.017,.011,.019,.89*light),"pool")
		if edge in [18720,20000]:
			# Light falls through the widening gap beside the door.
			var beam:=Color(right,.41*light*openness)
			glow(Vector2(edge+70,324),Vector2(67,691),beam)
			glow(Vector2(edge+21,623),Vector2(379,26),beam)

func bar():
	for lamp in [[-140,163],[-8,50],[370,133],[776,51],[992,150],[1211,52],[1625,331],[1825,98]]:
		var x:int=lamp[0]
		if stage.on_screen(x):
			var flick:=.17+.041*cos(now*2.61+x)+.009*cos(now*16+x)
			glow(Vector2(x,lamp[1]),Vector2(294,270),Color(1,.53,.17,flick))
			glow(Vector2(x,557),Vector2(365,109),Color(.99,.47,.19,flick*.39))
	if stage.on_screen(580):
		# A notification lights up on the plugged-in phone after the goodbye.
		var ping:float=stage.window(run.wave_age,.14,.25,1.36,2.11)
		var handset:=Vector2(580,383)
		glow(handset,Vector2(171,102),Color(.46,.76,1,.28*ping))
		draw_colored_polygon(PackedVector2Array([handset+Vector2(-38,-1),handset+Vector2(5,-5),handset+Vector2(38,0),handset+Vector2(-4,4)]),Color(.6,.84,.96,.72*ping))
	if stage.on_screen(80,540):
		# The companion has been there from the start. The wave only
		# comes after the protagonist actually turns back to her.
		var x:=-90.0
		glow(Vector2(x,593),Vector2(155,22),Color(.07,.03,.02,.86))
		var calling:=run.age+.47 if run.action==Run.Action.BYE else minf((vx-275.)/Run.SPEED,.47)
		if run.action==Run.Action.STOOL and run.speech in Run.Thoughts.FRIEND:calling=run.speech_time
		if run.mode==Run.Mode.DREAM:calling=minf(.55,run.mode_time-.48)*(1.-smoothstep(5.4,6.38,run.mode_time))
		var returned:=run.wave_age-.21
		companion(x,returned,calling)
		# The last warm light goes with the hand.
		var warm:=smoothstep(.0,.32,returned)*(1-smoothstep(1.67,2.82,returned))
		glow(Vector2(x+22,319),Vector2(128,147),Color(1,.64,.22,.146*warm))
	if stage.on_screen(1813):
		if not run.glances.unlatched and run.x>1450:
			var light:=smoothstep(1450.,1584.,run.x)*(.57+.17*sin(now*4.1))
			glow(run.knob(),Vector2(112,108),Color(1.,.66,.27,light))
		# The latch swings into the hallway. Its fluorescent tube casts
		# a slice of reflected light across the carpet.
		var open:float=run.bar_open()
		if open>.001:
			var pts:=PackedVector2Array([Vector2(1761,598),Vector2(1914,598),Vector2(1727,722),Vector2(1397,722)])
			draw_polygon(pts,PackedColorArray([Color(.73,.83,.96,.24*open),Color(.73,.72,.85,.21*open),Color(.4,.51,.75,.012),Color(.67,.79,.86,.015*open)]))
			draw_texture_rect_region(stage.hall.image,Rect2(1761,146,153,454),Rect2(1047,176,171,503),Color("5c697c"))
			glow(Vector2(1776,460),Vector2(119,299),Color(.27,.44,.79,.26*open))
			var w:=153.0*(1-open*.978)
			var plate:Texture2D=stage.plates[1]
			draw_texture_rect_region(plate,Rect2(1914-w,146,w,454),stage.Sumire.LEAF)
			draw_line(Vector2(1914-w,146),Vector2(1914-w,600),Color(.58,.36,.18,open),2.1,true)

func companion(x:float,answer:float,calling:float,amount:=1.0):
	Companion.draw(self,people,paper,Vector2(x,594),332.,now,calling,answer,amount)
	glow(Vector2(x+54,624),Vector2(153,26),Color(.044,.018,.018,.95*amount))
	sprite(props.stool,Vector2(x+54,620),Vector2(115,198),Vector2(.5,1),0,Color(1,1,1,amount))

func street():
	for n in [[2507,226],[2898,359],[3263,233],[3633,209],[4036,267],[4485,344],[4832,224],[5196,229],[5650,251]]:
		var x:float=n[0]
		if not stage.on_screen(x):continue
		var t:=power*.18+.042*cos(now*3+x)
		var cool:=x>4650 or int(x)%2==0 and x>3070
		var light:=Color(.34,.83,1,t) if cool else Color(1,.49,.27,t)
		glow(Vector2(x,n[1]),Vector2(249,295),light)
		for i in 7:
			var wave:=sin(i*4.15+now*2.52+x)
			glow(Vector2(x+wave*13,571+23*i),Vector2(140+52*wave,6+2*i),light)
	if stage.on_screen(2760,428): invitation()
	for n in [[3819,241],[Run.Glances.COAT,287],[5315,258]]:
		var x:float=n[0]
		if not stage.on_screen(x): continue
		var h:float=n[1]
		var woman:=x==Run.Glances.COAT
		var c:=Color("827a86") if x<4730 else Color("4f525a")
		if x==3819: c=Color("494961")
		if woman:
			# Both women breathe at exactly the same time, even their
			# reflections. Only the one behind her survives a look.
			var strength:=smoothstep(3930.,4510.,vx)
			var gone:=smoothstep(.08,.82,run.glances.coat)
			c=Color("c69894").lerp(Color("ffe5ce"),gone)
			glow(Vector2(x,376),Vector2(197,362),Color(.98,.24,.25,strength*(.23+.25*gone)))
			red_reflection(x,1.)
			if strength>0. and gone<1.:
				var twin:=Run.Glances.TWIN
				var alpha:=strength*(1.-gone)
				var height:=h+1.46*sin(now*2.13+x)
				red_reflection(twin,alpha)
				glow(Vector2(twin,557),Vector2(129,19),Color(.04,.01,.02,.84*alpha))
				glow(Vector2(twin,405),Vector2(236,366),Color(.89,.17,.23,.24*alpha))
				sprite(people.red,Vector2(twin,555),Vector2(.33*h,height),Vector2(.5,1),.01*sin(now+x),Color(c,alpha))
		glow(Vector2(x,555),Vector2(135,14),Color(.03,.018,.034,.94))
		sprite(people.red if woman else people.hawk2,Vector2(x,555),Vector2(.33*h,h+1.46*sin(now*2.13+x)),Vector2(.5,1),.01*sin(now+x),c)
		if woman:
			sprite(people.hawk2,Vector2(x+79,560),Vector2(93,302),Vector2(.5,1),-.045,Color("716b7b"))
	if stage.on_screen(4075,1100):
		var x:=3850+fposmod(now*493,2890)-1450
		if x>3070 and x<4840:
			var a:float=stage.window(x,3070,3500,4370,4840)
			sprite(props.taxi1,Vector2(x,568),Vector2(413,154),Vector2(.5,1),0,Color(.69,.61,.62,a))
			glow(Vector2(x+232,499),Vector2(210,87),Color(.98,.91,.42,.65*a))
			glow(Vector2(x-210,578),Vector2(175,47),Color(.95,.09,.14,.42*a))

func red_reflection(x:float,a:float):
	# Broken strips of neon on the wet pavement, washed out by the taxi.
	for i in 12:
		var wave:=sin(i*2.84+now*2.6)
		var shine:=a*(1.-i/12.)
		glow(Vector2(x+8.*wave,563+9*i),Vector2(74+22*wave,9),Color(.94,.13,.18,.52*shine))

# Feet in each drawing. The anchor of a bow is at his shoes,
# far behind the axis of the shoulders.
const CALLER_FEET:=[
	Vector2(.166,.355),Vector2(.212,.48),Vector2(.318,.65),
	Vector2(.28,.603),Vector2(.131,.67),Vector2(.337,.62),Vector2(.265,.46)]
const CALLER_EYES:=[.53,.344,.50,.886,.645,.464,.836]

func invitation():
	var h:=run.hawk_age
	var late:=maxf(0,h-run.hawk_leave) if run.hawk_response!=0 else .0
	var x:=run.caller()
	var approach:=smoothstep(2525,2780,vx)
	var answered:=run.hawk_response==1
	var startle:=exp(-pow((late-.29)/.156,2)) if answered else 0.
	var nod:float=stage.window(late,.76,1.117,1.21,1.56) if answered else 0.
	var away:=smoothstep(1.43,1.89,late) if answered else smoothstep(.0,.53,late)
	var id:=2 if approach<.12 else (3 if approach<.48 else (4 if approach<.84 else 0))
	if answered:
		if late>.058:id=5
		if late>.165:id=1
		if late>.61:id=5
		if late>.79:id=4
		if late>.926:id=6
	elif late>.033:
		id=4
	if away>.27:id=3
	if away>.79:id=2
	var clock:=h-late
	var step:=sin(PI*smoothstep(.0,.69,clock))-sin(PI*smoothstep(.76,1.46,clock))+.65*sin(PI*smoothstep(1.49,2.07,clock))
	step*=1.-smoothstep(.0,.37,late)
	var back:=sin(PI*smoothstep(.14,.58,late))
	var arm:=sin(PI*smoothstep(-.03,.91,h))
	# The head gives a quick double take. The palm hangs in the air
	# a moment longer before he springs back and bows.
	var texture:Texture2D=people["hawk"+str(id)]
	var height:float=[346,340,346,346,346,344,332][id]
	var width:=height*texture.get_width()/texture.get_height()
	var feet:Vector2=CALLER_FEET[id]
	var mid:float=(feet.x+feet.y)*.5
	var eye:float=CALLER_EYES[id]
	var angle:=sin(PI*approach)+sin(PI*away)
	var take:=exp(-pow((late-.65)/.097,2)) if answered else 0.
	var target:float=lerpf(2.,40.,smoothstep(.08,.63,approach)*(1.-smoothstep(.06,.98,away)))
	target-=39.*stage.window(late,.06,.175,.523,.8) if answered else 0.
	target+=-24.*startle+13.*take+36.*nod
	var yaw:float=target-(eye-mid)*width+2.2*sin(now*2.41)
	var pts:=PackedVector2Array()
	for j in 21:
		var v:=j/20.
		for k in 15:
			var u:=k/14.
			var shoulders:=1.-smoothstep(.157,.64,v)
			var hand:=smoothstep(.61,.84,u)*(1.-smoothstep(.3,.47,v))
			var shoe:=smoothstep(.44,.966,v)
			var p:=Vector2((u-mid)*width,height*(v-1))
			p.x+=shoulders*yaw-.117*p.x*angle*(1.-smoothstep(.42,.86,v))
			p.y+=shoulders*(1.72*sin(now*2.13)-7.*startle+14.*nod+3.*arm)
			p.y+=absf(step)*4.*(1.-shoe)
			var right:=smoothstep(feet.x,feet.y,u)
			# Keep the weight on one leg as the other clears the kerb.
			var split:=lerpf(-.5,.5,right)
			var spread:=lerpf(31.,41.,absf(step))-width*(feet.y-feet.x)
			p.x+=shoe*(spread*split+split*21.*step-6.*back)
			var carry:=1.-right if step<0 else right
			p.y-=shoe*(absf(step)*15.*carry+back*11.*(1.-right))
			if id==0:
				p.x+=hand*(15.*arm-7.*absf(step)-43.*smoothstep(.0,.117,late))
				p.y+=hand*(25.*(1.-approach)+9.*sin(h*4.8)-14.*arm)
			if id in [1,5]:
				p.x+=hand*10.*sin(late*16.)*exp(-1.4*late)
				p.y+=hand*(12.*startle+21.*smoothstep(.54,.81,late))
			if id==6:
				p.y+=37.*(nod-1.)*shoulders
				p.x+=2.6*sin((late-.12)*18.)*stage.window(u,.35,.45,.62,.84)*stage.window(v,.26,.41,.54,.62)
			pts.append(p+Vector2(x,600))
	glow(Vector2(x,599),Vector2(156,22),Color(.02,.011,.022,.93))
	strip(texture,pts,PackedColorArray([Color("beaaa3")]),15)

# The lower shelf cuts off the bust, cuffs and fingertips on the same
# plane. Work at the scale of the reflected head, inside the two bulbs.
func vanity_piece(tex:Texture2D,origin:Vector2,top:Vector2,base:Vector2,width:float,tint:Color,region:=Rect2()):
	var pts:=PackedVector2Array()
	var col:=PackedColorArray()
	var side:=(base-top).orthogonal().normalized()*width*.5
	for j in 15:
		var p:=top.lerp(base,j/14.)
		for i in [-1,1]:
			var point:Vector2=p+side*i
			pts.append(origin+point)
			col.append(Color(tint,tint.a*(1.-smoothstep(42.,52.,point.y))))
	strip(tex,pts,col,2,region)

func vanity_double(t:float,delta:float,a:float):
	var pos:=Vector2(20633.+clampf(delta*.14,-20.,16.),312.)
	var tint:=Color(.82,.71,.71,a*.96)
	# Carry one local clock through the first steps away from the mirror.
	# The face waits for us to lower our hand before it smiles.
	if run.mirror_depart>=0.:t=4.11+run.mirror_depart
	var nod:float=stage.window(t,.55,1.54,2.18,2.84)
	var lift:float=stage.window(t,2.77,3.26,4.82,5.63)
	var bend:float=stage.window(t,2.85,3.41,4.51,5.19)
	var smile:=smoothstep(3.51,3.85,t)
	var pose:=Vector2(3.6*lift,1.5*sin(now*2.15)+8.*nod-2.*lift)
	var head:=pose+Vector2(3.1*bend-4.*nod,-19.+3.*nod)
	var tilt:=.022*sin(now*.88)+.166*bend-.08*nod-.14*smile
	var robe:=not run.active_salon or t>=2.11
	var jacket:Texture2D=paper.robe_f if robe else paper.blouse_f
	var sleeve:Texture2D=paper.robe_cuff if robe else paper.blouse_cuff
	# The palm first meets the cheek. When the real hand leaves it
	# slides across one eye, then hides the smile on its way down.
	var cover:=smoothstep(3.59,4.09,t)
	var elbow:=Vector2(33.+8.*lift,77.-24.*lift)
	var wrist:=(elbow+Vector2(-6.,21.)).lerp(head+Vector2(25.-6.*cover,27.),lift)
	wrist+=Vector2(4.,-10.)*sin(lift*PI)
	var seam:=pose+Vector2(31.,7.-6.*lift)
	vanity_piece(sleeve,pos,pose+Vector2(-28.,9.),Vector2(-43.-7.*nod,76.),33.,tint)
	vanity_piece(sleeve,pos,seam,elbow,32.,tint)
	vanity_piece(jacket,pos,pose-Vector2(0,5),pose+Vector2(-3.*lift,113.),88.,tint)
	sprite(paper.head3,pos+head,Vector2(72.,73.),Vector2(.5,.5),tilt,tint)
	if smile>0.:
		sprite(paper.smile,pos+head,Vector2(72.,73.),Vector2(.5,.5),tilt,Color(tint,tint.a*smile))
	if lift>.002:
		vanity_piece(sleeve,pos,elbow,wrist,-33.,tint,Rect2(0,sleeve.get_height()*.45,sleeve.get_width(),sleeve.get_height()*.55))
		var angle:=(-.21-.4*cover)*sin(PI*lift)+.173*lift-.21*cover
		var tip:=wrist+Vector2(-3.,-34.).rotated(angle)
		vanity_piece(paper.cheek,pos,tip,wrist+Vector2(3.,3.),-20.,tint)
	glow(pos,Vector2(158,138),Color(.93,.47,.51,a*(.11+.04*sin(now))))

func salon():
	if stage.on_screen(Run.VANITY,600) and run.mirror.laps==0:
		var t:=run.age if run.action==Run.Action.VANITY else 0.0
		var delta:=vx-Run.VANITY
		var a:float=stage.window(delta,-302,-92,174,424)
		if a>.0: vanity_double(t,delta,a)
		var intensity:=1-run.mirror_black()
		if not run.active_salon:
			var h:=run.handle()
			var pull:float=clampf((346-h.y)/18,0,1)
			var swing:float=pull*(.32-.08*cos(10*t))
			glow(Vector2(h.x+5,391),Vector2(142,37),Color(.06,.034,.029,.97-pull*.61))
			draw_set_transform(h,-swing)
			draw_arc(Vector2(0,23),23,PI,TAU,21,Color("371910"),4.5,true)
			draw_arc(Vector2(0,23),24,PI,TAU,21,Color("ad825c"),1.1,true)
			draw_set_transform(Vector2.ZERO)
			sprite(paper.bag,h+Vector2(0,28).rotated(-swing),Vector2(62,42),Vector2(.5,.5),-swing)
		for i in 6:
			var p:=Vector2(20633+81*(1 if i%2 else -1),241+floori(i/2.0)*47)
			glow(p,Vector2(87,119),Color(1,.76,.46,.38*power*intensity))
		lockers()
		if stage.plates.has(17):looping_room()
	if stage.on_screen(21130,86) and run.mirror.laps==0:
		salon_sign(21130.)
	if stage.on_screen(21890,718):
		if stage.plates.has(17):
			if stage.on_screen(21542):broadcast(stage.plates[17])
			if stage.on_screen(21771):wigs(stage.plates[17])
		var bulb:=Vector2(22153,201)
		glow(bulb,Vector2(345,403),Color(.95,.31,.36,.24*power))

func salon_sign(where:float):
	var sign:=Vector2(where,181)
	draw_set_transform(sign,-.055)
	draw_rect(Rect2(-60,-21,120,45),Color("100c0bd9"))
	draw_rect(Rect2(-59,-23,118,42),Color("c1a485"))
	draw_rect(Rect2(-55,-19,110,34),Color("66362f"),false,1.1)
	draw_string(LETTERS,Vector2(-54,7),"撮影中" if run.saw_face else "撮影禁止",HORIZONTAL_ALIGNMENT_CENTER,108,22,Color("652e2b"))
	draw_set_transform(Vector2.ZERO)
	if run.saw_face:
		glow(sign,Vector2(179,81),Color(.98,.13,.1,.26+.13*sin(now*4.)))
		draw_circle(sign+Vector2(-45,1),4.,Color("931821"))

func looping_room():
	var m:=run.mirror
	# Two identical rooms touch, exactly twelve steps apart. When the
	# figures meet, only the light beyond the door goes out and comes back.
	var tile:Texture2D=stage.plates[17]
	if m.laps and stage.on_screen(21290,520):
		draw_texture_rect(tile,Rect2(21260-m.SPAN,-5,1320,730),false)
		draw_texture_rect(tile,Rect2(21260,-5,1320,730),false)
	var opening:=m.door()
	if opening<1 and stage.on_screen(m.SEAM,850):
		var rect:=Rect2(21260+m.SPAN,-5,1320,730)
		draw_texture_rect(tile,rect,false,Color(1,1,1,1-opening))
		draw_rect(rect,Color(.023,.019,.042,.93*sin(PI*opening)))

func lockers():
	# A bank of old steel lockers. The red tag is still moving
	# when the dress inside comes into view.
	const X:=20813.0
	glow(Vector2(20977,582),Vector2(513,63),Color(.024,.017,.018,.95))
	draw_rect(Rect2(X-6,155,345,431),Color(.054,.021,.019,.81))
	draw_texture_rect(props.bank,Rect2(X,149,332,437),false,Color("d4cbb0"))
	glow(Vector2(X+31,209),Vector2(195,283),Color(.86,.13,.18,.16*power))
	var past:=smoothstep(21091,21144,vx)
	var peek:=past*(1-smoothstep(21349,21510,vx))
	var pull:float=peek*(.69+.044*cos(4.63*now))
	var anchor:=Vector2(X+250,159)
	draw_rect(Rect2(anchor.x-80,anchor.y,80,418),Color("160f10"))
	if peek>.01:
		sprite(props.frock,anchor+Vector2(-41,37),Vector2(66,338),Vector2(.5,0),.019*cos(2*now),Color("a5847c"))
	draw_set_transform(anchor,.0,Vector2(1-.7*pull,1+.025*pull))
	draw_texture_rect(props.door,Rect2(-80,0,80,418),false,Color("d4cbb0").darkened(.24*pull))
	draw_set_transform(Vector2.ZERO)
	var tag:=anchor+Vector2(-65*(1-.7*pull),197*(1+.025*pull))
	var ring:float=.07*sin(now*3.21)+.54*peek*sin(14*now)
	glow(tag,Vector2(104,153),Color(1,.45,.26,.14+.31*peek))
	sprite(props.key,tag,Vector2(20,43),Vector2(.49,.14),ring,Color("f5ded4"))
	for i in 4:
		if i==2:draw_set_transform(anchor,.0,Vector2(1-.7*pull,1+.025*pull))
		else:draw_set_transform(Vector2(X+42+83*i,239))
		var p:=Vector2(-40,80) if i==2 else Vector2.ZERO
		draw_rect(Rect2(p.x-18,p.y-10,36,20),Color("593c28"))
		draw_rect(Rect2(p.x-16.5,p.y-9,33,17),Color("b6a084"))
		draw_string(LETTERS,p+Vector2(-17,5),str(402+i),HORIZONTAL_ALIGNMENT_CENTER,34,14,Color("341e18"))
		draw_set_transform(Vector2.ZERO)

func broadcast(plate:Texture2D):
	# The same empty rows as in the cinema momentarily emerge from static.
	var tv:=Vector2(21379,336)
	var flash:float=stage.window(vx,21457,21483,21524,21545)
	var snow:=.11+.26*absf(sin(now*26))
	glow(tv,Vector2(191,143),Color(.49,.81,.98,.12+.14*snow))
	if flash>0:
		draw_texture_rect_region(props.filmrow,Rect2(tv.x-33,tv.y-23,68,46),Rect2(112,0,476,333),Color(.76,.87,.93,flash))
	for i in 11:
		var p:=tv+Vector2(15*sin(i+now*26),21*sin(4.31*i+31*now))
		draw_line(p-Vector2(17,0),p+Vector2(17,0),Color(.76,.93,1,.23+snow*.55),1.24)
	var fan:=Vector2(21514,331)
	var p:=PackedVector2Array()
	var uv:=PackedVector2Array()
	for i in 32:
		var spoke:=Vector2.from_angle(i*TAU/32)
		p.append(fan+spoke*36)
		uv.append((Vector2(246,332)+spoke.rotated(-now*5.6)*35)/plate.get_size())
	draw_polygon(p,PackedColorArray([Color(1,1,1,.77)]),uv,plate)
	for i in 12:
		var n:=Vector2.from_angle(i*PI/12)*37
		draw_line(fan+n,fan-n,Color(.32,.24,.16,.82),.83,true)
	draw_circle(fan,8,Color("64452e"))
	draw_arc(fan-Vector2(1,1),6,PI,TAU,8,Color("c1a175"),.95,true)

func wigs(plate:Texture2D):
	# Five heads, one after another. The faces are a sliver sampled
	# from the protagonist's own eyes. One keeps watching after she passes.
	for i in 5:
		var source:Vector2=[Vector2(389,144),Vector2(476,144),Vector2(569,148),Vector2(386,267),Vector2(477,267)][i]
		var p:=Vector2(21260,-5)+source*Vector2(1.03125,1.013889)
		var looked:=smoothstep(21739+56*i,21836+56*i,vx)
		if i!=4:looked*=1-smoothstep(21966+43*i,22064+43*i,vx)
		elif run.triggered.has("wigs"):looked=1.
		var src:=Rect2(source.x-27,source.y-33,54,62)
		var dir:=.83*sin(3.3*now+i*1.52)+.85*sin(1.26*now)
		draw_set_transform(p-Vector2(0,1),.058*looked+.011*dir)
		draw_texture_rect_region(plate,Rect2(-28,-33,56,63),src)
		draw_set_transform(Vector2.ZERO)
		if looked>0:
			# Feather the eye sockets into the plaster, preserving its
			# original cheek, jaw line and shadows.
			var face:Texture2D=paper.head2
			var centre:=p+Vector2(.33+3.4*looked,1)
			for side in [-1,1]:
				var socket:=centre+Vector2(5.35*side,0.17*side)
				var points:=PackedVector2Array([socket])
				var pos:=Vector2(.642+side*.109,.503)
				var uv:=PackedVector2Array([pos])
				var ink:=Color(.9,.78,.72,looked)
				var colors:=PackedColorArray([ink])
				var indices:=PackedInt32Array()
				for k in 16:
					var dir_eye:=Vector2.from_angle(k*TAU/16)
					points.append(socket+dir_eye*Vector2(6.5,4.05))
					uv.append(pos+dir_eye*Vector2(.117,.09))
					colors.append(Color(ink,0))
					indices.append_array([0,k+1,1+(k+1)%16])
				# The small pupil, caught light and shadow below the lid
				# remain readable at the resolution of a phone screen.
				var pupil:=socket+Vector2(.72,0)
				RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,points,colors,uv,[],[],face.get_rid())
				draw_line(socket+Vector2(-3.6,-.24),socket+Vector2(3.6,-.6),Color(.13,.084,.072,.82*looked),1.2,true)
				draw_circle(pupil,1.69,Color(.084,.057,.043,.96*looked))
				draw_circle(pupil-Vector2(-.85,.49),.71,Color(.96,.84,.72,.88*looked))
			draw_line(centre+Vector2(-2.4,7.3),centre+Vector2(2,7.4),Color(.26,.071,.067,.63*looked),1.13,true)

func rail():
	if stage.plates.has(18) and vx<24100 and (stage.parallel.visible or express!=null):
		# The opposite platform and train are behind the railing and
		# station furniture. Restore the painted foreground in world space.
		var plate:Texture2D=stage.plates[18]
		if express!=null:train_passing()
		for piece in [Rect2(0,382,1267,169),Rect2(609,155,367,127),Rect2(1002,240,267,152),Rect2(117,66,67,334)]:
			draw_texture_rect_region(plate,Rect2(Vector2(22540,-5)+piece.position*Vector2(1.03125,1.013889),piece.size*Vector2(1.03125,1.013889)),piece)
	elif express!=null:train_passing()
	if vx<29100:
		for x in [22708,23171,23701,24031,24968,25446,26630,27494,27827,28772]:
			if stage.on_screen(x):
				glow(Vector2(x,94),Vector2(473,217),Color(.72,.87,1,.15*power))
				glow(Vector2(x,624),Vector2(464,125),Color(.73,.88,1,.093))
	# The second hand retreats a notch each second. At the other
	# platform even the minute hand goes backwards.
	for x in [24398,28180]:
		if not stage.on_screen(x,56): continue
		var p:=Vector2(x,196)
		var rewind:=0.
		if x==Run.Glances.CLOCK:
			rewind=smoothstep(.02,.61,run.glances.clock)
			var pulse:float=stage.window(vx,24140.,24419.,24620.,24830.)*(.69+.29*sin(now*5.1))
			glow(p,Vector2(231,231),Color(1.,.75,.38,.4*pulse))
		draw_line(p-Vector2(0,149),p,Color("353942"),7)
		draw_circle(p,37,Color("252933"))
		# Reverse the platform clock in whole-second ticks.
		for r in range(33,0,-1):
			var tint:=Color("878379").lerp(Color("f3ebd5"),1.0-r/33.0)
			draw_circle(p,r,Color(tint,.49 if r>27 else 1.0))
		for k in 12:
			var dir:=Vector2.from_angle(k*PI/6)
			draw_line(p+dir*(24.0 if k%3==0 else 26.5),p+dir*30,Color("805337"),1.52,true)
		var late:bool=x>Run.HOME-300
		var time:=floorf(now)+smoothstep(.85,.995,fposmod(now,1))
		for k in 3:
			var angle:float=[-.527,3.96-.16*time*float(late),4.51-TAU*time/60][k]
			if k==1:angle*=1.-rewind
			if k==2 and rewind>0.:
				var stamp:=floorf(now-run.glances.clock)
				angle=(1.-rewind)*fposmod(4.51-TAU*stamp/60.,TAU)-TAU*rewind
			var needle:Vector2=Vector2.from_angle(angle-PI/2)*[18.0,26.0,32.0][k]
			draw_line(p,p+needle,Color("91371d") if k==2 else Color("3c2a1d"),3.25-k*.93,true)
		draw_circle(p,3.1,Color("3d281b"))
	if stage.on_screen(29365,265) and stage.plates.has(23):laundry()
	# The last pole is a step further from the kerb. A player stopping
	# beside it can always see the face and the hand, even mid-transfer.
	if stage.on_screen(30240,145):
		var tone:=Color("98818d").lerp(Color.BLACK,smoothstep(28750,30560,vx))
		sprite(props.pole,Vector2(30240,357),Vector2(78,762),Vector2(.5,.5),0,tone)
	if stage.on_screen(30415,1260):
		var opacity:=1-smoothstep(30586,31376,vx)
		glow(Vector2(30991,52),Vector2(330,417),Color(1,.66,.28,.35*opacity))
		glow(Vector2(30991,599),Vector2(530,181),Color(1,.75,.38,.17*opacity))
		if vx>29900:
			var dark:=smoothstep(29900,30360,vx)*(.21+.65*run.motion.sight)
			draw_set_transform(Vector2(vx-850,0))
			draw_texture_rect(props.grad,Rect2(0,0,890,720),false,Color(.008,.004,.016,dark))
			draw_set_transform(Vector2.ZERO)

func laundry():
	# She is only visible through the shop glass. The teal cast and
	# the bars in front of her tie her to the stopped machines.
	# The washer catches a piece of red fabric before the woman returns.
	# Its local clock keeps moving if the player stops on the sound.
	var glint:float=stage.window(run.glances.glint,.0,.15,.27,.63)
	var sight:float=stage.window(run.glances.reflection,.0,.28,1.31,1.93)
	var feet:=Vector2(Run.Glances.LAUNDRY,528)
	if glint>0.:
		var centre:=feet+Vector2(8,-107)
		glow(centre,Vector2(105,146),Color(.89,.036,.04,.85*glint))
		var start:float=run.glances.glint*7.
		draw_arc(centre,19.,start,start+2.55,17,Color(.79,.079,.055,.72*glint),6.2,true)
		glow(feet+Vector2(3,78),Vector2(133,30),Color(.83,.035,.08,.41*glint))
	if sight>0.:
		sprite(people.red,feet,Vector2(87,262),Vector2(.5,1),0.,Color(1.04,.92,.98,.72*sight))
		draw_rect(Rect2(29373,262,6,265),Color(.08,.15,.16,.83*sight))
		draw_rect(Rect2(29305,358,99,8),Color(.37,.61,.57,.33*sight))
		glow(feet,Vector2(166,33),Color(.14,.05,.11,.8*sight))
	# The drums coast to a halt in sequence. Keep handles and mullions still.
	for i in 4:
		var pos:=Vector2(28940.+[407.,455.,501.,548.][i]*1320./1280.,422.)
		var end:=29245.+i*106.
		var stop:=smoothstep(end-187.,end,vx)
		var roll:=now*(3.6+i*.45)
		var wobble:=.66*sin(roll*2.)*(1.-stop)
		var color:=Color(.54,.83,.82,.13*(1.-stop))
		draw_arc(pos,11.+wobble,roll,roll+2.76,14,color,3.,true)
		glow(pos+Vector2.from_angle(roll)*9.,Vector2(17,12),Color(.72,.84,.81,.31*(1.-stop)))
	var light:=.85+.065*sin(now*21.)
	glow(Vector2(29375,272),Vector2(449,178),Color(.47,.97,.86,.14*light))
	glow(Vector2(29377,613),Vector2(433,85),Color(.32,.79,.71,.11*light))

func train_passing():
	var center:float=run.express_edge()+357
	for i in 2:
		var p:=Vector2(center+i*711,99)
		var width:=minf(714,23840-(p.x-357))
		if width<.1:continue
		var source:=Rect2(Vector2.ZERO,express.get_size()*Vector2(width/714,1))
		draw_texture_rect_region(express,Rect2(p.x-357,p.y,width,382),source,Color("8e8d9a"))
		glow(p+Vector2(-316,121),Vector2(128,145),Color(1,.72,.42,.21))
		glow(p+Vector2(-138,458),Vector2(714,55),Color(1,.73,.48,.088))
