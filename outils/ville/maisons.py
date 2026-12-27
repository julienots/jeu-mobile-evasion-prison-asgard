from kit import *
REG={}
def mod(nom,**kw):
    def d(f):REG[nom]=(f,kw);return f
    return d
def lucarne(k,S,x_,v_,r=.62,prof=2.0,t=1.):
    """œil-de-toit : fenêtre ronde sous une paupière d'ardoise, posée sur la coque S en (x,v)"""
    if k.q<0:return
    p=S(x_,v_);d=(1 if x_>0 else -1,0);p=p+Vec((d[0]*.38,0,r*.55))
    d=Vec((d[0],d[1],0)).normalized();x=Vec((0,0,1)).cross(d);p=Vec(p);R=r+.34
    def g(u,v):
        a=lerp(-.35,pi+.35,u);e=1.0+.10*(1-v);return p+x*math.cos(a)*R*e+Vec((0,0,math.sin(a)*R*e*1.12))+d*lerp(.42-.30*abs(math.cos(a)),-prof,v)
    k.nappe(g,k.n(9,5),k.n(2,1),ARD,ref=lambda q:p+d*(q-p).dot(d),t=t,uv0=(0,0))
    if k.q>0:k.nappe(lambda u,v:g(u,0)*(1-v)+(p+x*math.cos(lerp(-.35,pi+.35,u))*(r+.1)+Vec((0,0,math.sin(lerp(-.35,pi+.35,u))*(r+.1)))+d*.02)*v,9,1,BOI,ref=lambda q:p+d*9 if False else p-d*5,t=.8)
    k.disque(p+d*.0,d,(0,0,1),r+.12,r+.12,BOI,8,t=.7);k.fen(p+d*.02,d,r,OR)
def ecus(k,pt,vs,z,r=.42):
    if k.q<1:return
    for i,v in enumerate(vs):
        for d in(-1,1):
            p,n=pt(v,d,z);k.M_=None;o=k.n(9,6);x=Vec((0,0,1)).cross(n);c=(OR,BOI)[i%2]
            k.nappe(lambda u,w:p+n*(.10+.16*(1-w*w))+(x*math.cos(u*TAU)+Vec((0,0,math.sin(u*TAU))))*r*w,o,2,c,ref=p-n*3,t=.95)
@mod('v_maison_1',seed=3)
def m1(k):
    P=plan(3.2,.5);pt=murs(k,4.5,6.6,-1.5,1.1,BAS,P,.05,0,nv=1);pt=murs(k,4.35,6.45,1.0,4.3,MAR,P,.03,.02,nv=k.n(2,1),t=.96,monte=1.05)
    if k.q>0:k.tour([(1.02,0)],2,BAS) if False else None
    S=toit(k,5.7,8.1,3.7,9.4,plan(3,.62),1.5,lattes=4);nervures(k,pt,4.4,(-.72,-.36,0,.36,.72),1.0,4.2)
    p,n=pt(.985,1,0);k.porte((0,6.75,0),(0,1,0),.78,2.6,MAR)
    for v in(-.54,.0 if False else -.18,.18,.54):
        for d in(-1,1):p,n=pt(v,d,2.55);k.fen(p,n,.58)
    k.fen((0,-6.62,2.7),(0,-1,0),.6)
    if k.q>0:k.fen((0,7.62,6.3),(0,1,.12),.52)
    lucarne(k,S,.70,.0);lucarne(k,S,-.70,.0);cheminee(k,(1.9,-3.2,6.4),4.6,.5,(.5,-.2))
    return [(0,0,9.55),(0,5,9.9)]
@mod('v_maison_2',seed=4)
def m2(k):
    # tour ronde ventrue et nef basse accolée
    o=(-2.6,1.6);pr=lambda z0,z1,n:[(3.55*(1+.05*math.sin(ss(-1.5,11,z)*pi)*1.6-.10*ss(3,11,z)),z) for z in np.linspace(z0,z1,n)]
    k.tour(pr(-1.5,1.4,2),k.n(20,12,9),MOE,o=o,t=1.);k.tour([(r*.985,z) for r,z in pr(1.3,10.2,k.n(5,3,2))],k.n(20,12,9),END,o=o,t=.93)
    if k.q>0:
        for z in(1.35,5.7,9.9):r=pr(z,z,1)[0][0];k.tour([(r-.05,z-.2),(r+.16,z-.12),(r+.16,z+.12),(r-.05,z+.2)],20,BOI if z<9 else OR,o=o)
    fleche(k,o,3.45,9.9,9.2,evase=1.42)
    for i,(a,z) in enumerate(((1.57,4.3),(2.6,3.6),(3.7,4.5),(.9,7.7),(1.95,8.0),(3.1,7.6),(4.3,8.0),(5.4,7.8))):r=pr(z,z,1)[0][0]*.99;k.fen((o[0]+math.cos(a)*r,o[1]+math.sin(a)*r,z),(math.cos(a),math.sin(a),0),.56)
    k.porte((o[0],o[1]+3.72,0),(0,1,0),.78,2.6,MAR);balcon(k,o,3.35,4.75,6.0,.15,2.5,MAR,OR)
    M=k.M.copy();k.M=Matrix.Translation((2.3,-1.6,0))@Matrix.Rotation(-.30,4,'Z');P=plan(3,.5);pt=murs(k,3.2,5.6,-1.5,3.4,BAS,P,.05,0,t=1.05,monte=.85);S=toit(k,4.2,6.9,3.0,7.2,plan(3,.62),1.2,lattes=3,volute=.8);nervures(k,pt,3,(-.6,0,.6),.2,3.3)
    for v in(-.4,.1,.5):p,n=pt(v,1,2.0);k.fen(p,n,.5)
    k.fen((0,5.78,2.1),(0,1,0),.62);lucarne(k,S,.72,.0,.48,1.6);cheminee(k,(-1.2,-3.6,5),3.8,.42,(-.4,0));k.M=M
    return [(2.3,-1.6,7.35),(-2.6,6.3,6.05)]
@mod('v_maison_3',seed=5)
def m3(k):
    # deux coques croisées, la plus haute en façade
    P=plan(3,.5);pt=murs(k,4.4,7.0,-1.5,5.2,MAR,P,.05,.02,t=.9,monte=1.35);murs(k,4.84,7.45,-1.5,1.2,BAS,P,.04,0,nv=1)
    S=toit(k,5.6,8.7,4.7,11.8,plan(2.8,.62),2.0,lattes=4,volute=1.2);nervures(k,pt,4.4,(.62,.30,-.72),1.2,5.0)
    k.porte((0,7.32,0),(0,1,0),.9,3.0,OR)
    for x in(-1.9,1.9):p,n=pt(.90,1 if x>0 else -1,3.0);k.fen(p,n,.55)
    k.fen((0,7.18,4.2),(0,1,0),.62);k.fen((0,-7.15,3.3),(0,-1,0),.7)
    for d in(-1,1):p,n=pt(.46,d,3.2);k.fen(p,n,.6)
    M=k.M.copy();k.M=Matrix.Translation((0,-1.6,0))@Matrix.Rotation(-pi/2,4,'Z');q2=murs(k,3.3,7.2,-1.5,3.9,BAS,P,.05,0,t=1.08,monte=1.0);toit(k,4.3,8.4,3.5,8.3,plan(2.8,.62),1.4,lattes=4,volute=.9);nervures(k,q2,3,(-.66,.66),.2,3.8)
    k.fen((0,7.40,2.4),(0,1,0),.72);k.fen((0,-7.40,2.4),(0,-1,0),.72)
    for v in(-.72,.72):p,n=q2(v,-1,2.2);k.fen(p,n,.48)
    k.M=M;lucarne(k,S,.66,.38,.55);lucarne(k,S,-.66,.38,.55);cheminee(k,(-2.2,-4.8,7.4),5.2,.55,(-.5,-.3))
    return [(0,2,12.0),(5.2,-1.6,8.6)]
@mod('v_maison_4',seed=6)
def m4(k):
    # étage de bois en surplomb, balcon qui fait le tour de la proue
    P=plan(2.8,.5);a=murs(k,4.3,5.9,-1.5,4.0,BAS,P,.07,0,t=1.05);b=murs(k,5.1,6.9,4.0,8.6,BOI,P,-.05,.03,t=1.2,nv=k.n(3,1),monte=1.3)
    if k.q>=0:k.nappe(lambda u,v:Vec((math.cos(u*TAU)*lerp(4.2,4.85,v),math.sin(u*TAU)*lerp(5.8,6.6,v),lerp(3.2,4.02,v))),k.n(24,12),1,BOI,tour=True,t=.9)
    S=toit(k,6.3,8.5,8.1,14.0,plan(2.8,.6),1.9,lattes=5,volute=1.1)
    nervures(k,a,4,(-.75,-.4,0,.4,.75),.2,3.7,BOI,.2,.42);nervures(k,b,4,(-.62,0,.62),4.1,8.5,BOI,.15,.4)
    k.porte((0,6.12,0),(0,1,0),.85,2.7,MAR)
    for d in(-1,1):
        for v in(-.32,.32):p,n=b(v,d,6.4);k.lancette(p-Vec((0,0,1.1)),n,.5,2.1,MAR)
        for v in(-.2,.2,.57):p,n=a(v,d,2.1);k.fen(p,n,.52)
    k.lancette((0,6.86,5.0),(0,1,0),.62,2.4,OR);k.fen((0,-7.0,6.4),(0,-1,0),.7);balcon(k,(0,0),6.0,8.0,4.35,.55,pi-.55,BOI,OR,ell=(.86,1.12))
    cheminee(k,(2.2,-3.6,10.6),5.2,.55,(.5,-.4));lucarne(k,S,.66,.17,.6);lucarne(k,S,-.66,.17,.6)
    return [(0,0,14.2),(0,8.0,4.4)]
@mod('v_maison_5',seed=7)
def m5(k):
    # toits étagés en jupes, comme une pomme de pin
    n=k.n(20,10,8);E=(1.,1.18);k.tour([(5.0,-1.5),(4.75,1.0)],n,MOE,ell=E);k.tour([(4.6,.9),(4.45,3.9)],n,END,ell=E,t=.92)
    lv=[(5.9,3.3,5.9,3.3),(4.5,6.6,8.7,2.45),(3.3,9.3,11.2,1.65)]
    for i,(r,z0,z1,ri) in enumerate(lv):
        N=k.n(4,2,1);pr=[(lerp(r,ri,w)-.55*math.sin(w*pi)*(r-ri)*.5,lerp(z0,z1,w**.9)) for w in [j/N for j in range(N+1)]]
        if k.q>0:pr=[(r*.80,z0+.35)]+pr
        elif k.q<0:pr=[(.01,z0)]+pr+[(.01,z1+.05)]
        k.tour(pr,n,ARD,ell=E,uv0=(0,0),ref=lambda p,z0=z0:(0,0,p.z-1.5 if p.z>z0+.4 else p.z-.8))
        if i<2:
            z2=lv[i+1][1]+.4;k.tour([(ri-.05,z1-.3),(ri+.02,z2)],n,BOI,ell=E,t=1.1)
            if k.q>=0:
                m=(9,7)[i] if k.q>0 else 5
                for j in range(m):a=pi/2+TAU*j/m;R=ri+.02;k.fen((math.cos(a)*R,math.sin(a)*R*1.18,(z1+z2)/2+.02),(math.cos(a)*1.18,math.sin(a),0),(.36,.34)[i])
        if k.q>0:
            neige_jupe(k,(0,0),r,z0+.10,E,n=n,monte=.9,pente=.75);k.tour([(r-.03,z0-.02),(r+.08,z0+.05),(r-.05,z0+.16)],n,OR if i==2 else BOI,ell=E)
    fleche(k,(0,0),1.62,11.1,4.6,evase=1.25,n=k.n(12,6,6),ell=E)
    k.porte((0,5.42,0),(0,1,0),.85,2.7,OR)
    for a in(.5,1.05,2.1,2.65,3.5,4.2,5.1,5.8):r=4.5;k.fen((math.cos(a)*r,math.sin(a)*r*1.18,2.3),(math.cos(a)*1.18,math.sin(a),0),.5)
    cheminee(k,(3.2,-2.8,4.4),5.2,.42,(.6,-.4))
    return [(0,4.4,4.6),(2.6,0,8.0)]
@mod('v_maison_6',seed=8)
def m6(k):
    # maison en croissant : un anneau brisé qui garde sa cour
    R=6.2;L=8.6;k.D=lambda p:Vec(((R+p.x)*math.cos(p.y/R),(R+p.x)*math.sin(p.y/R),p.z));k.M=Matrix.Translation((0,-1.2,0))@Matrix.Rotation(-pi/2,4,'Z')
    P=plan(6,.45);pt=murs(k,2.6,L,-1.5,4.0,MAR,P,.05,.02,t=.93,nu=k.n(34,18,16),monte=1.1);murs(k,2.92,L+.32,-1.5,1.0,BAS,P,.04,0,nv=1,nu=k.n(34,18,16))
    S=toit(k,3.6,L+1.3,3.5,8.2,plan(5,.55),1.7,lattes=6,volute=1.0,nv=k.n(20,10,8),nu=k.n(8,4,2));nervures(k,pt,2,(-.8,-.5,-.25,.25,.5,.8),.8,3.9)
    p,n=pt(0,1,0);k.porte((2.72,0,0),(1,0,0),.85,2.7,OR)
    for v in(-.66,-.38,.38,.66):p,n=pt(v,1,2.45);k.fen(p,n,.56)
    for v in(-.6,-.2,.2,.6):p,n=pt(v,-1,2.3);k.fen(p,n,.48)
    lucarne(k,S,.62,.33,.5,1.5);lucarne(k,S,.62,-.33,.5,1.5);cheminee(k,(-.9,-5.4,5.6),4.2,.45,(-.3,0));k.D=None;k.M=Matrix()
    return [(0,5.0,8.35),(5.8,-1.2,8.6)]
def fuseau(k,o,H,R,c=MAR,ell=(1,1),ventre=.18,pied=1.22,cou=.72,n=None,t=.93,base=3.0,prof=None,cotes=4,torse=.9):
    """tour fuselée : renvoie rayon(z)"""
    ra=prof or (lambda z:R*(lerp(pied,1,ss(-2,H*.16,z))+ventre*math.sin(pw(max(0,min(1,z/H)),.8)*pi)-(1-cou)*ss(H*.5,H,z)));n=n or k.n(20,9,8)
    k.tour([(ra(z)*1.05,z) for z in np.linspace(-1.5,base,k.n(3,2,2))],n,MOE,o=o,ell=ell);k.tour([(ra(z),z) for z in np.linspace(base-.1,H,k.n(9,4,3))],n,{MAR:PIT,BAS:MOE}.get(c,c),o=o,ell=ell,t=t)
    if k.q>0:
        for i in range(cotes):
            a0=pi/4+.18+TAU*i/cotes;k.tube([(o[0]+math.cos(a0+torse*w)*(ra(H*w)+.05)*ell[0],o[1]+math.sin(a0+torse*w)*(ra(H*w)+.05)*ell[1],H*w-1*(w==0)) for w in np.linspace(0,1,9)],[lerp(.34,.17,w) for w in np.linspace(0,1,9)],BOI if c==BOI else BAS,4,t=1.1,cap=False,up=(-math.sin(a0),math.cos(a0),0))
        # les fenêtres s'écarteront des côtes
        ra.cotes=lambda z:[pi/4+.18+TAU*i/cotes+torse*z/H for i in range(cotes)]
    return ra
def bague(k,o,ra,z,c=OR,ell=(1,1),e=.18,h=.3,n=20):
    if k.q>0:r=ra(z);k.tour([(r-.08,z-h),(r+e,z-h*.6),(r+e,z+h*.6),(r-.08,z+h)],n,c,o=o,ell=ell)
def fens(k,o,ra,L,ell=(1,1),r=.55,lanc=None):
    for a,z in L:
        R=ra(z);larg=(lanc[0] if lanc else r)+.62;zm=z+(lanc[1]*.5 if lanc else 0)
        for c in getattr(ra,'cotes',lambda z:[])(zm):
            d=(a-c+pi)%TAU-pi
            if abs(d)*R<larg:a=c+math.copysign(larg/R,d)
        p=(o[0]+math.cos(a)*R*ell[0],o[1]+math.sin(a)*R*ell[1],z);n=(math.cos(a)*ell[1],math.sin(a)*ell[0],0)
        if lanc:
            R2=ra(z+lanc[1]);up=Vec((math.cos(a)*(R2-R)*ell[0],math.sin(a)*(R2-R)*ell[1],lanc[1])).normalized();N=Vec(n).normalized();N=(N-up*N.dot(up)).normalized();k.lancette(p,N,lanc[0],lanc[1],MAR if lanc[0]>.5 else OR,up=up)
        else:k.fen(p,n,r)
@mod('v_haute_1',seed=11)
def h1(k):
    E=(1.,1.25);o=(0,0);H=21;ra=fuseau(k,o,H,3.7,MAR,E)
    for z in(3,9.3,15.6,20.6):bague(k,o,ra,z,OR if z>9 else BOI,E)
    fleche(k,o,ra(H),20.6,14.5,evase=1.5,ell=E)
    for z,a0 in((6.4,.35),(12.2,2.1),(17.2,-.5)):balcon(k,o,ra(z)-.1,ra(z)+1.75,z,a0,a0+2.5,BAS,OR,ell=E)
    fens(k,o,ra,[(a,z) for z in(7.0,12.8) for a in(.9,1.6,2.3,3.5,4.4,5.3)],E,lanc=(.48,2.0));fens(k,o,ra,[(a,18.6) for a in(.4,1.45,2.6,3.7,4.7,5.8)],E,.5);fens(k,o,ra,[(.7,4.6),(2.5,4.6),(4.0,4.4),(5.4,4.4)],E,.5)
    k.porte((0,ra(0)*1.25*1.05-.02,0),(0,1,0),.95,3.0,OR)
    # tourelle en encorbellement
    q=(ra(12)*.92,-1.6);k.tour([(.05,9.0),(1.0,10.4),(1.55,11.6),(1.5,15.2)],k.n(12,6,6),BOI,o=q,t=1.2);fleche(k,q,1.5,15.0,7,evase=1.5,n=k.n(12,6,6));fens(k,q,lambda z:1.53,[(a,13.4) for a in(-.9,0,.9)],r=.42)
    return [(0,ra(6.4)*1.25+1.0,6.45),(-2.8,ra(12.2)*1.25*.8,12.25)]
@mod('v_haute_2',seed=12)
def h2(k):
    # lame torse, coiffée d'une coque, percée d'un anneau brisé
    H=29;P=plan(2.0,.62);nu=k.n(22,12,10);nv=k.n(12,6,3)
    def sec(u,z,g=1.):
        a=u*TAU;v=math.sin(a);d=1 if math.cos(a)>=0 else -1;w=z/H;e=(1.18-.34*ss(-.05,1,w)+.10*math.sin(max(0,w)*pi))*g;x=P(v)*d*3.5*e;y=v*4.9*e;q=.85*ss(0,1,w);c,s_=math.cos(q),math.sin(q);return Vec((x*c-y*s_,x*s_+y*c,z))
    k.nappe(lambda u,v:sec(u,lerp(2.8,H,v)),nu,nv,PIT,tour=True,t=.9);k.nappe(lambda u,v:sec(u,lerp(-1.5,3.0,v),1.05),nu,k.n(2,1),MOE,tour=True)
    if k.q>0:
        for z in(3,11.5,20,28.4):k.nappe(lambda u,v:sec(u,z+(-.3,-.2,.2,.3)[int(round(v*3))],(.99,1.055,1.055,.99)[int(round(v*3))]),nu,3,OR if z>5 else BOI,tour=True)
        for d in(0,.5):k.tube([sec(.25+d,z,1.0)+Vec((0,0,0)) for z in np.linspace(-1,H,14)],[.26]*14,BOI,5,up=(1,0,0))
    def pn(u,z):p=sec(u,z);n=(sec(u+.01,z)-sec(u-.01,z)).cross(Vec((0,0,1)));n=n if n.dot(Vec((p.x,p.y,0)))>0 else -n;return p,n
    for z in(5.2,9.0,13.4,17.4,22.2,25.6):
        for u in((.02,.13,.37,.5,.63,.87) if k.q>0 else (0,.5)):
            p,n=pn(u+.02,z);k.lancette(p-Vec((0,0,.6)),n,.42,1.9,OR) if int(z)%2 else k.fen(p,n,.5)
    q=.85;k.M=Matrix.Rotation(q,4,'Z');S=toit(k,4.7,8.2,H-1.4,H+5.0,plan(2.0,.95),5.5,lattes=4,volute=1.6);
    if k.q>=0:anneau(k,(0,0,H+7.2),3.5,.30,n=k.n(22,11),m=k.n(6,3),az=-.85)
    k.M=Matrix()
    for z,a0 in((8.0,.4),(16.0,2.6),(23.5,-.6)):r=4.0*(1.2-.25*z/H);balcon(k,(0,0),r-.9,r+1.6,z,a0,a0+2.2,BAS,OR)
    p=sec(.25,0,1.05);n=Vec((0,1,0));k.porte(p+Vec((0,-.05,0)),n,.95,3.0,OR);k.porte(p+Vec((0,-.05,0)),n,.95,3.0,OR) if False else None
    return [(0,0,H+6.2)]
@mod('v_haute_3',seed=13)
def h3(k):
    # deux fuseaux soudés, l'un veille sur l'autre
    a=(1.3,-1.0);b=(-2.7,2.2);H=33;ra=fuseau(k,a,H,3.4,MAR,cou=.62,ventre=.22);rb=fuseau(k,b,18,2.7,BOI,cou=.8,t=1.25,n=k.n(16,8,8))
    for z in(3,12,21,32.6):bague(k,a,ra,z,OR if z>5 else BOI)
    for z in(3,17.5):bague(k,b,rb,z,OR,n=16)
    fleche(k,a,ra(H),H-.4,15,evase=1.7);fleche(k,b,rb(18),17.6,10.5,evase=1.5,n=k.n(14,7,7))
    balcon(k,a,ra(24)-.1,ra(24)+2.0,24,-.9,1.9,BAS,OR);balcon(k,a,ra(15)-.1,ra(15)+1.8,14.5,-1.7,.8,BAS,OR);balcon(k,b,rb(10)-.1,rb(10)+1.7,10,.7,3.3,BAS,OR);balcon(k,a,ra(29)-.1,ra(29)+1.6,29,1.8,4.4,BAS,OR)
    fens(k,a,ra,[(t,z) for z in(15.3,24.8) for t in(-1.2,-.4,.4,1.3,2.3)],lanc=(.45,2.0));fens(k,a,ra,[(t,z) for z in(7,19.5,30.8) for t in(-1.5,-.5,.5,3.6,4.4)],r=.5);fens(k,b,rb,[(t,z) for z in(6.4,14.2) for t in(1.1,1.9,2.8,3.7)],r=.48);fens(k,b,rb,[(1.6,10.6),(2.5,10.6)],lanc=(.42,1.9))
    k.porte((b[0],b[1]+rb(0)*1.05-.02,0),(0,1,0),.9,3.0,OR)
    if k.q>0:
        for i in range(3):
            an=-.6-i*.75;L=[(a[0]+math.cos(an)*(ra(z)+2.3*(1-z/9)**2),a[1]+math.sin(an)*(ra(z)+2.3*(1-z/9)**2),z) for z in np.linspace(-1.2,8.6,6)];k.tube(L,[.6,.55,.45,.36,.28,.15],BAS,6)
    return [(b[0],b[1]+rb(10)+1,10.05),(a[0]+ra(24)+1,a[1]+1.2,24.05)]
@mod('v_halle',seed=14)
def halle(k):
    P=plan(6,.42);nu=k.n(36,18,16);pt=murs(k,6.2,15.4,-1.5,4.2,BAS,P,.05,0,nu=nu,t=1.05);b=murs(k,4.4,13.6,5.2,8.2,BOI,P,0,.02,nu=nu,t=1.2,nv=1,monte=1.6)
    # bas-côté : jupe d'ardoise tout autour
    J=lambda u,v:Vec((P(math.sin(u*TAU))*(1 if math.cos(u*TAU)>=0 else -1)*lerp(7.4,4.4,v),math.sin(u*TAU)*lerp(16.6,13.6,v),lerp(3.6,6.2,v)-.35*math.sin(v*pi)))
    k.nappe(J,nu,k.n(3,1,1),ARD,tour=True,uv0=(0,0),ref=lambda p:(p.x*.5,p.y*.9,p.z-3));k.nappe(lambda u,v:J(u,0)*(1-v)+Vec((J(u,0).x*.82,J(u,0).y*.92,3.9))*v,nu,1,BOI,tour=True,t=.8,ref=(0,0,99)) if k.q>=0 else None
    if k.q>0:neige_jupe(k,(0,0),1.,0.) if False else None
    toit(k,5.6,15.9,7.7,14.4,plan(4,.55),2.4,lattes=8,volute=1.7,nv=k.n(20,8,6),rq=.24);nervures(k,pt,6,(-.82,-.6,-.36,-.12,.12,.36,.6,.82),0,3.75,BOI,.24,.4)
    for v in(-.70,-.48,-.24,0,.24,.48,.70):
        for d in(-1,1):p,n=pt(v,d,2.4);k.fen(p,n,.62);p,n=b(v*1.02,d,7.0);k.fen(p,n,.5)
    k.M=Matrix.Translation((0,15.2,0));
    if k.q>=0:k.lancette((0,.62,0),(0,1,0),2.0,5.6,OR,BOI,.42);k.porte((0,.70,0),(0,1,0),1.5,4.2,MAR)
    M=Matrix.Translation((0,14.9,0));k.M=M;toit(k,3.6,4.2,5.0,9.0,plan(2.6,.62),1.3,lattes=2,volute=1.0,nv=k.n(10,6,4),nu=k.n(8,4,2));k.M=Matrix()
    if k.q>0:
        for d in(-1,1):k.tube([(d*2.9,17.8,-1),(d*2.75,17.7,2.5),(d*2.9,17.5,5.4)],[.36,.28,.3],BOI,7)
    k.fen((0,-15.75,2.6),(0,-1,0),.8);cheminee(k,(1.6,-6,12.6),3.2,.7,(.3,0));cheminee(k,(-1.6,5,12.6),3.2,.7,(-.3,0))
    return [(0,0,14.6),(0,-9,14.9),(6.0,0,4.9)]
@mod('v_serre',seed=15)
def serre(k):
    P=plan(3,.5);pt=murs(k,6.0,10.2,-1.5,1.3,BAS,P,.06,0,nu=k.n(28,14,12),nv=1);W=lambda x,v:Vec((x*5.8*plan(3,.55)(v),v*10,1.2+(8.3+1.7*abs(v)**2.6)*pw(1-abs(x)**2.3,.62)*(.55+.45*plan(3,.5)(v))))
    co=lambda w:math.sin((w-.5)*pi);k.nappe(lambda u,w:W(math.sin(lerp(-1,1,u)*pi/2),co(w)),k.n(12,8,6),k.n(16,8,6),FEN,lu=12,lv=16,uv0=(0,0),ref=lambda p:(0,p.y*.6,0),t=.95)
    m=k.n(7,3,0)
    for i in range(m):v=lerp(-.86,.86,i/(m-1));k.tube([W(math.sin(x*pi/2),v)*1.012+Vec((0,0,.02)) for x in np.linspace(-1,1,k.n(13,7))],.17 if k.q>0 else .22,MAR,k.n(5,3),up=(0,1,0))
    if k.q>=0:
        for x in((-.55,0,.55) if k.q>0 else (0,)):L=[W(math.sin(x*pi/2),v)*1.01 for v in np.sin(np.linspace(-1.5,1.5,k.n(17,9)))];k.tube(L,.2 if x==0 else .11,OR if x==0 else MAR,k.n(5,3),up=(1,0,0))
        for sg in(-1,1):k.tube([(0,sg*(9.9+.9*math.sin(a)),8.4+1.5-1.0*math.cos(a)) if False else (0,sg*(9.6+1.15*math.sin(a)*(1-a/7)),6.4+1.3-1.3*math.cos(a)*(1-a/7)) for a in np.linspace(0,4.6,k.n(10,5))],[lerp(.24,.06,i/(k.n(10,5)-1)) for i in range(k.n(10,5))],OR,k.n(6,3),up=(1,0,0))
    if k.q>=0:k.lancette((0,10.45,0),(0,1,0),1.45,4.2,MAR,BOI,.4);k.nappe(lambda u,v:Vec((lerp(-1.9,1.9,u)*(1-.0*v),lerp(10.35,8.0,v),4.7-4.6*abs(2*u-1)**2.4)),k.n(8,4),1,MAR,ref=(0,9.5,0))
    k.tour([(6.2,1.15),(6.35,1.3),(6.1,1.45)],k.n(28,10),MAR,ell=(1,1.68)) if k.q>0 else None
    return [(0,0,9.6)]
@mod('v_atelier',seed=16)
def atelier(k):
    P=plan(4,.45);pt=murs(k,6.0,7.4,-1.5,5.0,BAS,P,.08,0,t=1.08,monte=1.1,nu=k.n(26,14,12));S=toit(k,7.2,9.0,4.5,10.4,plan(3.4,.58),1.6,lattes=4,volute=1.2,creux=.12);nervures(k,pt,6,(-.7,-.35,0,.35,.7),0,4.8,BOI,.24,.6)
    if k.q>=0:
        k.lancette((0,7.72,0),(0,1,0),2.1,4.8,MAR,FEN,.5);k.lancette((0,7.80,0),(0,1,0),1.5,3.0,BAS,BOI,.2) if False else None
        for x in(-3.6,3.6):p,n=pt(.86,1 if x>0 else -1,2.6);k.fen(p,n,.62)
        for d in(-1,1):
            for v in(-.45,.1):p,n=pt(v,d,2.8);k.fen(p,n,.6)
    # la cheminée : un cou de cygne de basalte
    n=k.n(10,5,3);L=[];R=[]
    for i in range(n+1):w=i/n;L.append((4.2+1.5*math.sin(w*pi)*1.0,-3.6-1.4*w*w,lerp(-1.5,19.5,w)));R.append(lerp(2.1,.85,w**.7)+.25*ss(.86,1,w))
    k.tube(L,R,MOE,k.n(14,8,7),t=1.05,up=(0,1,0))
    if k.q>0:
        for i in(3,6,9):p=Vec(L[i]);k.tube([p+Vec((math.cos(a)*(R[i]+.06),math.sin(a)*(R[i]+.06),0)) for a in np.linspace(0,TAU,14,endpoint=False)],.14,OR,4,closed=True)
        # soufflet et enclume devant
        k.tube([(2.9,9.3,-.5),(2.9,9.3,.45)],[.5,.38],BOI,9);k.nappe(lambda u,v:Vec((2.9+lerp(-.75,1.05,u),9.3+(v-.5)*lerp(.18,.5,math.sin(u*pi)),.86)),6,1,OR,ref=(0,0,-9),t=.6);k.tube([(2.15,9.3,.72),(2.9,9.3,.62),(3.95,9.3,.8)],[.06,.24,.03],OR,6,t=.6)
    lucarne(k,S,-.68,.17,.6)
    return [(0,0,10.0),(5.2,-5.0,19.7)]
@mod('v_cheminee',seed=17)
def chem(k):
    n=k.n(24,10,5);H=45;c=lambda w:Vec((3.2*math.sin(w*pi*1.15)*w,.0,0));L=[c(i/n)+Vec((0,0,lerp(-1.5,H,i/n))) for i in range(n+1)];ra=lambda w:3.9*(1-w)**2.2+1.75-.45*math.sin(w*pi)+.55*ss(.93,1.,w)
    k.tube(L,[ra(i/n) for i in range(n+1)],MOE,k.n(18,9,9),t=1.08,up=(0,1,0))
    if k.q>=0:
        if k.q>0:
            for w in(.12,.32,.52,.72,.92):p=c(w)+Vec((0,0,lerp(-1.5,H,w)));r=ra(w);k.tube([p+Vec((math.cos(a)*(r+.05),math.sin(a)*(r+.05),0)) for a in np.linspace(0,TAU,16,endpoint=False)],.2,OR if w>.5 else BOI,4,closed=True)
            N=70;S=[]
            for i in range(N+1):w=lerp(.06,.9,i/N);a=w*17;p=c(w)+Vec((0,0,lerp(-1.5,H,w)));r=ra(w)+.03;S.append(p+Vec((math.cos(a)*r,math.sin(a)*r,0)))
            k.tube(S,.16,BOI,4,t=1.1)
        for i in range(5):a=TAU*i/5+pi/2;w=.04;r=ra(w)+.05;up=Vec((-math.cos(a)*.13,-math.sin(a)*.13,1));k.lancette((math.cos(a)*r,math.sin(a)*r,.3),(math.cos(a),math.sin(a),.13),.85,3.0,MAR,FEN,up=up)
        for w,a in((.42,1.2),(.62,2.6),(.8,.6)):p=c(w)+Vec((0,0,lerp(-1.5,H,w)));r=ra(w);k.fen(p+Vec((math.cos(a)*r,math.sin(a)*r,0)),(math.cos(a),math.sin(a),0),.45)
    return []
@mod('v_tente',seed=18)
def tente(k):
    pl=plan(2.4,.6);hx,hy,h=2.1,3.3,2.5;S=lambda x,v:Vec((x*hx*pl(v)*(1.0),v*hy,h*pw(1-abs(x)**1.9,.72)*(.62+.38*pl(v)*(1+.12*math.cos(v*9)))-.15))
    k.nappe(lambda u,w:S(lerp(-1,1,u),lerp(-.985,.72,w)),k.n(8,6,4),k.n(8,4,2),MAR,t=.62,dbl=k.q>=0,ref=lambda p:(0,p.y*.7,0),uv0=(0,0))
    if k.q<0:k.nappe(lambda u,w:S(lerp(-1,1,u),.72)*(1-w)+Vec((0,hy*.72,-.15))*w,4,1,MAR,ref=(0,0,1));k.nappe(lambda u,w:Vec((lerp(-1,1,u)*hx*pl(lerp(-.985,.72,w)),lerp(-.985,.72,w)*hy,-.15)),1,2,MAR,ref=(0,0,9));return []
    for v in((-.45,.12,.72) if k.q>0 else (.72,)):k.tube([S(x,v)*1.0+Vec((0,0,.03)) for x in np.linspace(-1,1,k.n(9,5))],.055,BOI,3,up=(0,1,0))
    if k.q>0:k.tube([S(0,-.98),S(0,.72)+Vec((0,0,.05)),S(0,.72)+Vec((0,.7,.45))],.05,BOI,3,up=(1,0,0));k.tube([(-.6,1.6,.15),(.7,1.9,.15)],.2,BOI,5);k.caillou((1.0,3.2,.1),(.3,.25,.22),BAS,1,3)
    return []
