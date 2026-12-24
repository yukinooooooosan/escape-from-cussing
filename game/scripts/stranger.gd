extends "res://scripts/mesh_art.gd"
## Articulated distant walker, drawn as a darker layer than the protagonist.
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

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _draw() -> void:
	var breath := sin(time*2.81)
	var lean := 0.26 + 0.027*breath - 0.46*recoil + 0.25*reaching
	var pelvis := Vector2(-24-17*recoil,-237+5.0*sin(2*phase)*stride+7.0*recoil)
	var collar := pelvis+Vector2(0,-126).rotated(lean)
	var neck := collar+Vector2(16,-8)
	var yawn := 0.07*cos(phase)*stride+0.03*breath
	ellipse(Vector2(-13,1),Vector2(99,5),Color("08050999"))
	for j in [1,0]:
		var off: float = phase+PI*j
		var shift := cos(off)*stride
		var step := maxf(0.0,sin(off))*stride
		var ankle := Vector2(-23-63*shift + (1-stride)*(39-90*j),-18-23*step)
		# At the threshold he slows, bringing both heavy cuffs together.
		ankle=ankle.lerp(Vector2(-23+(j-.5)*48,-19),mask_feet)
		var knee := (ankle+pelvis)*0.5+Vector2(11+step*30,0)
		var pts := PackedVector2Array()
		var color := Color("898693") if j==1 else Color.WHITE
		for k in 13:
			var t := k/12.0
			var pos := (pelvis-Vector2(0,17)).lerp(knee,t*2) if t<=0.5 else knee.lerp(ankle,(t-0.5)*2)
			var side := Vector2(29+12*mask_feet,0).rotated(lerpf((knee-pelvis).angle(),(ankle-knee).angle(),t)-PI*0.5)
			pos.x += -10+20*t
			pts.append(pos-side)
			pts.append(pos+side)
		sprite(boot,ankle,Vector2(59,24),Vector2(0.24,0.31),step*0.40,color)
		strip(pants,pts,PackedColorArray([color]))
	var swing := 0.30*cos(phase+0.3)*stride
	sprite(arm,collar+Vector2(14,17),Vector2(51,183),Vector2(0.69,0.13),swing-recoil*0.4-reaching,Color("878387"))
	sprite(shirt,pelvis,Vector2(81,154),Vector2(.5,.919),lean)
	sprite(arm,collar+Vector2(-17,24),Vector2(56,195),Vector2(.72,.105),-swing-.08+yawn-recoil*1.02-reaching*1.36)
	if stare<.52:
		sprite(face,neck,Vector2(86,100),Vector2(.31,.77),yawn+recoil*0.24)
	else:
		sprite(mask,neck+Vector2(-4,4),Vector2(73,111),Vector2(.49,.79),yawn-0.24*recoil)
