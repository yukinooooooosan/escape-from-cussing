extends Node2D
const Reel=preload("res://scripts/projection.gd")
var booth:=SubViewport.new()
var reel:=Reel.new()
var screen:=Sprite2D.new()
var lens:=ShaderMaterial.new()

func _ready():
	booth.size=Vector2i(Reel.SIZE)
	booth.disable_3d=true
	booth.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(booth)
	booth.add_child(reel)
	add_child(screen)
	screen.texture=booth.get_texture()
	screen.position=Vector2(15516,219)
	lens.shader=preload("res://scripts/projector.gdshader")
	screen.material=lens

func show_film(run,stage):
	reel.roll(run,stage,booth)
	lens.set_shader_parameter("dye",float(reel.scene in ["lovers","eyes"]))
	var jam:float=run.aftershock() if run.cause=="row" else .0
	# Interrupt the projection for a fraction of a second at the turn.
	var stare:float=run.audience_stare()
	lens.set_shader_parameter("dim",stare*(1-.66*smoothstep(.79,1.86,run.left_seat)))
	lens.set_shader_parameter("blank",float(run.memory.has_key and run.left_seat>=0.))
	lens.set_shader_parameter("jam",smoothstep(.08,.57,jam))
	lens.set_shader_parameter("tick",run.clock)
	lens.set_shader_parameter("shutter",reel.shutter)
	lens.set_shader_parameter("heat",smoothstep(14.7,17.72,run.projection_time()))
