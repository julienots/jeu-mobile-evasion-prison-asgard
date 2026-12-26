shader_type spatial;
// Foule : chaque sommet lit sa position dans une texture (une ligne = une image). INSTANCE_CUSTOM = ligne0, nombre d'images, images/s, phase (0..1)
render_mode cull_disabled;
uniform highp sampler2D pos : filter_nearest, repeat_disable;
uniform sampler2D nrm : filter_nearest, repeat_disable;
uniform sampler2D alb : source_color, filter_linear_mipmap;
uniform float temps = -1.0;       // >= 0 : temps imposé (essais, films)
uniform float fixe = -1.0;        // >= 0 : ligne imposée (corps porté)
uniform float lisere = 0.18;
uniform vec3 c_lisere : source_color = vec3(0.75, 0.66, 0.48);
uniform float rugosite = 0.92;
uniform float fond = 0.035;        // part de couleur propre : l'envers des étoffes ne devient jamais noir
varying vec3 teinte;
void vertex() {
	highp int larg = textureSize(pos, 0).x;
	highp int i = clamp(int(UV2.x * float(larg)), 0, larg - 1);
	highp float n = max(INSTANCE_CUSTOM.y, 1.0);
	highp float t = temps >= 0.0 ? temps : TIME;
	highp float f = mod(t * INSTANCE_CUSTOM.z + INSTANCE_CUSTOM.w * n, n);
	highp float a = floor(f);
	int l0 = fixe >= 0.0 ? int(fixe + 0.5) : int(INSTANCE_CUSTOM.x + 0.5);
	int ia = l0 + int(a);
	int ib = l0 + int(mod(a + 1.0, n));
	highp float k = f - a;
	VERTEX = mix(texelFetch(pos, ivec2(i, ia), 0).xyz, texelFetch(pos, ivec2(i, ib), 0).xyz, k);
	NORMAL = normalize(mix(texelFetch(nrm, ivec2(i, ia), 0).xyz, texelFetch(nrm, ivec2(i, ib), 0).xyz, k) * 2.0 - 1.0);
	teinte = COLOR.rgb;
}
void fragment() {
	vec3 c = texture(alb, UV).rgb * teinte;
	if (!FRONT_FACING) { c *= 0.8; }
	ALBEDO = c; ROUGHNESS = rugosite; METALLIC = 0.0; SPECULAR = 0.25;
	EMISSION = c * fond + c_lisere * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0) * lisere * (FRONT_FACING ? 1.0 : 0.0);
}
