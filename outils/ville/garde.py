"""Après construction : remet les points, emprises et collisions d'origine (le jeu s'appuie dessus). Référence : version 1.2.0 du dépôt."""
import json,subprocess,sys
R='/home/user/jeu-mobile-evasion-prison-asgard/';E='jeu/assets/env/';J=R+E+'ville_modules.json';REF='c602fdc'
a=json.loads(subprocess.check_output(['git','-C',R,'show',f'{REF}:{E}ville_modules.json']));n=json.load(open(J))
for k,v in a.items():
    if k.startswith('v_pin') or k not in n:continue
    for c in('r','x','z','h','toit','points','tris_col'):
        if c in v:n[k][c]=v[c]
json.dump(n,open(J,'w'),indent=1,ensure_ascii=False)
subprocess.check_call(['git','-C',R,'checkout',REF,'--']+[E+k+'_col.glb' for k in a if not k.startswith('v_pin')])
print('triangles',sum(v['tris'] for v in a.values()),'->',sum(v['tris'] for k,v in n.items()))
