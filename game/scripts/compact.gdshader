shader_type canvas_item;
render_mode unshaded;
// At phone scale, choose a level between the too-soft default mip and
// the full-resolution fabric, which shimmers as the protagonist walks.
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	COLOR = texture(TEXTURE, UV, -0.67) * tint;
}
