"""Ambiances en boucle du chapitre III. python3 ambiances3.py [nom,nom]"""
import sys,zlib; from ambiances import *; from sfx3 import brouhaha,grince,bois,bouche,glisse,crac,VO_
import dsp
def lit(o,D,L):
    for f,a,q,p,s in L: y,_=vent(D,f,a,q,p,s);add(o,y,0,.5,p)
def ville_froide():
    D=34;o=base(D+9);lit(o,D,[(170,.8,1.3,-.5,11),(200,.8,1.3,.5,12),(430,.55,5.,-.7,13),(520,.5,6.,.7,14),(880,.20,9.,.2,15),(2700,.14,1.3,-.5,16),(3100,.14,1.3,.6,17)])
    for i in range(6): add(o,reverb(lp(grince(R(.6,1.3),R(140,260),R(180,330)),1800),'cath',.9),R(0,D),R(.12,.22),R(-.9,.9))
    for i in range(3): add(o,reverb(lp(bois(R(150,230),.6)+.8*thump(110,50,.6,.03,.06),1400),'cath',.8),R(0,D),.3,R(-.9,.9))
    for i in range(3): add(o,reverb(link(R(.7,1.)),'cath',.9),R(0,D),.06,R(-.9,.9))
    return wrap(o,D),-28
def ville_vive():
    D=38;o=base(D+9);b=brouhaha(D,12,1.5);r=reverb(np.concatenate([b,b],1),'cath',.8,0.)[:,n_(D):n_(2*D)];o[:,:n_(D)]+=lp(.20*b+.26*r,2600)
    lit(o,D,[(190,.35,1.3,-.5,21),(220,.35,1.3,.5,22)])
    l=np.stack([lp(brown(D+1.5),300),lp(brown(D+1.5),300)]);o[:,:n_(D)]+=.06*jonction(l,D)
    for i in range(190): d=.08;add(o,bp(noise(d),R(700,2500),R(4000,8000))*ad(d,.0004,R(.001,.008)),R(0,D),R(.1,1)**3*.6,R(-.1,.7))
    for t0,f,p,n in((3.,R(620,660),-.75,7),(14.5,R(500,540),.8,5),(25.,R(620,660),-.75,8)):   # un forgeron, un charpentier
        for k in range(n): add(o,reverb(lp(modal([f,f*2.7,f*4.9],[1,.6,.3],[.18,.08,.04],.8)+.5*thump(140,60,.8,.01,.03),3400),'cath',.7),t0+k*.62+R(-.03,.03),.20*(1.15 if k%2==0 else .7),p)
    for k in range(16): add(o,reverb(lp(bois(R(160,240),.4)+thump(90,45,.4,.02,.05),1500),'cath',.4),9+k*.52+R(-.04,.04),.26,-.9+k*.11)   # quelqu'un passe
    for t0,p in((6.5,.6),(19.,-.5),(31.,.3)):
        for j in range(int(R(4,7))): d=R(.1,.16);bb=R(340,430);y=bouche(glisse([(0,bb*1.25),(d,bb*.95)],d),[(0,'i' if p>0 else 'a'),(d,'e')],.35,1.32,.4)*env([(0,0),(.02,1),(d,0)],d);add(o,reverb(lp(y/np.abs(y).max(),3000),'cath',1.,.25),t0+j*.21+R(0,.03),.15,p)
    for t0,b1,p in((11.7,300,-.6),(28.,190,.7)): d=.9;y=bouche(glisse([(0,b1),(.25,b1*1.35),(d,b1)],d),[(0,'o'),(.3,'e'),(d,'o')],.2,1.1,.6)*env([(0,0),(.08,1),(.6,.7),(d,0)],d);add(o,reverb(lp(y/np.abs(y).max(),2200),'cath',1.,.15),t0,.13,p)
    return wrap(o,D),-27
def dehors():
    D=36;o=base(D+9);lit(o,D,[(130,1.1,1.2,-.6,31),(150,1.1,1.2,.6,32),(620,.5,4.5,-.8,33),(760,.45,5.,.8,34),(3300,.28,1.1,-.5,35),(3900,.28,1.1,.5,36)])
    for i in range(3): d=3.2;f0=R(150,330);t=t_(d);x=np.sin(2*np.pi*np.cumsum(f0*(1+1.6*np.exp(-t/.10)))/SR)*ad(d,.004,.35)+.5*np.sin(2*np.pi*np.cumsum(f0*1.51*(1+1.9*np.exp(-t/.08)))/SR)*ad(d,.004,.22);add(o,reverb(x,'space',.8,.2),R(0,D),.05,R(-.8,.8))   # la glace du lac qui chante
    return wrap(o,D),-27
def port():
    D=36;o=base(D+10);l=np.stack([lp(brown(D+1.5),85),lp(brown(D+1.5),85)]);o[:,:n_(D)]+=.7*jonction(l,D);lit(o,D,[(110,.8,1.5,-.5,41),(125,.8,1.5,.5,42),(480,.3,5.,.2,43)])
    for i in range(9): add(o,reverb(link(R(1.1,1.9)),'cath',.8),R(0,D),R(.08,.16),R(-.9,.9))
    for i in range(6): add(o,reverb(lp(grince(R(1.,2.2),R(80,130),R(100,170)),1200),'cath',.9),R(0,D),R(.14,.26),R(-.9,.9))
    for i in range(4): add(o,reverb(lp(thump(75,38,1.2,.05,.2)+.8*bois(R(90,130),1.2),700),'cath',.8),R(0,D),.35,R(-.7,.7))
    return wrap(o,D),-27
if __name__=='__main__':
    for n in (sys.argv[1].split(',') if len(sys.argv)>1 else ('ville_froide','ville_vive','dehors','port')):
        dsp.seed(zlib.crc32(n.encode())%10**6);x,l=globals()[n]();x=ogg('amb_'+n,x,l,4,loop=True);print(n,x.shape[1]/SR,flush=True)
