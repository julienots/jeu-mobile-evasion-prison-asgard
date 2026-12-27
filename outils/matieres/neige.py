# Neige : relief et normales répétables (RG = pente, B = hauteur, A = grain brillant), et empreinte de pas
import numpy as np
from PIL import Image
R=np.random.default_rng(7); N=1024
fy,fx=np.meshgrid(np.fft.fftfreq(N)*N,np.fft.fftfreq(N)*N,indexing='ij'); f=np.hypot(fx,fy); f[0,0]=1
def bruit(lo,hi,pente,ax=1.0,ang=0.0):
    c,s=np.cos(ang),np.sin(ang); u=(fx*c+fy*s); v=(-fx*s+fy*c)*ax; k=np.hypot(u,v); k[0,0]=1
    sp=np.fft.fft2(R.standard_normal((N,N)))*k**(-pente)*(1/(1+(lo/k)**8))*(1/(1+(k/hi)**8)); a=np.fft.ifft2(sp).real; return (a-a.mean())/a.std()
def grad(h): return (np.roll(h,-1,1)-np.roll(h,1,1))/2,(np.roll(h,-1,0)-np.roll(h,1,0))/2
# 1 tuile = 3 m : bosses molles, croûte étirée par le vent avec front raide, grumeaux, grain
bos=bruit(1,7,1.6); vent=bruit(5,40,1.1,3.4,.35); vent=np.tanh(vent*1.1); 
g=np.roll(vent,6,1)-vent; croute=vent*.7-np.clip(g,0,None)*1.2
gru=np.clip(bruit(30,110,.6)-.9,0,None); grain=bruit(120,420,.1)
h=bos*9+croute*3.2+gru*2.4+grain*.33
dx,dy=grad(h); k=.55; n=np.stack([-dx*k,dy*k,np.ones_like(h)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True)
hh=np.clip((bos*.5+croute*.55+gru*.5)/3.2*.5+.5,0,1)
br=R.random((N//2,N//2)); br=np.kron((br>.988)*R.random(br.shape),np.ones((2,2)))
im=np.stack([n[...,0]*.5+.5,n[...,1]*.5+.5,hh,.0*hh+br],-1); Image.fromarray((np.clip(im,0,1)*255).astype('u1'),'RGBA').save('jeu/assets/tex/neige.png')
# empreinte : pied nu de pierre, talon, plante, cinq orteils ; bourrelet de neige chassée
M=256; y,x=np.mgrid[0:M,0:M]/M-.5; x*=1.0
def el(cx,cy,rx,ry,a=0): c,s=np.cos(a),np.sin(a); u=(x-cx)*c+(y-cy)*s; v=-(x-cx)*s+(y-cy)*c; return np.hypot(u/rx,v/ry)
d=np.minimum.reduce([el(.0,.24,.105,.12),el(.03,.05,.085,.2),el(.0,-.13,.145,.13),el(-.10,-.30,.055,.07),el(-.025,-.325,.038,.05),el(.04,-.31,.036,.046),el(.092,-.28,.033,.042),el(.135,-.24,.03,.038)])
nz=np.asarray(Image.fromarray((np.clip(bruit(8,60,.8)*40+128,0,255)).astype('u1')).resize((M,M)),float)/255-.5
d=d+nz*.22; pr=-(1/(1+np.exp((d-1)*13))); bou=np.exp(-((d-1.22)/.17)**2)*.38; h=pr+bou+nz*.10
dx,dy=grad(h); k=9.; n=np.stack([-dx*k,dy*k,np.ones_like(h)],-1); n/=np.linalg.norm(n,axis=-1,keepdims=True)
al=np.clip(1-(d-1.25)/.45,0,1); al*=np.clip((.5-np.maximum(abs(x),abs(y)))/.05,0,1)
Image.fromarray((np.clip(np.stack([n[...,0]*.5+.5,n[...,1]*.5+.5,n[...,2]*.5+.5],-1),0,1)*255).astype('u1')).save('jeu/assets/tex/trace_n.png')
Image.fromarray((np.clip(np.stack([.90+pr*.42]*3+[al*np.clip(.45-pr*.9,0,1)],-1),0,1)*255).astype('u1'),'RGBA').save('jeu/assets/tex/trace_d.png')
L=np.array([-.6,.45,.35]); L/=np.linalg.norm(L)
def vue(p): a=np.asarray(Image.open(p).convert('RGB'),float)/127.5-1; a[...,2]=np.sqrt(np.clip(1-a[...,0]**2-a[...,1]**2,0,1)); return Image.fromarray((np.clip(a@L,0,1)*255).astype('u1'))
W=Image.new('L',(1024+512,1024)); W.paste(vue('jeu/assets/tex/neige.png'),(0,0)); W.paste(vue('jeu/assets/tex/trace_n.png').resize((512,512)),(1024,0)); import sys; W.save(sys.argv[1])
