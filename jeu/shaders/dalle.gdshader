shader_type spatial;
// Pierre taillée des intérieurs : même rendu que la matière d'origine, plus l'eau qui suinte au sol et le marbre poli, qui reflètent la salle.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic; uniform sampler2D arm : filter_linear_mipmap_anisotropic; uniform sampler2D bruit : filter_linear_mipmap; uniform sampler2D miroir : filter_linear, repeat_disable;
uniform mat4 mir_vp; uniform float mir_y = 0.0; uniform float mir = 0.0; uniform vec3 mir_c = vec3(0.02); uniform float eau = 1.0; uniform float poli = 0.0;
vec3 lin(vec3 c){ return c*(c*(c*0.305306+0.682171)+0.012523); }
varying vec3 wp; varying float wy;
void vertex(){
	wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wy = normalize(mat3(MODEL_MATRIX)*NORMAL).y; vec3 c = COLOR.rgb; COLOR.rgb = mix(pow((c+vec3(0.055))*(1.0/1.055),vec3(2.4)), c*(1.0/12.92), lessThan(c,vec3(0.04045)));
}
void fragment(){
	vec3 c = texture(alb,UV).rgb*COLOR.rgb; vec3 a = texture(arm,UV).rgb; vec3 n = texture(nrm,UV).rgb; float ro = a.g; float force = 1.15; vec3 em = vec3(0.0); float seul = 0.0;
	if (wy > 0.80 && eau+poli > 0.01){
		float ok = 1.0-smoothstep(0.10,0.34,abs(wp.y-mir_y)); float g = texture(bruit,wp.xz*0.085).r*0.62+texture(bruit,wp.zx*0.31+0.4).r*0.38; float cr = g+(0.6-a.r)*0.22;
		float fl = smoothstep(0.520,0.565,cr)*eau*ok; float hum = smoothstep(0.40,0.53,cr)*eau*mix(0.4,1.0,ok); c *= 1.0-0.28*hum; ro = mix(ro,0.38,hum*0.6); ro = mix(ro,0.12,fl); ro = mix(ro, ro*0.45, poli); force *= (1.0-0.93*fl)*(1.0-0.55*poli); 
		float ref = max(max(fl,hum*0.16),poli*(0.45+0.55*(1.0-smoothstep(0.35,0.75,a.g))));
		if (ref > 0.02){ vec3 vu = normalize(CAMERA_POSITION_WORLD-wp); float F = mix(0.16,1.0,pow(1.0-clamp(vu.y,0.0,1.0),2.4)); vec3 R = mir_c*0.5; float k = mir*ok;
			if (k > 0.01){ vec4 e = mir_vp*vec4(wp.x,mir_y,wp.z,1.0); vec2 s = e.xy/max(e.w,0.01)*0.5+0.5+(n.xy-0.5)*mix(0.045,0.004,fl); vec2 b = smoothstep(vec2(0.0),vec2(0.04),s)*smoothstep(vec2(0.0),vec2(0.04),1.0-s); R = mix(R,lin(texture(miroir,vec2(s.x,1.0-s.y)).rgb),k*b.x*b.y*step(0.01,e.w)); }
			em = R*F*ref*2.2; seul = max(max(fl,hum*0.5),poli)*0.72; c *= 1.0-F*ref*0.7; }
	}
	ALBEDO = c; ROUGHNESS = ro; METALLIC = a.b; SPECULAR = 0.5; NORMAL_MAP = n; NORMAL_MAP_DEPTH = force; AO = a.r; AO_LIGHT_AFFECT = 0.3; EMISSION = em; RADIANCE = vec4(vec3(0.0),seul); // le miroir remplace le reflet du ciel, il ne s'y ajoute pas
}
