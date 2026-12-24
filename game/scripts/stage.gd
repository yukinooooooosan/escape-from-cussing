extends "res://scripts/mesh_art.gd"
const T = preload("res://scripts/terrain.gd")
const Run = preload("res://scripts/journey.gd")
const A = preload("res://scripts/actor.gd")
const S = preload("res://scripts/stranger.gd")
const BENCH := Run.BENCH
const WALLS := [
	"salon_a","salon_b","salon_c","locker_a","locker_b",
	"park_b","park_a","park_d","park_c","park_a",
	"cinema_a","cinema_b","cinema_a","cinema_c",
	"tower_a","tower_b","tower_c","tower_b",
	"dream_a","dream_b","locker_b","dream_c","gate","dawn","dawn_b"
]
const ORIGIN := -480.0
var run: Run
var actor := A.new()
var rooms := preload("res://scripts/rooms.gd").new()
var masking := preload("res://scripts/screens.gd").new()
var runner := S.new()
var stranger := S.new()
var props := {}
var plates := {}
var people := {}
var foreground := Node2D.new()
var cx := 0.0
var cy := 0.0
var vx := 0.0
var now := 0.0
var focus := 0.0
var power := 1.0
var camera_lag := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["bench","seat","trunk","leaves","curtain","pillar","glow","pool","haze","grad","grain","mist","door","bank","lift","gate","frock","reel","key","tread"]:
		props[n]=load("res://art/props/"+n+".png")
	for i in 4: people[i]=load("res://art/people/reach%d.png"%i)
	for name in ["claw","fingers","welcome","fist"]: people[name]=load("res://art/people/"+name+".png")
	rooms.stage=self
	add_child(rooms)
	add_child(stranger)
	add_child(actor)
	add_child(runner)
	runner.visible=false
	masking.stage=self
	add_child(masking)
	add_child(foreground)
	foreground.draw.connect(front)

func refresh() -> void:
	now = run.clock
	vx = run.x
	focus = run.motion.sight
	camera_lag = 96.0*focus
	cx = vx-482.0-camera_lag
	cy = -T.level(vx)*T.RISE
	if run.mode==Run.Mode.HIT:
		var strength := exp(-run.mode_time*6.3)
		cx += sin(run.mode_time*95.0)*11.0*strength
		cy += cos(run.mode_time*64.0)*8.0*strength
	position = Vector2(-cx,-cy)
	var tile := floori((cx-ORIGIN)/1280)
	for i in plates.keys():
		if i<tile-1 or i>tile+2: plates.erase(i)
	for i in range(tile-1,tile+3):
		if i>=0 and i<WALLS.size() and i not in plates:
			plates[i]=load("res://art/back/"+WALLS[i]+".webp")
	power=1.0-0.20*pow(maxf(0.0,sin(now*1.43)),35.0)*(.5+.5*cos(now*27.5))
	actor.position = Vector2(vx,T.FLOOR-T.level(vx)*T.RISE)
	actor.ground_x = vx
	actor.motion = run.motion
	actor.dress = run.dress
	var warm := 0.0
	for lamp in [158,1668,2720,4014,5275,7994,8721,10931,11833,13100,14240,15665,16850,18120,19150,20310,22200,22900,24510,25770,27125,28320]:
		warm = maxf(warm,maxf(0.0,1.0-absf(lamp-vx)/354.0)*power)
	warm=maxf(warm,smoothstep(28900,29800,vx))
	actor.edge_light=warm
	actor.modulate=Color("d7cfd7").lerp(Color("fff5e4"),warm)
	if vx<3440 or (vx>22500 and vx<27680): actor.modulate*=Color("fff2ed")
	if vx>14790 and vx<15950 and run.held_in_cover(): actor.modulate*=Color("9b8c9a")
	actor.fallen=smoothstep(0,0.3,run.mode_time) if run.mode==Run.Mode.HIT else float(run.mode==Run.Mode.LOST)
	actor.pose()
	stranger.visible=run.shade_opacity>0.001
	if stranger.visible:
		stranger.position=Vector2(run.shade_x,T.FLOOR+T.height(run.shade_x))
		stranger.stride=clampf(absf(run.shade_walk)*5,0,1)
		stranger.phase=run.shade_walk
		stranger.stare=run.shade_front
		stranger.time=now
		stranger.recoil=run.shade_recoil
		stranger.modulate=Color(1.25,1.22,1.14,run.shade_opacity)
		stranger.queue_redraw()
	rooms.refresh()
	masking.refresh()
	var dash:=run.beat("wc")
	runner.visible=dash.t>=0.13 and dash.t<2.2
	if runner.visible:
		# The figure is coming towards the viewer, then across the path.
		var u:=smoothstep(.13,2.21,dash.t)
		var t:=smoothstep(.2,1.34,dash.t)
		var size:=.34+.49*t+1.02*smoothstep(1.18,2.18,dash.t)
		runner.position=Vector2(10383+204*pow(u,3),536+88*t+392*smoothstep(1.34,2.26,dash.t))
		runner.scale=Vector2(.78,1)*size
		runner.phase=dash.t*9.7
		runner.stride=1.12
		runner.stare=1.0-smoothstep(1.54,1.97,dash.t)
		runner.time=now
		runner.reaching=sin(t*2.3)*.64
		runner.modulate=Color(1.33,1.27,1.16,smoothstep(.13,.52,dash.t)*(1-smoothstep(1.63,2.2,dash.t)))
		runner.queue_redraw()
	queue_redraw()
	foreground.queue_redraw()

func _draw() -> void:
	if run==null: return
	for i in WALLS.size():
		if i in plates:
			var px := ORIGIN+1280*i
			if on_screen(px+640,680):
				plate(plates[i],px,i)
	if vx>5090 and vx<13100: park()

func plate(tex:Texture2D, px:float, index:int) -> void:
	# Fade into the adjoining plate on a twenty-pixel mottled seam.
	var p := PackedVector2Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var ids := PackedInt32Array()
	for j in 16:
		var t := j/15.0
		var tree := index>=5 and index<=9
		var dx := (1.0-smoothstep(0.0,0.31,t))*sin(now*0.82+j*.78)*2.7 if tree else 0.0
		var l := -16.0+3.6*sin(j*2.3)
		var edges := [l,16.0,1260.0,1300.0]
		for k in 4:
			var x: float = edges[k]
			var y:=t*720.0
			if index==16: y-=192
			if index==15 or index==17: y=t*912.0-192.0
			p.append(Vector2(px+x+dx,y))
			var u := (x+20)/1320
			uv.append(Vector2(1.0-u if index in [9,17] else u,t))
			var alpha:=0.0 if k==0 and index>0 else 1.0
			var tint:=Color("df9eb6") if index==20 else Color.WHITE
			c.append(Color(tint,alpha))
			var a: int=j*4+k
			if k<3 and j<15: ids.append_array([a,a+1,a+4,a+4,a+1,a+5])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),ids,p,c,uv,[],[],tex.get_rid())

func on_screen(x: float, margin := 230.0) -> bool:
	return x>cx-margin and x<cx+1280+margin

func glow(where: Vector2, size: Vector2, tint: Color, kind := "glow") -> void:
	draw_texture_rect(props[kind],Rect2(where-size*.5,size),false,tint)

func park() -> void:
	for x in [5970,7200,8480,9760,11040]:
		if on_screen(x):
			sprite(props.trunk,Vector2(x-20,580),Vector2(358,681),Vector2(.44,1),.045,Color("77767b"))
	if on_screen(6145):
		glow(Vector2(6145,321),Vector2(391,438),Color(.82,1,.48,.13*power))
		glow(Vector2(6145,619),Vector2(367,137),Color(.81,1,.45,.13*power))
		var t:=fposmod(now*.74,1.0)
		var y:=401+37*t*t
		ellipse(Vector2(7047,y),Vector2(1.5,3.0),Color("97b2baca"))
	for lamp in [[7252,151],[7998,110],[8710,115],[10944,225],[11523,110],[12260,151]]:
		if not on_screen(lamp[0]): continue
		var dark := 1.0-run.blackout() if lamp[0]==7252 else 1.0
		streetlight(lamp[0],lamp[1],power*dark)
	if on_screen(BENCH,560):
		bench(BENCH)
		seat(BENCH+234)
	if on_screen(9080,480): swing(9092)
	if on_screen(10400,480): restroom(10395)
	for x in [11318,11442,11770,11885,12000,12115,12230]:
		if on_screen(x): seat(x)
	for b in run.events:
		if b.kind=="bench" and not b.spent and on_screen(BENCH,620): reach(b)
	# Low banks of vapour, animated independently of the walk.
	for k in range(-1,4):
		var x: float = floorf((cx-now*12)/638.0)*638+638*k+now*12
		if x>5550 and x<12400:
			draw_texture_rect(props.mist,Rect2(x,439+23*sin(now*0.39),640,181),false,Color(.66,.78,.79,.075))

func streetlight(x:float, y:float, intensity:float) -> void:
	var p := Vector2(x,y)
	var fleck := 0.016*sin(now*5.79+x)
	if intensity<0.99:
		glow(p,Vector2(520,524),Color(.005,.013,.014,(1.0-intensity)*.99),"pool")
		glow(Vector2(x,604),Vector2(367,210),Color(.025,.035,.045,(1.0-intensity)*.84),"pool")
	glow(p,Vector2(387,345),Color(1,.66,.29,(.165+fleck)*intensity))
	glow(Vector2(x,593),Vector2(617,215),Color(1,.65,.37,.058*intensity))
	for i in 7:
		var ripple := sin(i*46.5+now*2.2)
		var pt:=Vector2(x+sin(i*2.31)*31,562+i*13.8)
		glow(pt,Vector2(75+ripple*49,6),Color(1,.87,.49,intensity*(.24+.13*ripple)))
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

func reach(b: Run.Beat) -> void:
	var until := b.start-vx
	var t := b.t
	var anticipation := 1.0-smoothstep(22,213,until)
	var phase := 0 if anticipation<0.51 else 1
	var scale_y := .55 if phase==0 else .56
	var placed := BENCH-118.0
	var y := 594.0
	var shift := -5.0*anticipation
	if t>=0:
		var rise := smoothstep(0,.35,t)
		scale_y += .048*rise
		shift-=18*rise
		y+=12*rise
		if t>=.145:
			phase=2
			scale_y=.607
			placed=BENCH-134.0-42*smoothstep(.145,.39,t)
		if t>=.37:
			phase=3
			placed=lerpf(BENCH-206.0,b.target+5,smoothstep(.37,.55,t))
			shift=0.0
			scale_y=.615
		y+=17.0*smoothstep(.38,.63,t)
	var fall:=smoothstep(.75,1.18,t)
	var vanish:=smoothstep(.91,1.37,t)
	var tex:Texture2D=people[phase]
	var wh:=tex.get_size()*scale_y
	var anchor:=Vector2(placed+shift+13*fall,y)
	var pts:=PackedVector2Array()
	var tint:=PackedColorArray()
	var c:=6
	for j in 9:
		var v:=j/8.0
		for k in c:
			var u:=k/float(c-1)
			var q:=Vector2(u*wh.x,(v-1)*wh.y)
			var lever:=1.0-smoothstep(.32,.92,v)
			if phase==0: q.y-=13.0*anticipation*lever
			if phase==1: q.y+=11.0*(1-anticipation)*lever
			if phase==2: q.x-=(1-u)*14.0*smoothstep(.16,.36,t)
			if phase==3:
				q.y+=fall*79.0*(1.0-u)*lever
				q.x-=fall*11*lever
			q.y+=vanish*38*lever
			pts.append(q+anchor)
			var light:=.91+.16*anticipation+.28*(1.0-u)*smoothstep(0,.28,t)
			tint.append(Color(light,light*.92,light*.85,clampf((1.0-vanish)*1.6-v*.55,0,1)))
	glow(Vector2(BENCH-34,y),Vector2(226,28),Color(.01,.01,.01,.8*(1-vanish)))
	strip(tex,pts,tint,c)

func swing(x:float):
	var t := -1.0
	for b in run.events:
		if b.kind=="swing": t=b.t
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
		var bob:=Vector2(center-26*sin(theta),225+244*cos(theta*.62)+84*absf(theta))
		var width:=46.0+39.0*absf(theta)
		for j in [-1,1]:
			var a := Vector2(center+45*j,226)
			var end:=bob+Vector2(width*j,3*sin(theta)*j)
			draw_line(a,end,Color("191315"),5,true)
			draw_dashed_line(a,end,Color("998064"),1.8,3.5)
			draw_circle(a,6,Color("574337"))
		sprite(props.grain,bob,Vector2(width*2+9,16+14*absf(theta)),Vector2(.5,.5),theta*.068,Color("a9816c"))
		glow(Vector2(bob.x,564+absf(theta)*51),Vector2(177+absf(theta)*70,23),Color(.05,.04,.06,.95))

func restroom(x:float):
	var t:=-1.0
	for b in run.events:
		if b.kind=="wc": t=b.t
	var bright:=smoothstep(-0.05,0.1,t)
	glow(Vector2(x,367),Vector2(466,566),Color(.014,.029,.032,.84*(1-bright)),"pool")
	glow(Vector2(x,260),Vector2(452,249),Color(.83,1,.70,.28*bright))
	glow(Vector2(x,577),Vector2(364,118),Color(.94,1,.70,.17*bright))
	if t>=0 and t<2.0:
		var v:=smoothstep(0.13,.93,t)
		glow(Vector2(x,531+76*v),Vector2(106,242),Color(.024,.02,.028,v),"pool")
		glow(Vector2(x,547+62*v),Vector2(95+88*v,35),Color(.011,.012,.018,v))

func front() -> void:
	if vx>5150 and vx<13050:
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
			var color := Color(.64,.64,.68,.92)
			foreground.draw_set_transform(Vector2(x,y),sin(now*.76+id)*.028)
			foreground.draw_texture_rect(props.leaves,Rect2(-size*.5,-95+sin(id*2.5)*18,size,160),false,color)
		foreground.draw_set_transform(Vector2.ZERO)
