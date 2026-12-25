extends "res://scripts/mesh_art.gd"
## There is only one bag. Transfer it from her shoulder to the other
## wrist in world space, then let the walk carry the empty shoulder away.
const Actor=preload("res://scripts/actor.gd")
const Run=preload("res://scripts/journey.gd")
const T=Run.T
const Drops=preload("res://scripts/wardrobe_flight.gd")
var twin:=Actor.new()
var elapsed:=-1.
var transfer:Drops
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
	var open:=r.motion.sight
	var near:=1-smoothstep(167,345,r.x-other.x)
	pose(r,stage.actor,stage.rooms.drops)
	var step_light:float=stage.window(other.x,30312,30451,30524,30607)*(1-open)
	var caught:=smoothstep(.0,.27,elapsed)
	var c:=Color("7c7a91").lerp(Color("e6dbe3"),open*.57+caught*.4)
	var appear:float=stage.window(r.x,29910,30185,31150,31420)
	modulate=Color(1,1,1,appear*(1-smoothstep(1.16,2.69,elapsed)))
	c=c.lerp(Color("ffe2c3")*1.43,step_light)
	twin.modulate=Color(c,clampf(.46+.46*open+.1*near+.53*step_light,0,1))
	queue_redraw()

func pose(r:Run,actor:Actor,drops:Drops):
	var other:=r.echo
	elapsed=other.taken
	var turn:=smoothstep(.13,.78,elapsed)
	var rise:=smoothstep(0,.39,elapsed)
	var near:=1-smoothstep(167,345,r.x-other.x)
	transfer=drops
	base=Vector2(other.x,T.FLOOR-4)
	handle=actor.position+actor.strap()[2]*T.SIZE
	if elapsed>=0 and transfer.bag_time>=0.:
		handle=transfer.crest().lerp(base+Vector2(73,-206),turn)
		handle+=Vector2(-26.,-23.)*sin(PI*rise)
	var m:=twin.motion
	m.clock=r.clock-.21
	m.look=.52*turn+.05*(1.+sin(r.clock*.9))*(1.-other.reach)
	m.eyes=lerpf(m.look,.68,smoothstep(.03,.36,elapsed))
	m.shoulder=.53*turn
	m.waist=.34*turn
	m.walk=other.walk
	m.skirt=-24*other.lag+6*sin(2*T.phase(other.x)*PI)*m.walk
	m.breath=sin(m.clock*2.55)
	m.hair=sin(m.clock*2.21)*2
	twin.position=base
	twin.ground_x=other.x
	twin.look_down=.178*near*(1-turn)
	twin.fetch=clampf(other.reach/.98,.0,1.)
	twin.reach=other.reach
	twin.bending=.25*other.reach*(1-rise)
	twin.handle_target=(handle-base)/T.SIZE
	twin.pose()

func _draw():
	if elapsed>=0. and transfer.bag_time>=0.:
		transfer.transfer(self,twin.parts.bag,handle,elapsed)
