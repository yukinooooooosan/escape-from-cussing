extends "res://scripts/mesh_art.gd"
## Theatrical interior effects. Every hit has a world-space origin and
## a fixed endpoint, even while the camera turns in the opposite direction.
const Run=preload("res://scripts/journey.gd")
const T=preload("res://scripts/terrain.gd")
const LETTERS=preload("res://ui/inscription.otf")
var run:Run
var vx:float
var now:float
var power:float
var stage
var stranger
var props:Dictionary
var people:Dictionary
var paper:Dictionary

func refresh():
	run=stage.run
	vx=run.x
	now=run.clock
	props=stage.props
	paper=stage.actor.parts
	people=stage.people
	stranger=stage.stranger
	power=stage.power
	queue_redraw()

func glow(where:Vector2,size:Vector2,c:Color,kind:="glow"):
	draw_texture_rect(props[kind],Rect2(where-size*.5,size),false,c)

func _draw():
	if vx<6550: salon()
	if vx>11500 and vx<18100: cinema()
	if vx>16520 and vx<23260: tower()
	if vx>21600: dream()
	# Narrow posts are behind the heroine. Only exit drapes and the
	# designated hiding place pass in front of her.
	for i in [1,2,4,11,12,13,15,16,17,19,20,21,23]:
		var post:float=-480+1280*i
		if not stage.on_screen(post,105): continue
		var y:=583+T.height(post)
		var color:=Color("83706c") if i<14 or i>17 else Color("778987")
		if i==23: color=Color("b68b71")
		glow(Vector2(post,y),Vector2(245,53),Color(.024,.013,.015,.94))
		sprite(props.pillar,Vector2(post,y),Vector2(91,841 if i==15 else 696),Vector2(.5,1),0,color)
	if vx<5900 or vx>12100: dust()

func dust():
	for i in 33:
		var t:=i*42.79+now
		var x:float=stage.cx+fposmod(i*318.742+now*7.3-stage.cx*.971,1340)-30
		var y:float=stage.cy+fposmod(i*610.34+now*12.3,668)
		var a:=sin(t*.44)*.092+.103
		draw_circle(Vector2(x+11*sin(t*.6),y+12*sin(t*.53)),1.26,Color(1,.83,.73,a))

func neon(x:float,y:float,warm:=false):
	var c:=Color(1,.31,.40) if warm else Color(.7,1,.69)
	var pulse:=.88+.057*sin(now*16+x)-.43*pow(maxf(0,sin(x+now*2.6)),77)
	glow(Vector2(x,y),Vector2(507,241),Color(c,.217*pulse))
	glow(Vector2(x,y),Vector2(301,32),Color(c,.38*pulse))
	glow(Vector2(x,598+T.height(x)),Vector2(497,96),Color(c,.14*pulse))

func salon():
	if stage.on_screen(185,550):
		vanity(151,run.sign,false)
		var smoke:=Vector2(26,369)
		for i in 9:
			var t:=fposmod(now*.32+i/9.0,1.0)
			var p:=smoke+Vector2(10*sin(t*3.4+now)+5*cos(t*7.7-now*.6),-117*t)
			glow(p,Vector2(22+40*t,40+61*t),Color(.86,.85,.8,.119*(1-t)))
	if stage.on_screen(1390,620): parlor()
	if stage.on_screen(2692,475): fitting(run.beat("fitting"))
	if stage.on_screen(4038,480):
		neon(4017,139)
		locker(run.beat("demo"),4042,false)
	if stage.on_screen(5234,681):
		neon(5311,151)
		locker(run.beat("locker"),5338,true)

func vanity(x:float,sign:int,late:bool):
	neon(x,226,true)
	var t:=now+4.1
	var on:=smoothstep(-250,80,vx-x)*(1-smoothstep(438,746,vx-x))
	if late: on=.83
	if on>.04:
		var color:=Color(.69,.51,.50,on*.83)
		var pos:=Vector2(x+1,326+1.1*sin(t))
		sprite(paper.blouse_f,pos+Vector2(0,34),Vector2(88,52),Vector2(.5,.5),0,color)
		var head:int=3 if vx>x or late else 2
		var face:Texture2D=paper.smile if late or sign==2 else paper["head"+str(head)]
		sprite(face,pos-Vector2(0,21),Vector2(72,70),Vector2(.5,.5),sin(t*.77)*.029,color)
		glow(pos,Vector2(163,153),Color(.98,.5,.52,.066+.05*sin(t)))
	for i in 4:
		var p:=Vector2(x+75*(1 if i%2 else -1),275+49*floori(i*.5))
		var c:=Color(.067,.021,.034,.93) if i<sign else Color(.99,.31,.41,.47)
		glow(p,Vector2(84,145),c)
	var pos:=Vector2(x+158 if late else x+311,167 if not late else 194)
	draw_set_transform(pos,-.051)
	draw_rect(Rect2(-56,-19,111,41),Color("100c0bb0"))
	draw_rect(Rect2(-56,-21,111,39),Color("c1a485"))
	draw_rect(Rect2(-52,-17,103,31),Color("66362f"),false,1.0)
	# The inscription disappears before the swap. When checking
	# behind us from the other side, the sign stays legible.
	var hide:=smoothstep(.18,.81,run.motion.sight)*smoothstep(36,116,pos.x-vx)
	var message:String=["撮影禁止","撮影可","撮影中"][sign]
	draw_string(LETTERS,Vector2(-54,7),message,HORIZONTAL_ALIGNMENT_CENTER,108,21,Color(Color("652e2b"),1.0-hide))
	draw_rect(Rect2(-56,-21,111,39),Color(.078,.047,.069,.72*hide))
	draw_set_transform(Vector2.ZERO)

func parlor():
	# Persistence on an old CRT and blades seen through the fan guard.
	var tube:=Vector2(914,398)
	for i in 16:
		var y:=fposmod(now*26+3.0*i,48)
		draw_line(tube+Vector2(-28,y-25),tube+Vector2(28,y-25),Color(.9,.87,.83,.14+.13*sin(41*i+now*25)),1.25)
	glow(tube,Vector2(155,138),Color(.74,.81,1,.16+.07*sin(17*now)))
	if run.memory: sprite(stranger.mask,tube,Vector2(35,47),Vector2(.5,.5),.06,Color(.24,.21,.18,.6))
	var fan:=Vector2(1062,386)
	for i in 4:
		var v:=Vector2.from_angle(i*PI*.5+now*7.43)*39.0
		draw_line(fan,fan+v,Color(.29,.2,.14,.23),10,true)
	for i in 5:
		var p:=Vector2(1235+86*(i%3)+7*floori(i*.34),275+97*floori(i*.34))
		var turn:=smoothstep(-15,49,vx-p.x)
		var shift:=sin(now*1.1+1.61*i)
		if turn>0:
			var eye:=Vector2(1.9*shift,3.1+.92*shift)
			var head:int=1 if turn<.67 else 3
			sprite(paper["head"+str(head)],p+eye,Vector2(64,70),Vector2(.5,.5),.095*shift-.1,Color(.66,.51,.43,.85*turn))
	var center:=Vector2(1530,384)
	var a:=smoothstep(-342,-101,vx-center.x)
	if a>0:
		var c:=Color(.60,.45,.44,.74*a)
		var p:=center+Vector2(19*sin(clampf((vx-1480)/137,-1.0,1.0)),0)
		sprite(paper.ruby,p+Vector2(0,67),Vector2(111,143),Vector2(.5,.5),0,c)
		sprite(paper.blouse_f,p-Vector2(0,39),Vector2(77,85),Vector2(.5,.5),0,c)
		sprite(paper.smile if run.memory and vx>1590 else paper.head3,p-Vector2(0,108),Vector2(69,63),Vector2(.5,.5),-.065,c)
		glow(p,Vector2(126,337),Color(1,.58,.56,.14))
	glow(Vector2(1672,187),Vector2(243,304),Color(1,.35,.26,.21*power))

func hand(x:float,y:float,width:float,u:float,close:float,tilt:float):
	# Shoulder hidden in the opening. On a miss the fingers close and
	# the elbow buckles before the arm withdraws into the dark.
	if u<=0:return
	var tex:Texture2D=people.claw if close<.4 else people.fist
	var arm:=Vector2(width*(.16+.84*u),61+14*u)
	var p:=Vector2(x,y+30*close+7*sin(4.1*now))
	var c:=Color(1.22,1.11,1.03,minf(1,u*1.77))
	glow(p-Vector2(arm.x*.42,-21),Vector2(arm.x*1.27,99),Color(.016,.009,.012,.81*u))
	sprite(tex,p,arm,Vector2(.97,.5),tilt-.21*close,c)

func fitting(b:Run.Beat):
	var x:=2730.0
	neon(x,167,true)
	var t:=b.t
	var ripple:=sin(now*1.1)
	var open:=smoothstep(.3,.71,t)*(1-smoothstep(1.52,2.03,t))
	var shift:=smoothstep(-.04,.29,t)*(1-smoothstep(1.55,1.94,t))
	glow(Vector2(x,582),Vector2(396,61),Color(.015,.01,.01,.91))
	draw_rect(Rect2(x-149,199,298,348),Color("100a0e"))
	sprite(props.grain,Vector2(x,198),Vector2(358,14),Vector2(.5,.5),0,Color("b79674"))
	var tint:=Color(.88,.79,.7,1-.97*smoothstep(1.53,2,t))
	var torso:=Vector2(x-6-25*shift,359)
	sprite(stranger.shirt,torso,Vector2(97,153),Vector2(.5,.68),-.084,tint)
	sprite(stranger.mask,torso+Vector2(-12,-94),Vector2(75,109),Vector2(.5,.69),-.142,tint)
	sprite(stranger.arm,torso+Vector2(36,-51),Vector2(45,165),Vector2(.5,.16),-.13,tint)
	for i in [-1,1]:
		var foot:=Vector2(x+24*i-shift*(46-31*i),560-6*shift)
		sprite(stranger.pants,foot,Vector2(53,187),Vector2(.5,.98),-.08*shift,tint)
		draw_set_transform(foot,-.08*i*shift,Vector2(-1,1))
		draw_texture_rect(stranger.boot,Rect2(-22,-17,67,27),false,tint)
		draw_set_transform(Vector2.ZERO)
	for side in [-1,1]:
		var wind:=ripple+sin(47.0*t)*.13*shift
		drape(props.curtain,Vector2(x+side*82,191),174,342,wind,side*open,Color("f7c2b6"))
	var pull:=smoothstep(.48,.71,t)*(1.0-smoothstep(1.56,1.87,t))
	hand(x-10,374,187,pull,smoothstep(1.53,1.73,t),.083)
	glow(Vector2(x-60,569),Vector2(301,88),Color(.96,.57,.41,shift*.31))

func locker(b:Run.Beat,x:float,near:bool):
	var t:=b.t
	var y:=184.0
	var h:=384.0
	var w:=75.0
	if near:
		glow(Vector2(x-47,579),Vector2(467,66),Color(.024,.017,.018,.91))
		draw_texture_rect(props.bank,Rect2(x-193,177,309,402),false,Color("e4dec7"))
	var pull:=smoothstep(.61,.8,t)*(1.0-smoothstep(1.67,1.93,t))
	var warn:=smoothstep(-.07,.13,t)*(1.0-smoothstep(1.73,2.06,t))
	var a:=Vector2(x-w*.5,y)
	draw_rect(Rect2(a,Vector2(w,h)),Color("120e10"))
	if pull>.05:
		var color:=Color("a49d98")
		sprite(props.frock,Vector2(x,y+39),Vector2(80,308),Vector2(.5,0),sin(now*3+x)*.021,color)
		if near: sprite(stranger.mask,Vector2(x,y+82),Vector2(58,82),Vector2(.5,.5),.082,Color("8d9781"))
		glow(Vector2(x,584),Vector2(275,79),Color(1,.76,.49,.26*pull))
	var width:=w*cos(pull*1.97)
	var pivot:=Vector2(x+w*.5,y)
	draw_set_transform(pivot,0,Vector2(width/w,1+pull*.053))
	draw_texture_rect(props.door,Rect2(-w,0,w,h),false,Color.WHITE.darkened(pull*.47))
	draw_rect(Rect2(-56,64,39,19),Color("ceb286"))
	draw_string(LETTERS,Vector2(-57,79),"404",HORIZONTAL_ALIGNMENT_CENTER,40,16,Color("562b23"))
	draw_set_transform(Vector2.ZERO)
	var tag:=Vector2(pivot.x-width*.86,363+8*pull)
	var spin:=sin(maxf(t,0)*19.6)*.92*warn
	glow(tag,Vector2(128,134),Color(1,.61,.31,.03+warn*.42))
	sprite(props.key,tag,Vector2(25,58),Vector2(.49,.14),spin,Color(1.33,1.2,1,.99))
	if near:
		var grab:=smoothstep(.61,.8,t)*(1-smoothstep(1.48,1.73,t))
		hand(x-4,373,x-b.target+38,grab,smoothstep(1.4,1.58,t),-.031)
	elif t>1.69 and t<2.6:
		glow(Vector2(x,374),Vector2(102,263),Color(1,.84,.55,.18*(1-smoothstep(1.83,2.6,t))))

func cinema():
	if stage.on_screen(12968,704):
		glow(Vector2(13100,151),Vector2(229,151),Color(.82,.88,1,.18+.07*sin(now*11)))
		var t:=run.beat("fingers").t
		var show:=smoothstep(-.06,.17,t)*(1-smoothstep(1.61,1.95,t))
		var x:=13108.0
		var uplift:=smoothstep(1.42,1.73,t)*(1.0-smoothstep(1.71,2.03,t))
		sprite(props.seat,Vector2(x,598),Vector2(143,218),Vector2(.5,1),-.08*uplift)
		if show>0:
			var p:=Vector2(x-28,376+19*show-7*uplift)
			sprite(people.fingers,p,Vector2(71,57*show),Vector2(.5,.35),-.13,Color(1.32,1.14,.98,show))
			glow(p,Vector2(170,89),Color(1,.65,.41,.22*show))
			var pull:=smoothstep(.37,.71,t)*(1-smoothstep(1.52,1.76,t))
			hand(x-16,417,179,pull,smoothstep(1.47,1.61,t),.128)
	if stage.on_screen(14250,633): auditorium()
	if stage.on_screen(15614,560):
		var t:=run.beat("beam").t
		var light:=smoothstep(-.1,.33,t)*(1-smoothstep(3.5,4.4,t))
		glow(Vector2(15661,151),Vector2(180+245*light,135+157*light),Color(.91,.95,1,.16+.05*sin(now*11)+.43*light))
		if run.spectators>.2:
			for i in 14:
				var face:=Vector2(14982+83*i,362+11*sin(i*2.83))
				sprite(stranger.mask,face,Vector2(56,89),Vector2(.5,.5),.107*sin(i*4))
				glow(face-Vector2(0,11),Vector2(77,63),Color(.99,.77,.48,.24))
	if stage.on_screen(16800,578):
		glow(Vector2(16845,251),Vector2(243,272),Color(.97,.48,.21,.17*power))
		var center:=Vector2(17115,238)
		for i in 2:
			var needle:Vector2=Vector2.from_angle(-1.54+(now*1.1 if i else -now*.116))*(41.0 if i else 24)
			draw_line(center,center+needle,Color("301b19"),1.75,true)
		sprite(props.reel,Vector2(16772,297),Vector2(55,55),Vector2(.5,.5),now*.87,Color("bbb5a4"))

func auditorium():
	var screen:=Vector2(14242,219)
	var fleck:=sin(now*27.7)*.023
	glow(screen,Vector2(822,425),Color(.92,.93,1,.26+fleck))
	# The film slips for two frames and cuts to a face in the stalls.
	# Keep the old wall texture visible through the projector light.
	var cut:=run.cut_age
	var frame:=floorf(now*18)
	var jitter:=Vector2(.93*sin(frame*59.6),1.1*cos(frame*22.1))
	var offset:=Vector2(19+sin(now*.43)*12.0,11.0+cos(now*.82)*3.5)
	var film:Texture2D=props.film_a if cut<.084 else props.film_b
	var slip:=smoothstep(-.015,.083,cut)*(1.0-smoothstep(.083,.223,cut))
	var area:=Rect2(13915,80,651,280)
	draw_texture_rect_region(film,area,Rect2(offset+jitter+Vector2(0,slip*16),Vector2(658,282)),
		Color(.79,.86,1,.79+fleck-.32*slip))
	glow(screen,Vector2(649,365),Color(.86,.94,.95,.09+.12*slip))
	for i in 7:
		var line_x:=screen.x-294+89*i+sin(floor(now*6+i))*.8
		draw_line(Vector2(line_x,82),Vector2(line_x,359),Color(.9,.87,.85,.043+.031*sin(now*21+i*3.28)),1)
	if cut>=.15:
		draw_string(LETTERS,Vector2(13964,315),"終 映",HORIZONTAL_ALIGNMENT_LEFT,185,31,Color(.93,.91,.89,.79*smoothstep(.15,.38,cut)))
	var b:=run.beat("guest")
	var rise:=smoothstep(.0,.58,b.t)*(1-smoothstep(14403,14590,vx))
	var p:=Vector2(14446,577)
	var shade:=Color("948683")
	var mask_y:=p.y-193-106*rise
	if rise<.03:
		sprite(people[0],p,Vector2(161,248),Vector2(.5,1),0,shade)
	else:
		for i in [-1,1]:
			sprite(stranger.pants,p+Vector2(i*19,-24),Vector2(45,122+56*rise),Vector2(.5,1),i*.044,shade)
			sprite(stranger.boot,p+Vector2(i*19,-6),Vector2(52,23),Vector2(.49,1),0,shade)
		sprite(stranger.shirt,Vector2(p.x,mask_y+100),Vector2(81,119+26*rise),Vector2(.5,.5),-.079,shade)
		sprite(stranger.arm,Vector2(p.x+21,mask_y+56),Vector2(44,157),Vector2(.5,.1),-.087,shade)
		sprite(stranger.mask,Vector2(p.x-5,mask_y+9),Vector2(62,90),Vector2(.5,.5),.12,shade)
		var arm:=Vector2(p.x-15,mask_y+76)
		sprite(people.welcome,arm,Vector2(155,65),Vector2(.97,.53),-1.28+rise*(.985+.08*sin(now*3.7)),shade)
	sprite(props.seat,Vector2(b.target,589),Vector2(136,202),Vector2(.5,1),0,Color("deaa91"))
	glow(Vector2(b.target,441),Vector2(157,328),Color(1,.64,.37,.14*rise))

func tower():
	if stage.on_screen(18104,588):
		neon(18104,135)
		glow(Vector2(17656,193),Vector2(199,98),Color(1,.28,.43,.27*power))
		sliding(run.beat("lift"),false)
	if stage.on_screen(19480,964):
		neon(18896,65)
		stairs(T.UP,true)
	if stage.on_screen(20678,740):
		# The sides of the landing remain visible while the camera is
		# between decks. Continue the rust-stained fascia across the void.
		draw_rect(Rect2(20000,527,1280,215),Color("100e10"))
		for i in 4:
			draw_texture_rect(props.tread,Rect2(20000+320*i,524,321,148),false,Color("221c1c"))
		draw_line(Vector2(20000,528),Vector2(21280,528),Color("33261f"),3,true)
		neon(20294,-35)
		var center:=Vector2(20814,-22)
		glow(center,Vector2(236,303),Color(1,.12,.06,.163+.055*cos(now*4.5)))
		for i in 4:
			var u:=fposmod(now*.44+i*.29,1.0)
			draw_line(center,center+Vector2(126*u,51*u),Color(.93,.11,.04,.16*(1-u)),1.0)
	if stage.on_screen(21717,809):
		neon(22394,65)
		stairs(T.DOWN,false)

func stairs(start:float,ascending:bool):
	# One texture for worn concrete; strips line up with the same discrete
	# height function that the footsteps query. Banister is behind the feet.
	var left:=Vector2(start-65,T.FLOOR+T.height(start)-171)
	var right:=Vector2(start+T.FLIGHT+42,T.FLOOR+T.height(start+T.FLIGHT)-171)
	var edge:=Vector2(101,0)
	for n in 11:
		var p:=left.lerp(right,n*.1)
		draw_line(p,p+Vector2(0,179),Color("1b1515"),9,true)
		draw_line(p+Vector2(-1,0),p+Vector2(-1,179),Color("675346"),2.5,true)
		draw_line(p+Vector2(1,0),p+Vector2(1,179),Color("33251e"),1.7,true)
	for k in 2:
		var offset:=Vector2(0,k*77)
		for ends in [[left-edge,left],[left,right],[right,right+edge]]:
			draw_line(ends[0]+offset,ends[1]+offset,Color("181310"),17 if k==0 else 9,true)
			draw_line(ends[0]+offset,ends[1]+offset,Color("593932"),13 if k==0 else 6,true)
			draw_line(ends[0]+offset-Vector2(0,5-k*3),ends[1]+offset-Vector2(0,5-k*3),Color("a57a50"),2,true)
	# Adjacent landing plates and flights have overlapping trims.
	for i in range(0,10):
		var x:=start+T.HALF*(i-1)
		var y:=T.FLOOR+T.height(x+T.HALF*.5)
		var bright:=.81+.095*sin(2.15*i)
		draw_rect(Rect2(x,y,53,maxf(1,742-y)),Color("110f11"))
		for j in 4:
			var area:=Rect2(x,y+71*j,52.2,71.2)
			var tex:=Rect2(48*(i%7),0,52,79)
			var dark:=.19+.39*exp(-1.37*j)
			draw_texture_rect_region(props.tread,area,tex,Color(dark,dark*.9,dark*.82,1.0))
		draw_texture_rect_region(props.tread,Rect2(x,y-13,52.3,17),Rect2(47*(i%7),22,54,32),Color(bright,bright*.98,bright*.91))
		draw_line(Vector2(x,y+1),Vector2(x+52,y+1),Color("cca577"),1.85,true)
		draw_line(Vector2(x,y+6),Vector2(x+52,y+6),Color("1c1918"),4,true)
		draw_line(Vector2(x+(0 if ascending else 52),y+2),Vector2(x+(0 if ascending else 52),y+24),Color("5e5446"),1.1,true)
	var top_x:=start+T.FLIGHT+T.HALF if ascending else start-T.HALF
	var w:=absf((20000 if ascending else 21280)-top_x)
	if w>0:
		var edge_x:=minf(top_x,20000 if ascending else 21280)
		draw_rect(Rect2(edge_x,430,w,338),Color("141214"))
		draw_texture_rect(props.tread,Rect2(edge_x,424,w,94),false,Color("594b44"))
		draw_line(Vector2(edge_x,430),Vector2(edge_x+w,430),Color("d8ad7e"),2)

func sliding(b:Run.Beat,exit:bool):
	var x:=28320.0 if exit else 18101.0
	var y:=233.0 if exit else 228.0
	var t:=b.t
	var first:=smoothstep(.02,.61,t)
	var returning:=smoothstep(28130,28231,vx)*smoothstep(2.29,2.74,t) if exit else 0.0
	var close:=smoothstep(1.58,2.1,t) if exit else smoothstep(b.target+94,b.target+190,vx)
	var open:=maxf(first*(1.0-close),returning)
	var size:=Vector2(302,334) if exit else Vector2(237,341)
	var center:=Vector2(x,y)
	var frame:=Rect2(x-size.x*.5,y,size.x,size.y)
	if not exit:
		var indicator:=Vector2(x-18,center.y-39)
		draw_rect(Rect2(indicator,Vector2(41,24)),Color("1f1717"))
		draw_string(LETTERS,indicator+Vector2(0,20),str(1+floori(now*1.11)%9),HORIZONTAL_ALIGNMENT_CENTER,40,21,Color("ff9273"))
		glow(indicator+Vector2(20,10),Vector2(72,68),Color(.83,.24,.16,.43))
	else:
		glow(Vector2(28209,594),Vector2(82,42),Color(.94,.66,.35,.41))
		draw_line(Vector2(28208,566),Vector2(28190,622),Color("c48852"),2.2,true)
	if open<=0:return
	draw_rect(frame,Color("fcdfb3") if returning>0 else Color("120e0f"))
	var warm:=Color(1,.75,.34) if exit else Color(.95,.29,.16)
	if returning==0:
		var rows:=1 if exit else 2
		for j in rows:
			var count:=1 if exit else 4-j
			for i in count:
				var u:=i-(count-1)*.5
				var p:=Vector2(x+u*(49+15*j),y+58+49*j+7*cos(i*9+j)+.97*sin(now*3+i))
				var c:=Color(.75,.64,.61) if j==0 else Color(.91,.84,.77)
				draw_rect(Rect2(p.x-28,p.y+21,56,frame.end.y-p.y-21),Color("100f0f"))
				var len:=frame.end.y-p.y-119
				for side in [-1,1]:
					sprite(stranger.pants,p+Vector2(16*side,119),Vector2(37,len-7),Vector2(.5,0),.008*side,c)
					sprite(stranger.boot,Vector2(p.x+17*side,frame.end.y-6),Vector2(42,16),Vector2(.4,.8),0,c)
				sprite(stranger.arm,p+Vector2(20,40),Vector2(39,137),Vector2(.33,.17),-.09,c)
				sprite(stranger.shirt,p+Vector2(0,23),Vector2(86,147),Vector2(.5,0),0,c)
				sprite(stranger.mask,p,Vector2(58+11*j,82+12*j),Vector2(.5,.5),.06*sin(i+now),c)
				glow(p,Vector2(86,121),Color(1,.23,.12,.14))
				if exit or b.stop>.06:
					var reach:=.6 if exit else smoothstep(.07,.37,b.stop)
					sprite(people.fingers,p+Vector2(0,94-32*reach),Vector2(32,44)*(1+reach),Vector2(.5,.11),PI*.03*i)
	var tex:Texture2D=props.gate if exit else props.lift
	var cut:=(1-open*.958)*.5
	var w:=size.x*cut
	var src:=tex.get_width()*cut
	for i in 2:
		var rect:=Rect2(frame.position.x+(size.x-w)*i,y,w,size.y)
		var crop:=Rect2(tex.get_width()*.5-src if i==0 else tex.get_width()*.5,0,src,tex.get_height())
		draw_texture_rect_region(tex,rect,crop)
		var edge:=rect.end.x if i==0 else rect.position.x
		draw_line(Vector2(edge,y),Vector2(edge,y+size.y),Color("a78659"),2.3)
	var footprint:=Vector2(x,y+size.y)
	glow(footprint,Vector2(size.x*1.2,135),Color(warm,open*.33))
	draw_polygon(PackedVector2Array([footprint-Vector2(open*size.x*.46,0),footprint+Vector2(open*size.x*.46,0),footprint+Vector2(open*size.x*.69,127),footprint+Vector2(-open*size.x*.69,127)]),PackedColorArray([Color(warm,.21*open),Color(warm,.21*open),Color(warm,0),Color(warm,0)]))
	if returning>0:
		glow(Vector2(x,435),Vector2(684,686),Color(warm,.35*returning))

func dream():
	if stage.on_screen(23211,604):
		vanity(23199,2,true)
		glow(Vector2(22815,176),Vector2(271,384),Color(.97,.63,.24,.18*power))
		if run.ambient_eye:
			sprite(stranger.mask,Vector2(22980,399),Vector2(77,112),Vector2(.5,.5),-.13,Color("eb7971"))
	if stage.on_screen(24485,634):
		var p:=Vector2(24494,257)
		glow(p,Vector2(639,327),Color(.87,1,.95,.21+.037*sin(17.8*now)))
		var ghost:=smoothstep(24610,24738,vx)
		if ghost>0:
			for i in 6:
				var draw_at:=Vector2(24291+79*i,417+13*sin(i*1.68))
				sprite(stranger.mask,draw_at,Vector2(63,98),Vector2(.5,.5),.04,Color(1,.86,.82,ghost))
		if run.sign>0:
			draw_string(LETTERS,p-Vector2(213,-13),"撮　影　中",HORIZONTAL_ALIGNMENT_CENTER,424,41,Color(.34,.15,.18,.71))
	if stage.on_screen(Run.DOUBLE,680):
		neon(25785,151,true)
		locker(run.beat("double"),25874,true)
		for i in 3:
			sprite(props.seat,Vector2(25151+117*i,586),Vector2(121,184),Vector2(.5,1),.03*i,Color("b98593"))
	if stage.on_screen(27040,605):
		var lamp:=Vector2(27070,223)
		glow(lamp,Vector2(421,487),Color(.97,.44,.26,.19*power))
		sprite(props.reel,Vector2(26496,117),Vector2(161,161),Vector2(.5,.5),-now*.47)
		var p:=Vector2(27484,309)
		if stage.on_screen(p.x,234):
			var a:=smoothstep(27132,27473,vx)
			sprite(paper.head3,p,Vector2(113,106),Vector2(.5,.5),-.068,Color(.79,.64,.63,.47*a))
	if stage.on_screen(28323,624):
		neon(28330,122)
		sliding(run.beat("gate"),true)
	if stage.on_screen(29570,719):
		var lantern:=Vector2(29466,342)
		glow(lantern,Vector2(196,236),Color(.96,.46,.24,.09+.033*sin(4.6*now)))
		draw_string(LETTERS,Vector2(29298,207),"サ ロ ン",HORIZONTAL_ALIGNMENT_CENTER,238,27,Color("d8a072"))
		draw_string(LETTERS,Vector2(29568,207),"東　光",HORIZONTAL_ALIGNMENT_CENTER,191,27,Color("d8a072"))
