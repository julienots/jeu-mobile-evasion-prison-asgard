"""Effets sonores. python3 sfx.py [filtre]"""
import sys,zlib; from dsp import *; import dsp
FILTRE=sys.argv[1] if len(sys.argv)>1 and __name__=='__main__' else ''
R=lambda a,b: dsp.rng.uniform(a,b)
REG={}
def sfx(name,var=1,**kw):
    def d(f): REG[name]=(f,var,kw); return f
    return d
# ---- matières -------------------------------------------------------------
def thump(f0,f1,d,k=.05,dec=None): return sweep(f0,f1,d,k)*ad(d,.002,dec or d/4)
def stone(size,d=.6,hard=1.):
    """corps de pierre : modes inharmoniques très amortis + craquement"""
    f0=260/size;r=[1,1.41,1.93,2.62,3.37,4.41,5.9,7.7]
    m=modal([f0*a*R(.95,1.05) for a in r],[1/(1+i*.45)*R(.6,1) for i in range(8)],[.05*size**.6/(1+i*.35) for i in range(8)],d)
    c=bp(noise(d),500,6500/size**.4)*ad(d,.0006,.007*size**.5)*hard
    return m*.8+c*.9
def metal(f0,d,k=.5,bright=1.,n=14):
    """plaque d'or / armure : modes denses, battements"""
    f=[f0*(1+.62*i**1.22)*R(.985,1.015) for i in range(n)]
    return modal(f,[bright**i/(1+.22*i)*R(.4,1) for i in range(n)],[k/(1+.28*i) for i in range(n)],d)
CL=[(.5,.55,1.),(1,.75,.62),(1.003,.4,.6),(1.19,.62,.48),(1.5,.35,.36),(2,.8,.3),(2.01,.35,.28),(2.51,.26,.2),(2.66,.22,.18),(3.01,.3,.15),(4.1,.22,.1),(5.43,.15,.07),(6.8,.1,.05),(8.2,.07,.035)]
def bell(f,d,k=4.,hit=1.,bright=1.):
    """cloche de bronze : partiels bourdon, prime, tierce mineure, quinte, nominal"""
    x=modal([f*a for a,_,_ in CL],[g*bright**i for i,(_,g,_) in enumerate(CL)],[k*c for _,_,c in CL],d)
    return x+hit*.5*bp(noise(d),f*3,min(9000,f*22))*ad(d,.0005,.012)+hit*.7*thump(f*.9,f*.4,d,.03,.05)
def whoosh(d,f0,f1,pk=.45,q=1.1):
    t=np.linspace(0,1,n_(d));c=f0+(f1-f0)*np.exp(-((t-pk)/.2)**2);e=np.where(t<pk,(t/pk)**2.4,np.exp(-(t-pk)/.16))
    x=svf(pink(d),c,q)*e;return fadeout(x+.6*lp(brown(d),160)*e,.05)
def link(big=1.,d=.7):
    """maillon d'os d'étoile : métal dense, grave"""
    return metal(410/big*R(.85,1.2),d,.16*big,.86,10)+.5*stone(1.4*big,d,.8)
# ---- pas ------------------------------------------------------------------
@sfx('pas_pierre',5,rms=-13)
def f(i):
    d=1.1;x=1.5*thump(R(88,100),R(36,42),d,.03,.09)+.75*stone(R(1.7,2.2),d);
    add(x,grains(.5,env([(0,170),(.06,60),(.5,0)],.5),(350,3200),(.003,.014)),.012,.34);add(x,.4*stone(1.2,.3),R(.05,.08));return reverb(sat(x,.9),'cell',.12)
@sfx('pas_herbe',4,rms=-17)
def f(i):
    d=.7;x=1.1*thump(80,38,d,.03,.08)+.18*stone(2.2,d,.4);e=env([(0,0),(.02,1),(.07,.35),(.13,.7),(.3,0)],.3)
    add(x,bp(noise(.3),1800,7500)*e*(.5+.5*np.abs(lp(noise(.3),60)*6).clip(0,1.6)),.004,.24);return x
@sfx('pas_or',4,rms=-17)
def f(i):
    d=.7;x=.7*thump(130,70,d,.02,.035)+.45*metal(R(900,1150),d,.05,.88)
    for _ in range(4): add(x,metal(R(1900,3600),.25,.03,.8,8),R(.015,.15),R(.08,.2))
    return x
# ---- coups ----------------------------------------------------------------
@sfx('coup_vide',4,rms=-17)
def f(i): return whoosh(R(.42,.5),140,R(620,820),.42)
@sfx('coup_lourd_charge',1,rms=-15)
def f(i):
    d=1.1;t=t_(d);x=svf(pink(d),90+520*(t/d)**3,2.)*(t/d)**1.6;x+=.5*np.sin(2*np.pi*np.cumsum(38+34*(t/d)**2)/SR)*(t/d)
    add(x,grains(d,env([(0,6),(d,110)],d),(400,2600),(.003,.015)),0,.16);return reverb(fadeout(x,.05),'cell',.12)
@sfx('impact_pierre',4,rms=-10)
def f(i):
    d=1.4;x=1.7*thump(125,34,d,.035,.12)+1.1*stone(R(1.5,2.1),d,1.3)+.8*sat(bp(noise(d),180,2400)*ad(d,.001,.035),2)
    add(x,grains(1.,env([(0,240),(.12,70),(1,0)],1.),(260,2800),(.004,.025)),.02,.42);return reverb(sat(x,1.2),'cell',.16)
@sfx('impact_armure',4,rms=-10)
def f(i):
    d=1.5;x=1.4*thump(140,42,d,.03,.09)+.95*metal(R(260,340),d,.22,.9,18)+.5*metal(R(700,900),d,.1,.9)+.6*sat(bp(noise(d),900,7000)*ad(d,.0006,.016),2)
    for _ in range(4): add(x,metal(R(1500,2800),.3,.05,.8,7),R(.07,.32),R(.06,.16))
    return reverb(sat(x,1.1),'cell',.14)
@sfx('impact_chair_pierre',3,rms=-11)
def f(i):
    d=1.;x=1.6*thump(105,40,d,.04,.1)+.9*stone(2.6,d,.7);add(x,grains(.6,env([(0,200),(.6,0)],.6),(200,1500),(.005,.03)),.01,.45);return reverb(sat(lp(x,3600),1.3),'cell',.1)
@sfx('parade',2,rms=-11)
def f(i):
    d=1.8;x=.9*bell(R(505,540),d,.5,1.,.97)+.8*metal(1240,d,.3,.93)+1.1*thump(150,50,d,.03,.07)+.4*stone(1.2,d);return reverb(x,'cell',.2)
@sfx('garde_mort',2,rms=-12)
def f(i):
    d=2.4;x=np.zeros(n_(d));t=t_(1.1)
    v=(S.sawtooth(2*np.pi*np.cumsum(120*np.exp(-t/1.3)*(1+.02*np.sin(2*np.pi*6*t)))/SR));v=(bp(v,420,760)*1.2+bp(v,1000,1500)*.5+.25*bp(noise(1.1),600,2600))*env([(0,0),(.05,1),(.5,.6),(1.1,0)],1.1)
    add(x,sat(v,1.5),0,.5)
    for at,g in [(.45,1),(.62,.6),(.95,.8),(1.12,.4),(1.3,.25)]: add(x,metal(R(280,620),.9,.2,.9,16)+.8*thump(120,50,.9,.03,.07),at,g*.7)
    add(x,bp(noise(1.6),3000,11000)*ad(1.6,.5,.35),.5,.12);return reverb(x,'cell',.2)
@sfx('garde_alerte',1,rms=-14)
def f(i):
    d=1.5;x=np.zeros(n_(d))
    for at,f0,l in [(0,196,.28),(.3,293.7,1.)]: add(x,horn(f0,l,.03,1.3),at)
    return reverb(x,'cath',.22)
def horn(f,d,att=.08,bright=1.,vib=.004):
    """cor / cuivre grave : ouverture spectrale suivant l'attaque"""
    t=t_(d);ph=2*np.pi*np.cumsum(f*(1+vib*np.sin(2*np.pi*5.1*t)*np.clip(t-.35,0,1)-.012*np.exp(-t/.03)))/SR
    e=np.clip(t/att,0,1)**1.3*np.clip((d-t)/min(.18,d*.4),0,1);x=np.zeros(len(t))
    for h in range(1,22):
        if f*h>9000: break
        x+=np.sin(h*ph+h*.7)/h**.85*np.exp(-h*f/(420+1500*bright*e**1.4))
    return x*e+.02*bp(noise(d),f,f*6)*e
@sfx('lance_vent',3,rms=-18)
def f(i): return whoosh(.34,500,R(2100,2700),.4,1.8)+.0
@sfx('fleche',2,rms=-17)
def f(i):
    d=.6;t=t_(d);x=.5*thump(330,150,d,.02,.03);x+=svf(pink(d),900+3800*np.exp(-t/.13),3.)*ad(d,.012,.13);x+=.12*np.sin(2*np.pi*np.cumsum(1900-700*t/d)/SR)*ad(d,.03,.16);return x
@sfx('onde_choc',1,rms=-9)
def f(i):
    d=2.2;x=2.*thump(95,26,d,.12,.42)+.9*sat(lp(noise(d),900)*ad(d,.002,.12),1.5)+svf(pink(d),200+1900*np.exp(-t_(d)/.35),1.)*ad(d,.03,.4)*.8
    add(x,grains(1.6,env([(0,130),(1.6,0)],1.6),(220,1800)),.08,.4);return reverb(sat(x,1.1),'cath',.16)
@sfx('saut',2,rms=-16)
def f(i):
    d=.75;x=.9*thump(60,95,d,.1,.09)+.5*stone(1.8,d,.7)+whoosh(d,120,460,.25)*.8;add(x,grains(.4,env([(0,90),(.4,0)],.4),(350,2600)),0,.22);return x
@sfx('atterrissage',2,rms=-9)
def f(i):
    d=2.;x=2.*thump(110,28,d,.06,.22)+1.2*stone(2.6,d,1.2)+.7*sat(lp(noise(d),1500)*ad(d,.001,.06),2);add(x,grains(1.4,env([(0,260),(.2,90),(1.4,0)],1.4),(200,2600),(.004,.03)),.03,.45);return reverb(sat(x,1.2),'cell',.16)
# ---- chaînes --------------------------------------------------------------
@sfx('chaine_tension',1,rms=-17,loop=2.)
def f(i):
    D=2.;d=D+1.2;x=np.zeros((2,n_(d)))
    # grincement : frottement par à-coups qui excite des modes de métal
    for k in range(46):
        at=(k+R(-.3,.3))*D/46;at=max(0,at);add(x,modal([R(180,215),R(430,470),R(735,790),R(1180,1260)],[1,.7,.45,.25],[.09,.07,.05,.03],.5)*R(.3,1),at,.35,R(-.4,.4))
    t=t_(D);g=.32*np.sin(2*np.pi*49*t)*(1+.3*np.sin(2*np.pi*3*t))+.16*np.sin(2*np.pi*98*t)*(1+.4*np.sin(2*np.pi*5*t));add(x,g,0)
    return x
@sfx('chaine_fissure',3,rms=-11)
def f(i):
    d=1.6;x=1.*stone(.75,d,1.8)+.9*thump(170,60,d,.03,.06)+.6*metal(R(640,760),d,.35,.95)
    for _ in range(6): add(x,stone(R(.4,.8),.2,1.4),R(.01,.2),R(.15,.45))
    add(x,modal([R(2350,2700),R(3900,4300)],[1,.5],[.5,.3],1.4),.01,.13);return reverb(x,'cell',.22)
@sfx('chaine_rupture',2,rms=-7,peak=.86)
def f(i):
    d=3.4;x=2.4*thump(120,25,d,.09,.4)+1.4*stone(1.1,d,2.2)+1.2*bell(R(150,165),d,1.1,1.5,.97)+.9*metal(R(330,380),d,.6,.95,20)+1.3*sat(bp(noise(d),150,8000)*ad(d,.0006,.05),2.5)
    for k in range(9): add(x,link(R(.7,1.3)),.12+.1*k+R(0,.07),.55*np.exp(-k*.22))
    add(x,grains(2.2,env([(0,210),(.4,80),(2.2,0)],2.2),(250,3200)),.05,.42);return reverb(sat(x,1.25),'cath',.2)
@sfx('chaine_cliquetis',4,rms=-17)
def f(i):
    d=1.2;x=np.zeros(n_(d));at=0
    for k in range(int(R(4,8))): add(x,link(R(.55,1.),.6),at,R(.35,1));at+=R(.045,.15)
    return reverb(x,'cell',.2)
@sfx('roche_craque',5,rms=-12)
def f(i):
    d=1.3;x=np.zeros(n_(d));at=0
    for k in range(int(R(5,10))): add(x,stone(R(.6,1.9),.4,R(1,1.8)),at,R(.35,1)*np.exp(-at*1.2));at+=R(.01,.12)
    x+=.7*thump(80,42,d,.05,.1);add(x,grains(1.,env([(0,40),(.15,120),(1,0)],1.),(350,3600),(.003,.014)),.05,.32);return reverb(x,'cell',.2)
@sfx('mur_explosion',1,rms=-6.5,peak=.87,stereo=True)
def f(i):
    d=4.2;m=2.8*thump(90,22,d,.18,.7)+1.5*sat(lp(noise(d),2600)*ad(d,.001,.12),2.5)+1.2*lp(brown(d),240)*ad(d,.02,.7);add(m,1.4*stone(3.4,1.5,1.5),0);x=np.stack([m,m])
    for _ in range(26): add(x,stone(R(1.2,3.6),.9,R(.6,1.3))+1.2*thump(R(80,130),R(34,50),.9,.03,.08),R(.08,2.1)**1.1,R(.15,.75),R(-.9,.9))
    for p in (-.75,0,.75): add(x,grains(3.4,env([(0,330),(.5,210),(1.6,80),(3.4,0)],3.4),(180,3600),(.004,.035)),.03,.5,p)
    w=np.stack([bp(noise(d),700,6000),bp(noise(d),700,6000)])*env([(0,0),(.1,.35),(.9,.22),(d,0)],d);x+=.45*w;return reverb(sat(x,1.1),'cath',.16)
@sfx('eboulement',2,rms=-12,stereo=True)
def f(i):
    d=3.;x=np.zeros((2,n_(d)));e=env([(0,30),(.4,230),(1.2,170),(d,0)],d)
    for p in (-.8,0,.8): add(x,grains(d,e,(150,2600),(.005,.04)),0,.6,p)
    for _ in range(12): add(x,stone(R(1.5,3.2),.7,.8)+thump(95,42,.7,.03,.07),R(.05,2.),R(.15,.55),R(-.8,.8))
    b=lp(brown(d),200)*e/230;x+=.9*b;return reverb(x,'cell',.2)
@sfx('debris',4,rms=-18)
def f(i):
    d=1.;x=np.zeros(n_(d));at=0;g=1.
    for k in range(int(R(4,7))): add(x,stone(R(.35,.8),.3,1.),at,g);at+=R(.06,.19)*g**.4;g*=R(.55,.85)
    add(x,grains(.8,env([(0,60),(.8,0)],.8),(900,4800),(.002,.008)),0,.2);return reverb(x,'cell',.12)
@sfx('porte_or',1,rms=-13,stereo=True)
def f(i):
    d=4.;t=t_(d);e=env([(0,0),(.3,1),(2.8,.9),(3.1,0),(d,0)],d);m=lp(brown(d),260)*e*1.1
    x=np.stack([m,m]);
    for k in range(60): add(x,modal([R(95,130),R(260,310),R(520,640)],[1,.6,.3],[.16,.1,.07],.7),.15+k*.045+R(0,.02),.2*R(.3,1),R(-.5,.5))
    add(x,2.2*thump(85,28,1.5,.05,.25)+1.1*bell(98,1.8,.9,1.2,.95)[:n_(1.5)],3.,1.);return reverb(x,'cath',.2)
# ---- cloches --------------------------------------------------------------
@sfx('cloche_grave',2,rms=-11,stereo=True)
def f(i): return reverb(bell(73.4*(1+.004*i),9.,3.6,1.1,.93),'cath',.28)
@sfx('cloche_moyenne',2,rms=-13,stereo=True)
def f(i): return reverb(bell([146.8,174.6][i],6.,2.3,.9,.93),'cath',.25)
@sfx('cloche_boss_onde',1,rms=-8,stereo=True)
def f(i):
    d=4.5;x=1.2*bell(61.7,d,2.2,1.6,.97)+2.*thump(100,24,d,.12,.5)+.8*svf(pink(d),160+1700*np.exp(-t_(d)/.5),1.)*ad(d,.05,.55);return reverb(sat(x,1.),'cath',.22)
# ---- lueur ----------------------------------------------------------------
def heart(d=1.1): 
    x=np.zeros(n_(d))
    for at,g in [(0,1),(.24,.72)]: add(x,sweep(78,34,.5,.04)*ad(.5,.006,.085)+.22*lp(noise(.5),260)*ad(.5,.004,.03),at,g)
    return x
@sfx('coeur',1,rms=-10)
def f(i): return reverb(sat(heart(),1.4),'cell',.08)
def breath(d,e,fc): 
    """souffle vocal sans mot : bruit formantique + harmoniques très graves, désaccordées"""
    x=sum(g*svf(pink(d),fc*r,9) for r,g in [(1,1),(2.15,.55),(3.9,.25)]);t=t_(d)
    v=sum(np.sin(2*np.pi*f*t*(1+.0)+2*np.sin(2*np.pi*.7*t+f)) for f in (55,82.7,110.6,164.2))*.1;return (x+v)*e
@sfx('lueur_souffle',3,rms=-18,stereo=True)
def f(i):
    d=2.4;e=env([(0,0),(.9,1),(1.3,.8),(d,0)],d)**1.6;c=lambda:breath(d,e,env([(0,300),(1.1,R(520,640)),(d,260)],d));return reverb(np.stack([c(),c()]),'cath',.3)
@sfx('lueur_absorption',2,rms=-14,stereo=True)
def f(i):
    d=1.5;t=t_(d);e=(t/d)**2.2;x=np.zeros((2,n_(d+1.2)));
    for c in (0,1): x[c,:len(t)]+=svf(pink(d),250+2600*(t/d)**2.5,3.)*e
    for k,f in enumerate([220,261.6,329.6,440,523.3]): add(x,np.sin(2*np.pi*f*t*(1+.004*np.sin(2*np.pi*4*t+k)))*e*.16,0,1,R(-.7,.7))
    add(x,1.5*thump(120,38,1.1,.05,.16),d-.02,.9);add(x,modal([1318,1975,2637],[1,.5,.3],[.35,.25,.2],1.1),d-.02,.1);return reverb(x,'cath',.22)
@sfx('soleil_eteint',1,rms=-9,stereo=True)
def f(i):
    d=6.4;x=np.zeros((2,n_(d)));t=t_(d)
    for c in (0,1): x[c]+=1.3*lp(brown(d),130)*env([(0,0),(1.2,.7),(3.3,1.),(3.45,.0),(d,0)],d)+.5*svf(pink(d),env([(0,400),(3.2,3600),(3.45,300),(d,120)],d),1.4)*env([(0,0),(3.2,1),(3.42,0),(d,0)],d)
    ch=sum(np.sin(2*np.pi*f*np.cumsum(env([(0,1),(3.3,1),(5.6,.36),(d,.33)],d))/SR+k)*g for k,(f,g) in enumerate([(73.4,1),(110,.8),(146.8,.7),(174.6,.6),(220,.5),(293.7,.3)]))
    x+=.22*ch*env([(0,0),(2.5,.9),(3.4,1),(6.2,0),(d,0)],d);add(x,2.8*thump(70,19,2.8,.3,.8),3.42,1.2);add(x,1.1*bell(55,2.9,2.2,.6,.9),3.42);return reverb(sat(x,.9),'cath',.24)
@sfx('ruee',2,rms=-14)
def f(i): d=.7;return whoosh(d,110,R(900,1200),.22,.9)+.9*thump(95,40,d,.05,.09)
# ---- interface ------------------------------------------------------------
@sfx('souvenir',1,rms=-16,stereo=True)
def f(i):
    x=np.zeros((2,n_(3.2)))
    for k,f in enumerate([293.7,349.2,440,392,587.3]): add(x,modal([f,f*2.76,f*5.4],[1,.3,.1],[.9,.4,.15],2.2),.11*k,.4,(-1)**k*.4)
    return reverb(x,'cath',.35)
@sfx('ui_clic',2,rms=-20)
def f(i): return stone(.55,.25,.6)+.5*thump(210,120,.25,.01,.02)
@sfx('ui_valide',1,rms=-17)
def f(i): d=1.3;x=stone(.9,d,.7)+.9*thump(150,70,d,.02,.05)+.3*bell(293.7,d,.4,.3,.85);return reverb(x,'cell',.2)
@sfx('ui_retour',1,rms=-19)
def f(i): d=.5;return stone(1.2,d,.5)+.8*thump(120,62,d,.02,.05)
@sfx('ui_carte',1,rms=-17)
def f(i):
    d=1.1;x=whoosh(d,300,1300,.3,.9)*.7
    for k in range(3): add(x,link(.6,.4),.1+.09*k,.35)
    return reverb(x,'cell',.2)
@sfx('sauvegarde',1,rms=-19)
def f(i):
    d=1.6;x=np.zeros(n_(d));add(x,.6*bell(220,d,.6,.2,.8),0);add(x,.45*bell(329.6,1.4,.5,.2,.8),.13);return reverb(x,'cell',.25)
if __name__=='__main__':
    for n,(f,v,k) in REG.items():
        if FILTRE and not n.startswith(tuple(FILTRE.split(','))): continue
        for i in range(v):
            dsp.seed(zlib.crc32(f'{n}{i}'.encode())%10**6);x=f(i);k2=dict(k);L=k2.pop('loop',None);r=k2.pop('rms')
            if L:
                x=wrap(x,L).mean(0);x=limit(level(x,r),.86);sf.write(OUT+n+'.wav',x,SR,subtype='PCM_16')
            else: x=wav(n+(f'_{i+1}' if v>1 else ''),x,r,**k2)
        print(n,v,round(x.shape[-1]/SR,2),flush=True)
