shader_type canvas_item;
render_mode unshaded;
uniform float seconds = 0.0;
uniform float approach = 0.0;

// Noise follows the rising vapour, independently of the stationary background.
float hash(vec2 p) {
    vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float noise2(vec2 p) {
    vec2 a = floor(p), f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(hash(a), hash(a+vec2(1,0)), f.x),
               mix(hash(a+vec2(0,1)), hash(a+vec2(1,1)), f.x), f.y);
}

float vapor(vec2 uv, float t) {
    float h = (.454-uv.y)*2.2;
    float x = (uv.x-.662)*3.96;
    float wind = sin(10.0*h - 1.3*t) + .45*sin(17.0*h - 2.1*t);
    x -= h*(.48 + .18*sin(.51*t)) + (.024+.052*h)*wind;
    vec2 p = vec2(x*4.5, h*3.8 - t*.77);
    float n = noise2(p) + .42*noise2(p*2.2+vec2(t*.16,0)) + .16*noise2(p*5.6);
    float fold = x + (.17+.20*h)*(n-.8);
    float plume = exp(-48.0*fold*fold) * (.12+.30*n);
    float fine = 0.0;
    for(int i=0; i<4; i++){
        float k = float(i);
        float d = fold + .12*sin(5.0*h-1.12*t+k*1.83+n*1.8) + (k-1.5)*.025;
        fine += .24/(1.0+7200.0*d*d);
    }
    return (plume+fine) * smoothstep(0.0,.036,h) * (1.0-smoothstep(.46,1.09,h));
}

void fragment() {
    vec2 uv = UV;
    float t = seconds;
    vec3 c = COLOR.rgb;
    // Dissolve the gold lettering with the interactive menu before the push in.
    if (approach > 0.0 && uv.x < .42 && uv.y < .43) {
        float shadow = (1.0-smoothstep(.336,.42,uv.x))*(1.0-smoothstep(.31,.43,uv.y));
        vec3 shade = vec3(.081,.093,.097) + .37*uv.x*uv.x + .034*noise2(uv*8.);
        c = mix(c,shade,shadow*smoothstep(.0,.15,approach));
    }
    float bloom = smoothstep(.09,.64,approach);
    float pulse = .5+.32*sin(1.4*t)+.18*sin(2.5*t);
    // Ellipse inside the lip. Ripples stay off the metal.
    vec2 pool = (uv-vec2(.658,.441))/vec2(.153,.027);
    float r = length(pool);
    float wave = sin(26.0*r-3.0*t+sin(pool.x*8.0+t));
    float surface = (1.0-smoothstep(.65,1.0,r))*smoothstep(.03,.14,c.g-c.r);
    c += surface*vec3(.10,.13,.13)*(.13+.6*pulse+.33*wave + bloom*(2.+wave));
    vec2 halo = (uv-vec2(.664,.432))/vec2(.148,.097);
    c += (.39+.36*pulse+1.38*bloom)*vec3(.035,.22,.123)*exp(-dot(halo,halo));
    if(uv.x>.40 && uv.y<.454) {
        c += vec3(.184,.387,.165)*vapor(uv,t)*(.86+.23*pulse+1.25*bloom);
    }
    // Soft rolling layers of mist on either side of the iron vessel.
    float open_air = max(1.0-smoothstep(.31,.36,uv.y),smoothstep(.224,.272,abs(uv.x-.66)));
    float fog = noise2(uv*vec2(4.,9.)-vec2(.117*t,.013*t));
    fog *= smoothstep(.19,.43,uv.x)*(1.0-smoothstep(.48,.76,uv.y))*open_air;
    COLOR.rgb = mix(c,vec3(.72,.79,.84),fog*.17);
}
