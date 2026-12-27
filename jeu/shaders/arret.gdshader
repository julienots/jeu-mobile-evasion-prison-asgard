shader_type spatial;
// L'Arrêt : la couleur quitte le monde, sauf l'or et la braise. Une onde ouvre, une onde referme.
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D ecran : hint_screen_texture, filter_linear, repeat_disable; uniform vec2 but = vec2(0.5); uniform float r = 0.0; uniform float force = 1.0;
void vertex(){ POSITION = vec4(VERTEX.xy*2.0, 1.0, 1.0); }
void fragment(){
	vec2 asp = vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.0); vec2 v = (SCREEN_UV-but)*asp; float d = length(v); float b = d-r; float an = exp(-b*b*420.0)*step(r,2.35);
	vec3 c = texture(ecran, SCREEN_UV - normalize(v+0.0001)*an*0.035/asp).rgb; float l = dot(c, vec3(0.30,0.56,0.14)); float ch = smoothstep(0.62, 1.0, l)*0.45 + smoothstep(3.4, 6.0, c.r/(c.g+0.02))*0.8;   // seuls restent le cœur des soleils et la braise
	vec3 g = l*vec3(0.90,1.0,1.10); g = mix(g, smoothstep(vec3(0.0),vec3(1.0),g*1.12), 0.55)*(1.0-0.42*smoothstep(0.45,1.15,length((SCREEN_UV-0.5)*asp)));
	vec3 o = mix(g, c*1.05, clamp(ch,0.0,1.0)); float dd = 1.0-smoothstep(r-0.03, r+0.01, d); ALBEDO = mix(c, o, dd) + vec3(0.95,0.88,0.74)*an*0.55; ALPHA = force;
}
