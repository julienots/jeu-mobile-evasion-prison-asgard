shader_type spatial;
// Rayon noir : âme de vide, gaine d'os qui tourne
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float force = 1.0; uniform float vide = 1.0; uniform float trainee = 0.0; uniform float longueur = 60.0; uniform vec3 c_os : source_color = vec3(0.95,0.88,0.74);
void fragment(){ float v = abs(UV.y-0.5)*2.0; float l = UV.x*longueur; float n = texture(bruit, vec2(l*0.035-TIME*3.4, UV.y*0.35)).r; float n2 = texture(bruit, vec2(l*0.09-TIME*6.5, UV.y*0.9+0.3)).r; float k = v+(n-0.5)*0.42+(n2-0.5)*0.22; float noir = 1.0-smoothstep(0.30,0.40,k); float g = exp(-abs(k-0.42)*13.0); float h = exp(-k*3.4)*0.45*(0.5+n); float b = smoothstep(0.0,0.02,UV.x); float fin = 1.0-smoothstep(0.93,1.0,UV.x)*0.6;
	ALBEDO = mix(c_os*(g*2.4+h*0.9), mix(vec3(1.0,0.93,0.78)*1.8, vec3(0.0), vide), noir*(1.0-g*0.8)); ALPHA = clamp(noir+g+h,0.0,1.0)*force*b*fin*(1.0-smoothstep(0.85,1.0,v))*mix(1.0, pow(1.0-UV.x,1.6)*(0.35+0.9*n)*smoothstep(3.0,14.0,length(VERTEX))*0.85, trainee); }
