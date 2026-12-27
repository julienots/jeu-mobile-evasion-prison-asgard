shader_type spatial;
// Cape, pagne et crinière du héros : étoffe usée (trame, plis cuits, bords effilochés) et cheveux en mèches à reflet étiré.
// COLOR = groupe (0 cape, .5 crinière, 1 pagne), u, t (0 attache, 1 bout), hasard. « dec » : décalages calculés par etoffe.gd (repère du squelette).
render_mode cull_disabled;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D nrm : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D fin_b : filter_linear_mipmap, repeat_enable;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float apparition = 1.0; uniform float force = 1.0; uniform float contour = 0.0; uniform float detail = 1.0;
uniform float vif = 0.0;                 // vitesse de l'air ressentie, 0..1 : claquements
uniform vec3 vent = vec3(0.0);           // lu par etoffe.gd
uniform vec3 dec[42];
uniform vec3 c_os : source_color = vec3(0.93,0.87,0.74);
varying float grp; varying float bout; varying float id; varying vec3 v_t; varying vec3 v_d; varying float v_ch;
vec4 cr(float f){ float a=f*f, b=a*f; return vec4(-0.5*b+a-0.5*f, 1.5*b-2.5*a+1.0, -1.5*b+2.0*a+0.5*f, 0.5*b-0.5*a); }
vec3 cap(int r, int c){ if (r < 0) return -dec[5+clamp(c,0,4)]; return dec[min(r,4)*5+clamp(c,0,4)]; }
vec3 lig(int r, float u){ float x=clamp(u,0.0,1.0)*4.0; int c=min(int(x),3); vec4 w=cr(x-float(c)); return cap(r,c-1)*w.x+cap(r,c)*w.y+cap(r,c+1)*w.z+cap(r,c+2)*w.w; }
vec3 dcape(float u, float t){ float y=clamp(t,0.0,1.0)*4.0; int r=min(int(y),3); vec4 w=cr(y-float(r)); return lig(r-1,u)*w.x+lig(r,u)*w.y+lig(r+1,u)*w.z+lig(min(r+2,4),u)*w.w; }
vec3 dcrin(float u, float t){ float x=clamp(u,0.0,1.0)*2.0; int c=min(int(x),1); float fx=x-float(c); float y=clamp(t,0.0,1.0)*3.0; int r=min(int(y),2); float fy=y-float(r); fy=fy*fy*(3.0-2.0*fy)*0.5+fy*0.5;
	vec3 a = r==0 ? vec3(0.0) : mix(dec[25+(r-1)*3+c],dec[25+(r-1)*3+c+1],fx); vec3 b = mix(dec[25+r*3+c],dec[25+r*3+c+1],fx); return mix(a,b,fy); }
vec3 dpagne(float u, float t){ float x=fract(u)*8.0; int c=int(x)%8; float f=x-float(int(x)); f=f*f*(3.0-2.0*f); return mix(dec[34+c],dec[34+(c+1)%8],f)*t*(0.45+0.55*t); }
void vertex(){
	grp = COLOR.r; bout = COLOR.b; id = COLOR.a; float u = COLOR.g; float t = COLOR.b; vec3 T0 = TANGENT; vec3 D0 = BINORMAL;
	if (grp < 0.25) {
		vec3 o = dcape(u,t); float e = 0.02; vec3 du = (dcape(u+e,t)-dcape(u-e,t))/(2.0*e); vec3 dt = (dcape(u,t+e)-dcape(u,t-e))/(2.0*e);
		float ph = TIME*(3.0+7.0*vif)-t*9.0; float am = t*t*(0.004+0.034*vif); float c1 = cos(ph+u*8.0), c2 = sin(ph*0.73-u*13.0); o += NORMAL*am*(c1+0.7*c2); dt += NORMAL*am*9.0*(sin(ph+u*8.0)-0.51*cos(ph*0.73-u*13.0)); du += NORMAL*am*(-8.0*sin(ph+u*8.0)-9.1*cos(ph*0.73-u*13.0));
		VERTEX += o; vec3 A = T0*0.75+du; vec3 R = -D0; vec3 B = R*1.27+dt; vec3 N = normalize(cross(A,B))*sign(dot(cross(T0,R),NORMAL)); NORMAL = N; T0 = normalize(A-N*dot(A,N));
	} else if (grp < 0.75) {
		float a = TIME*(1.3+id*0.9+5.0*vif)+id*40.0; VERTEX += dcrin(u,t) + vec3(sin(a+t*4.0), sin(a*0.7+t*3.0)*0.35, cos(a*0.83+t*5.0))*t*t*(0.012+0.030*vif)*(0.5+id);
	} else {
		float a = TIME*(1.6+4.0*vif)+u*19.0; VERTEX += dpagne(u,t) + NORMAL*sin(a-t*4.0)*t*t*(0.006+0.022*vif);
	}
	TANGENT = T0;
}
void fragment(){
	vec4 c = texture(alb, UV); bool crin = grp > 0.25 && grp < 0.75; vec3 m = texture(nrm, UV).rgb;
	float ny = crin ? 0.0 : m.y*2.0-1.0; float nx = m.x*2.0-1.0;
	vec2 px = UV*vec2(textureSize(alb,0)); float lod = max(0.0, 0.5*log2(max(dot(dFdx(px),dFdx(px)),dot(dFdy(px),dFdy(px)))));
	if (c.a*(1.0+(crin ? 0.22 : 0.05)*lod) < 0.42) discard;
	float n = texture(bruit, UV*vec2(3.0,3.0)+id).r;
	if (apparition < 0.999) { float ap = n*0.65+bout*0.35; if (ap > apparition*1.05) discard; EMISSION += c_os*smoothstep(apparition*1.05-0.08, apparition*1.05, ap)*1.4; }
	// repère : T vers +u, D vers le bout
	vec3 N = normalize(NORMAL); vec3 T = normalize(TANGENT - N*dot(TANGENT,N)); vec3 D = cross(N,T); vec3 Dv = -(dFdx(VERTEX)*dFdy(UV.y)-dFdy(VERTEX)*dFdx(UV.y))*sign(dFdx(UV.x)*dFdy(UV.y)-dFdy(UV.x)*dFdx(UV.y));
	Dv = (dFdy(VERTEX)*dFdx(UV.x)-dFdx(VERTEX)*dFdy(UV.x))*sign(dFdx(UV.x)*dFdy(UV.y)-dFdy(UV.x)*dFdx(UV.y)); if (dot(D,Dv) < 0.0) D = -D;
	vec3 a = mix(vec3(dot(c.rgb,vec3(0.3,0.59,0.11))), c.rgb, crin ? 0.80 : 0.72)*(crin ? 0.80 : 1.28)+vec3(0.010,0.0095,0.009);
	if (!crin && detail > 0.5) { vec3 f = texture(fin_b, UV*vec2(5.5,11.0)*2.0).rgb; float k = 1.0-smoothstep(1.0,3.2,lod); nx += (f.x*2.0-1.0)*0.75*k; ny += (f.y*2.0-1.0)*0.75*k; a *= 1.0+(f.x+f.y-1.0)*0.5*k; }
	float nz = sqrt(max(0.06, 1.0-nx*nx-ny*ny)); N = normalize(T*nx + D*ny + N*nz); NORMAL = N;
	float o = m.b; v_ch = crin ? 1.0 : 0.0; v_t = D; if (crin) v_d = vec3(id-0.5, (m.b-0.6), 0.0); else v_d = vec3(0.0);
	ALBEDO = a*mix(0.55,1.0,o); ROUGHNESS = crin ? 0.62 : 0.93; SPECULAR = crin ? 0.35 : 0.18; AO = o; AO_LIGHT_AFFECT = 0.45; METALLIC = 0.0;
	float fr = 1.0-clamp(abs(dot(N,VIEW)),0.0,1.0); float fr2 = fr*fr*fr;
	EMISSION += a*(0.10+0.30*fr2)*(0.4+0.6*o);                                                       // duvet : jamais noir plein
	EMISSION += c_os*(force-1.0)*smoothstep(0.55,1.0,bout)*(0.04+0.22*n*n)*o;                // lueur au bout des fils quand le souffle monte
	EMISSION += c_os*contour*(0.03*fr+0.38*fr2)*(0.4+0.6*o);
}
void light(){
	float nl = dot(NORMAL,LIGHT); vec3 L = LIGHT_COLOR*ATTENUATION/PI;
	if (v_ch > 0.5) {
		float tl = dot(v_t,LIGHT); float sl = sqrt(max(0.0,1.0-tl*tl)); DIFFUSE_LIGHT += L*(0.45*sl*smoothstep(-0.55,0.6,nl)+0.55*clamp(nl,0.0,1.0));
		vec3 H = normalize(LIGHT+VIEW); vec3 t1 = normalize(v_t+NORMAL*(0.10+v_d.x*0.22+v_d.y*0.20)); vec3 t2 = normalize(v_t+NORMAL*(-0.16+v_d.x*0.22-v_d.y*0.25)); float a1 = dot(t1,H), a2 = dot(t2,H); float vis = smoothstep(-0.25,0.35,nl);
		SPECULAR_LIGHT += L*vis*(pow(max(0.0,1.0-a1*a1),60.0)*vec3(0.95,0.84,0.70)*0.13 + pow(max(0.0,1.0-a2*a2),14.0)*0.75*ALBEDO);
	} else {
		float w = clamp((nl+0.22)/1.22,0.0,1.0); float tr = clamp(-nl,0.0,1.0)*0.16; DIFFUSE_LIGHT += L*(w*w*0.5+w*0.5+tr);
		vec3 H = normalize(LIGHT+VIEW); float vh = clamp(1.0-abs(dot(NORMAL,VIEW)),0.0,1.0); SPECULAR_LIGHT += L*w*vh*vh*vh*0.10;                        // velours d'une laine usée
	}
}
