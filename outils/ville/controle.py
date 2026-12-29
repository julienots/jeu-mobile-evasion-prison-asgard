"""Contrôle : faces à l'envers vues de dehors, UV2, surface unique, poids."""
import sys;sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/ville')
from kit import *
from mathutils.bvhtree import BVHTree
J=json.load(open(OUT+'ville_modules.json'));rg=np.random.default_rng(2);tot=0;L=sys.argv[1:] or list(J)
for nom in L:
    out=[]
    for suf in('','_l','_col'):
        bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=OUT+nom+suf+'.glb');ob=[o for o in bpy.data.objects if o.type=='MESH'];me=ob[0].data;tot+=os.path.getsize(OUT+nom+suf+'.glb')
        V=[ob[0].matrix_world@v.co for v in me.vertices];F=[tuple(p.vertices) for p in me.polygons];t=BVHTree.FromPolygons(V,F);lo=np.min(V,0);hi=np.max(V,0);lo[2]=max(lo[2],-.3) if nom!='v_glacon' else lo[2];c=(lo+hi)/2;R=np.linalg.norm(hi-lo)*.8;bad=n=0;ex=[]
        for _ in range(2500 if suf=='' else 1200):
            d=rg.normal(size=3);d[2]=abs(d[2])*.8+.02;d/=np.linalg.norm(d);a=c+d*R;b=lo+(hi-lo)*rg.random(3);v=Vec(b-a).normalized();h=t.ray_cast(Vec(a),v)
            if h[0] is None:continue
            n+=1
            if h[1].dot(v)>1e-3:bad+=1;ex.append(tuple(round(x,1) for x in h[0]))
        out.append(f"{100*bad/max(n,1):.1f}%"+(str(ex[:3]) if bad>n*.004 else ''));assert len(ob)==1 and len(me.materials)==1,nom
        if suf!='_col':assert len(me.uv_layers)==2,nom
    print(nom,*out,flush=True)
print('Mo',round(tot/1e6,2))
