"""Musiques du chapitre III, bâties sur le thème « Pierre » (Ré Do La Sol Fa La). python3 musiques3.py nom[,nom]"""
from musiques import *
from musiques2 import verreclair
import musiques,sys,zlib
TH=[('D5',1.5),('C5',.5),('A4',2),('G4',1),('F4',1),('A4',2)]
RE=[('D5',1.5),('E5',.5),('F5',1),('E5',1),('C5',2),('D5',2)]
CA=[('D5',1.5),('C5',.5),('A4',2),('G4',1),('E4',1),('D4',2)]
def oct_(q,o): return [(n[:-1]+str(int(n[-1])+o) if n!='-' else n,b) for n,b in q]
def aug(q,k): return [(n,b*k) for n,b in q]
def flute(f,d,g0=None,souf=.5):
    """flûte d'os : peu d'harmoniques, souffle accordé, attaque molle"""
    f=hz(f) if isinstance(f,str) else f;D=d+.35;t=t_(D);n=len(t);e=np.clip(t/.09,0,1)**1.3*np.where(t>d,np.cos(np.clip((t-d)/.35,0,1)*np.pi/2)**2,1)
    fr=np.full(n,f)*(1+.02*np.exp(-t/.035)*-1)*(1+.0055*np.clip((t-.35)/.7,0,1)*np.sin(2*np.pi*4.9*t+R(0,6)))
    if g0: fr*=(g0/f)**np.exp(-t/.06)
    ph=2*np.pi*np.cumsum(fr)/SR;sw=.75+.25*np.sin(np.pi*np.clip(t/d,0,1));y=(np.sin(ph)+.22*np.sin(2*ph+.4)*sw+.10*np.sin(3*ph+1)*sw+.03*np.sin(4*ph))*sw
    w=dsp.rng.standard_normal(n);y+=souf*(bp(w,f*.94,f*1.06,1)*1.1+.10*bp(w,1800,6500))*(.6+.9*np.exp(-t/.08));return y*e*.5
def feutre(f,d=4.,v=.5):
    """piano étouffé : partiels légèrement faux, marteau de feutre"""
    f=hz(f) if isinstance(f,str) else f;t=t_(d);x=np.zeros(len(t))
    for h in range(1,13):
        fh=f*h*np.sqrt(1+.00035*h*h)
        if fh>7000: break
        a=h**(-1.5-1.1*(1-v))*abs(np.sin(np.pi*h*.13))*2.6
        for u in(-.35,.35): x+=.5*a*np.sin(2*np.pi*(fh+u*.5)*t+R(0,6))*(.7*np.exp(-t*(1.1+.45*h)*(f/260)**.4)+.3*np.exp(-t*(.35+.12*h)))
    x*=np.clip(t/.004,0,1);x+=.10*lp(dsp.rng.standard_normal(len(t)),500)*np.exp(-t/.02);return fadeout(x,.4)
def lyre(p,ns,m,t,pas=1.,g=.16,pan=-.25,br=.35,d=3.2):
    for i,n in enumerate(ns.split()):
        if n!='-': p.note(1.5*pluck(n,d,br),p.pos(m,t+i*pas)+R(0,.02),g*R(.75,1.05),pan+R(-.25,.25),.5)
def flu(p,seq,m,t=0,g=.2,pan=.2,rv=.8,**k):
    prev=None
    for n,b in seq:
        if n!='-': p.note(flute(n,b*p.b*.97,prev,**k),p.pos(m,t),g,pan,rv);prev=hz(n)
        t+=b
def piano(p,seq,m,t=0,g=.3,v=.5,pan=0):
    for n,b in seq:
        for q in n.split('+'):
            if q!='-': p.note(feutre(q,max(3.5,b*p.b+2),v),p.pos(m,t)+R(0,.018),g*R(.85,1.05),pan,.45)
        t+=b
def vielle(p,seq,m,t=0,g=.2,**k): p.chant(seq,m,t,g,.6,kind='archet',**{**dict(v=1,att=.16,rel=.6,dyn=(.35,.65),wide=.05,vib=.006,breath_=.10),**k})
def fredonne(p,seq,m,t=0,g=.2,**k): p.chant(seq,m,t,g*1.5,.7,kind='ou',**{**dict(v=1,att=.14,rel=.5,dyn=(.25,.5),wide=.05,vib=.006,fem=1.32,breath_=.22,cents=3),**k})
def basse(p,n,m,b,g=.2,**k): p.note(ens(n,b*p.b,'cordes',3,**{**dict(att=.9,rel=1.2,dyn=(.25,.45)),**k}),p.pos(m),g,0,.2)
def souffle_froid(p,m,b,g=.05):
    for q in(-.7,.7): d=b*p.b;t=t_(d);p.note(svf(pink(d),1500*2**(.8*np.sin(2*np.pi*t/d+R(0,6))),4.)*np.sin(np.pi*t/d)**2,p.pos(m),g,q,.7)

def ville():
    p=Piste(63,28)
    H=['D3 A3 D4','D3 A3 E4','Bb2 F3 D4','C3 G3 C4','D3 A3 F4','F2 C3 A3','G2 D3 Bb3','A2 E3 A3','D3 A3 F4','Bb2 F3 D4','F3 C4 A4','C3 G3 E4','G2 D3 Bb3','D3 A3 D4']
    for m in(0,4): drone(p,'D2 A2',m,16,.15)
    for m in(0,3,6,24): souffle_froid(p,m,14,.06)
    for i,c in enumerate(H):
        if 2<=i: cordes(p,c,2*i,0,8.2,.075+.03*(4<=i<12),dyn=(.15,.35+.02*min(i,10)),att=1.3,rel=1.5)
        if 4<=i<12: basse(p,c.split()[0][:-1]+str(int(c.split()[0][-1])-1),2*i,8,.17)
    lyre(p,'D4 - - A4 - - E5 -',0,1,1.,.11);lyre(p,'D4 - A4 - D5 - - -',2,0,1.,.11)
    vielle(p,TH,4,0,.13);vielle(p,CA,6,0,.13)
    for m in range(8,24):
        a=H[m//2].split();lyre(p,' '.join([a[0],a[1],a[2],a[1]]),m,0,1.,.13)
        if m%2: lyre(p,a[2][:-1]+str(int(a[2][-1])+1),m,2.5,1.,.09,.4)
    flu(p,TH,10,0,.16);flu(p,RE,12,0,.17);solo(p,TH,16,0,.13,fem=1.2);solo(p,RE,18,0,.14,fem=1.2);vielle(p,oct_([('F5',2),('E5',2),('D5',2),('C5',2)],-1),16,0,.11);vielle(p,oct_([('D5',2),('A4',2),('G4',2),('A4',2)],-1),18,0,.11)
    choeur(p,'F3 A3 C4',20,0,8,.07,'ou');choeur(p,'G3 C4 E4',22,0,8,.07,'ou');flu(p,CA,24,0,.13)
    for m,f,g in((3,146.8,.05),(14,110,.07),(23.5,73.4,.09)): p.note(lp(bell(f,8,3.,.2,.8),1600),p.pos(m),g,R(-.5,.5),1.1)
    for m in range(8,24,2): p.note(heart(),p.pos(m),.16,0,.25)
    return p.mix()
def ville_nuit():
    p=Piste(54,24);H=['D3 A3 E4','Bb2 F3 C4','F3 C4 E4','C3 G3 D4','G2 D3 A3','D3 A3 F4','Bb2 F3 D4','A2 E3 A3','D3 A3 E4','F2 C3 A3','Bb2 F3 D4','C3 G3 D4']
    for i,c in enumerate(H):
        cordes(p,c,2*i,0,8.4,.075,dyn=(.1,.32),att=1.8,rel=2.);basse(p,c.split()[0][:-1]+str(int(c.split()[0][-1])-1),2*i,8,.13)
        verreclair(p,['A5 - D6 E6','F5 C6 - D6','E6 C6 A5 -','D6 G5 - E6'][i%4].replace('- ','').replace(' -',''),2*i,1.5,.045);verreclair(p,['D6 F6','C6 A5','G5 E6','B5 D6'][i%4],2*i+1,2.5,.035)
        a=c.split();lyre(p,f'{a[0]} - {a[1]} - {a[2]} - - -',2*i,0,1.,.12,-.35,.25,4.)
    fredonne(p,TH,3,0,.13);fredonne(p,CA,5,0,.13);piano(p,aug(TH,2),8,0,.36,.45,.15);fredonne(p,TH,14,0,.14);fredonne(p,RE,16,0,.15);flu(p,oct_(TH,-0),19,0,.10,-.3);choeur(p,'D4 F4 A4',14,0,8,.055,'mm');choeur(p,'C4 E4 G4',16,0,8,.055,'mm');flu(p,[('A4',3),('D5',5)],21,0,.10,-.3)
    for m in(0,6,12,18): p.note(lp(bell(146.8 if m%12 else 110,9,3.4,.15,.75),1500),p.pos(m,2),.07,R(-.6,.6),1.2)
    return p.mix()
def ville_chaude():
    p=Piste(76,32);H=['D3 A3 F4','F2 C3 A3','Bb2 F3 D4','C3 G3 E4','D3 A3 F4','Bb2 F3 D4','G2 D3 Bb3','A2 E3 C#4','F2 C3 A3','C3 G3 E4','Bb2 F3 D4','D3 A3 F4','Bb2 F3 D4','C3 G3 E4','D3 A3 F#4','D3 A3 F#4']
    for i,c in enumerate(H):
        cordes(p,c,2*i,0,8.2,.115,dyn=(.3,.6),att=.7);r=c.split()[0];basse(p,r[:-1]+str(int(r[-1])-1),2*i,8,.2,dyn=(.4,.6),att=.3)
        a=c.split()
        for m in(2*i,2*i+1): lyre(p,' '.join([a[0],a[1],a[2],a[1],a[2],a[1],a[2],a[1]]),m,0,.5,.13);
    for m in range(4,30):
        p.note(taiko(),p.pos(m),.20,0,.25);p.note(cadre(),p.pos(m,2),.12,.3,.25);p.note(tom(),p.pos(m,2.5),.10,-.3,.25)
        for t in(1,3,3.5): p.note(cadre(),p.pos(m,t),.05,.45,.2)
    flu(p,TH,2,0,.17);flu(p,CA,6,0,.17);cors(p,oct_(TH,-1),8,0,.22,dyn=(.4,.65));cors(p,oct_(RE,-1),10,0,.22,dyn=(.4,.7));vielle(p,TH,12,0,.15);vielle(p,CA,14,0,.15)
    solo(p,TH,16,0,.20,v=4,wide=.5);solo(p,RE,18,0,.21,v=4,wide=.5);cors(p,oct_(TH,-1),24,0,.24,dyn=(.5,.8));solo(p,TH,24,0,.20,v=5,wide=.6);solo(p,RE,26,0,.21,v=5,wide=.6);flu(p,[('A5',3),('F#5',1),('D5',4)],28,0,.14)
    for m,c in((16,'F3 A3 C4'),(18,'G3 C4 E4'),(20,'F3 Bb3 D4'),(22,'F3 A3 D4'),(24,'F3 Bb3 D4'),(26,'G3 C4 E4'),(28,'F#3 A3 D4')): choeur(p,c,m,0,7.8,.085,'oh')
    return p.mix()
def chute():
    p=Piste(136,52)
    for m in range(52):
        cr=24<=m<30
        if not cr:
            ostinato(p,m,['D2 D2 A2 D2 C3 A2 D2 A2','F2 F2 C3 F2 A2 C3 F2 C3','Bb1 Bb1 F2 Bb1 D3 Bb2 F2 Bb1','C2 C2 G2 C2 E3 C3 G2 C2'][(m//2)%4],.17)
            for t,g in((0,.5),(1.5,.36),(3,.38)): p.note(taiko(),p.pos(m,t),g*(.7 if m<8 else 1),0,.2)
            for t in np.arange(.5,4,.5): p.note(cadre(),p.pos(m,t),.055*(1.5 if t%1 else 1),.4,.15)
            if m>=8:
                for t in(1,2,2.75,3.5): p.note(tom(),p.pos(m,t),.17*R(.7,1.1),R(-.5,.5),.2)
        else:
            for t in(0,.5): p.note(heart(.9),p.pos(m,t*4),.3,0,.2)
        if m%2==0 and not cr: p.note(whoosh(1.6,200,1500,.5,1.),p.pos(m,2),.05,(-1)**(m//2)*.7,.6)
    A=['D3 A3 F4','F3 C4 A4','Bb2 F3 D4','C3 G3 E4']
    for m in range(8,52,2): 
        if not 24<=m<30: cordes(p,A[(m//2)%4],m,0,7.8,.11,dyn=(.5,.8),att=.06)
    for i,m in enumerate(range(24,30,2)): cordes(p,['Bb2 F3 D4','G2 D3 Bb3','A2 E3 A3'][i],m,0,8,.10,dyn=(.2,.5));
    cors(p,aug(oct_(TH,-1),2),8,0,.27,dyn=(.65,.9),att=.05);cors(p,aug(oct_(RE,-1),2),16,0,.27,dyn=(.7,.95),att=.05);solo(p,TH,24,0,.22);solo(p,[('D5',2),('E5',2),('F5',2),('G5',2)],26,0,.22);solo(p,[('A5',8)],28,0,.2)
    cors(p,aug(TH,2),32,0,.24,dyn=(.75,1.),att=.05);solo(p,aug(TH,2),32,0,.26,v=6,wide=.7,dyn=(.5,.8));solo(p,aug(RE,2),40,0,.27,v=6,wide=.7,dyn=(.5,.85));cors(p,aug(oct_(RE,-1),2),40,0,.28,dyn=(.75,1.),att=.05)
    for m in range(32,48,2): choeur(p,['D4 F4 A4','C4 F4 A4','D4 F4 Bb4','C4 E4 G4'][(m//2)%4],m,0,7.8,.10,'ah',att=.08,dyn=(.55,.8))
    p.note(whoosh(3.2,120,2600,.92,1.),p.pos(30,0),.25,0,.7);p.note(frappe_metal(),p.pos(32),.35,0,.5);return p.mix(glue=.45)
def givre():
    p=Piste(116,44)
    for m in range(44):
        cr=20<=m<24
        if m%2==0: verreclair(p,['Eb6 D6 A5','Ab5 D6 Eb6','F6 Eb6 Bb5','E6 C#6 A5'][(m//2)%4],m,.5,.06,.7)
        if not cr:
            ostinato(p,m,['D2 D2 Eb3 D2 D2 A2 D2 Ab2','D2 D2 Eb3 D2 C3 A2 F2 Eb2','Bb1 Bb1 D3 Bb1 Bb1 F2 Eb2 D2','A1 A1 Bb2 A1 A1 E2 G2 C#2'][(m//2)%4],.18)
            for t,g in((0,.52),(1,.26),(2.5,.42)): p.note(taiko(),p.pos(m,t),g,0,.2)
            for t in(.5,1.5,2,3,3.5): p.note(tom(),p.pos(m,t),.2*R(.6,1.1),R(-.6,.6),.2)
            for t in np.arange(0,4,.5): p.note(hp(cadre(),2200),p.pos(m,t),.10,.5,.2)
        if m%4==2: p.note(modal([R(1700,2100),R(3100,3900),R(5000,6100)],[1,.6,.4],[.5,.3,.15],1.6),p.pos(m,3),.10,R(-.8,.8),.8)
    for m in range(0,44,4): souffle_froid(p,m,14,.13)
    for i,c in enumerate(['D3 Eb3 A3','D3 F3 Ab3','Bb2 D3 A3','A2 Bb2 E3']*3):
        if i<11: cordes(p,c,4*i,0,15,.11,dyn=(.35,.8),att=.3,vib=.002);choeur(p,c.replace('3','4').replace('2','3'),4*i,0,14,.06+.03*(i>5),'ah' if i>5 else 'mm',att=.5,dyn=(.3,.7))
    cors(p,motif(3),4,0,.3,dyn=(.75,1.),att=.04);cors(p,motif(3),12,0,.3,dyn=(.75,1.),att=.04);fredonne(p,TH,20,0,.20);fredonne(p,[('G4',1),('F4',1),('Eb4',2),('D4',4)],22,0,.18);cors(p,motif(4),24,0,.33,dyn=(.85,1.),att=.04);cors(p,aug(oct_(TH,-1),2),32,0,.30,dyn=(.8,1.),att=.05);cors(p,motif(4),40,0,.33,dyn=(.85,1.),att=.04)
    for m in(0,24,32): p.note(frappe_metal(),p.pos(m),.35,0,.5)
    return p.mix(glue=.45)
def fele(f,d=5.,g=1.):
    """cloche fêlée : partiels faux qui frisent"""
    x=bell(f,d,1.5,1.4,.97)+.8*bell(f*1.043,d,1.1,.6,.95);return g*(x+.10*bp(noise(d),900,4200)*ad(d,.001,.35)*np.sign(np.sin(2*np.pi*f*t_(d))))
def halvar():
    p=Piste(130,52);rythme(p,0,24,1.);rythme(p,28,52,1.12)
    for m in range(52):
        if not 24<=m<28: ostinato(p,m,['D2 D2 D3 D2 C3 D2 A2 D2','D2 D2 D3 D2 Eb3 D2 C3 A2','Bb1 Bb1 Bb2 Bb1 A2 F2 D2 Bb1','G1 G1 G2 D2 A1 A1 E2 C#2'][(m//2)%4],.2)
    for m in range(0,52,4):
        if m!=24: p.note(fele([73.4,65.4,58.3,55][(m//4)%4]*2),p.pos(m),.24,-.3,.5);p.note(fele([220,233,174.6,207.7][(m//4)%4]),p.pos(m,2.5),.12,.5,.6)
    for m in range(2,52,4):
        if m!=26: p.note(frappe_metal(),p.pos(m,2),.26,.2,.4);p.note(thump(110,34,1.2,.05,.2),p.pos(m,2),.4,0,.3)
    C=['D4 F4 A4','C4 Eb4 A4','D4 F4 Bb4','C#4 E4 A4']
    for i in range(13):
        m=4*i
        if m==24: continue
        choeur(p,C[i%4]+(' D5' if i>6 and i%4!=3 else ''),m,0,14.6,.13,'ah',att=.07,dyn=(.6,.95));cordes(p,C[i%4],m,0,15,.10,dyn=(.5,.85),att=.05)
    cors(p,motif(3),4,0,.32,dyn=(.8,1.),att=.04);cors(p,[('D4',1.5),('C4',.5),('A3',2),('G3',1),('F3',1),('A3',2)],8,0,.32,dyn=(.8,1.),att=.04);cors(p,motif(4),14,0,.32,dyn=(.85,1.),att=.04);cors(p,motif(3),20,0,.3,dyn=(.8,1.),att=.04)
    piano(p,[(n,b) for n,b in TH],24,0,.42,.45);drone(p,'D2 A2',24,16,.16);piano(p,[('D5',1.5),('C5',.5),('Bb4',2),('A4',4)],26,0,.42,.45);p.note(whoosh(1.9,150,3000,.92,1.),p.pos(27),.25,0,.7)
    cors(p,aug(oct_(TH,-1),2),28,0,.34,dyn=(.9,1.),att=.04);solo(p,aug(TH,2),28,0,.24,v=6,wide=.7,dyn=(.6,.9));cors(p,motif(4),36,0,.35,dyn=(.9,1.),att=.04);cors(p,motif(3),36,0,.28,dyn=(.9,1.),att=.04);cors(p,aug(oct_(RE,-1),2),40,0,.34,dyn=(.9,1.),att=.04);solo(p,aug(RE,2),40,0,.24,v=6,wide=.7,dyn=(.6,.9));cors(p,motif(4),48,0,.35,dyn=(.9,1.),att=.04)
    return p.mix(glue=.45)
def adieu():
    p=Piste(56,17);H=['D3+A3','Bb2+F3','F2+C3','C3+G3','D3+A3','G2+D3','Bb2+F3','D3+A3']
    for i,h in enumerate(H): piano(p,[(h,4),(h.split('+')[1]+'+'+{'D':'F','B':'D','F':'A','C':'E','G':'Bb'}[h[0]]+'3',4)],2*i,0,.17,.3,-.2)
    piano(p,TH,2,0,.34,.45,.1);piano(p,CA,4,0,.34,.45,.1);vielle(p,TH,8,0,.12);vielle(p,RE,10,0,.13);piano(p,[('A4',1.5),('G4',.5),('F4',2),('E4',2),('D4',4)],13,0,.32,.4,.1)
    for i,c in enumerate(['D3 A3 D4','G2 D3 Bb3','Bb2 F3 D4']): cordes(p,c,8+2*i,0,8.2,.06,dyn=(.1,.3),att=2.,rel=2.)
    return p.mix()
def etoile():
    p=Piste(60,22,queue=10);drone(p,'D2 A2',0,16,.14)
    for i,(c,g,d1) in enumerate([('D3 A3 E4',.07,.2),('Bb2 F3 D4',.08,.3),('F3 C4 A4',.10,.4),('C3 G3 E4',.11,.5),('G2 D3 Bb3',.13,.65),('Bb2 F3 D4',.15,.8),('C3 G3 E4 C5',.17,.95),('D3 A3 F#4 D5',.18,1.)]): cordes(p,c,2*i,0,8.2,g,dyn=(d1*.6,d1),att=1.2 if i<5 else .5,rel=1.4)
    flu(p,TH,2,0,.13);fredonne(p,TH,5,0,.13);vielle(p,TH,8,0,.17);vielle(p,RE,10,0,.19,dyn=(.6,.85))
    for m,c,g in((8,'G3 Bb3 D4',.07),(10,'F3 Bb3 D4',.10),(12,'G3 C4 E4 G4',.13),(14,'A3 D4 F#4 A4',.15)): choeur(p,c,m,0,8.1,g,'ah' if m>9 else 'oh',att=.8,dyn=(.4,.95),rel=1.6)
    cors(p,oct_(TH,-1),12,0,.28,dyn=(.7,1.));solo(p,[('E5',2),('G5',2),('F#5',2),('A5',2)],12,0,.24,v=6,wide=.6,dyn=(.6,.9));solo(p,[('D6',7)],14,0,.16,v=4,wide=.5)
    for m in(10,11,12,13):
        for t in((0,2) if m<12 else (0,1,2,3)): p.note(taiko(),p.pos(m,t),.12+.10*(m-10)+.02*t,0,.5)
    for t in np.arange(0,4,.25): p.note(tom(),p.pos(13,t),.05+.07*t,0,.4)
    p.note(taiko(),p.pos(14),.7,0,.6);p.note(bell(73.4,9,3.5,.5,.9),p.pos(14),.3,0,.6)
    # tout se vide : il ne reste qu'une note qui monte, puis le vent
    verreclair(p,'D6 A5 F#5 D5',16,1,.07,2.2);fredonne(p,[('D5',2),('C5',.75),('A4',5)],18,0,.11);souffle_froid(p,16,24,.05);return p.mix(boucle=False)
def dernier_pas():
    p=Piste(56,35)
    for m in range(35):
        k=min(1,m/18)*(1 if m<31 else .4)
        if m<33: p.note(lp(taiko(1.,48),240 if m<16 else 900),p.pos(m),.24+.10*k,0,.4);p.note(lp(taiko(1.,44),220 if m<16 else 700),p.pos(m,2),.13+.08*k,0,.4)
    fredonne(p,TH,1,0,.15);fredonne(p,CA,3,0,.15)
    H={5:'D3 A3 D4',7:'Bb2 F3 D4',9:'F2 C3 A3',11:'C3 G3 E4',13:'D3 A3 F4',15:'Bb2 F3 D4',17:'G2 D3 Bb3',19:'A2 E3 A3',21:'F3 C4 A4',23:'C3 G3 E4',25:'Bb2 F3 D4',27:'D3 A3 F#4',29:'Bb2 F3 D4',31:'D3 A3 D4'}
    for m,c in H.items():
        g=.05+.10*np.clip((m-5)/16,0,1)*(1 if m<29 else .5);cordes(p,c,m,0,8.3,g,dyn=(.2+.02*min(m,22),.3+.025*min(m,24)),att=1.1,rel=1.5)
        if 9<=m<31: r=c.split()[0];basse(p,r[:-1]+str(int(r[-1])-1),m,8,.18)
        if m>=9:
            a=c.split();lyre(p,' '.join([a[0],a[1],a[2],a[1]]*2),m,0,1.,.12 if m<30 else .07)
    vielle(p,TH,5,0,.13);vielle(p,RE,7,0,.14);flu(p,TH,9,0,.14);fredonne(p,TH,9,0,.10);flu(p,CA,11,0,.14)
    solo(p,TH,13,0,.15,v=3,wide=.4);solo(p,RE,15,0,.16,v=4,wide=.5);cors(p,oct_(TH,-1),17,0,.2,dyn=(.35,.6));solo(p,TH,17,0,.17,v=5,wide=.6);vielle(p,[('A4',2),('G4',2),('F4',2),('E4',2)],19,0,.15);solo(p,[('D5',4),('C#5',4)],19,0,.16,v=5,wide=.6)
    solo(p,TH,21,0,.24,v=8,wide=.9,dyn=(.5,.75));cors(p,oct_(TH,-1),21,0,.24,dyn=(.5,.8));solo(p,RE,23,0,.25,v=8,wide=.9,dyn=(.5,.8));cors(p,oct_(RE,-1),23,0,.25,dyn=(.55,.85));solo(p,[('F5',2),('E5',1),('D5',1),('C5',2),('D5',2)],25,0,.24,v=8,wide=.9,dyn=(.5,.8));solo(p,[('F#5',6)],27,0,.2,v=8,wide=.9)
    for m,c in((13,'F3 A3 D4'),(15,'F3 Bb3 D4'),(17,'G3 Bb3 D4'),(19,'E3 A3 C#4'),(21,'F3 A3 C4 F4'),(23,'G3 C4 E4 G4'),(25,'F3 Bb3 D4 F4'),(27,'F#3 A3 D4 A4')): choeur(p,c,m,0,8.1,.05+.008*(m-13),'ou' if m<21 else 'oh',att=.8,dyn=(.3,.45+.02*(m-13)))
    for m,g in((21,.16),(25,.13)): p.note(bell(73.4,9,3.5,.4,.9),p.pos(m),g,0,.7)
    fredonne(p,TH,29,0,.15);fredonne(p,CA,31,0,.14);return p.mix()
def hiver():
    """un seul instrument : la vielle, en rubato"""
    p=Piste(60,9,queue=9);t=.4
    for q in(TH,RE,CA):
        prev=None
        for i,(n,b) in enumerate(q):
            f=1.32*(1+.10*(i==len(q)-1)+.06*(i==0)) if q is not CA else 1.5*(1+.05*i);d=b*f;p.note(ens(n[:-1]+str(int(n[-1])-1),d*1.02,'archet',1,.18,.7 if i<len(q)-1 else 1.6,(.3,.6),.0,2,.0065,gl=prev,breath_=.07),t,.3,0,.55);prev=hz(n)/2;t+=d
        t+=.9
    return p.mix(boucle=False)
LU={'ville':-20,'ville_nuit':-20.5,'ville_chaude':-19,'chute':-17,'givre':-17,'halvar':-16.5,'adieu':-20.5,'etoile':-17.5,'dernier_pas':-18.5,'hiver':-20}
if __name__=='__main__':
    for n in (sys.argv[1].split(',') if len(sys.argv)>1 else LU):
        dsp.seed(zlib.crc32(n.encode())%10**6);x=globals()[n]();b=n not in('etoile','hiver')
        if not b: x=fadeout(cut_tail(x,-55),2.5)
        x=ogg('mus_'+n,x,LU[n],4 if n not in('etoile','dernier_pas','hiver') else 5,loop=b);print(n,round(x.shape[1]/SR,1),flush=True)
