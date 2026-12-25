extends "res://scripts/mesh_art.gd"
## Articulated distant walker, drawn as a darker layer than the protagonist.
const T=preload("res://scripts/terrain.gd")
const Gait=preload("res://scripts/gait.gd")
var path:Gait
var face := preload("res://art/people/shade_face.png")
var mask := preload("res://art/people/shade_mask.png")
var shirt := preload("res://art/people/shade_shirt.png")
var arm := preload("res://art/people/shade_arm.png")
var pants := preload("res://art/people/shade_leg.png")
var boot := preload("res://art/people/shade_boot.png")
var phase := 0.0
var recoil := 0.0
var stare := 0.0
var stride := 1.0
var time := 0.0
var reaching := 0.0
var mask_feet:=0.0
var handle:=Vector2.ZERO
var grasp:=0.0
var grip_in_front:=false

# The man on the bridge shares the hero's foot anchors. His longer
# limbs, weight shift and the upper-body recoil keep his own proportions.
func follow(x:float,back:float):
	if not path:path=Gait.new()
	path.place(x,1.0,0,0,0,0,0)
	position=Vector2(x,T.FLOOR+path.floor_world)
	phase=path.cycle
	stride=1-.58*back

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _draw() -> void:
	var breath := sin(time*2.81)
	var lean := 0.26 + 0.027*breath - 0.46*recoil + 0.25*reaching
	var pelvis := Vector2(-24-17*recoil,-237+5.0*sin(2*phase)*stride+7.0*recoil)
	if path:
		pelvis.y=(path.hip.y+260)*T.SIZE-237+9*recoil
		pelvis.x+=path.hip.x*T.SIZE
	var collar := pelvis+Vector2(0,-126).rotated(lean)
	var neck := collar+Vector2(16,-8)
	var yawn := 0.07*cos(phase)*stride+0.03*breath
	if not path:ellipse(Vector2(-13,1),Vector2(99,5),Color("08050999"))
	for j in [1,0]:
		var off: float = phase+PI*j
		var shift := cos(off)*stride
		var step := maxf(0.0,sin(off))*stride
		var ankle := Vector2(-23-63*shift + (1-stride)*(39-90*j),-18-23*step)
		# At the threshold he slows, bringing both heavy cuffs together.
		ankle=ankle.lerp(Vector2(-23+(j-.5)*48,-19),mask_feet)
		var knee := (ankle+pelvis)*0.5+Vector2(11+step*30,0)
		var pitch:=step*.40
		var width:=59.
		if path:
			var leg:Gait.Leg=path.legs[j]
			pitch=leg.foot_angle
			ankle=leg.ankle*T.SIZE
			width=51.5 if T.stair(position.x+ankle.x) else 57.0
			knee=leg.knee*T.SIZE+Vector2(-9,-20)+Vector2(-6,4)*recoil
			var shadow:Vector2=leg.contact*T.SIZE
			shadow.x+=(31-leg.pivot.x)*T.SIZE
			if leg.planted:ellipse(shadow,Vector2(width*.54,3.4),Color("08050999"))
		var pts := PackedVector2Array()
		var color := Color("898693") if j==1 else Color.WHITE
		for k in 13:
			var t := k/12.0
			var pos := (pelvis-Vector2(0,17)).lerp(knee,t*2) if t<=0.5 else knee.lerp(ankle,(t-0.5)*2)
			var side := Vector2(29+12*mask_feet,0).rotated(lerpf((knee-pelvis).angle(),(ankle-knee).angle(),t)-PI*0.5)
			pos.x += -10+20*t
			pts.append(pos-side)
			pts.append(pos+side)
		sprite(boot,ankle,Vector2(width,24),Vector2(.24,.267 if path else .31),pitch,color)
		strip(pants,pts,PackedColorArray([color]))
	var swing := 0.30*cos(phase+0.3)*stride
	sprite(arm,collar+Vector2(14,17),Vector2(51,183),Vector2(0.69,0.13),swing-recoil*0.4-reaching+.71*grasp,Color("878387"))
	sprite(shirt,pelvis,Vector2(81,154),Vector2(.5,.919),lean)
	var shoulder:=collar+Vector2(-17,24)
	var angle:=-swing-.08+yawn-recoil*1.02-reaching*1.36
	if not grip_in_front:
		if grasp>.0001:reach_for(shoulder,angle+grasp*.81,self)
		else:sprite(arm,shoulder,Vector2(56,195),Vector2(.72,.105),angle)
	if stare<.52:
		var avert:=recoil*(1.0-stare)
		sprite(face,neck+Vector2(-4,6)*avert,Vector2(86,100),Vector2(.31,.77),yawn+avert*.36)
	else:
		sprite(mask,neck+Vector2(-4,4),Vector2(73,111),Vector2(.49,.79),yawn-0.24*recoil)

# Draw the one hooked arm above the player, in the same frame. Its
# shoulder is calculated from the same stride even on a skipped redraw.
func hooked_arm(layer):
	var lean:=.26+.027*sin(time*2.81)+.25*reaching
	var root:=Vector2(-24+path.hip.x*T.SIZE,-237+(path.hip.y+260)*T.SIZE)
	var shoulder:=root+Vector2(0,-126).rotated(lean)+Vector2(-17,24)
	var angle:=-.30*cos(phase+.3)*stride-.08+.07*cos(phase)*stride+.03*sin(time*2.81)-1.36*reaching
	layer.draw_set_transform(position)
	reach_for(shoulder,angle,layer)
	layer.draw_set_transform(Vector2.ZERO)

func reach_for(shoulder:Vector2,angle:float,layer):
	# The hanging arm in the painting already has a bent elbow.
	# Unbend it along its centreline, then solve for the new elbow
	# with fingers on the handle, retaining the original sleeve.
	const LINE:=[.67,.67,.66,.60,.54,.43,.39,.31,.22,.21,.25,.28,.32,.38,.45,.52,.58,.61,.69,.73,.76,.78,.76]
	var wrist:=handle-Vector2(18,6)
	var d:=wrist-shoulder
	var distance:=maxf(d.length(),1)
	var upper:=75.0
	var fore:=79.0
	var hinge:=acos(clampf((upper*upper+distance*distance-fore*fore)/(2*upper*distance),-1,1))
	var elbow:=shoulder+Vector2.from_angle(d.angle()+hinge)*upper
	var points:=PackedVector2Array()
	for j in 23:
		var v:=j/22.0
		var a:=shoulder.lerp(elbow,(v-.105)/.303)
		var b:=elbow.lerp(wrist,(v-.408)/.359)
		var c:=wrist.lerp(handle+Vector2(5,13),(v-.767)/.233)
		var axis:=(elbow-shoulder).normalized().lerp((wrist-elbow).normalized(),smoothstep(.32,.51,v))
		axis=axis.lerp(Vector2(.9,.43),smoothstep(.7,.88,v))
		var pivot:=a.lerp(b,smoothstep(.32,.51,v)).lerp(c,smoothstep(.7,.86,v))
		for i in 2:
			var rest:=shoulder+Vector2((i-.72)*56,(v-.105)*195).rotated(angle)
			var bent:Vector2=pivot+axis.normalized().orthogonal()*(i-LINE[j])*56
			points.append(rest.lerp(bent,grasp))
	layer.strip(arm,points,PackedColorArray([modulate if grip_in_front else Color.WHITE]))
