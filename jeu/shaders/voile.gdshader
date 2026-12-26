shader_type spatial;
// Lueur noire tissée : crinière, cape, pagne. Noir plein, bords qui s'effilochent et brûlent en os.
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float apparition = 1.0; uniform float force = 1.0; uniform float contour = 0.0; uniform vec3 vent = vec3(0.0);
uniform vec3 c_os : source_color = vec3(0.93,0.87,0.74);
varying vec2 st; varying float id; varying float sg;
void vertex(){
	st = UV; id = COLOR.r; sg = COLOR.g; float t = 1.0-UV.y; st.y = t; float k = t*t;
	float a = TIME*(1.7+id*0.9)+id*40.0; vec3 o = vec3(sin(a+t*4.0), sin(a*0.7+t*3.0)*0.35, cos(a*0.83+t*5.0))*0.040*k*(0.5+sg);
	VERTEX += o + vent*k*(0.35+0.65*id)*mix(0.45,1.0,sg);
}
void fragment(){
	float t = st.y; float n = texture(bruit, vec2(st.x*0.16+id*3.0, t*0.42-TIME*0.10)).r; float n2 = texture(bruit, vec2(st.x*0.42+id*7.0, t*1.05-TIME*0.22)).r;
	float b = min(st.x,1.0-st.x)*2.0; float mord = (n*0.62+n2*0.38); float s = b*0.9 + (1.0-t)*0.75 - mord*1.05*smoothstep(0.05,0.9,t) - 0.02 - (1.0-apparition)*1.7;
	float ws = fwidth(s); if (s < 0.0) discard;
	float bord = (1.0-smoothstep(0.0,0.16,s))*smoothstep(0.10,0.45,t)*(1.0-smoothstep(0.12,0.55,ws/0.16)); float fil = pow(abs(sin(st.x*17.0+id*20.0+n*3.0)),6.0);
	// chaque mèche est bombée : un côté accroche la lumière, l'autre reste noir
	vec3 T = dFdx(VERTEX)*dFdy(st.y) - dFdy(VERTEX)*dFdx(st.y); float lt = length(T); vec3 N = NORMAL; if (lt > 1e-9) N = normalize(N + T/lt*(st.x-0.5)*1.9); NORMAL = N;
	float loin = smoothstep(3.0,9.0,length(VERTEX)); float brin = 0.60+0.28*sin(st.x*23.0+id*31.0+n*17.0)+0.22*sin(st.x*9.0-id*17.0+n2*13.0);
	ALBEDO = vec3(0.05,0.043,0.037)+vec3(0.10,0.086,0.070)*brin*brin*(1.0-t*0.45)*(1.0+1.6*contour); ROUGHNESS = 0.8;
	vec3 vh = normalize((VIEW_MATRIX*vec4(0.0,1.0,0.0,0.0)).xyz); float fr = pow(1.0-clamp(abs(dot(N,VIEW)),0.0,1.0),2.0); float haut = 0.5+0.5*dot(N,vh);
	EMISSION = c_os*(bord*mix(0.60,0.10,loin)*force + (fr*(0.16+0.48*haut)+0.08*haut)*(0.12+0.88*brin*brin)) + c_os*contour*(bord*0.42*loin + pow(fr,1.3)*0.55*(0.35+0.65*brin*brin));
}
