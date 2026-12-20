shader_type canvas_item;
render_mode unshaded;
uniform bool victory = true;

float hash(vec2 p) {
	vec3 a = fract(p.xyx * vec3(.1031,.1030,.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x+a.y)*a.z);
}
float noise(vec2 p) {
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
		mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
	vec2 d = UV - vec2(.5,.33);
	float vignette = smoothstep(.16,.7,length(d));
	vec3 tint = mix(vec3(.060,.141,.105),vec3(.009,.045,.037),vignette);
	if (!victory) {
		vec2 p = UV*vec2(4.,6.) + TIME*vec2(.057,.038);
		float fog = noise(p+noise(p*1.91-vec2(.11*TIME,0.)));
		tint = vec3(.014,.023,.022)+vec3(.065,.18,.156)*smoothstep(.12,.92,fog)*(.26+vignette);
	}
	COLOR = vec4(tint,(.79+.18*vignette)*COLOR.a);
}
