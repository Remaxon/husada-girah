shader_type canvas_item;
render_mode unshaded;

uniform float seconds = 0.0;

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(.1031, .1030, .0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x+q.y)*q.z);
}

float mist(vec2 p) {
	vec2 v = floor(p), w = fract(p);
	w = w*w*(3.0-2.0*w);
	return mix(mix(hash(v),hash(v+vec2(1,0)),w.x),
		mix(hash(v+vec2(0,1)),hash(v+vec2(1,1)),w.x),w.y);
}

void fragment() {
	vec2 p = UV*vec2(4.,11.);
	float n = mist(p - vec2(seconds*.135,seconds*.016));
	n += .45*mist(p*2.12 - vec2(seconds*.22,0.) + n);
	float edges = smoothstep(.13,.49,abs(UV.x-.5));
	float fog = n*(.03+.18*edges)*exp(-18.*pow(abs(UV.y-.78),2.));
	vec3 forest = COLOR.rgb * (.49+.64*edges);
	COLOR.rgb = mix(forest, vec3(.55,.69,.73),fog);
}
