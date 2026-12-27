// Tout le bâti : une matière, onze couches (0 basalte 1 marbre 2 ardoise 3 bois 4 or 5 pavé 6 vitrail 7 glace 8 moellons 9 enduit 10 pierre de taille), 11 neige en volume, 12 glaçon.
// UV2.x = couche, UV2.y = hasard, COLOR.rgb = teinte et ombre propre, 1-COLOR.a = ruissellement sous les appuis et les avancées
#include "res://shaders/chaleur.gdshaderinc"
uniform sampler2DArray d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray a : filter_linear_mipmap, repeat_enable;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform sampler2D nei : filter_linear_mipmap_anisotropic, repeat_enable; // RG pente, B hauteur, A cristaux : la même neige que sol3
uniform float neige_m = 1.0; uniform float mir_g = -999.0;
varying vec3 wp; varying vec3 wn; varying flat float ch; varying float cv; varying float al; varying float haut;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX*NORMAL); ch = floor(UV2.x+0.5); cv = chaleur(wp.xz); haut = wp.y-o.y;
	if ((CAMERA_VISIBLE_LAYERS & 131072u) != 0u){ float y = mir_g; if (wp.y < y){ VERTEX.y += (y-wp.y)/max(length(MODEL_MATRIX[1].xyz),0.01); } }
	al = fract(UV2.y*7.31 + fract(dot(floor(o.xz),vec2(0.137,0.311))));
	// la neige en volume rentre sous la toiture quand la ville chauffe, les glaçons s'amincissent
	if (ch > 10.5){ float fo = 1.0-clamp(neige_m*neige_v*(1.0-chaleur(o.xz))*1.25, 0.0, 1.0); if (fo > 0.96) VERTEX = vec3(0.0); else if (ch < 11.5) VERTEX -= NORMAL*0.45*fo; else VERTEX -= vec3(NORMAL.x, 0.0, NORMAL.z)*UV.x*1.2*fo; }
}
void fragment(){
	float vol = step(10.5, ch); float gla = step(11.5, ch); float mur = 1.0-smoothstep(0.35, 0.65, abs(wn.y)); float froid = 1.0-cv; float nv = neige_m*neige_v*mix(0.18, 1.0, froid);
	float loin = length(VERTEX); float g = texture(bruit, wp.xz*0.05+wp.y*0.021).r; float usure = texture(bruit, vec2(wp.x+wp.z, wp.y)*0.017).r; float toi = (ch > 1.5 && ch < 2.5) ? 1.0 : 0.0; float coul = (1.0-COLOR.a)*(1.0-vol)*(1.0-toi);
	// l'enduit est tombé par plaques : le mur de pierre reparaît, surtout en bas
	float L = min(ch, 10.0); float bord = 0.0;
	if (ch > 8.5 && ch < 9.5){ float k = texture(bruit, UV*0.21+al*3.0).r*0.72+texture(bruit, UV*0.93+al).r*0.28+0.13*smoothstep(1.9,0.2,haut)+0.05*coul-0.665; L = k > 0.0 ? 10.0 : 9.0; bord = smoothstep(0.035,0.0,abs(k-0.006)); }
	vec3 uv = vec3(UV, L); vec3 c = vec3(0.6); vec3 r = vec3(1.0,0.85,0.0); vec3 nm = vec3(0.5,0.5,1.0); if (vol < 0.5){ c = texture(d,uv).rgb; r = texture(a,uv).rgb; if (loin < 90.0) nm = texture(n,uv).rgb; } vec3 texture_brute = c;
	// grain fin : même couche relue plus serrée, seulement de près
	float pr = smoothstep(PRES, 2.5, -VERTEX.z)*(1.0-vol);
	if (pr > 0.01 && (ch < 5.5 || ch > 6.5)){ vec3 u2 = vec3(UV*vec2(3.7,4.3)+0.37, 0.0); if (L > 2.5 && L < 3.5) u2 = vec3(UV*vec2(4.3,2.7)+0.37, L); vec3 n2 = texture(n,u2).rgb; float d2 = texture(d,u2).g; float mo = textureLod(d, vec3(0.5,0.5,u2.z), 9.0).g; nm.xy += (n2.xy-0.5)*0.34*pr; c *= 1.0+clamp((d2-mo)/max(mo,0.04), -0.6, 0.9)*0.30*pr; }
	vec3 c0 = texture_brute; c *= mix(vec3(1.0), COLOR.rgb*COLOR.rgb, 0.85) * mix(0.80,1.20,usure); if (ch > 7.5 && ch < 10.5) c *= 1.12; float ro = r.g; float me = r.b; float occ = r.r*(1.0-bord*0.55); c *= 1.0-bord*0.35;
	// pied de mur sale et mouillé, coulures sous les appuis
	float fil = 0.45; if (mur > 0.02 && vol < 0.5 && loin < 120.0) fil = texture(bruit, vec2(UV.x*1.7+al, UV.y*0.075)).r*0.6+texture(bruit, vec2(UV.x*5.1, UV.y*0.19+al)).r*0.4;
	float pied = mur*smoothstep(1.7, 0.0, haut-g*1.1)*(1.0-vol); c *= mix(vec3(1.0), vec3(0.55,0.49,0.42), pied*0.62); ro = mix(ro, 0.40, pied*0.55);
	float cou = mur*smoothstep(0.40, 0.66, fil+coul*0.16)*(coul*0.80+0.07)*(1.0-vol); c *= mix(vec3(1.0), vec3(0.42,0.395,0.37), cou); ro = mix(ro, 0.46, cou*0.6);
	// neige : ce qui regarde le ciel, plus le côté du vent ; elle s'accroche aux joints et s'entasse au pied
	float f2 = texture(bruit, wp.xz*0.43+wp.y*0.29).r; float q = wn.y + (g-0.5)*0.46 + (f2-0.5)*0.20 + dot(wn.xz, vec2(-0.75,0.5))*0.11 + (0.75-r.r)*0.10*step(L,2.5);
	// même relief et même couleur que la neige du sol, en coordonnées du monde ; s'efface sur les pentes raides
	float plan = smoothstep(0.30, 0.75, wn.y); float pres = 1.0-smoothstep(14.0,60.0,loin); vec4 na = vec4(0.5); vec4 nb_ = vec4(0.5); vec2 pt = vec2(0.0); float hn = 0.5;
	if (wn.y > 0.28 && nv > 0.02 && loin < 160.0){ vec2 u = wp.xz; if (pres > 0.01) na = texture(nei, u*0.31); nb_ = texture(nei, mat2(vec2(0.799,0.602),vec2(-0.602,0.799))*u*0.071+0.37); hn = mix(nb_.b, na.b, 0.45); pt = ((na.rg*2.0-1.0)*pres*2.3+(mat2(vec2(0.799,-0.602),vec2(0.602,0.799))*(nb_.rg*2.0-1.0))*2.2)*plan; }
	// grandes surfaces plates : balayées par le vent, le bois ou la pierre reparaît par endroits et dans les creux
	q += plan*((ch > 2.5 && ch < 3.5) || (ch > 4.5 && ch < 5.5) || (ch > 0.5 && ch < 1.5) ? (g-0.5)*1.15+(hn-0.5)*0.95+(f2-0.5)*0.25 : (hn-0.5)*0.30);
	float sn = smoothstep(0.42, 0.64, q); sn = max(sn, mur*smoothstep(0.30, 0.0, haut-0.03-0.5*max(g*0.6+f2*0.4-0.42, 0.0))*0.95); sn = max(sn, toi*smoothstep(0.44, 0.60, 1.0-COLOR.a+(f2-0.5)*0.35+(g-0.5)*0.35)); sn *= nv; sn *= smoothstep(0.05,0.22, froid + g*0.35)*(1.0-vol);
	float gi = smoothstep(0.52,0.92, g*0.45+usure*0.5+f2*0.25)*froid*0.36*neige_m*neige_v*(1.0-sn)*(1.0-vol);
	gi *= (L > 2.5 && L < 3.5) ? 0.35 : 1.0; float ice = cou*froid*neige_v*smoothstep(0.42,0.70,f2)*0.5; ice *= (L > 2.5 && L < 3.5) ? 0.30 : 1.0; gi = max(gi, ice);
	c = mix(c, vec3(0.50,0.58,0.64), gi); ro = mix(ro, mix(0.42,0.16,ice), gi*0.8);
	vec3 cn = mix(vec3(0.44,0.52,0.61), vec3(0.70,0.72,0.74), clamp(g*0.55+f2*0.45+0.1,0.0,1.0)); cn = mix(cn, mix(vec3(0.45,0.52,0.61), vec3(0.72,0.74,0.76), clamp(hn*1.15-0.08+(g-0.5)*0.35,0.0,1.0))*mix(1.0, 0.80+0.36*na.b, pres), plan);
	float bsn = smoothstep(0.02,0.35,sn)*(1.0-smoothstep(0.55,0.98,sn))*pres*plan; c = mix(c, cn*(1.0-bsn*0.28), sn); ro = mix(ro, 0.86, sn); me *= 1.0-max(sn,gi*0.8); occ = mix(occ, 1.0, sn*0.7);
	vec3 em = vec3(0.0); float sp = 0.4; vec3 nf = mix(nm, vec3(0.5,0.5,1.0), sn*0.80);
	if (vol > 0.5){
		float cre = texture(bruit, wp.xz*0.9+wp.y*0.6).r; c = mix(vec3(0.46,0.54,0.63), vec3(0.74,0.76,0.78), clamp(0.25+0.45*f2+0.4*wn.y,0.0,1.0))*mix(0.70,1.0,COLOR.g); c = mix(c, cn*mix(0.80,1.0,COLOR.g), plan); ro = 0.84; me = 0.0; occ = 1.0; nf = vec3(0.5+(f2-0.5)*0.30*(1.0-plan), 0.5+(cre-0.5)*0.30*(1.0-plan), 1.0);
		if (gla > 0.5){ float nr = pow(1.0-abs(dot(NORMAL,VIEW)), 2.0); c = mix(vec3(0.34,0.46,0.52), vec3(0.70,0.80,0.84), nr); ro = 0.10; sp = 0.75; nf = vec3(0.5+(cre-0.5)*0.5, 0.5, 1.0); em = c*0.03; }
	}
	else if (ch > 5.5 && ch < 6.5){
		// vitrail : plombs devant, pièce sombre en retrait, ciel reflété, givre sur le tour ; allumé si le foyer brûle, un par un
		float on = smoothstep(al*0.75+0.10, al*0.75+0.22, cv); float vac = 0.86+0.14*sin(TIME*(1.3+al*2.0)+al*40.0); vec3 vt = vec3(dot(VIEW,TANGENT), dot(VIEW,BINORMAL), max(dot(VIEW,NORMAL),0.22)); vec2 f = fract(UV);
		float pl = smoothstep(0.15,0.45,r.b); vec3 ver = c0; vec2 pu = f-vec2(vt.x,-vt.y)/vt.z*0.09; float rd = length((pu-0.5)*vec2(1.0,0.9)); float pi_ = loin < 45.0 ? texture(bruit, pu*0.55+al*5.0).r : 0.5; float fd = smoothstep(0.44,0.26,rd);
		vec3 dedans = mix(vec3(0.105,0.088,0.070), vec3(0.010,0.012,0.016), fd)*(0.45+1.1*pi_)*mix(vec3(1.0), ver*1.7, 0.6);
		vec3 rn = normalize(NORMAL+TANGENT*((nm.x-0.5)*0.35+(ver.b-0.55)*0.22)+BINORMAL*((nm.y-0.5)*0.35+(ver.g-0.7)*0.25)); vec3 R = (INV_VIEW_MATRIX*vec4(reflect(-VIEW,rn),0.0)).xyz;
		vec3 ciel = mix(mix(vec3(0.62,0.66,0.70), vec3(0.24,0.36,0.52), clamp(R.y,0.0,1.0)), mix(vec3(0.13,0.17,0.22), vec3(0.030,0.058,0.105), clamp(R.y*1.4,0.0,1.0))+vec3(0.0,0.06,0.045)*texture(bruit,R.xz*0.4).r, nuit_v); ciel *= smoothstep(-0.25,0.10,R.y)*0.85+0.15;
		float fr = 0.18+0.82*pow(1.0-clamp(dot(rn,VIEW),0.0,1.0),4.0); float br_ = length(f-0.5); float gv = smoothstep(0.38,0.56,br_+(f2-0.5)*0.22+(f.y-0.5)*0.16)*froid*neige_v*0.75;
		vec3 lum = mix(vec3(1.0,0.50,0.17), vec3(1.0,0.70,0.34), al)*dot(ver, vec3(0.45))*(0.55+0.75*fd*(0.6+0.8*pi_)+0.25*smoothstep(0.4,0.8,f.y));
		em = (lum*on*vac*mix(1.1,3.0,nuit_v)*(1.0-pl*0.9) + ciel*fr*(1.0-pl)*(1.0-gv)*mix(1.0,0.4,on)*0.9 + dedans*(1.0-on)*(1.0-pl)*mix(0.55,0.16,nuit_v))*(1.0-0.6*gv);
		c = mix(ver*mix(0.07,0.30,on), vec3(0.075,0.070,0.066), pl); c = mix(c, vec3(0.52,0.60,0.66), gv); ro = mix(mix(0.12,0.6,pl), 0.7, gv); me = pl*0.4; sp = 0.6; nf = mix(vec3(0.5,0.5,1.0), nm, 0.6);
	}
	float npn = max(sn, vol*(1.0-gla));
	if (npn > 0.01 && wn.y > 0.28){
		NORMAL = normalize(NORMAL+(VIEW_MATRIX*vec4(pt.x,0.0,-pt.y,0.0)).xyz*0.9*npn);
		em += vec3(0.55,0.62,0.70)*smoothstep(0.55,1.0, na.a*(0.5+0.5*sin(dot(VIEW,vec3(61.0,47.0,53.0))+na.b*40.0)))*npn*plan*(1.0-smoothstep(5.0,16.0,loin))*mix(0.9,0.45,nuit_v);
	}
	ALBEDO = c; ROUGHNESS = clamp(ro,0.08,1.0); METALLIC = me; AO = occ*mix(0.55,1.0,COLOR.g); AO_LIGHT_AFFECT = 0.3; SPECULAR = sp; EMISSION = em;
	NORMAL_MAP = nf; NORMAL_MAP_DEPTH = 1.15;
}
