"""Musiques du chapitre II. python3 musiques2.py nom[,nom]"""
from musiques import *
import musiques,sys,zlib
def verreclair(p,ns,m,t,g=.05,k=1.6): 
    for i,n in enumerate(ns.split()): p.note(modal([hz(n),hz(n)*2.76,hz(n)*5.4],[1,.35,.12],[k,k*.4,k*.15],k*2.4),p.pos(m,t+i*.5)+R(0,.02),g*R(.7,1.1),R(-.8,.8),.9)
def verre():
    p=Piste(66,16);ac=['D3 A3 E4','F3 C4 G4','Bb2 F3 C4','G2 D3 A3','D3 A3 F4','Ab2 Eb3 Bb3','Bb2 F3 D4','A2 E3 B3']
    for i,c in enumerate(ac): cordes(p,c,2*i,0,8.3,.12,dyn=(.2,.5),att=1.4,rel=1.6);p.note(ens(c.split()[0],8*p.b,'archet',3,1.4,1.4,(.2,.4)),p.pos(2*i),.16,0,.3)
    for m in range(16): verreclair(p,['A5 D6 E6 A6','C6 G5 D6 F6','F5 C6 D6 A6','D6 A5 F6 E6'][(m//2)%4],m,[0,1.5][m%2],.055)
    solo(p,motif(5),1,0,.16);solo(p,[('E5',2),('D5',1),('A4',3)],5,0,.15);solo(p,motif(5),9,0,.17,fem=1.1);solo(p,[('F5',2),('Eb5',1),('Bb4',1),('A4',4)],13,0,.16)
    for m,c in((4,'F4 A4 C5'),(6,'D4 G4 Bb4'),(10,'Eb4 G4 Bb4'),(12,'D4 F4 A4')): choeur(p,c,m,0,8,.09,'ou',fem=1.12)
    for m in(0,8): p.note(taiko(),p.pos(m),.35,0,.6)
    return p.mix()
def forge():
    p=Piste(84,24)
    for m in range(24):
        ostinato(p,m,['D2 D2 F2 D2 Ab2 G2 F2 D2','D2 D2 F2 D2 Bb2 A2 F2 E2','Bb1 Bb1 D2 Bb1 F2 E2 D2 Bb1','G1 G1 Bb1 G1 A1 A1 C#2 E2'][(m//2)%4],.13)
        p.note(taiko(),p.pos(m),.42,0,.3);p.note(taiko(),p.pos(m,2.5),.28,0,.3)
        if m%2: p.note(metal(R(230,250),1.6,.35,.9),p.pos(m,2),.10,.5,.5);p.note(metal(R(330,350),1.2,.2,.9),p.pos(m,3.5),.06,-.5,.5)
    ac=['D3 A3 D4','D3 Bb3 F4','Bb2 F3 D4','G2 D3 Bb3','D3 A3 F4','Ab2 Eb3 C4','Bb2 F3 D4','A2 E3 C#4']
    for i in range(12): cordes(p,ac[i%8],2*i,0,8.3,.11,dyn=(.25,.55))
    cors(p,motif(3),4,0,.24);cors(p,motif(3),12,0,.26,dyn=(.6,.85));cors(p,[('F3',2),('Eb3',1),('D3',1),('Bb2',4)],16,0,.24);choeur(p,'D3 A3 D4',8,0,8,.11,'oh');choeur(p,'Ab3 C4 Eb4',18,0,8,.11,'oh');choeur(p,'A3 C#4 E4',22,0,7.5,.11,'ah')
    return p.mix()
def blanc():
    p=Piste(54,12)
    for i,c in enumerate(['D3 G3 A3 E4','C3 G3 Bb3 F4','Bb2 F3 A3 E4','D3 A3 C4 G4','Eb3 Bb3 F4 A4','D3 A3 E4 F4']): choeur(p,c,2*i,0,8.4,.11,'mm' if i%2 else 'ou',att=1.8,rel=2.2,fem=1.1);drone(p,c.split()[0][:-1]+'2',2*i,8.4,.12)
    for m in range(12): x=bell(R(292,294.5) if m%3 else 146.8,7,2.6,.1,.7);p.note(x[::-1]*np.linspace(0,1,len(x))**2,p.pos(m)-0 if m else 0,.07,R(-.6,.6),.9)
    for i,n in enumerate(['A5','G5','E5','F5','D5','E5']): solo(p,[(n,5)],2*i,1.5,.10,fem=1.15)
    for m in(0,3,6,9): p.note(heart(),p.pos(m),.22,0,.4)
    return p.mix()
def cosmos_combat():
    p=Piste(138,24);rythme(p,0,16,1.);rythme(p,16,18,.6,False);rythme(p,18,24,1.1)
    for m in range(24):
        if not 16<=m<18: ostinato(p,m,['D2 D2 D3 D2 F2 D2 Eb2 D2','D2 D2 D3 D2 Ab2 G2 F2 Eb2','Bb1 Bb1 Bb2 Bb1 D2 F2 Eb2 D2','G1 G1 G2 G1 A1 A1 C2 C#2'][(m//2)%4],.21)
    for m,o in((0,3),(8,4),(18,4)): cors(p,motif(o),m,0,.30,dyn=(.75,1.),att=.04)
    cors(p,[('A3',1.5),('Bb3',.5),('F3',2),('G3',1.5),('A3',.5),('D3',2)],4,0,.28,dyn=(.7,.95),att=.04);cors(p,[('D4',1.5),('Eb4',.5),('Bb3',2),('C4',1),('A3',3)],12,0,.29,dyn=(.7,1.),att=.04)
    for m,c in((0,'D4 F4 A4'),(4,'Bb3 D4 F4'),(8,'D4 Ab4 C5'),(12,'G3 D4 Bb4'),(16,'Eb4 G4 Bb4'),(18,'D4 A4 D5'),(21,'C#4 E4 A4')): choeur(p,c,m,0,7.4,.12,'ah',att=.08,dyn=(.6,.85));cordes(p,c,m,0,7.6,.10,dyn=(.5,.8),att=.05)
    for m in(0,8,18): p.note(frappe_metal(),p.pos(m),.35,0,.5)
    return p.mix(glue=.45)
def juge():
    p=Piste(126,32);rythme(p,0,14,1.);rythme(p,16,32,1.1)
    for m in range(32):
        if m not in(14,15): ostinato(p,m,['D2 A2 D2 Bb2 D2 A2 D2 Ab2','D2 A2 D2 Bb2 D2 C3 Bb2 A2','F2 C3 F2 Db3 F2 C3 Eb2 Bb2','A1 E2 A1 F2 A1 G2 E2 C#2'][(m//2)%4],.20)
    for m in range(0,32,4): p.note(bell([73.4,65.4,87.3,55][(m//4)%4],7,2.6,1.2,.95),p.pos(m),.34,0,.45)
    for m,c in((0,'D4 F4 A4 D5'),(4,'C4 F4 A4'),(8,'F4 Ab4 C5'),(12,'E4 A4 C#5'),(16,'D4 F4 Bb4 D5'),(20,'Eb4 Ab4 C5 Eb5'),(24,'F4 Ab4 Db5 F5'),(28,'E4 A4 C#5 E5')): choeur(p,c,m,0,14.5,.13,'ah',att=.08,dyn=(.65,.9));cordes(p,c,m,0,15,.10,dyn=(.5,.85),att=.05)
    for m,o in((2,3),(10,3),(18,4),(26,4)): cors(p,motif(o),m,0,.33,dyn=(.8,1.),att=.04);cors(p,motif(o-1),m,0,.26,dyn=(.8,1.),att=.04)
    return p.mix(glue=.45)
def trame():
    p=Piste(100,24);rythme(p,4,12,.8,False);rythme(p,12,24,1.05)
    for m in range(24):
        if m>=4: ostinato(p,m,['D2 D2 A2 D2 Bb2 A2 F2 D2','Bb1 Bb1 F2 Bb1 A2 F2 D2 Bb1','G1 G1 D2 G1 Bb2 G2 D2 G1','A1 A1 E2 A1 C#3 A2 E2 A1'][(m//2)%4],.18)
    for i,c in enumerate(['D3 A3 F4','Bb2 F3 D4','G2 D3 Bb3','A2 E3 C#4']*3): choeur(p,c.replace('2','3') if i>5 else c,2*i,0,8.3,.13,'oh' if i<6 else 'ah',att=.6 if i<6 else .1,dyn=(.4,.7) if i<6 else (.65,.95));cordes(p,c,2*i,0,8.3,.12,dyn=(.4,.75))
    solo(p,motif(5),0,0,.2);cors(p,motif(3),8,0,.28,dyn=(.6,.9));cors(p,motif(4),12,0,.34,dyn=(.85,1.),att=.04);cors(p,motif(4),20,0,.36,dyn=(.9,1.),att=.04);solo(p,[('D5',2),('F5',1),('E5',1),('A5',4),('G5',2),('F5',2),('E5',4)],16,0,.22,fem=1.1)
    for m in(4,12,20): p.note(frappe_metal(),p.pos(m),.4,0,.5)
    return p.mix(glue=.45)
def recit():
    p=Piste(60,16);drone(p,'D2 A2',0,34,.17);drone(p,'D2 Ab2',8,32,.17)
    for i,c in enumerate(['D3 F3 A3','D3 F3 Bb3','C3 F3 Ab3','Bb2 Eb3 G3','D3 F3 A3','Db3 F3 Ab3','Bb2 D3 G3','A2 E3 A3']): cordes(p,c,2*i,0,8.4,.11,dyn=(.15,.5),att=1.8,rel=1.8)
    for m in range(16): p.note(heart(),p.pos(m),.26 if m%2==0 else .14,0,.3)
    p.chant([('A3',2),('Bb3',1),('F3',5)],2,0,.13,.7,kind='archet',v=2,att=.4,rel=1.2,dyn=(.3,.6),wide=.2);solo(p,motif(4),6,0,.13);p.chant([('D4',2),('Eb4',1),('Ab3',5)],10,0,.14,.7,kind='archet',v=2,att=.4,rel=1.2,dyn=(.3,.6),wide=.2);choeur(p,'D3 A3 D4',12,0,14,.09,'mm',att=2)
    for m in(4,12): p.note(bell(55,7,3,.4,.8),p.pos(m),.2,0,.7)
    return p.mix()
def fin():
    p=Piste(60,18)
    for i,c in enumerate(['D3 A3 F#4','B2 F#3 D4','G2 D3 B3','A2 E3 A3','D3 A3 F4','Bb2 F3 D4','G2 D3 B3','A2 E3 C#4','D3 A3 F#4']): cordes(p,c,2*i,0,8.4,.13,dyn=(.2,.55),att=1.5,rel=1.8);choeur(p,' '.join(c.split()[1:]),2*i,1,6.8,.07+.008*i,'ou',att=1.6,fem=1.12)
    for m in range(18): verreclair(p,['A5 D6 F#6','F#5 B5 D6','D6 G5 B5','E6 A5 C#6'][(m//2)%4],m,.5,.04)
    solo(p,[('A4',2),('D5',1),('F#5',3),('E5',1),('D5',3)],2,0,.17);solo(p,motif(5),8,0,.17);solo(p,[('B4',2),('D5',1),('G5',3),('F#5',2),('E5',4),('D5',6)],12,0,.18,fem=1.1);return p.mix()
LU={'cosmos_combat':-17,'juge':-16.5,'trame':-17,'recit':-20,'blanc':-20,'verre':-19,'forge':-18.5,'fin':-18}
if __name__=='__main__':
    for n in sys.argv[1].split(','): dsp.seed(zlib.crc32(n.encode())%10**6);x=globals()[n]();x=ogg('mus_'+n,x,LU[n],loop=True);print(n,round(x.shape[1]/SR,1),flush=True)
