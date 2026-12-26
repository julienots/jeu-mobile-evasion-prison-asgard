shader_type spatial;
// Couronne solaire : halo et filaments, toujours face à la caméra
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable;
void vertex(){ mat4 m = MODEL_MATRIX; float s = length(m[0].xyz); mat4 v = VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*s,0.0),vec4(INV_VIEW_MATRIX[1].xyz*s,0.0),vec4(INV_VIEW_MATRIX[2].xyz*s,0.0),m[3]); MODELVIEW_MATRIX = v; }
void fragment(){
	vec2 p = (UV-0.5)*7.0; float r = length(p); float a = atan(p.y,p.x)/TAU; float n = texture(bruit, vec2(a*3.0, r*0.16-TIME*0.05)).r*0.6 + texture(bruit, vec2(a*7.0+0.3, r*0.30-TIME*0.09)).r*0.4;
	float h = max(r-0.98,0.0); float hal = exp(-h*2.6)*(0.35+1.1*n) + exp(-h*1.1)*0.16; hal *= smoothstep(0.90,1.0,r)*0.85+0.15; hal *= 1.0-smoothstep(2.4,3.5,r);
	ALBEDO = mix(vec3(1.0,0.34,0.07), vec3(1.0,0.78,0.42), exp(-h*3.5))*hal*1.5; ALPHA = 1.0;
}
