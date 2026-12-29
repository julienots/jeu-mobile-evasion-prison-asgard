shader_type spatial;
// poussière d'étoiles autour de la caméra : points au repos, traits quand on tombe vite. Tout se calcule ici.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 vel = vec3(0.0); uniform float boite = 90.0; uniform vec3 couleur : source_color = vec3(1.0,0.92,0.78); uniform float force = 1.0; varying float al;
void vertex(){
	vec3 b = MODEL_MATRIX[3].xyz; vec3 c = INV_VIEW_MATRIX[3].xyz; vec3 r = mod(b-c, vec3(boite))-boite*0.5; float d = length(r); vec3 p = c+r; float v = length(vel); vec3 dir = v > 1.0 ? vel/v : vec3(0.0,1.0,0.0);
	float L = clamp(v*0.030,0.0,9.0); vec3 vue = normalize(r); vec3 lat = cross(dir,vue); lat = length(lat) > 0.001 ? normalize(lat) : INV_VIEW_MATRIX[0].xyz; float w = 0.022+d*0.0011; vec3 wp = v > 6.0 ? p+lat*VERTEX.x*w*2.0+dir*VERTEX.y*(w*2.0+L) : p+INV_VIEW_MATRIX[0].xyz*VERTEX.x*w*2.0+INV_VIEW_MATRIX[1].xyz*VERTEX.y*w*2.0;
	al = smoothstep(2.0,9.0,d)*(1.0-smoothstep(boite*0.30,boite*0.5,d))*(0.35+0.65*fract(b.x*7.31))*mix(0.55,1.0,clamp(v/90.0,0.0,1.0)); VERTEX = (inverse(MODEL_MATRIX)*vec4(wp,1.0)).xyz; }
void fragment(){ vec2 p = UV*2.0-1.0; float a = (1.0-smoothstep(0.0,1.0,abs(p.x)))*(1.0-smoothstep(0.2,1.0,abs(p.y))); ALBEDO = couleur*a*al*force; ALPHA = 1.0; }
