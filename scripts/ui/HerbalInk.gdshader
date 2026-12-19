shader_type canvas_item;
render_mode unshaded;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

// Integrate over the pixel footprint so fine hatching survives at thumbnail size.
void fragment() {
	vec2 step_uv = fwidth(UV) / 3.0;
	vec4 sum = vec4(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec4 ink = texture(TEXTURE, UV + vec2(float(x),float(y)) * step_uv);
			float coverage = smoothstep(.83, .915, ink.a);
			sum += vec4(ink.rgb,1.0) * coverage;
		}
	}
	COLOR = vec4(sum.rgb / max(.001,sum.a), sum.a / 9.0) * tint;
}
