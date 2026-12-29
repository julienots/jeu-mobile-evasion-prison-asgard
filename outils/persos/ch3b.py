import sys
from ch3_lib import *
K=sys.argv[1]; P=[]
if 'OUTD' in os.environ: import lib as _li; _li.OUT=os.environ['OUTD']
def add(o,b,m):
    for x in (o if isinstance(o,(list,tuple)) else [o]):
        if b: bind(x,arm,b)
        x.data.materials.clear(); P.append((x,m))
    return o
gw=lambda W,G,*k: sum(W[:,G[x]] for x in k)
def bloc(c,r,seed,plat=.55,ax=None):
    """bloc de glace taillé : icosphère rabotée par des plans"""
    q=np.random.default_rng(seed); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1); o=bpy.context.object; v=verts(o)
    for _ in range(11):
        n=q.normal(size=3); n/=np.linalg.norm(n); d=q.uniform(plat,.95); s=np.maximum(v@n-d,0); v-=np.outer(s,n)
    v*=np.array(r if hasattr(r,'__len__') else (r,r,r)); a=q.uniform(-.5,.5); R=np.array(Matrix.Rotation(a,3,'Z')@Matrix.Rotation(q.uniform(-.4,.4),3,'X')); v=v@R.T; F=[tuple(p.vertices) for p in o.data.polygons]; bpy.data.objects.remove(o); return v+np.array(c),F
def pris(rot,n=520):
    """corps figé dans une pose, pour le Colosse"""
    global arm
    a,m=body({'spine_03':(.95,1,.95,None)}); bpy.context.view_layer.objects.active=a; bpy.ops.object.mode_set(mode='POSE')
    for b,(ax,ang) in rot.items():
        pb=a.pose.bones[b]; M=pb.matrix.copy(); T=Matrix.Translation(M.translation); pb.matrix=T@Matrix.Rotation(math.radians(ang),4,ax)@T.inverted()@M; bpy.context.view_layer.update()
    bpy.ops.object.mode_set(mode='OBJECT'); dg=bpy.context.evaluated_depsgraph_get(); ev=m.evaluated_get(dg); co=np.empty(len(ev.data.vertices)*3); ev.data.vertices.foreach_get('co',co); setv(m,co.reshape(-1,3)); [m.modifiers.remove(x) for x in list(m.modifiers)]
    dec(m,n); return verts(m),[tuple(p.vertices) for p in m.data.polygons]
if K=='halvar':
    arm,me=body({'spine_03':(1.13,1,1.13,None),'clavicle':(1.1,1.08,1.1,None),'upperarm':(1.08,1,1.08,(0,.012,0)),'lowerarm':(1.10,1,1.10,None),'hand':(1.14,1.05,1.14,None),'thigh':(1.04,1.02,1.04,None),'calf':(1.02,1.02,1.02,None)}); B=lambda n: arm.data.bones[n].head_local; H=B('Head'); hx,hy,hz=H
    add(dec(shell(me,arm,lambda v,W,G:(gw(W,G,'spine_01','spine_02','spine_03','clavicle_l','clavicle_r','pelvis')>.55)&(v[:,2]>1.09)&(v[:,2]<1.49)&(np.abs(v[:,0])<.21),.022,'cuirasse',.012,4),1500),None,'nor')
    # arête et plaques de ventre
    for i in range(3): V,F=tube([(math.cos(a)*(.158-.004*i),.018+math.sin(a)*(.138-.004*i),1.10+.045*i+.012*math.cos(a*2)) for a in np.linspace(-math.pi*.98,-math.pi*.02,17)],[.013]*17,6,ellip=(.55,1.9)); add(mk('lame%d'%i,V,F),'spine_01','nor')
    for s in 'lr':
        q=1 if s=='l' else -1; U=B('upperarm_'+s)
        add(dec(shell(me,arm,lambda v,W,G,s=s:(W[:,G['lowerarm_'+s]]>.6),.014,'brassard'+s,.010,3),420),None,'nor'); add(dec(shell(me,arm,lambda v,W,G,s=s:(W[:,G['calf_'+s]]>.62)&(v[:,2]>.13),.014,'jambiere'+s,.010,3),420),None,'nor'); add(dec(shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'foot_'+s,'ball_'+s)>.5),.011,'soleret'+s,.008,3),360),None,'nor'); 
        V,F=dome((B('calf_'+s).x,B('calf_'+s).y-.062,B('calf_'+s).z+.01),(0,-1,.15),.062,.035,14,4,.08,(1,1.25)); o=mk('genou',V,F); solid(o,.007); add(o,'calf_'+s,'or')
        # épaulières : lames martelées qui se recouvrent, arête médiane, bord ébréché ; la gauche, taillée dans la cloche, est la plus abîmée
        G_=s=='l'; q_=np.random.default_rng(3 if G_ else 8)
        for i in range(4 if G_ else 3):
            e=(.046 if G_ else .048)*i; c=np.array((U.x+q*(-.012+e),U.y,U.z+(.026 if G_ else .018)-.021*i)); ax=np.array((q*(.30+.30*i),0,1-.17*i)); r=(.132 if G_ else .112)-.009*i; hh=.052-.003*i; seg=30; V,F=dome(c,ax,r,hh,seg,6,.07,(1,1.10))
            d=ax/np.linalg.norm(ax); a_=np.cross(d,[0,1,0]); a_/=np.linalg.norm(a_); y=(V[:,1]-c[1]); rd=np.linalg.norm((V-c)-np.outer((V-c)@d,d),axis=1)/r
            V=V+np.outer(.017*np.exp(-(y/.020)**2)*np.clip(1.15-rd*.55,0,1)+(.0024 if G_ else .0018)*snoise(V,30.,40+i)*np.clip(rd*2,0,1),d)      # arête, coups de marteau
            J=q_.uniform(0,1,seg); J=np.minimum(J,np.roll(J,1)*.8+.25) if G_ else J; p1,p2=(.42,.16) if G_ else (.14,.0)
            V=V.copy(); F=[f for f in F if not ((min(f)//seg==5 and J[min(f)%seg]<p1) or (min(f)//seg==4 and J[min(f)%seg]<p2 and i in(0,2)))]
            o=mk('ep%s%d'%(s,i),V,F); recalc(o); dechire(o,.010 if G_ else .005,2,11+i); solid(o,.009); m=len(o.data.vertices); k=.62-.17*i; add(o,{'clavicle_'+s:np.full(m,k),'upperarm_'+s:np.full(m,1-k)},'bronze' if (G_ and i in(0,2,3)) else 'nor')
            for t in ((-.62,.62) if i<3 else ()):      # rivets
                w=c+d*(hh*.80)+a_*q*0+np.array((0,1,0))*r*t; V2,F2=dome(w,d+np.array((0,t*.6,0)),.0095,.007,5,1); o=mk('rivet',V2,F2); m=len(o.data.vertices); add(o,{'clavicle_'+s:np.full(m,k),'upperarm_'+s:np.full(m,1-k)},'or')
    add(dec(me.copy() if 0 else shell(me,arm,lambda v,W,G:v[:,2]<1.57,.0,'corps',0,0),3000),None,'maille')
    from mathutils.bvhtree import BVHTree
    cu=[o for o,_ in P if o.name.startswith('cuirasse')][0]; bv=BVHTree.FromObject(cu,bpy.context.evaluated_depsgraph_get()); pts=[]
    for a in np.linspace(math.radians(118),math.radians(118+285),28): h_=bv.ray_cast(Vector((math.cos(a)*.066,-.6,1.345+math.sin(a)*.066)),Vector((0,1,0)))[0]; pts.append((h_.x,h_.y-.003,h_.z))
    V,F=tube(pts,[.003]+[.0085]*26+[.003],7); add(mk('embleme',V,F),'spine_03','or')
    V,F=tube([(math.cos(a)*.128,.02+math.sin(a)*.125,1.515+.016*math.sin(a)) for a in np.linspace(0,2*math.pi,27)],[.034+.008*math.sin(i*2.7) for i in range(27)],8,cap=False); add(mk('col',V,F),'spine_03','toison')
    add(jupe('tabard',arm,1.13,.56,.150,.235,44,8,.014,.13,21,(1.08,.94),1.,11,.055),None,'laine')
    V,F=tube([(math.cos(a)*.178,.016+math.sin(a)*.160,1.055+.008*math.sin(a*3)) for a in np.linspace(0,2*math.pi,29)],[.017]*29,8,cap=False,ellip=(.6,1.6)); add(mk('ceint',V,F),'pelvis','cuir')
    L=[]
    for i,a in enumerate((-2.15,-1.72,-1.35)): r_=.030+.006*(i==1); x,y=math.cos(a)*.200,.016+math.sin(a)*.190; z=1.00-.012*(i==1); L.append(lathe([(r_*1.15,z-.062),(r_*.95,z-.042),(r_*.75,z-.016),(r_*.5,z),(.005,z+.008)],14,(x,y)))
    V,F=merge(L); o=mk('clochettes',V,F); recalc(o); add(o,'pelvis','bronze')
    # cape courte lacérée
    sv=__import__('armure').solid; __import__('armure').solid=lambda o,t,arm=None:o; o=cape('cape',arm,.235,1.515,.86,.155,8,30,18,back=.20,rond=1.); __import__('armure').solid=sv; bm=bmesh.new(); bm.from_mesh(o.data); q_=np.random.default_rng(6); co=q_.uniform(0,1,30); 
    def bas(x): u=(x/.45*.5+.5)*26; i=int(max(0,min(28,u))); return .655+ .33*co[i]**1.6
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().z<bas(f.calc_center_median().x)],context='FACES'); bm.to_mesh(o.data); bm.free(); dechire(o,.035,2,3,lambda c:c.z>1.25); seul(o); solid(o,.008); add(o,None,'cape')
    # emblème : anneau brisé rivé sur la cuirasse, coupé en deux
    # heaume : demi-cloche fendue. Fente en T (deux yeux, nasal, bouche ouverte jusqu'au bord), arête frontale, joue gauche éclatée
    h=hz-.075; cy_=hy-.004; pz=[0,.010,.026,.062,.115,.175,.225,.268,.292,.300]; pr_=[.150,.157,.150,.137,.127,.121,.114,.093,.056,.024]
    def Rm(dt,z): return np.interp(z,pz,pr_)*(1+.115*np.exp(-(dt/20.)**2)*min(1,max(0,(.30-z)/.05)))      # dt : écart en degrés à l'avant ; étrave
    def Sf(dt,z,e=0.): a=math.radians(-90+dt); r=Rm(dt,z)+e; return (math.cos(a)*r*.95,cy_+math.sin(a)*r*1.10,h+z)
    E0,E1,NZ,OE=.136,.176,6.,52.      # oeil : bas, haut, demi-nasal, coin extérieur (degrés)
    dts=sorted([x*g for g in(-1,1) for x in(3.,6.,9.,14.,21.,29.,37.,45.,52.,58.,66.,78.,92.,108.,125.,143.,162.)]+[0.,180.]); zs=[0,.010,.026,.045,.064,.084,.104,.120,E0,.149,.163,E1,.188,.204,.225,.250,.272,.290,.300]; nb=len(dts); q_=np.random.default_rng(14); jag=q_.uniform(-1,1,24)
    def ptm(dt,z):
        x=abs(dt); f=np.exp(-((z-.156)/.030)**2)*min(1,x/50.)*(1 if x<70 else max(0,1-(x-70)/40)); return Sf(dt,z+.020*f*(1 if z>.156 else 1.25))      # regard qui se relève vers l'extérieur
    V=np.array([ptm(dt,z) for z in zs for dt in dts])
    def trou(i,j):
        z=(zs[i]+zs[i+1])/2; a=dts[j]; b=dts[(j+1)%nb]; m_=(a+b)/2 if b>a else 180; oe=E0<z<E1 and NZ<abs(m_)<OE; bou=z<E0 and -9<m_<9+.0; dr=z<.104 and 9<=m_<(33-200*z)+9*jag[i]; return oe or (z<.120 and bou) or dr
    F=[(i*nb+j,i*nb+(j+1)%nb,(i+1)*nb+(j+1)%nb,(i+1)*nb+j) for i in range(len(zs)-1) for j in range(nb) if not trou(i,j)]; F.append(tuple((len(zs)-1)*nb+j for j in range(nb)))
    V=V+np.array([(0,0,0)])+(V-np.array([hx,cy_,h+.15]))/np.linalg.norm(V-np.array([hx,cy_,h+.15]),axis=1)[:,None]*(.0028*snoise(V,30.,9))[:,None]
    o=mk('heaume',V,F); recalc(o); dechire(o,.006,1,5,lambda c:not (c.z<h+.112 and c.y<cy_ and .012<c.x)); solid(o,.011); add(o,'Head','bronze')
    T_=lambda P_,r_,n_,m_,nm,**k: add(mk(nm,*tube(P_,r_,n_,**k)),'Head',m_)
    # arête : de la nuque au nasal, haute sur le front, finie en pointe
    A_=[Sf(180,z,.004) for z in(.235,.268,.292)]+[(0,cy_+.012,h+.306),(0,cy_-.02,h+.306)]+[Sf(0,z,e) for z,e in((.290,.006),(.262,.011),(.230,.014),(.200,.013),(.175,.010),(.150,.006),(.126,.002),(.112,-.003))]
    T_(A_,[.005,.009,.012,.014,.015,.016,.017,.017,.016,.0135,.011,.0085,.003],7,'bronze','crete',ellip=(.62,1.25))
    for g in(-1,1):      # sourcils et ourlet des yeux
        T_([tuple(np.array(ptm(g*x,E1+.004))+np.array((0,-.004,0))) for x in(3,9,17,26,36,46,55)],[.007,.0085,.0085,.0080,.007,.0055,.003],6,'or' if g<0 else 'bronze','sourcil',ellip=(1,.8))
    # fêlures, coulées d'or
    for A0,A1,z0,z1,sd in((33,20,.105,.140,1),(56,92,.165,.255,2),(-60,-100,.185,.262,4),(-30,-44,.0,.105,7)):
        q_=np.random.default_rng(sd); T_([Sf(A0+(A1-A0)*k+q_.uniform(-4,4),z0+(z1-z0)*k,.005) for k in np.linspace(0,1,8)],np.linspace(.0045,.0016,8),5,'or','fel')
    T_([Sf(x,.070,.006) for x in np.linspace(40,342,26)],[.0062]*26,4,'bronze','filet'); T_([Sf(x,.232,.005) for x in np.linspace(14,346,22)],[.0055]*22,4,'bronze','filet')
    V2,F2=lathe([(.070,h-.03),(.086,h+.03),(.088,h+.10),(.086,h+.18),(.066,h+.235),(.02,h+.258),(.002,h+.259)],18,(0,hy+.010),(.95,1.0)); o=mk('coiffe',V2,F2); recalc(o); add(o,'Head','vide')
    for g in(-1,1):      # deux lueurs au fond : normales tournées vers l'intérieur, le liseré du shader les allume de face
        V2,F2=dome((g*.043,hy-.0905+.010,h+.1535),(g*.25,-1,0),.0095,.004,10,2,0,(.60,1.45)); add(mk('lueur',V2,F2),'Head','lueur')
    add(echarpe((H[0],H[1]-.004,H[2]),1.,.088,2,5,-.082,.036,ep=.028),'neck_01','laine')
    C={'laine':((.030,.026,.024),(.082,.070,.060),dict(givre=.35)),'cape':((.034,.013,.011),(.082,.029,.022),dict(givre=.2)),'toison':((.05,.042,.035),(.17,.14,.11),dict(plis=.4,givre=0.)),'voile':((.020,.018,.017),(.055,.050,.045),dict(givre=0.))}; T=12000; SZ=2048
if K in('givre','colosse_g'):
    CO=K!='givre'
    if CO:
        X=[pris({'upperarm_l':('Y',-75),'upperarm_r':('X',-70),'lowerarm_r':('X',-40),'Head':('X',30),'thigh_l':('X',-40),'calf_l':('X',60)}),pris({'upperarm_l':('X',-95),'upperarm_r':('Y',60),'lowerarm_l':('X',-25),'Head':('X',-35)}),pris({'upperarm_l':('Y',-120),'upperarm_r':('Y',120),'Head':('X',40)})]
        sc={'spine_01':(1.75,1,1.95,None),'spine_02':(1.95,1,2.1,None),'spine_03':(2.0,1.,2.05,None),'pelvis':(1.6,1,1.75,None),'clavicle':(1.8,1.45,1.8,None),'upperarm':(2.1,1.12,2.1,(0,.16,0)),'lowerarm':(2.5,1.18,2.5,(0,.05,0)),'hand':(2.3,1.6,2.3,(0,.06,0)),'thigh':(1.75,1,1.75,None),'calf':(1.85,1,1.85,None),'foot':(1.9,1.2,1.7,None),'ball':(1.9,1.2,1.6,None),'Head':(1.15,1.1,1.15,None)}
    else: sc={'spine_01':(.84,1,.86,None),'spine_02':(.88,1,.88,None),'spine_03':(.98,1.02,.96,None),'upperarm':(.82,1.04,.82,None),'lowerarm':(.86,1.08,.86,None),'hand':(1.0,1.25,.95,None),'thigh':(.86,1,.86,None),'calf':(.86,1,.86,None),'Head':(.95,.95,.95,None)}
    arm,me=body(sc); B=lambda n: arm.data.bones[n].head_local; H=B('Head'); U=B('upperarm_l'); q_=np.random.default_rng(17)
    v=verts(me); n=norms(me); a=(.034 if CO else .011); v=v+n*(snoise(v,5. if CO else 9.,3)[:,None]*a*1.6+snoise(v,16. if CO else 30.,5)[:,None]*a*.6+(a*.4)); setv(me,v); me.name='corps'; lib=dec(me,3900 if CO else 2500); add(me,None,'glace'); me.name='corps'
    L=[]
    if CO:
        add(jupe('haillon',arm,1.20,.40,.262,.40,52,9,.03,.20,4,(1.10,.98),.9,12,.10),None,'haillon')
        for s in 'lr':
            q=1 if s=='l' else -1; U=B('upperarm_'+s); E=B('lowerarm_'+s); W=B('hand_'+s); C_=B('calf_'+s)
            for i,(c,r) in enumerate((((U.x-q*.05,U.y+.02,U.z+.13),(.23,.22,.17)),((U.x+q*.10,U.y-.07,U.z+.10),(.16,.15,.13)),((U.x-q*.14,U.y+.16,U.z+.10),(.17,.13,.20)))): V,F=bloc(c,r,30+i+(s=='r')*7); o=mk('b',V,F,smooth=False); add(o,'clavicle_'+s,'bloc')
            for i in range(3): p=E.lerp(W,.18+.34*i); V,F=bloc((p.x,p.y+.03*(i-1),p.z+.055),(.125-.012*i,.135,.105),50+i+(s=='r')*5); add(mk('b',V,F,smooth=False),'lowerarm_'+s,'bloc')
            V,F=bloc((C_.x,C_.y-.07,C_.z+.0),(.115,.085,.125),60+(s=='r')); add(mk('b',V,F,smooth=False),'calf_'+s,'bloc')
            L=[cristal((U.x-q*(.12-.09*i),U.y+.08+.03*(i%2),U.z+.18),(q*(-.35+.42*i)+q_.uniform(-.3,.3),q_.uniform(-.1,.9),1),(.40,.17,.27,.13)[(i+(s=='r'))%4]*q_.uniform(.8,1.3),(.060,.034,.048,.030)[(i+(s=='r'))%4],70+i+9*(s=='r')) for i in range(4 if s=='l' else 3)]; V,F=merge(L); add(mk('c',V,F,smooth=False),'clavicle_'+s,'bloc')
            L=[]
            for i in range(4): p=E.lerp(W,.12+.24*i); L.append(cristal((p.x,p.y+.06,p.z+.11),(q*q_.uniform(-.9,.2),q_.uniform(-.1,.9),1),q_.uniform(.08,.27),q_.uniform(.022,.042),90+i+5*(s=='r')))
            V,F=merge(L); add(mk('c',V,F,smooth=False),'lowerarm_'+s,'bloc')
        for i,(c,r) in enumerate((((0,.30,1.42),(.24,.16,.20)),((.27,.20,1.09),(.13,.12,.17)),((-.09,.30,1.27),(.22,.15,.15)),((-.24,.20,1.04),(.12,.12,.15)),((-.13,-.27,1.16),(.13,.09,.12)),((.23,-.20,.98),(.13,.12,.12)),((.12,-.235,1.10),(.13,.075,.10)))): V,F=bloc(c,r,110+i); add(mk('b',V,F,smooth=False),'spine_03' if c[2]>1.3 else 'spine_01','bloc')
        L=[cristal((.30*math.sin(k*2.4),.33+.02*(k%2),1.15+.07*k),(.5*math.sin(k*2.4),1.,.75),.24+.12*q_.uniform(),.046,130+k) for k in range(6)]; V,F=merge(L); add(mk('c',V,F,smooth=False),'spine_03','bloc')
        # les corps pris dedans : poitrine, flanc, dos
        for (V,F),loc,rz,rx,s_,bn in zip(X,((.12,-.085,.50),(-.17,.15,.55),(.17,.18,.42)),(-18,168,205),(18,20,14),(.62,.66,.70),('spine_02','spine_02','spine_02')):
            R=np.array(Matrix.Rotation(math.radians(rz),3,'Z')@Matrix.Rotation(math.radians(rx),3,'X')); F=[f for f in F if V[list(f)].mean(0)[2]>1.02]; o=mk('pris',V*s_@R.T+np.array(loc),F); dechire(o,0,1); add(o,bn,'pris')
        # tête : masse sans visage, plaque fendue
        k=1.25
    else:
        add(jupe('haillon',arm,1.12,.46,.125,.215,40,8,.02,.16,31,(1.05,.95),1.,9,.09),None,'haillon')
        c=chale(U,B('neck_01').z+.02,.10,.22,.34,seed=33,plis=.014,yav=.150,yar=.150,seg=36,rows=7,effil=.055); lie_epaules(c,arm,U); add(c,None,'haillon')
        for s in 'lr':
            q=1 if s=='l' else -1; Us=B('upperarm_'+s); E=B('lowerarm_'+s); W=B('hand_'+s)
            L=[cristal((Us.x-q*.06*i+q*.02,Us.y+.02+.02*i,Us.z+.055),(q*(.55-.35*i),.25,1),.13+.10*q_.uniform(),.021+.006*(i%2),10+i+6*(s=='r')) for i in range(4 if s=='l' else 3)]; V,F=merge(L); add(mk('c',V,F,smooth=False),'clavicle_'+s,'bloc')
            L=[]
            for i in range(4): p=E.lerp(W,.10+.26*i); L.append(cristal((p.x,p.y,p.z-.025),(q*.12,.1,-1),.08+.08*q_.uniform(),.011,20+i+6*(s=='r'),5))
            V,F=merge(L); LOW or add(mk('c',V,F,smooth=False),'lowerarm_'+s,'bloc')
        L=[cristal((.09*math.sin(k*2.3),.125,1.18+.05*k),(.5*math.sin(k*2.3),1,.55),.12+.11*q_.uniform(),.022,40+k) for k in range(7)]; V,F=merge(L); add(mk('c',V,F,smooth=False),'spine_03','bloc'); k=1.
        add(capuche((H[0],H[1]+.012,H[2]),.112,.236,.120,.150,-.09,seed=22,cols=16,rows=7),'Head','haillon')
    # plaque de givre fendue en deux, décalée
    L=[]
    for q in(1,-1):
        V=[];F=[];nx,nz=5,9; q2=np.random.default_rng(50); jg=q2.uniform(-.010,.010,nz+1)
        for i in range(nz+1):
            w=i/nz; z=-.045+w*.235+(.013 if q>0 else -.008); wid=.088*math.sin(math.pi*(.14+.74*w))**.65
            for j in range(nx+1): u=j/nx; x=q*(.0045+max(0,jg[i]*q)+(wid-.0045)*u); V.append((x*k,-.108*k-.022*k*math.cos(u*1.4)*math.sin(math.pi*w)+.045*k*u**2.4-(.010*k if q>0 else 0),z*k))
        for i in range(nz):
            for j in range(nx):
                if i==6 and j in(1,2): continue      # l'oeil : un vide
                b=i*(nx+1)+j; F.append((b,b+1,b+nx+2,b+nx+1))
        o=mk('plaque',np.array(V)+np.array(H),F); recalc(o); dechire(o,.007*k,1,int(9+q)); solid(o,.012*k); add(o,'Head','givre')
    if CO: V,F=bloc((H[0],H[1]+.03,H[2]+.10),(.165,.165,.185),200); add(mk('b',V,F,smooth=False),'Head','bloc'); L=[cristal((.06*(i-1.2),H[1]+.06+.03*(i%2),H[2]+.22-.02*i),(.35+(i-1)*.25,.55,1),(.12,.27,.16,.09)[i],(.028,.044,.034,.022)[i],210+i) for i in range(4)]; V,F=merge(L); add(mk('c',V,F,smooth=False),'Head','bloc')
    else: V,F=lathe([(.03,-.05),(.075,.02),(.080,.10),(.066,.16),(.002,.20)],12,(0,0),(1,1.05)); add(mk('trou',V+np.array([H[0],H[1]-.012,H[2]]),F),'Head','vide')
    C={'haillon':((.075,.080,.078),(.21,.225,.215),dict(givre=.9,plis=1.3)),'zz':((0,0,0),(0,0,0),{})}; T=12000 if CO else 6000; SZ=2048 if CO else 1024
FN={k:(lambda m,v=v:m_laine(m,v[0],v[1],**v[2])) for k,v in C.items()}
FN.update(nor=m_noiror,cuir=m_cuir,vide=m_vide,maille=m_maille,toison=FN.get('toison'),glace=lambda m:m_glace(m,(.19,.28,.30),(.012,.030,.036),.22),bloc=lambda m:m_glace(m,(.25,.36,.38),(.020,.062,.074),.30,.8),pris=lambda m:m_glace(m,(.13,.18,.19),(.008,.014,.016),.30,1.4),givre=lambda m:m_glace(m,(.34,.42,.42),(.050,.095,.105),.25,1.6),bronze=lambda m:m_or(m,(.42,.25,.10),(.07,.045,.025),18.,(.10,.21,.17),.75))
FN['or']=lambda m:m_or(m,(.62,.42,.15),(.13,.09,.045),26.,(.22,.24,.20),.10)
if K=='halvar': FN['bronze']=m_vieux; FN['or']=lambda m:m_vieux(m,(.40,.275,.120),(.115,.080,.038),.45); FN['lueur']=lambda m:(m,)+(lambda t:(t,{'d':t.mix(0.,(1.,.70,.34),(0,0,0)),'orm':t.n('CombineColor',i_0=1.,i_1=1.,i_2=0.).outputs[0]},None))(NT(m))
ks=list(dict.fromkeys(m for _,m in P)); M={k:bpy.data.materials.new(k) for k in ks}; keep=[o for o,_ in P]
for o,k in P:
    o.data.materials.clear(); o.data.materials.append(M[k])
    for l in [l.name for l in o.data.uv_layers]: o.data.uv_layers.remove(o.data.uv_layers[l])
    for m in list(o.modifiers): o.modifiers.remove(m)
if me not in keep: bpy.data.objects.remove(me)
R={}
for o,k in P: R[o.name.split('.')[0]]=R.get(o.name.split('.')[0],0)+sum(len(p.vertices)-2 for p in o.data.polygons)
print(R); LOW and fond(keep,int(os.environ['LOW'])); 'ENVERS' in os.environ and envers(keep); 
if K=='halvar' and not LOW:
    FI=('heaume','ep','crete','sourcil','lueur','rivet','fel','filet','coiffe','embleme'); T_=lambda o:sum(len(p.vertices)-2 for p in o.data.polygons); A=[o for o in keep if o.name.startswith(FI)]; [dec(o,{'ep':385,'heaume':2000}.get(re.sub('[^a-z].*','',o.name)[:2] if o.name.startswith('ep') else o.name,T_(o))) for o in A]; Z=[o for o in keep if o not in A]; k=(T-260-sum(map(T_,A)))/sum(map(T_,Z)); print('fins',sum(map(T_,A)),'reste x%.2f'%k)
    for o in Z: dec(o,T_(o)*min(1,k*(.6 if o.name.startswith('corps') else 1.15)))
O=join(keep,K)
if LOW:
    import lib, armure
    newuv(O,range(len(O.data.polygons)),.9); N='foule_'+os.environ['NF']; lib.OUT=S_=os.environ['SORTIE']; bake(O,[FN[k](M[k]) for k in ks],N,512); export(arm,O,N); sys.exit(0)
if K!='halvar': dec(O,T)
if K=='halvar':
    bm=bmesh.new(); bm.from_mesh(O.data); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(O.data); bm.free()
    il=[i for i,m in enumerate(O.data.materials) if m.name.startswith('lueur')][0]; no=[(0.,0.,0.)]*len(O.data.loops)
    for p in O.data.polygons:
        if p.material_index==il:
            for l in p.loop_indices: no[l]=(0.,1.,0.)
    O.data.normals_split_custom_set(no)
newuv(O,range(len(O.data.polygons))); bake(O,[FN[k](M[k]) for k in ks],K,SZ); export(arm,O,K)
z=2.1 if K=='colosse_g' else 1.75
render(PV+K+'.png',[((0,-4.7,1.3),(0,0,1.0),60 if z<2 else 46),((2.7,3.3,1.8),(0,0,1.0),60 if z<2 else 46),((.6,-1.7,1.72),(0,0,1.6),62 if z<2 else 42)],spp=16)
