extends "res://scripts/mesh_art.gd"
## The reverse shot stays square to the screen. The earlier performances
## still come from the original 15 fps subviewport, not a second movie.
const Run=preload("res://scripts/journey.gd")
const M=Run.Marks
const GOLD=preload("res://art/reel/master.png")
const DOOR=preload("res://art/reel/latch.png")
const HOUSE=preload("res://art/reel/house.png")
const CHAIR=preload("res://art/reel/chair.png")
const JACKET=preload("res://art/reel/jacket.png")
const FULL=Rect2(0,0,1280,720)
const IMAGE=Rect2(201,29,878,320)
const CENTER=Vector2(640,189)
# Row, seat, portrait, arrival (at a cut), moment of eye contact.
const CAST=[
 [0,-4,2,-1.,10.55],[0,4,6,3.72,12.32],[0,2,5,8.05,13.53],
 [0,-2,1,9.22,12.1],[0,5,7,10.5,13.74],[0,-5,3,10.5,11.2],
 [0,-1,0,13.5,13.5],[0,1,4,13.5,13.5],[0,-3,3,15.,15.],
 [0,3,7,16.7,16.7],[1,-2,3,5.31,9.21],
 [1,1,7,10.5,13.42],[1,-1,1,12.2,13.24],
 [1,-3,2,13.5,13.5],[2,1,4,9.22,11.32],[2,2,6,13.5,13.5],
 [2,-2,2,15.,15.]]
const SHUTTERS=[1.93,3.72,5.31,8.05,9.22,10.5,12.2,13.5,15.,16.7]
var r:Run
var people:Dictionary
var parts:Dictionary
var props:Dictionary
var men:Array[Texture2D]=[]
var film:=Sprite2D.new()
var rows:=preload("res://scripts/mesh_art.gd").new()
var t:=0.
var age:=0.
var out:=-1.
var stop:=0.
var flash:=0.
var level:=0.
var crowd:=0.
var warmth:=0.
var lift:=0.
var contact:=Vector2.ZERO

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for i in 8:men.append(load("res://art/reel/man%d.png"%i))
	add_child(film)
	film.position=CENTER
	film.scale=Vector2.ONE*1.37
	film.region_enabled=true
	film.region_rect=Rect2(2,23,640,234)
	add_child(rows)
	rows.draw.connect(front)

func refresh(state:Run,stage):
	r=state
	visible=r.action==Run.Action.SEAT and r.projection_time()>=.91 and stage.special.projector!=null
	if not visible:
		film.texture=null
		return
	t=r.projection_time()
	out=r.left_seat
	age=t+maxf(0,out)
	people=stage.people
	props=stage.props
	parts=stage.actor.parts
	var projector=stage.special.projector
	warmth=float(projector.reel.scene in ["lovers","eyes"] and t<M.DOOR_FILM)
	film.texture=projector.booth.get_texture()
	film.material=projector.lens
	film.visible=t<M.DOOR_FILM and r.cause!="row"
	# An uneven shutter, then a stall. Keep the key readable until cutoff.
	stop=smoothstep(M.LIMIT-1.04,M.LIMIT-.16,t)
	var dip:=0.
	for point:float in SHUTTERS:dip=maxf(dip,exp(-pow((age-point)/.074,2)) if out<0. or t>=point else 0.)
	level=(1.-dip*.78)*(.96+.031*sin(43.*age)+.023*sin(69.*age)-stop*.22*pow(sin(22.*age),2))
	lift=smoothstep(.03,.87,out)
	flash=0.
	if r.cause=="row":
		flash=smoothstep(.56,.64,r.aftershock())*(1.-smoothstep(.76,.95,r.aftershock()))
		level=flash
	var spill:=.8 if t<M.DOOR_FILM else .49 if t<M.KEY_FRAME else .72
	crowd=level*lerpf(spill,1.22,smoothstep(.06,.62,out))
	queue_redraw()
	rows.queue_redraw()

func glow(v,p:Vector2,size:Vector2,c:Color):
	v.draw_texture_rect(props.glow,Rect2(p-size*.5,size),false,c)

func _draw():
	draw_rect(FULL,Color.BLACK)
	if r.cause=="row" and flash<=0:return
	draw_texture(HOUSE,Vector2.ZERO,Color(.39,.37,.46)*Color(.7+crowd*.56,.7+crowd*.56,.7+crowd*.56,1.))
	draw_rect(Rect2(0,348,1280,372),Color("080509"))
	glow(self,CENTER,Vector2(1750,981),Color(.46,.54,.72,.16*crowd))
	if film.visible:return
	var white:=smoothstep(.0,.44,out) if r.memory.has_key else flash*.94
	var grey:=.046*level+white*.89
	draw_rect(IMAGE,Color(grey,grey*1.05,grey*1.13))
	if t<M.KEY_FRAME:
		var s:=smoothstep(M.DOOR_FILM,M.KEY_FRAME,t)
		var size:=Vector2(123,232)*(1.+.2*s)
		var p:=CENTER+Vector2(0,3)
		var col:=.86+.17*sin(38.*t)*exp(-pow((t-11.08)/.2,2))
		sprite(DOOR,p,size,Vector2(.5,.5),.0,Color(col,col,col*1.15))
		glow(self,p+Vector2(0,size.y*.5),Vector2(360,41),Color(1.,.79,.47,.65))
	else:
		glow(self,CENTER,Vector2(770,365),Color(.8,.73,.61,.11*level))
	# Fine scratches on the projected image only.
	for j in 4:
		var x:=IMAGE.position.x+67+238*j+cos(floor(age*15)*.7+j)*1.4+stop*5*sin(55*age)
		draw_line(Vector2(x,31),Vector2(x+1,346),Color(.85,.8,.74,.035+stop*.15))
	for i in 114:
		var p:=Vector2(fposmod(i*151.37+floor(age*15)*28.,877.),fposmod(i*17.8+floor(age*15)*99.,319.))
		draw_circle(IMAGE.position+p,.36+.56*cos(5.*i),Color(1.,.95,.82,.22*level))

func patron(id:int,p:Vector2,h:float,turn:float,light:float,seed:float,lean:=0.):
	var dir:=signf(640.-p.x)
	var lurch:=smoothstep(.52,.91,r.aftershock())*h
	var breath:=sin(age*2.55+seed)*h*.009
	var tilt:=lean+.014*cos(age*2.1+seed)+dir*(.11*sin(PI*turn)+.05*stop+.33*lurch/h)
	p+=Vector2(dir*(.08*turn*h+.44*lurch),breath-.07*h*sin(turn*PI)-.46*lurch)
	var k:=light*(.94+.1*sin(seed))
	var tint:=Color(k,k*.95,k*1.08)*Color(1.+.33*warmth,1.-.3*warmth,1.-.17*warmth)
	var back:Texture2D=people["rear"+str(id%5)]
	if turn<.67:
		rows.sprite(back,p,Vector2(h*(1.04-.42*turn),h*.95),Vector2(.5,1),tilt,Color(tint,1.-smoothstep(.34,.67,turn)))
	if turn>.29:
		var w:=h*(1.06 if id==0 else .96)*(.72+.28*turn)
		rows.sprite(men[id],p,Vector2(w,h),Vector2(.5,1),tilt,Color(tint,smoothstep(.29,.63,turn)))

# These two ignore the film. At the close-up they stop murmuring,
# pull apart, then look straight at the seat behind them.
func whisper(y:float,h:float,k:float):
	var release:=smoothstep(.0,.42,out)
	for i in 2:
		var turn:=maxf(smoothstep(6.37+i*.95,6.98+i*.95,age),release)
		var close:=(1.-maxf(release,smoothstep(4.19+i*.31,5.94+i*.48,age)))
		var side:=1.-2.*i
		var lean:=close*(.23+.06*sin(4.*age+i))
		var p:=Vector2(978.+169.*i+side*24.*close,y+40.+close*(6.+3.*sin(age*6.+i)))
		patron(6 if i==0 else 5,p,h,turn,k,i*1.9,side*lean)

	# Smoke catches the projected light above the aisle.
	if age<7.5 and out<.38:
		var fade:=(1.-smoothstep(5.,7.5,age))*(1.-release)
		var drag:=smoothstep(.45,1.85,age)*(1.-smoothstep(2.57,4.9,age))
		var tip:=Vector2(1197.-23.*drag,y+25.-80.*drag)
		var wrist:=tip+Vector2(-20.+4.*drag,28.)
		sleeve(Vector2(1186.,y+79.),wrist,30.,Color(.46,.36,.35,fade))
		rows.sprite(parts.curl,wrist,Vector2(22,34),Vector2(.43,.9),-.32,Color(.67,.49,.45,fade*crowd))
		rows.draw_line(tip,tip+Vector2(-18,6),Color(.59,.49,.41,fade),3.)
		rows.draw_circle(tip,2.2,Color(1.,.32,.08,fade))
		glow(rows,tip,Vector2(48,42),Color(1.,.16,.03,fade*(.25+.52*drag)))
		preload("res://scripts/late_show.gd").smoke(rows,tip,age,fade*crowd)

func seats(row:int):
	var stride:float=[108.,169.,269.][row]
	var y:float=[417.,501.,627.][row]
	var h:float=[94.,148.,239.][row]
	var k:float=crowd*[.76,.89,1.07][row]
	for seat in CAST:
		if seat[0]!=row or t<seat[3]:continue
		var x:float=640.+seat[1]*stride
		var turn:=maxf(smoothstep(seat[4],seat[4]+.58,age),smoothstep(.02,.38,out))
		patron(seat[2],Vector2(x,y+39),h,turn,k,x*.14)
	if row==1:whisper(y,h,k)
	if row==2:
		# Only the first neighbor visibly crosses the empty seats.
		if t>2.81:
			var slide:=smoothstep(2.81,3.96,age)*.55+.45*smoothstep(4.63,6.26,age)
			var stride_up:=sin(PI*slide)
			var p:=Vector2(-105+476*slide,y+46-126*stride_up-11*sin(TAU*slide*3.))
			patron(0,p,255,maxf(smoothstep(5.9,6.72,age),lift),k,2.)
		hero()
	for n in range(-6,7):
		var x:=640.+stride*n
		if x< -stride*.5 or x>1280+stride*.5:continue
		var tint:=.09+crowd*.51
		var w:=stride*.98
		rows.draw_rect(Rect2(x-w*.5,y+31,w,127),Color("0e080c"))
		rows.draw_texture_rect(CHAIR,Rect2(x-w*.5,y,w,stride*.45),false,Color(tint,tint,tint*1.26))
		if row==2:
			var q:=Vector2(x+stride*.5,644)
			rows.draw_line(q+Vector2(0,-8),q+Vector2(0,94),Color(.18,.097,.061),17)
			rows.draw_line(q,q+Vector2(0,90),Color(.48,.28,.14,crowd),4)

func sleeve(a:Vector2,b:Vector2,w:float,c:Color):
	var d:=b-a
	rows.sprite(parts.office_cuff,a,Vector2(w,d.length()+w*.47),Vector2(.5,.19),d.angle()-PI*.5,c)

func hero():
	var shiver:=sin(age*3.)*2.+7.*exp(-pow((t-6.12)/.19,2))
	# Push on the armrests first. A renewed hold reverses this gesture
	# without turning the audience or starting the key's flight.
	var brace:=r.half_rise()*(1.-lift)
	var height:=lift+.32*brace
	var head:=Vector2(640-12.*sin(height*PI),442+shiver-159*height)
	var lean:=sin(PI*height)
	var neck:=head+Vector2(0,64-15*lean)
	var tone:=.51+.71*crowd
	rows.sprite(JACKET,neck,Vector2(222,338+19*lean),Vector2(.5,.09),-.018*lean,Color(tone,tone,tone*1.18))
	var reach:=smoothstep(.08,.69,out)*(1.-smoothstep(.97,1.45,out)) if r.memory.has_key else 0.
	for i in [-1.,1.]:
		var shoulder:=neck+Vector2(i*87,32)
		var elbow:=shoulder+Vector2(i*(32+13*brace),114+21*brace)
		var hand:=Vector2(640+i*134,665-92*lift-10*brace)
		if i>0.:
			elbow=elbow.lerp(shoulder+Vector2(91,36),reach)
			hand=hand.lerp(head+Vector2(172,11+17*smoothstep(.79,.95,out)),reach)
			contact=hand+Vector2(-12,-29)
		var color:=Color(tone*.72,tone*.74,tone*.91)
		sleeve(shoulder,elbow,67,color)
		sleeve(elbow,hand,53,color)
		if i>0. and r.memory.has_key and out>.26:
			var close:=smoothstep(M.KEY_CATCH,M.KEY_CATCH+.15,out)
			rows.sprite(parts.curl if close<.5 else parts.clutch,hand,Vector2(53,76-22*close),Vector2(.51,.93),-.26,Color(.98,.85,.71))
		else:
			rows.sprite(parts.clutch,hand,Vector2(42,47),Vector2(.5,.86),i*.23,Color(.58,.49,.44))
	var angle:=.014*sin(age*2.1)-.074*exp(-pow((t-7.2)/.56,2))+.13*reach-.063*brace
	rows.sprite(parts.away3,head,Vector2(155,177-6*lean),Vector2(.5,.5),angle,Color(tone,tone*.91,tone*.85))

func golden_key():
	if not preload("res://scripts/encounters/seat.gd").key_visible(t) or r.cause=="row":return
	var fall:=smoothstep(.01,M.KEY_CATCH,out)
	var spin:=minf(t-M.KEY_FRAME,3.17)*1.7
	var tilt:=-.88+.45*sin(spin)+stop*.025*sin(59*t)
	var wide:=.68+.32*absf(cos(spin*1.55))
	var p:=CENTER+Vector2(2.*sin(3.*t),6.*sin(spin))
	p=p.lerp(contact,fall)+Vector2(74,-56)*sin(PI*fall)
	var size:=lerpf(284.,62.,pow(fall,.74))
	var a:=1.-smoothstep(1.07,1.43,out)
	glow(rows,p,Vector2(433,314)*size/220.,Color(1.,.56,.17,.21*a))
	rows.sprite(GOLD,p,Vector2(size*.459*wide,size),Vector2(.5,.5),lerpf(tilt,-.21,fall)+TAU*fall,Color(1.19,1.12,1.,a))
	if out>M.KEY_CATCH+.07:
		rows.sprite(parts.clutch,contact+Vector2(12,29),Vector2(53,54),Vector2(.51,.93),-.26,Color(.98,.85,.71))
	else:
		glow(rows,p+Vector2(-.145*wide,-.32).rotated(lerpf(tilt,-.21,fall)+TAU*fall)*size,Vector2(92,53),Color(1.,.82,.52,.39+.35*sin(5.*age)))

func front():
	if r.cause=="row" and flash<=0:return
	glow(rows,CENTER,Vector2(1510,816),Color(.61,.70,.89,.108*crowd))
	if warmth>0.:
		glow(rows,CENTER,Vector2(1595,1044),Color(.96,.025,.14,.16*crowd))
	for side in [-1.,1.]:
		var aisle:=Vector2(640.+side*567.,332.)
		glow(rows,aisle,Vector2(206,436),Color(.94,.015,.067,.28*crowd))
	# A splice at the instant she stood up last time. Only the film slips.
	if r.thoughts.again and out<0 and film.visible:
		var gap:=t-clampf(r.thoughts.last_exit,1.35,M.DOOR_FILM-.32)
		if gap>=0 and gap<.28:
			var slip:=sin(PI*gap/.28)
			for i in 5:
				var x:=25.+slip*20.*sin(33.*gap+i*3.)
				rows.draw_texture_rect_region(film.texture,Rect2(201,29+64*i,878,64),Rect2(x,23+46*i,593,46),Color(.95,.82,.69,.8*slip))
			rows.draw_line(Vector2(201,59+247*slip),Vector2(1079,57+247*slip),Color(.88,.79,.68,.7*slip),3.)
	for row in 3:seats(row)
	for side in [-1,1]:
		if t>(13.5 if side<0 else 15.):
			rows.sprite(people.rear2 if side<0 else people.rear0,Vector2(640+side*567,810),Vector2(339,312),Vector2(.5,1),-.14*side,Color(.34,.29,.32))
	if r.cause=="row":
		for j in 6:
			var side:=1-2*(j%2)
			var arm:=Vector2(640+side*(36+j*13),454+j*39)
			rows.draw_set_transform(arm,side*.22,Vector2(-side,1))
			rows.draw_texture_rect(people["hand"+str(j)],Rect2(-549,-82,549,164),false,Color("604744"))
			rows.draw_set_transform(Vector2.ZERO)
		rows.draw_rect(FULL,Color(0,0,0,1.-flash))
		return
	golden_key()
	var shade:=maxf(1.-smoothstep(.91,1.16,age),smoothstep(.61,1.02,out) if not r.memory.has_key else smoothstep(1.29,1.66,out))
	rows.draw_rect(FULL,Color(0,0,0,maxf(shade,.55*(1.-level))))
