uniform sampler2D t : filter_linear_mipmap, repeat_disable;
uniform sampler2D tn : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float vent = 1.0;
varying vec3 wp; varying float nei; varying vec4 vc; varying float hz;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; nei = neige_v*mix(1.0, 0.12, chaleur(o.xz)); hz = fract(dot(o.xz, vec2(0.137, 0.731)));
#ifdef LOIN
	// INSTANCE_CUSTOM.x = espèce, .y = miroir ; la carte pivote autour du tronc et s'incline un peu si on la survole
	vec3 v = CAMERA_POSITION_WORLD-o; vec2 h = normalize(v.xz+vec2(0.001)); float L = length(MODEL_MATRIX[0].xyz); float H = length(MODEL_MATRIX[1].xyz);
	vec3 dr = vec3(h.y, 0.0, -h.x); float inc = clamp(v.y/length(v), 0.0, 0.8); vec3 ha = normalize(vec3(-h.x*inc, 1.0-inc*0.45, -h.y*inc));
	wp = o+dr*(UV.x-0.5)*L+ha*(1.0-UV.y)*H; VERTEX = wp; // repère monde : l'échelle inégale fausserait la normale
	vec3 n = normalize(vec3(h.x, 0.55, h.y)); NORMAL = n; TANGENT = dr; BINORMAL = vec3(0.0,1.0,0.0);
	UV.x = 0.5+0.125*(INSTANCE_CUSTOM.x+mix(UV.x, 1.0-UV.x, INSTANCE_CUSTOM.y)); vc = vec4(1.0, 0.0, hz, 0.5);
#else
	vc = COLOR; wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	// neige : le coussin s'affaisse quand la ville chauffe ; vent : le rameau ploie, l'arbre entier suit
	float cous = step(0.75, vc.a); VERTEX.y -= cous*(1.0-nei)*0.25;
	float te = TIME*0.9+dot(o.xz, vec2(0.05,0.07)); float raf = 0.55+0.45*sin(te*0.37+wp.x*0.03);
	float b = sin(te*1.7+vc.b*6.283+wp.y*0.6)*vc.g; VERTEX += vec3(b*0.05, -abs(b)*0.045+sin(te*2.3+vc.b*9.0)*vc.g*0.035, b*0.03)*vent*raf;
	VERTEX.xz += vec2(sin(te*0.8), cos(te*0.63))*0.0011*VERTEX.y*VERTEX.y*raf*vent*0.35;
#endif
}
void fragment(){
	vec4 q = texture(t, UV); float ec = 1.0-step(0.25, vc.a); float co = step(0.75, vc.a);
	// couverture constante au loin : la découpe s'élargit avec le niveau de détail
	vec2 px = UV*vec2(2048.0,1024.0); vec2 dx = dFdx(px); vec2 dy = dFdy(px); float mip = max(0.0, 0.5*log2(max(dot(dx,dx), dot(dy,dy))+0.0001));
	float ga = 1.0+mip*0.34; float ne = q.g*(1.0+mip*0.06); float al = q.a*ga;
	float br = texture(bruit, wp.xz*0.07+wp.y*0.05).r;
	float s = smoothstep(0.32, 0.92, ne*(0.62+0.66*br))*nei; float a = mix(max(al, s), smoothstep(0.32, 0.62, ne*(0.62+0.66*br))*nei*ga, co);
	if (ec < 0.5 && a < 0.45) discard;
	vec3 n = NORMAL;
#ifdef LOIN
	vec3 vh = normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz*vec3(1.0,0.0,1.0)); n = normalize((VIEW_MATRIX*vec4(vh+vec3(0.0,0.55,0.0),0.0)).xyz); // toujours vers l'œil, quel que soit le sens de la carte
#else
	if (!FRONT_FACING) n = -n;
#endif
	vec3 vert = mix(vec3(0.052,0.098,0.066), vec3(0.092,0.128,0.062), hz)*(0.72+4.6*q.r*q.r); vert = mix(vert, vec3(0.105,0.074,0.050)*(0.5+q.r), q.b);
	float ao = vc.r;
#ifdef LOIN
	ao = clamp(q.r*1.7, 0.25, 1.0); s = smoothstep(0.28, 0.68, ne*(0.70+0.55*br))*nei*0.9;
#endif
	vec3 c = vert*mix(0.60, 1.30, ao);
#ifndef LOIN
	if (ec > 0.5){ float f = texture(bruit, vec2(UV.x*2.0, UV.y*0.35)).r; float f2 = texture(bruit, vec2(UV.x*5.0+0.3, UV.y*1.6)).r; c = mix(vec3(0.085,0.068,0.058), vec3(0.27,0.23,0.20), smoothstep(0.25,0.75,f*0.6+f2*0.4)); s = smoothstep(0.52,0.62, br*0.5+f2*0.35+0.15*dot((INV_VIEW_MATRIX*vec4(n,0.0)).xyz, vec3(0.7,0.2,0.5)))*nei*0.9; }
#endif
	float givre = nei*smoothstep(0.35,0.9,br)*0.30*(1.0-ec); c = mix(c, vec3(0.42,0.49,0.54), givre*q.r);
	c = mix(c, mix(vec3(0.38,0.46,0.56), vec3(0.72,0.75,0.78), clamp(ao*0.8+br*0.3,0.0,1.0)), s);
	NORMAL = n; NORMAL_MAP = mix(vec3(0.5,0.5,1.0), texture(tn, UV).rgb, 1.0-ec); NORMAL_MAP_DEPTH = 1.0;
#ifdef LOIN
	NORMAL_MAP.xy = mix(vec2(0.5), NORMAL_MAP.xy, 0.55); // moins couchée vers le ciel : à contre-jour l'arbre reste sombre, comme de près
#endif
	ALBEDO = c; ROUGHNESS = mix(0.82, 0.74, s); SPECULAR = 0.25; AO = mix(0.72,1.0,ao); AO_LIGHT_AFFECT = 0.35;
#ifdef LOIN
	BACKLIGHT = mix(vert*0.08, vec3(0.006,0.008,0.011), s);
#else
	BACKLIGHT = mix(vert*0.55, vec3(0.045,0.055,0.07), s)*(1.0-ec);
#endif
}
