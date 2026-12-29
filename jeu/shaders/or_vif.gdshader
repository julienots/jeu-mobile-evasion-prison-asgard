shader_type spatial;
// ailes et armes de lumière
render_mode cull_disabled; uniform vec3 couleur : source_color = vec3(1.0,0.72,0.34); uniform float force = 1.0; uniform float dissol = 0.0;
void fragment(){ float f = pow(1.0-abs(dot(NORMAL,VIEW)),1.6); ALBEDO = couleur*0.5; METALLIC = 0.7; ROUGHNESS = 0.3; EMISSION = couleur*(0.10+f*0.9)*force*COLOR.r; if (fract(sin(dot(floor(FRAGCOORD.xy*0.5),vec2(12.9898,78.233)))*43758.5) < dissol) discard; }
