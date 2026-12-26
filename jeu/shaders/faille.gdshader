shader_type spatial;
// Faille entre deux univers : déchirure qui laisse voir l'autre ciel, bords d'os brûlants
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D ciel : source_color, filter_linear, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float ouverture = 1.0; uniform vec3 bord : source_color = vec3(0.95,0.88,0.74); uniform float lum = 1.5;
varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec2 p = UV*2.0-1.0; float n = texture(bruit, vec2(p.y*0.55, TIME*0.02)).r-0.5; float n2 = texture(bruit, vec2(p.y*2.3+0.4, TIME*0.05+p.x*0.3)).r-0.5; float n3 = texture(bruit, vec2(p.y*7.0, p.x*2.0)).r-0.5; float w = ouverture*0.46*pow(max(0.0,1.0-p.y*p.y),0.8)*(0.75+n*0.9+n2*0.5); float x = abs(p.x+n*0.45*(1.0-p.y*p.y)+n2*0.10)+n3*0.045; float s = w-x;
	vec3 d = normalize(wp-CAMERA_POSITION_WORLD); vec2 uv = vec2(atan(d.z,d.x)/TAU+0.37, acos(clamp(d.y,-1.0,1.0))/PI); vec3 c = textureLod(ciel, uv+vec2(n2,n3)*0.02, 0.0).rgb*lum; float dedans = smoothstep(0.0,0.03,s); float fil = exp(-abs(s)*26.0)*smoothstep(0.0,0.12,w); float hal = exp(-max(-s,0.0)*7.0)*0.38*smoothstep(0.0,0.10,w)*(0.6+n2);
	ALBEDO = mix(bord*1.7, c, dedans*(1.0-fil*0.8)); ALPHA = clamp(dedans+fil+hal,0.0,1.0)*smoothstep(1.0,0.86,length(p*vec2(0.8,1.0))); }
