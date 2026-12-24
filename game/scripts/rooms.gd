extends "res://scripts/mesh_art.gd"
## All coordinates in this layer are on the far side of the puppet.
const Run=preload("res://scripts/journey.gd")
const LETTERS=preload("res://ui/inscription.otf")
var stage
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
	if run.train_time>=0 and run.train_time<3.3:
		if express==null:express=preload("res://scripts/plates.gd").picture("coach")
	else:express=null
	queue_redraw()

func glow(p:Vector2,wh:Vector2,c:Color,kind:="glow"):
	draw_texture_rect(props[kind],Rect2(p-wh*.5,wh),false,c)

func _draw():
	if run==null or vx>=Run.DARK: return
	if vx<2790: bar()
	if vx>1410 and vx<6590: street()
	if vx>=19410 and vx<23100: salon()
	if vx>21810 and vx<Run.DARK: rail()
	if vx<1880 or vx>13470 and vx<22880:
		for i in 27:
			var t:=now+i*3.37
			var x:float=stage.cx+fposmod(i*44.31+18*cos(t*.67)-stage.cx*1.07,1290)
			var p:=Vector2(x,fposmod(i*31.4+now*8+27*cos(.85*t),572))
			draw_circle(p,1.3+.44*cos(t),Color(1,.85,.7,.27+.12*sin(t)))

func bar():
	for lamp in [[15,75],[207,152],[522,107],[957,177],[1215,333],[1500,231],[1783,203],[1963,332]]:
		var x:int=lamp[0]
		if stage.on_screen(x):
			var flick:=.17+.041*cos(now*2.61+x)+.009*cos(now*16+x)
			glow(Vector2(x,lamp[1]),Vector2(294,270),Color(1,.53,.17,flick))
			glow(Vector2(x,557),Vector2(365,109),Color(.99,.47,.19,flick*.39))
	if stage.on_screen(80,540):
		# The companion has been there from the start. The wave only
		# comes after the protagonist actually turns back to her.
		var x:=-90.0
		glow(Vector2(x,593),Vector2(155,22),Color(.07,.03,.02,.86))
		var calling:=run.action==Run.Action.BYE or vx>275 and vx<354
		var answer:=run.wave_age
		var id:=1 if calling else 0
		if answer>=-.01 and answer<3.52:id=2
		var raise:=smoothstep(.0,.36,answer)*(1-smoothstep(2.3,3.16,answer))
		var guest:Texture2D=people["friend"+str(id)]
		var mesh:=PackedVector2Array()
		var c:=PackedColorArray()
		for j in 17:
			var t:=j/16.0
			for k in 12:
				var u:=k/11.0
				var point:=Vector2(x+(u-.5)*135,594+(t-1)*332)
				point.x+=1.26*(1-t)*sin(now*1.64)
				point.y+=(1-t)*1.5*cos(now*2.06)+raise*(1-t)*.72*sin(now*4)
				if id==2:
					var weight:=smoothstep(.46,.71,u)*(1-smoothstep(.22,.42,t))
					point.x+=weight*raise*6.3*sin(11.51*answer)
					point.y+=weight*5.3*(1-raise)
				mesh.append(point)
				c.append(Color("efcfa8"))
		strip(guest,mesh,c,12)
		glow(Vector2(-36,624),Vector2(153,26),Color(.044,.018,.018,.95))
		sprite(props.stool,Vector2(-36,620),Vector2(115,198),Vector2(.5,1))
	if stage.on_screen(1813):
		# The latch swings into the dark reveal and the street projects
		# a slice of reflected light across the carpet.
		var open:float=run.bar_open()
		if open>.001:
			var pts:=PackedVector2Array([Vector2(1761,598),Vector2(1914,598),Vector2(1727,722),Vector2(1397,722)])
			draw_polygon(pts,PackedColorArray([Color(.73,.83,.96,.24*open),Color(.73,.72,.85,.21*open),Color(.4,.51,.75,.012),Color(.67,.79,.86,.015*open)]))
			draw_rect(Rect2(1761,146,153,454),Color(.018,.016,.039))
			glow(Vector2(1776,460),Vector2(119,299),Color(.27,.44,.79,.26*open))
			var w:=153.0*(1-open*.978)
			var plate:Texture2D=stage.plates[1]
			draw_texture_rect_region(plate,Rect2(1914-w,146,w,454),Rect2(951,149,148,448))
			draw_line(Vector2(1914-w,146),Vector2(1914-w,600),Color(.58,.36,.18,open),2.1,true)

func street():
	for n in [[2267,256],[2537,349],[2890,307],[3104,344],[3541,211],[3742,204],[4395,198],[4743,114],[5076,271],[5539,193],[5720,300]]:
		var x:float=n[0]
		if not stage.on_screen(x):continue
		var t:=power*.18+.042*cos(now*3+x)
		var cool:=x>4650 or int(x)%2==0 and x>3070
		var light:=Color(.34,.83,1,t) if cool else Color(1,.15,.18,t)
		glow(Vector2(x,n[1]),Vector2(249,295),light)
		for i in 7:
			var wave:=sin(i*4.15+now*2.52+x)
			glow(Vector2(x+wave*13,571+23*i),Vector2(140+52*wave,6+2*i),light)
	if stage.on_screen(2580,810):
		var h:=run.hawk_age
		var late:=maxf(0,h-run.hawk_leave) if run.hawk_response else .0
		var id:=0
		if run.hawk_response==1: id=1
		if run.hawk_response==2 or late>2.3:id=2
		var x:=2596+36*smoothstep(.03,.72,h)-20*smoothstep(0,.38,late)
		var recoil:=exp(-pow((late-.21)/.19,2))*float(id==1)
		var tx:Texture2D=people["hawk"+str(id)]
		glow(Vector2(x,599),Vector2(151,17),Color(.025,.015,.012,.92))
		sprite(tx,Vector2(x,600),Vector2([152,120,108][id],346+2.1*sin(2*now)+9*recoil),Vector2([.27,.45,.5][id],1),-.02+recoil*-.08,Color("b8a8a0"))
	for n in [[3819,241],[4500,287],[5315,258]]:
		var x:float=n[0]
		if not stage.on_screen(x): continue
		var h:float=n[1]
		var woman:=x==4500
		var c:=Color("827a86") if x<4730 else Color("4f525a")
		if x==3819: c=Color("494961")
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

func salon():
	if stage.on_screen(Run.VANITY,600):
		var mirror:=Vector2(20633,312)
		var t:=run.age if run.action==Run.Action.VANITY else 0.0
		var delta:=vx-Run.VANITY
		var a:float=stage.window(delta,-302,-92,174,424)
		if a>.0:
			var color:=Color(.76,.62,.66,a*.94)
			var pos:=mirror+Vector2(clampf(delta*.14,-24,21),.89*sin(now*2.15))
			# After the bulbs return the old robe remains inside the glass.
			var late:=run.active_salon and (t>=2.11 or (run.mirror_depart>=0 and run.mirror_depart<1.5))
			var costume:Texture2D=paper.robe_f if not run.active_salon or late else paper.blouse_f
			sprite(costume,pos+Vector2(0,31),Vector2(85,51),Vector2(.5,.5),0,color)
			var face:Texture2D=paper.smile if late else paper.head3
			sprite(face,pos-Vector2(0,19),Vector2(72,67),Vector2(.5,.5),.021*sin(now*.87),color)
			glow(pos,Vector2(158,138),Color(.93,.47,.51,.11+.04*sin(now)))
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
			var p:=Vector2(20633+74*(1 if i%2 else -1),241+floori(i/2.0)*47)
			glow(p,Vector2(87,119),Color(.98,.32,.44,.38*power*intensity))
		var sign:=Vector2(20916,186)
		draw_set_transform(sign,-.055)
		draw_rect(Rect2(-60,-21,120,45),Color("100c0bd9"))
		draw_rect(Rect2(-59,-23,118,42),Color("c1a485"))
		draw_rect(Rect2(-55,-19,110,34),Color("66362f"),false,1.1)
		draw_string(LETTERS,Vector2(-54,7),"撮影中" if run.saw_face else "撮影禁止",HORIZONTAL_ALIGNMENT_CENTER,108,22,Color("652e2b"))
		draw_set_transform(Vector2.ZERO)
	if stage.on_screen(21890,718):
		if stage.on_screen(21563):
			var fan:=Vector2(21544,399)
			for i in 4:
				var dir:=Vector2.from_angle(now*7.2+i*PI*.5)
				glow(fan+dir*18,Vector2(55,49),Color(.55,.46,.38,.46))
		var bulb:=Vector2(22153,201)
		glow(bulb,Vector2(345,403),Color(.95,.31,.36,.24*power))
		var mirror:=Vector2(22003,341)
		if run.saw_face:
			sprite(paper.head3,mirror+Vector2(6,0),Vector2(77,73),Vector2(.51,.5),0,Color("64545498"))
		for i in 5:
			var p:=Vector2(21423+21*sin(i+8*now),358+(i-2)*9)
			draw_line(p-Vector2(25,0),p+Vector2(22,0),Color(.82,.83,.77,.24),1.6)

func rail():
	if express!=null:
		var center:float=stage.cx+1465-980*run.train_time
		for i in 2:
			var p:=Vector2(center+i*711,99)
			draw_texture_rect(express,Rect2(p.x-357,p.y,714,382),false,Color("8e8d9a"))
			glow(p+Vector2(-316,121),Vector2(128,145),Color(1,.72,.42,.21))
			glow(p+Vector2(-138,393),Vector2(714,55),Color(1,.73,.48,.112))
	if vx<29100:
		for x in [22708,23171,23701,24031,24968,25446,26630,27494,27827,28772]:
			if stage.on_screen(x):
				glow(Vector2(x,94),Vector2(473,217),Color(1,.74,.39,.15*power))
				glow(Vector2(x,624),Vector2(464,125),Color(1,.68,.4,.093))
	# The second hand retreats a notch each second. At the other
	# platform even the minute hand goes backwards.
	for x in [24810,27990]:
		if not stage.on_screen(x,56): continue
		var p:=Vector2(x,196)
		# Cover the baked-in hands only, retaining the painted numerals.
		for r in range(33,0,-1):
			var tint:=Color("b58958").lerp(Color("ffda96"),1.0-r/33.0)
			draw_circle(p,r,Color(tint,.49 if r>27 else 1.0))
		for k in 12:
			var dir:=Vector2.from_angle(k*PI/6)
			draw_line(p+dir*(24.0 if k%3==0 else 26.5),p+dir*30,Color("805337"),1.52,true)
		var late:bool=x>Run.HOME-300
		var time:=floorf(now)+smoothstep(.85,.995,fposmod(now,1))
		for k in 3:
			var angle:float=[-.527,3.96-.16*time*float(late),4.51-TAU*time/60][k]
			var needle:Vector2=Vector2.from_angle(angle-PI/2)*[18.0,26.0,32.0][k]
			draw_line(p,p+needle,Color("91371d") if k==2 else Color("3c2a1d"),3.25-k*.93,true)
		draw_circle(p,3.1,Color("3d281b"))
	if vx>24407 and vx<28231:
		for row in [0,1]:
			var o:int=25120+row*1280
			if not stage.on_screen(o+640,710):continue
			for i in 3:
				var x:float=o+179+254*i if row==0 else o+1101-254*i
				for j in 6:
					var f:=fposmod(-now*(1.48+j*.24)+i*.17+j*.33,1)
					glow(Vector2(x-89+178*f,300+(j%3)*26+sin(i*6+j)*8),Vector2(73+17*j,7),Color(.99,.65,.29,(.23+.18*cos(i+now))*sin(PI*f)))
				if i==1:
					var alpha:float=stage.window(vx-x,-323,-136,139,342)
					var p:=Vector2(x+clampf((vx-x)*.46,-52,52),233+2.0*cos(now*2.45))
					var see:=Color(.78,.73,.84,.54*alpha)
					var points:=PackedVector2Array()
					var tones:=PackedColorArray()
					# The fixed window sash falls just below the chin.
					# Let passing street lights show through the blouse.
					for j in 8:
						var u:=j/7.0
						var y:=lerpf(p.y+31.5,367,u)
						var a:=.83*(1-smoothstep(.67,1,u))
						for k in 2:
							points.append(Vector2(p.x+(k-.5)*91+2*u*sin(now*1.91),y))
							tones.append(Color(see,see.a*a))
					strip(paper.blouse_f,points,tones)
					sprite(paper.head4 if run.motion.sight<.54 else paper.head3,p,Vector2(69,63),Vector2(.53,.5),.017*sin(now*2.28),see)
				elif row==1 and i==2 and run.gaze_side:
					var blink:float=stage.window(vx,26600,26680,26799,26941)
					sprite(people.cross_mask,Vector2(x,250),Vector2(47,62),Vector2(.5,.5),-.017,Color(.69,.77,.89,.49*blink))
			for i in 7:
				var px:float=([125,235,345,456,566,675,788][i]+20)*1280.0/1320.0-20
				var hook:=Vector2(o+px if row==0 else o+1280-px,102)
				var delta:=.147*sin(now*2.5+i*.15)+.061*sin(now*1.62)
				sprite(props.strap,hook,Vector2(52,105),Vector2(.5,.0),delta,Color("f5e4da"))
	if stage.on_screen(30415,1260):
		var opacity:=1-smoothstep(30186,31036,vx)
		glow(Vector2(30398,162),Vector2(330,417),Color(1,.66,.28,.35*opacity))
		glow(Vector2(30398,599),Vector2(530,181),Color(1,.75,.38,.17*opacity))
		if vx>30570:
			var person:=Color(.52,.45,.48,stage.window(vx,30570,30693,30799,30946))
			sprite(people.red,Vector2(31128,577),Vector2(89,260),Vector2(.5,1),.01,person)
