import sys
from ch3_lib import *
K=sys.argv[1]; P=[]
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
        if s=='r':   # épaule droite : trois lames d'acier fendu
            for i in range(3):
                c=(U.x+q*(.005+.046*i),U.y,U.z+(.014-.014*i)); V,F=dome(c,(q*(.55+.32*i),0,1-.2*i),.108-.008*i,.072-.006*i,20,5,.09,(1,1.06)); o=mk('ep%d'%i,V,F); solid(o,.009); m=len(o.data.vertices); add(o,{'clavicle_'+s:np.full(m,.55-.22*i),'upperarm_'+s:np.full(m,.45+.22*i)},'nor')
        else:        # épaule gauche : un éclat de la cloche du père, cerclé
            c=(U.x+.028,U.y,U.z-.005); V,F=dome(c,(.42,-.05,1),.168,.125,30,7,.10,(1.05,1.12)); q_=np.random.default_rng(3); J=q_.uniform(.30,1.,30); n=7
            F=[f for f in F if not (min(f)//30==n-1 and J[(min(f)%30)]<.50)]; o=mk('eclat',V,F); dechire(o,.014,3,1); solid(o,.013); m=len(o.data.vertices); add(o,{'clavicle_l':np.full(m,.55),'upperarm_l':np.full(m,.45)},'bronze')
            d=np.array([.42,-.05,1.]); d/=np.linalg.norm(d); a_=np.cross(d,[0,1,0]); a_/=np.linalg.norm(a_); b_=np.cross(d,a_)
            for t_,z_ in((.62,.098),(.80,.068)): V,F=tube([np.array(c)+d*(z_*.98)+a_*math.cos(f)*.168*t_*1.05*1.03+b_*math.sin(f)*.168*t_*1.12*1.03 for f in np.linspace(0,2*math.pi,25)],[.0065]*25,6,cap=False); o=mk('filet',V,F); m=len(o.data.vertices); add(o,{'clavicle_l':np.full(m,.55),'upperarm_l':np.full(m,.45)},'bronze')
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
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().z<bas(f.calc_center_median().x)],context='FACES'); bm.to_mesh(o.data); bm.free(); dechire(o,.035,2,3,lambda c:c.z>1.25); solid(o,.008); add(o,None,'cape')
    # emblème : anneau brisé rivé sur la cuirasse, coupé en deux
    # heaume : demi-cloche fendue, un pan manque
    h=hz-.075; pr=[(.158,h),(.166,h+.010),(.158,h+.026),(.140,h+.062),(.128,h+.115),(.121,h+.175),(.114,h+.225),(.094,h+.268),(.058,h+.292),(.026,h+.298),(.022,h+.318)]; seg=44; V,F=lathe(pr,seg,(0,hy-.004),(.95,1.10)); q_=np.random.default_rng(14); jag=q_.uniform(-1,1,20)
    def garde_f(f):
        c=V[list(f)].mean(0); a=math.degrees(math.atan2(c[1]-hy,c[0])); t=(c[2]-h)/.298; i=int(t*10); g=-88+34*t+9*jag[i%20]; d=-22-30*t+9*jag[(i+7)%20]; return not (g<a<d and t<.80)
    o=mk('heaume',V,[f for f in F if garde_f(f)]); recalc(o); dechire(o,.010,3,5,lambda c:c.z<h+.004 or c.z>h+.305); solid(o,.012); add(o,'Head','bronze')
    # fêlures qui montent, coulées d'or
    for A0,A1,z0,z1,sd in((-54,-70,.225,.292,1),(-20,18,.10,.24,2),(-92,-128,.13,.25,4)):
        q_=np.random.default_rng(sd); pts=[]
        for k in np.linspace(0,1,9): a=math.radians(A0+(A1-A0)*k+q_.uniform(-5,5)); z=z0+(z1-z0)*k; r=np.interp(h+z,[p[1] for p in pr[2:]],[p[0] for p in pr[2:]])+.006; pts.append((math.cos(a)*r*.95,hy-.004+math.sin(a)*r*1.10,h+z))
        V2,F2=tube(pts,np.linspace(.0055,.0018,9),6); add(mk('fel',V2,F2),'Head','or')
    for zz,rr in((.070,.140),(.232,.1145)):
        V2,F2=tube([(math.cos(a)*rr*.95,hy-.004+math.sin(a)*rr*1.10,h+zz) for a in np.linspace(math.radians(-15 if zz<.1 else -40),math.radians(-15+275 if zz<.1 else 225),30)],[.0065]*30,6); add(mk('filet',V2,F2),'Head','bronze')
    # fente de l'oeil sur la moitié intacte
    V2,F2=tube([(-(.022+.066*k),hy-.1385+.040*k*k,h+.155+.016*k) for k in np.linspace(0,1,8)],[.005,.0085,.0095,.0095,.0085,.007,.005,.003],8); add(mk('oeil',V2,F2),'Head','vide')
    V2,F2=lathe([(.080,h-.03),(.104,h+.03),(.106,h+.10),(.102,h+.18),(.080,h+.235),(.03,h+.255),(.002,h+.257)],20,(0,hy+.004),(.92,1.06)); o=mk('coiffe',V2,F2); recalc(o); add(o,'Head','voile')
    add(echarpe((H[0],H[1]-.004,H[2]),1.,.088,2,5,-.082,.036,ep=.028),'neck_01','laine')
    C={'laine':((.030,.026,.024),(.082,.070,.060),dict(givre=.35)),'cape':((.045,.016,.012),(.115,.040,.027),dict(givre=.2)),'toison':((.05,.042,.035),(.17,.14,.11),dict(plis=.4,givre=0.)),'voile':((.020,.018,.017),(.055,.050,.045),dict(givre=0.))}; T=12000; SZ=2048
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
        for i,(c,r) in enumerate((((0,.30,1.42),(.24,.16,.20)),((.16,.27,1.20),(.17,.13,.17)),((-.18,.28,1.24),(.18,.14,.15)),((.02,.25,1.02),(.20,.13,.14)),((-.13,-.27,1.16),(.13,.09,.12)),((.23,-.20,.98),(.13,.12,.12)),((.12,-.235,1.10),(.13,.075,.10)))): V,F=bloc(c,r,110+i); add(mk('b',V,F,smooth=False),'spine_03' if c[2]>1.3 else 'spine_01','bloc')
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
FN.update(nor=m_noiror,cuir=m_cuir,vide=m_vide,maille=m_maille,toison=FN.get('toison'),glace=lambda m:m_glace(m,(.34,.45,.46),(.016,.036,.042),.22),bloc=lambda m:m_glace(m,(.52,.64,.64),(.030,.085,.098),.30,.8),pris=lambda m:m_glace(m,(.20,.26,.26),(.010,.016,.018),.30,1.4),givre=lambda m:m_glace(m,(.60,.66,.64),(.10,.16,.17),.25,1.6),bronze=lambda m:m_or(m,(.42,.25,.10),(.07,.045,.025),18.,(.10,.21,.17),.75))
FN['or']=lambda m:m_or(m,(.62,.42,.15),(.13,.09,.045),26.,(.22,.24,.20),.10)
ks=list(dict.fromkeys(m for _,m in P)); M={k:bpy.data.materials.new(k) for k in ks}; keep=[o for o,_ in P]
for o,k in P:
    o.data.materials.clear(); o.data.materials.append(M[k])
    for l in [l.name for l in o.data.uv_layers]: o.data.uv_layers.remove(o.data.uv_layers[l])
    for m in list(o.modifiers): o.modifiers.remove(m)
if me not in keep: bpy.data.objects.remove(me)
R={}
for o,k in P: R[o.name.split('.')[0]]=R.get(o.name.split('.')[0],0)+sum(len(p.vertices)-2 for p in o.data.polygons)
print(R); LOW and fond(keep,int(os.environ['LOW'])); O=join(keep,K)
if LOW:
    import lib, armure
    newuv(O,range(len(O.data.polygons)),.9); N='foule_'+os.environ['NF']; lib.OUT=S_=os.environ['SORTIE']; bake(O,[FN[k](M[k]) for k in ks],N,512); export(arm,O,N); sys.exit(0)
dec(O,T); newuv(O,range(len(O.data.polygons))); bake(O,[FN[k](M[k]) for k in ks],K,SZ); export(arm,O,K)
z=2.1 if K=='colosse_g' else 1.75
render(PV+K+'.png',[((0,-4.7,1.3),(0,0,1.0),60 if z<2 else 46),((2.7,3.3,1.8),(0,0,1.0),60 if z<2 else 46),((.6,-1.7,1.72),(0,0,1.6),62 if z<2 else 42)],spp=16)
