shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;

uniform vec4 outline_color : source_color = vec4(0.137, 0.094, 0.082, 1.0);
uniform float outline_width : hint_range(0.0, 0.08) = 0.015;
uniform bool use_vertex_color_mask = true;
uniform float dissolve_alpha : hint_range(0.0, 1.0) = 1.0;

float bayer4(vec2 p) {
	ivec2 q = ivec2(mod(p, 4.0));
	int idx = q.y * 4 + q.x;
	const float m[16] = float[16](
		0.0625, 0.5625, 0.1875, 0.6875,
		0.8125, 0.3125, 0.9375, 0.4375,
		0.2500, 0.7500, 0.1250, 0.6250,
		1.0000, 0.5000, 0.8750, 0.3750
	);
	return m[idx];
}

void vertex() {
	float mask = use_vertex_color_mask ? COLOR.r : 1.0;
	VERTEX += NORMAL * (outline_width * mask);
}

void fragment() {
	if (dissolve_alpha < 0.999) {
		if (dissolve_alpha <= 0.005 || dissolve_alpha < bayer4(FRAGCOORD.xy)) {
			discard;
		}
	}
	ALBEDO = outline_color.rgb;
}
