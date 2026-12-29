"""Effets du chapitre III : python3 sfx3.py [filtre]"""
import sys,zlib,dsp; from dsp import *; from sfx import *; import sfx as SX
from sfx2 import larg
from orch import ens,hz,taiko
SX.REG.clear(); sfx=SX.sfx
_ct=dsp.cut_tail
def _coupe(x,db=-50): y=_ct(x,db);return fadeout(y,min(.3,y.shape[-1]/SR*.12))   # queues plus courtes : poids de l'APK
dsp.cut_tail=_coupe
VO_={'a':[(760,1,90),(1250,.6,110),(2600,.25,170)],'e':[(480,1,80),(1900,.5,120),(2600,.3,170)],'o':[(470,1,80),(850,.6,100),(2500,.12,170)],'i':[(320,1,70),(2250,.45,130),(3000,.3,180)],'u':[(340,1,70),(750,.3,90),(2300,.06,170)]}
def bouche(f,voy,souffle=.12,fem=1.,tension=.5):
    """voix humaine : source glottique bruitée (f par échantillon) à travers des formants qui glissent. voy = [(t,voyelle)]"""
    n=len(f);j=np.interp(np.arange(n),np.arange(0,n+400,400),dsp.rng.normal(0,.007,len(np.arange(0,n+400,400))));ph=np.cumsum(f*(1+j))/SR%1
    oq=.62-.2*tension;g=np.where(ph<oq,np.sin(np.pi*ph/oq)**2,0);g=np.diff(g,prepend=0)*SR/2200;g+=souffle*dsp.rng.standard_normal(n)*(.3+.7*(ph<oq));o=np.zeros(n);ts=[a for a,_ in voy]
    for k in range(3):
        fc=np.interp(np.arange(n)/SR,ts,[VO_[v][k][0]*fem for _,v in voy]);ga=np.interp(np.arange(n)/SR,ts,[VO_[v][k][1] for _,v in voy]);o+=svf(g,fc,7+3*k)*ga*(.6+.4*k)
    return o
def glisse(pts,d): p=np.array(pts,float);return np.exp(np.interp(t_(d),p[:,0],np.log(p[:,1])))
def boucle_(x,D,X=1.): 
    x=larg(x);n,k=n_(D),n_(X);o=x[:,:n].copy();w=np.sin(np.linspace(0,np.pi/2,k));o[:,:k]=o[:,:k]*w+x[:,n:n+k]*np.cos(np.linspace(0,np.pi/2,k));return o
def crac(d,n,f=(1400,6500),t1=.4,k=(.01,.12)):
    x=np.zeros(n_(d))
    for _ in range(n): a=R(*f);add(x,modal([a,a*1.63,a*2.41],[1,.6,.35],[R(*k),k[0]*2,k[0]],.5),R(0,t1)**1.3*t1**-.3,R(.1,.6))
    return x
@sfx('pas_neige',4,rms=-16)
def f(i):
    d=.6;x=1.1*thump(R(70,82),36,d,.03,.07);m=.26;g=np.zeros(n_(m))
    for _ in range(int(R(46,60))): q=.03;add(g,bp(noise(q),R(700,1800),R(2600,6500))*ad(q,.0006,R(.002,.006)),R(.004,.2)*R(.4,1),R(.15,.9))
    g*=env([(0,0),(.015,1),(.09,.55),(.14,.8),(m,0)],m);add(x,g,.004,.55);add(x,svf(pink(.22),R(380,460),4)*env([(0,0),(.05,1),(.22,0)],.22),.02,.35);return x
@sfx('foyer_allume',1,rms=-6.5,peak=.88,stereo=True)
def f(i):
    d=5.;t=t_(d);x=np.zeros((2,n_(d)))
    for c in(0,1): x[c]+=svf(pink(d),env([(0,120),(.75,900),(.95,1700),(2.,700),(d,260)],d),1.1)*env([(0,.05),(.75,.8),(.85,1.3),(1.6,.8),(3.2,.4),(d,0)],d)+1.1*lp(brown(d),210)*env([(0,.1),(.8,.7),(.95,1.4),(2.6,.7),(d,0)],d)*(1+.25*np.interp(t,np.arange(0,d+.1,.07),dsp.rng.normal(0,1,len(np.arange(0,d+.1,.07)))))
    add(x,larg(3.4*thump(86,26,3.2,.16,.7)+1.2*sat(lp(noise(3.2),1600)*ad(3.2,.004,.16),1.6)),.82,1.)
    for k,(n,g) in enumerate([('D2',.9),('A2',.8),('D3',.8),('F#3',.6),('A3',.6),('D4',.5),('A4',.25)]): add(x,ens(n,2.8,'oh' if k>2 else 'cor',3,.5,1.4,(.5,.7),.8),.8,g*.42)
    for k in range(70): q=.08;add(x,bp(noise(q),R(700,2500),R(4000,9000))*ad(q,.0004,R(.001,.009)),.85+R(0,3.6)**1.1*.9,R(.1,1)**3*1.3,R(-.8,.8))
    return reverb(sat(x,1.1),'cath',.26)
@sfx('foyer_boucle',1,rms=-20,loop=6.)
def f(i):
    D=6.;d=D+1.;g=np.arange(0,d+.2,.11);x=lp(brown(d),260)*(1+.35*np.interp(t_(d),g,dsp.rng.normal(0,1,len(g))))+.16*bp(noise(d),500,3800)*(1+.4*np.interp(t_(d),g,dsp.rng.normal(0,1,len(g))))+.7*svf(pink(d),190+60*np.interp(t_(d),g[::3],dsp.rng.normal(0,1,len(g[::3]))),1.6);o=boucle_(x,D)
    for _ in range(85): q=.08;add(o,bp(noise(q),R(700,2500),R(4000,9000))*ad(q,.0004,R(.001,.009)),R(0,D-.1),R(.1,1)**3*2.2)
    return o
@sfx('glace_casse',3,rms=-10)
def f(i): d=1.9;x=sat(bp(noise(d),900,9500)*ad(d,.0005,.045),2)+1.6*thump(R(130,160),42,d,.03,.09)+1.1*crac(d,34,(1100,7200),.55)+.5*grains(d,env([(0,260),(.5,70),(d,0)],d),(900,6000),(.002,.012));return reverb(x,'cath',.17)
@sfx('givre_cri',3,rms=-14)
def f(i):
    # l'air qu'on aspire dans une gorge gelée, puis un reste de voix
    d=1.7;f1=[(0,300),(.5,R(900,1200)),(.75,700),(d,260)];e=env([(0,0),(.45,.8),(.6,1),(.95,.55),(d,0)],d)**1.3;x=sum(g*svf(pink(d),env(f1,d)*r,7) for r,g in((1,1),(2.4,.8),(4.1,.5)))*e
    v=bouche(glisse([(0,R(150,190)),(.6,R(210,260)),(d,R(95,120))],d),[(0,'u'),(.6,'a'),(d,'o')],.9,.9,.2)*env([(0,0),(.55,1),(1.2,.4),(d,0)],d);v/=np.abs(v).max();x=x/np.abs(x).max()+.55*v+.30*hp(v,1200)*np.sign(np.sin(2*np.pi*31*t_(d)));add(x,crac(1.,16,(2200,7500),.8,(.004,.03)),.3,.16);return reverb(x,'cath',.3)
@sfx('givre_mort',2,rms=-12)
def f(i): d=2.8;x=1.2*thump(140,40,d,.04,.12)+1.0*crac(d,46,(1300,7500),1.1)+.8*bp(noise(d),1200,9000)*ad(d,.0006,.05);v=svf(pink(d),env([(0,1100),(1.6,320),(d,220)],d),6)*env([(0,0),(.25,.8),(1.7,.2),(d,0)],d);add(x,v,.1,1.1);add(x,modal([587,880,1174.7],[1,.6,.4],[1.1,.8,.5],2.3),.35,.12);return reverb(x,'cath',.34)
@sfx('colosse_g_pas',2,rms=-8)
def f(i): d=1.9;x=2.6*thump(68,22,d,.07,.26)+.9*sat(lp(noise(d),900)*ad(d,.001,.09),1.6)+.8*stone(4.5,d)+.45*crac(d,18,(900,5000),.35)+.4*grains(d,env([(0,150),(.7,30),(d,0)],d),(400,3000));return reverb(sat(x,1.1),'cath',.16)
@sfx('colosse_g_cri',1,rms=-8,stereo=True)
def f(i):
    d=4.2;e=env([(0,0),(.5,.7),(1.2,1),(2.6,.75),(d,0)],d);x=np.zeros((2,n_(d)))
    for c in(0,1):
        for r,g in((1,1),(.503,.8),(1.49,.35)): v=bouche(glisse([(0,58*r),(1.,R(88,94)*r),(2.6,72*r),(d,38*r)],d),[(0,'u'),(1.,'o'),(2.2,'a'),(d,'u')],.5,.62,.7);x[c]+=g*v/np.abs(v).max()
        x[c]=sat(x[c]/np.abs(x[c]).max(),2.2)*e+.55*svf(pink(d),env([(0,240),(1.2,900),(d,200)],d),3)*e
    x+=.5*larg(lp(brown(d),90))*e;add(x,grains(d,60*e+.01,(300,2600),(.004,.03)),0,.35);add(x,crac(2.,24,(900,5200),1.6),.9,.12);return reverb(x,'cath',.3)
@sfx('chute_debut',1,rms=-12)
def f(i): d=1.5;x=whoosh(d,1500,95,.22,1.)+1.7*sweep(130,30,d,.22)*env([(0,0),(.1,1),(.6,.5),(d,0)],d)+.5*np.sin(2*np.pi*np.cumsum(env([(0,420),(.3,90),(d,60)],d))/SR)*ad(d,.02,.25);add(x,(whoosh(.35,300,1600,.9,1.))*.6,0);return reverb(sat(x,1.05),'cath',.18)
@sfx('chute_vent',1,rms=-18,loop=5.)
def f(i): D=5.;d=D+1.2;u=t_(d)/D*2*np.pi;x=np.stack([svf(pink(d),640+230*np.sin(2*u+k)+120*np.sin(5*u+k),1.0)+.45*svf(pink(d),2300+500*np.sin(3*u+k),1.3)+.9*lp(brown(d),170) for k in(1,2)]);return boucle_(x,D,1.2)
@sfx('mur_pas',4,rms=-12)
def f(i): d=.7;x=1.3*thump(R(104,122),46,d,.02,.06)+.95*stone(R(1.3,1.8),d,1.2);add(x,grains(.45,env([(0,220),(.1,90),(.45,0)],.45),(500,4200),(.002,.010)),.008,.5);add(x,bp(noise(.18),900,4200)*env([(0,0),(.03,1),(.18,0)],.18),.05,.16);return reverb(x,'cell',.1)
@sfx('cratere',2,rms=-6,peak=.88)
def f(i):
    d=3.8;x=larg(3.*thump(96,20,d,.11,.5)+1.8*sat(lp(noise(d),3200)*ad(d,.0006,.10),2.4)+.7*lp(brown(d),190)*env([(0,1),(.8,.4),(d,0)],d))
    for k in range(16): add(x,stone(R(2,5),1.1,R(.6,1.3))+.6*thump(R(70,120),34,1.1,.03,.08),R(.02,1.5)**1.3,R(.2,.7),R(-.9,.9))
    for q in(-.8,.8): add(x,grains(2.8,env([(0,420),(.4,150),(2.8,0)],2.8),(220,4200),(.003,.03)),.02,.45,q)
    return reverb(sat(x,1.2),'cath',.18)
def bois(f,d=.9): return modal([f,f*2.1,f*3.4,f*5.1],[1,.7,.45,.25],[.05,.035,.02,.012],d)+.4*bp(noise(d),f*2,f*9)*ad(d,.0006,.012)
def grince(d,f0,f1,g=1.):
    """frottement sec : saccades de bois et de pierre sous charge"""
    x=np.zeros(n_(d));t=0
    while t<d-.1: u=t/d;add(x,modal([(f0+(f1-f0)*u)*r*R(.97,1.03) for r in(1,1.7,2.9)],[1,.6,.4],[.03,.02,.012],.2),t,R(.3,1));t+=R(.012,.045)*(1.4-u*.6)
    return g*x
@sfx('tour_craque',2,rms=-11)
def f(i):
    d=3.;x=grince(d,R(130,170),R(210,260),.9)*env([(0,.2),(1.2,1),(2.2,.5),(d,0)],d);x=x+1.1*lp(brown(d),110)*env([(0,.2),(1.4,1),(d,0)],d)
    for k in range(4): add(x,stone(R(2.4,4),1.,1.6)+1.2*bois(R(180,300),1.)+1.2*thump(100,34,1.,.04,.12),[.15,1.1,1.45,2.1][k]+R(0,.15),R(.5,1.))
    add(x,grains(2.,env([(0,60),(1.,160),(2.,0)],2.),(300,3200)),.8,.4);return reverb(x,'cath',.2)
@sfx('tour_tombe',1,rms=-6,peak=.88,stereo=True)
def f(i):
    d=8.;x=np.zeros((2,n_(d)));add(x,larg(grince(1.8,170,90,.8)),0,.7);x+=larg(1.3*lp(brown(d),150))*env([(0,.1),(1.5,.8),(2.,1.2),(4.5,.5),(d,0)],d)
    add(x,larg(whoosh(1.4,400,90,.7,.8)),.8,.8)
    for k in range(38): a=1.7+R(0,3.)**1.25*.8;add(x,stone(R(2.5,6.5),1.4,R(.5,1.3))+1.2*thump(R(60,120),R(22,38),1.4,.05,.18)+(.8*bois(R(110,260),1.4) if k%3==0 else 0),a,R(.25,1.)*np.exp(-(a-1.7)*.25),R(-1,1))
    add(x,larg(3.4*thump(76,17,4.,.25,1.1)+1.6*sat(lp(noise(4.),2200)*ad(4.,.001,.22),2.2)),1.9,1.)
    for q in(-.9,0,.9): add(x,grains(5.8,env([(0,420),(1.2,260),(3.5,70),(5.8,0)],5.8),(160,3600),(.004,.05)),1.75,.45,q)
    return reverb(sat(x,1.15),'cath',.24)
def foule(d,n,gen,t0=.3,rv=.35):
    x=np.zeros((2,n_(d)))
    for k in range(n): y,dt=gen(k);y=y/np.abs(y).max();y=lp(y,R(2200,7000));add(x,y,R(0,t0) if dt is None else dt,R(.35,1),R(-1,1))
    return reverb(x,'cath',rv,.8)
@sfx('foule_cri',1,rms=-11,stereo=True)
def f(i):
    def g(k): d=R(.7,1.5);b=R(260,520) if k%3 else R(140,220);return bouche(glisse([(0,b*.8),(.12,b*1.25),(d*.6,b*1.1),(d,b*.7)],d),[(0,'e' if k%2 else 'a'),(d,'a')],R(.15,.4),1.15 if k%3 else .97,.9)*env([(0,0),(.05,1),(d*.6,.8),(d,0)],d),None
    return foule(2.8,26,g,1.)
@sfx('foule_joie',1,rms=-12,stereo=True)
def f(i):
    def g(k): d=R(.9,2.2);b=R(230,420) if k%2 else R(130,210);return bouche(glisse([(0,b*.85),(.25,b*1.2),(d*.7,b*R(1.,1.25)),(d,b*.8)],d),[(0,'o'),(.3,'e' if k%3 else 'a'),(d,'e')],R(.15,.35),1.14 if k%2 else .97,.7)*env([(0,0),(.12,1),(d*.7,.7),(d,0)],d),R(0,1.6)
    x=foule(4.6,34,g)
    for k in range(150): a=.6+R(0,3.2);q=.05;add(x,bp(noise(q),R(700,1300),R(2200,4200))*ad(q,.0006,R(.003,.007)),a,R(.05,.32)*np.exp(-max(a-2.6,0)),R(-1,1))
    return x
def parle(d,b,fem,syl=5.):
    """babil lointain : des syllabes, aucun mot"""
    t=t_(d);n=int(d*syl);ts=np.sort(dsp.rng.uniform(0,d,n));v=[(a,'aeoiu'[int(R(0,5))]) for a in np.r_[0,ts,d]];ph=np.interp(t,np.arange(0,d+.4,.4),dsp.rng.uniform(-.27,.27,len(np.arange(0,d+.4,.4))));e=np.zeros(len(t))
    for a in ts: e+=np.exp(-((t-a)/.06)**2)*R(.5,1)
    g=np.interp(t,np.arange(0,d+1.2,1.2),(dsp.rng.uniform(0,1,len(np.arange(0,d+1.2,1.2)))>.35)*1.);return bouche(b*2**ph,v,.25,fem,.35)*np.clip(e,0,1.2)*lp(g,3)
def brouhaha(D,n,X=1.5):
    x=np.zeros((2,n_(D+X)))
    for k in range(n): h=k%2;y=parle(D+X,R(170,235) if h else R(95,145),R(1.08,1.2) if h else R(.92,1.02),R(4,5.6));y=y/np.sqrt((y**2).mean()+1e-9);add(x,lp(y,R(1100,2600)),0,R(.3,1)*.1,R(-1,1))
    return boucle_(x,D,X)
@sfx('foule_murmure',1,rms=-22,loop=9.)
def f(i): x=brouhaha(9.,18);r=reverb(np.concatenate([x,x],1),'cath',.6,0.)[:,n_(9.):n_(18.)];return x+r
@sfx('enfants_rire',1,rms=-16,stereo=True)
def f(i):
    x=np.zeros((2,n_(3.4)))
    for k in range(4):
        b=R(330,430);t=R(.05,.9)
        for j in range(int(R(5,9))):
            d=R(.10,.15);y=bouche(glisse([(0,b*1.28*(1-.035*j)),(d,b*.95*(1-.035*j))],d),[(0,'i' if k%2 else 'a'),(d,'e')],.35,1.32,.4)*env([(0,0),(.018,1),(d*.5,.7),(d,0)],d);add(x,y/np.abs(y).max(),t,(1-.07*j)*R(.6,1)*(.5+.5*(k<2)),[-.5,.4,.8,-.8][k]);t+=R(.17,.22)
    return reverb(lp(x,6500),'cath',.22)
@sfx('lanterne_prise',1,rms=-16)
def f(i):
    x=np.zeros((2,n_(2.8)));add(x,link(.45,.3),0,.25);add(x,whoosh(.6,400,1500,.4,1.),0,.3)
    for k,h in enumerate(['D5','C5','A4','D6']): a=hz(h);add(x,modal([a,a*2.76,a*5.4],[1,.28,.1],[1.,.4,.15],2.2),.08+.10*k,.4,(-1)**k*.4)
    return reverb(x,'cath',.35)
@sfx('braise_prise',2,rms=-17)
def f(i):
    d=1.;x=whoosh(d,300,1500,.12,1.2)*.8+.9*thump(170,75,d,.03,.07)+.25*modal([hz('A5'),hz('D6')],[1,.6],[.22,.15],d)
    for _ in range(14): q=.05;add(x,bp(noise(q),1500,8000)*ad(q,.0004,R(.001,.005)),R(0,.4),R(.2,.7))
    return reverb(x,'cell',.15)
@sfx('beffroi_cloche',1,rms=-12,stereo=True)
def f(i): d=9.;return reverb(np.stack([bell(98.,d,3.8,1.2,.92),bell(98.15,d,3.8,1.2,.92)])+.5*larg(bell(49,d,3.5,.6,.6)),'cath',.3)
@sfx('choeur_lanternes',1,rms=-15,stereo=True)
def f(i):
    x=np.zeros((2,n_(11.)));t=.2
    for h,b,ac in[('D4',1.5,'D3 A3'),('C4',.5,''),('A3',2,'F3 C3'),('G3',1,'Bb2 D3'),('F3',1,''),('A3',2.6,'A2 E3')]:
        L=b*1.05;add(x,ens(h,L,'mm',9,.2,.6,(.35,.6),.9,14,.005,breath_=.12),t,.9);add(x,ens(h[:-1]+str(int(h[-1])+1),L,'ou',7,.2,.6,(.3,.5),.9,14,.005,fem=1.2,breath_=.14),t,.55)
        for a in ac.split(): add(x,ens(a,3.*1.0,'mm',5,.4,.9,(.3,.45),.9,12),t,.4)
        t+=L
    return reverb(x,'cath',.45)
@sfx('marteau_h',3,rms=-7)
def f(i):
    d=3.6;f0=[73.4,82.4,69.3][i];x=larg(2.4*thump(104,28,d,.06,.24)+1.5*sat(bp(noise(d),160,6500)*ad(d,.0005,.05),2.2)+1.2*stone(3.6,d,1.5))
    for q in(-.5,.5): add(x,bell(f0*2*(1+.02*(q>0)),d,1.5,1.5,.97),0,.8,q)
    add(x,grains(1.6,env([(0,240),(1.6,0)],1.6),(300,4200)),.03,.4);return reverb(sat(x,1.2),'cath',.2)
@sfx('chaine_ferme',1,rms=-7,peak=.88,stereo=True)
def f(i):
    d=6.5;x=np.zeros((2,n_(d)))
    for k in range(9): add(x,link(R(1.1,1.7)),.10*k+R(0,.03),.30+.05*k,R(-.4,.4))
    add(x,grince(.5,210,330,.5),.85,.5);T=1.42   # le silence d'une demi-seconde, puis le cadenas
    add(x,larg(2.8*thump(98,24,4.8,.09,.45)+1.3*sat(bp(noise(4.8),140,5200)*ad(4.8,.0006,.045),2.2)+1.2*stone(4.2,4.8,1.4)),T,1.);add(x,1.5*bell(73.4,4.9,2.6,1.1,.95)+.9*metal(146.8,4.9,1.,.93,20),T,.9);add(x,link(2.2,1.2),T+.10,.6);return reverb(sat(x,1.1),'cath',.28)
@sfx('etoile_meurt',1,rms=-9,stereo=True)
def f(i):
    d=8.;t=t_(d);x=np.zeros((2,n_(d)));gl=np.cumsum(env([(0,1),(3.6,.97),(6.2,.42),(d,.36)],d))/SR
    for k,h in enumerate(['D3','A3','D4','F4','A4','E5']): x+=.16*np.stack([np.sin(2*np.pi*hz(h)*(1+q)*gl+k+q) for q in(-.002,.002)])*env([(0,0),(1.4,1),(3.5,.9),(6.4,0),(d,0)],d)/(1+.25*k)*(1+.35*np.interp(t,np.arange(0,d+.1,.09),dsp.rng.normal(0,1,len(np.arange(0,d+.1,.09))))*np.clip(t/3.5,0,1))
    for c in(0,1): x[c]+=.7*svf(pink(d),env([(0,2600),(3.4,900),(4.2,160),(d,90)],d),1.4)*env([(0,.2),(3.2,.8),(3.9,0),(d,0)],d)+.8*lp(brown(d),110)*env([(0,.2),(3.8,1),(4.1,.3),(d,0)],d)
    add(x,larg(2.6*thump(62,17,3.6,.35,1.)),4.05,1.);add(x,crac(2.6,22,(1800,6500),2.,(.02,.25)),4.3,.10);return reverb(x,'cath',.35)
@sfx('aube_brule',1,rms=-9,stereo=True)
def f(i):
    d=7.;x=np.zeros((2,n_(d)))
    for c in(0,1): x[c]+=svf(pink(d),env([(0,250),(2.8,3200),(3.2,5200),(d,900)],d),1.1)*env([(0,0),(2.8,.8),(3.05,1.2),(4.5,.5),(d,0)],d)+.7*lp(brown(d),200)*env([(0,0),(3.,1.2),(d,0)],d)
    for k,(h,g) in enumerate([('D3',.6),('A3',.6),('D4',.7),('F#4',.7),('A4',.7),('D5',.6),('A5',.3)]): add(x,ens(h,4.4-.3*k,'ah',5,1.6,1.9,(.3,1.),.9,12,fem=1.1),.3*k,g*.5)
    add(x,larg(2.2*thump(80,26,3.5,.2,.8)),2.95,1.);return reverb(sat(x,.9),'cath',.35)
@sfx('urgence_corne',1,rms=-11)
def f(i): x=np.zeros((2,n_(3.6)));add(x,horn(146.8,.75,.05,1.1),0,1.,-.2);add(x,horn(220.,1.9,.06,1.2),.72,1.,-.2);add(x,horn(73.4,2.6,.1,.8),0,.5,.3);return reverb(x,'cath',.42)
@sfx('bille',1,rms=-18)
def f(i):
    x=np.zeros(n_(1.5))
    for t,g in((0,1),(.23,.6),(.38,.36),(.475,.22),(.535,.13),(.575,.08)): add(x,modal([2350,4120,6800],[1,.55,.3],[.035,.02,.01],.3)+.25*thump(420,210,.3,.004,.012),t,g)
    return reverb(x,'cell',.2)
if __name__=='__main__':
    s=open(SX.__file__).read();SX.FILTRE=sys.argv[1] if len(sys.argv)>1 else '';exec(compile(s[s.index("if __name__=='__main__':"):],'s','exec'),{**vars(SX),'__name__':'__main__'})
