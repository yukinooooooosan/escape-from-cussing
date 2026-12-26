shader_type canvas_item;
render_mode unshaded;

// Travel during the exposure, as a fraction of the carriage width.
uniform float travel = 0.0;

void fragment() {
	float edge = min(UV.x, 1.0 - UV.x);
	float width = travel * 1.65;
	if (edge < width) {
		float strength = 1.0 - smoothstep(0.0, width, edge);
		float step_x = 0.1 * travel * strength;
		vec3 sum = COLOR.rgb * 6.0;
		for (int i = 1; i <= 5; i++) {
			vec2 offset = vec2(float(i) * step_x, 0.0);
			sum += (6.0 - float(i)) * (texture(TEXTURE, UV + offset).rgb
				+ texture(TEXTURE, UV - offset).rgb);
		}
		COLOR.rgb = sum / 36.0;
		COLOR.a *= smoothstep(0.0, travel, edge);
	}
	// Carry the shadow across the windows, leaving the central doors clear.
	float shadow = 1.0 - smoothstep(0.07, 0.42, edge);
	COLOR.rgb *= 1.0 - 0.72 * shadow * smoothstep(0.0, 0.075, travel);
}
