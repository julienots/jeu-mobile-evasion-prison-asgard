shader_type spatial;
// auréole d'un juge : cercle fendu, second cercle fin, rayons inégaux
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 couleur : source_color = vec3(1.0,0.74,0.36); uniform float force = 1.0; uniform float fente = 0.32; uniform float rayons = 24.0;
void fragment(){ vec2 p = UV*2.0-1.0; float r = length(p); float a = atan(p.x,-p.y); float aa = abs(a); float w = fwidth(r)+0.001; float o = smoothstep(fente,fente+0.03,PI-aa);
	float c1 = (1.0-smoothstep(0.012,0.012+w*1.5,abs(r-0.60)))*o; float c2 = (1.0-smoothstep(0.004,0.004+w*1.5,abs(r-0.70)))*o*0.8; float g = exp(-abs(r-0.60)*17.0)*0.30*o;
	float k = a/TAU*rayons; float i = floor(k+0.5); float da = abs(k-i)/rayons*TAU*r; float h = fract(sin(i*12.9898)*43758.5); float l = 0.76+0.20*h*h+0.04; float ry = (1.0-smoothstep(0.0,0.006+w,da-0.010*(1.0-smoothstep(0.72,l,r))))*smoothstep(0.715,0.725,r)*(1.0-smoothstep(l-0.03,l,r))*o;
	ALBEDO = couleur*(c1*1.7+c2*1.1+g+ry*1.0)*force; ALPHA = 1.0; }
