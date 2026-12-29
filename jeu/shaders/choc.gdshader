shader_type spatial;
// sphère de choc : bord brûlant et bulle de vide. mode 1 : la Fin, tout devient noir à l'intérieur
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 couleur : source_color = vec3(1.0,0.86,0.62); uniform float force = 1.0; uniform float vide = 0.0; uniform float finesse = 3.0; varying vec3 o;
void vertex(){ o = VERTEX; }
void fragment(){ vec3 n = normalize(o); float f = pow(1.0-abs(dot(NORMAL,VIEW)),finesse); float a = texture(bruit,n.xy*1.4+TIME*0.05).r*0.5+texture(bruit,n.zy*1.4-TIME*0.04).r*0.5; float e = f*(0.35+a*1.5)*force; float k = vide*force*(0.55+0.45*(1.0-f)); ALBEDO = mix(couleur*e*2.4, vec3(0.0), clamp(k-e*1.2,0.0,1.0)); ALPHA = clamp(e+k,0.0,1.0); }
