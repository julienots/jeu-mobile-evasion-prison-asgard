shader_type spatial;
// colonne de lumière des juges / barrière de l'arène
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D bruit : filter_linear, repeat_enable; uniform float force = 1.0; uniform float mur = 0.0; uniform vec3 couleur : source_color = vec3(1.0,0.72,0.34);
void fragment(){ float y = 1.0-UV.y*2.0; vec2 u = vec2(UV.x*(mur > 0.5 ? 9.0 : 2.0), UV.y*(mur > 0.5 ? 1.2 : 5.0)); float n = texture(bruit, u+vec2(TIME*0.02, TIME*0.10)).r*texture(bruit, u*0.5+vec2(-TIME*0.015, TIME*0.05)).r;
	float f = abs(dot(NORMAL, VIEW)); float a = mur > 0.5 ? (0.25+n*2.2)*smoothstep(0.0,0.5,UV.y*2.0)*(0.35+0.65*(1.0-f)) : smoothstep(0.0,0.9,f)*(0.35+n*1.3)*smoothstep(0.0,0.35,UV.y*2.0);
	ALBEDO = couleur*a*force; ALPHA = 1.0; }
