shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float focus : hint_range(0,1) = 1.0;
void fragment(){
	vec2 uv = (SCREEN_UV - 0.5) / (1.0 + 0.068*focus) + 0.5;
	vec3 bg = textureLod(scene,uv,2.45*focus).rgb;
	float edge = smoothstep(0.14,0.78,length(uv-vec2(.5,.41)));
	COLOR = vec4(mix(bg,bg*(.73-.46*edge)*vec3(.95,1.,.98),focus),1.);
}
