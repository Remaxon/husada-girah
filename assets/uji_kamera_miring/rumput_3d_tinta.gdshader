shader_type spatial;
render_mode diffuse_toon, specular_disabled, ambient_light_disabled, cull_disabled;

uniform vec4 base_color : source_color = vec4(0.36, 0.48, 0.24, 1.0);
uniform vec4 tip_color : source_color = vec4(0.68, 0.78, 0.36, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.62, 0.68, 0.76, 1.0);
uniform float wind_strength : hint_range(0.0, 0.25) = 0.075;
uniform float wind_speed : hint_range(0.2, 5.0) = 1.85;

varying float v_height;
varying vec3 v_world_pos;

void vertex() {
	v_height = clamp(UV.y, 0.0, 1.0);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_pos = wp;
	// Angin sore lembut menggerakkan ujung daun rumput sementara akar (UV.y = 0) diam menempel tanah!
	float phase = wp.x * 0.48 + wp.z * 0.36 + TIME * wind_speed;
	float sway = sin(phase) * 0.7 + cos(phase * 1.65) * 0.3;
	float bend = v_height * v_height * wind_strength;
	VERTEX.x += sway * bend;
	VERTEX.z += sway * bend * 0.55;
}

void fragment() {
	// Sedikit variasi hangat-sejuk per rumpun di ruang dunia agar hamparan rumput tampak alami lukis tangan!
	float patch_v = 0.5 + 0.5 * sin(v_world_pos.x * 0.32 + v_world_pos.z * 0.27);
	vec3 gcol = mix(base_color.rgb, tip_color.rgb, smoothstep(0.05, 0.92, v_height));
	gcol *= mix(vec3(0.94, 0.97, 0.96), vec3(1.06, 1.02, 0.92), patch_v);
	ALBEDO = gcol;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float band = smoothstep(0.02, 0.14, ndl) * ATTENUATION;
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += mix(shadow_tint.rgb, vec3(1.05, 1.01, 0.94), band) * (LIGHT_COLOR / 3.14159265);
	} else {
		float local_fac = smoothstep(0.0, 0.45, ndl) * ATTENUATION;
		DIFFUSE_LIGHT += (LIGHT_COLOR / 3.14159265) * local_fac * 0.32;
	}
}
