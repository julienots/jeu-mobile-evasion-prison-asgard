"""construit.py nom... | tout : fabrique <nom>.glb, <nom>_l.glb, <nom>_col.glb et met à jour ville_modules.json"""
import sys,time;sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/ville')
from kit import *
import maisons;REG=dict(maisons.REG)
for x in('monuments','petits'):
    try:REG.update(__import__(x).REG)
    except ModuleNotFoundError:pass
J=OUT+'ville_modules.json'
def fait(nom,js):
    f,kw=REG[nom];seed=kw.get('seed',1);res={};t0=time.time()
    for q,suf in((1,''),(0,'_l'),(-1,'_col')):
        bpy.ops.wm.read_factory_settings(use_empty=True);k=K(q,seed);T=f(k) or [];o=k.objet(nom+suf,ang=kw.get('ang',42),ao=q>=0,dist=kw.get('dist',3.),force=kw.get('force',.62));sortie(nom+suf,[o]);res[q]=tris(o)
        if q==1:
            X=[abs(v.co.x) for v in o.data.vertices];Y=[abs(v.co.y) for v in o.data.vertices];Z=max(v.co.z for v in o.data.vertices);R=max(math.hypot(v.co.x,v.co.y) for v in o.data.vertices)
            js[nom]={'r':round(R,2),'x':round(max(X),2),'z':round(max(Y),2),'h':round(Z,2),'tris':res[1],'toit':[[round(p[0],2),round(p[2],2),round(-p[1],2)] for p in T]}
    P={**getattr(sys.modules.get('monuments'),'PTS',{}),**getattr(sys.modules.get('petits'),'PTS',{})}.get(nom)
    if P:js[nom]['points']=P
    js[nom]['tris_l']=res[0];js[nom]['tris_col']=res[-1];print(f"{nom:16} {res[1]:5} {res[0]:4} {res[-1]:4}  r={js[nom]['r']} h={js[nom]['h']} {time.time()-t0:.1f}s",flush=True)
if __name__=='__main__':
    L=sys.argv[1:];L=list(REG) if L==['tout'] else L
    for n in L:
        js={};fait(n,js);import fcntl
        with open(J+'.v','a') as v:
            fcntl.flock(v,2);a=json.load(open(J)) if os.path.exists(J) else {};a.update(js);json.dump(a,open(J,'w'),indent=0,ensure_ascii=False)
    os.path.exists(J+'.v') and os.remove(J+'.v')
    import toits;toits.recale(L)
