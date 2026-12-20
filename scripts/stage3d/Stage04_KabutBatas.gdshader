shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec4 deep_color : source_color = vec4(0.18, 0.06, 0.28, 1.0);
uniform vec4 mist_color : source_color = vec4(0.62, 0.28, 0.88, 1.0);
uniform float density : hint_range(0.0, 1.0) = 1.0;
uniform float scroll_speed = 0.20;
uniform float phase_offset = 0.0;
uniform float is_ground_ribbon = 0.0;
uniform float base_alpha = 0.72;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.52;
	for (int i = 0; i < 4; i++) {
		v += amp * noise2(p);
		p = p * 2.06 + vec2(13.7, 7.9);
		amp *= 0.5;
	}
	return v;
}

void fragment() {
	float t = TIME * scroll_speed + phase_offset;
	float aspect_x = 12.0;
	float aspect_y = is_ground_ribbon > 0.5 ? 2.4 : 1.75;
	vec2 p = vec2(UV.x * aspect_x + t * 0.42, UV.y * aspect_y);
	// Domain warp so clouds curl and billow rather than forming straight horizontal bands
	vec2 warp = vec2(
		fbm(p * 0.9 + vec2(t * 0.25, 1.7)),
		fbm(p * 0.9 + vec2(-t * 0.18, 5.3))
	);
	float n1 = fbm(p + (warp - 0.5) * 1.65);
	float n2 = fbm(p * 1.85 - vec2(t * 0.55, abs(t) * 0.35) + phase_offset);
	float cloud = clamp(n1 * 0.68 + n2 * 0.42 - 0.12, 0.0, 1.0);
	float billow = smoothstep(0.18, 0.82, cloud);

	float side_fade = smoothstep(0.0, 0.09, UV.x) * smoothstep(1.0, 0.91, UV.x);
	float v_mask = 0.0;
	if (is_ground_ribbon > 0.5) {
		float edge_warp = (n1 - 0.5) * 0.36;
		float top_f = smoothstep(0.02, 0.44, UV.y + edge_warp);
		float bot_f = smoothstep(0.98, 0.56, UV.y + edge_warp);
		v_mask = top_f * bot_f;
	} else {
		float crest = 0.18 + 0.56 * (1.0 - billow);
		float top_f = smoothstep(0.0, crest, UV.y);
		float bot_f = smoothstep(1.0, 0.82, UV.y);
		v_mask = top_f * bot_f;
	}

	float mask = side_fade * v_mask;
	vec3 col = mix(deep_color.rgb, mist_color.rgb, smoothstep(0.15, 0.88, billow));
	// Soft luminous core strictly inside densest rolling smoke puffs
	col = mix(col, mist_color.rgb * 1.25, smoothstep(0.70, 0.98, billow) * 0.35);
	ALBEDO = col;
	ALPHA = clamp(mask * billow * base_alpha * density, 0.0, 0.88);
}
