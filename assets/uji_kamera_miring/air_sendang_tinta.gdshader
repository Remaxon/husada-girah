shader_type spatial;
render_mode unshaded, cull_disabled;

// Shader air bergaya lukis tangan Ravenswatch untuk Sungai & Sendang Stage 2 (100% GL Compatibility)
uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 deep_color : source_color = vec4(0.18, 0.48, 0.54, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.36, 0.72, 0.70, 1.0);
uniform vec4 foam_color : source_color = vec4(0.84, 0.95, 0.92, 1.0);
uniform vec4 highlight_color : source_color = vec4(0.76, 0.95, 0.92, 1.0);

uniform bool use_flow_uv = true;
uniform vec2 uv_scale = vec2(1.0, 0.24);
uniform vec2 scroll_a = vec2(0.0, -0.11);
uniform vec2 scroll_b = vec2(0.035, -0.065);
uniform float foam_width : hint_range(0.02, 0.35) = 0.14;
uniform float foam_strength : hint_range(0.0, 1.0) = 0.72;
uniform float ripple_strength : hint_range(0.0, 1.0) = 0.36;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Koordinat riak: mengikuti lekuk aliran sungai (use_flow_uv) atau koordinat dunia halus (kolam sendang)
	vec2 base_uv = use_flow_uv ? (UV * uv_scale) : (v_world_pos.xz * uv_scale);
	vec2 uv_a = base_uv + scroll_a * TIME;
	vec2 uv_b = base_uv * vec2(1.35, 0.85) + scroll_b * TIME + vec2(0.37, 0.19);

	vec3 tex_a = texture(water_tex, uv_a).rgb;
	vec3 tex_b = texture(water_tex, uv_b).rgb;
	vec3 tex_mix = mix(tex_a, tex_b, 0.42);

	// Kecerahan riak lukis tangan dari tex_sungai_air.png
	float luma = dot(tex_mix, vec3(0.299, 0.587, 0.114));

	// Jarak dari tepi pantai/tebing: UV.x = 0 atau 1 pada tepi sungai, 0 pada tepi kolam, 0.5 di tengah
	float edge_dist = min(UV.x, 1.0 - UV.x);
	float shallow_fac = 1.0 - smoothstep(0.02, 0.34, edge_dist);

	// Warna dasar gradien dangkal-dalam bertekstur lukis tangan
	vec3 water_rgb = mix(deep_color.rgb, shallow_color.rgb, shallow_fac * 0.75);
	// Padukan sapuan warna & arus dari tekstur air (tetap jaga kedalaman warna)
	water_rgb = mix(water_rgb, tex_mix * mix(deep_color.rgb * 1.45, shallow_color.rgb * 1.35, shallow_fac), 0.62);

	// Pita kilau riak air bergaya cel-shaded Ravenswatch
	float wave_wob = sin(v_world_pos.x * 1.4 + v_world_pos.z * 0.9 - TIME * 1.8) * 0.5 + 0.5;
	float ripple_band = smoothstep(0.56, 0.70, luma + wave_wob * 0.09);
	water_rgb = mix(water_rgb, highlight_color.rgb, ripple_band * ripple_strength);

	// Garis buih tepi organik terputus-putus halus (bukan pita putih kaku) mengikuti arus
	float edge_noise = sin(v_world_pos.x * 2.4 - v_world_pos.z * 1.9 + TIME * 2.1) * 0.024
		+ cos(v_world_pos.z * 3.3 + v_world_pos.x * 1.6 - TIME * 1.4) * 0.018;
	float foam_mask = 1.0 - smoothstep(foam_width * 0.18, foam_width, edge_dist + edge_noise);
	float foam_break = smoothstep(0.36, 0.72, foam_mask * (0.72 + luma * 0.65));
	water_rgb = mix(water_rgb, foam_color.rgb, foam_break * foam_strength);

	// Tepi gelap halus tepat di garis batas air-tanah (terbuka mulus di muara sungai)
	float shore_ink = 1.0 - smoothstep(0.0, 0.026, edge_dist);
	water_rgb = mix(water_rgb, deep_color.rgb * 0.56, shore_ink * 0.48);

	ALBEDO = water_rgb;
}
