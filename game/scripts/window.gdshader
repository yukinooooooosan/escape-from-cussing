shader_type canvas_item;
render_mode unshaded;
uniform sampler2D rail_night : source_color,filter_linear;
uniform sampler2D rail_self : source_color,filter_linear;
uniform sampler2D rail_gaze : source_color,filter_linear;
uniform sampler2D rail_guest : source_color,filter_linear;
uniform sampler2D rail_frame : source_color,filter_linear;
uniform vec4 crowd; // accumulated looks, full portrait, underpass, extra seconds
uniform vec4 run; // elapsed, integrated train distance, roll, brake impulse
uniform vec4 lights; // underpass, level crossing, held gaze, raised eyes
uniform vec2 passenger; // hand, face

float spot(vec2 p, vec2 size) {
	vec2 d=p/size;
	return exp(-dot(d,d));
}
float noise(vec2 p){
	return fract(52.982*fract(dot(p,vec2(.06711056,.00583715))));
}
void fragment(){
	vec2 p=UV*vec2(1280.,720.);
	float t=run.x;
	float tunnel=lights.x;
	float signal_red=lights.y;
	float focus=lights.z;
	float tilt=run.z;
	float track=run.y;
	float vibration=1.5*sin(11.7*t)+.62*sin(17.1*t);
	float station=smoothstep(10.15,10.9,t-crowd.w);
	// Distant blocks and nearby poles move at different speeds. The
	// glass and its top gasket remain stationary relative to the viewer.
	vec2 city=vec2((p.x+track*202.)/1496.,(p.y+30.+tilt*8.+vibration)/789.);
	float column=abs(mod(city.x,2.)-1.);
	vec2 scene=vec2(column,city.y);
	vec2 blur=vec2(.002,0.);
	vec3 outside=texture(rail_night,scene).rgb*.5;
	outside+=.25*(texture(rail_night,scene-blur).rgb+texture(rail_night,scene+blur).rgb);
	float pole=abs(mod(p.x+track*1050.,1336.)-668.);
	outside*=.23+.77*smoothstep(9.,54.,pole);
	outside*=max(.1,.86-.72*tunnel-.15*focus);
	float streak=mod(p.x+track*1360.,1120.)-560.;
	float glint=spot(vec2(streak,p.y-493.-6.*tilt),vec2(145.,4.));
	glint+=.47*spot(vec2(streak-156.,p.y-438.),vec2(90.,2.8));
	outside+=vec3(.76,.48,.24)*glint*(1.-tunnel);
	vec3 col=outside+vec3(.021,.025,.035);
	// A hand in a ring on the next strap. Feather out the sleeve
	// independently from the coat and face. No extra silhouette in air.
	float occupant=passenger.x;
	float angle=(1.-occupant)*(.074*sin(t*2.57-.5)+.07*tilt);
	vec2 g=p-vec2(842.,-12.);
	g=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*g;
	g=(g+vec2(145.,0.))/vec2(608.,741.);
	vec4 stranger=texture(rail_guest,g);
	float arm=(1.-smoothstep(.29,.37,g.x))*(1.-smoothstep(.38,.69,g.y));
	float hand=occupant*arm*(.28+.72*(1.-smoothstep(.26,.48,g.y))+.47*tunnel);
	float alpha=min(1.,max(hand*.80,passenger.y));
	alpha*=1.-smoothstep(.57,1.,g.y);
	col=mix(col,stranger.rgb*vec3(.78,.85,.91),stranger.a*alpha*(.87+.13*focus));
	// Free ring at the same anchor as the grip.
	float radius=length((g-vec2(.239,.181))*vec2(608.,741.));
	float ring=1.-smoothstep(6.,10.,abs(radius-49.));
	float leather=(1.-smoothstep(.018,.029,abs(g.x-.239)))*(1.-smoothstep(.10,.122,g.y));
	col=mix(col,vec3(.48,.43,.37),.53*max(ring,leather)*(1.-occupant));
	// Faces emerge from the unoccupied parts of the original pane.
	// Keep the first faces dimmer than the final portrait.
	vec2 pane=UV+vec2(.0016*tilt,.0008*vibration);
	vec3 full=texture(TEXTURE,pane).rgb;
	// The centre of this plate is dark. A white fallback sampler must
	// never replace either the masked reflections or the entire pane.
	float valid=1.-step(.95,texture(TEXTURE,vec2(.5)).g);
	float group=0.;
	if(crowd.x>0. && valid>0.){
		group=spot(p-vec2(910.,270.),vec2(107.,111.))*smoothstep(0.,.24,crowd.x);
		group+=spot(p-vec2(1072.,535.),vec2(281.,157.))*smoothstep(.22,.52,crowd.x);
		group+=spot(p-vec2(764.,338.),vec2(105.,125.))*smoothstep(.34,.62,crowd.x);
		group+=spot(p-vec2(95.,188.),vec2(120.,191.))*smoothstep(.51,.79,crowd.x);
		group+=spot(p-vec2(1049.,264.),vec2(183.,124.))*smoothstep(.58,.82,crowd.x);
		float exposure=mix(.85,1.04,smoothstep(.24,.90,crowd.x));
		col=mix(col,full*exposure,min(.94,group*1.19));
	}
	// Grip remains attached to the suspension point. The face and
	// phone share the body's swing; fingers stay wrapped around the ring.
	vec2 q=p-vec2(242.,0.);
	float a=.025*tilt+.007*sin(t*2.57-.7);
	q=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*q;
	q.y+=.62*vibration+1.45*sin(t*1.63);
	vec2 uv=(q+vec2(243.,0.))/782.;
	vec4 rider=texture(rail_self,uv);
	vec3 gaze=texture(rail_gaze,uv).rgb;
	float eyes=1.-smoothstep(.87,1.1,length((uv-vec2(.638,.322))/vec2(.129,.062)));
	rider.rgb=mix(rider.rgb,gaze,eyes*lights.w);
	float phone=spot(uv-vec2(.649,.419),vec2(.128,.093));
	vec3 ink=rider.rgb*vec3(.79,.8,.87);
	ink+=phone*vec3(.045,.055,.077)*(.7+.26*sin(t*3.6));
	float strength=min(.96,.75+.12*tunnel+.09*focus+.05*lights.w);
	col=mix(col,ink,rider.a*strength);
	col+=outside*rider.a*.116;
	// Recessed fluorescent strips, fixed grime and bevel from the approved shot.
	float line=p.y+(.05*p.x)-102.-tilt*1.2;
	float tubes=spot(vec2(p.x-945.,line),vec2(176.,6.5))+spot(vec2(p.x-118.,line+24.),vec2(94.,6.));
	col+=vec3(.62,.56,.49)*(tubes+.094*spot(vec2(p.x-940.,line),vec2(284.,43.)));
	col+=vec3(.24,.032,.013)*signal_red*(.48+spot(p-vec2(877.,223.),vec2(365.,470.)));
	float shine=spot(p-vec2(streak,548.),vec2(150.,3.));
	col=mix(col,full*1.09+vec3(.16,.11,.06)*shine,crowd.y*valid);
	col*=1.-.94*crowd.z*valid;
	col+=vec3(.46,.57,.64)*station;
	vec2 border=abs(UV-.5);
	col*=1.-(.47-.38*crowd.y)*smoothstep(.34,.64,length(border));
	col+=(noise(floor(p))-.5)*.031+(noise(vec2(floor(p.x),1.))-.5)*.009;
	float edge=max(abs(p.x-640.)-618.,abs(p.y-360.)-338.);
	float rounded=length(max(abs(p-vec2(640.,360.))-vec2(584.,304.),vec2(0.)))-34.;
	col=mix(col,texture(rail_frame,UV).rgb,smoothstep(-7.,4.,max(edge,rounded)));
	COLOR=vec4(col,1.);
}
