"""Fabrique les 8 matieres partagees (1024, etalonnees sur la palette)."""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
P='/opt/tk/ph/tex/';O='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/';N=1024
def load(n,g=False):
    a=np.asarray(Image.open(P+n).convert('L' if g else 'RGB').resize((N,N),Image.LANCZOS)).astype(np.float32)/255;return a
def save(n,a,q=88):Image.fromarray((np.clip(a,0,1)*255+.5).astype(np.uint8)).save(O+n+'.jpg',quality=q,subsampling=0)
def fft(seed,beta=2.2,lo=1,hi=512,aniso=(1,1)):
    r=np.random.default_rng(seed);f=np.fft.fft2(r.normal(size=(N,N)));k=np.fft.fftfreq(N)*N;kx,ky=np.meshgrid(k*aniso[0],k*aniso[1])
    q=np.hypot(kx,ky);q[0,0]=1;w=q**(-beta/2)*(q>=lo)*(q<=hi);w[0,0]=0;x=np.fft.ifft2(f*w).real;return x/x.std()
def u(x):  # rang -> 0..1
    a,b=np.percentile(x,[1,99]);return np.clip((x-a)/(b-a),0,1)
def nrm(h,s):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s
    n=np.dstack([-dx,dy,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2,keepdims=True);return n*.5+.5
def mixn(a,b):
    a=a*2-1;b=b*2-1;n=np.dstack([a[...,0]+b[...,0],a[...,1]+b[...,1],a[...,2]*b[...,2]]);n/=np.linalg.norm(n,axis=2,keepdims=True);return n*.5+.5
def hexc(h):return np.array([int(h[i:i+2],16)/255 for i in(1,3,5)],np.float32)
def ramp(t,*st):
    xs=[s[0] for s in st];cs=np.array([hexc(s[1]) for s in st]);return np.dstack([np.interp(t,xs,cs[:,i]) for i in range(3)])
def norm(x,lo=2,hi=98):
    a,b=np.percentile(x,[lo,hi]);return np.clip((x-a)/(b-a),0,1)
def hp(l,s=60):return l-ndi.gaussian_filter(l,s,mode='wrap')
def warp(x,dx,dy):
    yy,xx=np.mgrid[:N,:N];return ndi.map_coordinates(x,[(yy+dy)%N,(xx+dx)%N],order=1,mode='grid-wrap')
def ph(n):return load(n+'_d.jpg'),load(n+'_n.jpg'),load(n+'_arm.jpg')
def flat_n(n):  # recentre la normale
    m=n*2-1;m[...,:2]-=m[...,:2].mean((0,1));m/=np.linalg.norm(m,axis=2,keepdims=True);return m*.5+.5
def rock(name,src,st,sat=.15,big=.25,rl=(.6,.95)):
    d,n,a=ph(src);l=d.mean(2);t=norm(hp(l))*(1-big)+u(fft(5,3,1,8))*big
    c=ramp(t,*st);chroma=d-l[...,None];chroma-=ndi.gaussian_filter(chroma,(80,80,0),mode='wrap')
    c=np.clip(c+chroma*sat,0,1)*(.55+.45*a[...,:1]**.8)
    save(name+'_d',c);save(name+'_n',flat_n(n),92)
    save(name+'_arm',np.dstack([a[...,0],rl[0]+(rl[1]-rl[0])*norm(a[...,1]),np.zeros((N,N))]))
rock('basalte','rock_face',[(0,'#1f1b18'),(.45,'#46403a'),(.8,'#6a6157'),(1,'#8d8273')],.12,.22,(.58,.92))
rock('falaise','cliff_side',[(0,'#2b2520'),(.4,'#5b5044'),(.75,'#8a7b67'),(1,'#b3a288')],.10,.2,(.7,.98))
rock('pave','monastery_stone_floor',[(0,'#2d2822'),(.45,'#5f5649'),(.8,'#8c806c'),(1,'#b0a48d')],.25,.2,(.5,.9))
# sol : herbe rase doree sur terre
d,n,a=ph('withered_grass');d2,n2,a2=ph('sparse_grass');l=norm(hp(d.mean(2)));m=u(fft(9,1.7,9,220));l2=norm(hp(d2.mean(2)))
g=ramp(l,(0,'#3a2f1b'),(.5,'#8a6c36'),(.85,'#c09a52'),(1,'#dcc083'));e=ramp(l2,(0,'#2b2218'),(.6,'#5d4b33'),(1,'#8d7650'))
k=(.35+.65*np.clip((m-.2)*2.2,0,1))[...,None];save('sol_d',g*k+e*(1-k));save('sol_n',flat_n(n)*k+flat_n(n2)*(1-k),92);save('sol_arm',np.dstack([a[...,0]*.6+.4,np.full((N,N),.93),np.zeros((N,N))]))
# marbre ivoire veine
wx,wy=fft(21,3,1,40)*42,fft(22,3,1,40)*42;v=np.zeros((N,N))
for i,(s,w) in enumerate(((31,1.),(32,.6),(33,.35))):
    r=np.abs(warp(fft(s,2.6,1+i,10*(i+1)),wx,wy));v=np.maximum(v,w*np.exp(-(r/(.045/(1+i*.3)))**1))
cl=u(warp(fft(40,2.8,1,60),wx,wy));f=u(fft(41,1.2,30,512))
c=ramp(cl*.85+f*.15,(0,'#b9ab92'),(.5,'#ddd1ba'),(1,'#f1e9d8'));vc=ramp(u(fft(42,3,1,6)),(0,'#5e5347'),(.55,'#8d7a5d'),(1,'#b48a3f'))
v=np.clip(v,0,1)[...,None];c=c*(1-v*.8)+vc*v*.8;dirt=np.clip(u(fft(43,2.2,2,80))-.72,0,1)[...,None]*1.1;save('marbre_d',c*(1-dirt*.6))
h=-v[...,0]*.6+fft(44,2.2,8,300)*.05;save('marbre_n',nrm(h,1.1),92);save('marbre_arm',np.dstack([1-v[...,0]*.25,np.clip(.26+.2*cl+dirt[...,0]*1.2+v[...,0]*.25,0,1),np.zeros((N,N))]))
def gold(name,seed,st,pat,patc,rl,ham,cov):
    b=fft(seed,3,1,30);pits=u(fft(seed+1,1.6,20,400));ham_=ndi.gaussian_filter(fft(seed+2,.0,1,512),9,mode='wrap');ham_/=ham_.std()
    scr=np.maximum(u(fft(seed+3,.6,4,512,(1,18))),u(fft(seed+4,.6,4,512,(18,1.5))));scr=np.clip((scr-.86)*7,0,1)
    p=np.clip((u(b*.8+fft(seed+5,1.9,6,300)*.7-ham_*.25)-(1-cov))*4.5,0,1)
    t=np.clip(.52+.16*ham_*.5+.12*b+scr*.3+(pits-.5)*.18,0,1);c=ramp(t,*st);pc=ramp(pits,*patc);q=(p*pat)[...,None];c=c*(1-q)+pc*q
    hh=ham_*ham-p*.25+scr*-.12-(pits<.08)*.35;save(name+'_d',c);save(name+'_n',nrm(ndi.gaussian_filter(hh,.8,mode='wrap'),2.0),92)
    save(name+'_arm',np.dstack([1-p*.3,np.clip(rl[0]+(rl[1]-rl[0])*(p*.75+pits*.25)-scr*.06,0,1),1-p*.65]))
gold('or',61,[(0,'#7a5520'),(.5,'#c9973f'),(1,'#f0cd85')],.8,[(0,'#2c2417'),(.6,'#54452b'),(1,'#5f7f6d')],(.24,.72),.3,.34)
gold('os',81,[(0,'#3a2c1a'),(.5,'#86683a'),(1,'#d8bd8a')],.9,[(0,'#14110f'),(.7,'#332a1f'),(1,'#5b4c35')],(.3,.75),.38,.42)
# fer noirci
gold('fer',101,[(0,'#1a1714'),(.5,'#45403a'),(1,'#8f8474')],.85,[(0,'#17110d'),(.6,'#3a2a1f'),(1,'#5a4231')],(.38,.85),.4,.4)
# touffe d'herbe (alpha)
from PIL import ImageDraw
W=1024;im=Image.new('RGBA',(W,W),(150,118,58,0));dr=ImageDraw.Draw(im);r=np.random.default_rng(3)
for i in range(120):
    x=W*(.5+r.normal()*.2);h_=W*r.uniform(.35,.97)*(1-abs(x/W-.5)*.7);b=r.normal()*W*.13+(x-W/2)*.35;w=r.uniform(5,12)
    cb=np.array([88,64,30])*r.uniform(.7,1.15);ct=np.array([226,190,112])*r.uniform(.75,1.1);S=26;seed=r.random()<.16
    pts=[(x+b*(t/S)**2,W-1-h_*(t/S)*(1-.12*(t/S)**2*abs(b)/W*4)) for t in range(S+1)]
    for t in range(S):
        k=t/S;cc=tuple(int(v) for v in np.clip(cb*(1-k)+ct*k,0,255))+(255,);dr.line([pts[t],pts[t+1]],fill=cc,width=max(2,int(w*(1-k)**.7+1.5)))
    if seed:
        for t in range(S-6,S):
            X,Y=pts[t]
            for s in(-1,1):dr.ellipse([X+s*4-3,Y-11,X+s*4+3,Y+8],fill=tuple(int(v) for v in ct)+(255,))
a_=np.asarray(im).astype(np.float32);m=a_[...,3:]>0;rgb=a_[...,:3].copy();idx=ndi.distance_transform_edt(~m[...,0],return_distances=False,return_indices=True);rgb=rgb[idx[0],idx[1]]
Image.fromarray(np.dstack([rgb,a_[...,3]]).astype(np.uint8)).resize((512,512),Image.LANCZOS).save(O+'herbe_d.png')
