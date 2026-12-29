shader_type spatial;
// Image d'impact : le monde ne tient plus qu'en deux teintes, basalte et os, avec des traits qui fuient le point de choc. Quelques centièmes de seconde.
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D ecran : hint_screen_texture, filter_linear, repeat_disable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec2 but = vec2(0.5); uniform float inv = 0.0; uniform float force = 1.0; uniform float graine = 0.0;
uniform vec3 noir : source_color = vec3(0.043,0.035,0.031); uniform vec3 os : source_color = vec3(0.93,0.89,0.81);
void vertex(){ POSITION = vec4(VERTEX.xy*2.0, 1.0, 1.0); }
void fragment(){
	vec2 asp = vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.0); vec2 v = (SCREEN_UV-but)*asp; float r = length(v); float an = atan(v.y,v.x)/6.2831853;
	float l = dot(texture(ecran, SCREEN_UV).rgb, vec3(0.30,0.55,0.15)); // le seuil suit la lumière de la scène : la silhouette reste lisible de jour comme de nuit
	float m = 0.0; for (int i = 0; i < 10; i++) { m += sqrt(max(dot(texture(ecran, vec2(0.10+0.20*float(i%5), 0.30+0.40*float(i/5))).rgb, vec3(0.30,0.55,0.15)), 0.0)); } m *= 0.1; float seuil = clamp(m*m*0.80, 0.004, 0.6);
	float g = texture(bruit, SCREEN_UV*asp*3.0+graine).r-0.5; float s = smoothstep(seuil*0.72, seuil*1.28, l*(1.0+g*0.35));
	float t = texture(bruit, vec2(an*5.0+graine, 0.31+graine)).r; float t2 = texture(bruit, vec2(an*17.0-graine, 0.77)).r; float tr = smoothstep(0.52, 0.60, t*0.6+t2*0.5+(r-0.66)*0.42)*smoothstep(0.26,0.52,r);
	s = mix(s, 1.0-s, inv); s = mix(s, inv, tr); ALBEDO = mix(noir, os, s); ALPHA = force;
}
