"""Recale les points « toit » du JSON sur la collision : là où l'on tient vraiment debout."""
from kit import *
from mathutils.bvhtree import BVHTree
def recale(noms=None):
    f=OUT+'ville_modules.json';J=json.load(open(f))
    for n,j in J.items():
        if not j["toit"] or (noms and n not in noms):continue
        bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=OUT+n+'_col.glb');o=[o for o in bpy.data.objects if o.type=='MESH'][0];t=BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[tuple(p.vertices) for p in o.data.polygons]);R=[]
        for p in j['toit']:
            H=[]
            for dx in np.arange(-3.5,3.6,.25):
                for dy in np.arange(-3.5,3.6,.25):
                    x,y=p[0]+dx,-p[2]+dy;h=t.ray_cast(Vec((x,y,90)),Vec((0,0,-1)))
                    if h[0] is not None and abs(h[0].z-p[1])<4:H.append((math.hypot(dx,dy)+abs(h[0].z-p[1])*.8+(1-h[1].z)*3,x,h[0].z,y,h[1].z))
            b=min([h for h in H if h[4]>=.62],default=None) or max([h for h in H if h[4]>=.2],key=lambda h:h[2],default=None)   # à défaut : la crête
            if b is None:print('SANS APPUI',n,p);continue
            q=[round(float(b[1]),2),round(float(b[2])+.05,2),round(-float(b[3]),2)]
            if math.dist(p,q)>.6:print(n,p,'->',q,'nz',round(b[4],2),flush=True)
            if all(math.dist(q,r)>1 for r in R):R.append(q)
        j['toit']=R
    json.dump(J,open(f,'w'),indent=1)
if __name__=="__main__":recale(sys.argv[1:])
