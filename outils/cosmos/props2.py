"""Chapitre II : drakkar céleste, ancre d'or, ailes, cristaux, flèches, tours de forge, colonnes, couronne d'éclats du héros"""
import sys,math,random;sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/decor')
import numpy as np
from lib import *
def bez(P,n):
    out=[]
    for i in range(n+1):
        t=i/n;q=[np.array(p,float) for p in P]
        while len(q)>1:q=[a*(1-t)+b*t for a,b in zip(q,q[1:])]
        out.append(tuple(q[0]))
    return out
def lame(s,p0,p1,p2,w,e,m,n=10,up=(0,0,1),tint=1.):
    """lame courbe effilée, section en losange"""
    C=bez([p0,p1,p2],n);V=[];F=[]
    for i,c in enumerate(C):
        a=Vector(C[max(0,i-1)]);b=Vector(C[min(n,i+1)]);t=(b-a).normalized();u=t.cross(Vector(up)).normalized();v=u.cross(t);k=i/n;ww=w*(math.sin(math.pi*min(1,.18+.82*k))**.8)*(1-k*.55)+.002;ee=e*(1-k*.8)
        for q in(u*ww,v*ee,-u*ww*.55,-v*ee):V.append(tuple(Vector(c)+q))
    for i in range(n):
        for k in range(4):a=i*4+k;b=i*4+(k+1)%4;F.append((a,b,b+4,a+4))
    F+=[(3,2,1,0),(n*4,n*4+1,n*4+2,n*4+3)];s.add(V,F,m,None,tint)
# ------------------------------------------------------------ drakkar : 46 m, coque à clins d'or, proue en anneau brisé, voile = anneau de rames-lames
def drakkar():
    reset();L=46.;
    def sec(u):   # u 0 poupe ..1 proue ; +Y avant
        y=(u-.5)*L;b=5.2*math.sin(math.pi*(.04+.92*u))**.62;q=3.4*math.sin(math.pi*(.05+.9*u))**.5;z=9.5*abs(2*u-1)**3.6;return y,b,q,z
    def coque(u0,u1,nu,s,m):
        rng=9
        for cl in range(rng):
            f0,f1=cl/rng,(cl+1)/rng
            def fn(i,j,sd,o=0):
                u=u0+(u1-u0)*i;y,b,q,z=sec(u);f=f0+(f1-f0)*j;a=f*math.pi/2*1.06;x=sd*(b*math.sin(a)**.85+(.13*(1-j))+o);zz=z-q*math.cos(a)+(.0);return (x,y,zz+1.2*f*f)
            for sd in(1,-1):s.grid(lambda i,j,sd=sd:fn(i,j,sd),nu,2,m if cl%4!=3 else 'M_fer',L*(u1-u0)/3,.35,flip=sd<0,tint=.82+.18*(cl%2))
        s.grid(lambda i,j:((j*2-1)*sec(u0+(u1-u0)*i)[1]*.90,sec(u0+(u1-u0)*i)[0],sec(u0+(u1-u0)*i)[3]-.5+.12*math.sin(j*3.14)),nu,6,'M_fer',L*(u1-u0)/3,3,tint=.7,face=lambda p:(0,0,1))
        for sd in(1,-1):s.tube([(sd*(sec(u0+(u1-u0)*k/nu)[1]+.12),sec(u0+(u1-u0)*k/nu)[0],sec(u0+(u1-u0)*k/nu)[3]+1.2) for k in range(nu+1)],.26,'M_or',6)
        s.tube([(0,sec(u0+(u1-u0)*k/nu)[0],sec(u0+(u1-u0)*k/nu)[3]-sec(u0+(u1-u0)*k/nu)[2]-.1) for k in range(nu+1)],.34,'M_or',6)
        for k in range(1,nu,2):
            y,b,q,z=sec(u0+(u1-u0)*k/nu)
            for sd in(1,-1):
                if b>2.2: s.lathe([(.0,.34),(.35,.30),(.9,.16),(1.05,.04),(1.05,-.04)],16,'M_or',(lambda p,sd=sd,y=y,b=b,z=z:(sd*(b+.35+p[2]*.9),y+p[0],z+.75+p[1])),tint=.9)
    def quille(s,bout):
        u=1. if bout>0 else 0.;y,b,q,z=sec(u);C=bez([(0,y-bout*3,z-2),(0,y+bout*4.5,z+1),(0,y+bout*4.2,z+8.5),(0,y-bout*1.0,z+9.5),(0,y-bout*1.6,z+5.8)],22);s.tube(C,[.75*(1-k/23*.72) for k in range(23)],'M_or',9)
        for k in range(5,20,2):
            p=C[k];d=Vector(C[k+1])-Vector(C[k-1]);d.normalize();o=Vector((0,d.z,-d.y))*bout;lame(s,p,tuple(Vector(p)+o*.9+d*.3),tuple(Vector(p)+o*1.5-d*.9),.22,.1,'M_or',5,(1,0,0))
    a=B(1);coque(.02,.5,12,a,'M_or');quille(a,-1);A=a.obj('Poupe')
    a=B(2);coque(.5,.98,12,a,'M_or');quille(a,1)
    Bb=a.obj('Proue')
    a=B(3);a.tube([(0,-1,-2.5),(0,-1,17)],[.62,.34],'M_fer',9)
    R=9.5;c=(0,-1,14)
    for i in range(15):
        g=.42+i*(TAU-.84)/14.;d=(math.sin(g),0,math.cos(g));p=(c[0]+d[0]*3.2,c[1],c[2]+d[2]*3.2);q=(c[0]+d[0]*R,c[1]-2.6,c[2]+d[2]*R);mi=(c[0]+d[0]*R*.62+d[2]*1.3,c[1]-.2,c[2]+d[2]*R*.62-d[0]*1.3);lame(a,p,mi,q,1.15,.10,'M_or',8,(0,1,0),.95)
    a.tube([(c[0]+math.sin(g)*3.2,c[1],c[2]+math.cos(g)*3.2) for g in np.linspace(.35,TAU-.35,34)],.34,'M_or',8);a.tube([(c[0]+math.sin(g)*5.6,c[1]-.75,c[2]+math.cos(g)*5.6) for g in np.linspace(.4,TAU-.4,40)],.14,'M_fer',6)
    a.rock(c,(1.25,1.25,1.25),'M_lumiere',2,4)
    C=a.obj('Voile');bake_ao([A,Bb,C],4.,20);export('drakkar',[A,Bb,C])
# ------------------------------------------------------------ ancre : fuseau planté dans le sol d'un monde, anneau brisé, chaîne de lumière
def ancre():
    reset();a=B(5);a.lathe([(0,-9),(1.2,-6),(2.3,0),(1.7,3),(1.25,8),(1.7,12),(.9,17),(.25,22),(0,23)],10,'M_or',wob=.05)
    for i in range(6):
        g=TAU*i/6;d=np.array([math.cos(g),math.sin(g)]);lame(a,(d[0]*1.6,d[1]*1.6,3.5),(d[0]*6.,d[1]*6.,4.5),(d[0]*6.4,d[1]*6.4,-4.),.75,.42,'M_or',8,(-d[1],d[0],0))
    for r,z,n,t in((5.2,13.5,13,.25),(3.4,17.2,9,-.3)):
        for i in range(n):
            g0=.5+i*(TAU-1.)/n;P=[(math.cos(g)*r,math.sin(g)*r,z+t*math.sin(g*2)) for g in np.linspace(g0,g0+(TAU-1.)/n*.82,5)];a.tube(P,[.20,.42,.5,.42,.20],'M_or',6,ell=1.5)
    a.rock((0,0,14.5),(1.05,1.05,1.9),'M_lumiere',2,3);o=a.obj('Ancre');bake_ao([o],3.,24);export('ancre',[o])
# ------------------------------------------------------------ ailes : plumes-lames d'or, une paire ; os spine_03 (repère Blender du corps, échelle 1)
def ailes(n,m,k,L):
    reset();O=[]
    for sd,nom in((1,'AileG'),(-1,'AileD')):
        a=B(6)
        for rg,(N,l0,l1,z,ec) in enumerate(((9,.95,1.55,.0,1.),(7,.55,.95,.02,.8))):
            for i in range(N):
                f=i/(N-1);g=math.radians(68-104*f);l=(l0+(l1-l0)*math.sin(math.pi*(.25+.6*(1-f))))*L;b=(sd*(.02+.17*(1-f)),.03+.012*rg,.07*(1-f)-.05*f);d=(sd*math.cos(g),.22+.10*f,math.sin(g));mi=(b[0]+d[0]*l*.55,b[1]+d[1]*l*.3,b[2]+d[2]*l*.55+.10*l);q=(b[0]+d[0]*l,b[1]+d[1]*l,b[2]+d[2]*l);lame(a,b,mi,q,.060*k*ec,.010,m,7,(0,1,0),1.-.12*(i%2))
        o=a.obj(nom);O.append(o)
    bake_ao(O,.5,20);export(n,O)
# ------------------------------------------------------------ habillage des mondes (10 à 26 m)
def prisme(s,c,d,r,h,m,seed,n=6,tint=1.):
    q=random.Random(seed);d=Vector(d).normalized();u=d.orthogonal().normalized();v=d.cross(u);V=[];an=[TAU*(i+q.uniform(-.22,.22))/n for i in range(n)];rr=[r*q.uniform(.75,1.15) for _ in range(n)];c=Vector(c)
    for z,k in((0,.78),(h*.32,1.),(h*.74,.86)):
        for i in range(n):V.append(tuple(c+d*(z+q.uniform(-.03,.03)*h*(z>0))+u*math.cos(an[i])*rr[i]*k+v*math.sin(an[i])*rr[i]*k))
    V.append(tuple(c+d*h+u*r*q.uniform(-.3,.3)+v*r*q.uniform(-.3,.3)));F=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(2) for i in range(n)]+[(2*n+i,2*n+(i+1)%n,3*n) for i in range(n)];s.add(V,F,m,None,tint)
def cristal():
    reset();a=B(7);r=random.Random(3)
    for i in range(13):g=r.uniform(0,TAU);k=r.random();t=.10+.75*k;prisme(a,(math.cos(g)*2.4*k,math.sin(g)*2.4*k,-1.),(math.cos(g)*t,math.sin(g)*t,1),r.uniform(.5,1.25)*(1.25-k*.6),r.uniform(5,14)*(1.2-.75*k),'M_verre',i,6,.75+.25*r.random())
    o=a.obj('Cristal',20);bake_ao([o],2.5,20);export('cristal',[o])
def arbre():
    reset();a=B(8);r=random.Random(12)
    def br(p,d,l,ra,n):
        d=Vector(d).normalized();q=Vector(p)+d*l;m=Vector(p)+d*l*.5+Vector((r.uniform(-1,1),r.uniform(-1,1),0))*l*.10;C=bez([p,tuple(m),tuple(q)],4);a.tube(C,[ra*(1-.42*k/4) for k in range(5)],'M_os',6)
        if n==0 or ra<.13:
            for k in range(3):prisme(a,q,(d.x+r.uniform(-.9,.9),d.y+r.uniform(-.9,.9),d.z*.3+r.uniform(-.2,.8)),r.uniform(.28,.5),r.uniform(1.6,3.2),'M_verre',r.randint(0,999),5,.7+.3*r.random())
            return
        for k in range(3 if n>1 else 2):g=r.uniform(0,TAU);br(tuple(q),(d.x*.7+math.cos(g)*.75,d.y*.7+math.sin(g)*.75,d.z*.75+.25),l*r.uniform(.6,.8),ra*.58,n-1)
    br((0,0,-1),(.05,.03,1),6.5,.85,3);o=a.obj('Arbre',35);bake_ao([o],2.,16);export('arbre_verre',[o])
def fleche():
    reset();a=B(9);a.lathe([(3.2,-2),(3.0,1),(2.2,3),(1.9,9),(2.3,10),(1.6,11),(1.3,17),(1.6,18),(.9,19.2),(.35,25),(0,29)],12,'M_marbre',wob=.04)
    for z,r_,h in((10,2.5,.5),(18,1.75,.35)):a.tube([(math.cos(g)*r_,math.sin(g)*r_,z) for g in np.linspace(0,TAU,17)][:-1],h*.5,'M_or',6,closed=True)
    for i in range(6):g=TAU*i/6;d=(math.cos(g),math.sin(g));lame(a,(d[0]*2.6,d[1]*2.6,-1),(d[0]*4.2,d[1]*4.2,6),(d[0]*1.5,d[1]*1.5,14.5),.45,.3,'M_marbre',9,(-d[1],d[0],0))
    o=a.obj('Fleche');bake_ao([o],3.,20);export('fleche',[o])
def forge():
    reset();a=B(10);a.lathe([(4.6,-2),(4.3,2),(3.3,6),(2.6,11),(2.5,15),(3.1,18),(2.7,18.4),(2.2,16)],12,'M_basalte',wob=.10);a.lathe([(2.1,15.6),(0,15.9)],12,'M_lumiere',flip=True)
    for z,r_ in((4,4.05),(9.5,3.0),(17.6,3.2)):a.tube([(math.cos(g)*r_,math.sin(g)*r_,z) for g in np.linspace(0,TAU,17)][:-1],.34,'M_fer',6,closed=True)
    for i in range(5):g=TAU*i/5+.3;d=(math.cos(g),math.sin(g));C=bez([(d[0]*3.9,d[1]*3.9,1),(d[0]*8,d[1]*8,2),(d[0]*8,d[1]*8,-3)],7);a.tube(C,.6,'M_fer',7);a.rock((d[0]*7,d[1]*7,-1),(1.7,1.7,1.5),'M_basalte',1,i)
    o=a.obj('Forge');bake_ao([o],3.,20);export('tour_forge',[o])
# ------------------------------------------------------------ couronne d'éclats du héros : pointes d'obsidienne en arc derrière la tête + épaulières d'éclats (os Head / clavicules, repère corps)
def couronne():
    reset();a=B(11)
    for i in range(9):
        f=(i-4)/4;g=f*1.35;l=.34-.10*abs(f)+(.05 if i%2==0 else 0);d=(math.sin(g),.10,math.cos(g));b=(d[0]*.155,.085,.10+d[2]*.13);lame(a,b,(b[0]+d[0]*l*.5,b[1]+.05,b[2]+d[2]*l*.5),(b[0]+d[0]*l*.95,b[1]+.10-.03*abs(f),b[2]+d[2]*l),.026,.013,'M_nuit',6,(0,1,0))
    o=a.obj('Couronne');bake_ao([o],.3,16);export('couronne_nuit',[o])
    reset();a=B(12);r=random.Random(5)
    for i in range(6):
        f=i/5;l=.30-.13*f;d=(.62+.3*f,.35-.25*f,.75-.75*f);b=(.02+.05*f,.03,.045-.045*f);lame(a,b,(b[0]+d[0]*l*.45,b[1]+d[1]*l*.3,b[2]+d[2]*l*.6+.03),(b[0]+d[0]*l,b[1]+d[1]*l,b[2]+d[2]*l),.034-.010*f,.018,'M_nuit',6,(0,1,0))
    o=a.obj('Epaule');bake_ao([o],.3,16);export('epaule_nuit',[o])
F={'drakkar':drakkar,'ancre':ancre,'ailes':lambda:ailes('ailes_or','M_or',1.,1.),'aube':lambda:ailes('ailes_aube','M_aube',.8,1.35),'cristal':cristal,'arbre':arbre,'fleche':fleche,'forge':forge,'couronne':couronne}
for n in (sys.argv[1].split(',') if len(sys.argv)>1 else F):F[n]()
