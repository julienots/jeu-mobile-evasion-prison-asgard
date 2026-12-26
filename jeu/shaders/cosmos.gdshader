shader_type sky;
// Ciel d'un univers : nébuleuse peinte, étoiles nettes (ou étoiles noires), soleil du juge, anneaux lointains, univers voisins en transparence
uniform sampler2D pano : source_color, filter_linear, repeat_enable;
uniform sampler2D bruit : filter_linear, repeat_enable;
uniform float inverse = 0.0; uniform float neb = 1.0; uniform float etoiles = 1.0; uniform float expo = 1.0;
uniform vec4 astre = vec4(-0.5,0.35,-0.8,1.0); uniform vec3 c_astre : source_color = vec3(1.0,0.72,0.36); uniform float r_astre = 0.055; // w : 1 allumé, 0 éteint
uniform vec3 disque_n = vec3(0.25,0.9,0.35); uniform float disque = 1.0; uniform vec3 c_disque : source_color = vec3(0.5,0.75,0.65);
uniform float fissure = 0.0; // le ciel qui se casse
float h1(vec3 p){ p = fract(p*vec3(0.1031,0.1030,0.0973)); p += dot(p, p.yxz+33.33); return fract((p.x+p.y)*p.z); }
float etl(vec3 d, float s, float seuil){ vec3 q = d*s; vec3 i = floor(q); float h = h1(i); if (h < seuil) return 0.0; vec3 c = normalize(i+0.5+0.6*(vec3(h1(i+7.0),h1(i+13.0),h1(i+29.0))-0.5)); float a = length(cross(d,c)); float g = (h-seuil)/(1.0-seuil); float r = mix(0.0004,0.0017,pow(g,9.0)); float l = mix(0.30,1.9,pow(g,4.0)); return (1.0-smoothstep(r*0.3, r+0.0011, a))*l + exp(-a*260.0)*0.22*smoothstep(0.93,1.0,g); }
vec3 h3(vec3 p){ p = vec3(dot(p,vec3(127.1,311.7,74.7)),dot(p,vec3(269.5,183.3,246.1)),dot(p,vec3(113.5,271.9,124.6))); return fract(sin(p)*43758.5453); }
float veine(vec3 p){ p -= 0.5; vec3 i = floor(p), f = fract(p); float a = 9.0, b = 9.0; for(int x=0;x<=1;x++) for(int y=0;y<=1;y++) for(int z=0;z<=1;z++){ vec3 g = vec3(float(x),float(y),float(z)); vec3 q = g+0.5+(h3(i+g)-0.5)*0.75-0.5-f; float e = dot(q,q); if (e < a){ b = a; a = e; } else if (e < b) b = e; } return sqrt(b)-sqrt(a); }
void sky(){
	vec3 d = EYEDIR; vec2 uv = vec2(atan(d.z,d.x)/TAU, acos(clamp(d.y,-1.0,1.0))/PI); vec3 n = textureLod(pano, uv, 0.0).rgb; n = mix(n, n*n*1.6, 0.55)+vec3(0.006,0.007,0.009); vec3 c = n*neb;
	float et = (etl(d,46.0,0.945)+etl(d.zxy,95.0,0.955)*0.6)*etoiles;
	c = mix(c + et*vec3(1.0,0.95,0.86)*1.3, c*(1.0-min(1.0,et*1.4)), inverse);
	// immense anneau brisé au loin
	if (disque > 0.0){ vec3 no = normalize(disque_n); float q = dot(d,no)-0.16; vec3 t = normalize(cross(no,vec3(0.0,1.0,0.01))); vec3 b = cross(no,t); float an = atan(dot(d,b),dot(d,t)); float w = 0.05; float m = 1.0-smoothstep(w*0.5,w,abs(q)); float g = textureLod(bruit, vec2(q*9.0,0.3),0.0).r*0.6+textureLod(bruit, vec2(q*31.0+an*0.04,0.7),0.0).r*0.5; m *= smoothstep(0.35,0.75,g); m *= smoothstep(0.0,0.5,abs(an-1.0)-0.18); float li = 0.25+0.75*smoothstep(-1.0,1.0,dot(normalize(astre.xyz),d)); c = mix(c, mix(c_disque*li, c_disque*0.10, inverse*0.7), m*disque*0.62); }
	// l'astre du juge
	vec3 s = normalize(astre.xyz); float a = acos(clamp(dot(d,s),-1.0,1.0)); float r = r_astre; float dehors = smoothstep(r*0.94,r,a);
	vec3 feu = (1.0-dehors)*(c_astre*3.2+vec3(1.4)) + dehors*(c_astre*(0.055/(a*7.0+0.05))*0.75 + c_astre*exp(-a*4.0)*0.30);
	vec3 mort = dehors*vec3(0.93,0.87,0.74)*((1.0-smoothstep(0.0,0.008,abs(a-r)))*1.6 + exp(-abs(a-r)*30.0)*0.35);
	c = mix(c, vec3(0.0), (1.0-dehors)*(1.0-astre.w)); c += mix(feu, feu*0.45, inverse)*astre.w + mort*(1.0-astre.w);
	if (fissure > 0.0){ vec3 w = d*3.1+(textureLod(bruit, d.xy*0.4+0.2, 0.0).rgb-0.5)*0.5; float v = veine(w); float z = smoothstep(1.12-0.17*fissure, 1.30-0.17*fissure, textureLod(bruit, d.xz*0.23+0.4, 0.0).r+0.45); float l = (1.0-smoothstep(0.003, 0.009+0.011*fissure, v))*0.85 + exp(-v*34.0)*0.14; c *= 1.0-0.30*fissure; c += vec3(0.95,0.86,0.70)*l*fissure*z; }
	COLOR = c*expo;
}
