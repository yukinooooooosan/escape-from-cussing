shader_type canvas_item;
render_mode unshaded;
uniform vec4 pulse; // seconds, red sign, blue tube, lanterns

float pool(vec2 p, vec2 center, vec2 radius) {
	vec2 d = (p-center)/radius;
	return 1.0-smoothstep(.12,1.,dot(d,d));
}
void fragment(){
	vec2 p=UV*vec2(1280.,720.);
	float t=pulse.x;
	// Converge at the vanishing point. Exclude the two umbrellas and
	// the figure, including the shoes at the near edge of the puddle.
	float h=p.y-318.;
	float road=smoothstep(4.,34.,h)*smoothstep(0.,29.,p.x-816.+2.08*h)
		*smoothstep(0.,23.,884.+1.39*h-p.x);
	road*=1.-pool(p,vec2(781.,342.),vec2(92.,51.));
	road*=max(smoothstep(315.,332.,h),smoothstep(65.,83.,abs(p.x-978.)));
	float red=pool(p,vec2(645.,248.),vec2(77.,61.))+pool(p,vec2(559.,24.),vec2(42.,89.));
	float blue=pool(p,vec2(690.,94.),vec2(30.,65.))+pool(p,vec2(1002.,53.),vec2(41.,97.));
	float gold=pool(p,vec2(1246.,154.),vec2(62.,111.))+pool(p,vec2(1073.,238.),vec2(48.,55.));
	vec2 uv=UV;
	road*=.24+.76*smoothstep(.12,.58,max(COLOR.r,COLOR.b));
	float glint=0.;
	if (road>0.){
		float wave=sin(p.y*.62+sin(p.x*.034+t*1.75)+t*3.4)
			+.55*sin(p.y*1.17-p.x*.044-t*4.9);
		float depth=smoothstep(0.,290.,h);
		uv+=vec2(wave*1.38,sin(p.y*.33+t*3.)*.43)*road*(.3+depth)/vec2(1280.,720.);
		glint=wave*road*.056;
		red+=road*(1.-smoothstep(14.,61.,abs(p.x-640.)));
		blue+=road*(1.-smoothstep(8.,39.,abs(p.x-703.)));
		gold+=road*(1.-smoothstep(12.,53.,abs(p.x-1094.)));
	}
	vec3 rgb=texture(TEXTURE,uv).rgb;
	float light=dot(pulse.yzw,vec3(red,blue,gold));
	COLOR=vec4(rgb*(1.+light+glint),1.);
}
