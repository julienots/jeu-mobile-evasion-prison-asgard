shader_type spatial;
// Force arrachée : ruban d'os et d'or qui s'effiloche
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
void fragment(){
	float v = abs(UV.y-0.5)*2.0; float n = texture(bruit, vec2(UV.x*1.3-TIME*0.9, UV.y*0.35)).r; float n2 = texture(bruit, vec2(UV.x*3.1-TIME*1.7, UV.y*0.7+0.4)).r;
	float c = pow(1.0-v, 5.0)*1.6; float f = smoothstep(0.35,0.75,n*0.6+n2*0.4)*pow(1.0-v,1.4); float b = smoothstep(0.0,0.12,UV.x)*(1.0-smoothstep(0.88,1.0,UV.x));
	ALBEDO = (vec3(0.93,0.87,0.74)*c + vec3(1.0,0.66,0.28)*f*0.9)*b; ALPHA = 1.0;
}
