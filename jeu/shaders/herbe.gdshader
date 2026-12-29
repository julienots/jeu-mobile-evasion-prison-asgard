shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D alb : source_color, filter_linear_mipmap; uniform vec3 heros = vec3(9999.0); uniform vec3 teinte : source_color = vec3(1.0);
varying float ht; varying float va;
void vertex(){
	vec3 o = MODEL_MATRIX[3].xyz; float s = COLOR.r; ht = s; va = fract(sin(dot(o.xz,vec2(12.98,78.2)))*43758.5);
	float w = sin(TIME*1.5 + o.x*0.16 + o.z*0.11)*0.5 + sin(TIME*3.7 + o.x*0.7 + va*6.0)*0.22 + 0.25; 
	vec3 dv = vec3(w*0.30, -abs(w)*0.05, w*0.17)*s*s; vec3 ec = o-heros; float l = length(ec.xz); if (abs(ec.y) < 3.0) dv += vec3(normalize(ec.xz+0.001).x, -0.7, normalize(ec.xz+0.001).y)*(1.0-smoothstep(0.3,1.9,l))*0.75*s;
	VERTEX += (inverse(mat3(MODEL_MATRIX))*dv); NORMAL = normalize(inverse(mat3(MODEL_MATRIX))*vec3(0.0,1.0,0.0));
}
void fragment(){ vec4 c = texture(alb, UV); if (c.a < 0.42) discard; ALBEDO = mix(vec3(dot(c.rgb,vec3(0.33))),c.rgb,0.7)*teinte*mix(0.38,1.22,ht)*mix(0.72,1.2,va); ROUGHNESS = 0.95; BACKLIGHT = vec3(0.24,0.18,0.10)*ht; }
