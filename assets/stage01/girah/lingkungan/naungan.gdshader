shader_type canvas_item;

// World coordinates keep pools of canopy light continuous across road polygons.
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
	vec2 p = vec2(world.x + world.y * .48, world.y - world.x * .32);
	float broad = lattice(p / vec2(290.,180.));
	float canopy = broad * .70 + .22*lattice(p / 70.) + .08*lattice(p / 23.);
	float sun = smoothstep(.27,.71,canopy);
	vec3 shadow = mix(vec3(.53,.64,.74),vec3(.77,.70,.67), smoothstep(2560.,2680.,world.y));
	COLOR.rgb *= mix(shadow,vec3(1.24,1.19,1.03),sun);
}
