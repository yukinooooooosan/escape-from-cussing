extends "res://scripts/mesh_art.gd"
## Fixed camera shots after an incident. All positions use the game's
## 1280 x 720 stage coordinates. Only the bridge stays in the live viewport.
const Plates=preload("res://scripts/plates.gd")
const Seq=preload("sequence.gd")
const Text=preload("res://scripts/dialogue.gd")
const FONT=preload("res://ui/mincho.otf")
const FULL=Rect2(0,0,1280,720)
const GLOW=preload("res://art/props/glow.png")
const TOSS=preload("cloth_frames.gd")
const Theater=preload("theater.gd")
const Rooms=preload("rooms.gd")
var tracking:=preload("yellow_cab.gd").new()
var ink:=Sprite2D.new()
var title_face:=FontVariation.new()
var brush:=ShaderMaterial.new()
var sill:=Sprite2D.new()
var extinction:=ShaderMaterial.new()
var hand_frame:Texture2D
var last:=-1
var seq:Seq
var stage
var t:=0.
var down:=false
var waiting:=false
var replaying:=false
var key:=""
var art:={}
var tracks:=[[],[]]

func _ready():
	texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for row in TOSS.FRAMES:tracks[row[0]].append(row)
	extinction.shader=preload("recede.gdshader")
	sill.material=extinction
	sill.centered=false
	add_child(tracking)
	tracking.show_behind_parent=true
	add_child(sill)
	brush.shader=preload("lip.gdshader")
	title_face.base_font=FONT
	ink.material=brush
	ink.scale=Vector2.ONE*(502./1774.)
	ink.texture=Plates.picture("lip","after",true)
	add_child(ink)
	hide()

func covers_world(run)->bool:
	var scene:Seq=run.loss
	if scene.kind=="cab":return scene.time>=Seq.CAB_CUT
	return scene.kind=="hands" or (scene.kind not in ["","gaze"] and scene.time>=1.)

func prepare():
	art.clear()
	hand_frame=null
	last=-1
	sill.texture=null
	# Keep the hotel glass clear and leave the road below the taxi title.
	# The last two characters are alone in the middle of the blackout.
	title_face.spacing_glyph=22 if seq.kind=="hands" else 4
	match seq.kind:
		"room":ink.position=Vector2(1016.,375.)
		"cab":ink.position=Vector2(292.,164.)
		"hands":ink.position=Vector2(640.,280.)
		_:ink.position=Vector2(264.,375.)
	match seq.kind:
		"bench":
			for part in ["park","sheet0","sheet1"]:art[part]=Plates.picture(part,"after")
		"late","early","room":
			art.items=Plates.picture("items","after",true)
			if seq.kind=="room":art.silhouettes=Plates.picture("silhouettes","after",true)
		"glass":art.twin=Plates.picture("twin","after",true)
		"row":art.crowd=Plates.picture("crowd","after",true)

func refresh(run,world,pressed:bool):
	seq=run.loss
	stage=world
	visible=seq.kind!=""
	if (visible and key!=seq.shot_key) or (not visible and key!=""):
		key=seq.shot_key if visible else ""
		prepare()
	tracking.track(seq,world.parked)
	if not visible:return
	down=pressed
	waiting=run.mode==run.Mode.LOST
	t=seq.time
	sill.visible=false
	if seq.kind=="hands":cutin()
	ink.visible=not seq.wake and t>seq.ink
	brush.set_shader_parameter("beat",t-seq.ink)
	queue_redraw()

func cutin():
	var f:=floori(t*30.+.00001)
	# Decode just the current 720p cel, including at low frame rates.
	var index:=0 if f<27 else 1 if f<53 else 2 if f<74 else mini(20,f-71)
	if f>=106:index=21
	if index!=last:
		last=index
		hand_frame=null
		if index<21 or t<7.77:
			hand_frame=Plates.picture(("short" if seq.short_hair else "bob")+"%02d"%index,"after")
	if f>=106 and t<7.77:
		sill.visible=true
		sill.texture=hand_frame
		extinction.set_shader_parameter("time",t)
	elif t>=7.77:
		sill.texture=null
		hand_frame=null

func _draw():
	if not visible:return
	if seq.kind=="hands":
		draw_rect(FULL,Color.BLACK)
		if last<21 and hand_frame:
			var push:=.016*smoothstep(.0,2.4,t)
			draw_texture_rect(hand_frame,FULL.grow_individual(710*push,270*push,570*push,450*push),false)
	elif t>=1.:
		match seq.kind:
			"bench":cherry()
			"late","early":Rooms.stall(self,seq.kind=="early")
			"room":Rooms.hotel(self)
			"glass":Rooms.salon(self)
			"row":Theater.house(self)
	if seq.fade()>0.:draw_rect(FULL,Color(0,0,0,seq.fade()))
	if seq.wake:return
	if not replaying and seq.can_skip():
		legend("スキップ  〉",Vector2(1052,665),28,.98 if down else .72)
	if t>seq.ink:
		if seq.kind not in ["cab","hands"]:
			var shade:=smoothstep(seq.ink,seq.ink+.8,t)
			glow(ink.position+Vector2(0,86),Vector2(1024,816),Color(0,0,0,.63*shade))
		subtitle(t-seq.ink)
	if not waiting or replaying:return
	var opacity:=smoothstep(seq.finish-.04,seq.finish+.32,t)
	var start:=ink.position.x-172.
	var x:=start+(6. if down else 0.)
	var arrow:=PackedVector2Array([Vector2(66+x,612),Vector2(66+x,635),Vector2(87+x,623)])
	draw_colored_polygon(arrow,Color(1.,.03,.36,opacity))
	for i in 4:legend("リトライ"[i],Vector2(start+104+42*i,637),36,opacity)
	if seq.repeated and t>seq.finish+3.:
		var a:=smoothstep(seq.finish+3.,seq.finish+3.6,t)
		var words:String=Text.HINTS[seq.kind][1]
		var left:=1220.-FONT.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
		legend(words,Vector2(58. if seq.kind=="room" else left,676),25,a*.89)

# Reveal the name with the underline. The same clock also reaches full
# opacity immediately on a skip, without adding any time to retry.
func subtitle(beat:float):
	var a:=smoothstep(.91,1.43,beat)
	if a<=0.:return
	var words:String=Text.HINTS[seq.kind][0]
	var last:=seq.kind=="hands"
	var size:=48 if last else 34
	var at:=ink.position+Vector2(-224.,196. if last else 165.)
	draw_string_outline(title_face,at,words,HORIZONTAL_ALIGNMENT_CENTER,448,size,5,Color(.035,.015,.025,.82*a))
	draw_string(title_face,at,words,HORIZONTAL_ALIGNMENT_CENTER,448,size,Color(1.,.93,.86,a))

func legend(words:String,at:Vector2,size:int,a:float):
	draw_string_outline(FONT,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,6,Color(0,0,0,.82*a))
	draw_string(FONT,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(1.,.94,.9,a))

func glow(p:Vector2,size:Vector2,tint:Color):
	draw_texture_rect(GLOW,Rect2(p-size*.5,size),false,tint)

func cherry():
	var u:=t-.94
	draw_texture(art.park,Vector2.ZERO)
	glow(Vector2(857,119),Vector2(488,392),Color(.78,.87,1.,.14+.04*sin(u*5.)))
	# The original cloth simulation includes the occlusion of the trunk.
	for idx in 2:
		var dt:=u-(1.01 if idx==0 else 2.78)
		var f:=floori(dt*30.+(.3 if idx==0 else .4)+.0001)-1
		if f<0:continue
		var track:Array=tracks[idx]
		var row:Array=track[mini(f,track.size()-1)]
		var crop:Rect2=row[3]
		draw_texture_rect_region(art["sheet%d"%row[2]],Rect2(row[4],crop.size),crop)
	for i in 87:
		var d:=fposmod(i*.8757,1.)
		var angle:=i*5.7
		var p:=Vector2(fposmod(i*533.+u*(16.+22*d)+65*sin(angle+u*.75),1440)-80,
			fposmod(i*313.+u*(40.+54.*d)+8*cos(angle+u*2.3),820)-50)
		var r:=(1.7+d*3.35)*Vector2.from_angle(angle+u*1.93)
		var w:=r.orthogonal()*(.14+.45*absf(sin(u*3.54+angle*4)))
		draw_colored_polygon(PackedVector2Array([p-r,p-r*.36+w,p+r*.5+w*.74,p+r,p+r*.5-w*.74,p-r*.36-w]),Color(1.,.715,.78,.12+.58*d))
	draw_rect(FULL,Color(0.,0.,0.,.4*exp(-pow((u-.57)/.047,2))+.08*exp(-pow((u-2.54)/.062,2))))
