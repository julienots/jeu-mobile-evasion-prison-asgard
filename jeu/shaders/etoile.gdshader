shader_type spatial;
// Surface d'étoile : cellules de convection, taches sombres, bord brûlant
render_mode unshaded, fog_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float force = 1.0; uniform float blanc = 0.0;
varying vec3 o;
void vertex(){ o = VERTEX; }
float h3(vec3 p){ p = fract(p*vec3(0.1031,0.1030,0.0973)); p += dot(p, p.yxz+33.33); return fract((p.x+p.y)*p.z); }
float vn(vec3 p){ vec3 i = floor(p); vec3 f = fract(p); f = f*f*(3.0-2.0*f); return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z); }
float tri(vec3 p, vec3 n){ p = p*7.0+20.0; return vn(p)*0.55+vn(p*2.1)*0.30+vn(p*4.3)*0.15; }
void fragment(){
	vec3 n = normalize(o); float t = TIME*0.03; float a = tri(o*0.55+vec3(t,0.0,-t), n); float b = tri(o*1.7+vec3(-t*2.0,a*0.35,t), n); float c = tri(o*5.0+vec3(t*3.0,b*0.25,0.0), n);
	float g = smoothstep(0.22,0.85,a*0.45+b*0.40+c*0.30); float f = pow(1.0-abs(dot(NORMAL,VIEW)),2.2);
	vec3 k = mix(vec3(0.55,0.07,0.01), vec3(1.0,0.40,0.07), g); k = mix(k, vec3(1.0,0.86,0.55), smoothstep(0.55,0.95,g)); float tache = (1.0-smoothstep(0.18,0.30,a*0.7+b*0.3)); k *= 1.0-tache*0.75;
	k = mix(k, vec3(1.0,0.90,0.70)*(0.85+0.15*g), blanc);
	ALBEDO = (k*(0.75+g*1.5) + vec3(1.0,0.55,0.18)*f*1.6)*force;
}
