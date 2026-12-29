shader_type spatial;
// Cassure d'un monde : roche sombre qui s'embrase vers le centre
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 c_feu : source_color = vec3(1.0,0.45,0.12); uniform float chaleur = 1.0;
uniform float expl = 0.0; uniform float tour = 0.0; uniform vec3 pousse = vec3(0.0);
vec3 rotv(vec3 v, vec3 a, float g){ return v*cos(g)+cross(a,v)*sin(g)+a*dot(a,v)*(1.0-cos(g)); }
varying vec3 o; void vertex(){ o = vec3(UV.x, UV.y, UV2.x);
	if (expl > 0.0001){ vec3 c = CUSTOM0.xyz; float h = CUSTOM0.w; vec3 ax = normalize(vec3(h-0.5, fract(h*7.13)-0.5, fract(h*13.7)-0.5)+0.001); float g = tour*(0.25+h*0.9); vec3 dir = c + 0.35*(vec3(fract(h*3.7),fract(h*5.3),fract(h*9.1))-0.5); VERTEX = rotv((VERTEX-c)*(1.0-0.06*min(expl,1.0)),ax,g)+c+dir*expl*(0.75+h*0.9)+pousse*expl*(1.0-0.8*clamp(dot(normalize(c),normalize(pousse+0.0001))*-0.5+0.5,0.0,1.0)); NORMAL = rotv(NORMAL,ax,g); }
}
void fragment(){ float r = length(o); vec3 w = abs(normalize(o)); float a = texture(bruit,o.xy*1.1).r*0.5+texture(bruit,o.zy*1.1+0.3).r*0.5; float b = texture(bruit,o.xz*3.3).r*0.5+texture(bruit,o.yz*3.3+0.7).r*0.5; float v = 1.0-smoothstep(0.0,0.11,abs(a-0.5+(b-0.5)*0.35)); float g = 1.0-smoothstep(0.12,0.98,r+(a-0.5)*0.7);
	ALBEDO = mix(vec3(0.05,0.042,0.036),vec3(0.13,0.10,0.08),b)*(0.6+0.6*a); ROUGHNESS = 0.95; float e = g*g*3.4+v*(0.25+g*2.2)+g*0.3; EMISSION = mix(c_feu, vec3(1.0,0.86,0.6), clamp(g*1.1-0.25,0.0,1.0))*e*chaleur; }
