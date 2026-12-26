extends RefCounted
const Watch=preload("res://art/people/watcher.png")
const Face=preload("res://art/people/watch_left.png")
const Wait=preload("res://art/people/escort_stop.png")
const Coat=preload("res://art/people/escort_top.png")
const Front=preload("res://art/people/escort_front.png")
const Back=preload("res://art/people/escort_back.png")

const Swing=preload("res://art/people/escort_swing.png")
const Relaxed=preload("res://art/people/escort_relaxed.png")
const Turn=preload("res://art/people/escort_turn.png")
const Body=preload("res://art/people/escort_body.png")
const Nape=preload("res://art/people/escort_nape.png")
const Tilt=preload("res://art/people/escort_tilt.png")
const Glance=preload("res://art/people/escort_glance.png")
const Sleeve=preload("res://art/people/escort_sleeve.png")
const WatchHand=preload("res://art/people/escort_watch.png")
const Side=preload("res://art/people/panel_side.png")
const HerBack=preload("res://art/people/panel_back.png")
const Bob=preload("res://art/people/panel_head.png")
const Purse=preload("res://art/people/panel_bag.png")

static func watcher(v,x:float,t:float):
	var color:=Color(.68,.71,.87)
	var duck:float=v.window(v.run.glances.visitor,.03,.42,1.41,2.38)
	color=color.lerp(Color("a38679"),duck*.64)
	var breath:=.92*sin(t*1.52)
	v.sprite(Watch,Vector2(6734,566),Vector2(105,234+breath),Vector2(.5,1.),0.,color)
	var side:=clampf((x-6734.)/152.,-1.,1.)
	var turn:=smoothstep(.22,.86,absf(side))
	if turn>0:
		v.draw_set_transform(Vector2(6734+side*2.8,358-breath+duck*3.),.045*side+.27*duck,Vector2(-signf(side),1.))
		v.draw_texture_rect(Face,Rect2(-19,-23,39,50),false,Color(color,turn))
		v.draw_set_transform(Vector2.ZERO)

static func lobby(v,r):
	var l=r.lobby
	var t:float=l.lift
	if t>=1.23:return
	var elapsed:float=l.choice-l.TOUCH
	if l.choice>.42 and elapsed<0.:
		var glow:float=smoothstep(.42,1.07,l.choice)*(.58+.25*cos(3.7*r.clock))
		v.draw_rect(l.ROOM_207,Color(.98,.69,.51,glow),false,1.8,true)
		v.glow(l.ROOM_207.get_center(),Vector2(145,110),Color(1.,.55,.28,.25*glow))
	if elapsed>=0.:
		var cell:Rect2=l.ROOM_207
		var flash:=1.-smoothstep(.04,.21,elapsed)
		v.draw_rect(cell,Color(.049,.023,.047,.93*(1.-flash)))
		if flash>0.:
			v.draw_rect(cell,Color(1.,.68,.38,.35*flash))
			v.draw_rect(cell,Color(1.,.83,.59,flash),false,2.,true)
			v.glow(cell.get_center(),Vector2(138,127),Color(1.,.57,.3,.53*flash))
	var aperture:=smoothstep(-148.,-54.,r.x-l.LIFT)*(1.-smoothstep(.16,.96,t))
	if aperture>0. and v.plates.has(14):
		for side in [-1,1]:
			var off:float=side*93.*aperture
			var door:=Rect2(18580+minf(off,0.),166,absf(off),436)
			v.draw_rect(door,Color("261821"))
			var panel:=Rect2(18580+minf(side*95,0),166,95,436)
			var source:=panel
			source.position.x-=17440
			panel.position.x+=off
			v.draw_texture_rect_region(v.plates[14],panel,source,Color("bca39f"))
		v.glow(Vector2(18580,556),Vector2(252,312),Color(.97,.52,.22,.39*aperture))
	var c:float=l.choice
	var step:float=v.window(c,.0,.46,3.28,l.LEAVE)
	var feet:=Vector2(l.man+34.*step,610.-9.*step)
	var alpha:=1.-smoothstep(.44,.99,t)
	var color:=Color(.93,.81,.79,alpha)
	v.ellipse(feet,Vector2(76,8),Color(.04,.015,.031,.64*alpha))
	if step>.83:
		select_room(v,l,feet,color)
	elif step>.06:
		v.sprite(Turn,feet,Vector2(132,397),Vector2(.5,1),0.,color)
	elif l.look>.46:
		v.sprite(Wait,feet,Vector2(164,398+1.2*cos(1.7*r.clock)),Vector2(.5,1),0.,color)
	else:
		walk(v,l,feet,color)
	if at_board(c):companion(v,l,c)

static func walk(v,l,feet:Vector2,tint:Color):
	var stride:float=l.stride/94.*PI
	var bend:float=l.walking
	var bob:=3.8*cos(2.*stride)*bend
	var hips:=feet+Vector2(0,-193+bob)
	for leg in 2:
		var phase:=stride+leg*PI
		var u:=fposmod(phase,TAU)/PI
		var swing:=maxf(0.,-sin(phase))
		var reach:=1.-2.*u if u<1. else -1.+2.*smoothstep(1.,2.,u)
		var shoe:=feet+Vector2(reach*47.*bend+(-9 if leg==0 else 10),-23.*swing*bend)
		var knee:=hips.lerp(shoe,.52)+Vector2(6.+24.*swing*bend,-3)
		var points:=PackedVector2Array()
		for j in 19:
			var h:=j/18.
			var base:=hips.lerp(knee,h*2.) if h<.5 else knee.lerp(shoe,h*2.-1.)
			var width:=136. if leg==0 else 153.
			# Remove the lean in the source trousers, keeping the shoes rigid.
			var seam:=clampf((h-.16)/.64,0.,1.)
			var bias:=lerpf(-39.,33.,seam) if leg==0 else lerpf(36.,-16.,seam)
			points.append(base+Vector2(bias-width*.5,0))
			points.append(base+Vector2(bias+width*.5,0))
		v.strip(Back if leg==0 else Front,points,PackedColorArray([tint.darkened(.21) if leg==0 else tint]))
	var roll:=.019*sin(stride)*bend
	var pivot:=hips+Vector2(13,37)
	v.sprite(Coat,pivot,Vector2(148,243),Vector2(.5,1),roll,tint)
	var arm:=pivot+Vector2(-29,-150).rotated(roll)
	v.sprite(Swing,arm,Vector2(65,172),Vector2(.66,.125),-.12-.215*cos(stride-.21)*bend,tint)

static func at_board(c:float)->bool:
	return c>=.30 and c<3.66

static func companion(v,l,c:float):
	var step:float=v.window(c,.30,.92,3.22,3.66)
	var feet:=Vector2(l.PANEL-54.*step,622.-13.*step)
	var k:=.78-.025*step
	var tint:=Color("cfbdb9")
	v.ellipse(feet,Vector2(56,7),Color(.055,.017,.037,.57))
	if step<.37:
		v.sprite(Side,feet,Side.get_size()*k,Vector2(.5,1),0.,tint)
		return
	var sway:float=sin((c+l.wait_time)*4.3)
	var lean:float=v.window(c,.67,1.46,2.82,3.29)
	var yes:float=v.window(c,l.NOD,l.NOD+.19,l.NOD+.28,l.NOD+.63)
	var shoulder:=feet+Vector2(4.+4.*lean,-414.-1.5*sway+2.*yes)*k
	var pivot:=Vector2(765,599)
	var top:=shoulder-Vector2(78,9)*k
	v.sprite(HerBack,top,Vector2(139*k,feet.y-top.y),Vector2.ZERO,0,tint)
	v.sprite(Bob,shoulder+Vector2(1,6)*yes,Bob.get_size()*k,(pivot-Vector2(723,519))/Bob.get_size(),.12*lean-.045*sway+.12*yes,tint)
	var bag:=shoulder+Vector2(3,118)*k
	v.sprite(Purse,bag,Purse.get_size()*k,Vector2(.16,.12),.07*sin(c*8.)*(1.-lean)+.025*sway,tint)

static func select_room(v,l,feet:Vector2,tint:Color):
	var c:float=l.choice
	var glance:float=v.window(c,.68,1.17,2.34,2.68)
	var raising:float=v.window(c,1.53,2.34,2.93,3.44)
	var press:float=v.window(c,2.45,l.TOUCH,2.85,3.01)
	var k:=.80
	var neck:=feet+Vector2(-6.*glance-4.*raising,-346.+1.3*sin(3.*c)+3.*press)
	var origin:=neck-Vector2(83.,10.)*k
	v.sprite(Body,origin,Vector2(174.*k,feet.y-origin.y),Vector2.ZERO,0.,tint)
	if glance<.21:
		v.sprite(Nape,neck,Nape.get_size()*k,Vector2(.5,.91),.035*raising,tint)
	elif glance<.74:
		v.draw_set_transform(neck,-.04,Vector2(-k,k))
		v.draw_texture(Tilt,Vector2(-33,-64),tint)
		v.draw_set_transform(Vector2.ZERO)
	else:
		v.sprite(Glance,neck,Glance.get_size()*k,Vector2(.68,.805),-.075*glance,tint)
	# Two rigid pieces meet at the elbow. Resolve the final joint angles
	# from the same painted cell used for light and sound, in world pixels.
	var shoulder:=neck+Vector2(-56,36)*k
	if raising<.105:
		v.sprite(Relaxed,shoulder,Relaxed.get_size()*k,Vector2(.62,.089),raising+.03*sin(c*4.),tint)
		return
	var upper:=Vector2(-39,43)*k
	var fore:=Vector2(-63,-78)*k
	var target:Vector2=l.ROOM_207.get_center()+Vector2(9.*(1.-press),-7.-4.*(1.-press))
	var d:=target-shoulder
	var a:=upper.length()
	var b:=fore.length()
	var elbow_angle:=d.angle()-acos(clampf((d.length_squared()+a*a-b*b)/(2.*a*d.length()),-1.,1.))
	var wrist_angle:=(d-Vector2.from_angle(elbow_angle)*a).angle()
	var arm:=lerp_angle(1.75,elbow_angle,raising)+.28*sin(PI*raising)
	var hand:=lerp_angle(1.63,wrist_angle,smoothstep(.08,.95,raising))
	var elbow:=shoulder+Vector2.from_angle(arm)*a
	v.sprite(Sleeve,shoulder,Sleeve.get_size()*k,Vector2(58,20)/Sleeve.get_size(),arm-upper.angle(),tint)
	v.sprite(WatchHand,elbow,WatchHand.get_size()*k,Vector2(71,84)/WatchHand.get_size(),hand-fore.angle(),tint)
