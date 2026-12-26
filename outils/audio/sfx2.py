"""Effets du chapitre II : python3 sfx2.py [filtre]"""
import sys,zlib,dsp; from dsp import *; from sfx import *; import sfx as SX
SX.REG.clear()
def larg(x): return np.stack([x,x]) if x.ndim==1 else x
@SX.sfx('vol_vent',1,rms=-21,loop=5.)
def f(i): d=6.5;x=np.stack([svf(pink(d),420+160*np.sin(2*np.pi*t_(d)/5*k+k),.9) for k in(1,2)]);x+=.8*lp(brown(d),140);w=np.ones(n_(d));k=n_(1.5);w[:k]=np.sin(np.linspace(0,np.pi/2,k));w[-k:]=np.cos(np.linspace(0,np.pi/2,k));return x*w
@SX.sfx('rayon_boucle',1,rms=-14,loop=3.)
def f(i):
    d=4.;t=t_(d);y=sum(np.sin(2*np.pi*f*t+3*np.sin(2*np.pi*(k+1)/3*t))*g for k,(f,g) in enumerate([(48.0,1.),(73.3333,.7),(97.3333,.5),(146.6667,.35),(221,.2)]));x=np.stack([sat(y,1.4)*.6,sat(y,1.4)*.6]);x+=np.stack([bp(noise(d),300,3200) for _ in(0,1)])*.35*(.7+.3*np.sin(2*np.pi*11*t))
    w=np.ones(n_(d));k=n_(1.);w[:k]=np.sin(np.linspace(0,np.pi/2,k));w[-k:]=np.cos(np.linspace(0,np.pi/2,k));return x*w
@SX.sfx('rayon_debut',1,rms=-11)
def f(i): d=1.5;x=whoosh(d,1800,120,.2,1.2)+1.6*thump(140,32,d,.12,.35)+.3*np.sin(2*np.pi*np.cumsum(env([(0,900),(.25,60),(d,48)],d))/SR)*ad(d,.01,.4);return reverb(sat(x,1.2),'cath',.2)
@SX.sfx('bang',2,rms=-9)
def f(i): d=2.4;x=2.4*thump(R(110,125),24,d,.08,.35)+1.3*sat(bp(noise(d),200,5000)*ad(d,.0005,.06),2)+svf(pink(d),200+3000*np.exp(-t_(d)/.25),.9)*ad(d,.01,.5);return reverb(sat(x,1.2),'cath',.22)
@SX.sfx('main_noire',2,rms=-13)
def f(i):
    d=1.4;x=(whoosh(d,90,700,.7,1.4)+.8*sweep(38,90,d,.9)*env([(0,0),(.9,1),(1.05,.1),(d,0)],d));add(x,grains(1.,env([(0,40),(.8,220),(1.,0)],1.),(200,2200)),.05,.4);add(x,stone(2.8,.6),.85,.6);return reverb(x,'cath',.2)
@SX.sfx('lancer',2,rms=-11)
def f(i): d=1.1;return reverb(whoosh(d,160,R(1300,1700),.18,.9)*1.2+1.3*thump(120,40,d,.05,.14),'cath',.14)
@SX.sfx('monde_fissure',2,rms=-8,stereo=True)
def f(i):
    d=4.5;x=larg(1.8*thump(60,21,d,.3,.9)+.8*lp(brown(d),160)*env([(0,1),(1.5,.5),(d,0)],d))
    for k in range(18): add(x,stone(R(2,5),1.,R(.8,1.6))+1.1*thump(R(70,120),R(26,40),1.,.04,.1),R(0,2.4)**1.15,R(.3,.8),R(-.9,.9))
    for q in(-.8,.8): add(x,grains(3.,env([(0,400),(.4,120),(3.,0)],3.),(300,5200),(.002,.02)),0,.45,q)
    return reverb(sat(x,1.1),'cath',.25)
@SX.sfx('monde_explose',1,rms=-5.5,peak=.89,stereo=True)
def f(i):
    d=9.5;t=t_(d);x=larg(3.2*thump(70,16,d,.5,1.6)+2.*sat(lp(noise(d),1800)*ad(d,.001,.35),2.4)+1.6*lp(brown(d),200)*env([(0,1),(3,.7),(d,0)],d))
    add(x,larg(2.6*thump(58,15,5.,.6,1.6)),.62,1.)
    for k in range(46): add(x,stone(R(2.5,7),1.4,R(.5,1.3))+1.4*thump(R(60,110),R(20,38),1.4,.05,.16),R(.1,2.3)**1.6,R(.15,.8),R(-1,1))
    for q in(-.9,-.3,.3,.9): add(x,grains(8.,env([(0,360),(1.,260),(4.,90),(8.,0)],8.),(120,3600),(.004,.05)),.05,.45,q)
    x+=.30*sum(np.sin(2*np.pi*f*t+k) for k,f in enumerate((36.7,55,73.4,77.8)))*env([(0,0),(1.5,1),(6,.4),(d,0)],d);return reverb(sat(x,1.15),'space' if False else 'cath',.3)
@SX.sfx('trou_noir',1,rms=-9,stereo=True)
def f(i):
    d=4.6;x=np.zeros((2,n_(d)))
    for c in(0,1): x[c]=1.2*lp(brown(d),120)*env([(0,.2),(3.2,1),(3.6,0),(d,0)],d)+svf(pink(d),env([(0,200),(3.3,2600),(3.55,150),(d,90)],d),2.2)*env([(0,.1),(3.2,1),(3.5,0),(d,0)],d)
    x+=.4*np.sin(2*np.pi*np.cumsum(env([(0,52),(3.4,24),(d,20)],d))/SR)*env([(0,0),(.6,1),(3.4,1),(3.6,0),(d,0)],d);add(x,larg(3.*thump(90,18,1.1,.1,.4)+1.5*sat(lp(noise(1.1),3000)*ad(1.1,.001,.12),2)),3.45,1.);return reverb(sat(x,1.),'cath',.22)
@SX.sfx('la_fin',1,rms=-6,peak=.88,stereo=True)
def f(i):
    d=8.;t=t_(d);x=np.zeros((2,n_(d)));k=sum(np.sin(2*np.pi*f*t+j)*g for j,(f,g) in enumerate([(73.4,1),(110,.8),(146.8,.7),(174.6,.6),(220,.6),(293.7,.5),(440,.25)]));x+=.35*sat(k,.8)*env([(0,0),(1.5,1),(1.62,0),(d,0)],d);x+=np.stack([svf(pink(d),env([(0,300),(1.55,5000),(1.65,200),(d,80)],d),1.3) for _ in(0,1)])*env([(0,0),(1.55,1),(1.62,0),(d,0)],d)
    add(x,larg(3.6*thump(80,14,6.,.6,1.7)+1.8*sat(lp(noise(6.),2400)*ad(6.,.001,.3),2.2)),1.95,1.);add(x,1.6*bell(36.7,6.,3.5,.8,.9),1.95,1.);return reverb(sat(x,1.1),'cath',.35)
@SX.sfx('faille',1,rms=-12,stereo=True)
def f(i):
    d=5.;x=np.stack([svf(pink(d),env([(0,3200),(1.,300),(2.4,1500),(d,120)],d),3.) for _ in(0,1)])*env([(0,1),(.3,.3),(2.2,1),(d,0)],d)
    for k in range(14): add(x,modal([R(600,2600),R(2700,5200)],[1,.6],[.5,.2],1.2),R(0,2.6),R(.05,.18),R(-.9,.9))
    add(x,larg(2.*thump(70,22,3.,.3,.8)),2.1,1.);return reverb(x,'cath',.4)
@SX.sfx('aile',4,rms=-20)
def f(i): d=.7;x=whoosh(d,260,R(900,1300),.35,1.);add(x,metal(R(700,1100),.4,.12,.9,8),.1,.12);return reverb(x,'cell',.12)
@SX.sfx('trait_or',3,rms=-15)
def f(i): d=.9;f0=R(620,720);x=np.sin(2*np.pi*np.cumsum(env([(0,f0*2.4),(.16,f0),(d,f0*.7)],d))/SR)*ad(d,.002,.10)*.5+whoosh(d,2600,500,.12,1.4)*.7+.9*thump(180,70,d,.02,.05);return reverb(x,'cath',.2)
@SX.sfx('corne_drakkar',1,rms=-13)
def f(i): x=horn(73.4,3.2,.25,.9)+.8*horn(110.,3.2,.35,.8);return reverb(x,'cath',.45)
@SX.sfx('drakkar_brise',1,rms=-7.5,stereo=True)
def f(i):
    d=5.;x=larg(2.2*thump(85,22,d,.2,.8)+1.4*sat(lp(noise(d),2600)*ad(d,.001,.14),2.2))
    for k in range(20): add(x,metal(R(90,320),2.,R(.3,.9),.92)+.6*stone(R(1.5,3),2.),R(0,2.2)**1.2,R(.1,.4),R(-.9,.9))
    return reverb(sat(x,1.1),'cath',.25)
@SX.sfx('ancre_brise',1,rms=-8,stereo=True)
def f(i): d=4.;x=larg(1.8*thump(95,28,d,.1,.4)+1.2*bell(110,d,2.6,1.4,.96)+1.*metal(180,d,.9,.95,20));add(x,grains(2.4,env([(0,300),(2.4,0)],2.4),(500,6000),(.002,.02)),.03,.5,.3);return reverb(sat(x,1.1),'cath',.3)
@SX.sfx('pouvoir',1,rms=-9,stereo=True)
def f(i):
    d=6.;t=t_(d);x=np.zeros((2,n_(d)));x+=.3*sum(np.sin(2*np.pi*f*t+j)*g for j,(f,g) in enumerate([(73.4,1),(110,.8),(146.8,.7),(220,.5),(293.7,.35),(349.2,.3)]))*env([(0,0),(2.2,1),(2.4,.3),(d,0)],d);x+=np.stack([svf(pink(d),env([(0,200),(2.2,3400),(2.4,300),(d,100)],d),1.4) for _ in(0,1)])*env([(0,0),(2.2,.9),(2.35,0),(d,0)],d);add(x,larg(2.8*thump(85,20,3.,.2,.9)),2.25,1.);add(x,1.3*bell(73.4,3.6,2.5,.6,.9),2.25);return reverb(sat(x,1.),'cath',.35)
@SX.sfx('verre_casse',3,rms=-13)
def f(i):
    d=1.8;x=bp(noise(d),2500,9000)*ad(d,.0006,.05)
    for k in range(16): add(x,modal([R(1400,6200),R(3000,8000)],[1,.5],[R(.04,.22),.06],.5),R(0,.5)**1.4,R(.1,.4))
    return reverb(x+.8*thump(150,60,d,.02,.05),'cath',.2)
if __name__=='__main__':
    s=open(SX.__file__).read();SX.FILTRE=sys.argv[1] if len(sys.argv)>1 else '';exec(compile(s[s.index("if __name__=='__main__':"):],'s','exec'),{**vars(SX),'__name__':'__main__'})
