"""Ambiances en boucle parfaite."""
import sys; from musiques import *; import dsp
def vent(D,f,a,q,pan,seed_):
    """rafales périodiques sur D : la boucle ne se devine pas"""
    r=np.random.default_rng(seed_);n=n_(D);u=np.arange(n)/n;c=np.zeros(n)
    for k in range(1,9): c+=r.normal()/k**.6*np.sin(2*np.pi*k*u+r.uniform(0,6))
    c/=np.abs(c).max();x=np.tile(pink(D),2);y=svf(x,np.tile(f*2**(c*.9),2),q)[n:]   # 2e tour : filtre en régime établi
    return y*(.35+.65*(c*.5+.5)**1.5)*a,pan
def jonction(x,D,X=1.5):
    """fondu enchaîné à puissance constante : x dure D+X"""
    n,k=n_(D),n_(X);o=x[:,:n].copy();w=np.sin(np.linspace(0,np.pi/2,k));o[:,:k]=o[:,:k]*w+x[:,n:n+k]*np.cos(np.linspace(0,np.pi/2,k));return o
def base(D): return np.zeros((2,n_(D)))
def cellule():
    D=24;o=base(D+8);l=np.stack([lp(brown(D+1.5),110),lp(brown(D+1.5),110)]);o[:,:n_(D)]+=.5*jonction(l,D)
    for p in (-.8,.8):
        y,_=vent(D,240,.5,2.5,p,int(p*10)+30);add(o,y,0,.35,p)
    for i in range(7): add(o,reverb(modal([R(900,1500),R(2100,3000)],[1,.4],[.05,.03],.4),'cath',.9),R(0,D),.10,R(-.8,.8))  # gouttes
    for i in range(5): add(o,reverb(link(R(.8,1.4)),'cath',.9),R(0,D),.10,R(-.9,.9))
    for i in range(4): add(o,reverb(grains(1.2,30,(300,2000)),'cath',.6),R(0,D),.10,R(-.9,.9))
    return wrap(o,D),-30
def espace():
    D=30;o=base(D+9);l=np.stack([lp(brown(D+1.5),70),lp(brown(D+1.5),70)]);o[:,:n_(D)]+=.6*jonction(l,D)
    u=np.arange(n_(D))/n_(D)
    for i,f in enumerate([36.7,55,73.4,110.2,146.6,220.4]):
        k=round(f*D);o[:,:n_(D)]+=np.stack([np.sin(2*np.pi*k*u+i),np.sin(2*np.pi*(k+1)*u+i*2)])*(.5+.5*np.sin(2*np.pi*(1+i%3)*u+i))*.22/(1+i*.5)
    for i in range(6): add(o,reverb(modal([R(500,1800)],[1],[1.6],4),'space',.9),R(0,D),.035,R(-.9,.9))
    for i in range(3): add(o,reverb(lp(thump(60,28,2,.2,.6)+.3*metal(140,2,.9,.8),500),'space',.8),R(0,D),.25,R(-.6,.6))
    return wrap(o,D),-31
def vent_ile():
    D=36;o=base(D+9)
    for f,a,q,p,s in [(180,1.,1.4,-.5,1),(210,1.,1.4,.5,2),(520,.6,3.,-.8,3),(610,.6,3.,.8,4),(2600,.22,1.2,-.6,5),(3000,.22,1.2,.6,6)]:
        y,_=vent(D,f,a,q,p,s);add(o,y,0,.5,p)
    for i in range(4): add(o,lp(reverb(bell([73.4,110,146.8,87.3][i],8,3,.15,.75),'cath',1.,.15),900),R(0,D),.05,R(-.8,.8))
    return wrap(o,D),-27
def feu():
    D=16;o=base(D+3);l=np.stack([lp(brown(D+1.5),320),lp(brown(D+1.5),320)]);f=1+.35*np.interp(np.arange(l.shape[1])/SR,np.arange(0,D+2,.12),dsp.rng.normal(0,1,len(np.arange(0,D+2,.12))));o[:,:n_(D)]+=.5*jonction(l*f,D)
    h=np.stack([bp(noise(D+1.5),900,6000),bp(noise(D+1.5),900,6000)]);o[:,:n_(D)]+=.05*jonction(h,D)
    for i in range(230):
        d=.08;add(o,bp(noise(d),R(700,2500),R(4000,9000))*ad(d,.0004,R(.001,.009)),R(0,D),R(.1,1)**3*1.6,R(-.6,.6))
    return wrap(o,D),-27
if __name__=='__main__':
    for n in ('cellule','espace','vent_ile','feu'):
        dsp.seed(zlib.crc32(n.encode())%10**6);x,l=globals()[n]();x=ogg('amb_'+n,x,l,6,loop=True);print(n,x.shape[1]/SR,flush=True)
