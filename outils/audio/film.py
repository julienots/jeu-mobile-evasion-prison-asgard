"""Bande-son du film, 90 s, calée à la seconde (voix à part)."""
from musiques import *
import dsp
def film():
    p=Piste(60,23,4,4);D=94;A=lambda x,at,g=1.,pan=0.,rv=.35: p.note(x,at,g,pan,rv)
    # 0-10 : une étoile s'éteint
    for k,f in enumerate([hz('D5'),hz('A5'),hz('D6'),hz('F6')]): A(np.sin(2*np.pi*f*np.cumsum(env([(0,1),(3.2,1),(6,.5)],6))/SR)*env([(0,0),(1.2,1),(3.4,.8),(4.6,0),(6,0)],6),0,.05,(k-1.5)*.4,.9)
    A(fadeout(1.8*sweep(60,24,4.5,1.)*ad(4.5,.04,1.5),.5),4.2,.55,0,.4);A(lp(brown(6.5),140)*env([(0,0),(3,.5),(5.6,1),(6.5,0)],6.5),4.2,.30,0,.2)
    A(grains(5,env([(0,0),(4.6,70),(5,0)],5),(120,900),(.01,.05)),5,.18,.3,.4);p.note(ens('D2',5.5,'cordes',5,3.5,.3,(.1,.9)),4.4,.3)
    # 10-22 : bataille
    A(frappe_metal(),10,.5,0,.4);A(mur(),10,.45)
    for i in range(24):
        t=10+i*.5
        for o,g in [(0,.5),(.1875*2,.22),(.25,.2)]: A(taiko() if o==0 else tom(),t+o,g*(.8+.03*i),R(-.4,.4),.22)
        p.note(ens(['D2','D2','Eb2','D2','F2','Eb2','D2','C2'][i%8],.2,'cordes',4,.012,.09,(.8,.95),.6,8,0),t,.26,0,.2);p.note(ens(['D3','D3','Eb3','D3','F3','Eb3','D3','C3'][i%8],.2,'cordes',4,.012,.09,(.8,.95),.6,8,0),t+.25,.18,0,.2)
    ch=lambda seq,at,g,o,**k: [None for _ in [0]] and p.chant([(n,b) for n,b in seq],0,at,g,.45,kind='cor',**{**dict(v=4,att=.05,rel=.4,dyn=(.75,1.),wide=.5),**k})
    ch([('D3',.75),('F3',.25),('Eb3',.5),('Bb2',.5),('A2',2.6)],10.5,.36,3);ch([('D4',.75),('F4',.25),('Eb4',.5),('Bb3',.5),('A3',2.8)],16,.34,4);ch([('D3',.75),('F3',.25),('Eb3',.5),('Bb2',.5),('A2',2.8)],16,.3,3)
    for n in ('D4','F4','A4'): p.note(ens(n,5.6,'ah',6,.3,.3,(.4,1.),cents=13,breath_=.08),16,.13,0,.6)
    for i in range(34): A(metal(R(420,1300),1.2,R(.08,.3),.93,14)+.4*bp(noise(1.2),2500,9000)*ad(1.2,.0006,.01),10.4+R(0,11),R(.05,.2),R(-.9,.9),.5)
    for i in range(7): A(horn_loin(),11.5+1.4*i+R(0,.6),.07,R(-.9,.9),1.)
    for i in range(9): A(whoosh(.6,140,900),10.6+R(0,10.6),.3,R(-.8,.8),.3)
    A(2.4*thump(95,24,2.5,.15,.5)+1.*stone(3.,2.5,1.5),21.6,.6,0,.5);A(frappe_metal(),21.6,.4,0,.8)
    # 22-36 : Tribunal, choeur grave
    for t,c in [(22.6,'D2 A2 D3 F3'),(26,'D2 Bb2 D3 F3'),(29.4,'Eb2 Bb2 Eb3 G3'),(32.6,'D2 A2 D3 E3')]:
        for n in c.split(): p.note(ens(n,3.3,'oh',7,.7,1.,(.35,.6),cents=13,breath_=.09),t,.17,0,.7)
        p.note(ens(c.split()[0],3.3,'cordes',5,.8,1.,(.25,.45)),t,.16,0,.3)
    for t in (23,26.4,29.8,33): A(taiko(),t,.32,0,.8)
    ch([('D3',1.5),('F3',.5),('Eb3',1),('Bb2',1),('A2',3)],27,.16,3,dyn=(.3,.5),att=.2)
    # 36-52 : quatre arrachements
    for k,(t,f,n) in enumerate([(37,73.4,'D3'),(41,77.8,'Eb3'),(45,87.3,'F3'),(49,98,'G3')]):
        u=t_(1.0)/1.0;A(svf(pink(1.),200+3200*u**2.5,2.)*u**2.2,t-1.,.32,0,.3)
        p.note(ens(n,1.2,'ah',7,1.,.12,(.1,1.),cents=16,breath_=.12),t-1.2,.24,0,.4);p.note(ens(hz(n)*1.0595,1.2,'cordes',6,1.,.12,(.1,1.)),t-1.2,.2,0,.3)
        A(bell(f,7,2.8,1.4,.95),t,.62,(-1)**k*.15,.4);A(2.2*thump(100,26,1.8,.08,.35)+.9*stone(1.5,1.8,1.6),t,.55,0,.3)
        A(lp(brown(1.8),120)*ad(1.8,.1,.8),t+.2,.2);p.note(ens('D2',3.,'archet',3,.4,.6,(.2,.4)),t+.3,.13,0,.3)
        for m in ('D5','A5'): A(np.sin(2*np.pi*hz(m)*t_(2.6))*ad(2.6,.25,1.1),t+.3,.03,(-1)**k*.5,1.)
        A(heart(),t+2.2,.4,0,.1)
    # 52-60 : la sentence, presque rien
    p.note(ens('D2',7.4,'archet',2,1.5,1.4,(.12,.22)),52.6,.12,0,.4);p.note(ens('D5',5.5,'cordes',3,2.,1.5,(.05,.15),vib=.002),53.5,.05,0,.8);A(bell(55,4,2.5,.4,.8),58.8,.2,0,.8)
    # 60-70 : les chaînes
    p.note(ens('D2',9,'cordes',5,3,1.5,(.2,.7)),60.5,.18,0,.3)
    for k,t in enumerate((61,63,65,67)):
        for j in range(9): A(link(R(.7,1.2)),t-.85+j*.09+R(0,.03),.10+.02*j,(-1)**k*(.7-.05*j),.4)
        A(2.3*thump(115,27,2.4,.07,.32)+1.3*stone(1.3,2.4,1.9)+.9*bell(150+8*k,2.4,.7,1.3,.96)+.8*metal(300,2.4,.45,.94,18),t,.62,(-1)**k*.45,.45)
    A(whoosh(3.4,70,520,.35,1.),66.9,.55,0,.6);A(1.5*sweep(80,22,3.,.8)*ad(3.,.05,1.),67.3,.5,0,.5)
    # 70-82 : vent, coeur qui ralentit
    for c in (-.9,0,.9):
        n=n_(13.2);t=t_(13.2);fc=330+190*np.sin(2*np.pi*.11*t+c*2)+110*np.sin(2*np.pi*.27*t+c*5)
        A((svf(pink(13.2),fc,3.5)+.4*svf(pink(13.2),fc*2.4,6.))*env([(0,0),(2.,.8),(8,1),(11.4,.35),(13.2,0)],13.2),69.2,.17,c,.4)
    for t,g in [(70,.62),(71.1,.6),(72.35,.55),(73.8,.5),(75.5,.43),(77.55,.35),(80.1,.24)]: A(heart(),t,g,0,.2)
    p.chant([('D4',1.6),('F4',.6),('Eb4',1.2),('Bb3',1.2),('A3',3.4)],0,72.4,.11,.9,kind='ou',v=2,att=.3,rel=1.2,dyn=(.25,.45),fem=1.1)
    for i in range(10): A(stone(R(.4,1.),.4,1.),71+R(0,8.5),.09,R(-.8,.8),.7)
    # 82-90 : noir. la lueur, puis le premier battement à 87.0
    b=lambda d,e: svf(pink(d),env([(0,260),(d*.5,560),(d,240)],d),7.)*env(e,d)
    for c in (-.6,.6): A(b(3.6,[(0,0),(1.8,1),(3.6,0)]),83.,.13,c,.7)
    p.note(ens('D2',2.6,'ou',4,1.8,.4,(.05,.2)),84.2,.08,0,.6)
    A(sat(heart(1.2),1.6),87.,1.15,0,.35);A(1.2*sweep(60,30,2.,.4)*ad(2.,.01,.5),87.,.4,0,.3)
    x=p.sec;r=reverb(p.env,'cath',.5,0.);n=n_(90);o=x[:,:n]+r[:,:n];o=hp(o,28);o+=.6*hp(o,2200)+.2*hp(o,700)
    # silence voulu juste avant le réveil et pendant la sentence
    g=np.ones(n);t=np.arange(n)/SR;g*=np.interp(t,[0,81.6,82.6,86.2,86.99,87.,90],[1,1,.55,.35,.12,1,1]);g*=np.interp(t,[0,52,53,59.8,60.2,90],[1,1,.8,.8,1,1]);o*=g
    o/=np.abs(o).max();return fadeout(comp(o,.4,2.2,.01,.3),1.2)
def horn_loin():
    from sfx import horn
    return lp(horn(R(140,200),.9,.05,.8),1100)
def mur():
    d=3.;return 2.2*thump(90,24,d,.15,.5)+sat(lp(noise(d),2200)*ad(d,.001,.1),2)+grains(d,env([(0,240),(d,0)],d),(200,2500))*.4
if __name__=='__main__':
    dsp.seed(90);x=film();x=ogg('mus_film',x,-17);print('film',x.shape[1]/SR)
