shader_type canvas_item;

uniform vec2 viewport_size = vec2(1280.0, 720.0);
uniform vec4 hole_rect = vec4(0.0, 0.0, 0.0, 0.0);
uniform float hole_radius = 10.0;
uniform float use_hole = 0.0;
uniform float dim_alpha = 0.50;
uniform vec4 dim_color : source_color = vec4(0.020, 0.055, 0.045, 1.0);
uniform vec4 border_color : source_color = vec4(0.937, 0.804, 0.545, 0.94);
uniform float border_width = 2.0;
uniform float glow_width = 10.0;
uniform float pulse = 0.0;

void fragment() {
	vec2 p = UV * viewport_size;
	if (use_hole < 0.5) {
		COLOR = vec4(dim_color.rgb, dim_alpha);
	} else {
		vec2 half_sz = max(hole_rect.zw * 0.5, vec2(1.0));
		vec2 center = hole_rect.xy + half_sz;
		float r = clamp(hole_radius, 0.0, min(half_sz.x, half_sz.y));
		vec2 q = abs(p - center) - (half_sz - vec2(r));
		float dist = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;

		float outside_mask = smoothstep(-0.75, 1.25, dist);
		float a = dim_alpha * outside_mask;
		vec3 col = dim_color.rgb;

		float glow_t = (1.0 - smoothstep(0.0, max(glow_width, 1.0), abs(dist))) * outside_mask;
		float pulse_mul = 0.78 + 0.22 * pulse;
		float rim_a = border_color.a * (1.0 - smoothstep(border_width * 0.4, border_width * 0.4 + 1.2, abs(dist))) * pulse_mul;
		float glow_a = glow_t * 0.24 * pulse_mul;

		float out_a = clamp(a + rim_a + glow_a, 0.0, 1.0);
		float gold_w = clamp((rim_a + glow_a) / max(out_a, 0.001), 0.0, 1.0);
		col = mix(col, border_color.rgb, gold_w);
		COLOR = vec4(col, out_a);
	}
}
