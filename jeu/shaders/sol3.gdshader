shader_type spatial;
// Terrain de la ville : hauteurs lues dans une texture, sol peint par ville_sol, neige commandée par la chaleur
#include "res://shaders/chaleur.gdshaderinc"
uniform highp sampler2D haut : filter_nearest, repeat_disable; uniform sampler2D peint : filter_linear, repeat_disable; uniform float pas = 4.0; uniform float nb = 385.0;
uniform sampler2DArray d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2DArray n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2DArray a : filter_linear_mipmap, repeat_enable;
uniform sampler2D sol_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fal_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D fal_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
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
	vec3 pv = vec3(u*0.17, 5.0); vec3 pl = vec3(mat2(vec2(0.799,0.602),vec2(-0.602,0.799))*u*0.047, 5.0); float lo = smoothstep(35.0,130.0,length(VERTEX))*0.8; vec3 pa = mix(texture(a,pv).rgb, texture(a,pl).rgb, lo); float raide = max(p.g, 1.0-smoothstep(0.66,0.82,wn.y));
	vec3 s = texture(sol_d,u*0.21).rgb; s = mix(vec3(dot(s,vec3(0.33))),s,0.55)*mix(0.55,1.05,g2)*vec3(0.80,0.78,0.74);
	vec3 c = mix(s, mix(texture(d,pv).rgb, texture(d,pl).rgb, lo)*mix(0.66,1.08,g2), smoothstep(0.30,0.62,p.r+(pa.r-0.6)*0.3)); float ro = mix(0.92, pa.g, p.r);
	vec2 fu = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy; vec3 f = texture(fal_d,fu*0.085).rgb; f = mix(vec3(dot(f,vec3(0.33))),f,0.45)*mix(0.5,1.0,texture(fal_d,fu*0.017).g*1.4); c = mix(c,f,raide);
	vec3 nm = mix(vec3(0.5,0.5,1.0), texture(n,pv).rgb, p.r); nm = mix(nm, texture(fal_n,fu*0.085).rgb, raide)*2.0-1.0;
	// neige : épaisse dehors, tassée dans les rues, fondue près des foyers
	float froid = 1.0-cv; float ep = mix(0.66, 1.0, p.b) - p.r*0.30; float fonte = smoothstep(0.06,0.42, froid*ep*1.25 + (g-0.5)*0.55 + (g3-0.5)*0.12 - (1.0-pa.r)*p.r*0.35);
	float sn = max(fonte*neige_v, p.b*0.9*neige_v*smoothstep(0.1,0.5,froid)) * (1.0-smoothstep(0.35,0.85,raide+(g-0.5)*0.4));
	float cra = 0.0; for (int i=0;i<8;i++){ float l = distance(u,pas_h[i].xy); cra = max(cra, pas_h[i].w*(1.0-smoothstep(pas_h[i].z*0.55,pas_h[i].z,l+(g3-0.5)*1.6))); } sn *= 1.0-cra; c *= 1.0-cra*0.45;
	float ond = br(u*vec2(1.0,0.36)+2.0,0.09); vec3 ns = vec3((g3-0.5)*0.30+(ond-0.5)*0.25,(g-0.5)*0.35,1.0);
	vec3 neige = mix(vec3(0.42,0.50,0.60), vec3(0.66,0.68,0.70), clamp(g*0.7+ond*0.5,0.0,1.0)); float trace = p.r*smoothstep(0.30,0.70,br(u+3.0,0.13)*0.6+g*0.5); neige = mix(neige, vec3(0.27,0.25,0.24), trace*0.72);
	c = mix(c, neige, sn); ro = mix(ro, 0.80, sn); nm = mix(nm, ns, sn*0.85);
	// lac gelé
	float gl = 1.0-p.a; if (gl > 0.02){ vec3 gv = vec3(u*0.045,7.0); vec3 ic = texture(d,gv).rgb*vec3(0.42,0.60,0.68); float tr = smoothstep(0.50,0.66,g2*0.4+ond*0.7); c = mix(c, mix(ic,neige,tr*0.75), gl); ro = mix(ro, mix(0.10,0.8,tr), gl); nm = mix(nm, texture(n,gv).rgb*2.0-1.0, gl*0.6); }
	// terre mouillée là où la neige vient de fondre
	float mou = smoothstep(0.0,0.35,cv)*(1.0-sn)*smoothstep(0.40,0.62,g2+g*0.3); ro = mix(ro, 0.28, mou*0.65*(1.0-raide)); c *= 1.0-mou*0.25;
	float ecl = step(0.985, texture(bruit,u*2.3).r+0.12*sin(dot(VIEW,vec3(31.0,17.0,23.0)))) * sn;
	ALBEDO = c; ROUGHNESS = clamp(ro,0.08,1.0); SPECULAR = 0.4; EMISSION = vec3(0.35,0.40,0.45)*ecl*0.35; AO = mix(pa.r,1.0,sn)*mix(0.8,1.0,g2); AO_LIGHT_AFFECT = 0.25;
	vec3 t = raide > 0.5 ? (abs(wn.x) > abs(wn.z) ? vec3(0,0,1) : vec3(1,0,0)) : vec3(1,0,0); vec3 bt = raide > 0.5 ? vec3(0,1,0) : vec3(0,0,-1);
	NORMAL = normalize((VIEW_MATRIX*vec4(normalize(wn+(t*nm.x+bt*nm.y)*0.9),0.0)).xyz);
}
