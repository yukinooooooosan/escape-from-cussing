extends RefCounted
const Watch=preload("res://art/people/watcher.png")
const Face=preload("res://art/people/watch_left.png")
const Wait=preload("res://art/people/escort_stop.png")
const Coat=preload("res://art/people/escort_top.png")
const Front=preload("res://art/people/escort_front.png")
const Back=preload("res://art/people/escort_back.png")

static func watcher(v,x:float,t:float):
	var color:=Color(.68,.71,.87)
	var breath:=.92*sin(t*1.52)
	v.sprite(Watch,Vector2(6734,566),Vector2(105,234+breath),Vector2(.5,1.),0.,color)
	var side:=clampf((x-6734.)/152.,-1.,1.)
	var turn:=smoothstep(.22,.86,absf(side))
	if turn>0:
		v.draw_set_transform(Vector2(6734+side*2.8,358-breath),.045*side,Vector2(-signf(side),1.))
		v.draw_texture_rect(Face,Rect2(-19,-23,39,50),false,Color(color,turn))
		v.draw_set_transform(Vector2.ZERO)

static func lobby(v,r):
	var l=r.lobby
	var t:float=l.lift
	if t>=1.23:return
	# A single room key goes dark after he picks the lowest rate.
	if l.choice>=3.14:
		v.draw_rect(Rect2(17791,225,91,103),Color(.059,.02,.035,.85))
		v.glow(Vector2(17837,344),Vector2(45,26),Color(1.,.2,.09,.74))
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
	var feet:=Vector2(l.man,599)
	var a:=1.-smoothstep(.44,.99,t)
	var color:=Color(.92,.75,.73,a)
	v.ellipse(feet,Vector2(86,8),Color(.04,.015,.031,.69*a))
	var still:=float(l.look>.46)
	if still<1.:
		var stride:float=l.stride/94.*PI
		var bend:float=l.walking
		var bob:=3.8*cos(2.*stride)*bend
		var hips:=feet+Vector2(0,-159+bob)
		var tint:=Color(color,a*(1.-still))
		for leg in 2:
			var phase:=stride+leg*PI
			var u:=fposmod(phase,TAU)/PI
			var swing:=maxf(0.,-sin(phase))
			var reach:=1.-2.*u if u<1. else -1.+2.*smoothstep(1.,2.,u)
			var shoe:=feet+Vector2(reach*47.*bend+(-9 if leg==0 else 8),-23.*swing*bend)
			var knee:=hips.lerp(shoe,.52)+Vector2(6.+24.*swing*bend,-3)
			var points:=PackedVector2Array()
			for j in 19:
				var h:=j/18.
				var base:=hips.lerp(knee,h*2.) if h<.5 else knee.lerp(shoe,h*2.-1.)
				var width:=94. if leg==0 else 139.
				# Undo the source stride around each trouser seam. The soles
				# translate as a unit once they are on the carpet.
				var seam:=clampf((h-.22)/.61,0.,1.)
				var bias:=lerpf(-19.,21.,seam) if leg==0 else lerpf(32.,-21.,seam)
				points.append(base+Vector2(bias-width*.5,0))
				points.append(base+Vector2(bias+width*.5,0))
			v.strip(Back if leg==0 else Front,points,PackedColorArray([tint.darkened(.25) if leg==0 else tint]))
		v.sprite(Coat,hips+Vector2(1,30),Vector2(107,209),Vector2(.5,1),.019*sin(stride)*bend,tint)
	if still>0.:
		v.sprite(Wait,feet,Vector2(136,337+1.2*cos(1.7*r.clock)),Vector2(.5,1),0.,Color(color,still*a))
