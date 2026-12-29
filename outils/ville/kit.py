"""Constructeur des modules de la ville. Blender : Z haut, +Y = façade (-Z Godot). Une surface, couche dans UV2.x, hasard dans UV2.y."""
import sys,math,random,os,json
sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/decor')
import bpy,numpy as np
from mathutils import Vector as Vec,Matrix
from lib import bake_ao,ico,tris,OUT,reset
from mathutils import noise
TAU=math.tau;pi=math.pi
BAS,MAR,ARD,BOI,OR,PAV,FEN,GLA,MOE,END,PIT,NEI,GLN=range(13)     # 11 neige en volume, 12 glaçon qui fond : sans couche de texture
MUR={BAS:MOE,MAR:END}
def lerp(a,b,t):return a+(b-a)*t
def ss(a,b,x):t=max(0,min(1,(x-a)/(b-a)));return t*t*(3-2*t)
def pw(x,e):return max(0.,x)**e
class K:
    """q : 1 = détaillé, 0 = lointain, -1 = collision"""
    def __init__(s,q=1,seed=1):s.V=[];s.F=[];s.q=q;s.r=random.Random(seed);s.M=Matrix();s.D=None
    def n(s,a,b,c=None):return (c if c is not None else b,b,a)[s.q+1]
    def v(s,p):s.V.append(tuple(s.M@(s.D(Vec(p)) if s.D else Vec(p))));return len(s.V)-1
    def f(s,i,uv,c,rnd=0.,t=1.):s.F.append((tuple(i),tuple(uv),c,rnd,t))
    def nappe(s,fn,nu,nv,c,lu=None,lv=None,ref=None,t=1.,rnd=None,dbl=False,uv0=None,tf=None,skip=None,flip=None,tour=False,tri=False):
        """fn(u,v)->point ; UV en mètres/2 (longueurs réelles si lu/lv absents)"""
        P=[[Vec(fn(i/nu,j/nv)) for i in range(nu+1)] for j in range(nv+1)]
        if tour:
            for l in P:l[-1]=l[0].copy()
        if lu is None:lu=max(sum((l[i+1]-l[i]).length for i in range(nu)) for l in P)
        if lv is None:lv=max(sum((P[j+1][i]-P[j][i]).length for j in range(nv)) for i in(0,nu//3,nu//2))
        if tour:lu=max(1,round(lu/2))*2
        rnd=s.r.random() if rnd is None else rnd;ou,ov=(s.r.random(),s.r.random()) if uv0 is None else uv0
        id_=[[s.v(p) for p in l] for l in P]
        if flip is None:
            k=0
            for j in range(nv):
                for i in range(nu):
                    a,b,d=P[j][i],P[j][i+1],P[j+1][i];n=(P[j+1][i+1]-a).cross(d-b);ce=(a+b+d+P[j+1][i+1])/4
                    if ref is None:R=sum(P[j],Vec())/(nu+1)*.5+sum(P[j+1],Vec())/(nu+1)*.5
                    else:R=Vec(ref(ce)) if callable(ref) else Vec(ref)
                    k+=n.dot(ce-R)
            flip=k<0
        for j in range(nv):
            for i in range(nu):
                if skip and skip(i,j):continue
                q=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)];ids=[id_[b][a] for a,b in q];uv=[(a/nu*lu/2+ou,b/nv*lv/2+ov) for a,b in q];tt=tf(i/nu,j/nv) if tf else t
                pts=[P[b][a] for a,b in q];keep=[z for z in range(4) if (pts[z]-pts[z-1]).length>1e-5]
                if len(keep)<3:continue
                ids=[ids[z] for z in keep];uv=[uv[z] for z in keep]
                # deux feuilles opposées : même diagonale, sinon elles se traversent
                for z in(((0,1,2),(0,2,3)) if (dbl or tri) and len(ids)==4 else (tuple(range(len(ids))),)):
                    if flip:z=z[::-1]
                    s.f([ids[q_] for q_ in z],[uv[q_] for q_ in z],c,rnd,tt)
        if dbl:
            # envers : même grille décalée de 14 mm à l'opposé de la normale
            M=[[Vec() for _ in range(nu+1)] for _ in range(nv+1)]
            for j in range(nv):
                for i in range(nu):
                    m=(P[j+1][i+1]-P[j][i]).cross(P[j+1][i]-P[j][i+1]);m=m.normalized() if m.length>1e-9 else m
                    for a,b in((i,j),(i+1,j),(i,j+1),(i+1,j+1)):M[b][a]+=m
            if tour:
                for l in M:l[0]=l[-1]=l[0]+l[-1]
            sg=1 if flip else -1;Q=[[P[b][a]+(M[b][a].normalized() if M[b][a].length>1e-9 else M[b][a])*sg*.014 for a in range(nu+1)] for b in range(nv+1)]
            s.nappe(lambda u_,v_:Q[int(round(v_*nv))][int(round(u_*nu))],nu,nv,c,lu,lv,ref,t,rnd,False,(ou,ov),tf,skip,not flip,tour,True)
    def bout(s,pts,vers,c,t=1.):
        """polygone de fermeture, normale vers `vers`"""
        P=[Vec(p) for p in pts];n=Vec()
        for a in range(len(P)):n+=P[a-1].cross(P[a])
        if n.dot(Vec(vers))<0:P=P[::-1]
        ax=0 if abs(vers[0])<abs(vers[1]) else 1;s.f([s.v(p) for p in P],[(p[ax]/2,p.z/2) for p in P],c,s.r.random(),t)
    def tour(s,prof,n,c,t=1.,ell=(1,1),o=(0,0),a0=0,a1=TAU,**k):
        """profil [(r,z)] tourné ; ell = étirement x,y"""
        pr=prof;N=len(pr)-1;full=a1-a0>TAU-1e-4;ln=[0]
        for i in range(N):ln.append(ln[-1]+math.dist(pr[i],pr[i+1]))
        def g(u,v):
            i=min(N,int(round(v*N)));r,z=pr[i];a=a0+(a1-a0)*u;return (o[0]+math.cos(a)*r*ell[0],o[1]+math.sin(a)*r*ell[1],z)
        s.nappe(g,n,N,c,t=t,tour=full,lv=ln[-1],**k)
    def tube(s,pts,r,c,n=6,t=1.,ell=1.,cap=True,up=(0,0,1),closed=False):
        P=[Vec(p) for p in pts];N=len(P);R=r if hasattr(r,'__len__') else [r]*N;rnd=s.r.random();ln=0;rows=[];o=s.r.random()
        nr=N+1 if closed else N;pa=None
        for j in range(nr):
            jj=j%N;T=((P[(jj+1)%N]-P[jj-1]) if closed else (P[min(jj+1,N-1)]-P[max(jj-1,0)])).normalized();a=T.cross(Vec(up))
            if a.length<.05:a=pa.copy() if pa else T.cross(Vec((1,.1,0)))
            a.normalize()
            if pa and a.dot(pa)<-.3:a=-a
            pa=a;b=a.cross(T)
            if j:ln+=(P[jj]-P[jj-1]).length
            rows.append(([s.v(P[jj]+a*math.cos(TAU*i/n)*R[jj]+b*math.sin(TAU*i/n)*R[jj]*ell) for i in range(n)],ln))
        per=max(.5,round(TAU*max(R)/2*2)/2)
        for j in range(nr-1):
            for i in range(n):
                k=(i+1)%n;A,la=rows[j];B,lb=rows[j+1];s.f((A[i],B[i],B[k],A[k]),[(per*i/n,la/2+o),(per*i/n,lb/2+o),(per*(i+1)/n,lb/2+o),(per*(i+1)/n,la/2+o)],c,rnd,t)
        if cap and not closed:
            for e,rv in((0,True),(-1,False)):
                if R[e]<.012:continue
                I=rows[e][0];uv=[(.5+.5*R[e]*math.cos(TAU*i/n),.5+.5*R[e]*math.sin(TAU*i/n)) for i in range(n)];s.f(I if rv else I[::-1],uv if rv else uv[::-1],c,rnd,t)
    def plat(s,i0):
        """faces horizontales depuis i0 : UV à plat, sans pincement au centre"""
        for i in range(i0,len(s.F)):
            I,uv,c,r,t=s.F[i];P=[Vec(s.V[q]) for q in I];n=(P[1]-P[0]).cross(P[2]-P[0])
            if len(P)>3:n+=(P[2]-P[0]).cross(P[3]-P[0])
            if n.length>0 and abs(n.normalized().z)>.85:s.F[i]=(I,tuple((p.x/2,p.y/2) for p in P),c,r,t)
    def disque(s,p,nn,up,rx,ry,c,n=12,t=1.,rnd=None,uvr=.46,forme=None):
        """plaque (fenêtre) ; UV 0..1 sur le motif ; forme(a)->(x,y) unitaires"""
        nn=Vec(nn).normalized();x=Vec(up).cross(nn).normalized();y=nn.cross(x);p=Vec(p);rnd=s.r.random() if rnd is None else rnd
        F=forme or (lambda i:(math.cos(TAU*i/n),math.sin(TAU*i/n)));q=[F(i) for i in range(n)];I=[s.v(p+x*a*rx+y*b*ry) for a,b in q];uv=[(.5+a*uvr,.5+b*uvr*(ry/rx if forme else 1)) for a,b in q]
        s.f(I,uv,c,rnd,t)
    def cadre(s,p,nn,up,rx,ry,e,ep,c,n=12,t=1.,forme=None,fond=.12):
        """encadrement en relief autour d'une ouverture : embrasure, face, chant ; en pierre, chaque claveau a sa saillie et sa teinte"""
        nn=Vec(nn).normalized();x=Vec(up).cross(nn).normalized();y=nn.cross(x);p=Vec(p);F=forme or (lambda i:(math.cos(TAU*i/n),math.sin(TAU*i/n)));q=[F(i%n) for i in range(n+1)];rnd=s.r.random();L=[0];pierre=c in(MAR,BAS,PIT,MOE)
        for i in range(n):L.append(L[-1]+math.dist((q[i][0]*rx,q[i][1]*ry),(q[i+1][0]*rx,q[i+1][1]*ry)))
        J=[(s.r.uniform(-.045,.06),s.r.uniform(-.035,.035)) if pierre else (0,0) for _ in range(n)]
        def ring(k,h,j=0):return [s.v(p+x*a*(rx+k+J[i][0]*j)+y*b*(ry+k+J[i][0]*j)+nn*(h+J[i][1]*(j>0))) for i,(a,b) in enumerate(q[:-1])]
        R=[ring(-.03,.02),ring(e*.10,ep*.92),ring(e*.86,ep*.80,.6),ring(e,-fond,1)]
        for i in range(n):
            tt=t*(s.r.uniform(.80,1.06) if pierre else 1.);k=(i+1)%n;o=s.r.random() if pierre else 0
            for j in range(3):s.f((R[j][i],R[j+1][i],R[j+1][k],R[j][k]),[(o+j*e/4,L[i]/2),(o+(j+1)*e/4,L[i]/2),(o+(j+1)*e/4,L[i+1]/2),(o+j*e/4,L[i+1]/2)],c,rnd,tt*(.72 if j==0 else 1))
    def appui(s,p,nn,w,av=.30,c=MAR):
        """appui de fenêtre : dalle courbe, neige tassée, un ou deux glaçons"""
        nn=Vec(nn).normalized();x=Vec((0,0,1)).cross(nn).normalized();p=Vec(p);Z=Vec((0,0,1));r=s.r;t=r.uniform(.8,1.05)
        P=[(-1,-.05),(-.93,av*.8),(0,av*1.12),(.93,av*.8),(1,-.05)];h=.20;A=[s.v(p+x*a*w+nn*b) for a,b in P];B=[s.v(p+x*a*w*.94+nn*b*.8-Z*h) for a,b in P];rd=r.random()
        for i in range(4):s.f((B[i],B[i+1],A[i+1],A[i]),[(P[i][0]*w/2,0),(P[i+1][0]*w/2,0),(P[i+1][0]*w/2,h/2),(P[i][0]*w/2,h/2)],c,rd,t)
        s.f(A[::-1] if False else A,[(a*w/2,b/2) for a,b in P],c,rd,t);s.f(B[::-1],[(a*w/2,b/2) for a,b in P[::-1]],c,rd,t*.7)
        hn=r.uniform(.05,.12);e=r.uniform(-.25,.25);C=[s.v(p+x*a*w*.97+nn*(b*.96+.02)+Z*.0) for a,b in P];T=[s.v(p+x*(a*.62+e*.3)*w+nn*(b*.55+.03)+Z*hn*(1 if 0<i<4 else .6)) for i,(a,b) in enumerate(P)]
        for i in range(4):s.f((C[i],C[i+1],T[i+1],T[i]),[(0,0)]*4,NEI,rd)
        s.f(T,[(0,0)]*5,NEI,rd)
        for _ in range(r.choice((0,1,1,2))):s.glacon(p+x*r.uniform(-.8,.8)*w+nn*av*.72-Z*(h*.8),r.uniform(.14,.42))
    def glacon(s,p,h,r_=None,n=3):
        """stalactite de glace ; UV.x = rayon local, pour fondre"""
        p=Vec(p);R=r_ or .018+.05*h;a0=s.r.uniform(0,6);b=[s.v(p+Vec((math.cos(a0+TAU*i/n)*R,math.sin(a0+TAU*i/n)*R,.05))) for i in range(n)];o=s.v(p+Vec((s.r.uniform(-.03,.03)*h,s.r.uniform(-.03,.03)*h,-h)));rd=s.r.random()
        for i in range(n):s.f((b[i],o,b[(i+1)%n]),[(R,1),(0,0),(R,1)],GLN,rd)
    def fen(s,p,nn,r=.7,c=OR,up=(0,0,1),ry=None,t=1.):
        """fenêtre ronde : vitrail au fond d'une embrasure, anneau, appui enneigé"""
        if s.q<0:return
        nn=Vec(nn).normalized();n=s.n(13,8);p=Vec(p);ry=ry or r;rnd=s.r.random()
        s.disque(p+nn*(.035 if s.q else .06),nn,up,r,ry,FEN,n,rnd=rnd)
        if s.q:
            s.cadre(p,nn,up,r,ry,.22*min(1.3,max(.7,r)),.25,c,n,t)
            if abs(nn.z)<.35 and .4<r<.9 and p.z<13 and s.D is None:s.appui(p-Vec((0,0,ry+.09)),nn,r*.86,.33)
    @staticmethod
    def ogive(n=9):
        """arc brisé : base plate, deux arcs qui se rejoignent en pointe"""
        L=[(-1,-1),(1,-1)];k=(n-3)//2
        for i in range(k+1):a=i/(k+1)*math.acos(.5);L.append((-1+2*math.cos(a)*1.,-.05+1.05*math.sin(a)/math.sin(math.acos(.5))))
        L.append((0,1))
        for i in range(k,-1,-1):a=i/(k+1)*math.acos(.5);L.append((1-2*math.cos(a),-.05+1.05*math.sin(a)/math.sin(math.acos(.5))))
        return L
    def lancette(s,p,nn,w,h,c=MAR,cv=FEN,e=.22,t=1.,up=(0,0,1),fond=.12):
        """p = milieu bas ; w demi-largeur ; h hauteur"""
        if s.q<0:return
        O=K.ogive(9 if s.q else 5);n=len(O);g=lambda i:O[i%n];P=Vec(p)+Vec(up)*h/2
        s.disque(P+Vec(nn).normalized()*(.035 if s.q else .05),nn,up,w,h/2,cv,n,forme=g)
        if s.q:
            s.cadre(P,nn,up,w,h/2,e,.27,c,n,t,forme=g,fond=fond)
            if cv==FEN and w<1. and p[2]<13:s.appui(Vec(p)-Vec((0,0,.12)),nn,w+.18,.34)
    def porte(s,p,nn,w=.75,h=2.6,c=MAR,t=1.):
        if s.q<0:return
        nn=Vec(nn).normalized();p=Vec(p);x=Vec((0,0,1)).cross(nn).normalized();O=K.ogive(9 if s.q else 5);n=len(O);g=lambda i:O[i%n]
        I=[s.v(p+x*a*w+Vec((0,0,h/2+b*h/2))+nn*.05) for a,b in O];s.f(I,[(a*w/2+.5,b*h/4) for a,b in O],BOI,s.r.random(),.8)
        if s.q:
            r=s.r;Z=Vec((0,0,1));c=MAR if c==OR else c
            # claveaux et pierres de jambage : chacun son bloc, sa saillie, sa teinte
            pr=[(-1.,-.03,0.),(-1.,.22,0.),(-1.,.44,0.)];OG=K.ogive(13);arc=[(1.,-.05+.0)]+OG[3:-1] if False else None
            L=[(-w,z) for z in (0.,h*.17,h*.33,h*.475)];kk=5
            for i in range(1,kk+1):a=i/kk*math.acos(.5);L.append((w*(1-2*math.cos(a)),h/2+h/2*(-.05+1.05*math.sin(a)/math.sin(math.acos(.5)))))
            m=len(L);L=L+[(-a,z) for a,z in L[:-1][::-1]];N_=[]
            for i in range(len(L)):
                q0=L[max(i-1,0)];q1=L[min(i+1,len(L)-1)];tx,ty=q1[0]-q0[0],q1[1]-q0[1];l=math.hypot(tx,ty);N_.append((-ty/l,tx/l))
            N_[m-1]=(0,1.)
            for i in range(len(L)-1):
                e=r.uniform(.30,.44)*(1.12 if i%2 else .95);sa=r.uniform(.20,.31);tt=t*r.uniform(.78,1.06);rd=r.random();g_=.012;A_,B_=L[i],L[i+1];na,nb=N_[i],N_[i+1];dx,dz=B_[0]-A_[0],B_[1]-A_[1];l=math.hypot(dx,dz);dx,dz=dx/l*g_,dz/l*g_
                q=[(A_[0]+dx,A_[1]+dz),(B_[0]-dx,B_[1]-dz),(B_[0]+nb[0]*e-dx,B_[1]+nb[1]*e-dz),(A_[0]+na[0]*e+dx,A_[1]+na[1]*e+dz)];pp=lambda u,d:p+x*u[0]+Z*u[1]+nn*d;ce=(sum(u[0] for u in q)/4,sum(u[1] for u in q)/4)
                D_=[s.v(pp(u,-.14)) for u in q];E_=[s.v(pp(u,sa-.035)) for u in q];F_=[s.v(pp((lerp(u[0],ce[0],.11),lerp(u[1],ce[1],.11)),sa)) for u in q];ou=r.random();uvq=[(ou+u[0]/2,u[1]/2) for u in q]
                for j in range(4):
                    k=(j+1)%4;s.f((D_[j],D_[k],E_[k],E_[j]),[(uvq[j][0],uvq[j][1]),(uvq[k][0],uvq[k][1]),(uvq[k][0]+.08,uvq[k][1]),(uvq[j][0]+.08,uvq[j][1])],c,rd,tt*(.7 if j==0 else .95));s.f((E_[j],E_[k],F_[k],F_[j]),[uvq[j],uvq[k],uvq[k],uvq[j]],c,rd,tt)
                s.f(F_,uvq,c,rd,tt)
            # pentures en fer noir, terminées en crochet, et heurtoir
            for z in(.20,.44):
                z=z*h;sg=1;pts=[p+x*sg*(w*.96)+Z*z,p+x*sg*w*.35+Z*(z+.01),p-x*sg*w*.35+Z*(z-.01),p-x*sg*w*.62+Z*(z+.07),p-x*sg*w*.52+Z*(z+.16)];s.tube([q+nn*.075 for q in pts],[.05,.045,.036,.028,.012],OR,3,up=nn,ell=.6,t=.34,cap=False)
            q=p+nn*.12-x*w*.55+Z*h*.33;s.tube([q+x*.10*math.cos(a)+Z*.10*math.sin(a) for a in np.linspace(-1.0,4.2,7)],.022,OR,3,up=nn,t=.8,cap=False)
            s.nappe(lambda u,v:p+x*lerp(-1,1,u)*(w+.7)*(1-.12*(v>0)) +nn*((.02+1.15*math.sqrt(max(0,1-(2*u-1)**2*.75)))*(1 if v<.99 else (0)))+Vec((0,0,(-1.0,.14,.17)[int(round(v*2))])),8,2,PAV,ref=p-Vec((0,0,3)))
    def caillou(s,c,sz,lay=BAS,sub=1,seed=0,t=1.,cut=9,bruit=.14):
        V,F=ico(sub);r=random.Random(seed);pl=[(Vec((r.gauss(0,1),r.gauss(0,1),r.gauss(0,1))).normalized(),r.uniform(.62,1)) for _ in range(cut)];o=Vec((r.uniform(0,50),r.uniform(0,50),r.uniform(0,50)));P=[]
        for v in V:
            v=Vec(v);k=1.
            for n_,d in pl:
                q=v.dot(n_);k=min(k,d/q) if q>d else k
            k*=1+bruit*noise.fractal(v*1.8+o,1.,2.,3);P.append(Vec((c[0]+v.x*k*sz[0],c[1]+v.y*k*sz[1],c[2]+v.z*k*sz[2])))
        I=[s.v(p) for p in P];rnd=r.random()
        for f in F:
            a,b,d=[P[i] for i in f];n=(b-a).cross(d-a);ax=max(range(3),key=lambda k:abs(n[k]));iu,iv=((1,2),(0,2),(0,1))[ax];s.f([I[i] for i in f],[(P[i][iu]/2,P[i][iv]/2) for i in f],lay,rnd,t)
    def objet(s,nom,ang=42,ao=True,dist=3.,force=.62):
        me=bpy.data.meshes.new(nom);me.from_pydata(s.V,[],[f[0] for f in s.F]);me.materials.append(bpy.data.materials.get('V_ville') or bpy.data.materials.new('V_ville'))
        u1=me.uv_layers.new(name='UVMap').data;u2=me.uv_layers.new(name='UV2').data
        for p,(i,uv,c,rnd,t) in zip(me.polygons,s.F):
            for li,q in zip(p.loop_indices,uv):u1[li].uv=q;u2[li].uv=(c,rnd)
        at=me.attributes.new('tint','FLOAT','FACE');at.data.foreach_set('value',[1. if isinstance(f[4],tuple) else f[4] for f in s.F]);o=bpy.data.objects.new(nom,me);bpy.context.scene.collection.objects.link(o)
        import bmesh;bm=bmesh.new();bm.from_mesh(me);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0008);bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=.0005);bm.to_mesh(me);bm.free()
        me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));me.set_sharp_from_angle(angle=math.radians(ang))
        if ao:bake_ao([o],dist=dist,rays=20,strength=force,dirt=.13,lo=.30,floor_dirt=.12,ground=None)
        if ao and any(isinstance(f[4],tuple) for f in s.F):
            # teinte colorée : retrouvée par (couche, hasard)
            T={(f[2],round(f[3],4)):f[4] for f in s.F if isinstance(f[4],tuple)};c=me.color_attributes['Col'].data;w=me.uv_layers['UV2'].data
            for p in me.polygons:
                q=w[p.loop_start].uv;t=T.get((round(q[0]),round(q[1],4)))
                if t:
                    for li in p.loop_indices:a=c[li].color;c[li].color=(a[0]*t[0],a[1]*t[1],a[2]*t[2],1)
        if ao:coulures(o)
        if ao and s.q==0:bords(o)
        return o
def bords(o):
    """version lointaine : alpha des ardoises = 1 - neige au bord des toits (le bourrelet n'est modelé que de près)"""
    me=o.data;w=me.uv_layers['UV2'].data;c=me.color_attributes['Col'].data;E={};A=[p for p in me.polygons if round(w[p.loop_start].uv.x)==ARD]
    for p in A:
        for e in p.edge_keys:E.setdefault(e,[]).append(p)
    B={v for e,l in E.items() if len(l)==1 for v in e if me.vertices[v].co.z<=l[0].center.z+.05}
    for p in A:
        for li,vi in zip(p.loop_indices,p.vertices):
            if vi in B:q=c[li].color;c[li].color=(q[0],q[1],q[2],.0)
def coulures(o,D=3.2):
    """alpha = 1 - ruissellement : fort juste sous un appui, une bague, un balcon, une avancée"""
    from mathutils.bvhtree import BVHTree
    me=o.data;t=BVHTree.FromPolygons([v.co for v in me.vertices],[tuple(p.vertices) for p in me.polygons]);c=me.color_attributes['Col'].data;w=me.uv_layers['UV2'].data;C={};N=me.corner_normals
    for p in me.polygons:
        l=round(w[p.loop_start].uv.x)
        if l not in(BAS,MAR,BOI,MOE,END,PIT) or abs(p.normal.z)>.55:continue
        for li,vi in zip(p.loop_indices,p.vertices):
            n=N[li].vector;k=(vi,round(n.x*2),round(n.y*2));a=C.get(k)
            if a is None:
                a=0.;n=Vec((n.x,n.y,0));n=n.normalized() if n.length>.1 else n
                for d,f in((.07,1.),(.22,.8)):
                    h=t.ray_cast(me.vertices[vi].co+n*d+Vec((0,0,.03)),Vec((0,0,1)),D)
                    if h[0] is not None:a=max(a,f*(1-h[3]/D)**.8)
                C[k]=a
            q=c[li].color;c[li].color=(q[0],q[1],q[2],1-a)
def sortie(nom,objs):
    for o in bpy.data.objects:o.select_set(o in objs)
    for o in objs:
        a=o.data.attributes.get('tint')
        if a:o.data.attributes.remove(a)
    bpy.ops.export_scene.gltf(filepath=OUT+nom+'.glb',use_selection=True,export_format='GLB',export_yup=True,export_apply=False,export_vertex_color='ACTIVE' if 'Col' in objs[0].data.color_attributes else 'NONE',export_all_vertex_colors=False,export_active_vertex_color_when_no_material=True,export_image_format='NONE',export_animations=False)
def liss(L,m=2):
    """Catmull-Rom : m tronçons par segment"""
    P=[Vec(p) for p in L];o=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for j in range(m):t=j/m;o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return o+[P[-1]]
# ------------------------------------------------ formes de la ville
def plan(p=2.,q=.5):return lambda v:pw(1-abs(v)**p,q)          # demi-largeur le long de l'axe ; q=.5 ovale, q=1 amande
def murs(k,hx,hy,z0,z1,c,pl=plan(),fruit=.06,ventre=.03,nu=None,nv=None,t=1.,uv0=None,tf=None,monte=0.):
    """mur plein en ovale ou amande, à fruit"""
    c=MUR.get(c,c)
    nu=nu or k.n(26,13,11);nv=nv or k.n(2,1,1)
    def g(u,w):
        a=u*TAU;v=math.sin(a);d=1 if math.cos(a)>=0 else -1;x=pl(v)*d;e=1+fruit*(1-w)**1.4+ventre*math.sin(w*pi);return (x*hx*e,v*hy*e,lerp(z0,z1+monte*abs(v)**2.6,w))
    k.nappe(g,nu,nv,c,tour=True,t=t,uv0=uv0,tf=tf)
    def pt(v,cote,z):
        """point et normale du mur (v le long de Y, cote ±1)"""
        w=(z-z0)/(z1-z0);e=1+fruit*pw(1-w,1.4)+ventre*math.sin(max(0,min(1,w))*pi);h=.01;x=lambda q:pl(max(-1,min(1,q)))*hx*e*cote;P=Vec((x(v),v*hy*e,z));T=Vec((x(v+h)-x(v-h),2*h*hy*e,0));N=Vec((T.y,-T.x,0)).normalized();N=N if N.dot(Vec((P.x,0,0)))+N.y*v*2>=0 else -N;return P,N
    return pt
def toit(k,hx,hy,ze,zr,pl=plan(2.4,.8),sheer=1.6,c=ARD,bomb=1.75,volute=1.,quille=OR,lattes=4,t=1.,dessous=True,nu=None,nv=None,creux=0.,rq=.17):
    """coque de drakkar retournée le long de Y ; volute : proues enroulées"""
    nu=nu or k.n(10,5,4);nv=nv or k.n(14,7,5)
    zE=lambda v:ze+sheer*.62*abs(v)**2.6;zR=lambda v:zr+sheer*abs(v)**2.8
    def S(x,v):
        q=pw(1-abs(x)**bomb,.80)-creux*math.sin(abs(x)*pi)*.5;return Vec((x*hx*pl(v),v*hy,zE(v)+(zR(v)-zE(v))*q))
    co=lambda w:math.sin((w-.5)*pi)
    k.nappe(lambda u,w:S(lerp(-1,1,u),co(w)),nu,nv,c,ref=lambda p:(0,p.y*.6,ze-3),t=t,uv0=(0,0),lu=2*math.hypot(hx,zr-ze)*1.05)
    if k.q<0:
        k.nappe(lambda u,w:Vec((lerp(-1,1,u)*hx*pl(co(w)),co(w)*hy,zE(co(w)))),1,nv,c,ref=(0,0,ze+99));return S
    if dessous:
        for d in(-1,1):k.nappe(lambda u,w:Vec((d*hx*pl(co(w))*lerp(1,.72,u),co(w)*hy*lerp(1,.86,u),zE(co(w))+.02+.12*u)),1,nv,BOI,ref=lambda p:(0,p.y*.8,ze+99),t=.75)
    m=k.n(14,6);v0=.985;L=[Vec((0,y*hy,zR(y)+.05)) for y in [math.sin(lerp(-1,1,i/m)*pi/2*.985) for i in range(m+1)]]
    if volute>0:
        nn=k.n(8,3)
        def vol(sg):
            o=[];b=L[-1] if sg>0 else L[0];R0=.95*volute
            for i in range(1,nn+1):
                a=i/nn*4.3;r=R0*(1-.62*i/nn);cx=Vec((0,b.y+sg*(.25*volute),b.z+R0));o.append(cx+Vec((0,sg*math.sin(a)*r,-math.cos(a)*r)))
            return o
        L=vol(-1)[::-1]+L+vol(1);N=len(L);R=[rq*volute**.3*lerp(.45,1.15,min(1,min(i,N-1-i)/(nn+1))) for i in range(N)]
    else:R=[rq]*len(L)
    k.tube(L,R,quille,k.n(6,3),up=(1,0,0))
    if k.q and lattes:
        for i in range(lattes):
            v=lerp(-.74,.74,(i+.5)/lattes) if lattes>1 else 0;k.tube([S(x,v)+Vec((0,0,.03)) for x in np.linspace(-1.03,1.03,9)],[.12]*9,BOI,3,up=(0,1,0),t=.9)
        neige_coque(k,S,hy,nv)
        for d in(-1,1):k.tube([S(d,v)+Vec((0,0,0)) for v in np.sin(np.linspace(-1.42,1.42,13))],.09,quille if quille!=OR else BOI,4,t=.95,up=(0,0,1))
    return S
def neige_coque(k,S,hy,nv,T=.20,haut=True):
    """neige d'un toit en coque : manteau épais sur le dos, bord bas inégal ; bourrelet qui déborde de l'avancée ; glaçons dessous"""
    if k.q<1:return
    o=Vec((k.r.uniform(0,40),k.r.uniform(0,40),0));b=lambda a,c_,e=1.:noise.noise(Vec((a*e,c_*e,3.1))+o);h=.004
    def N(x,v):
        v=max(-.965,min(.965,v));a=S(min(1,x+h),v)-S(max(-1,x-h),v);c_=S(x,min(.999,v+h))-S(x,max(-.999,v-h));n=a.cross(c_);n=n if n.z>0 else -n;return n.normalized() if n.length>1e-9 else Vec((0,0,1))
    # la neige ne tient pas sur ce qui est presque droit
    tient=lambda n,a,c_:ss(.16,.40,n.z+.26*b(a*.22,c_*.8+7.))
    m=nv;cos_=lambda w:math.sin((w-.5)*pi)     # mêmes rangs que la toiture, sinon les cordes se croisent en dents de scie
    if haut:
        for d in(-1,1):
            def g(u,w):
                v=cos_(w);x1=.50+.20*b(v*hy*.55,d*5.)+.09*b(v*hy*1.7,d*9.);x=d*lerp(.02,max(.18,x1),(0,.45,.82,1.)[int(round(u*3))]);th=T*(1.1,1.0,.86,-.05)[int(round(u*3))]*(1+.45*b(v*hy*.8,x*4));n=N(x,v);return S(x,v)+n*lerp(-.06,th,tient(n,v*hy,x))
            k.nappe(g,3,m,NEI,ref=lambda p:(0,p.y*.6,p.z-6),rnd=k.r.random())
    for d in(-1,1):
        E=[]
        def f(w):v=cos_(w);t=.15+.20*b(v*hy*.7,d*3.)+.07*b(v*hy*2.1,d*7.);return v,max(-.03,t*(1.15 if t>0 else 1))
        def g(u,w):
            v,t=f(w);j=int(round(u*4));n=N(d*.93,v);t=lerp(-.03,t,tient(n,v*hy,d*2.));e=S(d*1.,v);out=Vec((e.x,e.y-S(0,v*.72).y,0));out=out.normalized() if out.length>1e-6 else Vec((d,0,0))
            return (S(d*(.80+.10*b(v*hy*.45,d*11.)),v)+n*(-.04),S(d*.92,v)+n*t*.95,e+out*(.07+t*.55)+Vec((0,0,t*.75)),e+out*(.10+t*.62)-Vec((0,0,.05+t*.25)),e-out*.10-Vec((0,0,.10)))[j]
        k.nappe(g,4,m,NEI,ref=lambda p:(p.x*.93,p.y*.93,p.z-.05) if False else (0,p.y*.8,p.z-1.2),rnd=k.r.random())
        i=0
        while i<int(hy*1.1):
            w=k.r.uniform(.12,.88);gr=k.r.randint(1,4)
            for z in range(gr):
                v,t=f(min(.92,w+z*.017*8/hy));l=k.r.uniform(.18,.95)*(1.25 if t>.12 else .7)*(1-.18*z);e=S(d*1.,v);n=N(d*.93,v);out=Vec((n.x,n.y,0)).normalized() if abs(n.x)+abs(n.y)>1e-6 else Vec((d,0,0));k.glacon(e+out*(.05+max(0,t)*.4)-Vec((0,0,.07)),l)
            i+=gr
def neige_jupe(k,o,ra,ze,ell=(1,1),n=16,T=.17,monte=.9,pente=.6):
    """bourrelet de neige et glaçons sur le bord bas d'un toit conique ; ra = rayon au bord"""
    if k.q<1:return
    q=Vec((k.r.uniform(0,40),k.r.uniform(0,40),0));b=lambda a,e:noise.noise(Vec((math.cos(a)*e,math.sin(a)*e,2.))+q)
    def g(u,w):
        a=u*TAU;t=max(-.02,T*(1.+1.0*b(a,1.7)+.6*b(a,4.)));l=monte*(1+.9*b(a,2.3)+.4*b(a,5.));r,z=((ra-l,l*pente+.03-.05),(ra-l*.45,l*.45*pente+t*.95),(ra+.02+t*.35,.05+t*.9),(ra+.09+t*.5,-.03-t*.2),(ra-.12,-.05))[int(round(w*4))];return (o[0]+math.cos(a)*r*ell[0],o[1]+math.sin(a)*r*ell[1],ze+z)
    k.nappe(g,n,4,NEI,tour=True,ref=lambda p:(o[0],o[1],p.z-1.5))
    for _ in range(int(ra*2.0)):
        a=k.r.uniform(0,TAU)
        for z in range(k.r.randint(1,3)):aa=a+z*.16/ra;k.glacon((o[0]+math.cos(aa)*(ra-.01)*ell[0],o[1]+math.sin(aa)*(ra-.01)*ell[1],ze-.03),k.r.uniform(.2,.9))
def nervures(k,pt,hx,vs,z0,z1,c=BOI,r=.17,av=.35,t=1.):
    """côtes de navire : montants courbes le long du mur, qui s'écartent sous l'avancée"""
    if k.q<1:return
    for v in vs:
        for d in(-1,1):
            P=[]
            for i in range(5):
                w=i/4;p,n=pt(v,d,lerp(z0,z1,w));P.append(p+n*(.06+av*w**4))
            k.tube(P,[r*lerp(1.3,.8,i/4) for i in range(5)],c,4,t=t,up=(0,1,0))
def cheminee(k,p,h,r=.55,penche=(.6,0),c=BAS,t=1.):
    if k.q<0:return
    p=Vec(p);n=k.n(5,2);P=[p+Vec((penche[0]*math.sin(i/n*pi*.9),penche[1]*math.sin(i/n*pi*.9),h*i/n)) for i in range(n+1)];R=[r*lerp(1.35,.78,min(1,(i/n)*1.3)) for i in range(n+1)]
    if k.q:P+=[P[-1]+Vec((0,0,.12)),P[-1]+Vec((0,0,.5)),P[-1]+Vec((0,0,.5)),P[-1]+Vec((0,0,.1))];R+=[r*1.12,r*1.2,r*.8,r*.7]
    k.tube(P,R,c,k.n(8,4),t=t,up=(0,1,0))
def fleche(k,o,r,z0,h,c=ARD,evase=1.35,n=None,orn=True,ell=(1,1),t=1.,l=6):
    """toit de tour évasé, en écailles, terminé par un anneau brisé"""
    N=k.n(l,3,2);pr=[(r*evase*pw(1-w,1.0)*(1-.44*math.sin(pw(w,.8)*pi))+.05*(1-w)+.02,z0+h*(w**.86)) for w in [i/N for i in range(N+1)]]
    if k.q>0:pr=[(r*.96,z0+.12)]+pr
    elif k.q<0:pr=[(0.001,z0)]+pr
    k.tour(pr,n or k.n(16,8,8),c,o=o,ell=ell,t=t,uv0=(0,0),ref=lambda p:(o[0],o[1],p.z-r*.4 if p.z>z0+.2 else p.z+99))
    if k.q>0:
        e=pr[2] if len(pr)>2 else pr[1];b_=pr[1];neige_jupe(k,o,b_[0],b_[1],ell,n=max(12,int((n or 16)*1.1)),monte=min(1.1,r*.35),pente=min(1.6,(e[1]-b_[1])/max(.1,b_[0]-e[0])))
    if orn and k.q>0:anneau(k,(o[0],o[1],z0+h+.55),.62,.09,n=9,m=4)
    elif orn and k.q==0:k.tube([(o[0],o[1],z0+h-.3),(o[0],o[1],z0+h+1.1)],[.12,.02],OR,3)
def anneau(k,p,R,r,c=OR,n=20,m=6,a0=.6,trou=1.1,axe='y',t=1.,plat=1.,az=0.):
    """anneau brisé dressé : un manque, bouts effilés"""
    p=Vec(p);L=[]
    for i in range(n+1):
        a=pi/2+a0+trou/2+(TAU-trou)*i/n;x,z=math.cos(a)*R,math.sin(a)*R;L.append(p+Vec((x*math.cos(az),x*math.sin(az),z)))
    k.tube(L,[r*(.35+.65*min(1,min(i,n-i)/(n*.16))) for i in range(n+1)],c,m,t=t,up=(math.sin(az),-math.cos(az),0),ell=plat)
def balcon(k,o,r0,r1,z,a0,a1,c=MAR,garde=OR,h=1.0,n=None,ell=(1,1),t=1.,ep=.35):
    """balcon courbe : dalle en croissant, console, garde-corps"""
    n=n or k.n(10,4,3);m=(a0+a1)/2
    lar=lambda u:lerp(r0,r1,pw(math.sin(u*pi),.55));P=lambda r,a,zz:(o[0]+math.cos(a)*r*ell[0],o[1]+math.sin(a)*r*ell[1],zz)
    nq=4 if k.q>=0 else 2;ZZ=(z,z,z-ep*.5,z-ep,z-ep-(r1-r0)*.8) if k.q>=0 else (z,z,z-ep-(r1-r0)*.7);RR=(lambda r:(r0-.3,r,r+.06,r-.25*(r-r0),r0-.1)) if k.q>=0 else (lambda r:(r0-.3,r,r0-.1))
    def g(u,v):
        a=lerp(a0,a1,u);r=lar(u);i=int(round(v*nq));return P(RR(r)[i],a,ZZ[i])
    k.nappe(g,n,nq,c,t=t,ref=lambda p:(o[0]+(p.x-o[0])*.75,o[1]+(p.y-o[1])*.75,z-.25-ep*.5))
    if k.q>0 and garde is not None:
        A=[lerp(a0,a1,i/n) for i in range(n+1)];k.tube([P(lar(i/n)-.10,A[i],z+h) for i in range(n+1)],.065,garde,4)
        for i in range(1,n):k.tube([P(lar(i/n)-.10,A[i],z-.02),P(lar(i/n)-.02,A[i],z+h*.5),P(lar(i/n)-.10,A[i],z+h)],.045,garde,3,cap=False)
