shader_type spatial;
// Anneau brisé : basalte usé, filet d'or serti au milieu, lueur aux cassures
render_mode cull_disabled;
uniform sampler2D fin_a : filter_linear_mipmap, repeat_enable; uniform float a = 1.0;
void fragment(){
	if (a < 0.02) discard;
	vec3 f = texture(fin_a, UV*vec2(1.0,1.6)).rgb; vec3 g = texture(fin_a, UV*vec2(3.1,4.7)).rgb; float h = f.b*0.65+g.b*0.35;
	float o = smoothstep(0.88,0.97,COLOR.r-(1.0-h)*0.10); vec3 pierre = mix(vec3(0.030,0.026,0.022), vec3(0.185,0.160,0.130), smoothstep(0.28,0.80,h));
	ALBEDO = mix(pierre, vec3(0.50,0.37,0.17)*(0.55+0.7*h), o); METALLIC = o; ROUGHNESS = mix(0.78-0.25*smoothstep(0.6,0.9,h), 0.30+0.25*(1.0-h), o);
	NORMAL_MAP = vec3((f.rg*0.6+g.rg*0.4), 1.0); NORMAL_MAP_DEPTH = mix(1.3,0.4,o);
	EMISSION = vec3(0.93,0.80,0.56)*a*(o*0.10 + COLOR.g*COLOR.g*smoothstep(0.62,0.35,h)*0.9);
}
