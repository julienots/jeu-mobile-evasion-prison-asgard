shader_type spatial;
// Une seule passe pour deux effets, donc une seule lecture de la profondeur : ombres de contact et rayons du soleil.
// Ombres : paires de points symétriques, au pixel près. Un plan reste exactement neutre, donc ni moiré ni grain au loin
render_mode unshaded, blend_premul_alpha, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform highp sampler2D prof : hint_depth_texture, filter_nearest, repeat_disable;
uniform float rayon = 0.9; uniform float force = 1.0; uniform float loin = 70.0; uniform int paires = 4;
uniform vec3 astre = vec3(0.0); uniform vec3 c_rai = vec3(1.0,0.72,0.42); uniform int pas = 12; // astre : place à l'écran, force
uniform vec3 ombre = vec3(0.010, 0.012, 0.018);
void vertex(){ POSITION = vec4(VERTEX.xy*2.0, 1.0, 1.0); }
highp float dist(highp ivec2 p, highp mat4 ip, ivec2 t){ highp float d = texelFetch(prof, clamp(p, ivec2(0), t-1), 0).r; highp vec2 q = ip[2].zw*(d*2.0-1.0) + ip[3].zw; return -q.x/q.y; }
void fragment(){
	ivec2 t = textureSize(prof, 0); highp ivec2 p = ivec2(FRAGCOORD.xy); highp float z = dist(p, INV_PROJECTION_MATRIX, t); float o = 0.0;
	if (z < loin && paires > 0){
		highp float px = rayon * PROJECTION_MATRIX[1][1] * 0.5 * float(t.y) / z; float net = smoothstep(9.0, 30.0, px); px = clamp(px, 2.0, float(t.y)*0.16);
		highp float a = fract(52.9829189*fract(dot(FRAGCOORD.xy, vec2(0.06711056,0.00583715)))); float n = float(paires); highp float iz = 1.0/z;
		for (int i = 0; i < paires; i++){
			float r = (float(i)+0.35+0.65*a)/n; float an = (float(i)*2.399 + a*3.1416); highp ivec2 e = ivec2(round(vec2(cos(an), sin(an))*max(px*r, 1.0)));
			highp float za = dist(p+e, INV_PROJECTION_MATRIX, t); highp float zb = dist(p-e, INV_PROJECTION_MATRIX, t);
			// l'inverse de la distance est linéaire sur un plan
			highp float ca = (1.0/za-iz)*z*z; highp float cb = (1.0/zb-iz)*z*z; float cr = rayon*max(r, 0.45);
			float creux = (ca+cb)*0.5/cr; float v = (1.0-smoothstep(1.0, 3.2, ca/rayon))*(1.0-smoothstep(1.0, 3.2, cb/rayon));
			o += clamp(creux-0.06, 0.0, 1.0)*v;
		}
		o = clamp(o/n*1.9*force, 0.0, 1.0)*(1.0-smoothstep(loin*0.5, loin, z))*net;
	}
	vec3 rai = vec3(0.0);
	if (astre.z > 0.004){
		// on remonte vers le soleil : chaque morceau de ciel croisé laisse passer la lumière, chaque tour la coupe
		vec2 uv = FRAGCOORD.xy/vec2(t); vec2 v = astre.xy-uv; float dd = length(v*vec2(float(t.x)/float(t.y),1.0)); float f = astre.z*exp(-dd*1.9);
		if (f > 0.006){ float a = fract(52.9829189*fract(dot(FRAGCOORD.xy, vec2(0.06711056,0.00583715)))); float s = 0.0; float w = 0.0; float n = float(pas); v *= min(1.0, 0.62/max(dd,0.001));
			for (int i = 0; i < pas; i++){ float k = (float(i)+a)/n; vec2 q = uv+v*k; float po = 1.0-0.6*k; w += po; if (q.x < 0.0 || q.x > 1.0 || q.y < 0.0 || q.y > 1.0) s += po*0.6; else s += po*step(texelFetch(prof, ivec2(q*vec2(t)), 0).r, 0.00006); }
			rai = c_rai*f*(s/w)*mix(0.42,0.80,smoothstep(loin*0.5,loin*5.0,z)); }
	}
	float al = o*0.72; ALBEDO = ombre*al + rai; ALPHA = al;
}
