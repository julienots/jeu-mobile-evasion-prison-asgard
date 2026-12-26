shader_type spatial;
// cristal : coeur clair, arêtes vives, reflet du ciel
uniform vec3 teinte : source_color = vec3(0.45,0.78,0.66); uniform float eclat = 1.0; varying vec3 o; void vertex(){ o = VERTEX; }
void fragment(){ float f = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.2); ALBEDO = teinte*(0.10+0.35*COLOR.r); METALLIC = 0.55; ROUGHNESS = 0.08; SPECULAR = 0.8; EMISSION = teinte*(f*1.25+0.05+0.42*smoothstep(4.0,14.0,o.y))*eclat*COLOR.r; }
