shader_type canvas_item;
render_mode unshaded;

uniform float seconds;
uniform float spread;
uniform float clearing;
uniform vec2 source;

float hash(vec2 v) {
	vec3 p = fract(v.xyx * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise2(vec2 v) {
	vec2 cell = floor(v), f = fract(v);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(cell), hash(cell+vec2(1,0)), f.x),
		mix(hash(cell+vec2(0,1)), hash(cell+vec2(1,1)), f.x), f.y);
}

float cloud(vec2 p) {
	mat2 spin = mat2(vec2(1.62,1.23),vec2(-1.23,1.62));
	float n = 0.0;
	float weight = .51;
	for (int i = 0; i < 5; i++) {
		n += weight * noise2(p);
		weight *= .5;
		p = spin*p + vec2(13.4, 5.1);
	}
	return n;
}

void fragment() {
	float t = seconds;
	// Expand from the surface. Strong upward drift gives way to a wider bank of fog.
	vec2 p = (UV-source)*vec2(1.78,1.);
	vec2 flow = p * (3.7-1.65*spread) + vec2(-.21*t, .64*t);
	vec2 curl = vec2(cloud(flow + .16*t), cloud(flow.yx - .21*t + 7.6)) - .5;
	float billow = cloud(flow*1.5 + 2.7*curl);
	float silk = cloud(flow*2.4 + 3.8*curl - vec2(t*.3,0.0));
	float density = .72*billow + .28*silk;
	float fold = 1.0 - abs(2.0*silk-1.0);
	vec2 rim = p + .28*curl;
	rim.y += .14*spread;
	rim.y *= mix(1.85, 1.0, smoothstep(0.0,.4,spread));
	float edge = length(rim) - .48*(density-.5);
	float wave = spread*1.57 - .26;
	float cover = smoothstep(edge-.26,edge+.20,wave) * smoothstep(0.,.18,spread);
	// Force an opaque handoff even in the thinnest wisps.
	cover = mix(cover,1.0,smoothstep(.82,.99,spread));
	// The village first appears near the party, then out to the edges.
	float away = length((UV-vec2(.55,.54))*vec2(1.35,1.0)) + .70*(density-.5);
	float clear = smoothstep(away-.45,away+.50,clearing*1.79-.53);
	float alpha = cover*(1.0 - max(clear,smoothstep(.86,1.0,clearing)));
	float light = smoothstep(.10,.95,density+.08*fold);
	vec3 color = mix(vec3(.026,.193,.146),vec3(.37,.79,.48),light);
	color += vec3(.52,.57,.38)*pow(light,3.0);
	color += vec3(.23,.28,.16)*exp(-dot(p,p)*4.)*(.6+curl.y);
	color += vec3(.115,.143,.083)*pow(fold,12.0);
	color = mix(color,vec3(.77,.85,.58),.36*clearing);
	COLOR = vec4(color,alpha);
}
