// Terrain de la ville : hauteurs lues dans une texture, sol peint par ville_sol, neige commandée par la chaleur
#include "res://shaders/chaleur.gdshaderinc"
uniform highp sampler2D haut : filter_nearest, repeat_disable; uniform sampler2D peint : filter_linear, repeat_disable; uniform float pas = 4.0; uniform float nb = 385.0;
uniform sampler2DArray d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2DArray a : filter_linear_mipmap, repeat_enable;
uniform sampler2D sol_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fal_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fal_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform sampler2D nei : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pav_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pav_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D pav_a : filter_linear_mipmap, repeat_enable;
uniform vec4 pas_h[8]; // derniers cratères : x, z, rayon, force
uniform float cra_n = 0.0; // y a-t-il un cratère ?
uniform float tps = 0.0;   // horloge du jeu, pour les fissures qui refroidissent
uniform float ages[8];
// reflet : image de la ville vue depuis l'autre côté du sol
uniform sampler2D miroir : source_color, filter_linear, repeat_disable; uniform mat4 mir_vp; uniform float mir_y = 0.0; uniform float mir = 0.0; uniform vec3 mir_c = vec3(0.10,0.13,0.17); uniform float eau = 1.0;
const mat2 TR = mat2(vec2(0.799,0.602),vec2(-0.602,0.799));
float b1(vec2 u, float e){ return clamp((texture(bruit,u*e).r-0.5)*1.12+0.5, 0.0, 1.0); }
// deux lectures tournées : le motif ne se répète plus, même vu du ciel
float br(vec2 u, float e){ return clamp((texture(bruit,u*e).r + texture(bruit,(TR*u)*e*0.383+0.31).r - 1.0)*0.78 + 0.5, 0.0, 1.0); }
#ifdef FIN
#define BR br
#else
#define BR b1
#endif
varying vec3 wp; varying vec3 wn; varying float cv;
highp float H(ivec2 q){ return texelFetch(haut, clamp(q, ivec2(0), ivec2(int(nb)-1)), 0).r; }
void vertex(){
	vec3 w = (MODEL_MATRIX*vec4(VERTEX.x,0.0,VERTEX.z,1.0)).xyz; float dd = (nb-1.0)*pas*0.5; ivec2 q = ivec2(floor((w.xz+dd)/pas+0.5));
	highp float h = H(q); w.y = h + VERTEX.y; VERTEX.y += h; wp = w;
	wn = normalize(vec3(H(q-ivec2(1,0))-H(q+ivec2(1,0)), 2.0*pas, H(q-ivec2(0,1))-H(q+ivec2(0,1)))); NORMAL = wn; cv = chaleur(w.xz);
}
// Règle : on ne lit une texture que si son résultat se verra. Les raccords tombent là où le poids est nul.
void fragment(){
	vec2 u = wp.xz; vec2 ur = TR*u; float loin = length(VERTEX); float pres = 1.0-smoothstep(14.0,60.0,loin); vec4 p = texture(peint, (u + (nb-1.0)*pas*0.5)/((nb-1.0)*pas));
	float g = BR(u,0.045); float g2 = br(u,0.0071); float raide = max(p.g, 1.0-smoothstep(0.66,0.82,wn.y)); float lo = smoothstep(26.0,95.0,loin)*0.75;
	vec2 pv = u*0.205; vec3 pa = vec3(0.62,0.8,0.0); float pave = step(0.02,p.r)*(1.0-step(0.98,raide));
	if (pave > 0.5){ if (lo < 0.70) pa = texture(pav_a,pv).rgb; if (lo > 0.05) pa = mix(pa, texture(pav_a,ur*0.057).rgb, lo); }
	vec4 nb_ = texture(nei, ur*0.071+0.37); vec4 na = vec4(0.5,0.5,nb_.b,0.0); if (pres > 0.01) na = texture(nei, u*0.31); float hn = mix(nb_.b, na.b, 0.45);
	// neige : épaisse dehors, tassée dans les rues, fondue près des foyers ; elle reste dans les joints et derrière les bosses
	float pm = smoothstep(0.30,0.62,p.r+(pa.r-0.6)*0.3); float froid = 1.0-cv; float ep = mix(0.66, 1.0, p.b) - p.r*0.30; float q = froid*ep*1.25 + (g-0.5)*0.55 + (hn-0.5)*0.42 - (pa.r-0.62)*pm*0.62; float fonte = smoothstep(0.13,0.27, q);
	float sn = max(fonte*neige_v, p.b*0.9*neige_v*smoothstep(0.1,0.5,froid)) * (1.0-smoothstep(0.35,0.85,raide+(g-0.5)*0.4));
	float cra = 0.0; float braise = 0.0;
	if (cra_n > 0.5){ float g3 = texture(bruit,u*0.31).r; float fis = 1.0-smoothstep(0.0,0.055,abs(texture(bruit,u*0.17+0.4).r-0.5));
		for (int i=0;i<8;i++){ float l = distance(u,pas_h[i].xy); float dc = pas_h[i].w*(1.0-smoothstep(pas_h[i].z*0.55,pas_h[i].z,l+(g3-0.5)*1.6)); cra = max(cra, dc);
			float r = l/max(pas_h[i].z,0.1); braise = max(braise, pas_h[i].w*exp(-max(tps-ages[i],0.0)*0.42)*fis*(1.0-smoothstep(0.35,1.25,r))*(0.55+0.45*g3)); }
		sn *= 1.0-cra; }
	vec3 c = vec3(0.0); float ro = 0.95; vec3 nm = vec3(0.0,0.0,1.0);
	if (sn < 0.985){
		vec3 s = vec3(0.10,0.093,0.085)*mix(0.7,1.3,g2);
		if (pm < 0.97){ s = texture(sol_d,u*0.21).rgb; s = mix(vec3(dot(s,vec3(0.33))),s,0.32)*mix(0.40,0.80,g2)*vec3(0.86,0.80,0.74); }
		c = s;
		if (pm > 0.02){ vec3 pd = vec3(0.0); if (lo < 0.70) pd = texture(pav_d,pv).rgb; if (lo > 0.05) pd = mix(pd, texture(pav_d,ur*0.057).rgb, lo); pd = mix(vec3(dot(pd,vec3(0.33))), pd, 0.55)*vec3(0.80,0.84,0.89)*mix(0.62,1.12,g2);
			c = mix(s, pd, pm); ro = mix(0.95, clamp(pa.g,0.45,1.0), pm); if (pres > 0.01) nm.xy = (texture(pav_n,pv).rg*2.0-1.0)*pm*1.25*pres; }
		if (raide > 0.02){ vec2 fu = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy; vec3 f = texture(fal_d,fu*0.085).rgb;
#ifdef FIN
			f *= 0.55+0.9*texture(fal_d,fu.yx*0.41).g;
#endif
			f = mix(vec3(dot(f,vec3(0.33))),f,0.45)*mix(0.5,1.0,texture(fal_d,fu*0.017).g*1.4); c = mix(c,f,raide); nm.xy = mix(nm.xy, (texture(fal_n,fu*0.085).rg*2.0-1.0)*1.25, raide); }
		c *= 1.0-cra*0.45;
	}
	float ecl = 0.0;
	if (sn > 0.015){
		// neige tassée des rues : plus grise, plus lisse, un peu sale
		float tas = p.r > 0.02 ? clamp(p.r*1.1*smoothstep(0.24,0.66,b1(u+3.0,0.13)*0.6+g*0.5),0.0,1.0) : 0.0;
		vec3 neige = mix(vec3(0.45,0.52,0.61), vec3(0.72,0.74,0.76), clamp(hn*1.15-0.08+(g-0.5)*0.35,0.0,1.0)); neige *= mix(1.0, 0.80+0.36*na.b, pres); vec2 np = vec2(0.0);
		if (tas > 0.02){ vec3 sale = vec3(0.40,0.40,0.415)*mix(0.72,1.22,na.b); if (pres > 0.02){ vec4 pie = texture(nei, ur.yx*0.87+0.2); sale *= mix(1.0,0.55+1.1*pie.b,pres); np = (pie.rg*2.0-1.0)*pres*tas*2.4; }
#ifdef FIN
			sale *= mix(vec3(1.0),0.55+1.6*texture(sol_d,ur*0.37).ggg,0.6*pres);
#endif
			neige = mix(neige, sale, tas*0.72); }
		vec2 ns = (na.rg*2.0-1.0)*pres*mix(2.3,1.3,tas) + np + (mat2(vec2(0.799,-0.602),vec2(0.602,0.799))*(nb_.rg*2.0-1.0))*1.25;
		// bord de la neige : une épaisseur, donc une petite pente sombre et mouillée au pied
		float bord = smoothstep(0.02,0.35,sn)*(1.0-smoothstep(0.55,0.98,sn))*pres; c *= 1.0-0.35*smoothstep(0.02,0.20,q)*(1.0-sn);
		c = mix(c, neige*(1.0-bord*0.28), sn); ro = mix(ro, mix(0.86,0.62,tas), sn); nm.xy = mix(nm.xy, ns, sn*0.92);
		// cristaux : quelques points qui s'allument quand le regard bouge, seulement de près
		if (loin < 16.0) ecl = smoothstep(0.55,1.0, na.a*(0.5+0.5*sin(dot(VIEW,vec3(61.0,47.0,53.0))+na.b*40.0)))*sn*(1.0-smoothstep(5.0,16.0,loin))*(1.0-tas*0.8);
	}
	// lac gelé
	float gl = 1.0-p.a; float poli = 0.0; if (gl > 0.02){ vec3 gv = vec3(u*0.045,7.0); float ond = br(u*vec2(1.0,0.36)+2.0,0.09); vec3 ic = texture(d,gv).rgb*vec3(0.22,0.35,0.40); float tr = smoothstep(0.50,0.66,g2*0.4+ond*0.7); c = mix(c, mix(ic,vec3(0.60,0.65,0.70),tr*0.75), gl); ro = mix(ro, mix(0.10,0.8,tr), gl); nm.xy = mix(nm.xy, texture(n,gv).rg*2.0-1.0, gl*0.6); poli = gl*(1.0-tr*0.92); }
	// eau de fonte : pavé mouillé partout où la chaleur revient, flaques dans les creux
	float hum = smoothstep(0.06,0.42,cv)*(1.0-sn)*(1.0-smoothstep(0.05,0.30,raide))*eau; float fl = 0.0;
	if (hum > 0.01){ float cr = g2*0.36+g*0.64+(0.62-pa.r)*0.32*pm+(0.5-hn)*0.10; fl = smoothstep(0.560,0.610,cr)*hum; float rive = smoothstep(0.47,0.575,cr)*hum; c *= 1.0-0.30*hum-0.22*rive; ro = mix(ro, 0.42, hum*0.55); ro = mix(ro, 0.30, rive*0.6); c = mix(c, c*0.66+vec3(0.010,0.013,0.015), fl); ro = mix(ro, 0.13, fl); nm.xy *= 1.0-0.96*fl; }
	vec3 em = vec3(0.55,0.62,0.70)*ecl*mix(0.9,0.45,nuit_v); float ref = max(max(fl, hum*0.20), poli);
	if (ref > 0.02){
		vec3 vu = normalize(CAMERA_POSITION_WORLD-wp); float F = mix(0.11+0.27*poli, 1.0, pow(1.0-clamp(vu.y,0.0,1.0),2.5)); vec3 R = mir_c*mix(0.75,1.0,1.0-vu.y);
		float ok = mir*(1.0-smoothstep(0.12,0.45,abs(wp.y-mir_y)));
		if (ok > 0.01){ vec4 e = mir_vp*vec4(wp.x,mir_y,wp.z,1.0); vec2 s = e.xy/max(e.w,0.01)*0.5+0.5; vec2 rid = nm.xy*mix(0.035,0.009,poli)+vec2(texture(bruit,u*0.23+TIME*0.013).r-0.5,0.0)*0.006*fl; s += rid*(1.0+3.0*(1.0-fl)*(1.0-poli)); vec2 bd = smoothstep(vec2(0.0),vec2(0.04),s)*smoothstep(vec2(0.0),vec2(0.04),1.0-s); ok *= bd.x*bd.y*step(0.01,e.w); vec3 rm = texture(miroir, vec2(s.x,1.0-s.y)).rgb; R = mix(R, rm*(rm*(rm*0.305306+0.682171)+0.012523)*1.25, ok); }
		em += R*F*ref + mir_c*c*fl*0.55; c *= 1.0-F*ref*0.8;
	}
	if (braise > 0.01) em += mix(vec3(1.0,0.20,0.03), vec3(1.0,0.72,0.36), braise)*braise*4.5*(1.0-fl);
	ALBEDO = c; ROUGHNESS = clamp(ro,0.07,1.0); SPECULAR = mix(mix(0.4,0.28,sn),0.5,fl); EMISSION = em; RADIANCE = vec4(vec3(0.0),max(fl,poli)); AO = mix(mix(1.0,pa.r,pm*(1.0-fl)),1.0,sn)*mix(0.82,1.0,g2); AO_LIGHT_AFFECT = 0.35;
	vec3 t = vec3(1.0,0.0,0.0); vec3 bt = vec3(0.0,0.0,-1.0); if (raide > 0.5){ t = abs(wn.x) > abs(wn.z) ? vec3(0.0,0.0,1.0) : t; bt = vec3(0.0,1.0,0.0); }
	NORMAL = normalize((VIEW_MATRIX*vec4(normalize(wn+(t*nm.x+bt*nm.y)*0.9),0.0)).xyz);
}
