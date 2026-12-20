shader_type canvas_item;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	// Readable dusk warmth in southern Desa Girah -> mystical twilight lavender-slate north of y=2460
	float north_t = smoothstep(2540.0, 2240.0, world_pos.y);
	vec3 dusk_tint = mix(vec3(0.98, 0.96, 0.93), vec3(0.89, 0.86, 0.98), north_t);
	float grain = sin(world_pos.x * 0.011) * cos(world_pos.y * 0.011) * 0.02;
	COLOR = vec4(base.rgb * (dusk_tint + vec3(grain)), base.a);
}
