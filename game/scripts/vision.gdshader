shader_type canvas_item;
render_mode unshaded, blend_mul;
uniform float sight = 0.0;
uniform float pivot = 0.38;
uniform vec2 eyes = vec2(0.38,0.44);
uniform float threat = 0.0;
uniform float cold = 0.0;
uniform float veil = 0.0;
uniform float dawn = 0.0;
uniform float tick = 0.0;

void fragment() {
	vec2 uv = UV;
	float delta = uv.x-pivot + .021*sin(uv.y*4.7+0.6);
	// There is a band of peripheral vision around the protagonist in both
	// directions. Neither a pupil dilation nor a lamp ever blanks the frame.
	float front = smoothstep(-.255,.082,delta);
	float back = 1.-smoothstep(-.055,.233,delta);
	float f = mix(front,back,sight);
	vec2 e=(uv-eyes)*vec2(7.0,1.95);
	f = max(f,0.95*exp(-dot(e,e)));
	vec3 tint=mix(vec3(.155,.247,.286),vec3(1.025,.996,.995),f);
	vec2 p = (uv-.5)*vec2(1.36,1.5);
	float border = smoothstep(.41,1.042,length(p));
	tint*=1.-.55*border;
	tint=mix(tint,vec3(.48,.145,.15),threat*border*.90);
	tint=mix(tint,vec3(1.),dawn*.83);
	tint*=mix(vec3(1.),vec3(.49,.67,.83),cold*(.35+.65*border));
	// A restrained, temporally stepped stipple.
	vec2 q=floor(uv*vec2(1280.,720.))+floor(tick*10.);
	float film=fract(52.982*fract(dot(q,vec2(.06711056,.00583715))))-.5;
	COLOR=vec4((tint+film*.028)*(1.-veil),1.);
}
