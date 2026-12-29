shader_type canvas_item;
// découpe ronde, bord fondu comme un parchemin brûlé
void fragment(){ vec2 q = UV - 0.5; float r = length(q)*2.0; vec4 t = texture(TEXTURE, UV); COLOR = vec4(t.rgb*(1.0-0.45*smoothstep(0.72,1.0,r)), 1.0-smoothstep(0.985,1.0,r)); }
