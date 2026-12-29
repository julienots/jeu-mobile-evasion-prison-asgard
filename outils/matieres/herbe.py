# Touffe d'herbe sèche : brins fins, épis plumeux, couleurs mêlées. Dessinée en 2048 puis réduite
import numpy as np, sys
from PIL import Image, ImageDraw, ImageFilter
R=np.random.default_rng(11); N=2048; im=Image.new('RGBA',(N,N),(0,0,0,0)); d=ImageDraw.Draw(im)
pal=np.array([[176,150,98],[150,124,74],[198,176,128],[122,112,70],[104,104,62],[162,132,90]],float)
def brin(x0,h,cb,ep,col,epi=False):
    t=np.linspace(0,1,34); x=x0+cb*t**1.9; y=N-6-h*(t-.10*abs(cb)/N*t**3); w=ep*(1-t**1.6)+1.6
    for i in range(33):
        k=.34+.66*t[i]**.7; c=tuple(int(v*k) for v in col)+(255,); d.line([(x[i],y[i]),(x[i+1],y[i+1])],fill=c,width=max(2,int(w[i])))
    if epi:
        for j in range(120):
            s=R.uniform(.80,1.0); i=min(32,int(s*33)); px=np.interp(s,t,x); py=np.interp(s,t,y); a=np.arctan2(y[i+1]-y[i],x[i+1]-x[i])+R.normal(0,.42); L=R.uniform(16,54)*(1.15-abs(s-.88)*4.2)
            c=tuple(int(min(255,v*R.uniform(.85,1.22))) for v in col)+(255,); d.line([(px,py),(px+np.cos(a)*L,py+np.sin(a)*L)],fill=c,width=int(R.integers(2,5)))
for k in range(210):
    x0=N*(.5+R.normal(0,.17)); h=N*np.clip(R.normal(.50,.19),.14,.93); cb=(x0-N/2)*R.uniform(.2,.9)+R.normal(0,N*.07); col=pal[R.integers(len(pal))]*R.uniform(.8,1.12)
    x1=x0+cb
    if not 40<x1<N-40: cb=np.clip(x1,40,N-40)-x0
    brin(x0,h,cb,R.uniform(7,15),col,k%7==0 and h>N*.42)
im=im.resize((512,512),Image.LANCZOS); a=np.asarray(im,float); al=a[...,3:]; 
# couleur étalée sous la découpe : pas de liseré noir dans les réductions
b=im.copy(); f=np.asarray(b.filter(ImageFilter.GaussianBlur(9)),float); rgb=np.where(al>20,a[...,:3],f[...,:3]/np.maximum(f[...,3:]/255,.04)); rgb=np.clip(rgb,0,255)
Image.fromarray(np.concatenate([rgb,np.clip(al*1.25,0,255)],-1).astype('u1'),'RGBA').save('jeu/assets/tex/herbe_d.png')
v=Image.new('RGB',(512,512),(60,60,70)); q=Image.open('jeu/assets/tex/herbe_d.png'); v.paste(q,(0,0),q.split()[3]); v.save(sys.argv[1])
