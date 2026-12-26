shader_type spatial;
// rai de lumière, onde de choc
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 couleur : source_color = vec3(1.0,0.78,0.42); uniform float force = 0.5; uniform float mode = 0.0; uniform sampler2D bruit : filter_linear, repeat_enable; uniform float t = 0.0;
void fragment(){ float n = texture(bruit, UV*vec2(2.0,0.6)+vec2(TIME*0.01,TIME*0.02)).r;
	if (mode < 0.5){ float a = (1.0-UV.y)*smoothstep(0.0,0.35,UV.x)*(1.0-smoothstep(0.65,1.0,UV.x))*smoothstep(0.0,0.06,UV.y); ALBEDO = couleur*(0.45+n*0.9)*a*force; ALPHA = 1.0; }
	else { vec2 p = UV*2.0-1.0; float r = length(p); float w = 0.16; float a = smoothstep(t-w,t,r)*(1.0-smoothstep(t,t+0.025,r)); float an = texture(bruit, p/max(r,0.001)*0.42+vec2(0.3,r*0.35)).r; ALBEDO = couleur*(0.5+an*1.6)*a*force*(0.35+an); ALPHA = 1.0; } }
