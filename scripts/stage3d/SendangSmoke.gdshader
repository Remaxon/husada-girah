shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform vec4 tint : source_color;
uniform float opacity;
void fragment(){
	float facing = max(dot(normalize(NORMAL),normalize(VIEW)),0.0);
	ALBEDO = tint.rgb;
	ALPHA = opacity * facing * facing;
}
