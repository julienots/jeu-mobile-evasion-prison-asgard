shader_type spatial;
// Un monde : carte calculée sans couture, grain rapproché, fissures de lueur, atmosphère au bord
render_mode cull_back, diffuse_burley;
uniform sampler2D carte : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D relief : filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float rayon = 90.0; uniform float g_moy = 0.28; uniform vec3 teinte : source_color = vec3(1.0); uniform vec3 c_air : source_color = vec3(0.3,0.7,0.6); uniform float air = 0.8; uniform vec3 c_lave : source_color = vec3(1.0,0.45,0.12); uniform float lave = 1.0; uniform float rugo = 0.85;
uniform float fissure = 0.0; uniform vec3 c_fissure : source_color = vec3(1.0,0.72,0.36); uniform vec3 impact = vec3(0.0,1.0,0.0); uniform float impact_r = 0.0; uniform float noirci = 0.0; uniform float coeur = 0.0;
uniform vec4 cic[4]; // cicatrices du rayon : direction + taille
uniform float nuage = 0.0; uniform vec3 c_nuage : source_color = vec3(0.92,0.94,0.95);
uniform float expl = 0.0; uniform float tour = 0.0; uniform vec3 pousse = vec3(0.0);
vec3 rotv(vec3 v, vec3 a, float g){ return v*cos(g)+cross(a,v)*sin(g)+a*dot(a,v)*(1.0-cos(g)); }
varying vec3 o; varying float vd;
void vertex(){ o = vec3(UV.x, UV.y, UV2.x); vd = 0.0;
	if (expl <= 0.0001) { float r0 = length(VERTEX); VERTEX = CUSTOM0.xyz + (VERTEX-CUSTOM0.xyz)*1.006; VERTEX *= r0/max(length(VERTEX),0.0001); } // les fragments se recouvrent : aucune fente, même altitude
	if (expl > 0.0001){ vec3 c = CUSTOM0.xyz; float h = CUSTOM0.w; vec3 ax = normalize(vec3(h-0.5, fract(h*7.13)-0.5, fract(h*13.7)-0.5)+0.001); float g = tour*(0.25+h*0.9); vec3 dir = c + 0.35*(vec3(fract(h*3.7),fract(h*5.3),fract(h*9.1))-0.5); VERTEX = rotv((VERTEX-c)*(1.0-0.06*min(expl,1.0)),ax,g)+c+dir*expl*(0.75+h*0.9)+pousse*expl*(1.0-0.8*clamp(dot(normalize(c),normalize(pousse+0.0001))*-0.5+0.5,0.0,1.0)); NORMAL = rotv(NORMAL,ax,g); }
	vd = length((MODELVIEW_MATRIX*vec4(VERTEX,1.0)).xyz);
}
// couverture nuageuse : bandes étirées, tourbillons, elle glisse lentement sur le monde
float nue(vec3 n){ float a = TIME*0.0035; vec3 q = vec3(n.x*cos(a)-n.z*sin(a), n.y, n.x*sin(a)+n.z*cos(a)); vec2 w = texture(bruit, q.xy*0.31+q.zz*0.23).rg-0.5; vec2 u = vec2(q.x+q.z*0.61, q.y*1.9-q.z*0.47)*0.42+w*0.34; float g = texture(bruit,u).r*0.60+texture(bruit,u*2.7+w*0.5).r*0.27+texture(bruit,u*7.9).r*0.13; return smoothstep(0.60-0.16*nuage, 0.74-0.10*nuage, g+0.05*sin(q.y*9.0+w.x*7.0)); }
vec3 h3(vec3 p){ p = vec3(dot(p,vec3(127.1,311.7,74.7)),dot(p,vec3(269.5,183.3,246.1)),dot(p,vec3(113.5,271.9,124.6))); return fract(sin(p)*43758.5453); }
float veine(vec3 p){ vec3 i = floor(p), f = fract(p); float a = 9.0, b = 9.0; for(int x=-1;x<=1;x++) for(int y=-1;y<=1;y++) for(int z=-1;z<=1;z++){ vec3 g = vec3(float(x),float(y),float(z)); vec3 q = g+h3(i+g)-f; float d = dot(q,q); if (d < a){ b = a; a = d; } else if (d < b) b = d; } return sqrt(b)-sqrt(a); }
void fragment(){
	vec3 n = normalize(o); vec2 uv = vec2(atan(n.z,n.x)/TAU+0.5, acos(clamp(n.y,-1.0,1.0))/PI); vec2 uw = vec2(fract(uv.x+0.5), uv.y); vec2 dx = dFdx(uv), dy = dFdy(uv), ex = dFdx(uw), ey = dFdy(uw); if (dot(ex,ex) < dot(dx,dx)) dx = ex; if (dot(ey,ey) < dot(dy,dy)) dy = ey;
	float dv = length(VERTEX); float tp = 1.0-smoothstep(20.0,110.0,dv); if (tp > 0.01){ vec2 b1 = texture(bruit, (n.xz+n.yy*0.7)*rayon*0.035).rg-0.5; vec2 b2 = texture(bruit, (n.zy+n.xx*0.6)*rayon*0.16).rg-0.5; uv += (b1*0.022+b2*0.009)*tp; }
	vec3 c = textureGrad(carte, uv, dx, dy).rgb*teinte; vec3 m = textureGrad(relief, uv, dx, dy).rgb; float dist = length(VERTEX);
	float pres = 1.0-smoothstep(25.0,170.0,dist); if (pres > 0.01){ vec3 w = pow(abs(n),vec3(4.0)); w /= w.x+w.y+w.z; vec3 q = n*rayon*0.085; vec3 g = texture(grain,q.zy).rgb*w.x+texture(grain,q.xz).rgb*w.y+texture(grain,q.xy).rgb*w.z; float lu = dot(g,vec3(0.33)); c *= mix(1.0, 0.42+0.58*lu/g_moy, pres*0.85); m.xy += (lu-g_moy)*0.10*pres;
		float p2 = 1.0-smoothstep(6.0,48.0,dist); if (p2 > 0.01){ vec3 q2 = q*6.3+0.37; vec3 g2 = texture(grain,q2.zy).rgb*w.x+texture(grain,q2.xz).rgb*w.y+texture(grain,q2.xy).rgb*w.z; float l2 = dot(g2,vec3(0.33)); c *= mix(1.0, 0.30+0.70*l2/g_moy, p2*0.9); c = mix(c, vec3(dot(c,vec3(0.33)))*vec3(0.95,0.90,0.78), 0.25*p2); m.xy += (l2-g_moy)*0.16*p2; } }
	vec3 T = normalize(cross(vec3(0.0,1.0,0.0001), n)); vec3 B = cross(T,n); mat3 mv = MODEL_NORMAL_MATRIX; vec2 k = (m.xy-0.502)*2.0; vec3 N0 = NORMAL; vec3 Tv = normalize(mat3(VIEW_MATRIX)*(mv*T)), Bv = normalize(mat3(VIEW_MATRIX)*(mv*B)); NORMAL = normalize(N0 + (Tv*k.x+Bv*k.y)*1.5);
	float nu = 0.0; if (nuage > 0.0 && expl <= 0.0001){ float hau = smoothstep(35.0,140.0,dist); nu = nue(n)*mix(0.10,0.92,hau)*(1.0-noirci); float om = nue(normalize(n+vec3(0.022,0.016,0.012))); c *= 1.0-0.42*om*hau*(1.0-nu); c = mix(c, c_nuage*mix(0.62,1.0,nu), nu); NORMAL = normalize(mix(NORMAL, N0, nu*0.7)); }
	float cc = 0.0; for(int i=0;i<4;i++){ if (cic[i].w > 0.0){ float d = acos(clamp(dot(n,normalize(cic[i].xyz)),-1.0,1.0)); float br = texture(bruit, n.xy*3.0+n.zz*2.0).r-0.5; cc = max(cc, 1.0-smoothstep(0.55,1.0,d/cic[i].w+br*0.7)); } }
	float fi = 0.0; float chaud = 0.0;
	if (fissure > 0.005){ vec3 w = n*2.6+(texture(bruit,n.xy*0.7).rgb-0.5)*0.7; float v = veine(w); float av = 1.0-smoothstep(impact_r-0.5,impact_r,acos(clamp(dot(n,normalize(impact)),-1.0,1.0))); fi = (1.0-smoothstep(0.015*fissure,0.02+0.075*fissure,v))*av; chaud = exp(-v*(30.0-9.0*fissure))*av*fissure; }
	float em = m.b*lave; ALBEDO = mix(c, vec3(0.012,0.010,0.009), clamp(max(cc*0.92, noirci),0.0,1.0)); ROUGHNESS = rugo; SPECULAR = 0.3;
	EMISSION = c_lave*em*em*2.2*(1.0-noirci)*(1.0-nu*0.75) + c_fissure*(fi*3.0+chaud*0.55) + c_fissure*cc*(1.0-cc)*1.6;
	float fr = pow(1.0-clamp(dot(N0,VIEW),0.0,1.0),3.2); EMISSION += c_air*fr*air*0.10*mix(0.15,1.0,smoothstep(25.0,200.0,dist))*(1.0-noirci);
}
void light(){
	float nl = clamp(dot(NORMAL,LIGHT),0.0,1.0); vec3 lc = LIGHT_COLOR*ATTENUATION*nl/PI; if (!LIGHT_IS_DIRECTIONAL) lc = lc/(1.0+0.7*max(lc.r,max(lc.g,lc.b))); DIFFUSE_LIGHT += lc; float f = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.6); if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += c_air*LIGHT_COLOR*f*air*smoothstep(-0.35,0.6,dot(NORMAL,LIGHT))*0.55*(1.0-noirci)*mix(0.07,1.0,smoothstep(25.0,200.0,vd));
	vec3 H = normalize(VIEW+LIGHT); SPECULAR_LIGHT += LIGHT_COLOR*ATTENUATION*pow(clamp(dot(NORMAL,H),0.0,1.0),28.0)*(1.0-ROUGHNESS)*0.9;
}
