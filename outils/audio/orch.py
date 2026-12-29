"""Orchestre synthétique : ensembles en tables d'onde à formants, percussions modales."""
from dsp import *; import dsp
from sfx import bell,metal,stone,thump,whoosh,link,grains,heart
R=lambda a,b: dsp.rng.uniform(a,b)
N={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def hz(n):
    """'Eb3' -> fréquence"""
    k=N[n[0]]+n.count('b',1)*-1+n.count('#');return 440*2**((k+12*(int(n[-1])+1)-69)/12)
FORM={'ah':[(680,1,90),(1080,.6,110),(2500,.22,170),(3300,.1,250)],'oh':[(430,1,80),(800,.55,100),(2450,.12,170),(3200,.06,250)],
      'ou':[(320,1,70),(720,.3,90),(2300,.05,170)],'mm':[(230,1,90),(900,.06,200)],
      'cordes':[(280,1,160),(480,.9,200),(1050,.6,380),(2500,.35,900)],'cor':[(340,1,220),(620,.7,300),(1200,.2,500)],'archet':[(420,1,200),(1150,.9,350),(2700,.7,800)]}
def table(f,kind,bright,fem=1.):
    h=np.arange(1,int(min(9500,SR*.45)/f)+1);fr=h*f;fl={'cordes':.35,'archet':.3,'cor':.22}.get(kind,.05)
    a=sum(g/(1+((fr-c*fem)/w)**2) for c,g,w in FORM[kind])+fl;a=a*h**(-1.55+.6*bright)*np.exp(-fr/(1300+4200*bright))
    ph=np.random.default_rng(int(f)).uniform(0,6.28,len(h));x=np.arange(2049)/2048*2*np.pi
    y=(a[:,None]*np.sin(np.outer(h,x)+ph[:,None])).sum(0);return y/np.sqrt((y**2).mean())
def ens(f,d,kind='cordes',v=6,att=.6,rel=.9,dyn=(.4,.6),wide=.8,cents=9,vib=.0045,gl=None,fem=1.,breath_=.05):
    """ensemble de v exécutants, stéréo ; dyn = nuance début/fin ; gl = fréquence de départ (portamento)"""
    f=hz(f) if isinstance(f,str) else f;D=d+rel;t=t_(D);n=len(t);o=np.zeros((2,n));a,b=table(f,kind,.15,fem),table(f,kind,1.,fem)
    e=np.clip(t/att,0,1);e=np.sin(e*np.pi/2)**2*np.where(t>d,np.cos(np.clip((t-d)/rel,0,1)*np.pi/2)**2,1)
    dy=np.interp(t,[0,d*.55,d],[dyn[0],max(dyn),dyn[1]]);base=np.full(n,float(f))
    if gl: base=f*(gl/f)**np.exp(-t/.09)
    slow=np.arange(0,D+1,.25)
    for i in range(v):
        p=0 if v==1 else -wide+2*wide*i/(v-1);det=2**(R(-cents,cents)/1200)
        w=np.interp(t,slow,dsp.rng.normal(0,.0012,len(slow)));vd=vib*np.clip((t-.25)/.6,0,1)
        fr=base*det*(1+w+vd*np.sin(2*np.pi*R(4.7,5.7)*t+R(0,6)));ph=(np.cumsum(fr)/SR+R(0,1))%1*2048;k=ph.astype(int);u=ph-k
        s=(a[k]*(1-u)+a[k+1]*u)*(1-dy)+(b[k]*(1-u)+b[k+1]*u)*dy
        s*=e*(1+np.interp(t,slow,dsp.rng.normal(0,.09,len(slow))));add(o,s,R(0,.03),1/np.sqrt(v),p)
    if breath_:
        c0=FORM[kind][0][0]
        for c in (0,1): o[c]+=breath_*bp(dsp.rng.standard_normal(n),c0,min(9000,c0*9))*e*dy*1.4
    return o*(.35+.65*dy)
def pluck(f,d=3.,bright=.5):
    """lyre nordique : corde pincée (Karplus-Strong en filtre récursif)"""
    f=hz(f) if isinstance(f,str) else f;n=int(SR/f);e=dsp.rng.standard_normal(n);e=lp(np.r_[e,e],900+5000*bright)[n:]
    x=np.zeros(n_(d));x[:n]=e/np.abs(e).max();g=.5**(1/(f*.75));den=np.zeros(n+2);den[0]=1;den[n]=-.5*g;den[n+1]=-.5*g
    return fadeout(S.lfilter([1],den,x),.3)
def taiko(g=1.,f=62):
    d=1.6;x=2.*sweep(f*2.1,f,d,.035)*ad(d,.0015,.28)+modal([f*a for a in (1.59,2.14,2.3,2.65,2.92)],[.5,.35,.3,.2,.2],[.16,.12,.1,.08,.07],d)
    return sat(x+.7*bp(noise(d),300,3800)*ad(d,.0008,.018),1.1)*g
def tom(g=1.): return taiko(g,R(92,104))
def cadre(g=1.): d=.5;return g*(bp(noise(d),1400,7000)*ad(d,.0006,.022)+.6*modal([310,520,790],[1,.6,.4],[.04,.03,.02],d))
def frappe_metal(g=1.): d=2.5;return g*(metal(R(170,210),d,.8,.95,20)+.6*thump(120,50,d,.03,.08))
MOTIF=[('D',1.5),('F',.5),('Eb',1),('Bb-',1),('A-',4)]
def motif(o): return [(n.rstrip('-')+str(o-(1 if '-' in n else 0)),b) for n,b in MOTIF]
class Piste:
    def __init__(s,bpm,mesures,temps=4,queue=9):
        s.b=60/bpm;s.D=mesures*temps*s.b;s.T=temps;n=n_(s.D+queue);s.sec=np.zeros((2,n));s.env=np.zeros((2,n))
    def pos(s,m,t=0): return (m*s.T+t)*s.b
    def note(s,x,at,g=1.,pan=0.,rv=.35): add(s.sec,x,at,g,pan);add(s.env,x,at,g*rv,pan)
    def accord(s,notes,m,t,beats,g=.2,rv=.4,**k):
        for i,n in enumerate(notes.split()): s.note(ens(n,beats*s.b,**k),s.pos(m,t),g,0,rv)
    def chant(s,seq,m,t=0,g=.3,rv=.5,leg=1.03,**k):
        prev=None
        for n,b in seq:
            if n!='-': s.note(ens(n,b*s.b*leg,gl=prev,**k),s.pos(m,t),g,0,rv);prev=hz(n)
            t+=b
    def mix(s,salle='cath',wet=.55,glue=.42,boucle=True):
        r=reverb(s.env,salle,wet,0.);n=max(r.shape[1],s.sec.shape[1]);o=np.zeros((2,n));o[:,:s.sec.shape[1]]+=s.sec;o+=r;o=hp(o,34);o+=.7*hp(o,2400)+.25*hp(o,700)
        if boucle:
            o=wrap(o,s.D);L=n_(2);x=np.concatenate([o[:,-L:],o,o[:,:L]],1)
            x=x/np.abs(x).max();x=comp(x,glue,2.2,.02,.25);return x[:,L:-L]
        o=o/np.abs(o).max();return comp(o,glue,2.2,.02,.25)
