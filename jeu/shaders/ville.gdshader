shader_type spatial;
// Tout le bâti : une matière, huit couches. UV2.x = couche, UV2.y = hasard, COLOR = teinte
#include "res://shaders/chaleur.gdshaderinc"
uniform sampler2DArray d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray a : filter_linear_mipmap, repeat_enable;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
uniform float neige_m = 1.0;
varying vec3 wp; varying vec3 wn; varying flat float ch; varying float cv; varying float al;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX*NORMAL); ch = floor(UV2.x+0.5); cv = chaleur(wp.xz); al = fract(UV2.y*7.31 + fract(dot(floor(MODEL_MATRIX[3].xz),vec2(0.137,0.311)))); }
void fragment(){
	vec3 uv = vec3(UV, ch); vec3 c = texture(d,uv).rgb; vec3 r = texture(a,uv).rgb; vec3 nm = texture(n,uv).rgb;
	float g = texture(bruit, wp.xz*0.05+wp.y*0.021).r; float usure = texture(bruit, vec2(wp.x+wp.z, wp.y)*0.017).r;
	c *= mix(vec3(1.0), COLOR.rgb*COLOR.rgb, 0.85) * mix(0.70,1.18,usure);
	float ro = r.g; float me = r.b;
	// neige sur ce qui regarde le ciel, givre qui coule sur les murs froids
	float froid = 1.0-cv; float q = wn.y + (nm.y-0.5)*0.25 + (g-0.5)*0.5;
	float sn = smoothstep(0.46, 0.62, q) * neige_m * neige_v * mix(0.18, 1.0, froid) ; sn *= smoothstep(0.05,0.22, froid + g*0.35);
	float gi = smoothstep(0.52,0.80, g*0.6+usure*0.7) * froid * 0.55 * neige_m * (1.0-sn);
	c = mix(c, vec3(0.60,0.68,0.74), gi); ro = mix(ro, 0.35, gi*0.6);
	c = mix(c, mix(vec3(0.46,0.54,0.63), vec3(0.68,0.69,0.70), g), sn); ro = mix(ro, 0.86, sn); me *= 1.0-max(sn,gi*0.8);
	EMISSION = vec3(0.0);
	if (ch > 5.5 && ch < 6.5){ // fenêtres : allumées si le foyer brûle, une par une
		float on = smoothstep(al*0.75+0.10, al*0.75+0.22, cv); float vac = 0.86+0.14*sin(TIME*(1.3+al*2.0)+al*40.0);
		vec3 lum = mix(vec3(1.0,0.52,0.18), vec3(1.0,0.72,0.36), al) * dot(texture(d,uv).rgb, vec3(0.45));
		EMISSION = lum * on * vac * mix(1.1, 3.0, nuit_v); c = mix(c*0.25, c*0.5, on); ro = 0.25; me = 0.0;
	}
	ALBEDO = c; ROUGHNESS = clamp(ro,0.12,1.0); METALLIC = me; AO = r.r*mix(0.55,1.0,COLOR.g); AO_LIGHT_AFFECT = 0.3; SPECULAR = 0.4;
	NORMAL_MAP = mix(nm, vec3(0.5,0.5,1.0), sn*0.75); NORMAL_MAP_DEPTH = 1.1;
}
