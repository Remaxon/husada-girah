shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
	vec3 forest = textureLod(screen_tex, SCREEN_UV, 4.0).rgb;
	float glow = 1.0 - smoothstep(.0, .95, length((UV - vec2(.75, .18))*vec2(1.0,1.14)));
	vec3 ink = mix(vec3(.024,.046,.048), vec3(.044,.095,.087),glow);
	float edge = smoothstep(0.,.12,min(UV.x, 1.-UV.x));
	vec3 wash = mix(ink, forest * vec3(.75,.94,.84), .15+.09*(1.-edge));
	COLOR = vec4(wash, COLOR.a);
}
