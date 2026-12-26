from kit import *
REG={};PTS={}
def mod(nom,**kw):
    def d(f):REG[nom]=(f,kw);return f
    return d
def cyl(k,p,r,h,c,n=None,t=1.,bomb=0.,m=1):
    """fût : tonneau si bomb>0"""
    i0=len(k.F);n=n or k.n(10,6,6);N=m if bomb else 1;pr=[(.001,p[2])]+[(r*(1+bomb*math.sin(i/N*pi)),p[2]+h*i/N) for i in range(N+1)]+[(.001,p[2]+h)];k.tour(pr,n,c,o=(p[0],p[1]),t=t,ref=lambda q:(p[0]+(q.x-p[0])*.5,p[1]+(q.y-p[1])*.5,p[2]+h/2));k.plat(i0)
def sac(k,p,s=1.,rot=0.,t=.62):
    """sac de toile noué : ventre tombant, col froncé"""
    pr=[(.001,-.02),(.30,.0),(.40,.12),(.41,.28),(.31,.47),(.13,.60),(.075,.66),(.16,.74),(.10,.76),(.001,.68)];N=len(pr)-1;p=Vec(p)
    def g(u,v):r,z=pr[int(round(v*N))];a=u*TAU+rot;f=1+.10*math.sin(a*3+1)+(.14*math.cos(a*5) if z>.55 else 0);return p+Vec((math.cos(a)*r*f*s+z*.10*s*math.cos(rot),math.sin(a)*r*f*s*.86,z*s))
    k.nappe(g,10,N,MAR,tour=True,t=t,ref=lambda q:(p.x,p.y,min(q.z,p.z+.4*s)),uv0=(rot,0))
def boite(k,c,s,lay):
    """volume de collision simple"""
    k.nappe(lambda u,v:(c[0]+s[0]*math.cos(u*TAU+pi/4)*1.2,c[1]+s[1]*math.sin(u*TAU+pi/4)*1.2,c[2]+s[2]*v),6,1,lay,tour=True);
    for v in(0,1):I=[k.v((c[0]+s[0]*math.cos(TAU*i/6+pi/4)*1.2,c[1]+s[1]*math.sin(TAU*i/6+pi/4)*1.2,c[2]+s[2]*v)) for i in range(6)];k.f(I if v else I[::-1],[(0,0)]*6,lay)
@mod('v_etal',seed=41)
def etal(k):
    if k.q<0:boite(k,(0,0,-.3),(1.5,.7,1.35),BOI);return []
    n=k.n(9,4)
    k.nappe(lambda u,v:Vec((lerp(-1.6,1.6,u),lerp(-.6,.6,v)+.22*math.cos((u-.5)*pi),.95)),n,1,BOI,ref=(0,0,-1));k.nappe(lambda u,v:Vec((lerp(-1.6,1.6,u)*(1-.08*v),.6+.22*math.cos((u-.5)*pi)-.12*v,lerp(.95,-.2,v))),n,1,BOI,ref=(0,0,.4),t=.85,dbl=True);k.nappe(lambda u,v:Vec((lerp(-1.6,1.6,u),-.6+.22*math.cos((u-.5)*pi),lerp(.95,.75,v))),n,1,BOI,ref=(0,0,.4),dbl=True)
    # voile de toile sur mât courbe
    k.nappe(lambda u,v:Vec((lerp(-1.95,1.95,u),lerp(-1.0,1.35,v),2.75-.55*(2*u-1)**2-.55*v**1.6+.10*math.sin(u*9)*v)),k.n(8,4),k.n(3,1),MAR,t=.62,dbl=True,ref=(0,0,1),uv0=(0,0))
    for d in(-1,1):k.tube([(d*1.55,-.95,-.3),(d*1.72,-.98,1.2),(d*1.75,-.92,2.35)],[.07,.06,.05],BOI,4,up=(0,1,0));k.tube([(d*1.6,1.0,-.3),(d*1.75,1.1,1.0),(d*1.78,1.25,1.75)],[.07,.06,.05],BOI,4,up=(0,1,0))
    if k.q>0:
        for i,(x,y) in enumerate(((-1.1,.3),(-.45,.45),(.25,.42),(.95,.3))):k.tour([(.05,.97),(.26,1.0),(.34,1.2),(.29,1.2),(.2,1.08),(.001,1.10)],7,BOI if i%2 else OR,o=(x,y),ref=lambda p:(x,y,1.12)) ;k.caillou((x,y,1.16),(.2,.2,.12),(ARD,BAS)[i%2],1,i,t=1.3)
    return []
@mod('v_banc',seed=42)
def banc(k):
    n=k.n(9,4,2);ar=lambda u:.30*(2*u-1)**2
    k.nappe(lambda u,v:Vec((lerp(-1.3,1.3,u),(-.28,.28,.28,-.28,-.28)[int(round(v*4))]+ar(u),(.48,.48,.38,.38,.48)[int(round(v*4))]+.10*(2*u-1)**4)),n,4,BOI,ref=lambda p:Vec((p.x,ar((p.x+1.3)/2.6),.43)));[k.bout([(d*1.3,y+.30,z+.1) for y,z in((-.28,.48),(.28,.48),(.28,.38),(-.28,.38))],(d,0,0),BOI) for d in(-1,1)]
    for d in(-1,1):
        k.tube([(d*.85,.13,-.3),(d*.8,.13,.2),(d*.95,.15,.42)],[.16,.10,.18],BAS,k.n(6,3,3))
        if k.q>=0:k.tube([(d*1.25,.02,.45),(d*1.36,-.05,.95),(d*1.15,-.10,1.12)],[.07,.06,.02],BOI,4)
    if k.q>=0:k.tube([(x*1.33,-.05+.30*x*x-.12*(1-x*x),.95) for x in np.linspace(-1,1,n+1)],[.09]*(n+1),BOI,4,ell=.8)
    return []
@mod('v_puits',seed=43)
def puits(k):
    n=k.n(16,8,8);k.tour([(1.5,-1),(1.38,.1),(1.25,.95),(1.35,1.05),(1.1,1.08),(1.0,.9),(.98,-.4)] if k.q>=0 else [(1.5,-1),(1.3,1.05),(.001,1.05)],n,BAS,ref=(0,0,-3) if k.q<0 else (lambda p:(p.x*.9 if math.hypot(p.x,p.y)>1.15 else p.x*1.2,p.y*.9 if math.hypot(p.x,p.y)>1.15 else p.y*1.2,p.z-.01)));
    if k.q>=0:
        k.tour([(1.0,.1),(.001,.1)],n,GLA,ref=(0,0,-5));L=[(math.cos(a)*1.35,0,1.0+math.sin(a)*2.0) for a in np.linspace(0,pi,k.n(9,5))];k.tube(L,.12,BOI,k.n(6,3),up=(0,1,0));toit_(k);k.tube([(0,0,2.9),(0,0,1.7)],.025,BOI,3)
        cyl(k,(0,0,1.3),.2,.38,BOI,k.n(8,4))
    return []
def toit_(k):
    k.nappe(lambda u,v:Vec((lerp(-1.75,1.75,v),math.sin(lerp(-1.25,1.25,u))*1.15*(1-.35*(2*v-1)**2),2.35+1.05*math.cos(lerp(-1.25,1.25,u))+.4*(2*v-1)**2)),k.n(6,3),k.n(6,2),ARD,dbl=True,ref=lambda p:(p.x,0,1.8),uv0=(0,0))
@mod('v_lampe',seed=44)
def lampe(k):
    if k.q<0:k.tube([(0,0,-1),(0,0,2.5),(.15,0,5.0)],[.2,.12,.08],BAS,5);return []
    L=[(0,0,-1),(0,0,.3),(-.12,0,1.8),(-.1,0,3.4),(.25,0,4.55),(.95,0,4.95),(1.45,0,4.6),(1.5,0,4.15)];n=k.n(8,4);R_=[.17,.15,.10,.085,.08,.07,.055,.04];k.tube(L[:3]+liss(L[3:],2) if k.q>0 else L[::2]+[L[-1]],R_[:3]+[float(q) for q in np.interp(np.linspace(0,4,9),range(5),R_[3:])] if k.q>0 else [.16,.1,.08,.05,.04],BAS,k.n(7,3),up=(0,1,0));o=(1.5,0)
    k.tour([(.001,3.1),(.20,3.18),(.30,3.42),(.26,3.75),(.16,3.88)] if k.q>0 else [(.001,3.1),(.3,3.45),(.15,3.88)],n,FEN,o=o,ref=(1.5,0,3.5))
    if k.q>0:
        k.tour([(0.02,4.2),(.12,4.05),(.36,3.86),(.34,3.80),(.1,3.86)],n,OR,o=o,ref=lambda p:(1.5,0,p.z-.2));k.tour([(.001,2.98),(.12,3.05),(.24,3.2),(.2,3.24)],n,OR,o=o,ref=(1.5,0,3.3))
        for i in range(4):a=i*pi/2+.4;k.tube([(1.5+math.cos(a)*r,math.sin(a)*r,z) for r,z in((.22,3.18),(.33,3.45),(.28,3.78),(.2,3.88))],.022,OR,3)
        k.tour([(.42,-.6),(.36,.12),(.22,.25),(.2,.4)],9,BAS);anneau(k,(.62,0,4.35),.26,.035,n=9,m=4)
    PTS['v_lampe']={'lumiere':[1.5,3.5,0]};return []
@mod('v_tonneaux',seed=45)
def tonneaux(k):
    if k.q<0:boite(k,(0,0,-.3),(.95,.75,1.35),BOI);return []
    for i,(x,y,s) in enumerate(((-.55,0,1.),(.5,-.2,.92),(.05,.75,.8))):
        cyl(k,(x,y,-.02),.42*s,1.08*s,BOI,k.n(10,6),bomb=.18,m=k.n(4,2),t=1.1)
        if k.q>0:
            for z in(.2,.86):k.tour([(.42*s*(1+.18*math.sin(z*pi))+.005,z*1.08*s-.04),(.42*s*(1+.18*math.sin(z*pi))+.03,z*1.08*s),(.42*s*(1+.18*math.sin(z*pi))+.005,z*1.08*s+.04)],10,OR,o=(x,y),t=.6)
    if k.q>0:sac(k,(1.12,.5,0),1.,.7)
    return []
@mod('v_bois',seed=46)
def buches(k):
    if k.q<0:boite(k,(0,0,-.3),(1.3,.75,1.35),BOI);return []
    r=random.Random(3);R=[6,5,4,2] if k.q>0 else [2,1];s=1 if k.q>0 else 2.6
    for j,n in enumerate(R):
        for i in range(n):q=.17*s*r.uniform(.85,1.12);x=(i-(n-1)/2)*.36*s;z=.16*s+j*.30*s;d=r.uniform(-.12,.12);k.tube([(x,-.75+d,z),(x+r.uniform(-.03,.03),.75+d,z+r.uniform(-.03,.03))],q,BOI,k.n(6,5),t=r.uniform(.9,1.35))
    for d in(-1,1):k.tube([(d*1.18,-.3,-.3),(d*1.3,-.3,.7),(d*1.22,-.3,1.45)],.06,BAS,k.n(5,3))
    return []
def roue(k,p,R,ax=(1,0,0)):
    p=Vec(p);A=Vec(ax);u_=Vec((0,1,0));w=Vec((0,0,1));n=k.n(12,7)
    k.tube([p+(u_*math.cos(t)+w*math.sin(t))*R for t in np.linspace(0,TAU,n,endpoint=False)],.075,BOI,k.n(5,3),closed=True,up=ax)
    if k.q>0:
        for i in range(5):t=TAU*i/5;k.tube([p,p+(u_*math.cos(t+.25)+w*math.sin(t+.25))*R*.55,p+(u_*math.cos(t)+w*math.sin(t))*R],.04,BOI,3,cap=False,up=ax)
        k.tube([p-A*.12,p+A*.12],.12,OR,6,up=(0,1,0))
@mod('v_charrette',seed=47)
def charrette(k):
    if k.q<0:boite(k,(0,.2,-.2),(.95,1.6,1.4),BOI);return []
    H=lambda u,v:Vec((math.cos(lerp(pi+.15,TAU-.15,u))*(.95+.12*v)*(1-.35*abs(2*v-1)**3),lerp(-1.5,1.6,v),1.35+math.sin(lerp(pi+.15,TAU-.15,u))*.72+.35*abs(2*v-1)**2.4));k.nappe(H,k.n(8,4),k.n(8,3),BOI,dbl=True,ref=lambda p:(0,p.y,1.35),t=1.1)
    for d in(-1,1):roue(k,(d*1.12,-.1,.62),.68);k.tube([(d*.7,1.4,1.0),(d*.62,2.3,.95),(d*.5,3.0,.45)],[.07,.06,.05],BOI,k.n(5,3))
    k.tube([(-1.12,-.1,.62),(1.12,-.1,.62)],.07,BOI,k.n(5,3))
    if k.q>0:
        for v in(.05,.95):k.tube([H(u,v) for u in np.linspace(0,1,7)],.05,OR,3)
        sac(k,(-.12,.55,.78),1.05,.4);sac(k,(.22,-.25,.72),1.0,2.2,.55);sac(k,(-.15,-.95,.90),.85,4.,.68)
    return []
@mod('v_statue2',seed=48,ang=62)
def statue(k):
    n=k.n(14,7,7);k.tour([(1.15,-1),(1.1,.25),(.92,.32),(.88,.75),(.98,.85),(.001,.85)] if k.q>0 else [(1.15,-1),(.92,.82),(.001,.85)],k.n(16,8,7),BAS,ref=(0,0,-2))
    # corps drapé : plis verticaux, tête inclinée et voilée
    pr=[(.62,.8),(.60,1.5),(.50,2.3),(.46,2.9),(.58,3.5),(.60,3.85),(.40,4.12),(.24,4.28),(.30,4.5),(.31,4.75),(.20,5.0),(.02,5.08)] if k.q>0 else ([(.62,.8),(.5,2.4),(.6,3.6),(.25,4.2),(.3,4.6),(.02,5.08)] if k.q==0 else [(.62,.8),(.58,3.7),(.02,5.05)]);N=len(pr)-1
    def g(u,v):r,z=pr[int(round(v*N))];a=u*TAU;pl=1+(.11*math.sin(a*7+z*1.3)*(1-ss(3.0,4.2,z)) if k.q>0 else 0);return Vec((math.cos(a)*r*pl*(1.18 if 3<z<4 else 1),math.sin(a)*r*pl*.86+(.20*ss(3.6,5,z)),z))
    k.nappe(g,k.n(28,8,6),N,MAR,tour=True,t=.9)
    if k.q>=0:
        for d in(-1,1):k.tube([(d*.62,.05,3.75),(d*.80,.25,3.1),(d*.52,.62,2.75),(d*.12,.78,2.85)],[.24,.22,.19,.11],MAR,k.n(7,4),up=(0,0,1),t=.95)
        k.tube([(0,.80,.82),(0,.80,2.2),(0,.78,3.4)],[.07,.06,.05],OR,k.n(5,3),up=(1,0,0));anneau(k,(0,.76,3.85),.42,.06,n=k.n(14,7),m=k.n(5,3))
    if k.q>0:k.nappe(lambda u,v:Vec((math.cos(lerp(.25,pi-.25,u))*(.36+.12*v),.12+math.sin(lerp(.25,pi-.25,u))*(.40+.10*v),lerp(4.95,3.75,v)-.12*math.sin(u*pi)*v)),7,3,MAR,dbl=True,ref=(0,-.2,4.4),t=.82)
    return []
@mod('v_cordage',seed=49)
def cordage(k):
    # chaîne d'amarrage : du quai (0,0,0) au navire (0,20,4)
    P=lambda w:Vec((0,20*w,4*w-3.4*math.sin(w*pi)));ap=lambda w:(P(w+.01)-P(w-.01)).normalized()
    if k.q<0:k.tube([P(w) for w in np.linspace(0,1,5)],.3,OR,4,up=(1,0,0));return []
    if k.q==0:k.tube([P(w) for w in np.linspace(0,1,9)],.2,OR,4,up=(1,0,0));return []
    n=17
    for i in range(n):
        w=(i+.5)/n;t=ap(w);x=Vec((1,0,0));y=t.cross(x);a=x if i%2 else y;c=P(w);k.tube([c+t*math.cos(q)*.80+a*math.sin(q)*.36 for q in np.linspace(0,TAU,8,endpoint=False)],.11,OR,4,closed=True,up=tuple(t.cross(a)),t=.85)
    PTS['v_cordage']={'quai':[0,0,0],'navire':[0,4,-20]};return []
def coquille(k,L,W,H,prof,brise=lambda u,v:False,nu=None,nv=None,c=BOI,t=1.,tol=1.):
    """coque de navire ouverte le long de Y"""
    pl=lambda y:pw(1-abs(y)**2.6,.7)
    S=lambda u,v:(lambda y,a:Vec((math.cos(a)*W*pl(y),y*L,prof+math.sin(a)*H*(.55+.45*pl(y))+(H*.75)*abs(y)**3)))(lerp(-1,1,v),lerp(pi,TAU,u));k.nappe(S,nu or k.n(8,5,4),nv or k.n(14,7,4),c,dbl=True,skip=brise,ref=lambda p:(0,p.y*.8,prof),t=t);return S
@mod('v_epave',seed=50,dist=4.)
def epave(k):
    r=random.Random(4);tro={(r.randrange(8),r.randrange(2,12)) for _ in range(20)}
    if k.q<0:
        k.M=Matrix.Translation((0,0,.6))@Matrix.Rotation(.42,4,'Y');coquille(k,11.5,3.1,2.9,2.0);k.nappe(lambda u,v:Vec((lerp(-1,1,u)*3.1*pw(1-abs(2*v-1)**2.6,.7),lerp(-11.5,11.5,v),1.3)),1,4,BOI,ref=(0,0,-9));k.M=Matrix();return []
    k.M=Matrix.Translation((0,0,.6))@Matrix.Rotation(.42,4,'Y')@Matrix.Rotation(.05,4,'X');S=coquille(k,11.5,3.1,2.9,2.0,(lambda i,j:(i,j) in tro) if k.q>0 else (lambda i,j:False),t=1.15)
    for i,v in enumerate(np.linspace(.12,.88,k.n(11,4))):h=r.uniform(.0,.9);k.tube([S(u,v)*1.0+Vec((0,0,h*max(0,abs(2*u-1)-.8)*6)) for u in np.linspace(0,1,k.n(9,5))],k.n(.13,.2),BOI,k.n(4,3),t=.85,up=(0,1,0))
    for sg in(-1,1):
        b=S(.5,.5+sg*.5);n=k.n(9,5);k.tube([S(.5,.5+sg*w) for w in(.40,.46)]+[Vec((0,b.y+sg*(.6+1.5*math.sin(a)*(1-a/9)),b.z+1.7-1.7*math.cos(a)*(1-a/8.5)+.4*a)) for a in np.linspace(0.3,4.7 if sg>0 else 2.2,n)],[.34]*2+[lerp(.32,.08,i/(n-1)) for i in range(n)],BOI,k.n(6,4),up=(1,0,0),t=.95)
    if k.q>0:
        for u in(0,1):k.tube([S(u,v)+Vec((0,0,.03)) for v in np.linspace(.03,.97,13)],.14,OR,4,t=.8)
        k.tube([(0,1,.2),(.3,.8,4.0),(.9,.4,6.2)],[.27,.24,.16],BOI,7);k.tube([(1.2,.4,6.0),(3.5,2.4,3.6),(4.9,3.8,1.2)],[.13,.15,.12],BOI,5)
        k.nappe(lambda a,v:Vec((lerp(1.1,4.9,a)+.3*v,lerp(.4,3.8,a)-v*2.2,lerp(6.0,1.3,a)-v*(2.4-1.2*a)-.5*math.sin(a*pi)+.25*math.sin(a*11)*v)),7,3,MAR,dbl=True,ref=(0,9,0),t=.5)
    k.M=Matrix()
    if k.q>0:
        for i in range(9):a=r.uniform(0,TAU);q=r.uniform(4,7);x,y=math.cos(a)*q,math.sin(a)*q*1.7;b=r.uniform(0,pi);k.tube([(x-math.cos(b)*1.1,y-math.sin(b)*1.1,.02),(x,y,.12),(x+math.cos(b)*1.1,y+math.sin(b)*1.1,r.uniform(.05,.6))],.12,BOI,4,t=1.1)
    return [(0,0,2.0)]
def pin(k,H,R,et,seed):
    r=random.Random(seed);k.tube([(0,0,-1.5),(.1,0,H*.35),(0,.06,H*.97)],[R*.085+.08,R*.06+.05,.03],BOI,k.n(6,3,4),t=1.1)
    if k.q<0:return
    # étages de branches : corolles tombantes à bord découpé, chaque lobe est une branche chargée
    for j in range(et):
        w=j/(et-1);z=lerp(H*.17,H*.90,w**.92);rr=R*(1-w)**.82*r.uniform(.92,1.06)+.28;m=max(4,int(round(lerp(10,4,w)))) if k.q>0 else 5;ph=r.uniform(0,TAU);ht=rr*.40+.45;ob=(r.uniform(-.05,.05)*rr,r.uniform(-.05,.05)*rr)
        L=[r.uniform(.66,1.18) for _ in range(m)];D=[r.uniform(-.12,.16) for _ in range(m)]
        for i in range(m):
            a=ph+TAU*i/m;d=Vec((math.cos(a),math.sin(a),0));s=Vec((-math.sin(a),math.cos(a),0));l=rr*L[i];c=Vec((ob[0]*w,ob[1]*w,z+r.uniform(-.22,.22)*(k.q>0)*(1-w)));a+=r.uniform(-.14,.14)*(k.q>0);d=Vec((math.cos(a),math.sin(a),0));s=Vec((-math.sin(a),math.cos(a),0));la=TAU*rr/m*(.50 if k.q>0 else .62)
            tip=c+d*l+Vec((0,0,-ht*(.55+D[i])));mid=c+d*l*.55+Vec((0,0,-ht*.02));top=c+Vec((0,0,ht*.38));bL=c+d*l*r.uniform(.52,.68)+s*la*.78+Vec((0,0,-ht*.62));bR=c+d*l*r.uniform(.52,.68)-s*la*.78+Vec((0,0,-ht*.62));vq=r.uniform(.72,1.);cr=(vq*.52,vq*.86,vq*.60);cs=(.22,.34,.25);rd=r.random();re_=r.random()
            I=[k.v(q) for q in(top,mid,tip,bL,bR)];uv=lambda q:((q-c).dot(s)*1.1+.5+i*.37,(q-c).dot(d)*.28)
            P=[top,mid,tip,bL,bR]
            for f in((0,4,1),(4,2,1),(0,1,3),(1,2,3)):
                nr=(P[f[1]]-P[f[0]]).cross(P[f[2]]-P[f[0]]);f=f if nr.z>0 else f[::-1];k.f([I[q] for q in f],[uv(P[q]) for q in f],BAS,rd,cr)
            if k.q>0:
                J=[k.v(q-Vec((0,0,.004))) for q in(top,tip,bL,bR)];Q=[c,tip,bL,bR]
                for f in((0,1,3),(0,2,1)):k.f([J[q] for q in f],[uv(Q[q]) for q in f],BAS,re_,cs)
@mod('v_pin_1',seed=51,force=.4)
def pin1(k):pin(k,12.,2.7,12 if k.q>0 else 8,5);return []
@mod('v_pin_2',seed=52,force=.4)
def pin2(k):pin(k,18.,3.5,15 if k.q>0 else 9,8);return []
@mod('v_roc_1',seed=53,ang=34)
def roc1(k):
    k.caillou((0,0,1.0),(1.9,1.6,3.2),BAS,k.n(3,1,1),6,cut=12)
    if k.q>=0:k.caillou((1.5,.5,.2),(.9,.8,1.2),BAS,k.n(2,1),7);k.caillou((-1.2,.9,.0),(.8,.7,.8),BAS,1,8)
    return [(0,0,3.6)]
@mod('v_roc_2',seed=54,ang=34)
def roc2(k):
    k.caillou((0,0,2.5),(4.0,3.2,7.0),BAS,k.n(3,2,1),16,cut=14);k.caillou((3.0,1.0,1.0),(2.4,2.0,3.6),BAS,k.n(2,1,1),17);k.caillou((-2.6,-1.2,.6),(2.2,2.2,2.8),BAS,k.n(2,1,1),19)
    if k.q>0:k.caillou((-1.2,2.7,.1),(1.2,1.0,1.1),BAS,1,20);k.caillou((1.4,-2.6,.2),(1.4,1.2,1.5),BAS,1,21)
    return [(0,0,8.4)]
@mod('v_glacon',seed=55)
def glacon(k):
    # pend sous l'origine : à accrocher à un bord de toit
    r=random.Random(5);n=k.n(11,5,3)
    for i in range(n):
        x=(i-(n-1)/2)*(2.6/n);h=r.uniform(.5,2.0)*(1-.5*abs(x)/1.6);R=.09+.07*h;y=r.uniform(-.08,.08);k.tour([(.001,.15),(R*1.5,.12),(R,-.12),(R*.62,-h*.5),(.008,-h)] if k.q>0 else [(.001,.15),(R*1.5,.12),(.008,-h)],k.n(6,3,4),GLA,o=(x,y),ref=lambda p:(x,y,0),t=1.)
    return []
@mod('v_lanterne',seed=56,dist=.5)
def lanterne(k):
    if k.q<0:k.tour([(.001,-.32),(.32,0),(.001,.34)],6,FEN,ref=(0,0,0));return []
    pr=[(.001,-.25),(.16,-.22),(.285,-.08),(.29,.07),(.18,.22)] if k.q>0 else [(.001,-.25),(.29,0),(.17,.22)];k.tour(pr,k.n(12,6),FEN,ref=(0,0,0),lu=2)
    k.tour([(.21,.20),(.20,.25),(.07,.31),(.001,.33)] if k.q>0 else [(.2,.2),(.001,.33)],k.n(12,6),OR,ref=(0,0,.0));
    if k.q>0:
        k.tour([(.001,-.33),(.06,-.30),(.13,-.235),(.13,-.21)],9,OR,ref=(0,0,0))
        for i in range(6):a=TAU*i/6;k.tube([(math.cos(a)*(q+.008),math.sin(a)*(q+.008),z) for q,z in((.12,-.235),(.285,-.08),(.29,.07),(.18,.225))],.012,OR,3,cap=False)
        anneau(k,(0,0,.41),.075,.014,n=9,m=4)
    return []
@mod('v_barque',seed=57)
def barque(k):
    if k.q<0:coquille(k,2.7,.85,.75,.62);k.nappe(lambda u,v:Vec((lerp(-1,1,u)*.85*pw(1-abs(2*v-1)**2.6,.7),lerp(-2.7,2.7,v),.62)),1,4,BOI,ref=(0,0,-9));return []
    S=coquille(k,2.7,.85,.75,.62,nv=k.n(10,5),nu=k.n(7,4),t=1.2)
    for u in(0,1):k.tube([S(u,v)+Vec((0,0,.02)) for v in np.linspace(.02,.98,k.n(10,5))],.06,BOI,k.n(4,3))
    for sg in(-1,1):b=S(.5,.5+sg*.5);k.tube([S(.5,.5+sg*.46)]+[Vec((0,b.y+sg*.35*math.sin(a),b.z+.45-.45*math.cos(a))) for a in np.linspace(0,4.0,k.n(7,4))],[.09]+[lerp(.085,.025,i/(k.n(7,4)-1)) for i in range(k.n(7,4))],OR,k.n(5,3),up=(1,0,0))
    if k.q>0:
        for y in(-1.0,.6):k.nappe(lambda u,v:Vec((lerp(-.78,.78,u),y+lerp(-.14,.14,v),.48)),2,1,BOI,dbl=True,ref=(0,0,-1))
        k.tube([(.5,-1.6,.55),(.2,.6,.75),(-.05,2.2,.95)],[.04,.03,.03],BOI,4)
    return []
