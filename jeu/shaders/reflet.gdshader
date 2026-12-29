shader_type spatial;
// La salle vue dans le reflet : matière simple, et rien de ce qui est sous le sol.
render_mode specular_disabled;
uniform sampler2D alb : source_color, filter_linear_mipmap; uniform vec3 teinte = vec3(1.0); uniform vec3 lueur = vec3(0.0); uniform float mir_y = 0.0; varying float y;
void vertex(){ y = (MODEL_MATRIX*vec4(VERTEX,1.0)).y; vec3 c = COLOR.rgb; COLOR.rgb = mix(pow((c+vec3(0.055))*(1.0/1.055),vec3(2.4)), c*(1.0/12.92), lessThan(c,vec3(0.04045))); }
void fragment(){ if (y < mir_y+0.015) discard; ALBEDO = texture(alb,UV).rgb*COLOR.rgb*teinte; EMISSION = lueur; ROUGHNESS = 1.0; }
