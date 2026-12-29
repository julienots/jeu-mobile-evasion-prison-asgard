shader_type spatial;
// Étoile éteinte qui retombe : tête blanche, corps de braise, queue de suie. UV.x : 0 tête, 1 queue
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float force = 1.0; uniform float graine = 0.0;
void fragment(){ float v = abs(UV.y-0.5)*2.0; float x = UV.x; float n = texture(bruit, vec2(x*0.9-TIME*2.6+graine, UV.y*0.45+graine)).r; float n2 = texture(bruit, vec2(x*2.6-TIME*5.0, UV.y*1.1+graine)).r; float tete = sqrt(clamp(x/0.13,0.0,1.0)); float w = mix(0.92,0.30,x)*mix(0.95,0.45+0.95*n,smoothstep(0.08,0.35,x))*tete; float k = v/max(w,0.01); float f = (1.0-smoothstep(0.35,1.0,k))*(1.0-smoothstep(0.05,0.75+n2*0.3,x)); float co = (1.0-smoothstep(0.0,0.55,k))*(1.0-smoothstep(0.05,0.34,x));
	float su = (1.0-smoothstep(0.5,1.1,k+n2*0.3))*smoothstep(0.10,0.45,x)*(1.0-smoothstep(0.72,1.0,x)); vec3 feu = mix(vec3(1.0,0.20,0.03), vec3(1.0,0.66,0.26), f*f)*f*2.2 + vec3(1.0,0.94,0.82)*co*3.4; ALBEDO = (feu + vec3(0.016,0.013,0.011)*su)*force; ALPHA = clamp(su*0.72*(1.0-f),0.0,1.0)*force*(1.0-smoothstep(0.92,1.0,v)); }
