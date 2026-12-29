shader_type spatial;
// Flou de vitesse : l'image file vers le point où l'on va ; le centre et le héros restent nets. N'existe que pendant l'élan.
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D ecran : hint_screen_texture, filter_linear, repeat_disable; uniform vec2 but = vec2(0.5); uniform vec2 net = vec2(0.5); uniform float force = 0.0;
void vertex(){ POSITION = vec4(VERTEX.xy*2.0, 1.0, 1.0); }
void fragment(){
	vec2 asp = vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y, 1.0); vec2 v = SCREEN_UV-but; float r = length(v*asp); float m = force*smoothstep(0.10,0.85,r)*smoothstep(0.14,0.42,length((SCREEN_UV-net)*asp*vec2(1.25,0.75)));
	if (m < 0.02) discard;
	float a = fract(52.9829189*fract(dot(FRAGCOORD.xy, vec2(0.06711056,0.00583715)))); vec3 c = vec3(0.0); for (int i = 0; i < 6; i++) c += texture(ecran, SCREEN_UV - v*m*0.08*((float(i)+a)/6.0)).rgb;
	ALBEDO = c/6.0; ALPHA = smoothstep(0.02,0.12,m);
}
