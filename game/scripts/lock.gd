extends RefCounted
## Match the painted knob and escutcheon in the approach and the insert.
const Flight=preload("res://scripts/flight_view.gd")
const FULL=Rect2(0,0,1280,720)
const HOLE=Vector2(50./260.,289./480.)
const KNOB=Vector2(49./260.,222./480.)
# Closing in from behind, the first fingers pin her wrist to the wood.
# Position each sleeve from its fingertips, keeping its cuff off camera.
func grasp(v,t:float,wrist:Vector2):
	var pull:=smoothstep(20.09,20.46,t)
	for i in 12:
		var side:=1. if i%2==0 else -1.
		var delay:=i*.049
		var reach:=smoothstep(19.63+delay,20.07+delay,t)
		if reach<=0.:continue
		var target:=wrist+Vector2(47*side,77.) if i<2 else Vector2(640.+side*(52.+114.*sin(3.4*i)),340.+308.*cos(7.67*i))
		var angle:=(-.51+.87*sin(i*4.2))*(1.-.45*pull)
		var p:=target+Vector2(-side*965.,150.+.18*i*72.)*(1.-reach)
		var c:=.73-.025*i
		var w:=1020.+i*21.
		v.draw_set_transform(p,angle*side,Vector2(side,1))
		v.draw_texture_rect(v.stage.people["hand"+str(i%6)],Rect2(-w,-135.,w,268.+i*7.),false,Color(c,c*.88,c*.79))
		v.draw_set_transform(Vector2.ZERO)
	v.draw_rect(FULL,Color(0.,0.,0.,smoothstep(20.31,20.43,t)))

func shot(v,t:float):
	if t<17.84:return
	var escape:bool=v.run.memory.has_key
	if not escape and t>=20.43:
		v.draw_rect(FULL,Color.BLACK)
		return
	var fade:=smoothstep(17.84,18.07,t)
	if t<18.07:
		v.draw_rect(FULL,Color(0,0,0,fade))
		return
	var frame:=Rect2(326, -266,644,1189)
	var push:=smoothstep(18.07,19.69,t)
	var open:=smoothstep(19.94,21.3,t) if escape else 0.
	var through:=smoothstep(20.51,22.16,t)
	frame.position+=Vector2(-102,-163)*push
	frame.size*=1.+.21*push
	frame.position=frame.position.lerp(Vector2(-410,-1068),through)
	frame.size=frame.size.lerp(Vector2(2130,3300),through)
	if open<=0:v.draw_rect(FULL,Color.BLACK)
	else:v.draw_rect(FULL,Color("fff8e5"))
	var knock:=exp(-pow((t-19.31)/.066,2))+exp(-pow((t-19.63)/.065,2))
	var rattle:=0. if escape else exp(-pow((t-18.29)/.17,2))
	if not escape:rattle+=exp(-pow((t-18.87)/.21,2))
	if escape:knock=0.
	frame.position.x+=sin(62*t)*(rattle*4.+knock*9.)
	v.draw_rect(Rect2(-500,0,frame.position.x+500,721),Color("0e0909"))
	v.draw_rect(Rect2(frame.end.x,0,1500,721),Color("0e0909"))
	v.draw_rect(frame.grow(10),Color("59361c"),false,9.)
	# Door swings inward on its right hinge. The frame then passes the camera.
	var edge:=frame.position.x+frame.size.x*(1.-cos(open*1.565))
	var leaf:=Rect2(edge,frame.position.y,frame.end.x-edge,frame.size.y)
	v.draw_texture_rect(Flight.DOOR,leaf,false,Color.WHITE.darkened(open*.34))
	if open>0:
		v.draw_rect(Rect2(edge-16,0,16,720),Color("3b2418"))
		v.splash(Vector2(edge,360),Vector2(480,1500),Color(1.,.74,.39,.55*open))
	var hole:=leaf.position+leaf.size*HOLE
	var knob:=leaf.position+leaf.size*KNOB
	v.splash(hole,Vector2(626,912),Color(1.,.68,.32,.13*(1.-open)))
	if t<20.44:
		var take:=smoothstep(18.44,18.91,t)
		var release:=smoothstep(19.75,20.36,t) if escape else .46*smoothstep(20.09,20.43,t)
		var twist:=smoothstep(19.06,19.61,t)
		var wrist:=knob+Vector2(15+6*sin(t*51)*rattle,61+6*cos(t*51)*rattle)
		if escape:
			var a:=smoothstep(18.29,18.54,t)
			var direction:=Vector2.from_angle(-.32-.53*twist)
			var tip:=hole+Vector2(81,375)*(1.-a)+Vector2(113,136)*(1.-take)+Vector2(12*sin(38*t),7*cos(40*t))*(1.-take)
			var span:=(210.-110.*take)
			var bow:=tip+direction*span
			wrist=bow+Vector2(23.,82.)
			if a>.03:
				v.splash(tip,Vector2(91,72),Color(1,.72,.26,.29*a))
				v.sprite(Flight.KEY,tip,Vector2(81.-65.*sin(PI*twist),span*1.26),Vector2(.5,.982),direction.angle()+PI*.5,Color(1.,1.,1.,a*(1.-release)))
		else:
			var pull:=smoothstep(19.,19.16,t)
			wrist=wrist.lerp(knob+Vector2(194-47*knock,33.-97.*knock),pull)
		wrist+=Vector2(164,420)*((1.-smoothstep(18.02,18.29,t))*(0. if escape else 1.)+release)
		var arm:=Vector2(425,846)-wrist
		v.sprite(v.stage.actor.parts.blouse_cuff,wrist,Vector2(210,arm.length()+83.),Vector2(.5,.96),arm.angle()+PI*.5,Color("bea28b"))
		v.sprite(v.stage.actor.parts.clutch,wrist,Vector2(124,167),Vector2(.43,.94),-.22-.44*rattle+.26*twist,Color("edcfae"))
		if not escape:grasp(v,t,wrist)
	v.draw_rect(FULL,Color(0,0,0,1.-smoothstep(18.07,18.28,t)))
	if escape:
		v.splash(Vector2(450,341),Vector2(1734,1410),Color(1.,.94,.79,open*.91))
		v.draw_rect(FULL,Color(.998,.987,.974,smoothstep(20.37,22.08,t)))
