shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D bruit : filter_linear_mipmap, repeat_enable; uniform vec3 clair : source_color = vec3(0.52,0.39,0.26); uniform vec3 creux : source_color = vec3(0.10,0.09,0.085); varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){ vec2 u = wp.xz*0.0022; float t = TIME*0.004; float n = texture(bruit,u+t).r*0.55+texture(bruit,u*2.7-t*1.7).r*0.30+texture(bruit,u*7.0+t*2.0).r*0.15; float n2 = texture(bruit,u+t+vec2(0.012,-0.012)).r*0.55+texture(bruit,u*2.7-t*1.7+vec2(0.03)).r*0.30+0.075; float l = clamp((n-n2)*5.0+0.5,0.0,1.0); ALBEDO = mix(creux,clair,smoothstep(0.30,0.72,n)*0.75+l*0.25); }
