shader_type spatial;
render_mode diffuse_lambert_wrap;
// Terrain de la ville : hauteurs lues dans une texture, sol peint par ville_sol, neige commandée par la chaleur
#include "res://shaders/chaleur.gdshaderinc"
uniform highp sampler2D haut : filter_nearest, repeat_disable; uniform sampler2D peint : filter_linear, repeat_disable; uniform float pas = 4.0; uniform float nb = 385.0;
uniform sampler2DArray d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2DArray a : filter_linear_mipmap, repeat_enable;
uniform sampler2D sol_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fal_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fal_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform sampler2D nei : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pav_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pav_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D pav_a : filter_linear_mipmap, repeat_enable;
uniform vec4 pas_h[8]; // derniers cratères : x, z, rayon, force
// deux lectures tournées l'une par rapport à l'autre : le motif ne se répète plus, même vu du ciel
float br(vec2 u, float e){ vec2 w = mat2(vec2(0.799,0.602),vec2(-0.602,0.799))*u; return clamp((texture(bruit,u*e).r + texture(bruit,w*e*0.383+0.31).r - 1.0)*0.78 + 0.5, 0.0, 1.0); }
varying vec3 wp; varying vec3 wn; varying float cv;
highp float H(ivec2 q){ return texelFetch(haut, clamp(q, ivec2(0), ivec2(int(nb)-1)), 0).r; }
void vertex(){
	vec3 w = (MODEL_MATRIX*vec4(VERTEX.x,0.0,VERTEX.z,1.0)).xyz; float dd = (nb-1.0)*pas*0.5; ivec2 q = ivec2(floor((w.xz+dd)/pas+0.5));
	highp float h = H(q); w.y = h + VERTEX.y; VERTEX.y += h; wp = w;
	wn = normalize(vec3(H(q-ivec2(1,0))-H(q+ivec2(1,0)), 2.0*pas, H(q-ivec2(0,1))-H(q+ivec2(0,1)))); NORMAL = wn; cv = chaleur(w.xz);
}
void fragment(){
	vec2 u = wp.xz; vec4 p = texture(peint, (u + (nb-1.0)*pas*0.5)/((nb-1.0)*pas)); float g = br(u,0.045); float g2 = br(u,0.0071); float g3 = texture(bruit,u*0.31).r;
	float loin = length(VERTEX); vec2 ur = mat2(vec2(0.799,0.602),vec2(-0.602,0.799))*u; float lo = smoothstep(26.0,95.0,loin)*0.75; float raide = max(p.g, 1.0-smoothstep(0.66,0.82,wn.y));
	// dallage : photo, relue plus large au loin
	vec2 pv = u*0.205; vec3 pa = mix(texture(pav_a,pv).rgb, texture(pav_a,ur*0.057).rgb, lo); vec3 pd = mix(texture(pav_d,pv).rgb, texture(pav_d,ur*0.057).rgb, lo); pd = mix(vec3(dot(pd,vec3(0.33))), pd, 0.55)*vec3(0.80,0.84,0.89)*mix(0.62,1.12,g2);
	vec3 s = texture(sol_d,u*0.21).rgb; s = mix(vec3(dot(s,vec3(0.33))),s,0.32)*mix(0.40,0.80,g2)*vec3(0.86,0.80,0.74);
	float pm = smoothstep(0.30,0.62,p.r+(pa.r-0.6)*0.3); vec3 c = mix(s, pd, pm); float ro = mix(0.95, clamp(pa.g,0.45,1.0), pm);
	vec2 fu = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy; vec3 f = texture(fal_d,fu*0.085).rgb*(0.55+0.9*texture(fal_d,fu.yx*0.41).g); f = mix(vec3(dot(f,vec3(0.33))),f,0.45)*mix(0.5,1.0,texture(fal_d,fu*0.017).g*1.4); c = mix(c,f,raide);
	vec3 nm = mix(vec3(0.5,0.5,1.0), texture(pav_n,pv).rgb, pm*(1.0-lo*0.6)); nm = mix(nm, texture(fal_n,fu*0.085).rgb, raide)*2.0-1.0; nm.xy *= 1.25;
	// relief de la neige : deux échelles tournées, la fine s'efface au loin
	vec4 na = texture(nei, u*0.31); vec4 nb_ = texture(nei, ur*0.071+0.37); float pres = 1.0-smoothstep(14.0,60.0,loin);
	float hn = mix(nb_.b, na.b, 0.45);
	// neige : épaisse dehors, tassée dans les rues, fondue près des foyers ; elle reste dans les joints et derrière les bosses
	float froid = 1.0-cv; float ep = mix(0.66, 1.0, p.b) - p.r*0.30; float q = froid*ep*1.25 + (g-0.5)*0.55 + (hn-0.5)*0.42 - (pa.r-0.62)*pm*0.62; float fonte = smoothstep(0.13,0.27, q);
	float sn = max(fonte*neige_v, p.b*0.9*neige_v*smoothstep(0.1,0.5,froid)) * (1.0-smoothstep(0.35,0.85,raide+(g-0.5)*0.4));
	float cra = 0.0; for (int i=0;i<8;i++){ float l = distance(u,pas_h[i].xy); cra = max(cra, pas_h[i].w*(1.0-smoothstep(pas_h[i].z*0.55,pas_h[i].z,l+(g3-0.5)*1.6))); } sn *= 1.0-cra; c *= 1.0-cra*0.45;
	float ond = br(u*vec2(1.0,0.36)+2.0,0.09);
	// neige tassée des rues : plus grise, plus lisse, un peu sale
	float tas = clamp(p.r*1.1*smoothstep(0.24,0.66,br(u+3.0,0.13)*0.6+g*0.5),0.0,1.0);
	vec4 pie = texture(nei, ur.yx*0.87+0.2); // piétinée : la même croûte, plus serrée
	vec3 neige = mix(vec3(0.45,0.52,0.61), vec3(0.72,0.74,0.76), clamp(hn*1.15-0.08+(g-0.5)*0.35,0.0,1.0)); neige *= mix(1.0, 0.80+0.36*na.b, pres); neige = mix(neige, vec3(0.40,0.40,0.415)*mix(0.72,1.22,na.b)*mix(1.0,0.55+1.1*pie.b,pres)*mix(vec3(1.0),0.55+1.6*texture(sol_d,ur*0.37).ggg,0.6*pres), tas*0.72);
	vec3 ns = vec3((na.rg*2.0-1.0)*pres*mix(2.3,1.3,tas) + (pie.rg*2.0-1.0)*pres*tas*2.4 + (mat2(vec2(0.799,-0.602),vec2(0.602,0.799))*(nb_.rg*2.0-1.0))*1.25, 1.0);
	// bord de la neige : une épaisseur, donc une petite pente sombre et mouillée au pied
	float bord = smoothstep(0.02,0.35,sn)*(1.0-smoothstep(0.55,0.98,sn))*pres; c *= 1.0-0.35*smoothstep(0.02,0.20,q)*(1.0-sn);
	c = mix(c, neige*(1.0-bord*0.28), sn); ro = mix(ro, mix(0.86,0.62,tas), sn); nm = mix(nm, ns, sn*0.92);
	// lac gelé
	float gl = 1.0-p.a; if (gl > 0.02){ vec3 gv = vec3(u*0.045,7.0); vec3 ic = texture(d,gv).rgb*vec3(0.42,0.60,0.68); float tr = smoothstep(0.50,0.66,g2*0.4+ond*0.7); c = mix(c, mix(ic,neige,tr*0.75), gl); ro = mix(ro, mix(0.10,0.8,tr), gl); nm = mix(nm, texture(n,gv).rgb*2.0-1.0, gl*0.6); }
	// terre mouillée là où la neige vient de fondre
	float mou = smoothstep(0.0,0.35,cv)*(1.0-sn)*smoothstep(0.40,0.62,g2+g*0.3); ro = mix(ro, 0.28, mou*0.65*(1.0-raide)); c *= 1.0-mou*0.25;
	// cristaux : quelques points qui s'allument quand le regard bouge, seulement de près
	float ecl = smoothstep(0.55,1.0, na.a*(0.5+0.5*sin(dot(VIEW,vec3(61.0,47.0,53.0))+na.b*40.0)))*sn*(1.0-smoothstep(5.0,16.0,loin))*(1.0-tas*0.8);
	ALBEDO = c; ROUGHNESS = clamp(ro,0.08,1.0); SPECULAR = mix(0.4,0.28,sn); EMISSION = vec3(0.55,0.62,0.70)*ecl*mix(0.9,0.45,nuit_v); AO = mix(mix(1.0,pa.r,pm),1.0,sn)*mix(0.82,1.0,g2); AO_LIGHT_AFFECT = 0.35;
	vec3 t = raide > 0.5 ? (abs(wn.x) > abs(wn.z) ? vec3(0,0,1) : vec3(1,0,0)) : vec3(1,0,0); vec3 bt = raide > 0.5 ? vec3(0,1,0) : vec3(0,0,-1);
	NORMAL = normalize((VIEW_MATRIX*vec4(normalize(wn+(t*nm.x+bt*nm.y)*0.9),0.0)).xyz);
}
