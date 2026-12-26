shader_type canvas_item;
render_mode unshaded;
uniform sampler2D rider : source_color,filter_linear_mipmap;
uniform sampler2D blouse : source_color,filter_linear_mipmap;
// Wheel phase, advancing paint, streetlight sweep, occupied rear seat.
uniform vec4 drive;
uniform float open_door;
const vec2 SIZE=vec2(2172.,724.);
float soft(float x,float left,float right) {
	return smoothstep(left-2.,left+2.,x)*(1.-smoothstep(right-2.,right+2.,x));
}
float wheel(vec2 p,vec2 hub) {
	return 1.-smoothstep(143.,149.,length(p-hub));
}
void fragment(){
	vec2 p=UV*SIZE;
	vec2 hub=p.x<1086.?vec2(517.,591.):vec2(1814.,588.);
	vec2 d=p-hub;
	float radius=length(d);
	vec4 col=texture(TEXTURE,UV);
	if(radius<122.){
		float c=cos(drive.x),s=sin(drive.x);
		vec2 q=hub+mat2(vec2(c,-s),vec2(s,c))*d;
		vec4 rim=texture(TEXTURE,q/SIZE);
		col.rgb=mix(col.rgb,rim.rgb,1.-smoothstep(111.,122.,radius));
	}
	float top=94.+.032*abs(p.x-1050.);
	float bottom=313.+.004*(p.x-880.);
	// Show the jamb and upholstery under the separately hinged door.
	float jamb=soft(p.y,96.,619.)*soft(p.x,max(563.,717.-.75*(p.y-96.)),1075.);
	jamb*=smoothstep(162.,177.,length(p-vec2(515.,592.)));
	vec3 seat=vec3(.029,.022,.026)+vec3(.172,.082,.034)*exp(-abs(p.y-437.)*.036);
	seat+=vec3(.062,.038,.011)*(1.-smoothstep(100.,375.,p.y));
	seat+=vec3(.31,.19,.098)*exp(-abs(p.y-600.)*.21);
	seat+=mix(.035,.24,1.-smoothstep(275.,370.,p.y))*col.rgb+.11*vec3(1.,.75,.63)*exp(-abs(p.x-737.+.28*p.y)*.037);
	seat+=vec3(.13,.087,.048)*exp(-abs(p.y-462.+.00027*(p.x-750.)*(p.x-750.))*.115);
	col.rgb=mix(col.rgb,seat,jamb*smoothstep(.0,.29,open_door));
	float rear=soft(p.y,top,312.)*soft(p.x,717.,1033.+.06*(p.y-112.));
	if(drive.w>.0 && rear>.0){
		vec2 q=(p-vec2(755.,126.))/vec2(147.,155.);
		vec2 b=(p-vec2(748.,256.))/vec2(144.,201.);
		vec4 body=texture(blouse,clamp(b,vec2(0.),vec2(1.)));
		vec4 face=texture(rider,clamp(q,vec2(0.),vec2(1.)));
		float inside=rear*drive.w;
		vec3 lit=vec3(.72,.62,.53);
		col.rgb=mix(col.rgb,body.rgb*lit,step(.0,b.y)*inside*body.a);
		col.rgb=mix(col.rgb,face.rgb*lit+vec3(.038,.022,.002),inside*face.a);
	}
	// The body panels change colour. Leave the windows, chrome trim,
	// tyres, roof light, door handles and the two lamp clusters intact.
	float windows=soft(p.y,top,bottom)*soft(p.x,753.-.98*(p.y-103.),1320.+1.06*(p.y-103.));
	float tires=wheel(p,vec2(517.,591.))+wheel(p,vec2(1814.,588.));
	float chrome=soft(p.y,484.,500.)+soft(p.y,311.,324.)*soft(p.x,485.,1547.);
	chrome+=soft(p.y,352.,388.)*(soft(p.x,592.,678.)+soft(p.x,1124.,1207.));
	float headlight=soft(p.y,380.,471.)*soft(p.x,2046.,2141.);
	float tails=soft(p.x,38.,92.)*soft(p.y,355.,478.);
	float panel=(1.-max(windows,tires))*(1.-clamp(chrome+headlight+tails,0.,1.));
	panel*=smoothstep(58.,74.,p.y);
	// A narrow, irregular wet edge travels from the nose to the boot.
	float u=(p.x+.19*(p.y-381.)+16.*sin(.029*p.y+.009*p.x)+5.*sin(.16*p.y))/SIZE.x;
	float coverage=smoothstep(-.056,.042,u-1.068+1.15*drive.y)*smoothstep(.0,.036,drive.y);
	float luminance=dot(col.rgb,vec3(.31,.54,.15));
	float rim=.65+.35*smoothstep(.012,.147,luminance);
	float contour=1.-.34*smoothstep(456.,592.,p.y)+.14*exp(-abs(p.y-344.)*.02);
	vec3 enamel=vec3(1.,.743,.038)*rim*contour+col.rgb*.41;
	enamel*=1.-.62*soft(p.y,324.,635.)*(soft(p.x,1077.,1083.)+soft(p.x,1541.,1547.));
	col.rgb=mix(col.rgb,enamel,panel*coverage);
	float shine=exp(-abs(drive.z-p.x)*.004);
	col.rgb+=vec3(.21,.15,.073)*shine*(.49+.51*windows);
	COLOR=col;
}
