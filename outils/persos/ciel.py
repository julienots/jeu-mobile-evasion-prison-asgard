import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates
W,H=4096,2048; r=np.random.default_rng(3)
def noise3(P,f,s):
    g=np.random.default_rng(s).random((33,33,33)); g[32]=g[0]; g[:,32]=g[:,0]; g[:,:,32]=g[:,:,0]; q=(P*f+s*3.7)%32; return map_coordinates(g,[q[...,0].ravel(),q[...,1].ravel(),q[...,2].ravel()],order=1,mode='wrap').reshape(P.shape[:2])
w,h=W//2,H//2; lon=(np.arange(w)+.5)/w*2*np.pi; lat=np.pi/2-(np.arange(h)+.5)/h*np.pi; lo,la=np.meshgrid(lon,lat); P=np.stack([np.cos(la)*np.cos(lo),np.sin(la),np.cos(la)*np.sin(lo)],-1)
def fbm(P,f,s,o=6): return sum(noise3(P,f*2**i,s+i)*.5**i for i in range(o))/sum(.5**i for i in range(o))
wp=P+(np.stack([fbm(P,2,20,4),fbm(P,2,30,4),fbm(P,2,40,4)],-1)-.5)*.9
n1=fbm(wp,2.2,1,7); n2=fbm(wp,3.1,9,7); n3=fbm(wp,5,50,6)
ax=np.array([.35,.80,.48]); ax/=np.linalg.norm(ax); band=np.exp(-((P@ax)/.23)**2)   # voie lactée inclinée
dust=np.clip((n3-.47)*5,0,1)*band
sm=lambda x,a,b: np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1))
neb=sm(n1,.46,.75)*(.25+.9*band); neb2=sm(n2,.50,.78)*(.2+.8*band)
c=np.zeros((h,w,3)); c+=np.array([.006,.0075,.0085]); c+=neb[...,None]*np.array([.030,.090,.082]); c+=neb2[...,None]*np.array([.105,.066,.026]); c+=(band**2*sm(n1,.35,.7))[...,None]*np.array([.085,.075,.060]); c*=1-.82*dust[...,None]
im=np.stack([np.array(Image.fromarray(c[...,k].astype(np.float32)).resize((W,H),Image.BICUBIC)) for k in range(3)],-1)
def stars(n,lo_,hi,sig,seed):
    q=np.random.default_rng(seed); v=q.normal(size=(n*3,3)); v/=np.linalg.norm(v,axis=1,keepdims=True); keep=q.random(n*3)<.28+.72*np.exp(-((v@ax)/.3)**2); v=v[keep][:n]
    y=((.5-np.arcsin(v[:,1])/np.pi)*H).astype(int)%H; x=(np.arctan2(v[:,2],v[:,0])%(2*np.pi)/(2*np.pi)*W).astype(int)%W; m=lo_*(hi/lo_)**(q.random(len(v))**5); t=q.random(len(v))[:,None]; col=(1-t)*np.array([.72,.88,1.])+t*np.array([1.,.84,.62]); L=np.zeros((H,W,3)); np.add.at(L,(y,x),col*m[:,None]); return L if sig==0 else np.stack([gaussian_filter(L[...,k],sig,mode=('nearest','wrap')) for k in range(3)],-1)
im+=stars(42000,.05,.9,0,1)*.8+stars(2600,1.5,16,.75,2)+stars(130,40,260,1.5,5)+stars(130,40,260,9,5)*.8
im=np.clip(im,0,None); im=1-np.exp(-im*1.35); im=np.clip(im,0,1)**(1/2.2)
im+= (r.random(im.shape)-.5)/255*1.5
Image.fromarray((np.clip(im,0,1)*255).astype(np.uint8)).save('/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/ciel_d.jpg',quality=93); Image.fromarray((np.clip(im,0,1)*255).astype(np.uint8)).resize((1400,700)).save('/opt/tk/pv/ciel.png')
