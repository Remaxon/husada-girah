shader_type spatial;
render_mode diffuse_toon, specular_disabled, ambient_light_disabled;

// 0 skin, 1 hair, 2 woven cloth, 3 blade, 4 sash, 5 wood.
uniform int finish = 0;
uniform vec4 lit_color : source_color;
uniform vec4 shadow_color : source_color;

void fragment() {
	vec3 pigment = vec3(1.0);
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = smoothstep(0.49, 0.94, edge);
	vec3 glint = vec3(0.0);
	if (finish == 2) {
		// UV.y is the distance above the hem in metres, baked before skinning.
		float y = UV.y;
		float aa = clamp(fwidth(y), 0.006, 0.026);
		float border = 1.0 - smoothstep(0.009, 0.009 + aa, abs(y - 0.043));
		float diamond = abs(fract(UV.x * 9.0) - 0.5) + abs(y - 0.119) * 8.0;
		float motif = 1.0 - smoothstep(0.19, 0.36, diamond);
		float fold = sin(UV.x * 32.0 + y * 2.0);
		pigment *= 0.98 + 0.14 * fold;
		glint = vec3(0.22, 0.13, 0.045) * (border + motif * 0.55);
	} else if (finish == 1) {
		float gleam = smoothstep(0.46, 0.63, NORMAL.y + NORMAL.x * 0.32);
		glint = vec3(0.098, 0.063, 0.052) * gleam;
	} else if (finish == 3) {
		float flash = smoothstep(0.58, 0.75, abs(dot(NORMAL, normalize(vec3(0.6, 0.8, 0.4)))));
		glint = vec3(0.42, 0.49, 0.55) * flash;
	} else if (finish == 5) {
		pigment *= 0.96 + 0.08 * cos(UV.x * 31.416);
	}
	ALBEDO = lit_color.rgb * pigment;
	EMISSION = glint + vec3(0.083, 0.056, 0.036) * rim;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float d = dot(NORMAL, LIGHT);
		float mid = smoothstep(-0.16, 0.13, d);
		float sun = smoothstep(0.39, 0.58, d);
		float band = (0.52 * mid + 0.48 * sun) * ATTENUATION;
		vec3 tone = mix(shadow_color.rgb, lit_color.rgb, band);
		// Keep costume identity in amber daylight and violet cave lighting.
		DIFFUSE_LIGHT += tone * mix(vec3(0.84), LIGHT_COLOR / PI, 0.74);
	} else {
		DIFFUSE_LIGHT += lit_color.rgb * (LIGHT_COLOR / PI) * ATTENUATION * max(dot(NORMAL, LIGHT), 0.0) * 0.25;
	}
}
