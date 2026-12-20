shader_type canvas_item;
render_mode unshaded;

// Project the main menu's vessel into the work area. Positions are in menu art pixels.
uniform sampler2D painting : source_color, filter_linear, repeat_disable;
uniform float strength = 0.;
uniform float poison = 0.;
uniform float impact = 0.;
uniform float flash = 0.;
uniform float failed = 0.;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 w = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(i),hash(i+vec2(1,0)),w.x),
		mix(hash(i+vec2(0,1)),hash(i+1.),w.x),w.y);
}
float ellipse(vec2 p, vec2 radius) {
	return 1.-smoothstep(.965,1.01,length(p/radius));
}
float falloff(vec2 p, vec2 radius) {
	return 1.-smoothstep(.0,1.,length(p/radius));
}

void fragment() {
	vec2 q = (UV*vec2(370.,235.)-vec2(185.,74.))/.30;
	vec2 p = q+vec2(1102.,416.);
	float t = TIME;
	vec3 light = mix(vec3(.46,1.,.31),vec3(.93,.28,1.),poison);
	vec3 burst = mix(vec3(.95,1.,.49),vec3(1.,.15,.62),failed);
	vec3 src = texture(painting,p/vec2(1671.,941.)).rgb;
	// The cool grey forest is much lighter than the bronze. Fade the ground into embers.
	float bronze = 1.-smoothstep(.22,.395,src.b);
	float belly = ellipse(q-vec2(0.,186.),vec2(384.,235.));
	float rim = ellipse(q+vec2(0.,14.),vec2(316.,50.));
	float handles = ellipse(vec2(abs(q.x)-340.,q.y-53.),vec2(65.,83.));
	float neck = ellipse(q-vec2(0.,54.),vec2(304.,82.));
	float mask = max(max(belly,neck),max(rim,bronze*handles));
	mask *= 1.-smoothstep(381.,430.,q.y);
	float g = smoothstep(.00,.13,src.g-max(src.r,src.b));
	float liquid = ellipse(q,vec2(263.,27.))*g;
	float radius = length(q*vec2(1.,9.));
	float rings = .5+.5*cos(radius*.12-t*3.+4.*sin(q.x*.016+t));
	float ripple = impact*exp(-abs(radius-240.*(1.-impact))*.10);
	vec3 ink = src*1.18+vec3(.025,.012,.0);
	ink = mix(ink,src.rrr*.65+src.g*light*(.14+.83*strength),g);
	ink += light*liquid*(rings*.21*strength+ripple+.07);
	// Firelight and low flames under the vessel.
	vec2 hearth = q-vec2(0.,399.);
	float heat = falloff(hearth,vec2(408.,107.));
	float flame = noise(hearth*vec2(.049,.019)+vec2(.0,4.*t));
	float ember = heat*pow(flame,2.)*2.35;
	vec3 fire = vec3(1.,.43,.10)*(.22*heat+ember);
	float haze = falloff(q,vec2(410.,197.));
	vec2 wind = q/vec2(99.,78.)+vec2(.0,t*.65);
	wind.x += .62*sin(wind.y*1.7+t*.35)+noise(wind*.8);
	float steam = smoothstep(.37,.94,noise(wind)+noise(wind*2.2)*.32);
	steam *= falloff(q+vec2(0.,72.),vec2(275.,174.))*(1.-smoothstep(-18.,10.,q.y));
	float vapor = haze*(.035+.14*strength)+steam*(.13+.38*strength);
	vec3 glow = mix(vec3(.83,.84,.67),light,strength)*vapor;
	glow += burst*flash*falloff(q,vec2(411.,232.));
	float alpha = max(mask,clamp(vapor+heat*.46+ember+flash*haze,0.,1.));
	vec3 lit = ink*mask+fire*(1.-mask*.91)+glow;
	COLOR = vec4(lit/max(.001,alpha),alpha*COLOR.a);
}
