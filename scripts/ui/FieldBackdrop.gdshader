shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
	vec3 backdrop = textureLod(scene, SCREEN_UV, 2.6).rgb;
	COLOR = vec4(backdrop * vec3(.35, .39, .37), 1.);
}
