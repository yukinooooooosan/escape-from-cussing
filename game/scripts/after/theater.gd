extends RefCounted
## The last reverse shot. Stagger the closing circle, leaving the center
## and the very top of her head visible against the blank projector.
const HOUSE=preload("res://art/reel/house.png")
const CHAIR=preload("res://art/reel/chair.png")
# Atlas index, final x, crown y, body height, arrival.
const MEN:=[
	[4,640,318,390,1.19],[5,534,329,365,1.34],[2,739,330,369,1.63],
	[3,437,286,443,1.56],[7,849,280,434,1.73],[4,190,216,549,1.96],
	[6,1073,213,542,1.8],[5,43,241,509,2.07],[7,1229,244,513,2.21],
	[1,327,240,532,2.41],[2,956,218,550,2.29],[0,151,204,609,2.9],[6,1120,201,604,2.76]]
const HEAD_X:=[206.,588.,951.,1335.,217.,584.,978.,1358.]

static func house(v):
	var t:float=v.t
	v.draw_rect(v.FULL,Color("0e0a0d"))
	var light:float=.95+.027*sin(t*46.)+.019*sin(t*63.)-.19*exp(-pow((t-2.86)/.042,2))
	v.draw_texture_rect(HOUSE,Rect2(-143,-15,1566,681),false,Color(.66,.6,.61))
	v.draw_rect(Rect2(103,40,1074,574),Color(.49,.5,.53)*Color(light,light,light))
	v.glow(Vector2(639,266),Vector2(1282,927),Color(.99,.96,.87,.84*light))
	for i in 84:
		var x:=116.+fposmod(125.41*i+12.*t,1040.)
		var y:=48.+fposmod(51.7*i+37.*t,487.)
		v.draw_circle(Vector2(x,y),.51+.6*sin(i*7.),Color(.91,.89,.83,.32))
	for j in MEN.size():
		var row:Array=MEN[j]
		var id:int=row[0]
		var x:float=row[1]
		var inward:=signf(640.-x)
		var walk:=smoothstep(row[4],row[4]+.94,t)
		var lean:=smoothstep(row[4]+.38,row[4]+1.31,t)
		var tilt:=inward*(.021+.038*lean+.004*sin(t*1.31+j))
		var flip:=1.
		if x>640 and id<4 or x<640 and id>4:flip=-1.
		var y:float=row[2]+9.*lean+2.*sin(t*1.8+j)-absf(sin(PI*walk*2.))*7.
		var h:float=row[3]
		var w:=h*.755
		var a:=clampf(1.43-j*.035,1.,1.45)*light
		var p:=Vector2(x-inward*(1.-walk)*(80.+j*13.),y)
		var src:=Rect2(HEAD_X[id]-181.,512.*floorf(id/4.),361.,510.)
		if id==4:src.position.x=19.
		v.draw_set_transform(p,tilt,Vector2(flip,1))
		v.draw_texture_rect_region(v.art.crowd,Rect2(-w*.5,0,w,h),src,Color(a,a*.98,a*.99))
		v.draw_set_transform(Vector2.ZERO)
	var slump:=smoothstep(2.44,3.89,t)
	var head:=Vector2(640+3.*sin(1.53*t),626.+75.*slump+1.4*sin(3.*t))
	v.sprite(v.stage.actor.parts.away3,head,Vector2(143,160),Vector2(.5,.5),-.08,Color(.73,.67,.63))
	v.draw_rect(Rect2(0,676,1280,44),Color("0b0707"))
	for j in range(-2,3):
		var center:=640.+j*269.
		var fold:=sin(14.*t)*exp(-pow((t-2.94-.05*j)/.13,2))*5.
		v.draw_texture_rect(CHAIR,Rect2(center-135.,643.+fold,270.,96.),false,Color(.68,.57,.6))
