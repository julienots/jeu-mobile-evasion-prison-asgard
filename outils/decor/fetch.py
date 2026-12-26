"""Telecharge des textures/modeles Poly Haven (CC0) en 1k dans /opt/tk/ph"""
import json,sys,os,urllib.request
from concurrent.futures import ThreadPoolExecutor as TP
H={'User-Agent':'game-asset-fetch/1.0'};D='/opt/tk/ph/'
def get(u):return urllib.request.urlopen(urllib.request.Request(u,headers=H),timeout=60).read()
def dl(a):
    u,p=a
    if os.path.exists(p) and os.path.getsize(p)>0:return
    os.makedirs(os.path.dirname(p),exist_ok=True);open(p,'wb').write(get(u))
def tex(n):
    f=json.loads(get('https://api.polyhaven.com/files/'+n));r=[]
    for k,s in (('Diffuse','d'),('nor_gl','n'),('arm','arm'),('Displacement','h')):
        if k in f:r.append((f[k]['1k']['jpg']['url'],f'{D}tex/{n}_{s}.jpg'))
    return r
def model(n):
    f=json.loads(get('https://api.polyhaven.com/files/'+n));g=f['gltf']['1k']['gltf'];b=f'{D}mod/{n}/'
    return [(g['url'],b+n+'.gltf')]+[(v['url'],b+k) for k,v in g['include'].items()]
if __name__=='__main__':
    fn=tex if sys.argv[1]=='tex' else model
    with TP(12) as p:
        j=[]
        for n,r in zip(sys.argv[2:],p.map(lambda n:(lambda:fn(n))(),sys.argv[2:])):j+=r
        list(p.map(dl,j))
    print(len(j),'fichiers')
