"""Musiques originales. Motif : Ré Fa Mib Sib La (mode phrygien, soupir descendant). python3 musiques.py titre,prison..."""
import sys,zlib; from orch import *; import dsp
def cordes(p,n,m,t,b,g=.2,**k): p.accord(n,m,t,b,g,kind='cordes',v=6,**{**dict(att=.7,rel=1.1,dyn=(.35,.5)),**k})
def choeur(p,n,m,t,b,g=.2,kind='oh',**k): p.accord(n,m,t,b,g,.6,kind=kind,v=7,**{**dict(att=.8,rel=1.3,dyn=(.3,.45),cents=13,breath_=.08),**k})
def cors(p,seq,m,t=0,g=.28,**k): p.chant(seq,m,t,g,.45,kind='cor',**{**dict(v=3,att=.12,rel=.5,dyn=(.45,.7),wide=.4),**k})
def solo(p,seq,m,t=0,g=.2,**k): p.chant(seq,m,t,g*1.5,.75,kind='ou',**{**dict(v=2,att=.18,rel=.8,dyn=(.3,.55),wide=.15,vib=.008,fem=1.15,breath_=.12),**k})
def drone(p,n,m,b,g=.2,**k): p.accord(n,m,0,b,g,.2,kind='archet',**{**dict(v=3,att=1.5,rel=1.8,dyn=(.25,.45),wide=.5,vib=.001),**k})
def titre():
    p=Piste(60,16)
    for m in range(0,16,4): drone(p,'D2 A2',m,16,.17); p.note(sweep(38,36.7,8,1)*ad(8,.4,3),p.pos(m),.45,0,.1)
    for m,c in zip(range(0,16,2),['D3 A3 F4','D3 Bb3 F4','G2 Bb3 D4','D3 A3 D4','D3 F3 Bb3','Eb3 G3 Bb3','G2 D3 Bb3','A2 E3 A3']): cordes(p,c,m,0,8,.115,dyn=(.25,.6))
    for m,c in [(4,'G3 Bb3 D4'),(6,'F3 A3 D4'),(8,'F3 Bb3 D4 F4'),(10,'G3 Bb3 Eb4 G4'),(12,'G3 Bb3 D4 G4'),(14,'E3 A3 C4 E4')]: choeur(p,c,m,0,7.6,.15)
    cors(p,motif(3),2,0,.26);cors(p,[(n,b) for n,b in motif(4)],8,0,.27)
    cors(p,[('G4',1.5),('Bb4',.5),('A4',1),('Eb4',1),('D4',4)],10,0,.27);solo(p,motif(5),4,0,.15);solo(p,[('F5',1.5),('Eb5',.5),('D5',1),('Bb4',1),('A4',4)],14,0,.16)
    for m,f,g in [(0,73.4,.3),(4,98,.22),(8,73.4,.34),(12,98,.24)]: p.note(bell(f,9,3.6,.5,.88),p.pos(m),g,-.2,.6)
    for m in (7.5,15.5):
        for k,g in enumerate((.3,.5)): p.note(taiko(),p.pos(m,k),g*.5,0,.5)
    p.note(taiko(),p.pos(8),.5,0,.5);return p.mix()
def prison():
    p=Piste(60,12)
    for m in (0,4,8): drone(p,'D1 D2',m,16,.24);cordes(p,['A2 Bb2','A2 D3','G2 Ab2'][m//4],m,2,13,.09,dyn=(.15,.4),vib=.002)
    for m in range(12): 
        p.note(heart(),p.pos(m),.42,0,.1)
        if m%4==2: p.note(frappe_metal(),p.pos(m,2),.10,R(-.6,.6),.9)
        if m%3==1: p.note(modal([R(1200,1500),R(2600,3000)],[1,.4],[1.1,.6],3),p.pos(m,3),.035,R(-.8,.8),1.)
    p.chant([('D4',2),('F4',1),('Eb4',5)],3,0,.10,.7,kind='archet',v=1,att=.4,rel=1.,dyn=(.2,.5),wide=.1);p.chant([('Bb3',2),('A3',6)],7,0,.11,.7,kind='archet',v=1,att=.4,rel=1.,dyn=(.2,.5),wide=.1)
    choeur(p,'D3 Eb3',9,0,9,.06,'mm');p.note(whoosh(3.5,120,500,.7,1.)[::-1],p.pos(5,1),.12,.5,.8);return p.mix()
def rythme(p,m0,m1,g=1.,dense=True):
    for m in range(m0,m1):
        for t in (0,1.5,3): p.note(taiko(),p.pos(m,t),.55*g*(1 if t==0 else .75),0,.22)
        for t in ([.5,1,2,2.5,3.5] if dense else [2]): p.note(tom(),p.pos(m,t)+R(-.006,.006),.26*g*R(.7,1.1),R(-.5,.5),.2)
        for t in np.arange(0,4,.5): p.note(cadre(),p.pos(m,t),.10*g*(1.3 if t%1 else .8),.45,.15)
        if m%4==3:
            for t in np.arange(2,4,.25): p.note(tom(),p.pos(m,t),.13*g+.2*g*(t-2)/2,(t-3)*.6,.2)
def ostinato(p,m,ns,g=.15):
    for i,n in enumerate(ns.split()): p.note(ens(n,.17*p.b/.5,'cordes',4,.012,.09,(.8,.9),.6,8,0,breath_=.1),p.pos(m,i*.5),g*(1.35 if i in (0,3,6) else .85),-.1,.18)
def combat():
    p=Piste(120,16)
    rythme(p,0,16)
    for m in range(16): ostinato(p,m,['D2 D2 D3 D2 D2 Eb3 D2 D3','D2 D2 D3 D2 D2 Eb3 D2 C3','Bb1 Bb1 Bb2 Bb1 Bb1 D3 Bb1 Bb2','G1 G1 G2 A1 A1 C3 A1 A2'][(m//2)%4],.2)
    for m in (0,4,8,12): cors(p,[('D3',1.5),('F3',.5),('Eb3',1),('Bb2',1),('A2',2.5)],m,0,.3,dyn=(.7,.95),att=.04)
    for m,c in [(8,'D4 F4 A4'),(10,'D4 Eb4 A4'),(12,'D4 F4 Bb4'),(14,'C#4 E4 A4')]: choeur(p,c,m,0,7,.13,'ah',att=.12,dyn=(.6,.8))
    for m in (0,8): p.note(frappe_metal(),p.pos(m),.28,0,.4)
    return p.mix(glue=.45)
def ile():
    p=Piste(60,24)
    ac=['D3 A3 F4','Bb2 F3 D4','G2 D3 Bb3','A2 E3 C4','D3 A3 F4','Eb3 Bb3 G4','Bb2 F3 D4','A2 E3 A3','F2 C3 A3','G2 D3 Bb3','Eb3 Bb3 G3','D3 A3 D4']
    for i,c in enumerate(ac): cordes(p,c,2*i,0,8.2,.105,dyn=(.2,.55));p.note(ens(c.split()[0][:-1]+str(int(c.split()[0][-1])-1),8,'cordes',3,1.,1.2,(.2,.35)),p.pos(2*i),.2,0,.2)
    for i,c in enumerate(ac):
        a=c.split();s=[a[0],a[1],a[2],a[1],a[2],a[1]]
        for j,n in enumerate(s):
            if (i+j)%5!=4: p.note(1.5*pluck(n[:-1]+str(int(n[-1])+(1 if j%2 else 0)),3.2,.35),p.pos(2*i,j*1.+.0)+R(0,.02),.17*R(.7,1),R(-.5,.1),.55)
    solo(p,motif(5),2,0,.16);solo(p,[('D5',1.5),('F5',.5),('G5',2),('F5',1),('D5',3)],6,0,.15);solo(p,motif(5),14,0,.17);solo(p,[('G5',2),('F5',1),('Eb5',1),('D5',4)],20,0,.15)
    cors(p,motif(3),10,0,.17,dyn=(.25,.45),att=.25);choeur(p,'F3 A3 C4 F4',16,0,8,.09,'ou');choeur(p,'G3 Bb3 D4',18,0,8,.09,'ou');choeur(p,'G3 Bb3 Eb4',20,0,8,.08,'ou')
    for m,f,g,pn in [(4.5,146.8,.08,.6),(9,110,.1,-.6),(17.5,146.8,.08,.5),(22,73.4,.14,-.2)]: p.note(lp(bell(f,8,3.,.2,.8),1800),p.pos(m),g,pn,1.1)
    return p.mix()
def boss():
    p=Piste(120,32)
    rythme(p,0,16,1.,True);rythme(p,16,20,.6,False);rythme(p,20,32,1.05)
    for m in range(0,32,2): p.note(bell([73.4,73.4,77.8,73.4,58.3,58.3,55,55][(m//2)%8]*1.,6,2.2,1.4,.96),p.pos(m),.34,(-1)**(m//2)*.25,.35)
    for m in range(32): 
        if not 16<=m<20: ostinato(p,m,['D2 Eb2 D2 F2 D2 Eb2 D2 A2','D2 Eb2 D2 F2 G2 F2 Eb2 D2','Bb1 C2 Bb1 D2 Bb1 C2 Bb1 F2','A1 Bb1 A1 C2 A1 Bb1 E2 A2'][(m//2)%4],.21)
    for m,o in [(4,3),(12,3),(20,4),(28,4)]: cors(p,motif(o),m,0,.32,dyn=(.75,1.),att=.04);cors(p,motif(o-1),m,0,.26,dyn=(.75,1.),att=.05)
    for m,c in [(0,'D4 A4'),(2,'D4 F4 A4'),(8,'D4 F4 Bb4'),(10,'C4 E4 A4'),(16,'D3 A3 D4'),(18,'Eb3 Bb3 Eb4'),(20,'D4 F4 A4 D5'),(22,'Eb4 G4 Bb4'),(24,'D4 F4 Bb4 D5'),(26,'C#4 E4 A4 C#5')]: choeur(p,c,m,0,7.4,.12,'ah' if m!=16 else 'oh',att=.1 if m not in (16,18) else .8,dyn=(.6,.85))
    p.note(frappe_metal(),p.pos(0),.35,0,.5);p.note(frappe_metal(),p.pos(20),.35,0,.5);return p.mix(glue=.45)
def nuit():
    p=Piste(60,16)
    for m in (0,8): drone(p,'D2 A2',m,32,.13)
    ac=['D3 A3 F4 E4','Bb2 F3 A3 D4','G2 D3 A3 Bb3','Eb3 Bb3 D4 G4','D3 A3 C4 F4','Ab2 Eb3 G3 C4','G2 D3 F3 Bb3','A2 E3 A3 D4']
    for i,c in enumerate(ac): cordes(p,c,2*i,0,8.4,.12,dyn=(.15,.35),att=1.6,rel=1.8)
    for i,c in enumerate(ac): choeur(p,c.split()[1]+' '+c.split()[2],2*i,1,6.5,.10,'ou',att=1.4,fem=1.12)
    for i in range(16):
        for t in (0,1.5,3): p.note(modal([hz(n) for n in [['A5','D6','F6'],['Bb5','D6','A6'],['G5','D6','A5'],['G5','Bb5','D6']][(i//2)%4]][int(t/1.5):int(t/1.5)+1],[1],[1.4],3),p.pos(i,t),.05,R(-.8,.8),.9)
    solo(p,motif(4),4,0,.17,fem=1.05);solo(p,[('A4',2),('C5',1),('Bb4',1),('F4',4)],8,0,.16);solo(p,motif(5),12,0,.14)
    for m in (0,4,8,12): p.note(heart(),p.pos(m),.3,0,.3)
    for c in (-.8,.8): p.note(fadein(fadeout(bp(pink(40),2500,7000),12),12),2,.012,c,.4)
    return p.mix()
def victoire():
    p=Piste(75,2,4,6)
    p.note(bell(73.4,7,3,1,.95),0,.4,0,.4);p.note(taiko(),0,.5);choeur(p,'D3 A3 D4 F4',0,0,3.6,.15,'ah',att=.1,dyn=(.6,.8));choeur(p,'D3 A3 D4 F#4',1,0,3.4,.17,'ah',att=.2,dyn=(.7,.9))
    cors(p,[('D3',.75),('F3',.25),('Eb3',.5),('Bb2',.5),('A2',2),('D3',3)],0,0,.34,dyn=(.8,1.),att=.04);cordes(p,'D2 A2 D3',0,0,7.2,.2,dyn=(.6,.8),att=.05);p.note(taiko(),p.pos(1),.5);return fadeout(p.mix(boucle=False)[:,:n_(8)],2.)
def mort():
    p=Piste(60,1,4,6);cors(p,[('D3',1),('Eb3',.5),('Bb2',.5),('A2',2)],0,0,.24,dyn=(.5,.3));cordes(p,'D2 Ab2 D3',0,0,3.6,.2,dyn=(.7,.2),att=.05);p.note(bell(55,6,2.6,.6,.88),0,.34,0,.5);p.note(sweep(70,24,3,.8)*ad(3,.01,1.),0,.6);return fadeout(p.mix(boucle=False)[:,:n_(5)],1.6)
def souvenir():
    p=Piste(96,1,4,5)
    for i,n in enumerate(['D4','F4','Eb4','Bb3','A3']): p.note(pluck(n,2.6,.6),i*.21,.4,-.4+.2*i,.8)
    solo(p,[('A4',3)],0,.6,.12);return fadeout(p.mix(boucle=False)[:,:n_(3)],1.2)
RESP={'titre':(1,3.),'ile':(2,4.),'nuit':(1,3.5),'prison':(1,3.),'boss':(1,1.5)}
if __name__=='__main__':
    for n in sys.argv[1].split(','):
        dsp.seed(zlib.crc32(n.encode())%10**6);x=globals()[n]();st=n in('victoire','mort','souvenir')
        k,a=RESP.get(n,(1,0));u=np.arange(x.shape[1])/x.shape[1];x=x*10**(a*(-np.cos(2*np.pi*k*u)-.35*np.cos(4*np.pi*k*u+.6))/20)   # respiration circulaire
        x=ogg('mus_'+n,x,-16 if st else {'combat':-17,'boss':-16.5,'prison':-21,'nuit':-19}.get(n,-18),loop=not st);print(n,x.shape[1]/SR,flush=True)
