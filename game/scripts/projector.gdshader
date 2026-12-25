shader_type canvas_item;
render_mode unshaded;
uniform float tick;
uniform float dye;
uniform float shutter;
uniform float heat;
uniform float jam;
uniform float dim;
uniform float blank;
void fragment(){
	vec2 p=UV;
	float b=floor(tick*15.);
	vec2 jitter=vec2(sin(64.27*b),cos(14.39*b))*vec2(.0011,.003);
	vec3 src=texture(TEXTURE,clamp(p+jitter,.001,.999)).rgb;
	float value=dot(src,vec3(.27,.62,.11));
	float grain=fract(52.982*fract(dot(floor(p*vec2(644.,280.))+b,vec2(.06711056,.00583715))))-.5;
	float vignette=1.-.56*dot(p-.5,p-.5);
	float level=(.028+1.14*value+.055*grain)*vignette;
	vec3 pink=(src*vec3(1.11,.94,.95)+.06*grain+.015)*vignette;
	vec3 image=mix(level*vec3(.91,.968,1.01),pink,dye*.84)*(.985+.027*sin(b*12.4)-.4*shutter);
	// Dark edges of a frame buckling in the gate, not a full-screen flash.
	float burn=smoothstep(.50-.41*heat,.67-.41*heat,length((p-.5)*vec2(.81,1.0))+.014*grain);
	image=mix(image,image*vec3(1.6,.52,.2)+vec3(.21,.025,0.),burn*heat);
	float slit=1.0-smoothstep(.48-.508*jam,.54-.508*jam,abs(p.y-.5));
	image=mix(vec3(.018,.012,.027),image,slit*(1.-smoothstep(.81,1.,jam)));
	COLOR=vec4(mix(image*mix(vec3(1.),vec3(.14,.17,.21),dim),vec3(.83,.84,.86)*vignette,blank),1.);
}
