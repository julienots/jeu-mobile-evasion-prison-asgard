shader_type sky;
// Espace, quatre soleils des juges, anneau brisé, brume dorée
uniform sampler2D pano : source_color, filter_linear, repeat_enable;
uniform vec4 s0; uniform vec4 s1; uniform vec4 s2; uniform vec4 s3; // direction + allumé (0..1)
uniform float jour = 0.0;
uniform vec3 horizon : source_color = vec3(0.86, 0.62, 0.33);
uniform vec3 zenith : source_color = vec3(0.16, 0.20, 0.19);
uniform vec3 anneau_n = vec3(0.30, 0.42, 0.86);
uniform float anneau = 1.0;
uniform float etoiles = 1.0;
uniform float expo = 1.0;
vec3 soleil(vec3 d, vec4 s){
	float c = dot(d, normalize(s.xyz)); float a = acos(clamp(c,-1.0,1.0)); float r = 0.040; vec3 o = vec3(0.0);
	float disc = (1.0-smoothstep(r*0.90, r, a)); float cou = smoothstep(r*0.90, r, a) ;
	o += s.w * (disc*vec3(7.0,5.2,2.9) + vec3(1.0,0.66,0.28)*(0.055/(a*9.0+0.05))*0.55*cou + vec3(1.0,0.7,0.35)*exp(-a*5.0)*0.35);
	float e = 1.0 - s.w; // soleil éteint : disque noir cerclé d'os
	o += e * vec3(0.93,0.87,0.74) * ((1.0-smoothstep(0.0,0.010,abs(a-r)))*1.1 + exp(-abs(a-r)*26.0)*0.22) * cou;
	return o;
}
void sky(){
	vec3 d = EYEDIR; vec2 uv = vec2(atan(d.z, d.x)/TAU, acos(clamp(d.y,-1.0,1.0))/PI);
	vec3 c = textureLod(pano, uv, 0.0).rgb; c = c*c*1.9*etoiles;
	float h = clamp(d.y, -1.0, 1.0); float bas = exp(-max(h,0.0)*3.4); 
	vec3 atm = mix(zenith, horizon, bas) * (h < 0.0 ? mix(1.0, 0.22, (1.0-smoothstep(-0.5,0.0,h))) : 1.0);
	c = mix(c, atm + c*0.55, jour*mix(0.72, 1.0, bas));
	if (anneau > 0.0){ vec3 n = normalize(anneau_n); float q = dot(d, n) - 0.10; vec3 t = normalize(cross(n, vec3(0.0,1.0,0.0))); vec3 b = cross(n,t); float an = atan(dot(d,b), dot(d,t));
		float w = 0.026; float m = (1.0-smoothstep(w*0.86, w, abs(q))) * smoothstep(0.0, 0.012, abs(an-0.62)-0.23 + 0.02*sin(q*400.0)+0.012*sin(q*170.0+1.0));
		float seg = smoothstep(0.0,0.05,abs(fract(an*9.0)-0.5)-0.03); float li = 0.45+0.55*smoothstep(-w,w,q); float rail = smoothstep(0.70,0.78,abs(q)/w);
		vec3 ac = mix(vec3(0.20,0.14,0.07), vec3(0.60,0.42,0.18), max(rail, 0.35*seg)) * li; float vis = smoothstep(-0.12,0.10,h);
		c = mix(c, mix(ac, atm, jour*(0.42+0.4*bas)), m*anneau*vis); }
	c += soleil(d, s0) + soleil(d, s1) + soleil(d, s2) + soleil(d, s3);
	COLOR = c*expo;
}
