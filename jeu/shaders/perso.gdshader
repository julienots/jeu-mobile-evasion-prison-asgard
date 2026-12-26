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
	float du = poussiere * smoothstep(0.25, 0.75, n*0.7 + wn.y*0.35 + 0.15) ;
	ALBEDO = mix(a, vec3(0.42,0.40,0.36)*(0.75+0.5*n), du*0.85);
	ROUGHNESS = mix(o.g, 0.95, du); METALLIC = o.b*(1.0-pierre)*step(brillance,0.001); AO = o.r; EMISSION += c_lueur*o.b*brillance*(0.75+0.25*sin(TIME*1.8+op.y*5.0)); AO_LIGHT_AFFECT = 0.35;
	NORMAL_MAP = texture(nrm, UV).rgb; NORMAL_MAP_DEPTH = 1.0;
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW),0.0,1.0), 4.0);
	float pls = 0.65 + 0.35*sin(TIME*2.1 + op.y*7.0);
	EMISSION += c_lueur * smoothstep(0.55,0.95,ck) * lueur * pls * (1.0-du) + c_lisere*fr*lisere*o.r + vec3(1.0,0.9,0.7)*flash*(0.16+0.95*pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),1.6));
}
