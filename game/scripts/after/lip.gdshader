shader_type canvas_item;
render_mode unshaded;
uniform float beat;
void fragment() {
    float x = UV.x;
    float y = UV.y;
    float yy = y+.37*x;
    float cut = .56 + .08*(1.-smoothstep(.18,.32,x))+.016*sin(10.*x);
    float stamp = .09 + .59*x;
    if (yy > cut) stamp = .56 + .65*(x-.14);
    if (y+.43*x > 1.014) stamp = 1.04 + .42*(x-.27);
    float brush = smoothstep(stamp-.035,stamp,beat);
    COLOR.a *= brush;
}
