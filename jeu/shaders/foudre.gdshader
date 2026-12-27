shader_type spatial;
// Foudre noire : cœur de vide, gaine d'os. COLOR.a : ce qui reste de vie
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 gaine : source_color = vec3(0.98,0.90,0.74); uniform float force = 1.0;
void fragment(){ float k = abs(UV.y-0.5)*2.0; float noir = 1.0-smoothstep(0.20,0.30,k); float g = exp(-abs(k-0.34)*15.0); float h = exp(-k*3.2)*0.34; ALBEDO = mix(gaine*(g*3.0+h*1.2), vec3(0.004), noir*(1.0-g*0.75)); ALPHA = clamp(noir+g+h,0.0,1.0)*COLOR.a*force*(1.0-smoothstep(0.86,1.0,k)); }
