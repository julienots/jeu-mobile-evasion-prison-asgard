shader_type spatial;
// fumée, poussière, braise : panneau doux à bruit
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform float lumiere = 0.0; uniform float densite = 1.0;
varying float gr;
void vertex(){
	mat4 mv = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	float a = INSTANCE_CUSTOM.x; mat4 r = mat4(vec4(cos(a),-sin(a),0,0),vec4(sin(a),cos(a),0,0),vec4(0,0,1,0),vec4(0,0,0,1));
	MODELVIEW_MATRIX = mv*r*mat4(vec4(length(MODEL_MATRIX[0].xyz),0,0,0),vec4(0,length(MODEL_MATRIX[1].xyz),0,0),vec4(0,0,1,0),vec4(0,0,0,1)); gr = fract(MODEL_MATRIX[3].x*0.37+MODEL_MATRIX[3].z*0.73);
	gr = fract(INSTANCE_CUSTOM.z*7.0+0.13);
}
void fragment(){ vec2 p = UV*2.0-1.0; float d = 1.0-smoothstep(0.15,1.0,length(p)); float n = texture(bruit, UV*0.55+vec2(gr,gr*2.3)+vec2(0.0,TIME*0.015)).r; float a = d*smoothstep(0.22,0.80,n*0.9+d*0.35);
	ALBEDO = COLOR.rgb*mix(0.65,1.15,n); EMISSION = COLOR.rgb*lumiere; ALPHA = clamp(a*COLOR.a*densite,0.0,1.0); }
