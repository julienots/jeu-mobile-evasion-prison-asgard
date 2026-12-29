"""Mondes : textures équirectangulaires calculées dans l'espace (aucune couture). d = couleur, m = R,V relief (normale), B lueur
python3 mondes.py [noms]"""
import numpy as np,sys
from PIL import Image
OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/';W,H=2048,1024
def hsh(i,j,k,s):
    n=(i*374761393+j*668265263+k*2147483647+s*1274126177).astype(np.int64)&0xffffffff;n=((n^(n>>13))*1274126177)&0xffffffff;return ((n^(n>>16))&0xffffff)/16777215.
def vn(p,s=0):
    i=np.floor(p).astype(np.int64);f=(p-i).astype(np.float32);u=f*f*f*(f*(f*6-15)+10);r=0
    for a in (0,1):
        for b in (0,1):
            for c in (0,1): r=r+hsh(i[...,0]+a,i[...,1]+b,i[...,2]+c,s)*(u[...,0] if a else 1-u[...,0])*(u[...,1] if b else 1-u[...,1])*(u[...,2] if c else 1-u[...,2])
    return r
def fbm(p,o=6,s=0,g=.5,ridge=False):
    a=1.;t=0;n=0
    for k in range(o):
        v=vn(p*(2.03**k)+k*7.1,s+k); v=1-np.abs(v*2-1) if ridge else v; t=t+a*(v*v if ridge else v);n+=a;a*=g
    return t/n
def worley(p,s=0):
    i=np.floor(p).astype(np.int64);d1=np.full(p.shape[:-1],9.,np.float32);d2=d1.copy();idc=np.zeros_like(d1)
    for a in(-1,0,1):
        for b in(-1,0,1):
            for c in(-1,0,1):
                q=[i[...,0]+a,i[...,1]+b,i[...,2]+c];h=[hsh(*q,s+5*k) for k in range(3)];d=np.sqrt(sum((q[k]+h[k]-p[...,k])**2 for k in range(3))).astype(np.float32)
                m=d<d1;d2=np.where(m,d1,np.minimum(d2,d));idc=np.where(m,h[0],idc);d1=np.where(m,d,d1)
    return d1,d2,idc
ss=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def mix(a,b,t): return np.asarray(a,np.float32)*(1-t[...,None])+np.asarray(b,np.float32)*t[...,None]
u=(np.arange(W)+.5)/W;v=(np.arange(H)+.5)/H;lo=(u-.5)*2*np.pi;th=v*np.pi
LO,TH=np.meshgrid(lo,th);P=np.stack([np.cos(LO)*np.sin(TH),np.cos(TH),np.sin(LO)*np.sin(TH)],-1).astype(np.float32)
def crater(p,sc,s,seuil=.55):
    d1,_,i=worley(p*sc,s);r=.18+.32*i;x=d1/r;act=(i>seuil);bol=np.where(x<1,(x*x-1)*.9,0)+np.exp(-((x-1)/.16)**2)*.45;return bol*act*r, act*np.exp(-np.maximum(x-1,0)*1.6)*(x>.9)
def verre():
    w=P+.30*np.stack([fbm(P*2+k*9,4,k) for k in range(3)],-1);d1,d2,i=worley(w*5.5,3);b1,b2,j=worley(w*15,9);f=fbm(P*3,7,4);mer=ss(fbm(P*1.3+3,5,20),.52,.56)
    fac=(i-.5)*.5+(d2-d1)*.5;h=.6*fac+.22*(b2-b1)+.5*f+.15*(1-mer);h=h*(mer*.85+.15)
    c=mix((.035,.10,.095),(.16,.33,.29),ss(f,.3,.7));c=mix(c,(.56,.70,.62),ss(i,.55,.95)*ss(d2-d1,.12,.5)*.75);c=mix(c,(.86,.92,.84),ss(b2-b1,.35,.7)*.35)
    c=mix(c,(.010,.045,.050),(1-mer)*.92);ar=1-ss(d2-d1,.0,.07);c=mix(c,(.80,.95,.86),ar*mer*.55);g=ar*mer*.35+(1-ss(b2-b1,.0,.05))*mer*ss(i,.6,.9)*.5
    pol=ss(np.abs(P[...,1])+.12*(f-.5),.80,.92);return mix(c,(.80,.86,.80),pol*.85),h,g*(1-pol)
def jardin():
    f=fbm(P*2.4+5,7,40);r=fbm(P*3.4,6,50,ridge=True);t=fbm(P*7+f[...,None]*2,5,60);mer=ss(f+.12*(r-.5),.49,.515)
    h=.9*f*mer+.55*r*mer+.1*t;c=mix((.10,.17,.10),(.34,.36,.20),ss(t,.35,.65));c=mix(c,(.50,.40,.20),ss(r,.42,.62)*.8);c=mix(c,(.88,.84,.72),ss(r*mer,.60,.80))
    c=mix((.012,.07,.085),c,mer);c=mix(c,(.05,.20,.19),(1-mer)*ss(f,.44,.49)*.8)
    q=P+.25*np.stack([fbm(P*1.7+k*11,4,70+k) for k in range(3)],-1);n=ss(fbm(q*np.array([2.,5.,2.]),6,80),.54,.74)*.85;return mix(c,(.90,.92,.88),n),h*(1-n*.7)+n*.12,0*f
def braise():
    q=P+.22*np.stack([fbm(P*2.2+k*9,5,100+k) for k in range(3)],-1);d1,d2,i=worley(q*3.2,103);e1,e2,_=worley(q*9.5,107);f=fbm(P*5,7,110);r1=1-ss(d2-d1,.0,.085);r2=(1-ss(e2-e1,.0,.075))*ss(fbm(P*2+8,3,111),.42,.62)
    l=np.clip(r1+r2*.8,0,1);h=.55*f+.35*np.clip((d2-d1)*1.6,0,.5)+.12*(e2-e1)-.10*l;c=mix((.028,.023,.020),(.105,.084,.070),ss(f,.32,.7));c=mix(c,(.20,.14,.09),ss(i,.6,1)*.5)
    c=mix(c,(1.,.50,.12),l*.9);halo=np.exp(-(d2-d1)*9)*.16+np.exp(-(e2-e1)*16)*.10*ss(fbm(P*2+8,3,111),.42,.62);return c,h,np.clip(l*ss(fbm(P*4,4,112),.25,.6)+halo,0,1)
def cuivre():
    f=fbm(P*2.2+2,7,130);y=P[...,1]+.10*(fbm(P*3,5,131)-.5)*2;b=fbm(np.stack([P[...,0]*.6,y*9,P[...,2]*.6],-1),4,132);h=.5*f+.12*b;c=mix((.20,.075,.03),(.58,.33,.14),ss(b,.3,.72));c=mix(c,(.80,.62,.36),ss(f,.58,.75)*.7)
    for sc,s,w,q in((2.6,140,.9,.62),(6.,141,.5,.55),(14.,142,.25,.5)): k,e=crater(P,sc,s,q);h=h+k*w;c=mix(c,(.86,.70,.48),np.clip(e,0,1)*.35);c=mix(c,(.09,.04,.02),np.clip(-k*2.2,0,.7))
    vt=ss(fbm(P*4,6,133),.60,.72);return mix(c,(.17,.38,.33),vt*.55),h,0*f
def marbre():
    q=P+.35*np.stack([fbm(P*1.8+k*9,5,160+k) for k in range(3)],-1);r=fbm(q*2.6,6,163,ridge=True);r2=fbm(q*7,5,166,ridge=True);f=fbm(P*3,6,169);v=ss(r,.60,.78);v2=ss(r2,.62,.80)
    d1,d2,i=worley(q*2.4,170);jo=1-ss(d2-d1,.0,.03);h=.35*f-.18*v-.25*jo+.12*(i-.5);c=mix((.78,.74,.66),(.94,.92,.87),ss(f,.3,.7));c=mix(c,(.36,.33,.29),v2*.45);c=mix(c,(.62,.42,.13),v*.85);c=mix(c,(.25,.17,.06),jo*.8);return c,h,v*.20
def os_():
    f=fbm(P*2.8+7,7,190);d1,d2,i=worley((P+.2*fbm(P*4,4,191)[...,None])*7,192);cr=1-ss(d2-d1,.0,.05);h=.6*f-.35*cr;c=mix((.40,.35,.27),(.80,.74,.61),ss(f,.32,.66));c=mix(c,(.06,.05,.045),cr*.85)
    k,e=crater(P,3.1,195,.6);h=h+k;c=mix(c,(.10,.085,.07),np.clip(-k*2.4,0,.85));m=1-ss(fbm(P*1.5,5,197),.40,.45);c=mix(c,(.018,.016,.015),m*.94);return c,h*(1-m*.9),0*f
T={'verre':(verre,3.),'jardin':(jardin,3.2),'braise':(braise,3.),'cuivre':(cuivre,3.),'marbre':(marbre,2.4),'os':(os_,3.)}
if __name__=="__main__":
  for n in (sys.argv[1].split(',') if len(sys.argv)>1 else T):
      f,am=T[n];c,h,g=f();h=np.asarray(h,np.float32);dx=(np.roll(h,-1,1)-np.roll(h,1,1))*W/(4*np.pi)/np.maximum(np.sin(TH),.12);dy=(np.roll(h,-1,0)-np.roll(h,1,0))*H/(2*np.pi);dy[0]=dy[-1]=0
      k=am*.055;l=np.sqrt((dx*k)**2+(dy*k)**2+1);m=np.stack([-dx*k/l*.5+.5,-dy*k/l*.5+.5,np.asarray(g)],-1);ao=np.clip(1-.9*np.clip(-(h-np.asarray(Image.fromarray(h).resize((64,32),Image.BOX).resize((W,H),Image.BICUBIC)))*1.5,0,.5),.4,1)
      s=lambda x:(np.clip(x,0,1)*255+.5).astype(np.uint8);Image.fromarray(s(np.clip(c*ao[...,None],0,1)**(1/2.2))).save(OUT+f'monde_{n}_d.jpg',quality=93);Image.fromarray(s(m)).save(OUT+f'monde_{n}_m.png');print(n,'ok',flush=True)
