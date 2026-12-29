"""Effets de la 1.5.0 (grands pouvoirs, mises à mort) : python3 sfx5.py [filtre]"""
import sys,zlib,dsp; from dsp import *; from sfx import *; import sfx as SX
from sfx2 import larg
from orch import ens,hz,taiko
SX.REG.clear(); sfx=SX.sfx
def crac(d,n,f=(1400,6500),t1=.4,k=(.01,.12)):
    x=np.zeros(n_(d))
    for _ in range(n): a=R(*f);add(x,modal([a,a*1.63,a*2.41],[1,.6,.35],[R(*k),k[0]*2,k[0]],.5),R(0,t1)**1.3*t1**-.3,R(.1,.6))
    return x
def monte(d,f0,f1,q=1.6): return svf(pink(d),np.geomspace(f0,f1,n_(d)),q)*np.linspace(0,1,n_(d))**2.2
def foudre(d,n=26,t1=.5):
    x=np.zeros(n_(d))
    for _ in range(n): q=R(.015,.07);add(x,bp(noise(q),R(300,1600),R(4000,11000))*ad(q,.0003,R(.002,.014)),R(0,t1),R(.2,1))
    return x
def choeur(notes,d,e,g=1.):
    x=np.zeros((2,n_(d)))
    for n,k in notes: add(x,ens(n,d,'oh',4,.35,1.2,(.5,.7),.8),0,k*g)
    return x*env(e,d)
@sfx('ult_charge',1,rms=-13,stereo=True)
def f(i):
    # tout se retient : le grave monte, l'air s'en va, puis plus rien une fraction de seconde avant le coup
    d=1.42;x=np.zeros((2,n_(d)));add(x,larg(1.4*monte(1.28,70,900)+.9*monte(1.28,900,5200,2.2)*.5),0);add(x,larg(sweep(28,74,1.28,.9)*np.linspace(0,1,n_(1.28))**1.4*1.1),0);add(x,choeur([('D3',.5),('A3',.4),('D4',.3)],1.28,[(0,0),(1.2,1),(1.28,0)]),0,.7);add(x,larg(foudre(1.2,22,1.1)*np.linspace(.1,1,n_(1.2))),0,.5)
    x[:,n_(1.27):]*=np.exp(-np.arange(x.shape[1]-n_(1.27))/(SR*.012));return x
@sfx('ult_coup',1,rms=-7,peak=.9,stereo=True)
def f(i):
    d=4.6;x=np.zeros((2,n_(d)));add(x,larg(4.2*thump(96,21,3.4,.09,.62)+1.8*sat(lp(noise(3.4),1500)*ad(3.4,.0008,.13),2.2)+1.2*bp(noise(3.4),1500,9000)*ad(3.4,.0004,.03)),0);add(x,larg(stone(6,1.6)*1.4+crac(1.6,60,(700,5200),1.2)*.8),.02)
    for k in range(12): add(x,larg(stone(R(3,6),1.1)*.9+thump(R(60,90),30,1.1,.05,.12)),.06+k*.052,.85*(1-k*.06),R(-.5,.5))
    add(x,larg(svf(brown(4.2),env([(0,900),(.8,380),(4.2,70)],4.2),.9)*env([(0,1),(.6,.7),(4.2,0)],4.2)*1.8),.02);add(x,choeur([('D2',1.),('A2',.7),('D3',.7),('F3',.5),('D4',.35)],2.6,[(0,0),(.03,1),(.9,.6),(2.6,0)]),.01,.8);return reverb(sat(x,1.25),'cath',.24)
@sfx('ult_appel',1,rms=-14,stereo=True)
def f(i):
    d=2.2;x=np.zeros((2,n_(d)));add(x,choeur([('D3',.7),('F3',.5),('A3',.6),('C#4',.4),('E4',.35)],2.,[(0,0),(.55,.6),(.85,1),(2.,0)]),0,1.);add(x,larg(monte(.95,200,3800,2.)),0,.7)
    for k in range(26): a=R(1800,6200);add(x,modal([a,a*2.76],[1,.4],[R(.08,.35),.05],.7),.5+R(0,1.2),R(.02,.10),R(-.9,.9))
    add(x,larg(thump(74,30,1.2,.1,.3)),.55,1.4);return reverb(x,'cath',.32)
@sfx('ult_chute',1,rms=-13,stereo=True)
def f(i):
    # douze sifflements qui descendent, l'un après l'autre
    d=2.7;x=np.zeros((2,n_(d)))
    for k in range(13):
        q=.62 if k<12 else .95;w=svf(noise(q),np.geomspace(R(4200,6800),R(500,900),n_(q)),6.)*np.linspace(0,1,n_(q))**1.6+.5*svf(pink(q),np.geomspace(1400,160,n_(q)),1.2)*np.linspace(0,1,n_(q))**2;add(x,fadeout(w,.03),.22+k*.115+(.22 if k==12 else 0),.55 if k<12 else 1.1,R(-.8,.8))
    return x
@sfx('ult_impact',1,rms=-7.5,peak=.9,stereo=True)
def f(i):
    d=4.2;x=np.zeros((2,n_(d)));add(x,larg(3.8*thump(82,19,3.2,.12,.7)+2.*sat(lp(noise(3.2),1100)*ad(3.2,.001,.2),2.)+.9*bp(noise(3.2),900,8000)*ad(3.2,.0005,.05)),0);add(x,larg(crac(2.6,70,(500,4200),1.9)*.8+grains(2.6,env([(0,200),(.4,120),(2.6,4)],2.6),(300,3800),(.005,.05))*.35),.05);add(x,larg(svf(brown(3.9),env([(0,1400),(.7,420),(3.9,80)],3.9),.9)*env([(0,1),(1.,.55),(3.9,0)],3.9)*1.6),.03);return reverb(sat(x,1.2),'cath',.22)
@sfx('ult_souffle',1,rms=-17,stereo=True)
def f(i): d=.72;return larg(monte(d,120,2400,1.4)[::1]*env([(0,.2),(.55,1),(.62,.9),(d,0)],d)+.5*sweep(150,60,d,.5)*np.linspace(0,1,n_(d)))
@sfx('arret_debut',1,rms=-10,peak=.88,stereo=True)
def f(i):
    # une cloche avalée : l'attaque sonne, puis le son ralentit jusqu'à s'arrêter
    d=3.2;t=t_(d);v=np.exp(-t*1.5);ph=2*np.pi*np.cumsum(v)/SR;x=sum(g*np.sin(ph*f) for f,g in((196,1.),(392.6,.6),(587,.45),(823,.34),(1180,.22),(1652,.14)))*np.exp(-t*1.1);x=x+2.6*thump(88,24,d,.06,.4)+.8*bp(noise(d),1200,9000)*ad(d,.0005,.03)
    n=int(SR*2.6);g=np.zeros(n_(d));k=0.
    for j in range(16): q=.05;add(g,modal([2100*.97**j,3650*.97**j],[1,.5],[.014,.008],q),k,1.1*(1-j/17));k+=.055*1.16**j
    return reverb(larg(x+.5*g),'cath',.34)
@sfx('arret_coup',3,rms=-16)
def f(i): d=.5;return .9*thump(R(150,170),62,d,.02,.05)+.7*modal([R(900,1000),R(1500,1640),R(2500,2700)],[1,.5,.3],[.05,.03,.02],d)+.5*bp(noise(d),1800,8000)*ad(d,.0004,.006)
@sfx('arret_fin',1,rms=-7.5,peak=.9,stereo=True)
def f(i):
    # le temps revient d'un coup, tous les chocs retenus partent ensemble
    d=3.4;x=np.zeros((2,n_(d)));add(x,larg(monte(.26,300,6000,2.)*1.2),0)
    for k in range(9): add(x,larg(2.*thump(R(95,130),30,1.2,.04,.13)+stone(R(2,4),1.2)+sat(bp(noise(1.2),500,7000)*ad(1.2,.0004,.03),1.5)),.24+k*.026,1.-k*.06,R(-.7,.7))
    add(x,larg(3.*thump(78,20,2.8,.1,.5)+crac(2.8,50,(900,6800),1.)*.6),.25);add(x,larg(svf(brown(3.),env([(0,1100),(3.,70)],3.),.9)*env([(0,1),(3.,0)],3.)),.26,1.4);return reverb(sat(x,1.2),'cath',.24)
@sfx('ult_pierre',1,rms=-10,stereo=True)
def f(i):
    d=2.3;x=np.zeros((2,n_(d)));add(x,larg(svf(brown(1.6),np.geomspace(90,420,n_(1.6)),1.2)*np.linspace(.1,1,n_(1.6))**1.4*2.),0)
    for k in range(46): u=R(0,1)**.6;add(x,stone(R(1.4,4.5),.7)*.8+thump(R(80,130),44,.7,.02,.06)*.5,.25+u*1.1,R(.2,.8)*(.3+.7*u),R(-.8,.8))
    add(x,larg(grains(1.7,env([(0,20),(1.1,260),(1.7,0)],1.7),(300,2800),(.006,.06))*.5),.1);return reverb(x,'cell',.2)
@sfx('ult_rugit',1,rms=-7.5,peak=.9,stereo=True)
def f(i):
    # la montagne : un cri qui n'a plus rien d'humain, posé sur un éboulement
    d=3.6;m=2.5;t=t_(m);f0=np.interp(t,[0,.18,1.1,m],[46,78,66,38])*(1+.03*np.sin(2*np.pi*23*t));ph=np.cumsum(f0)/SR%1;g=np.where(ph<.4,np.sin(np.pi*ph/.4)**2,0);g=np.diff(g,prepend=0)*SR/2200+.35*noise(m)*(.3+.7*(ph<.4));o=sum(svf(g,np.interp(t,[0,.2,1.4,m],a),q)*k for a,q,k in(([260,620,540,240],5,1.),([700,1150,980,600],6,.6),([2100,2600,2300,1700],7,.28)));o=sat(o/np.abs(o).max()*env([(0,0),(.09,1),(1.3,.85),(m,0)],m),3.)
    x=np.zeros((2,n_(d)));add(x,larg(o),0,1.1);lo=np.interp(np.arange(n_(m))*.62,np.arange(n_(m)),o)*env([(0,1),(m*.8,1),(m,0)],m);add(x,larg(lo),.012,.9);add(x,larg(3.*thump(70,20,3.,.12,.6)+svf(brown(3.),300,.9)*env([(0,1),(3.,0)],3.)*1.4),0);add(x,larg(crac(2.4,40,(500,3000),1.8)*.5),.05);return reverb(sat(x,1.2),'cath',.3)
@sfx('esquive_parfaite',1,rms=-13,stereo=True)
def f(i):
    d=1.5;t=t_(d);x=larg(whoosh(d,3200,140,.10,1.)*1.1+.9*sweep(190,34,d,.35)*env([(0,0),(.03,1),(.8,.4),(d,0)],d));add(x,larg(modal([1320,2640*1.01,3970],[1,.5,.25],[.5,.3,.18],1.3)),.0,.22);add(x,larg(monte(.4,4200,500,2.)),.55,.35);return reverb(x,'cath',.3)
@sfx('acheve',3,rms=-8.5,peak=.9,stereo=True)
def f(i):
    d=2.;x=np.zeros((2,n_(d)));add(x,larg(3.*thump(R(105,120),27,1.8,.045,.24)+1.6*stone(R(3.4,4.6),1.4)[:n_(1.4)].sum()*0+1.7*sat(bp(noise(1.8),300,6500)*ad(1.8,.0004,.04),2.)),0);add(x,stone(R(3.4,4.6),1.4)*1.5,0,1.,-.1);add(x,larg(crac(1.4,34,(1200,7000),.5)*.9),.01);add(x,larg(grains(1.2,env([(0,240),(.2,120),(1.2,0)],1.2),(500,4200),(.004,.03))*.5),.03);return reverb(sat(x,1.2),'cell',.16)
@sfx('rage',1,rms=-15,stereo=True)
def f(i): d=1.1;x=larg(1.6*thump(64,34,d,.05,.2)+.5*foudre(d,16,.22)+.5*svf(brown(d),260,2.)*ad(d,.02,.25));add(x,choeur([('D2',.8),('A2',.5)],1.,[(0,0),(.06,1),(1.,0)]),0,.6);return x
if __name__=='__main__':
    s=open(SX.__file__).read();SX.FILTRE=sys.argv[1] if len(sys.argv)>1 else '';exec(compile(s[s.index("if __name__=='__main__':"):],'s','exec'),{**vars(SX),'__name__':'__main__'})
