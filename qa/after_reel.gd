extends SceneTree
## Godot movie writer test reel. Run with --write-movie and a fixed rate.
## Seek between incidents by playing their earlier inputs without drawing.
const Game=preload("res://scripts/main.gd")
const Run=preload("res://scripts/journey.gd")
const Inputs=preload("controls.gd")
const Cases=preload("after_shots.gd")
const DT:=1./60.
var game:=Game.new()
var r:=game.run
var ready:=false
var order:=Cases.CASES.keys()
var index:=-1
var id:=""
var ticks:=0
var fade:=ColorRect.new()
var end:=-1

func _initialize():
	call_deferred("begin")

func begin():
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.set_process_input(false)
	fade.size=Vector2(1280,720)
	root.add_child(fade)
	if OS.get_cmdline_user_args().size()>0:order=OS.get_cmdline_user_args()
	ready=true
	next_scene()

func press()->bool:
	if id=="short":return r.mode==Run.Mode.WALK and r.action==Run.Action.CHASE and r.age>=11.56
	return Inputs.hold(r,8.8,.35,id)

func reset():
	r.begin(Cases.CASES[id])
	r.loss.seen.clear()

func next_scene():
	index+=1
	game.sound.flush()
	if index>=order.size():
		ready=false
		game.sound.shutdown()
		quit()
		return
	id=order[index]
	print("reel ",id," ",ticks/60.)
	reset()
	var n:=0
	while r.mode==Run.Mode.WALK and n<3200:
		r.tick(DT,press())
		n+=1
	if not r.showing_loss():quit(1);return
	reset()
	for k in maxi(0,n-(152 if id=="wake" else 84)):r.tick(DT,press())
	end=-1
	game.render_state()

func _physics_process(_dt):
	if not ready:return false
	ticks+=1
	r.tick(DT,press())
	game.sound.tick(r,DT)
	if end<0 and ((r.mode==Run.Mode.LOST and r.mode_time>1.12) or (r.mode==Run.Mode.DREAM and r.mode_time>3.65)):
		end=ticks
	fade.color=Color(0.,0.,0.,smoothstep(0.,19.,ticks-end) if end>=0 else 0.)
	if end>=0 and ticks-end>=20:next_scene()
	return false

func _process(_dt):
	if ready:game.render_state()
	return false
