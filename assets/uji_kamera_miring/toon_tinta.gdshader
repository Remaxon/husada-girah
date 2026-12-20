shader_type spatial;
render_mode diffuse_toon, specular_disabled, ambient_light_disabled;

uniform vec4 lit_color : source_color = vec4(0.88, 0.64, 0.42, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.70, 0.44, 0.26, 1.0);
uniform float shadow_threshold : hint_range(-0.5, 0.8) = 0.16;
uniform float shadow_softness : hint_range(0.005, 0.2) = 0.035;
uniform bool is_unshaded = false;

// Mode tekstur lukis tangan bergaya Ravenswatch (100% kompatibel GL Compatibility)
uniform bool use_texture = false;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_world_uv = false;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_scroll = vec2(0.0, 0.0);
uniform vec4 tex_lit_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 tex_shadow_tint : source_color = vec4(0.68, 0.68, 0.80, 1.0);

// Poles cahaya matahari sore Ravenswatch: pendar tepi hangat & belang cahaya halus di tanah + fade mati mulus!
uniform sampler2D canopy : filter_linear_mipmap, repeat_enable;
uniform vec3 shade_balance = vec3(1.0);
uniform float sun_dapple_strength : hint_range(0.0, 0.35) = 0.0;
uniform float rim_strength : hint_range(0.0, 0.45) = 0.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.90, 0.68, 1.0);
uniform float dissolve_alpha : hint_range(0.0, 1.0) = 1.0;

varying vec3 v_world_pos;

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
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
#ifdef BUILDING_FADE
	ALPHA = dissolve_alpha;
#else
	if (dissolve_alpha < 0.999) {
		if (dissolve_alpha <= 0.005 || dissolve_alpha < bayer4(FRAGCOORD.xy)) {
			discard;
		}
	}
#endif
	vec3 base_rgb = lit_color.rgb;
	if (use_texture) {
		vec2 sample_uv = (use_world_uv ? v_world_pos.xz : UV) * uv_scale + uv_scroll * TIME;
		base_rgb = texture(albedo_tex, sample_uv).rgb * tex_lit_tint.rgb;
		if (sun_dapple_strength > 0.001) {
			// World-anchored canopy. Only the smaller leaf shadows sway.
			vec2 p = v_world_pos.xz;
			float grove = texture(canopy, p * 0.023).r;
			vec2 breeze = vec2(sin(TIME * 0.52 + p.y * 0.48), cos(TIME * 0.39 + p.x * 0.41));
			float leaf = texture(canopy, (p + 0.12 * breeze) * 0.104).r;
			float shade = smoothstep(0.38, 0.64, grove * 0.65 + leaf * 0.35);
			base_rgb *= 1.0 + sun_dapple_strength * mix(vec3(0.25, 0.15, 0.04), vec3(-1.15, -0.78, -0.25), shade);
		}
	}
	ALBEDO = base_rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	if (is_unshaded) {
		EMISSION = base_rgb;
	}
}

void light() {
	if (!is_unshaded) {
		float ndl = dot(NORMAL, LIGHT);
		float band = smoothstep(shadow_threshold - shadow_softness, shadow_threshold + shadow_softness, ndl) * ATTENUATION;
		if (use_texture) {
			if (LIGHT_IS_DIRECTIONAL) {
				vec3 lit_mul = vec3(1.03, 1.00, 0.95);
				if (rim_strength > 0.001) {
					float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
					float rim = smoothstep(0.45, 0.85, fres) * band * rim_strength;
					lit_mul += rim_color.rgb * rim;
				}
				DIFFUSE_LIGHT += mix(tex_shadow_tint.rgb * shade_balance, lit_mul, band) * (LIGHT_COLOR / 3.14159265);
			} else {
				float local_fac = smoothstep(0.05, 0.40, ndl) * ATTENUATION;
				DIFFUSE_LIGHT += (LIGHT_COLOR / 3.14159265) * local_fac * 0.36;
			}
		} else {
			if (LIGHT_IS_DIRECTIONAL) {
				vec3 c_lit = lit_color.rgb;
				if (rim_strength > 0.001) {
					float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
					float rim = smoothstep(0.50, 0.88, fres) * band * rim_strength;
					c_lit = mix(c_lit, rim_color.rgb, rim * 0.45);
				}
				DIFFUSE_LIGHT += mix(shadow_color.rgb * shade_balance, c_lit, band) * (LIGHT_COLOR / 3.14159265);
			} else {
				float local_fac = smoothstep(0.05, 0.40, ndl) * ATTENUATION;
				DIFFUSE_LIGHT += lit_color.rgb * (LIGHT_COLOR / 3.14159265) * local_fac * 0.30;
			}
		}
	}
}
