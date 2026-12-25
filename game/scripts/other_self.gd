extends "res://scripts/mesh_art.gd"
## There is only one bag. Transfer it from her shoulder to the other
## wrist in world space, then let the walk carry the empty shoulder away.
const Actor=preload("res://scripts/actor.gd")
const Run=preload("res://scripts/journey.gd")
const T=Run.T
var twin:=Actor.new()
var elapsed:=-1.
var handle:=Vector2.ZERO
var base:=Vector2.ZERO

func _ready():
	twin.show_behind_parent=true
	twin.hands_free=1
	twin.bag=false
	add_child(twin)

func follow(r:Run,stage):
	var other:=r.echo
	visible=r.x<Run.DARK and other.present()
	if not visible:return
	elapsed=other.taken
	var open:=r.motion.sight
	var turn:=smoothstep(.13,.78,elapsed)
	var rise:=smoothstep(0,.39,elapsed)
	var near:=1-smoothstep(167,345,r.x-other.x)
	var shared:Vector2=stage.actor.position+stage.actor.shoulder*T.SIZE+Vector2(-2,-7)
	base=Vector2(other.x,T.FLOOR-4)
	handle=shared
	if elapsed>=0:
		var pivot:=base+Vector2(Run.Footfalls.GRAB-61,-304)
		handle=pivot.lerp(base+Vector2(73,-206),turn)
		handle.y-=21*sin(PI*rise)
		handle.x-=20*sin(PI*rise)
	var m:=twin.motion
	m.clock=r.clock-.21
	m.look=.52*turn+.1*sin(r.clock*.9)*(1-other.reach)
	m.shoulder=.53*turn
	m.waist=.34*turn
	m.walk=other.walk
	m.skirt=-24*other.lag+6*sin(2*T.phase(other.x)*PI)*m.walk
	m.breath=sin(m.clock*2.55)
	m.hair=sin(m.clock*2.21)*2
	twin.position=base
	twin.ground_x=other.x
	twin.look_down=.178*near*(1-turn)
	twin.fetch=other.reach
	twin.reach=other.reach
	twin.bending=.25*other.reach*(1-rise)
	twin.handle_target=(handle-base)/T.SIZE+Vector2(0,4)
	twin.pose()
	var step_light:float=stage.window(other.x,30312,30451,30524,30607)*(1-open)
	var caught:=smoothstep(.0,.27,elapsed)
	var c:=Color("7c7a91").lerp(Color("e6dbe3"),open*.57+caught*.4)
	var appear:float=stage.window(r.x,29910,30185,31150,31420)
	modulate=Color(1,1,1,appear*(1-smoothstep(1.16,2.69,elapsed)))
	c=c.lerp(Color("ffe2c3")*1.43,step_light)
	twin.modulate=Color(c,clampf(.46+.46*open+.1*near+.53*step_light,0,1))
	queue_redraw()

func _draw():
	if elapsed<0:return
	var u:=smoothstep(.0,.69,elapsed)
	var swing:=.44*sin(8.34*elapsed)*exp(-1.33*elapsed)
	var p:=handle+Vector2(16-20*u,104-16*u).rotated(-swing)
	var strap:=PackedVector2Array()
	for i in 23:
		var f:=i/22.
		strap.append(handle.lerp(p,1-sin(PI*f))+Vector2(-18*cos(PI*f),-8))
	for pair in [[Color("271715"),3.25],[Color("bd926e"),1.17]]:
		draw_polyline(strap,pair[0],pair[1],true)
	sprite(twin.parts.bag,p,Vector2(36+13*u,35),Vector2(.5,.5),.13-swing,Color("f7d4a9"))
