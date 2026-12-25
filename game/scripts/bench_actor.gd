extends RefCounted
## Register each painted pose to the same moving head, feet and fingertips.
## This file only draws the encounter. The timing test still lives in
## encounters/bench.gd. X is relative to the centre of the bench.
const Run=preload("res://scripts/journey.gd")
const X=Run.BENCH
# Top-left corner and painted dimensions at each key.
const POSES:={
	8:Rect2(-108,333,169,259),
	1:Rect2(-118,336,175,257), 9:Rect2(-153,324,227,272),
	5:Rect2(-168,317,251,283), 2:Rect2(-203,330,307,274),
	3:Rect2(-239,355,444,267), 6:Rect2(-223,362,442,260),
	10:Rect2(-227,377,441,245), 11:Rect2(-154,323,197,280),
	4:Rect2(-120,334,177,260)}
# Left eye, forward hand, leading and trailing heels, in the source pose.
const LANDMARKS:={
	8:[Vector2(.26,.136),Vector2(.34,.47),Vector2(.17,.72)],
	1:[Vector2(.27,.132),Vector2(.08,.465),Vector2(.19,.723)],
	9:[Vector2(.332,.13),Vector2(.061,.59),Vector2(.45,.818)],
	5:[Vector2(.287,.129),Vector2(.053,.291),Vector2(.406,.728)],
	2:[Vector2(.456,.16),Vector2(.039,.225),Vector2(.465,.87)],
	3:[Vector2(.34,.18),Vector2(.033,.21),Vector2(.484,.958)],
	6:[Vector2(.21,.193),Vector2(.036,.77),Vector2(.387,.936)],
	10:[Vector2(.227,.301),Vector2(.043,.97),Vector2(.413,.931)],
	11:[Vector2(.058,.133),Vector2(.43,.397),Vector2(.28,.87)],
	4:[Vector2(.216,.13),Vector2(.083,.477),Vector2(.19,.769)]}
# time, drawing, eye, fingers, foot positions and floor height. First
# the knee bears the load, then the head leads, finally the hand opens.
const KEYS:=[
	[.0,1, -83.,369., -102.,453., -77.,16.,593.],
	[.083,9, -91.,360., -133.,466., -77.,16.,596.],
	[.184,5, -107.,351., -157.,414., -77.,18.,599.],
	[.31,2, -113.,358., -196.,380., -70.,65.,605.],
	[.413,3, -108.,376., -219.,376., -53.,130.,616.],
	[.56,3, -98.,392., -244.,391., -42.,176.,622.],
	[.706,3, -103.,402., -245.,412., -42.,176.,622.],
	[.828,3, -112.,418., -232.,456., -42.,176.,622.],
	[.983,6, -123.,433., -220.,536., -42.,176.,622.],
	[1.132,10, -135.,448., -207.,594., -42.,176.,622.],
	[1.211,10, -133.,445., -207.,592., -42.,176.,622.],
	[1.323,6, -122.,411., -189.,523., -42.,149.,618.],
	[1.45,5, -111.,378., -160.,429., -54.,87.,606.],
	[1.57,11, -122.,357., -83.,419., -75.,28.,597.],
	[1.71,11, -126.,370., -78.,434., -75.,17.,595.],
	[1.84,4, -92.,378., -102.,461., -75.,17.,593.],
	[2.04,8, -69.,371., -53.,450., -75.,17.,592.],
	[2.25,8, -53.,392., -52.,441., -75.,17.,592.],
	[2.38,7, -49.,384., -52.,437., -75.,17.,592.]]
var eye:=Vector2.ZERO
var palm:=Vector2.ZERO
var feet:=Vector2.ZERO
var floor_y:=0.
var drawing:=0

func keyframe(k:int,u:float):
	var a:Array=KEYS[k]
	var b:Array=KEYS[k+1]
	drawing=a[1] if u<.5 else b[1]
	eye=Vector2(lerpf(a[2],b[2],u),lerpf(a[3],b[3],u))
	palm=Vector2(lerpf(a[4],b[4],u),lerpf(a[5],b[5],u))
	feet=Vector2(lerpf(a[6],b[6],u),lerpf(a[7],b[7],u))
	floor_y=lerpf(a[8],b[8],u)

func draw(view,b:Run.Beat):
	var t:=b.t
	if not b.warn:
		view.reader(X-25,592,254)
		return
	# If the player held before the light went out, finish lifting
	# the phone during the first part of the rise.
	var held:=b.warning_age+maxf(.0,t)*5.
	var weight:=smoothstep(.12,.53,held)
	var lift:=smoothstep(.04,.27,held)
	var caught:float=view.run.lunge() if view.run.cause=="bench" else .0
	if t<.0 or held<.416:
		if held<.092:
			# The rectangle of blue light dies before his head lifts.
			view.reader(X-25,592,254,1.-smoothstep(.0,.079,held))
			return
		drawing=8 if held<.416 else 1
		eye=Vector2(-47.-16.*lift-19.*weight,390.-31.*lift+13.*weight)
		palm=Vector2(-52.-53.*smoothstep(.23,.58,held),445.+14.*weight)
		feet=Vector2(-76,16)
		floor_y=592.
	else:
		var k:=0
		while k+2<KEYS.size() and t>KEYS[k+1][0]:k+=1
		var u:=inverse_lerp(KEYS[k][0],KEYS[k+1][0],t)
		keyframe(k,clampf(u,.0,1.))
		# Longer attempts need a longer step, even on the way back.
		# Keep his weight over his planted knee when he retrieves it.
		var reach:=smoothstep(.08,.55,t)*(1.-smoothstep(1.225,1.79,t))
		var extra:=b.lead*reach
		palm.x-=extra*(.74-.04*smoothstep(.78,1.07,t))
		eye.x-=extra*.658
		feet.x-=b.lead*.665*smoothstep(.19,.48,t)*(1.-smoothstep(1.34,1.67,t))
		feet.y-=b.lead*.51*smoothstep(.218,.571,t)*(1.-smoothstep(1.22,1.66,t))
		floor_y-=b.lead*.027*sin(PI*smoothstep(.17,.48,t))
		if caught>0.:
			var catch_point:Vector2=view.actor.transform*(view.actor.neck+Vector2(21.,37.))
			palm=palm.lerp(catch_point-Vector2(X,0),caught)
			eye+=Vector2(-7.,-12.)*caught
	eye+=Vector2(1.42*sin(view.now*2.16),1.16*cos(view.now*2.25))
	if drawing==7:
		view.reader(X-25,592,254,smoothstep(2.31,2.38,t))
		return
	var drift:=Vector2(X+(feet.x+feet.y)*.5,floor_y)
	view.glow(drift,Vector2(feet.y-feet.x+96.,27.),Color(.01,.01,.01,.84))
	var heat:=1.+.11*weight+.15*smoothstep(0,.23,t)*(1.-smoothstep(1.28,1.85,t))
	paint(view,heat)
	if drawing!=8:phone(view,b)

func paint(view,heat:float):
	var rect:Rect2=POSES[drawing]
	var hint:Array=LANDMARKS[drawing]
	var diff:Vector2=eye-(rect.position+hint[0]*rect.size)
	var hand:Vector2=palm-(rect.position+hint[1]*rect.size)
	var pins:Vector2=hint[2]
	var d0:=feet.x-rect.position.x-pins.x*rect.size.x
	var d1:=feet.y-rect.position.x-pins.y*rect.size.x
	var pts:=PackedVector2Array()
	var tint:=PackedColorArray()
	var columns:=19
	var down:=drawing in [6,10]
	for j in 17:
		var v:=j/16.
		for k in columns:
			var u:=k/float(columns-1)
			var uv:=Vector2(u,v)
			var p:=rect.position+rect.size*uv
			var lower:=smoothstep(.48,.95,v)
			var shoe:=Vector2(lerpf(d0,d1,smoothstep(pins.x,pins.y,u)),floor_y-rect.end.y)
			var face:float=1.-smoothstep(.16,.55,uv.distance_to(hint[0]))
			var grab:float=1.-smoothstep(.11,.43,uv.distance_to(hint[1]))
			if down:grab*=1.-smoothstep(.20,.38,u)
			else:grab*=1.-smoothstep(.6,.83,v)
			var body:=Vector2((d0+d1)*.19+diff.x*.56,diff.y*.36)
			var correction:=body.lerp(diff,face).lerp(shoe,lower)
			correction=correction.lerp(hand,grab)
			pts.append(Vector2(X,0.)+p+correction)
			var shade:=heat*(1.-.21*u)
			tint.append(Color(shade,.93*shade,.87*shade))
	view.strip(view.people[drawing],pts,tint,columns)

func phone(view,b:Run.Beat):
	var t:float=b.t
	if view.run.cause=="bench":t=minf(1.15,t+view.run.aftershock())
	var falling:=clampf((t-.052)/.811,0.,1.)
	var rest:=Vector2(-207.-b.lead*.70,598.)
	var fly:=Vector2(-108.,463.).lerp(rest,falling)
	fly.y-=55.*4.*falling*(1.-falling)+9.*sin(PI*smoothstep(.873,1.04,t))
	var pickup:=smoothstep(1.132,1.252,t) if view.run.cause!="bench" else .0
	var p:=palm+Vector2(5.,-1.+6.*smoothstep(.57,.98,t))
	if t<.07:p=p.lerp(fly,smoothstep(.0,.05,t))
	else:p=fly.lerp(p,pickup)
	var pos:=Vector2(X,0.)+p
	var turn:=-.23-3.1*falling+2.91*pickup
	var tilt:=.76-.41*falling+.45*pickup
	var lit:float=view.window(t,.79,.9,1.37,1.74)
	view.ellipse(Vector2(pos.x,607),Vector2(24,3),Color(.03,.04,.05,.8*falling*(1.-pickup)))
	view.glow(Vector2(pos.x,604),Vector2(109,23),Color(.66,.91,.98,.52*lit))
	view.glow(pos,Vector2(73,45),Color(.35,.79,.95,.56*lit))
	view.draw_set_transform(pos,turn,Vector2(1,tilt))
	view.draw_rect(Rect2(-17,-11,34,22),Color("807e73"))
	view.draw_rect(Rect2(-16,-10,32,20),Color("100e13"))
	view.draw_rect(Rect2(-13,-8,26,15),Color(.63,.83,.91,lit))
	view.draw_line(Vector2(-11,0),Vector2(-2,0),Color(.15,.37,.47,lit),1.55)
	view.draw_circle(Vector2(14,0),1,Color("887665"))
	view.draw_set_transform(Vector2.ZERO)
