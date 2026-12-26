shader_type spatial;
// Un univers vu du dehors : bulle de ciel, bord nacré
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D ciel : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float vie = 1.0; uniform vec3 bord : source_color = vec3(1.0,0.78,0.42); uniform float graine = 0.0; uniform float lum = 1.0; uniform float flash = 0.0; varying vec3 o;
void vertex(){ o = VERTEX; }
void fragment(){ vec3 N = NORMAL; vec3 R = normalize((INV_VIEW_MATRIX*vec4(refract(-VIEW,N,0.72),0.0)).xyz); vec2 uv = vec2(atan(R.z,R.x)/TAU+graine, acos(clamp(R.y,-1.0,1.0))/PI); vec3 c = texture(ciel,uv).rgb*2.0*lum; float f = pow(1.0-clamp(dot(N,VIEW),0.0,1.0),2.6); float n = texture(bruit,o.xy*0.9+TIME*0.015).r*0.5+texture(bruit,o.zy*0.9-TIME*0.012).r*0.5; float mo = 1.0-smoothstep(vie-0.06,vie+0.06,n*0.8+0.1); float li = exp(-abs(n*0.8+0.1-vie)*30.0)*step(vie,0.99);
	c = c*c*1.5+c*0.35; c = mix(vec3(0.006), c, mo); ALBEDO = c + bord*f*(0.25+1.3*mo) + vec3(0.95,0.88,0.74)*li*2.0 + vec3(1.0,0.9,0.7)*flash; }
