"""Ile du Cimetiere des Cloches : terrain + mise en page. Repere Blender (y = nord = -Z Godot)."""
import sys
from lib import *
from scipy.spatial import Delaunay,cKDTree
def smooth(P,n=14):
    P=np.array(P,float);Q=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(n):t=k/n;Q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    Q.append(P[-1]);return np.array(Q)
C=(0,-48,4.)
SUD=[(0,-180,22),(-8,-158,20.5),(-20,-132,15.5),(-16,-104,9),(-4,-76,5.5),C]
NORD=[C,(14,-18,5),(16,12,7.5),(2,42,11.5),(-8,68,15.5),(0,92,20),(0,112,25.5),(0,126,28)]
OUEST=[C,(-34,-44,5),(-66,-30,8),(-94,-8,11.5),(-122,8,14),(-134,36,16),(-124,66,17.5),(-104,92,20),(-78,108,20.5),(-44,108,20),(0,92,20)]
EST=[C,(30,-54,6),(62,-46,9),(90,-26,12),(118,-6,15),(132,24,17),(122,54,18.5),(92,78,19.5),(52,90,20),(0,92,20)]
PATH=[smooth(p) for p in(SUD,NORD,OUEST,EST)];PA=np.vstack(PATH);TR=cKDTree(PA[:,:2])
Z=[(0,-180,17,22),(0,-48,15,4),(0,152,29,28),(-122,8,17,14),(122,4,21,15.5),(-98,98,20,20),(0,92,10,20),(0,112,9.5,25.4)]  # x,y,rayon,h : zones aplanies
HILL=[(-60,-95,38,17),(66,-108,42,19),(-160,-40,40,15),(150,-60,38,17),(-60,30,34,17),(62,22,34,18),(-170,85,38,16),(168,84,40,17),(-52,152,30,22),(56,150,32,24),(0,196,40,20),(-110,-120,40,12),(118,-130,34,13),(-55,68,20,9),(60,60,18,7)]
def fbm(x,y,f,o=4,s=0.):return noise.fractal(Vector((x*f,y*f,s)),1.,2.,o)
def rim(a):  # contour dechiquete, promontoires au nord et au sud
    p=Vector((math.cos(a)*1.5,math.sin(a)*1.5,5));w=lambda c:abs((a-c+math.pi)%TAU-math.pi)
    return 203+27*noise.fractal(p,1.,2.,3)+7*noise.noise(p*4.2)+3*noise.noise(p*11)+16*math.exp(-(w(math.pi/2)/.3)**2)+12*math.exp(-(w(-math.pi/2)/.18)**2)-24*math.exp(-(w(.55)/.13)**2)-20*math.exp(-(w(3.75)/.15)**2)
def ss(t):t=min(1,max(0,t));return t*t*(3-2*t)
def H(x,y):
    h=7+3.2*fbm(x,y,.012)+.9*fbm(x,y,.05,3,4)
    for a,b,r,k in HILL:
        d=math.hypot(x-a,y-b)/r*(1+.18*noise.noise(Vector((x*.03,y*.03,a))))
        if d<1:
            q=(1-d*d)**1.35*k*1.45+(1.6*noise.noise(Vector((x*.09,y*.09,b)))+2.4*(.45-abs(noise.noise(Vector((x*.13,y*.13,a))))))*(1-d);st=5.2;s=max(0,q)/st;f=s-math.floor(s);h+=q*.22+.78*st*(math.floor(s)+ss(f*2.6-.8)) # gradins rocheux abrupts
    d,i=TR.query((x,y));ph_=PA[i,2];h=h+(ph_-h)*(1-ss((d-3.6)/12))
    for a,b,r,k in Z:
        d=math.hypot(x-a,y-b);h=h+(k-h)*(1-ss((d-r)/14))
    if math.hypot(x,y-152)<23.6:h-=.3
    a=math.atan2(y,x);e=rim(a)-math.hypot(x,y)
    if e<16:h-=(1-ss(e/16))*(3.5+2*noise.noise(Vector((x*.06,y*.06,9))))
    return h
def grad(x,y,e=.7):return math.hypot(H(x+e,y)-H(x-e,y),H(x,y+e)-H(x,y-e))/(2*e)
def ndist(x,y):return TR.query((x,y))[0]
def terrain():
    NR=420;R_=[(rim(TAU*i/NR)*math.cos(TAU*i/NR),rim(TAU*i/NR)*math.sin(TAU*i/NR)) for i in range(NR)]
    r=np.random.default_rng(4);pts=list(R_);s=2.55
    for j in range(-90,91):
        for i in range(-90,91):
            x,y=(i+.5*(j%2))*s,j*s*.866
            if math.hypot(x,y)<rim(math.atan2(y,x))-1.7:pts.append((x+r.uniform(-.35,.35),y+r.uniform(-.35,.35)))
    P=np.array(pts);T=Delaunay(P).simplices;ce=P[T].mean(1);ok=[math.hypot(*c)<rim(math.atan2(c[1],c[0])) for c in ce];T=T[ok]
    a,b,c=P[T[:,0]],P[T[:,1]],P[T[:,2]];fl=((b[:,0]-a[:,0])*(c[:,1]-a[:,1])-(b[:,1]-a[:,1])*(c[:,0]-a[:,0]))<0;T[fl]=T[fl][:,::-1]
    V=[(x,y,H(x,y)) for x,y in P];F=[tuple(int(k) for k in t) for t in T];nt=len(V)
    # falaise et dessous
    M=20;U=[(x,y) for x,y in P]
    for j in range(1,M+1):
        v=j/M
        for i in range(NR):
            an=TAU*i/NR;ca,sa=math.cos(an),math.sin(an);R0=rim(an);z0=V[i][2];dep=92+42*noise.noise(Vector((ca*2.2,sa*2.2,2)))*(1-v)
            k=(1-v)**.62*(1+.0)+0;zz=z0-dep*(v**1.15)*(1+.0) ;q=R0*(.06+.94*k) if j<M else 6
            rg=1-abs(noise.noise(Vector((ca*9,sa*9,v*1.4))))*2.2;st=noise.noise(Vector((zz*.16,ca*3,sa*3)));l2=noise.fractal(Vector((ca*3.1*(1-v*.5),sa*3.1*(1-v*.5),v*2.6+7)),1.,2.,3);q*=1+(.10*rg+.05*st+.26*l2)*min(1,v*5)*(1-.5*v)
            # relief pris sur la position (et non sur l'angle) : aucun pli quand les rangs convergent vers la pointe
            X,Y=q*ca,q*sa;w=min(1,v*3.2);rd=lambda f,o:max(0,1-2.1*abs(noise.noise(Vector((X*f,Y*f,o)))))
            zz-=w*(30*rd(.017,1.5)**2+11*rd(.043,4.5)**1.5+4*noise.noise(Vector((X*.11,Y*.11,8))))-w*10
            sc=1+w*.10*noise.noise(Vector((X*.03,Y*.03,zz*.09)));q*=sc
            if j==1:q=R0*(1.0+.012*rg);zz=z0-5.5
            V.append((q*ca,q*sa,zz));U.append((0,0))
    for j in range(M):
        o0=0 if j==0 else nt+(j-1)*NR;o1=nt+j*NR
        for i in range(NR):F.append((o0+i,o1+i,o1+(i+1)%NR,o0+(i+1)%NR))
    n=len(V);V.append((0,0,sum(V[nt+(M-1)*NR+i][2] for i in range(NR))/NR-1.5));U.append((0,-125))
    for i in range(NR):F.append((nt+(M-1)*NR+i,n,nt+(M-1)*NR+(i+1)%NR))
    print('sommets',len(V),'tris',sum(len(f)-2 for f in F),flush=True);np.savez('/opt/tk/ph/ile.npz',V=np.array(V),T=T,nt=nt,NR=NR,M=M,U=np.array(U));json.dump(F,open('/opt/tk/ph/ile_F.json','w'))
# ---------------- mise en page ----------------
_t=[]
def sol(x,y):  # hauteur du maillage reel
    if not _t:d=np.load('/opt/tk/ph/ile.npz');_t.append(BVHTree.FromPolygons([tuple(v) for v in d['V'][:int(d['nt'])]],[tuple(map(int,q)) for q in d['T']]))
    h=_t[0].ray_cast(Vector((x,y,200)),Vector((0,0,-1)));return h[0].z if h[0] is not None else H(x,y)
def pose(pr):
    """enfonce chaque objet jusqu'a ce que sa base touche le maillage reel (les objets suspendus sont ignores)"""
    B={};n=0;big=[]
    for p in pr:
        a=p['a']
        if a in('arene_sol','anneau_geant','pont_chaine','ph_buste'):continue
        if a not in B:
            reset();f='tombe' if a.startswith('tombe') else a;bpy.ops.import_scene.gltf(filepath=OUT+f+'.glb');L=[]
            for o in bpy.data.objects:
                if o.type=='MESH' and (f!='tombe' or o.name.split('.')[0].lower()==a):
                    v=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',v);m=np.array(o.matrix_world);L.append(v.reshape(-1,3)@m[:3,:3].T+m[:3,3])
            B[a]=np.vstack(L)
        x,y,z=p['p'][0],-p['p'][2],p['p'][1]
        if z-sol(x,y)>3:continue
        t=math.radians(p['r']);u=math.radians(p.get('rx',0));ct,st,cu,su=math.cos(t),math.sin(t),math.cos(u),math.sin(u)
        M=np.array([[ct,-st,0],[st,ct,0],[0,0,1]])@np.array([[1,0,0],[0,cu,-su],[0,su,cu]])*p['s'];W=B[a]@M.T+np.array((x,y,z));zm=W[:,2].min();h=np.ptp(W[:,2]);b=W[W[:,2]<max(zm+.05*h+.04,min(z+.05,zm+.35*h))]
        if len(b)>160:b=b[::len(b)//160+1]
        g=np.array([q[2]-sol(q[0],q[1]) for q in b]);e=float(np.percentile(g,88))
        if e>.02:p['p'][1]=round(p['p'][1]-e-.03,3);n+=1;big+=[(round(e,2),a,round(x),round(y))] if e>.9 else []
    print('objets recales :',n,'dont >0,9 m :',sorted(big,reverse=True)[:25],flush=True)
def layout():
    r=random.Random(12);pr=[];occ=[]
    def put(a,x,y,rot=0,s=1.,dz=0.,rad=None,rx=None):
        z=H(x,y)+dz
        if a.startswith('ph_falaise') or a in('ph_rochers_set','ph_rocher_a','ph_rocher_b'):  # cale contre la pente, base sur le point le plus bas de l'emprise
            gx,gy=H(x+1,y)-H(x-1,y),H(x,y+1)-H(x,y-1)
            if math.hypot(gx,gy)>.25:rot=math.degrees(math.atan2(-gx,gy))+(0 if a!='ph_falaise_a' else 0)
            t=math.radians(rot);hw={'ph_falaise_a':8.5,'ph_falaise_c':2.2,'ph_falaise_b':1.2,'ph_rochers_set':3.4}.get(a,1.1)*s;hd={'ph_falaise_a':2.6,'ph_falaise_c':1.5,'ph_falaise_b':.9,'ph_rochers_set':2.8}.get(a,.8)*s
            z=min(H(x+math.cos(t)*u*hw-math.sin(t)*v*hd,y+math.sin(t)*u*hw+math.cos(t)*v*hd) for u in(-1,-.5,0,.5,1) for v in(-1,0,1))-.25*s
        d={'a':a,'p':gd((x,y,z)),'r':round(rot%360,1),'s':round(s,3)}
        if rx:d['rx']=rx
        pr.append(d);occ.append((x,y,rad if rad is not None else RAD.get(a,1.)*s))
    RAD={'cloche_grande':4.6,'cloche_fendue':5,'cloche_enterree':5,'cloche_petite':.9,'tour_ruine':7,'arche':1.5,'pilier':1.3,'pilier_brise':2.4,'mur_ruine':3.4,'escalier':3.4,'tombe_1':.9,'tombe_2':.9,'tombe_3':1.4,'lampadaire_or':.8,'ph_rocher_a':1.4,'ph_rocher_b':1.7,'ph_rocher_c':.8,'ph_falaise_a':8,'ph_falaise_b':1.6,'ph_falaise_c':2.8,'ph_statue':1,'ph_arbre_couche':1.8,'ph_arbre_mort':.4,'ph_souche':.9,'ph_buste':.2,'ph_rochers_set':4}
    free=lambda x,y,q,path=3.4:ndist(x,y)>path+q*.8 and all(math.hypot(x-a,y-b)>q+c for a,b,c in occ) and math.hypot(x,y)<rim(math.atan2(y,x))-6
    def face(x,y,tx,ty):return math.degrees(math.atan2(-(tx-x),-(ty-y))*1.)+180  # +Z local (face avant) tourne vers la cible -> rot Y Godot
    def rotto(x,y,tx,ty):
        dx,dz=tx-x,-(ty-y);return math.degrees(math.atan2(dx,dz))
    # 1. arrivee : terrasse, deux piliers cadrent l'arene, statue brisee
    for sx,a in((-1,'pilier'),(1,'pilier_brise')):put(a,sx*7.5,-158.5,0,1.)
    put('mur_ruine',-14,-186,rotto(-14,-186,0,-178),1.);put('mur_ruine',14.5,-184,rotto(14.5,-184,0,-178),1.);put('ph_statue',12.5,-170,rotto(12.5,-170,0,-175),2.1);put('cloche_petite',-11,-168,20,1.4,-.35,rx=24);put('pont_chaine',0,-206,180,1.,-.6,2)
    # 2. grande cloche enterree au centre : repere du carrefour
    put('cloche_enterree',-1,-40,30,1.55,0,8);put('cloche_petite',10,-57,0,1.2,-.3,rx=-18)
    for x,y in((-13,-58),(13,-38),(-14,-36)):put('lampadaire_or',x,y,rotto(x,y,0,-48)-90)
    for i in range(7):
        a=math.radians(200+i*23);x,y=16.5*math.cos(a),-48+16.5*math.sin(a)
        if free(x,y,1.2,2.5):put('tombe_%d'%(i%3+1),x,y,rotto(x,y,0,-48))
    # 3. Le Clocher Couche (ouest)
    put('tour_ruine',-124,14,-20,1.05,-.25,7);put('cloche_fendue',-112,2,35,.95,-.3);put('escalier',-131.5,2.5,140,1.,-.4);put('mur_ruine',-137,18,rotto(-137,18,-124,8),1.1);put('mur_ruine',-118,26,rotto(-118,26,-124,10)+12,1.)
    for x,y,a in((-108,14,'pilier_brise'),(-128,-7,'pilier_brise'),(-136,-2,'ph_arbre_mort')):put(a,x,y,r.uniform(0,360),1. if a[0:2]!='ph' else 2.6)
    # 4. La Nef des Murmures (est) : enfilade d'arches vers une cloche suspendue
    for i in range(5):
        y=-14+i*8.5;x=122+math.sin(i*.4)*.8
        if i!=3:put('arche',x,y,0,1.12,-.1,0);occ+=[(x-4.7,y,1.3),(x+4.7,y,1.3)];put('cloche_petite',x,y,0,.95,7.35,0) if i in(0,2,4) else None
        else:put('pilier_brise',x-5,y,20);put('mur_ruine',x+6.5,y+1,95,.8)
    put('cloche_grande',123.5,33,12,.8,-.2);put('ph_statue',111,-2,90,2.);put('ph_statue',134,3,-90,2.);put('lampadaire_or',115.5,-17,0);put('lampadaire_or',129,-17,180)
    # 5. Le Jardin des Muettes (nord-ouest) : tombes en cercles, buste geant tombe
    put('ph_buste',-98,100,rotto(-98,100,-80,84),14.,-3.4,3.6,rx=-38)
    for R0,n in((9,9),(13.5,14),(18,17)):
        for i in range(n):
            a=TAU*(i+.35*(R0>10))/n+r.uniform(-.06,.06);x,y=-98+R0*math.cos(a),100+R0*math.sin(a)
            if ndist(x,y)>3. and r.random()<.86 and free(x,y,.7,2.2):put('tombe_%d'%r.choice((1,1,2,2,3)),x,y,rotto(x,y,-98,100)+r.uniform(-8,8),r.uniform(.9,1.25),-.05)
    for a in(40,150,265):x,y=-98+21*math.cos(math.radians(a)),100+21*math.sin(math.radians(a));put('ph_arbre_mort',x,y,r.uniform(0,360),r.uniform(2.4,3.2))
    put('cloche_petite',-86,113,0,2.,-.5,rx=30)
    # 6. montee vers l'arene : arches et piliers jumeaux
    put('arche',0,113,0,1.35,-.15,0);occ+=[(-5.8,113,1.5),(5.8,113,1.5)];put('cloche_petite',0,113,0,1.15,8.9,0)
    for i,y in enumerate((78,97,105,121)):
        for sx in(-1,1):
            x=sx*(6.4+(.8 if i==0 else 0))+(-6 if y==78 else 0);put(['lampadaire_or','pilier','pilier_brise','lampadaire_or'][i] if sx>0 or i!=2 else 'pilier',x,y,0 if sx<0 else 180)
    # 7. arene : couronne de cloches et piliers, ouverte au sud
    for i in range(12):
        a=math.radians(-90+(i+.5)*30);x,y=30.5*math.cos(a),152+30.5*math.sin(a);d=abs(((math.degrees(a)+90+180)%360)-180)
        if d<20:put('lampadaire_or',x,y,rotto(x,y,0,152)-90,1.15);continue
        t=('pilier','mur_ruine','cloche_fendue','pilier','pilier_brise')[i%5];put(t,x,y,rotto(x,y,0,152)+(0 if t!='cloche_fendue' else 60),1.15 if t[0]=='p' else (.75 if 'cloche' in t else 1.05),-.15)
    for a,s in((58,1.45),(122,1.45)):x,y=39.5*math.cos(math.radians(a)),152+39.5*math.sin(math.radians(a));put('cloche_grande',x,y,a*3,s*.8,-.4)
    put('arene_sol',0,152,0,1.,.3,0);put('anneau_geant',0,197,0,1.,-3.5,12);put('cloche_grande',0,197,0,1.7,16.3,0)
    # 8. jalons du sentier : balises toutes les ~28 m en quinconce
    for k,p in enumerate(PATH):
        L=np.r_[0,np.cumsum(np.hypot(*np.diff(p[:,:2],axis=0).T))];q=20
        while q<L[-1]-16:
            i=int(np.searchsorted(L,q));t=p[min(i+1,len(p)-1)]-p[i-1];n=np.array((-t[1],t[0]))/math.hypot(t[0],t[1]);sg=1 if int(q/28)%2 else -1;x,y=p[i,:2]+n*sg*4.1
            if all(math.hypot(x-a,y-b)>c+1.4 for a,b,c in occ):put('lampadaire_or',x,y,math.degrees(math.atan2(-n[1]*sg,-n[0]*sg)))
            elif free(*(p[i,:2]-n*sg*4.1),.8,2.6):put('lampadaire_or',*(p[i,:2]-n*sg*4.1),math.degrees(math.atan2(n[1]*sg,n[0]*sg)))
            q+=28
    # 9. cloches tombees, reperes a mi-distance
    for a,x,y,rot,s,dz in(('cloche_grande',-62,-62,10,.7,-.3),('cloche_enterree',58,-72,200,1.,0),('cloche_fendue',52,-22,300,1.,-.3),('cloche_enterree',-88,42,80,.9,0),('cloche_fendue',84,52,120,.85,-.3),('cloche_grande',-30,20,0,.55,-.3),('cloche_enterree',30,60,20,.8,0),('cloche_grande',158,30,0,.9,-.4),('cloche_fendue',-158,-20,200,.9,-.3),('cloche_enterree',30,-128,150,.75,0),('cloche_grande',-44,-148,0,.6,-.3)):
        E=lambda X,Y:(lambda h:max(h)-min(h))([H(X+5*s*math.cos(k*TAU/8),Y+5*s*math.sin(k*TAU/8)) for k in range(8)]+[H(X,Y)])
        c=[(E(x+d*math.cos(t),y+d*math.sin(t))+.06*d,x+d*math.cos(t),y+d*math.sin(t)) for d in(0,5,10,15,20,26,32) for t in np.linspace(0,TAU,12,endpoint=False)]
        c=[q for q in c if ndist(q[1],q[2])>7 and all(math.hypot(q[1]-u,q[2]-v)>w+4 for u,v,w in occ)]
        if c:_,x,y=min(c);put(a,x,y,rot,s,dz)
    # ruines eparses groupees
    for gx,gy in((38,-90),(-52,-10),(84,18),(-150,52),(60,110),(-40,132),(96,-78),(-96,-72),(146,58),(-20,60)):
        for i in range(5):
            x,y=gx+r.gauss(0,6),gy+r.gauss(0,6);a=r.choice(('pilier_brise','mur_ruine','tombe_1','tombe_2','pilier','tombe_3'))
            if grad(x,y)<.35 and free(x,y,RAD[a]):put(a,x,y,rotto(x,y,gx,gy)+r.uniform(-15,15),r.uniform(.85,1.1),-.12)
    # 10. rochers : pentes fortes et bord, en grappes (gros -> petits)
    for i in range(5200):
        a=r.uniform(0,TAU);R_=math.sqrt(r.random())*206;x,y=R_*math.cos(a),R_*math.sin(a);e=rim(a)-R_
        if e<7:continue
        g=grad(x,y);w=(g>.5)*.5+(e<16)*.16
        if r.random()>w or len(pr)>470:continue
        big=r.random()<.22;n=r.choice(('ph_falaise_c','ph_falaise_b','ph_rochers_set')) if big else r.choice(('ph_rocher_a','ph_rocher_b','ph_rocher_b'));s=r.uniform(1.1,2.2) if big else r.uniform(1.,2.4)
        if not free(x,y,RAD[n]*s*.7,4.):continue
        put(n,x,y,r.uniform(0,360),s,-.35*s)
        for _ in range(r.randint(1,3)):
            q=r.uniform(0,TAU);d=RAD[n]*s+r.uniform(.3,1.6);X,Y=x+d*math.cos(q),y+d*math.sin(q)
            if ndist(X,Y)>3.6 and math.hypot(X,Y)<rim(math.atan2(Y,X))-4:put('ph_rocher_c',X,Y,r.uniform(0,360),r.uniform(.7,1.6),-.1)
    for x,y,rot,s in((-38,-112,60,1.),(44,-122,-60,1.05),(-76,20,100,.9),(80,36,-80,.95),(-34,146,70,.85),(37,143,-65,.9)):
        put('ph_falaise_a',x,y,rot,s,-1.4,0)
    for i in range(400):
        a=r.uniform(0,TAU);R_=r.uniform(30,195);x,y=R_*math.cos(a),R_*math.sin(a)
        if noise.noise(Vector((x*.02,y*.02,30)))>.12 and grad(x,y)<.4 and free(x,y,1.2) and sum(q['a'].startswith('ph_arbre') or q['a']=='ph_souche' for q in pr)<34:
            n=r.choice(('ph_arbre_mort','ph_arbre_mort','ph_arbre_couche','ph_souche'));put(n,x,y,r.uniform(0,360),r.uniform(2.2,3.6) if n=='ph_arbre_mort' else r.uniform(.9,1.5),-.12)
    P=lambda x,y,d=0:gd((x,y,H(x,y)+d))
    poi={'arrivee':P(0,-178),'arrivee_regard':P(0,152),'arene':P(0,152,.3),'arene_rayon':27,'arene_entree':P(0,126),'boss':P(0,162,.3),
     'lieux':[{'nom':'Le Clocher Couché','p':P(-117,8),'rayon':20},{'nom':'La Nef des Murmures','p':P(122,-20),'rayon':26},{'nom':'Le Jardin des Muettes','p':P(-94,90),'rayon':22}],
     'souvenirs':[P(*q) for q in((-124,14.5),(128,29),(-104,101),(6,-190),(-160,60),(160,72),(-48,-112),(46,152))],
     'defis':[P(*q) for q in((-46,-52),(66,-42),(-128,58),(108,66),(16,14))],
     'camps':[{'p':P(-14,-108),'n':2},{'p':P(14,-14),'n':3},{'p':P(-80,-20),'n':3},{'p':P(-112,14),'n':4},{'p':P(84,-32),'n':3},{'p':P(122,16),'n':4},{'p':P(-86,102),'n':4},{'p':P(-2,64),'n':3},{'p':P(58,88),'n':3},{'p':P(0,100),'n':3}],
     'sentiers':[[gd(q) for q in p[::4]] for p in PATH],'ancrage_pont_suivant':P(-190,40)}
    # herbe : prairies en nappes, bords de sentier, jamais sur le chemin ni les pentes
    G=[];tr=cKDTree(np.array([(a,b) for a,b,_ in occ]));Rr=np.array([c for *_,c in occ])
    while len(G)<5200:
        if r.random()<.5:i=r.randrange(len(PA));q=r.uniform(0,TAU);d=3.6+abs(r.gauss(0,9));x,y=PA[i,0]+d*math.cos(q),PA[i,1]+d*math.sin(q)
        else:a=r.uniform(0,TAU);R_=math.sqrt(r.random())*200;x,y=R_*math.cos(a),R_*math.sin(a)
        if ndist(x,y)<3.3+r.random()*1. or math.hypot(x,y)>rim(math.atan2(y,x))-5 or math.hypot(x,y-152)<27 or math.hypot(x,y+180)<9:continue
        if noise.noise(Vector((x*.045,y*.045,50)))+r.uniform(-.25,.25)<-.05 or grad(x,y)>.45:continue
        d,j=tr.query((x,y),k=3)
        if any(dd<Rr[jj]*.8 for dd,jj in zip(d,j)):continue
        for _ in range(r.randint(1,3)):X,Y=x+r.gauss(0,.7),y+r.gauss(0,.7);G.append([*gd((X,Y,sol(X,Y)-.05)),round(r.uniform(.75,1.5),2)])
    pose(pr)
    json.dump({'props':pr,'poi':poi,'herbe':G},open(OUT+'ile_layout.json','w'),ensure_ascii=False,separators=(',',':'));np.save('/opt/tk/ph/occ.npy',np.array(occ))
    from collections import Counter;print(len(pr),'props',len(G),'herbes',Counter(p['a'] for p in pr))
def build():
    d=np.load('/opt/tk/ph/ile.npz');V=d['V'];nt=int(d['nt']);NR=int(d['NR']);U=d['U'];F=json.load(open('/opt/tk/ph/ile_F.json'));reset();nT=len(d['T'])
    # normales globales (haut lisse ; falaise lissee a part pour garder l'arete)
    me=bpy.data.meshes.new('g');me.from_pydata(V.tolist(),[],F);N=np.empty(len(V)*3);me.vertex_normals.foreach_get('vector',N);N=N.reshape(-1,3).copy()
    mt=bpy.data.meshes.new('h');mt.from_pydata(V[:nt].tolist(),[],F[:nT]);NT=np.empty(nt*3);mt.vertex_normals.foreach_get('vector',NT);NT=NT.reshape(-1,3).copy()
    t=BVHTree.FromPolygons([tuple(v) for v in V],F);r=np.random.default_rng(2);D=r.normal(size=(26,3));D/=np.linalg.norm(D,axis=1)[:,None];D=[Vector(x) for x in D];occ=np.load('/opt/tk/ph/occ.npy');ot=cKDTree(occ[:,:2])
    col=np.ones((len(V),4),np.float32)
    for i,v in enumerate(V):
        n=Vector(NT[i] if i<nt else N[i]);p=Vector(v)+n*.25;s=w=0
        for x in D:
            k=x.dot(n)
            if k<0:x=-x;k=-k
            h=t.ray_cast(p,x,14);w+=k;s+=k*(1-h[3]/14) if h[0] is not None else 0
        ao=1-.95*s/w;x,y=v[0],v[1]
        if i<nt:
            for q in ot.query_ball_point((x,y),9):R_=occ[q,2];dd=math.hypot(x-occ[q,0],y-occ[q,1]);ao*=1-.42*math.exp(-max(0,dd-R_*.7)/1.3) if R_>.3 else 1
            nz=NT[i][2];pd=ndist(x,y)+1.3*noise.noise(Vector((x*.35,y*.35,0)))+.9*noise.noise(Vector((x*1.1,y*1.1,4)));path=1-ss((pd-2.1)/1.9)
            for a,b,R_ in((0,152,27.5),(0,-180,10),(122,10,0)):
                if R_:q=math.hypot(x-a,y-b)+3*noise.noise(Vector((x*.2,y*.2,7)));path=max(path,1-ss((q-R_+2)/4))
            e=rim(math.atan2(y,x))-math.hypot(x,y);cl=ss((.85-nz+.10*noise.noise(Vector((x*.3,y*.3,2))))/.16);cl=max(cl,1-ss((e-1.5+3*noise.noise(Vector((x*.1,y*.1,3))))/5));col[i]=(max(.25,ao),path*(1-cl),cl,min(1,max(0,.5+.75*noise.fractal(Vector((x*.018,y*.018,21)),1.,2.,3)+.25*noise.noise(Vector((x*.11,y*.11,8))))))
        else:col[i,:3]=(max(.22,ao*(1-.25*(noise.noise(Vector(v)*.05)*.5+.5))),0,1)
    ks={}
    for k,f in enumerate(F):c=V[list(f)].mean(0);tx=min(3,max(0,int((c[0]+225)/112.5)));ty=min(3,max(0,int((c[1]+225)/112.5)));ks.setdefault((tx,ty,k>=nT),[]).append(f)
    tiles={}
    for (tx,ty,under),fs in ks.items():tiles.setdefault((tx,ty),[]).append((under,fs))
    obs=[]
    for (tx,ty),g in sorted(tiles.items()):
        VV=[];FF=[];NN=[];CC=[];UU=[]
        for under,fs in g:
            mp={}
            for f in fs:
                q=[];ax=0
                if under:a_,b_,c_=(Vector(V[k]) for k in f[:3]);nn=(b_-a_).cross(c_-a_);ax=1+max(range(3),key=lambda k:abs(nn[k])*(1.25 if k==2 else 1))
                for i in f:
                    ky=(i,ax)
                    if ky not in mp:mp[ky]=len(VV);VV.append(tuple(V[i]));NN.append(tuple(N[i]) if under else tuple(NT[i]));CC.append(col[i] if not(under and i<nt) else np.array([col[i][0],0,1,1]));UU.append([(V[i][0],V[i][1]),(V[i][1],V[i][2]),(V[i][0],V[i][2]),(V[i][0],V[i][1])][ax])
                    q.append(mp[ky])
                FF.append(tuple(q))
        m=bpy.data.meshes.new(f'Tuile_{tx}{ty}');m.from_pydata(VV,[],FF);m.materials.append(mat('M_terrain'));uv=m.uv_layers.new(name='UVMap').data;c=m.color_attributes.new('Col','FLOAT_COLOR','CORNER')
        for p in m.polygons:
            p.use_smooth=True
            for li,i in zip(p.loop_indices,p.vertices):uv[li].uv=UU[i];c.data[li].color=CC[i]
        m.normals_split_custom_set_from_vertices(NN);m.color_attributes.active_color=c;o=bpy.data.objects.new(m.name,m);bpy.context.scene.collection.objects.link(o);obs.append(o)
    export('ile',obs)
    reset();m=bpy.data.meshes.new('Col');m.from_pydata(V[:nt].tolist(),[],F[:nT]);o=bpy.data.objects.new('Col',m);bpy.context.scene.collection.objects.link(o);m.materials.append(mat('M_col'));export('ile_col',[o])
if __name__=='__main__':[globals()[a]() for a in sys.argv[1:]]
