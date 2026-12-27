shader_type spatial;
// Sol qui se fend : crevasse noire, lèvres claires, braise au fond qui refroidit. UV.x en mètres, UV.y de part et d'autre
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float avance = 100.0; uniform float vie = 1.0; uniform float chaud = 1.0; uniform float longueur = 60.0; uniform float graine = 0.0; uniform float large = 1.0;
void fragment(){ float x = UV.x; float y = (UV.y-0.5)*2.0; float n = texture(bruit, vec2(x*0.045+graine, 0.2)).r-0.5; float n2 = texture(bruit, vec2(x*0.21+graine, 0.6)).r-0.5; float n3 = texture(bruit, vec2(x*0.7, y*0.6+graine)).r-0.5; float c = y+n*0.50+n2*0.46+n3*0.10; float w = (0.13+0.20*texture(bruit, vec2(x*0.13+graine, 0.9)).r)*large*smoothstep(longueur, longueur*0.55, x)*smoothstep(-0.2,1.5,x)+0.015; float d = abs(c)+n3*0.07;
	// branches
	float b1 = abs(fract(x*0.11+n2*0.5+y*0.62)-0.5)*2.0; float b2 = abs(fract(x*0.085-n*0.7-y*0.75+0.3)-0.5)*2.0; float br = min(b1,b2)+n3*0.10; float bw = 0.055*(1.0-smoothstep(0.2,0.95,abs(y)))*smoothstep(longueur,longueur*0.4,x);
	float cr = max(1.0-smoothstep(w*0.75,w,d), 1.0-smoothstep(bw*0.5,bw,br)); float lev = exp(-max(d-w,0.0)*38.0)*0.20*smoothstep(0.02,0.06,w); float av = 1.0-smoothstep(avance-1.2, avance, x); float fond = (1.0-smoothstep(0.0,w*0.42,d+n3*0.10))*step(0.05,w); float br_ = 0.45+texture(bruit, vec2(x*0.30-TIME*0.05, y*0.8)).r;
	float bord = 1.0-smoothstep(0.82,1.0,abs(y)); float a = cr*0.94*vie*av*bord; ALBEDO = (mix(vec3(0.75,0.10,0.015),vec3(1.0,0.46,0.10),fond*fond)*fond*br_*br_*2.3*chaud + vec3(0.95,0.86,0.70)*lev*chaud*1.1 + vec3(0.012,0.010,0.009)*cr)*vie*av*bord; ALPHA = a; }
