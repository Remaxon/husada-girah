shader_type canvas_item;

varying vec2 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
}
float hash_cell(vec2 cell) {
	vec3 q = fract(cell.xyx * vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float lattice(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.), vec2(1.), fract(p));
	vec4 n = vec4(hash_cell(cell), hash_cell(cell+vec2(1.,0.)), hash_cell(cell+vec2(0.,1.)), hash_cell(cell+vec2(1.)));
	return mix(mix(n.x,n.y,t.x),mix(n.z,n.w,t.x),t.y);
}
void fragment() {
	vec2 p = vec2(world.x + world.y * .46, world.y - world.x * .34);
	float broad = lattice(p / vec2(270.,175.));
	float canopy = broad * .68 + .24*lattice(p / 68.) + .08*lattice(p / 22.);
	float sun = smoothstep(.30,.74,canopy);
	// Warm damp posko south (y > 2480) -> cool deep bamboo north (y < 2480)
	float is_south = smoothstep(2410., 2560., world.y);
	vec3 shadow = mix(vec3(.46,.58,.66), vec3(.72,.70,.64), is_south);
	vec3 lit = mix(vec3(1.10,1.14,1.02), vec3(1.20,1.17,1.02), is_south);
	vec3 col = COLOR.rgb * mix(shadow, lit, sun);
	// Subtle teluh violet mist creeping into Northeast Sendang Berkabut
	float ne_mist = (1.0 - smoothstep(1450., 2100., world.y)) * smoothstep(1620., 2380., world.x);
	col = mix(col, col * vec3(.86, .76, 1.06) + vec3(.06, .02, .10), ne_mist * 0.55);
	COLOR.rgb = col;
}
