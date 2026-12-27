shader_type spatial;
render_mode cull_back;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec3 teinte : source_color = vec3(1.0);
uniform float pierre = 0.0;        // 1 = bleu de l'orm est le masque de fissures, 0 = métal
uniform float lueur = 0.0;         // intensité de la lueur noire dans les fissures
uniform float poussiere = 0.0;     // couche de givre et de poussière (réveil)
uniform float flash = 0.0;         // impact
uniform float dissol = 0.0;        // mort : se défait en lumière
uniform vec3 c_lueur : source_color = vec3(0.93, 0.87, 0.74);
uniform float lisere = 0.35;
uniform vec3 c_lisere : source_color = vec3(0.75, 0.66, 0.48);
uniform float chute = 0.0;          // 0 = pierre entière, 1 = tout est tombé (carte des plaques)
uniform sampler2D plaques : hint_default_white, filter_nearest;
uniform float apparition = 1.0;    // armure qui se condense
uniform float brillance = 0.0;     // gravures de la vraie forme
// seconde lecture, à grande échelle : fin_a = pierre (rv normale, b hauteur) ; fin_b = trame (rv normale), b rayures
uniform sampler2D fin_a : filter_linear_mipmap, repeat_enable;
uniform sampler2D fin_b : filter_linear_mipmap, repeat_enable;
uniform float vernis = 1.0; uniform float detail = 0.0;        // 0 = qualité Légère : une seule lecture
uniform float maille = 14.0;       // répétitions du détail sur la carte
uniform float mineral = 0.0;       // 1 = peau de pierre polie (vraie forme), givre
varying vec3 op;
float h(vec3 p){ p = fract(p*0.3183099+0.1); p *= 17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float vn(vec3 x){ vec3 i=floor(x), f=fract(x); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){ op = VERTEX; }
void fragment(){
	vec3 a = texture(alb, UV).rgb * teinte; vec3 o = texture(orm, UV).rgb;
	if (chute > 0.001) { float od = texture(plaques, UV).r; if (od < chute*1.04) discard; EMISSION += c_lueur*(1.0-smoothstep(chute*1.04, chute*1.04+0.05, od))*0.4*step(chute,0.995); }
	if (apparition < 0.999) { float ap = vn(op*22.0)*0.7+vn(op*60.0)*0.3; if (ap > apparition*1.05) discard; EMISSION += c_lueur*smoothstep(apparition*1.05-0.12, apparition*1.05, ap)*2.0; }
	float ck = o.b * pierre; float n = 0.0;
	if (poussiere > 0.001 || dissol > 0.001) n = vn(op*14.0)*0.6 + vn(op*41.0)*0.4;
	if (dissol > 0.001) { if (n < dissol*1.1) discard; EMISSION += vec3(1.0,0.72,0.3)*(1.0-smoothstep(dissol*1.1, dissol*1.1+0.10, n))*3.0; }
	vec3 wn = (INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz;
	// poussière minérale : tombée d'en haut, elle tient sur ce qui regarde le ciel et dans les creux ; flancs et dessous restent de basalte
	float ciel = smoothstep(0.25,0.90,wn.y+(n-0.5)*0.55); float du = poussiere*clamp(ciel*(0.55+0.60*n) + (1.0-o.r)*0.55*smoothstep(-0.35,0.35,wn.y) + 0.10*n, 0.0, 0.92); vec3 c_du = vec3(0.205,0.176,0.140)*(0.80+0.40*n); a *= 1.0-0.42*poussiere*pierre;  // 0.36 à 0.46 à l'œil
	float met = o.b*(1.0-pierre)*step(brillance,0.001); float roche = max(pierre, mineral); vec3 nm = texture(nrm, UV).rgb; float ro = o.g; float ao = o.r; float usure = 0.0; float grain = 1.0;
	if (detail > 0.5) {
		vec3 fa = texture(fin_a, UV*maille).rgb; du *= 0.72+0.56*(1.0-fa.b); grain = 0.72+0.56*fa.b; vec3 fb = texture(fin_b, UV*maille*1.25).rgb; float tis = (1.0-roche)*(1.0-met); vec2 dn = vec2(0.0);
		// pierre : grain, creux poussiéreux, arêtes que l'usure a blanchies
		dn += (fa.rg*2.0-1.0)*mix(0.0, 0.55+0.45*pierre, roche); float hf = fa.b-0.5; a *= 1.0+hf*mix(0.0, 1.05-0.35*mineral, roche);
		usure = smoothstep(0.62,0.86,fa.b)*pierre*(1.0-smoothstep(0.2,0.6,ck)); a = mix(a, a*1.45+vec3(0.030,0.027,0.022), usure*0.55); ro -= roche*(smoothstep(0.55,0.9,fa.b)*0.20 + mineral*0.05);
		float creux = pierre*(1.0-ao)*smoothstep(0.55,0.25,fa.b)*(0.35+0.65*clamp(wn.y,0.0,1.0)); a = mix(a, vec3(0.30,0.27,0.225), creux*0.45);
		// étoffe et cuir : la trame se voit de près
		dn += (fb.rg*2.0-1.0)*tis*0.75; a *= 1.0+(fb.r+fb.g-1.0)*0.45*tis;
		// métal : martelage, rayures plus claires et plus lisses, ternissure dans les creux
		dn += (fa.rg*2.0-1.0)*met*0.16; float ray = fb.b; ro = mix(ro, clamp(ro*0.86+(fa.b-0.5)*0.26-ray*0.10+(1.0-ao)*0.35, 0.16, 0.95), met); a = mix(a, a*(0.62+0.38*smoothstep(0.25,0.8,ao))*(1.0+ray*0.35), met);
		nm.rg = clamp(nm.rg + dn*0.5, 0.0, 1.0);
	} else ro = mix(ro, ro*0.92, met);
	a *= 1.0-0.26*smoothstep(0.45,0.85,dot(a,vec3(0.3,0.59,0.11)))*(1.0-met);  // les étoffes blanches gardent leurs plis au soleil
	a *= 1.0+0.35*mineral*step(0.001,brillance); EMISSION += a*0.055*ao;  // jamais noir plein à contre-jour
	ALBEDO = mix(a, c_du*grain, du);
	ROUGHNESS = mix(ro, 0.95, du); METALLIC = met*(1.0-du); SPECULAR = mix(0.5, 0.28, (1.0-roche)*(1.0-met)); AO = ao; AO_LIGHT_AFFECT = 0.40;
	NORMAL_MAP = nm; NORMAL_MAP_DEPTH = 1.0;
	if (detail > 0.5 && vernis > 0.01){ // vernis : une seconde peau lisse sur la pierre polie et le métal, absente des creux et de la poussière
		float v = vernis*max(mineral, met)*smoothstep(0.35,0.80,ao)*(1.0-du)*(0.55+0.45*smoothstep(0.35,0.70,grain)); CLEARCOAT = v*0.85; CLEARCOAT_ROUGHNESS = 0.22; ROUGHNESS = mix(ROUGHNESS, min(ROUGHNESS,0.34), v*0.75); SPECULAR = mix(SPECULAR, 0.65, v); }
	if (brillance > 0.001) { // gravures : la lumière affleure par places, cœur vif et bords qui s'éteignent
		float g = smoothstep(0.30,0.95,o.b); float vie = detail > 0.5 ? 0.30+1.10*smoothstep(0.30,0.72,texture(fin_a, UV*maille*0.21+vec2(0.0,TIME*0.006)).b) : 0.8; EMISSION += c_lueur*(g*g*0.85+o.b*0.10)*vie*brillance*(0.80+0.20*sin(TIME*1.8+op.y*5.0)); ALBEDO *= 1.0-0.55*smoothstep(0.02,0.30,o.b)*(1.0-g); }
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW),0.0,1.0), 4.0);
	float pls = 0.65 + 0.35*sin(TIME*2.1 + op.y*7.0);
	EMISSION += c_lueur * smoothstep(0.55,0.95,ck) * lueur * pls * (1.0-du) + c_lisere*fr*lisere*o.r*(0.55+0.45*step(0.5,1.0-roche)) + vec3(1.0,0.9,0.7)*flash*(0.16+0.95*pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),1.6));
}
