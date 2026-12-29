shader_type spatial;
// Bouclier d'or d'un monde : maille d'anneaux brisés, visible au bord et aux impacts
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 couleur : source_color = vec3(1.0,0.72,0.34); uniform float force = 1.0; uniform vec3 choc = vec3(0.0,1.0,0.0); uniform float t_choc = 9.0;
varying vec3 o; void vertex(){ o = VERTEX; }
void fragment(){ vec3 n = normalize(o); float f = pow(1.0-abs(dot(NORMAL,VIEW)),4.2); float a = texture(bruit, n.xy*1.6+TIME*0.012).r*texture(bruit, n.zy*1.6-TIME*0.009).r; vec2 p = vec2(atan(n.z,n.x)*6.0, n.y*9.0); p.x += floor(p.y)*0.5; vec2 q = fract(p)-0.5; float r = length(q); float an = (1.0-smoothstep(0.02,0.06,abs(r-0.40)))*step(0.35,abs(atan(q.y,q.x)-floor(p.y)*1.3+3.0*sin(floor(p.x))));
	float d = acos(clamp(dot(n,normalize(choc)),-1.0,1.0)); float on = exp(-pow((d-t_choc*1.6)*7.0,2.0))*exp(-t_choc*2.2)*3.0; float pr = smoothstep(6.0,90.0,length(VERTEX)); on *= mix(0.08,1.0,pr); f *= mix(0.22,1.0,pr); ALBEDO = couleur*(f*(0.22+a*1.5)+an*(f*0.5+on*1.4+0.015)+on*0.22)*force; ALPHA = 1.0; }
