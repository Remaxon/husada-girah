shader_type canvas_item;
varying vec2 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
	vec2 flow_uv = world_pos / 256.0;
	flow_uv.y -= TIME * 0.14;
	flow_uv.x += 0.018 * sin(flow_uv.y * 8.0 + TIME * 1.4);
	vec3 water = texture(TEXTURE, flow_uv).rgb;
	float ripple = sin(world_pos.y * 0.065 - TIME * 2.1 + 2.4 * sin(world_pos.x * 0.035 + world_pos.y * 0.012));
	float glint = smoothstep(0.91, 1.0, ripple) * smoothstep(0.15, 0.9, sin(world_pos.y * 0.018 + world_pos.x * 0.025));
	COLOR.rgb = water + glint * vec3(0.11, 0.17, 0.13);
}
