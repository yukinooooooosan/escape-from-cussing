extends "res://scripts/mesh_art.gd"
## A silent 15-frame-per-second picture inside the stage. The projector
## reconstructs the player's two earlier gestures from joint samples.
const Companion=preload("res://scripts/companion.gd")
const Actor=preload("res://scripts/actor.gd")
const Memory=preload("res://scripts/encounters/memory.gd")
const Run=preload("res://scripts/journey.gd")
const SIZE:=Vector2(644,280)
const RECT:=Rect2(Vector2.ZERO,SIZE)
const FEATURE=preload("res://art/late/film.png")
const CUTS:=[0.0,1.93,3.72,5.31,8.05,9.22,11.57]
var player:=Actor.new()
var props:Dictionary
var people:Dictionary
var take:Memory.Take
var wall:Texture2D
var run:Run
var scene:=""
var time:=0.0
var local:=0.0
var shutter:=0.0
var shift:=0.0
var previous:=-1
var leaving:=false

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(player)

func answered()->bool:
	return run.thoughts.last_answer if run.thoughts.again else run.memory.answered

func roll(state:Run,stage,projector:SubViewport):
	run=state
	props=stage.props
	people=stage.people
	var held:=run.projection_time()
	var ticking:=run.clock if held<0 else held+maxf(0,run.left_seat)
	var frame:=floori(ticking*15)
	leaving=run.left_seat>=0
	var stamp:=frame*4+int(leaving)+int(held<0)*2
	if previous==stamp:return
	previous=stamp
	projector.render_target_update_mode=SubViewport.UPDATE_ONCE
	time=frame/15.0
	var cut:=0
	for i in CUTS.size():
		if time>=CUTS[i]:cut=i
	local=time-CUTS[cut]
	var next:String=["lovers","pub","eyes","street","taxi","park","future"][cut]
	if held<0:
		local=fposmod(time,5.2)
		next="lovers" if local<3.66 else "eyes"
		if next=="eyes":local-=3.66
	elif leaving and run.left_seat>.23 and held<11.57:
		next="future"
		local=4.28+run.left_seat
	if next!=scene:
		wall=null
		take=null
		scene=next
		if scene in ["pub","street"]:
			take=run.memory.goodbye if scene=="pub" else (run.thoughts.last_take if run.thoughts.again and run.thoughts.last_take!=null else run.memory.street)
			if take.poses.is_empty():
				take=null # A rehearsal begun in the cinema.
			else:
				var source:="sumire" if scene=="pub" else "alley"
				# A sparse render can skip the whole street between frames.
				if not stage.film_walls.has(source):
					stage.film_walls[source]=stage.Plates.picture(source)
				wall=stage.film_walls[source]
	shutter=exp(-pow((local-.043)/.055,2)) if cut>0 else 0.0
	player.visible=take!=null
	if player.visible:
		var p:=take.sample(local)
		for i in Memory.CHANNELS.size():player.motion.set(Memory.CHANNELS[i],p[2+i])
		player.ground_x=p[0]
		player.wave=p[1]
		player.nod=exp(-pow((p[1]-.52)/.17,2))
		var greeting:=local-(take.pivot-take.start())/15.
		player.flinch=0
		player.acting.bashful=0.
		if scene=="street" and answered():
			player.acting.bashful=player.Acting.envelope(greeting,.32,.63,.76,1.23)
			player.nod=.51*exp(-pow((greeting-.49)/.155,2))
			player.flinch=.52*exp(-pow((greeting-.22)/.178,2))
		player.pose()
		# A camera in the doorway, then a longer lens from across the road.
		shift=clampf((player.ground_x-2880)*.23,-18,134) if scene=="street" else 0.0
		var subject:=427.0 if scene=="pub" else 257+(player.ground_x-Run.CALL)*.57-shift
		player.scale=Vector2.ONE*(.59 if scene=="pub" else .50)
		player.position=Vector2(subject,346 if scene=="pub" else 291)
		player.modulate=Color("e6e6e6")
	queue_redraw()

func _draw():
	if run==null:return
	match scene:
		"lovers","eyes":
			# The camera pushes closer until the actress looks into the stalls.
			var eyes:=scene=="eyes"
			var push:=smoothstep(.02,1.66 if eyes else 3.62,local)
			var center:=Vector2(419,665 if eyes else 201+27*push)
			var size:=SIZE*(1.12-.12*push if eyes else 1.27-.23*push)
			draw_texture_rect_region(FEATURE,RECT,Rect2(center-size*.5,size))
		"taxi":
			if answered():still(props.filmtaxi,.92,.76,.4)
			else:
				still(props.filmpark,.71,.64,.0)
				# The reverse angle she never saw on the street.
				sprite(people.hawk1,Vector2(302,11-30*local),Vector2(784,1780),Vector2(.5,0.),.03,Color("c1aaa1"))
		"pub","street":
			if take!=null:replay()
			else:still(props.filmnight if scene=="pub" else props.filmtaxi,.97,.83,.34)
		"park":
			still(props.filmpark,.96,.8,.35)
			# The camera continues after the last step. Someone else
			# crosses the pool of light just behind the character.
			var a:=smoothstep(.18,1.97,local)
			var p:=Vector2(-45+318*a,321)
			var lean:=.74-.58*a
			sprite(people.hawk2,p,Vector2(86,202+18*a),Vector2(.5,1),lean,Color(.019,.014,.038,.64))
			var arm:=Vector2(29,-119).rotated(lean)
			sprite(people.hand0,p+arm,Vector2(35+88*a,45),Vector2(.12,.59),-.06-.32*a,Color(.02,.01,.04,.66*a))
		"future":future()

func still(img:Texture2D,wide:float,narrow:float,pan:float):
	var crop:=lerpf(wide,narrow,smoothstep(0,3.6,local))
	var size:=img.get_size()
	var aim:=size*(1-crop)*Vector2(pan,.43)
	draw_texture_rect_region(img,RECT,Rect2(aim,size*crop))

func replay():
	var pub:=scene=="pub"
	if pub:
		draw_texture_rect_region(wall,RECT,Rect2(15,134,854,397),Color("c5c5c5"))
		Companion.draw(self,people,player.parts,Vector2(111,310),253.,
			player.motion.clock,local+.47,player.wave-.21,1.,true)
	else:
		draw_texture_rect_region(wall,RECT,Rect2(248+shift,140,851,370),Color("c6c6c6"))
		var seen:=answered() and local>=take.pivot/15.0-take.start()/15.0
		var man:Texture2D=people.hawk1 if seen else people.hawk0
		sprite(man,Vector2(113-shift,277),Vector2(97,237),Vector2(.43,1),-.09 if seen else -.015,Color("d2c9c7"))
	# Someone in the room is filming from just behind a door frame.
	var edge:=31+12*sin(local*1.44)
	draw_rect(Rect2(0,0,edge,280),Color("101013"))
	draw_rect(Rect2(644-edge*.48,0,edge*.48,280),Color("171619"))

func future():
	# Stay on the same seat. On the screen her empty hand rises while
	# the real hands are still resting on the bag.
	var size:=props.filmrow.get_size() as Vector2
	var close:=smoothstep(.43,5.9,local)
	var z:=lerpf(.94,1.52,close)
	var p:=Vector2(324,111+6*close)
	var source:=Vector2(373,147)
	draw_texture_rect(props.filmrow,Rect2(p-source*z,size*z),false)
	var turn:=smoothstep(.39,1.64,local)*(1-smoothstep(3.15,4.15,local))
	if leaving:
		turn=lerpf(turn,1.0,smoothstep(.31,1.22,run.left_seat))
	var face:Texture2D=player.parts[Actor.HEAD[3+roundi(turn*3)]]
	if turn<.1 and local>3.2:face=player.parts.smile
	var lift:=smoothstep(1.23,2.67,local)
	var pace:=local-2.36
	var wave:=sin(pace*10.2)*smoothstep(.0,.44,pace)
	var shoulder:=p+Vector2(31,56)*z
	var elbow:=shoulder+Vector2(4+40*lift,74-29*lift)*z
	var wrist:=elbow+Vector2(-64+64*lift+10*wave,1-83*lift)*z
	var cloth:=player.parts.office_cuff as Texture2D
	for segment in [[shoulder,elbow],[elbow,wrist]]:
		var d:Vector2=segment[1]-segment[0]
		sprite(cloth,segment[0],Vector2(31*z,d.length()+14*z),Vector2(.5,.086),d.angle()-PI*.5,Color("85838b"))
	if lift>.38:
		sprite(player.parts.wave,wrist,Vector2(34,57)*z,Vector2(.34,.94),-.18+.63*(1-lift)+.24*wave,Color("ddd7d1"))
	else:
		sprite(player.parts.lap,wrist,Vector2(40,26)*z,Vector2(.62,.31),.02,Color("c9bbb9"))
	sprite(face,p+Vector2(3*turn,1.3*sin(time*3)),Vector2(64+3*turn,72)*z,Vector2(.50,.52),-.045+.028*wave,Color("e0d8d7"))
