"""Rameaux d'épicéa : 4 branches vues de dessus (512 px chacune) dans la moitié gauche de tex/ville_pin.png.
R = clarté des aiguilles, V = neige posée, B = bois, A = découpe. ville_pin_n.png = relief. La moitié droite reçoit les arbres lointains (pins.py)."""
import math,random,sys
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
TEX='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/';S='/tmp/claude-0/s/964121020925/scratchpad/lotc/'
G=2048;F=512                       # taille de dessin, taille finale
def rameau(seed,dens=1.,large=.40,neige=.8,mort=False):
    r=random.Random(seed);sh=Image.new('L',(G,G),0);wo=Image.new('L',(G,G),0);al=Image.new('L',(G,G),0);sn=Image.new('L',(G,G),0);ht=Image.new('L',(G,G),0)
    dsh,dwo,dal,dsn,dht=[ImageDraw.Draw(i) for i in(sh,wo,al,sn,ht)];P=lambda p:(p[0]*G,(1-p[1])*G)
    def trait(a,b,w,c,bois,h):
        q=[P(a),P(b)];w=max(1,int(round(w*G)));dsh.line(q,fill=int(c),width=w);dwo.line(q,fill=bois,width=w);dal.line(q,fill=255,width=w);dht.line(q,fill=int(h),width=w)
    def brin(p,a,L,w,niv,h):
        """tige courbe garnie d'aiguilles ; rend les points"""
        n=max(3,int(L/.012));Q=[p];cb=r.uniform(-.5,.5)*(.6 if niv else .25);tomb=r.uniform(.82,1.12)
        for i in range(n):
            t=i/n;aa=a+cb*(t-.3)+r.uniform(-.05,.05);p=(p[0]+math.sin(aa)*L/n,p[1]+math.cos(aa)*L/n);Q.append(p)
        base=lambda t:tomb*(80+70*t)*(1 if niv>0 else 1.)
        for i in range(n):trait(Q[i],Q[i+1],w*(1-.75*i/n),70+r.uniform(-15,25),255,h)
        if not mort or niv>1:
            nd=int(L/.0028*dens*(.5 if mort else 1))
            for k in range(nd):
                t=(k+r.random())/nd
                if niv==0 and t<.10:continue
                x=t*n;i=min(n-1,int(x));f=x-i;q=(Q[i][0]+(Q[i+1][0]-Q[i][0])*f,Q[i][1]+(Q[i+1][1]-Q[i][1])*f);d=math.atan2(Q[i+1][0]-Q[i][0],Q[i+1][1]-Q[i][1])
                for sg in(-1,1):
                    an=d+sg*r.uniform(.45,1.15);l=r.uniform(.017,.030)*(1-.35*t);m=(q[0]+math.sin(an)*l*.55,q[1]+math.cos(an)*l*.55);e=(m[0]+math.sin(an-sg*.25)*l*.45,m[1]+math.cos(an-sg*.25)*l*.45);c=min(255,base(t)*r.uniform(.72,1.35));trait(q,m,.0026,c*.8,0,h+14);trait(m,e,.0016,c*1.12,0,h+20)
        return Q
    tiges=[]
    prof=lambda t:(max(0,math.sin(min(1,(t+.06)/1.02)**.62*math.pi))**.8)*(1-.30*t)+.05
    # dessous d'abord : tiges basses sombres, puis la branche maîtresse
    axe=[(.5,0.)];a=0.
    for i in range(80):a+=r.uniform(-.045,.045)-a*.06;axe.append((axe[-1][0]+math.sin(a)/80*.985,axe[-1][1]+math.cos(a)/80*.985))
    pos=[];t=.05
    while t<.985:pos.append(t);t+=r.uniform(.016,.030)*(1.6 if mort else 1)
    ordre=list(enumerate(pos));r.shuffle(ordre)
    for k,(i,t) in enumerate(ordre):
        sg=1 if i%2 else -1;x=t*80;j=min(79,int(x));p=axe[j];L=large*prof(t)*r.uniform(.70,1.15);an=sg*(1.12-.55*t+r.uniform(-.14,.14));h=60+90*k/len(ordre);Q=brin(p,an,L,.0055,1,h);tiges.append((Q,L,1))
        if L>.10:
            u=.22
            while u<.93:
                q=Q[int(u*(len(Q)-1))];s2=1 if r.random()<.5 else -1;l2=L*(1-u)*r.uniform(.35,.60)+.025
                if r.random()<(.5 if mort else .92):tiges.append((brin(q,an+s2*r.uniform(.5,.85),l2,.0032,2,h+8),l2,2))
                u+=r.uniform(.07,.13)
    for i in range(80):trait(axe[i],axe[i+1],.013*(1-.8*i/80)+.002,95,255,170)
    if not mort:
        for sg in(-1,1):brin(axe[8],0,.86,.003,1,175)
    tiges.append((axe,1.,0))
    # neige : coussins sur les tiges, interrompus, plus gros vers le cœur
    for Q,L,niv in tiges:
        if r.random()>(neige*(.55 if niv==2 else 1) if niv else 1):continue
        i=0;n=len(Q)
        while i<n:
            pas=r.randint(4,16);R0=r.uniform(.006,.0135)*(1.55 if niv==0 else 1.)*(.75 if niv==2 else 1)*(1.15 if neige>.8 else .9)
            ph=r.uniform(0,9);e=1.45 if niv==1 else 1.25 if niv==0 else .95
            for jj in range(i*5,min(n-1,i+pas)*5):
                j=jj//5;f=jj/5-j;t=(jj/5-i)/pas;px=Q[j][0]+(Q[j+1][0]-Q[j][0])*f;py=Q[j][1]+(Q[j+1][1]-Q[j][1])*f
                if niv==0 and py<.07:continue
                R=R0*e*(.45+.55*math.sin(math.pi*min(1,t+.12)))*(1-.35*j/n)*(min(1,L*2.2+.45) if niv else 1)*(1+.28*math.sin(jj*.23+ph)+.18*math.sin(jj*.61+ph*2));x,y=P((px,py));R=max(1,min(R,.026)*G);dsn.ellipse([x-R,y-R*.9,x+R,y+R*.9],fill=255)
            i+=pas+r.randint(1,7 if niv else 4)
    A=[np.asarray(q,np.float32)/255 for q in(sh,wo,al,sn,ht)]
    m=A[3]>.5;m=ndi.gaussian_filter(m.astype(np.float32),11)>.40;di=ndi.distance_transform_edt(m);hs=np.sqrt(np.clip(di/52,0,1.4))
    sha,woo,alp,_,hh=A;ne=ndi.gaussian_filter(m.astype(np.float32),1.5)
    H=ndi.gaussian_filter(hh,1.2)*.9*alp;H=H*(1-ne)+(.75+hs*.95+ndi.gaussian_filter(np.random.default_rng(seed).normal(size=(G,G)),14)*1.6)*ne
    # clarté : prémultipliée puis étalée, pour des mips sans liseré
    q=G//F
    def red(x):return x.reshape(F,q,F,q).mean((1,3))
    a_=red(alp);w=np.maximum(a_,1e-4);s_=red(sha*alp)/w;b_=red(woo*alp)/w
    for _ in range(24):
        k=a_>.02;nb=ndi.uniform_filter(np.where(k,s_,0),5)/np.maximum(ndi.uniform_filter(k.astype(np.float32),5),1e-3);s_=np.where(k,s_,nb);a2=ndi.uniform_filter(k.astype(np.float32),5)>0;kk=a2&~k;s_=np.where(kk,nb,s_);break
    s_=np.where(a_>.02,s_,.42)
    Hf=ndi.gaussian_filter(red(H),.6);dx=(np.roll(Hf,-1,1)-np.roll(Hf,1,1))*3.2;dy=(np.roll(Hf,-1,0)-np.roll(Hf,1,0))*3.2;N=np.dstack([-dx,dy,np.ones_like(Hf)]);N/=np.linalg.norm(N,axis=2,keepdims=True)
    nei=red(ne);bord=np.minimum(1,np.minimum.reduce([np.mgrid[:F,:F][0],F-1-np.mgrid[:F,:F][0],np.mgrid[:F,:F][1],F-1-np.mgrid[:F,:F][1]])/3);bord[-6:]=1;bord[:,:3]=0;bord[:,-3:]=0
    return np.dstack([s_,nei*bord,b_,np.clip(a_*1.25,0,1)*bord]),N*.5+.5
if __name__=='__main__':
    C=[rameau(3,1.,.42,.85),rameau(11,1.,.36,.95),rameau(23,.85,.46,.62),rameau(37,.7,.40,.45,True)]
    T=np.zeros((1024,2048,4),np.float32);N=np.zeros((1024,2048,3),np.float32);N[...]=(.5,.5,1.)
    for i,(c,n) in enumerate(C):x,y=i%2*F,i//2*F;T[y:y+F,x:x+F]=c;N[y:y+F,x:x+F]=n
    np.savez_compressed(S+'rameaux.npz',T=T[:,:1024],N=N[:,:1024])
    im=Image.fromarray((T*255+.5).astype(np.uint8));im.save(TEX+'ville_pin.png');Image.fromarray((N*255+.5).astype(np.uint8)).save(TEX+'ville_pin_n.png')
    s,g,b,a=[T[:,:1024,i:i+1] for i in range(4)];ne=np.array([.055,.105,.075]);c=(ne*(1-b)+np.array([.13,.09,.06])*b)*s*2.4;f=np.maximum(a,g);c=c*(1-g)+np.array([.80,.85,.92])*g*(.6+.4*N[:,:1024,1:2]*1.3);v=np.array([.33,.38,.45])*(1-f)+c*f
    Image.fromarray((np.clip(v,0,1)**(1/1.6)*255).astype(np.uint8)).save(S+'rameaux.png')
