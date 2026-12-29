shader_type spatial;
// traits de lumière tirés par les vaisseaux et les ailés (instances étirées le long de Z)
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 couleur : source_color = vec3(1.0,0.66,0.24);
void vertex(){ vec3 c = MODEL_MATRIX[3].xyz; vec3 z = MODEL_MATRIX[2].xyz; float L = length(z); vec3 d = z/max(L,0.001); float w = length(MODEL_MATRIX[0].xyz); vec3 v = normalize(c-INV_VIEW_MATRIX[3].xyz); vec3 lat = normalize(cross(d,v)+vec3(0.0001)); float bout = abs(dot(d,v)); vec3 p = c+lat*VERTEX.x*w+d*VERTEX.y*L+normalize(cross(lat,v))*VERTEX.y*w*bout; VERTEX = (inverse(MODEL_MATRIX)*vec4(p,1.0)).xyz; }
void fragment(){ vec2 p = UV*2.0-1.0; float r = length(vec2(p.x, max(0.0,abs(p.y)-0.2)*1.25)); float c = 1.0-smoothstep(0.0,0.34,r); float h = exp(-r*3.6)*(1.0-smoothstep(0.75,1.0,r)); ALBEDO = vec3(1.0,0.93,0.78)*c*1.7+couleur*h*1.5; ALPHA = 1.0; }
