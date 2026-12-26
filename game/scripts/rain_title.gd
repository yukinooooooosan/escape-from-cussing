extends Sprite2D
## One clock drives each lamp and its broken reflection.
var neon:=ShaderMaterial.new()

func _init():
	centered=false
	texture=preload("plates.gd").picture("front")
	neon.shader=preload("neon.gdshader")
	material=neon

func update_lights(t:float):
	var a:=fposmod(t,6.83)
	var b:=fposmod(t,9.17)
	var red:=.085*sin(t*3.1)-.48*exp(-pow((a-2.1)/.12,2))-.24*exp(-pow((a-2.39)/.065,2))
	var blue:=.105*sin(t*2.25)-.61*exp(-pow((b-4.67)/.18,2))
	neon.set_shader_parameter("pulse",Vector4(t,red,blue,.075*sin(t*2.4)+.032*cos(t*6.9)))

static func rain(v:Node2D,t:float):
	# Staggered lifetimes. A drop ends on the street, then becomes a ring.
	for i in 185:
		var z:=fmod(.618034*i+.37,1.)
		var speed:=lerpf(365.,935.,z)
		var distance:=365.+z*z*440.
		var life:=(distance+40.)/speed+.29
		var time:=t+i*.271
		var age:=fmod(time,life)
		var x:=fmod(i*357.47+floor(time/life)*173.4,1350.)-55.
		var y:=distance+40.-speed*age
		var p:=Vector2(x+y*.138,distance-y)
		if y>0.:
			var a:=.085+.18*z
			if p.x>895 and p.x<1045 and p.y<645:a*=.27
			v.draw_line(p,p+Vector2(-.138,1)*(6.+17.*z*z),Color(.81,.84,1,a),.75,true)
		elif x>820.-(distance-320.)*1.96 and x<873.+(distance-320.)*1.31 and (x<911 or x>1044 or distance>640):
			var f:=clampf(-y/(speed*.29),0.,1.)
			var r:=(3.+12.*z)*sqrt(f)
			v.draw_set_transform(p,0,Vector2(1,.23))
			v.draw_arc(Vector2.ZERO,r,.2,5.82,12,Color(.98,.83,1,.51*(1.-f)),2.4,true)
	v.draw_set_transform(Vector2.ZERO)
