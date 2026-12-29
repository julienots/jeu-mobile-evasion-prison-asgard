shader_type spatial;
// La Lueur noire : coeur absorbant, liseré d'os
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D bruit : filter_linear, repeat_enable; uniform float force = 1.0;
float mi(float y){ return abs(fract(y*0.5)*2.0-1.0); }
void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3])*mat4(vec4(length(MODEL_MATRIX[0].xyz),0,0,0),vec4(0,length(MODEL_MATRIX[1].xyz),0,0),vec4(0,0,1,0),vec4(0,0,0,1)); }
void fragment(){ vec2 p = UV*2.0-1.0; p.y = -p.y; float n = texture(bruit, vec2(p.x*0.35+0.5, mi(p.y*0.35-TIME*0.45))).r-0.5; float n2 = texture(bruit, vec2(p.x*0.45+0.5, mi(p.y*0.7-TIME*0.8))).r-0.5;
	float hx = p.x + (n*0.75+n2*0.3)*smoothstep(-0.6,0.9,p.y); float y = p.y+0.30; float w = 0.40*sqrt(max(0.0,1.0-pow(abs(min(y,0.0))/0.42,2.0)))*step(y,0.0) + 0.40*pow(max(0.0,1.0-y/1.15),1.35)*step(0.0,y);
	float dd = abs(hx)-w; float in_ = (1.0-smoothstep(-0.03,0.02,dd)); float rim = exp(-abs(dd)*16.0)*step(-0.72,p.y)*(1.0-smoothstep(0.6,1.0,p.y)); float hal = exp(-max(length(p*vec2(1.2,0.9)+vec2(0,0.1)),0.0)*3.2);
	vec3 os = vec3(0.95,0.88,0.74); float a = clamp(in_ + rim*0.95 + hal*0.42,0.0,1.0); ALBEDO = mix(vec3(0.004), os*1.25, clamp(rim*(1.0-in_*0.75),0.0,1.0)); ALPHA = a*force*(1.0-smoothstep(0.8,1.0,length(p))); }
