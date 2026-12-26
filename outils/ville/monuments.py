from kit import *
from maisons import fuseau,bague,fens,lucarne
REG={};PTS={}
def mod(nom,**kw):
    def d(f):REG[nom]=(f,kw);return f
    return d
def marches(k,rs,h,c=PAV,o=(0,0),n=None,ell=(1,1),a0=0,a1=TAU,z0=-1.5):
    """marches rondes : rayons décroissants"""
    n=n or k.n(36,16,12);pr=[(rs[0],z0)];z=0;i0=len(k.F)
    if k.q<1:pr+=[(rs[0],h),(rs[-1],h*len(rs))]      # loin et collision : pente lisse
    else:
        for i,r in enumerate(rs):pr+=[(r,z+h)] if i==0 else [(r,z),(r,z+h)];z+=h
    z=h*len(rs);pr+=[(0.001,z)];k.tour(pr,n,c,o=o,ell=ell,a0=a0,a1=a1,ref=lambda p:(o[0]+(p.x-o[0])*.8,o[1]+(p.y-o[1])*.8,-9));k.plat(i0);return z
def eclats(k,p,R,ep,lar,n=11,a0=.6,trou=1.1,c=MAR,az=0.,seed=5,jeu=.8):
    """grand anneau brisé fait d'éclats séparés, comme celui du héros"""
    r=random.Random(seed);p=Vec(p);ux=Vec((math.cos(az),math.sin(az),0));nn=Vec((-math.sin(az),math.cos(az),0))
    if k.q<0:n=max(4,n//2);jeu=1.
    for i in range(n):
        A0=pi/2+a0+trou/2+(TAU-trou)*i/n;A1=A0+(TAU-trou)/n*jeu*r.uniform(.9,1.08);m=k.n(3,1,1);d=r.uniform(-.03,.03)*R*(k.q>=0);R_=R+d
        def g(u,v):
            a=lerp(A0,A1,v);w=lar*(1-.25*abs(2*v-1)**2);dd=ux*math.cos(a)+Vec((0,0,math.sin(a)));q=u*TAU+pi/4;sx=(1 if math.cos(q)>0 else -1);sy=(1 if math.sin(q)>0 else -1);e=[(-1,-.6),(0,-1.),(1,-.6),(1,.6),(0,1.),(-1,.6)][int(round(u*6))%6] if k.q>0 else [(-1,-1),(1,-1),(1,1),(-1,1)][int(round(u*4))%4];return p+dd*(R_+e[0]*w)+nn*e[1]*ep
        k.nappe(g,6 if k.q>0 else 4,m,c,tour=True,t=r.uniform(.88,1.05));e=6 if k.q>0 else 4
        for v in(0,1):
            ce=sum((g(j/e,v) for j in range(e)),Vec())/e;k.nappe(lambda u,w:g(u,v)*(1-w)+ce*w,e,1,c,ref=g(0,.5)*.5+g(.5,.5)*.5)
@mod('v_foyer',seed=21)
def foyer(k):
    z=marches(k,(8.6,7.7,6.8),.28)
    p=[(3.1,z-.05),(2.9,z+.35),(1.75,z+.95),(1.55,z+1.35),(2.4,z+1.75),(3.75,z+2.35),(4.5,z+3.15),(4.62,z+3.35),(4.45,z+3.52),(4.1,z+3.4),(3.3,z+2.75),(1.8,z+2.35),(.01,z+2.2)] if k.q>=0 else [(3.1,z-.05),(1.6,z+1.1),(4.6,z+3.2),(4.3,z+3.45),(2.4,z+2.4),(.01,z+2.2)]
    n=k.n(32,16,10);N=len(p);cut=6 if k.q>=0 else 3
    ref=lambda q:(q.x*.6,q.y*.6,q.z)
    k.tour(p[:cut],n,BAS,ref=(0,0,z+1.5) if False else lambda q:(0,0,q.z));k.tour(p[cut-1:(9 if k.q>=0 else 4)],n,MAR if k.q>=0 else BAS,ref=lambda q:(q.x*.93,q.y*.93,z+2.9));k.tour(p[(8 if k.q>=0 else 3):],n,BAS,ref=lambda q:(q.x*1.2,q.y*1.2,q.z-2),t=.7)
    if k.q>0:
        for i in range(8):
            a=TAU*i/8+pi/8;L=[(1.9,z+.5),(1.95,z+1.2),(2.9,z+1.75),(4.15,z+2.4),(4.85,z+3.2),(4.95,z+4.0),(4.6,z+4.35)];k.tube([(math.cos(a)*r,math.sin(a)*r,h) for r,h in L],[.22,.2,.2,.2,.18,.13,.03],OR,5,up=(-math.sin(a),math.cos(a),0))
    eclats(k,(0,-4.9,8.3),5.3,.42,.62,n=11,c=MAR);
    if k.q>=0:anneau(k,(0,-4.9,8.3),4.35,.12,n=k.n(26,10),m=k.n(5,3));anneau(k,(0,-4.9,8.3),6.05,.09,n=k.n(26,10),m=k.n(5,3),a0=2.4)
    for d in(-1,1):k.tube([(d*3.4,-5.0,-.6),(d*4.6,-5.0,2.0),(d*5.5,-4.95,4.6),(d*5.9,-4.9,6.6)],[.95,.7,.5,.22],BAS,k.n(8,5,4),up=(0,1,0))
    PTS['v_foyer']={'braise':[0,round(z+2.3,2),0],'anneau':[0,8.3,4.9]};return []
@mod('v_socle',seed=22)
def socle(k):
    z=marches(k,(8.0,7.1,6.2),.30,MAR);k.tour([(5.4,z-.02),(5.35,z+.06),(4.6,z+.07)],k.n(32,12),OR,ref=(0,0,-9)) if k.q>0 else None
    # le trône : rocher fendu, creusé à la forme d'un corps assis
    s=k.n(2,1,1);k.caillou((0,-1.9,z+1.9),(2.7,1.5,3.5),BAS,s,4,t=1.05);k.caillou((-1.9,-.3,z+.9),(1.1,1.9,1.9),BAS,s,9);k.caillou((1.95,-.35,z+.8),(1.1,1.8,1.75),BAS,s,17);k.caillou((0,-.1,z+.35),(1.9,1.7,1.25),BAS,s,23,cut=5,bruit=.05)
    if k.q>0:
        for i in range(9):a=i*TAU/9+.3;r=3.4+.7*(i%3);k.caillou((math.cos(a)*r,math.sin(a)*r,z+.1),(.5,.42,.35),BAS,1,30+i)
    A=[]
    for i,a in enumerate((.72,pi-.72,pi+.72,-.72)):
        ux,uy=math.cos(a),math.sin(a);P=lambda r,h:Vec((ux*r,uy*r,h));k.tube([P(6.9,-.5),P(6.7,1.6),P(6.1,3.6),P(5.2,5.0),P(4.6,5.35)],[.62,.52,.42,.34,.16],MAR,k.n(8,5,4),up=(-uy,ux,0));top=P(5.15,4.55);A.append([round(top.x,2),round(top.z,2),round(-top.y,2)])
        if k.q>0:
            for r,h,e in((6.72,1.5,.58),(6.15,3.5,.47)):k.tube([P(r,h)+Vec((-uy*math.cos(t),ux*math.cos(t),0))*e+Vec((ux*.8,uy*.8,.35)).normalized()*math.sin(t)*e for t in np.linspace(0,TAU,10,endpoint=False)],.1,OR,4,closed=True)
            k.tube([top+Vec((-uy*math.cos(t)*.42,ux*math.cos(t)*.42,math.sin(t)*.42-.35)) for t in np.linspace(0,TAU,10,endpoint=False)],.09,OR,5,closed=True,up=(ux,uy,0))
    PTS['v_socle']={'assise':[0,round(z+1.45,2),-.3],'chaines':A,'sol':round(z,2)};return []
@mod('v_beffroi',seed=23)
def beffroi(k):
    ZP=42.;TO=4.4;seg=k.n(18,10,12);N=int(TO*seg);ra=lambda z:3.9-1.3*ss(0,ZP,z)+1.2*(1-ss(-2,5,z));aF=pi/2;a=lambda w:aF-(1-w)*TO*TAU;Z=lambda w:lerp(-.2,ZP,w);n=k.n(20,10,8)
    k.tour([(ra(z),z) for z in np.linspace(-1.5,3,k.n(3,2,2))],n,BAS);k.tour([(ra(z),z) for z in np.linspace(2.9,ZP,k.n(8,4,3))],n,MAR,t=.92)
    re=lambda w:ra(Z(w))+3.05
    H=lambda r,w,dz:Vec((math.cos(a(w))*r,math.sin(a(w))*r,Z(w)+dz))
    ct=lambda p:(p.x*.0,p.y*.0,0)
    k.nappe(lambda u,v:H(lerp(ra(Z(u))-.2,re(u),v),u,0),N,1,PAV,ref=lambda p:p-Vec((0,0,5)),lu=170)
    k.nappe(lambda u,v:H((re(u),re(u)+.12,ra(Z(u))-.1)[int(round(v*2))],u,(0,-.45,-1.7)[int(round(v*2))]),N,2,MAR,ref=lambda p:Vec((p.x*.4,p.y*.4,p.z+.6)),t=.9,lu=190) if k.q>=0 else k.nappe(lambda u,v:H((re(u),ra(Z(u))-.1)[int(round(v))],u,(0,-1.2)[int(round(v))]),N,1,MAR,ref=lambda p:Vec((p.x*.4,p.y*.4,p.z+.6)))
    if k.q>0:
        M=int(TO*9);k.tube([H(re(i/(2*M))-.14,i/(2*M),1.05) for i in range(2*M+1)],.085,OR,3)
        for i in range(M+1):k.tube([H(re(i/M)-.14,i/M,-.05),H(re(i/M)-.05,i/M,.5),H(re(i/M)-.14,i/M,1.05)],.07,OR,3,cap=False)
    # plateforme : disque plein au centre, large d'un côté pour laisser monter la rampe
    R1=6.1;w0=aF-.12;w1=aF+3.75;lar=lambda t:R1+.5*math.sin(t*pi)
    i0=len(k.F)
    def G(u,v):t=lerp(w0,w1,u);r=(0.01,lar(u),lar(u)+.1,3.2,2.2)[int(round(v*4))] if k.q>=0 else (0.01,lar(u),2.4)[int(round(v*2))];return Vec((math.cos(t)*r,math.sin(t)*r,ZP+((0,0,-.45,-1.9,-2.3)[int(round(v*4))] if k.q>=0 else (0,0,-2.)[int(round(v*2))])))
    k.nappe(G,k.n(18,10,8),4 if k.q>=0 else 2,PAV,ref=lambda p:(p.x*.7,p.y*.7,ZP-1.))
    k.nappe(lambda u,v:Vec((math.cos(lerp(w1,w0+TAU,u))*(.01,3.3,2.5)[int(round(v*2))],math.sin(lerp(w1,w0+TAU,u))*(.01,3.3,2.5)[int(round(v*2))],ZP+(0,0,-1.6)[int(round(v*2))])),k.n(8,4,4),2,PAV,ref=lambda p:(p.x*.5,p.y*.5,ZP-.8));k.plat(i0)
    if k.q>0:
        m=20;A=[lerp(w0+.35,w1-.05,i/m) for i in range(m+1)];k.tube([(math.cos(t)*5.95,math.sin(t)*5.95,ZP+1.05) for t in A],.09,OR,4)
        for t in A[::2]:k.tube([(math.cos(t)*5.95,math.sin(t)*5.95,ZP-.1),(math.cos(t)*6.05,math.sin(t)*6.05,ZP+.5),(math.cos(t)*5.95,math.sin(t)*5.95,ZP+1.05)],.07,OR,3,cap=False)
    for i in range(4):
        t=pi/4+i*pi/2;k.tube([(math.cos(t)*r,math.sin(t)*r,ZP+h) for r,h in((3.0,-.2),(3.25,2.6),(2.95,5.2),(1.9,7.4))],[.34,.28,.26,.24],MAR,k.n(7,4,3),up=(-math.sin(t),math.cos(t),0))
    fleche(k,(0,0),3.5,ZP+6.0,8.6,evase=1.35,n=k.n(16,8,6))
    k.tour([(3.42,ZP+6.1),(1.5,ZP+7.6),(.001,ZP+8.0)],k.n(16,8,6),BOI,t=.7,ref=(0,0,ZP+30)) if k.q>=0 else None
    b=[(.2,6.1),(.75,5.9),(1.0,5.2),(1.15,4.2),(1.5,3.3),(1.95,2.75),(1.85,2.7),(1.3,3.3),(.8,5.5)];k.tour([(r,ZP+z) for r,z in (b if k.q>0 else b[1:6:2]+[(1.95,2.75)])],k.n(18,8,6),OR,ref=lambda p:(0,0,p.z-.6 if p.z>ZP+3 else ZP+3))
    if k.q>0:
        k.tube([(0,0,ZP+4.6),(0,0,ZP+2.9),(0,0,ZP+2.4)],[.07,.1,.26],BAS,6)
        for z in(8,16,24,32,40):bague(k,(0,0),ra,z-3.5 if False else z,OR,n=20)
        fens(k,(0,0),ra,[(a(w)+pi,Z(w)+.0) for w in np.linspace(.12,.95,13)],r=.5)
    k.porte((math.cos(a(.0)+.9)*5.15,math.sin(a(0)+.9)*5.15,-.1),(math.cos(a(0)+.9),math.sin(a(0)+.9),0),.9,3.0,OR) if False else None
    w=.0;PTS['v_beffroi']={'bas':[round(math.cos(a(0))*6.8,2),0,round(-math.sin(a(0))*6.8,2)],'haut':[round(math.cos(aF+1.9)*4.6,2),ZP,round(-math.sin(aF+1.9)*4.6,2)],'cloche':[0,ZP+4,0],'tours':TO,'rampe':[[round(math.cos(a(q/22))*(ra(Z(q/22))+1.6),2),round(Z(q/22),2),round(-math.sin(a(q/22))*(ra(Z(q/22))+1.6),2)] for q in range(23)]}
    return [(math.cos(aF+1.9)*4.6,math.sin(aF+1.9)*4.6,ZP)]
@mod('v_palais',seed=24,dist=8.)
def palais(k):
    P=plan(3,.5);y0=-3.;k.M=Matrix.Translation((0,y0,0))
    murs(k,13.6,20.6,-1.5,4,BAS,P,.05,0,nv=1,nu=k.n(32,16,14));pt=murs(k,13,20,3.9,20,MAR,P,.05,.02,nu=k.n(32,16,14),t=.95,nv=k.n(3,2,1),monte=5.2)
    S=toit(k,15.5,24.5,18.6,41,plan(2.8,.62),9.0,lattes=6,volute=4.2,nv=k.n(20,8,6),nu=k.n(14,6,4),rq=.42)
    vs=(-.78,-.52,-.26,0,.26,.52);nervures(k,pt,13,[v+.13 for v in vs]+[-.9],0,19,MAR,.55,1.6)
    for v in vs:
        for d in(-1,1):p,n=pt(v,d,7.0);k.lancette(p,n,1.25,8.5,OR,FEN,.4)
    fr=20.55
    if k.q>=0:
        k.lancette((0,fr+.75,4.2),(0,1,0),3.4,14.0,OR,FEN,.7,fond=2.);k.lancette((0,fr+1.5,1.2),(0,1,0),2.3,7.2,OR,BOI,.6,fond=2.6)
        for x in(-6.4,6.4):p,n=pt(.86,1 if x>0 else -1,6.0);k.lancette(p,n,1.2,9,OR,FEN,.4)
        for v in(-.35,.25):lucarne(k,S,.62,v,1.5,5.0);lucarne(k,S,-.62,v,1.5,5.0)
    k.M=Matrix()
    # quatre fuseaux
    for i,(x,y,H,R,f) in enumerate(((-21,9,33,4.0,20),(21,9,33,4.0,20),(-17,-17,25,3.6,15),(17,-17,25,3.6,15))):
        o=(x,y);ra=fuseau(k,o,H,R,MAR,ventre=.2,cou=.7,n=k.n(14,7,6),cotes=3);fleche(k,o,ra(H),H-.4,f,evase=1.6,n=k.n(12,6,5),l=5)
        for z in(3,H*.5,H-.4):bague(k,o,ra,z,OR,n=16,e=.25)
        a=math.atan2(y,x);balcon(k,o,ra(H*.72)-.1,ra(H*.72)+2.2,H*.72,a-1.3,a+1.3,BAS,OR,n=k.n(8,4,3));fens(k,o,ra,[(a+d,z) for z in(H*.25,H*.74) for d in(-.6,.6)],lanc=(.7,3.4))
    # bras courbes qui relient les tours à la nef
    for d in(-1,1):
        for (x,y,h) in((21,9,13),(17,-17,11)):
            L=[(d*lerp(x-2,10,w),lerp(y,y-1,w),0) for w in(0,1)]
            def g(u,v):w=u;q=int(round(v*3));z=h+3.2*math.sin(w*pi)*0+3.5*(2*w-1)**2;return Vec((d*lerp(x-1.5,10.5,w),lerp(y,y+(1 if y<0 else -2),w)+(-1.7,-1.5,1.5,1.7)[q],(z-2.2-2.5*(2*w-1)**4,z,z,z-2.2-2.5*(2*w-1)**4)[q]))
            k.nappe(g,k.n(8,4,2),3,MAR,ref=lambda p:(p.x,y,p.z-1.),t=.95);k.nappe(lambda u,v:g(u,0)*(1-v)+g(u,1)*v,k.n(8,4,2),1,MAR,ref=lambda p:p+Vec((0,0,5)),t=.8)
    eclats(k,(0,-8,47),12.5,.8,1.25,n=11,c=OR,seed=9);
    if k.q>0:anneau(k,(0,-8,47),10.4,.22,n=30,m=5,a0=2.6)
    # parvis
    z=marches(k,(17,15.6,14.2,12.8),.32,PAV,o=(0,13),ell=(1,.72),n=k.n(36,16,12),a0=0,a1=pi)
    k.nappe(lambda u,v:Vec((lerp(-17,17,u),13.0,lerp(-1.5,z,v))),2,1,PAV,ref=(0,30,0))
    for d in(-1,1):k.tube([(d*10.5,20.6,-.5),(d*11,21,3),(d*10.6,21.6,6.2),(d*9.6,22.0,8.2),(d*9.4,21.8,8.8)],[1.0,.7,.5,.32,.08],MAR,k.n(8,4,4),up=(0,1,0))
    if k.q>0:
        for d in(-1,1):anneau(k,(d*10.8,21.4,8.9),.9,.13,n=12,m=5)
    PTS['v_palais']={'porte':[0,round(z,2),-18.2],'parvis':[0,round(z,2),-20]};return [(0,-3,41.6),(0,-14,43.5)]
@mod('v_grandecloche',seed=25,dist=5.)
def gcloche(k):
    marches(k,(12.5,11.4,10.3),.35,PAV,ell=(1,.8))
    b=[(.4,21.6),(1.6,21.2),(2.9,20.2),(3.5,18.4),(3.8,15.6),(4.3,12.2),(5.2,9.0),(6.6,6.4),(7.3,5.4),(7.45,4.8),(7.1,4.6),(6.4,5.4),(5.2,8.2),(4.0,12),(3.1,18.6),(.01,20)] if k.q>=0 else [(.01,21.4),(3.3,19.5),(4.2,12.5),(7.3,4.8),(6.5,4.9),(.01,19)]
    if k.q==0:b=b[1:10:2]+[(7.4,4.8),(5.5,7),(.01,19)]
    k.tour(b,k.n(32,14,9),OR,ref=lambda p:(0,0,p.z-3) if p.z>19.99 else (0,0,p.z),flip=None)
    if k.q>0:
        for z,r in((19.0,3.45),(13.6,4.1),(12.9,4.22),(7.6,5.95),(6.9,6.4)):k.tour([(r-.12,z-.22),(r+.18,z-.12),(r+.18,z+.12),(r-.12,z+.22)],32,OR)
        for i in range(8):a=i*TAU/8;k.M=Matrix.Rotation(a,4,'Z')@Matrix.Translation((0,4.98,10.2))@Matrix.Rotation(.28,4,'X');anneau(k,(0,0,0),1.0,.13,n=12,m=4,a0=.6+i);k.M=Matrix()
        k.tube([(0,0,19),(0,0,9),(0,0,6),(0,0,4.6)],[.22,.3,.5,.95],BAS,9);k.tube([(1.1*math.cos(t),0,22.0+1.1*math.sin(t)) for t in np.linspace(0,TAU,14,endpoint=False)],.28,OR,6,closed=True,up=(0,1,0))
    n=k.n(9,5,4)
    for d in(-1,1):
        L=[(d*11.2,0,-1.2),(d*11.9,0,4),(d*11.7,0,10),(d*10.4,0,16),(d*7.8,0,20.6),(d*4.4,0,23.2),(d*1.3,0,24.6),(d*-1.4,0,26.4),(d*-2.6,0,28.6)] if k.q>=0 else [(d*11.2,0,-1.2),(d*11.8,0,9),(d*8.3,0,20),(d*1.0,0,25)]
        if k.q==0:L=L[::2]
        m=k.n(2,1,1);T=liss(L,m);N=len(T)-1
        k.tube(T,[lerp(1.5,.75,i/N)*min(1,.08+(N-i)/m*.5) for i in range(N+1)] if k.q>=0 else [1.5,1.2,1.0,.8],MAR if k.q>=0 else BAS,k.n(10,5,4),up=(0,1,0))
        if k.q>0:
            for s_ in(-1,1):k.tube([(d*11.4,s_*5.2,-1),(d*11.7,s_*3.4,3.4),(d*11.8,s_*.9,8.6)],[.65,.5,.28],BAS,7,up=(1,0,0))
            for i in(1,3,5):p=Vec(L[i]);q=(Vec(L[i+1])-Vec(L[i-1])).normalized();u_=Vec((0,1,0));w=q.cross(u_);r=lerp(1.5,.8,i/8)+.07;k.tube([p+(u_*math.cos(t)+w*math.sin(t))*r for t in np.linspace(0,TAU,12,endpoint=False)],.2,OR,4,closed=True,up=tuple(q))
    k.tube([(0,0,24.9),(0,0,22.8)],[.5,.35],OR,k.n(8,4,3)) if k.q>=0 else None
    PTS['v_grandecloche']={'battant':[0,4.8,0],'sommet':[0,25,0]};return [(9.0,0,20.3)]
def courbe(k,R=120.):k.D=lambda p:Vec(((R+p.y)*math.sin(p.x/R),(R+p.y)*math.cos(p.x/R)-R,p.z))
@mod('v_rempart',seed=26,dist=4.)
def rempart(k):
    courbe(k);n=k.n(24,6,3);on=lambda x:1.15*abs(math.cos(x/8*pi*2))**3 if k.q>=0 else .3
    pr=[(2.9,-1.5),(2.5,1.2),(2.05,5),(1.95,8.8),(2.35,9.6),(2.35,10.2),(1.75,10.2),(1.75,9.0),(-1.75,9.0),(-1.95,9.0),(-2.1,4.5),(-2.5,-1.5)] if k.q>=0 else [(2.9,-1.5),(2.0,8.8),(2.3,10.6),(1.7,10.6),(1.7,9.0),(-1.9,9.0),(-2.5,-1.5)]
    if k.q==0:pr=[pr[i] for i in(0,1,3,4,5,6,7,9,11)]
    def sec(i0,i1,c,t=1.,**kw):
        A=pr[i0:i1+1];m=len(A)-1
        k.nappe(lambda u,v:(lerp(-12,12,u),A[int(round(v*m))][0],A[int(round(v*m))][1]+(on(lerp(-12,12,u)) if A[int(round(v*m))][1]>10.1 else 0)),n,m,c,lu=24,t=t,uv0=(0,0),ref=lambda p:Vec((p.x,0.,0)) if False else Vec((p.x,-120+0 if False else 0,4)),**kw)
    if k.q>0:sec(0,1,BAS);sec(1,3,MAR,.93);sec(3,7,BAS,1.1);sec(7,8,PAV);sec(8,11,BAS)
    elif k.q==0:sec(0,1,BAS);sec(1,2,MAR,.93);sec(2,6,BAS,1.1);sec(6,7,PAV);sec(7,8,BAS)
    else:sec(0,len(pr)-1,BAS)
    if k.q>0:
        for x in(-8,0,8):
            k.tube([(x,3.6,-1.2),(x,3.0,2),(x,2.45,5.5),(x,2.75,9.0),(x,2.95,10.9),(x,2.6,12.2),(x,2.0,12.6)],[.75,.6,.5,.48,.42,.28,.06],BAS,7,up=(1,0,0))
        for x in(-4,4):k.D=None;courbe(k);q=(x,2.30,4.2);k.fen(q,(0,1,.09),.85,OR)
        for x in(-4,4):anneau(k,(x,2.02,7.6),.55,.09,n=12,m=4)
    for x in(-12,12):
        k.bout([(x,a,b+(on(x) if b>10.1 else 0)) for a,b in pr],(x,0,0),BAS)
    k.D=None;return [(0,0,9.0)]
@mod('v_porte',seed=27,dist=5.)
def porte(k):
    for d in(-1,1):
        o=(d*9.6,0);ra=fuseau(k,o,20,3.3,MAR,ventre=.12,cou=.8,n=k.n(18,9,8));fleche(k,o,ra(20),19.6,9.0,evase=1.5,n=k.n(16,8,6))
        for z in(3,11,19.5):bague(k,o,ra,z,OR,n=18)
        fens(k,o,ra,[(pi/2+e,z) for z in(7,15) for e in(-.7,.7)],lanc=(.5,2.4));balcon(k,o,ra(13)-.1,ra(13)+1.5,13,.5,pi-.5,BAS,OR,n=k.n(8,4,3))
    # arc brisé entre les tours
    n=k.n(18,8,6);W=6.6;arc=lambda u:(lerp(-W,W,u),14.2*pw(1-pw(abs(2*u-1),1.7),.62));top=lambda x:17.2+6.2*pw(1-abs(x)/7,2.2)+1.6*(abs(x)/7)**2
    for y in(-1,1):k.nappe(lambda u,v:Vec((arc(u)[0]*1.02,y*lerp(1.9,1.6,v),lerp(arc(u)[1]-.9 if False else arc(u)[1],top(arc(u)[0]),v))),n,1,BAS,ref=(0,0,17),t=1.05)
    k.nappe(lambda u,v:Vec((arc(u)[0]*1.02,lerp(-1.9,1.9,v),arc(u)[1])),n,1,BAS,ref=lambda p:Vec((p.x*2.2,0,p.z*1.6+6)),t=.8);k.nappe(lambda u,v:Vec((arc(u)[0]*1.02,(-2.6,-1.5,0,1.5,2.6)[int(round(v*4))],top(arc(u)[0])+(-.75,.15,1.15,.15,-.75)[int(round(v*4))])) if k.q>=0 else Vec((arc(u)[0]*1.02,lerp(-1.8,1.8,v),top(arc(u)[0]))),n,4 if k.q>=0 else 1,ARD,ref=(0,0,0),uv0=(0,0));k.tube([(arc(u)[0]*1.02,0,top(arc(u)[0])+1.2) for u in np.linspace(0,1,k.n(17,7))],.2,OR,k.n(5,3),up=(0,1,0)) if k.q>=0 else None
    if k.q>=0:
        for y in(-1,1):k.tube([(arc(u)[0]*.99,y*1.95,arc(u)[1]) for u in np.linspace(0,1,k.n(23,9))],.34,OR,k.n(5,3),up=(0,1,0))
        eclats(k,(0,0,27.4),2.7,.35,.42,n=9,c=OR,seed=3)
    if k.q>0:
        for y in(-1,1):
            for x in(-3.0,3.0):k.fen((x,y*1.92,15.6),(0,y,.12),.7)
            k.fen((0,y*1.80,18.6),(0,y,.12),.95)
        for d in(-1,1): # vantaux ouverts
            k.nappe(lambda u,v:Vec((d*lerp(6.2,5.7,u),lerp(-1.6,-7.6,u),lerp(.1,(11.5-4.5*(1-u) if False else 5.5+6.5*u**.6),v))),k.n(6,2),4,BOI,ref=(d*9,0,5),dbl=True,t=1.15)
    PTS['v_porte']={'passage':[10,12]};return [(0,0,21.8)]
@mod('v_pont',seed=28,dist=4.)
def pont(k):
    n=k.n(22,10,8);H=lambda y:2.6*pw(1-(y/17)**2,1.);lar=lambda y:4.5+.9*(abs(y)/17)**4;ar=lambda y:-1.6+H(y)*1.0-(0 if abs(y)>13 else 0);bas=lambda y:min(H(y)-.7,-4.8+5.9*pw(1-(y/13.2)**2,.5)) if abs(y)<13.2 else -4.8
    Y=lambda u:17*lerp(-1,1,u)
    k.nappe(lambda u,v:Vec((lerp(-1,1,v)*lar(Y(u)),Y(u),H(Y(u)))),n,2 if k.q>=0 else 1,PAV,ref=(0,0,-9),lu=35)
    for d in(-1,1):k.nappe(lambda u,v:Vec((d*(lar(Y(u))+(0,.12,-.2)[int(round(v*2))]),Y(u),(H(Y(u)),H(Y(u))-.5,bas(Y(u)))[int(round(v*2))])),n,2,MAR if k.q>=0 else BAS,ref=(0,0,-2),t=.95)
    k.nappe(lambda u,v:Vec((lerp(-1,1,v)*(lar(Y(u))-.2),Y(u),bas(Y(u)))),n,1,BAS,ref=(0,0,9),t=.8)
    if k.q>=0:
        for d in(-1,1):
            k.tube([(d*(lar(y)-.25),y,H(y)+1.05) for y in np.linspace(-16.6,16.6,k.n(19,8))],.13,OR,k.n(4,3))
            if k.q>0:
                for y in np.linspace(-14.5,14.5,13):k.tube([(d*(lar(y)-.25),y,H(y)-.1),(d*(lar(y)-.02),y,H(y)+.5),(d*(lar(y)-.25),y,H(y)+1.05)],[.12,.07,.09],MAR,4,cap=False)
                for e in(-1,1):k.tube([(d*5.3,e*17,-1.2),(d*5.35,e*17.1,1.2),(d*5.3,e*17.0,2.8),(d*5.25,e*16.4,4.0),(d*5.2,e*15.5,4.3),(d*5.2,e*15.1,3.8),(d*5.2,e*15.5,3.4)],[.6,.46,.36,.27,.2,.13,.05],BOI,7,up=(1,0,0))
    return [(0,0,2.6)]
@mod('v_quai',seed=29,dist=4.)
def quai(k):
    n=k.n(16,6,4);la=lambda y:6.0*(1 if y<12 else pw(1-((y-12)/8.2)**2.2,.5));Y=lambda u:lerp(-20,20,u);z=lambda y:.06+.05*math.sin(y*.35)*(k.q>=0)
    k.nappe(lambda u,v:Vec((lerp(-1,1,v)*la(Y(u)),Y(u),z(Y(u)))),n,2 if k.q>=0 else 1,BOI,ref=(0,0,-9),lu=40,lv=12)
    k.nappe(lambda u,v:Vec((lerp(-1,1,v)*la(Y(u))*.96,Y(u),-.7)),n,1,BOI,ref=(0,0,9),t=.7)
    for d in(-1,1):k.nappe(lambda u,v:Vec((d*la(Y(u))*lerp(1,.96,v),Y(u),lerp(z(Y(u)),-.7,v))),n,1,MAR,ref=(0,0,-.3))
    k.nappe(lambda u,v:Vec((lerp(-6,6,u),-20,lerp(z(-20),-.7,v))),1,1,BOI,ref=(0,0,0))
    if k.q>=0:
        for y in((-16,-8,0,8,14.5) if k.q>0 else (-14,0,13)):
            k.tube([(x*la(y)*1.0,y,-.8-5.2*(abs(x)**1.8) if False else -1.0-1.6*(1-x*x)) for x in np.linspace(-1,1,k.n(7,3))],.3,MAR,k.n(6,3),up=(0,1,0))
            for d in(-1,1):k.tube([(d*la(y)*.95,y,-7),(d*la(y)*1.1,y,-3.5),(d*la(y)*1.06,y,-.2),(d*la(y)*1.0,y,1.3),(d*la(y)*.86,y,1.9)],[.4,.42,.38,.3,.08],MAR,k.n(7,4),up=(0,1,0))
    if k.q>0:
        for y in(-12,-4,4):
            for d in(-1,1):k.tube([(d*5.2,y,-.1),(d*5.2,y,.75),(d*5.2,y,.8),(d*5.2,y,.95)],[.26,.22,.36,.33],OR,8)
        for y in np.arange(-18,18,4.):k.tube([(-la(y),y,.06+z(y)),(la(y),y,.06+z(y))],.09,BOI,3,t=.8,up=(0,1,0))
    PTS['v_quai']={'bout':[0,0,-18],'bittes':[[d*5.2,.9,-y] for y in(-12,-4,4) for d in(-1,1)]};return []
@mod('v_escalier3',seed=30)
def escalier(k):
    N=20;creux=lambda x:.9*(1-(x/5)**2)     # marches bombées vers l'avant
    if k.q>0:
        for i in range(N):
            y=7-14*(i)/N-.9;z=6*(i+1)/N;Yf=lambda u,y=y:y+creux(lerp(-5,5,u));k.nappe(lambda u,v:Vec((lerp(-5,5,u),Yf(u),z-.3+.3*v)),6,1,PAV,ref=(0,-30,z),rnd=i/N);k.nappe(lambda u,v:Vec((lerp(-5,5,u),Yf(u)-lerp(0,.72 if i<N-1 else .7+creux(lerp(-5,5,u)),v),z)),6,1,PAV,ref=(0,0,-30),rnd=i/N)
    else:k.nappe(lambda u,v:Vec((lerp(-5,5,u),lerp(7,-7,v)+(creux(lerp(-5,5,u))-.9)*(v<.5),(0,6)[int(round(v))])),k.n(6,4,2),1,PAV,ref=(0,0,-30))
    zz=lambda y:6*(7-y)/14
    for d in(-1,1):
        m=k.n(10,5,3);k.nappe(lambda u,v:Vec((d*(4.95,4.95,5.85,6.05)[int(round(v*3))],lerp(7.3,-7,u),max(-1.5,(-1.5,1.0+zz(lerp(7.3,-7,u))+.25*math.sin(u*pi),1.0+zz(lerp(7.3,-7,u))+.25*math.sin(u*pi),-1.5)[int(round(v*3))]))),m,3,MAR,ref=(d*5.4,0,0),t=.95)
        for y in(7.3,-7):k.bout([(d*x,y,h) for x,h in((4.95,-1.5),(4.95,1+zz(y)),(5.85,1+zz(y)),(6.05,-1.5))],(0,y,0),MAR)
        if k.q>=0:
            k.tube([(d*5.4,y,1.08+zz(y)+.25*math.sin((7.3-y)/14.3*pi)) for y in np.linspace(7.2,-7,k.n(9,5))],.16,OR,k.n(5,3))
            k.tube([(d*5.4,7.4,-1),(d*5.4,7.7,1.2),(d*5.4,7.5,2.6),(d*5.4,6.7,3.3),(d*5.4,6.0,3.0),(d*5.4,6.0,2.5)],[.5,.42,.34,.24,.15,.05],MAR,k.n(8,4),up=(1,0,0))
    k.nappe(lambda u,v:Vec((lerp(-5,5,u),-7,lerp(-1.5,6,v))),1,1,MAR,ref=(0,0,0))
    if k.q<0:k.nappe(lambda u,v:Vec((lerp(-5,5,u),lerp(-7,7,v),-1.5)),1,1,BAS,ref=(0,0,9))
    PTS['v_escalier3']={'bas':[0,0,-7.5],'haut':[0,6,7.2]};return [(0,-6.5,6)]
@mod('v_tour_penchee',seed=31)
def coulee(k):
    H=25;ra=fuseau(k,(0,0),H,4.0,BAS,ventre=.16,cou=.78,t=1.06,n=k.n(20,10,9),base=3)
    for z in(3,9.5,16,24.6):bague(k,(0,0),ra,z,OR if z>9 else BOI)
    fleche(k,(0,0),ra(H),H-.3,6.2,evase=1.45,n=k.n(18,9,7))
    if k.q>=0:
        k.lancette((0,ra(1.8)*1.03,0),(0,1,0),1.5,4.6,OR,BOI,.35)
        fens(k,(0,0),ra,[(a,z) for z in(6.4,19.5) for a in(.3,1.1,2.0,2.9,4.2,5.3)],lanc=(.6,2.6));fens(k,(0,0),ra,[(a,13) for a in(0,.9,1.57,2.3,3.2,4.5)],r=.7)
    # goulotte de coulée et échafaudage courbe
    k.tube([(ra(12)*.9,0,13.4),(5.6,0,13.0),(7.6,0,11.6),(8.6,0,9.0)],[.9,.75,.6,.5],BAS,k.n(9,5,4),up=(0,1,0));balcon(k,(0,0),ra(11.2)-.1,ra(11.2)+1.9,11.2,.7,2.6,BOI,BOI);balcon(k,(0,0),ra(18)-.1,ra(18)+1.7,18,2.6,4.6,BOI,BOI)
    if k.q>0:
        for a in(.75,1.6,2.5):k.tube([(math.cos(a)*(ra(0)+2.4),math.sin(a)*(ra(0)+2.4),-1),(math.cos(a)*(ra(6)+2.3),math.sin(a)*(ra(6)+2.3),6),(math.cos(a)*(ra(11)+1.5),math.sin(a)*(ra(11)+1.5),10.8)],[.2,.17,.14],BOI,5)
    return [(0,ra(11.2)+1,11.25)]
