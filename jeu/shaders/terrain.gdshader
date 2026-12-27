shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D sol_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D sol_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D sol_a : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D pave_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pave_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D pave_a : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D falaise_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D falaise_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D falaise_a : hint_default_white, filter_linear_mipmap, repeat_enable;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){
	vec2 u = wp.xz; float raide = 1.0-smoothstep(0.62,0.80,wn.y);
	float grand = texture(sol_d, u*0.013).g; float mo = texture(sol_d, u*0.05).r;
	vec3 s = texture(sol_d, u*0.24).rgb; s *= mix(0.62, 1.30, clamp(grand*1.7,0.0,1.0)); float lu = dot(s, vec3(0.33)); s = mix(vec3(lu), s, 0.62); s *= vec3(0.78,0.78,0.74); float mousse = smoothstep(0.42,0.60, texture(sol_d, u*0.021+0.3).r*0.65+mo*0.35); s = mix(s, vec3(lu)*vec3(0.44,0.52,0.36), mousse*0.8);
	float loin = length(VERTEX); vec2 ur = mat2(vec2(0.799,0.602),vec2(-0.602,0.799))*u; float lo = smoothstep(22.0,90.0,loin)*0.7; float pres = 1.0-smoothstep(6.0,22.0,loin);
	s *= mix(1.0, 0.62+0.95*texture(sol_d, ur*0.93).g, pres);
	vec3 p = mix(texture(pave_d, u*0.22).rgb, texture(pave_d, ur*0.063).rgb, lo); float ph = texture(pave_a, u*0.22).r; p = mix(vec3(dot(p,vec3(0.33))), p, 0.62)*mix(0.52,0.98,clamp(grand*1.5,0.0,1.0))*mix(1.0, 0.70+0.75*texture(falaise_d, ur*1.3).g, pres);
	vec2 fu = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy; vec3 f = texture(falaise_d, fu*0.11).rgb * mix(0.55,1.15,texture(falaise_d, fu*0.021).g*1.4); f = mix(vec3(dot(f,vec3(0.33))), f, 0.55)*0.85*mix(1.0, 0.62+0.95*texture(falaise_d, fu.yx*0.63).g, pres);
	float g = smoothstep(0.35,0.62, COLOR.g + (ph-0.6)*0.35); float b = max(smoothstep(0.35,0.6,COLOR.b), raide);
	vec3 c = mix(mix(s,p,g), f, b); ALBEDO = c * mix(0.45,1.0,COLOR.r);
	vec3 a = mix(mix(texture(sol_a,u*0.24).rgb, texture(pave_a,u*0.22).rgb, g), texture(falaise_a, fu*0.11).rgb, b);
	ROUGHNESS = clamp(a.g+0.08,0.4,1.0); AO = a.r*COLOR.r; AO_LIGHT_AFFECT = 0.35; SPECULAR = 0.35;
	vec3 nm = mix(mix(texture(sol_n,u*0.24).rgb, texture(pave_n,u*0.22).rgb, g), texture(falaise_n, fu*0.11).rgb, b)*2.0-1.0;
	vec3 t = b > 0.5 ? (abs(wn.x) > abs(wn.z) ? vec3(0,0,1) : vec3(1,0,0)) : vec3(1,0,0); vec3 bt = b > 0.5 ? vec3(0,1,0) : vec3(0,0,-1);
	vec3 n2 = normalize(wn + (t*nm.x + bt*nm.y)*1.1); NORMAL = normalize((VIEW_MATRIX*vec4(n2,0.0)).xyz);
}
