shader_type spatial;
render_mode unshaded, depth_draw_opaque, cull_disabled, skip_vertex_transform;

uniform sampler2D atlas_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float cell_col = 0.0;
uniform float cell_row = 0.0;
uniform float tilt_to_camera = 0.45;
uniform float sway_phase = 0.0;
uniform float sway_amp = 0.032;
uniform vec3 stage_tint = vec3(1.0, 1.0, 1.0);
uniform float harvested_dim = 0.0;
uniform vec3 accent_glow = vec3(0.0, 0.0, 0.0);
uniform float accent_pulse_speed = 0.0;

void vertex() {
	vec3 world_origin = MODEL_MATRIX[3].xyz;
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float eff_sy = mix(sy, sx, 0.65);

	vec3 right_raw = vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z);
	vec3 right_h = normalize(length(right_raw) > 0.0001 ? right_raw : vec3(1.0, 0.0, 0.0));
	vec3 up_tilted = normalize(mix(vec3(0.0, 1.0, 0.0), normalize(INV_VIEW_MATRIX[1].xyz), tilt_to_camera));

	float h_factor = pow(clamp(1.0 - UV.y, 0.0, 1.0), 1.5);
	float sway = sin(TIME * 2.1 + sway_phase + world_origin.x * 0.7) * sway_amp * h_factor * (1.0 - 0.75 * harvested_dim);

	vec3 world_pos = world_origin + right_h * (VERTEX.x * sx + sway * sx) + up_tilted * (VERTEX.y * eff_sy);
	vec3 world_normal = normalize(mix(vec3(0.0, 1.0, 0.0), normalize(INV_VIEW_MATRIX[2].xyz), 0.35));

	VERTEX = (VIEW_MATRIX * vec4(world_pos, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(world_normal, 0.0)).xyz);
}

void fragment() {
	vec2 local_uv = clamp(UV, vec2(0.003), vec2(0.997));
	vec2 atlas_uv = (vec2(cell_col, cell_row) + local_uv) / vec2(5.0, 2.0);
	vec4 tex = texture(atlas_tex, atlas_uv);

	ALPHA = tex.a;
	ALPHA_SCISSOR_THRESHOLD = 0.40;

	float ao = mix(0.84, 1.03, smoothstep(0.0, 0.28, 1.0 - UV.y));
	vec3 col = tex.rgb * ao * stage_tint;

	if (harvested_dim > 0.01) {
		float luma = dot(col, vec3(0.299, 0.587, 0.114));
		col = mix(col, vec3(luma) * 0.52, harvested_dim * 0.72);
	}

	float pulse = 0.65 + 0.35 * sin(TIME * accent_pulse_speed + sway_phase);
	col += accent_glow * pulse * (1.0 - harvested_dim);

	ALBEDO = col;
}
