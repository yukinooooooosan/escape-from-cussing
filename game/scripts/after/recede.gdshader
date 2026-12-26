shader_type canvas_item;
render_mode unshaded;
uniform float time;
void fragment(){
	// The near end of the light dies first. A thin line under the door lingers.
	vec2 door = vec2(.853,.382);
	float distance_from_sill = length((UV-door)*vec2(1.35,1.));
	float near_end = smoothstep(.01,.81,distance_from_sill);
	float sill = (1.-smoothstep(.002,.017,abs(UV.y-door.y)))*(1.-smoothstep(.034,.06,abs(UV.x-door.x)));
	float darkness = smoothstep(4.27+1.88*(1.-near_end)+.93*sill,7.42-1.36*near_end+.34*sill,time);
	COLOR.rgb *= 1.-darkness;
}
