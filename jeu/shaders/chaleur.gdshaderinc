// chaleur des cinq foyers : 0 = gelé, 1 = chaud. foyer = x, z, rayon, force
global uniform vec4 foyer_0; global uniform vec4 foyer_1; global uniform vec4 foyer_2; global uniform vec4 foyer_3; global uniform vec4 foyer_4;
global uniform float nuit_v; global uniform float neige_v;
float _ch(vec2 p, vec4 f){ return f.w*(1.0-smoothstep(f.z*0.62, f.z, distance(p, f.xy))); }
float chaleur(vec2 p){ return max(max(max(_ch(p,foyer_0),_ch(p,foyer_1)),max(_ch(p,foyer_2),_ch(p,foyer_3))),_ch(p,foyer_4)); }
