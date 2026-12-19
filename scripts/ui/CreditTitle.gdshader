shader_type canvas_item;
render_mode unshaded;

// Use the gold wordmark from the menu plate, keeping the forest behind it visible.
void fragment() {
	vec3 ink = texture(TEXTURE,vec2(.040,.080)+UV*vec2(.298,.236)).rgb;
	COLOR = vec4(ink, COLOR.a * smoothstep(.02,.14,ink.r-ink.b));
}
