import sys
from armure import *
K=sys.argv[1]   # garde | juge1..4 | sonneur
BIG=K=='sonneur'
sc={'spine_03':(1.12,1,1.14,None),'clavicle':(1.1,1.08,1.1,None),'upperarm':(1.08,1,1.08,(0,.012,0)),'lowerarm':(1.08,1,1.08,None),'hand':(1.12,1.05,1.12,None),'thigh':(1.03,1,1.03,None),'Head':(.94,.94,.94,None)}
if BIG: sc={'spine_01':(1.45,1,1.6,None),'spine_02':(1.5,1,1.6,None),'spine_03':(1.45,1.,1.5,None),'pelvis':(1.35,1,1.45,None),'clavicle':(1.4,1.25,1.4,None),'upperarm':(1.6,1.05,1.6,(0,.07,0)),'lowerarm':(1.6,1.08,1.6,(0,.02,0)),'hand':(1.7,1.45,1.7,(0,.03,0)),'thigh':(1.35,1,1.35,None),'calf':(1.35,1,1.35,None),'foot':(1.4,1.15,1.3,None),'ball':(1.4,1.15,1.3,None),'Head':(1,1,1,None)}
AUBE=K=='aube'
if AUBE: sc={'upperarm':(.96,1.02,.96,None),'thigh':(1.0,1.05,1.0,None),'calf':(1.0,1.05,1.0,None),'Head':(.94,.94,.94,None)}
arm,me=body(sc,F=AUBE); H=arm.data.bones['Head'].head_local; hx,hy,hz=H; P=[]
B=lambda n: arm.data.bones[n].head_local
def add(o,b,m):
    if b: bind(o,arm,b)
    o.data.materials.clear(); P.append((o,m)); return o
gw=lambda W,G,*k: sum(W[:,G[x]] for x in k)
JUGE=K.startswith('juge')
if AUBE:
    # l'Aube : cuirasse pâle, masque lisse à une fente, demi-soleil, longue tresse de lumière, jupe et cape blanches
    add(shell(me,arm,lambda v,W,G:(gw(W,G,'spine_01','spine_02','spine_03','clavicle_l','clavicle_r','pelvis')>.55)&(v[:,2]>1.03)&(v[:,2]<1.425)&(np.abs(v[:,0])<.185),.014,'cuirasse',.010,4),None,'orp')
    for s in 'lr':
        add(shell(me,arm,lambda v,W,G,s=s:(W[:,G['lowerarm_'+s]]>.6),.010,'brassard'+s,.008,2),None,'orp'); add(shell(me,arm,lambda v,W,G,s=s:(W[:,G['calf_'+s]]>.55)&(v[:,2]>.10),.011,'jambiere'+s,.008,2),None,'orp'); add(shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'foot_'+s,'ball_'+s)>.5),.008,'soleret'+s,.007,2),None,'orp')
        q=1 if s=='l' else -1; U=B('upperarm_'+s)
        for i in range(4):
            c=(U.x+q*(.000+.036*i),U.y,U.z+(.018-.012*i)); V,F=dome(c,(q*(.55+.34*i),.05,1-.2*i),.074-.006*i,.050-.004*i,18,5,.10,(1,1.15)); o=mk('ep%d'%i,V,F); solid(o,.007); m=len(o.data.vertices); add(o,{'clavicle_'+s:np.full(m,.55-.18*i),'upperarm_'+s:np.full(m,.45+.18*i)},'orp')
        for i in range(3): V,F=tube(bez([(U.x+q*.02,U.y+.02+.02*i,U.z+.05),(U.x+q*(.10+.03*i),U.y+.06+.03*i,U.z+.13-.02*i),(U.x+q*(.20+.03*i),U.y+.13+.03*i,U.z+.17-.06*i)],8),np.linspace(.013,.001,8),6,ellip=(.5,1.6)); add(mk('pl%d'%i,V,F),'clavicle_'+s,'orp')
    b_=__import__('bmesh').new(); b_.from_mesh(me.data); __import__('bmesh').ops.delete(b_,geom=[f for f in b_.faces if f.calc_center_median().z>hz+.005],context='FACES'); b_.to_mesh(me.data); b_.free(); add(me,None,'noirmat')
    V,F=tube([(math.cos(a)*.150,.030+math.sin(a)*.118,1.035-.018*math.cos(a)**2) for a in np.linspace(0,2*math.pi,33)],[.015]*33,8,cap=False,ellip=(.6,1.5)); add(mk('ceint',V,F),'pelvis','orp')
    Vs=[]
    for i in range(5):
        a=math.pi*1.5+(i-2)*.36; ca,sa=math.cos(a),math.sin(a); V=[];F=[]
        for r_ in range(7):
            t=r_/6; w=(.034+.012*t if r_<6 else .004); ox=.158+.05*t; oy=.128+.05*t
            for q in(-1,1): V.append((ca*ox-sa*q*w,.030+sa*oy+ca*q*w,1.02-t*(.36+.12*(i==2))))
            if r_: F.append((r_*2-2,r_*2-1,r_*2+1,r_*2))
        Vs.append((np.array(V),F))
    V,F=merge(Vs); o=mk('lames',V,F); solid(o,.007); v=verts(o); t=np.clip((1.02-v[:,2])/.45,0,1); s_=np.clip(v[:,0]/.12,-1,1)*.5+.5; lw=np.clip(t*1.05,0,.75); add(o,{'pelvis':1-lw,'thigh_l':lw*s_,'thigh_r':lw*(1-s_)},'orp')
    r_=robe('jupe',1.035,.10,.192,.345,52,14,.030,.085,5,arm=arm,flare=1.35); bm_=__import__('bmesh').new(); bm_.from_mesh(r_.data); import bmesh as _b
    _b.ops.delete(bm_,geom=[f for f in bm_.faces if f.calc_center_median().y<.0 and abs(f.calc_center_median().x)<.055+.10*max(0,1.03-f.calc_center_median().z)],context='FACES'); bm_.to_mesh(r_.data); bm_.free(); add(r_,None,'blanc')
    add(cape('cape',arm,.17,1.40,1.30,.13,9,16,18,back=.26),None,'blanc')
    h=hz; pr=[(.052,h-.052),(.072,h-.030),(.087,h+.015),(.095,h+.07),(.094,h+.12),(.082,h+.165),(.058,h+.198),(.03,h+.214),(.002,h+.218)]
    def fold(a,t): fr=max(0,math.sin(-a)); return .10*fr**4*(1-t)**.4
    V,F=lathe(pr,34,(0,hy+.006),(.90,1.12),fold); o=mk('masque',V,F); recalc(o); add(o,'Head','ivoire')
    for q in(1,-1): V,F=tube([(q*(.006+.052*k),hy-.106+.026*k*k,h+.088+.010*k) for k in np.linspace(0,1,8)],[.0042,.006,.0066,.0066,.006,.005,.003,.001],8); add(mk('oe',V,F),'Head','noir')
    V,F=tube([(0,hy-.108,h+.15),(0,hy-.112,h+.08),(0,hy-.108,h-.02)],[.0035,.005,.0025],6); add(mk('arete',V,F),'Head','orp')
    L_=[tube([(math.sin(a)*.150,hy+.055,h+.10+math.cos(a)*.150) for a in np.linspace(-1.75,1.75,30)],[.008*(1-.6*abs(x)) for x in np.linspace(-1,1,30)],8,ellip=(.8,1.5))]
    for i in range(13):
        a=(i-6)/6*1.62; l=.115-.045*abs(i-6)/6+(.035 if i%2==0 else 0); L_.append(tube([(math.sin(a)*(.152+l*k),hy+.055+.02*k,h+.10+math.cos(a)*(.152+l*k)) for k in(0,.35,1)],[.006,.0085,.0008],6,ellip=(.6,1.5)))
    V,F=merge(L_); add(mk('demisoleil',V,F),'Head','orp')
    L_=[]
    for i in range(3):   # tresse
        C=[]
        for k in np.linspace(0,1,34): p=bez([(0,hy+.10,h+.13),(0,hy+.20,h+.04),(0,hy+.17,h-.20),(0,hy+.22,h-.52)],34)[int(k*33)]; g=k*24+i*2.094; r__=.020*(1-.7*k); C.append((p[0]+math.cos(g)*r__,p[1]+math.sin(g)*r__*.6,p[2]))
        L_.append(tube(C,np.linspace(.017,.004,34),7))
    V,F=merge(L_); o=mk('tresse',V,F); v=verts(o); t=np.clip((h+.05-v[:,2])/.45,0,1); add(o,{'Head':np.clip(1-t*1.6,0,1),'spine_03':np.clip(t*1.6,0,1)},'orp')
    V,F=lathe([(.060,h-.095),(.085,h-.075),(.082,h-.045)],24,(0,hy+.025),(1,1)); o=mk('gorg',V,F); solid(o,.009); add(o,'neck_01','orp')
elif not JUGE:
    # cuirasse musclée
    add(shell(me,arm,lambda v,W,G:(gw(W,G,'spine_01','spine_02','spine_03','clavicle_l','clavicle_r','pelvis')>.55)&(v[:,2]>1.07)&(v[:,2]<1.50+BIG*.06)&(np.abs(v[:,0])<.21*(1+.45*BIG)),.020,'cuirasse',.012,3),None,'or')
    for s in 'lr':
        add(shell(me,arm,lambda v,W,G,s=s:(W[:,G['lowerarm_'+s]]>.6),.013,'brassard'+s,.010,2),None,'or')
        add(shell(me,arm,lambda v,W,G,s=s:(W[:,G['calf_'+s]]>.62)&(v[:,2]>.13),.013,'jambiere'+s,.010,2),None,'or')
        add(shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'foot_'+s,'ball_'+s)>.5),.010,'soleret'+s,.008,2),None,'or')
        q=1 if s=='l' else -1; U=B('upperarm_'+s); L=[]; f=1+.5*BIG
        for i in range(3):
            c=(U.x+q*(.005+.050*i)*f,U.y,U.z+(.012-.012*i)*f); V,F=dome(c,(q*(.55+.32*i),0,1-.2*i),(.110-.008*i)*f,(.075-.006*i)*f,20,6,.09,(1,1.06)); o=mk('ep%d'%i,V,F); solid(o,.009); m=len(o.data.vertices); add(o,{'clavicle_'+s:np.full(m,.55-.22*i),'upperarm_'+s:np.full(m,.45+.22*i)},'or')
        R=[(U.x+q*.02*f+math.cos(a)*.0,U.y+math.sin(a)*.108*f,U.z+.035*f+math.cos(a)*.05*f) for a in np.linspace(.6,2*math.pi-.6,20)]
        V,F=tube(R,[.011*f]*20,8); add(mk('ann'+s,V,F),'clavicle_'+s,'or')
    me2=me; add(me,None,'maille')
    # lambrequins de cuir + plaques
    Vs=[];n_=16
    for i in range(n_):
        a=2*math.pi*(i+.5)/n_; ca,sa=math.cos(a),math.sin(a); g_=1+.42*BIG; rx,ry=.196*g_,.166*g_; L=[]
        V=[];F=[]
        for r_ in range(6):
            t=r_/5; w=(.037 if r_<5 else .012)*g_; ox=rx+.075*t; oy=ry+.075*t
            for q in(-1,1): V.append((ca*ox-sa*q*w,.028+sa*oy+ca*q*w,1.055-t*.40))
            if r_: F.append((r_*2-2,r_*2-1,r_*2+1,r_*2))
        Vs.append((np.array(V),F))
    V,F=merge(Vs); o=mk('lamb',V,F); solid(o,.010); v=verts(o); t=np.clip((1.055-v[:,2])/.40,0,1); s_=np.clip(v[:,0]/.12,-1,1)*.5+.5; lw=np.clip(t*1.05,0,.75); add(o,{'pelvis':1-lw,'thigh_l':lw*s_,'thigh_r':lw*(1-s_)},'or2')
    g_=1+.42*BIG; V,F=tube([(math.cos(a)*.188*g_,.028+math.sin(a)*.152*g_,1.065) for a in np.linspace(0,2*math.pi,33)],[.021]*33,8,cap=False,ellip=(.6,1.3)); add(mk('ceint',V,F),'pelvis','or')
    if not BIG:
        add(robe('jupon',1.05,.50,.165,.245,40,7,.028,.05,2,arm=arm),None,'tissu')
        add(cape('cape',arm,back=.17),None,'tissu')
        # casque sans visage : profil + visière fendue + crête en anneau brisé
        h=hz; pr=[(.128,h-.045),(.122,h-.02),(.108,h+.03),(.112,h+.09),(.113,h+.13),(.104,h+.175),(.080,h+.212),(.045,h+.235),(.002,h+.243)]
        def fold(a,t): fr=max(0,math.sin(-a)); return .16*fr**5*(1-t)**.5-.04*fr*(1 if t<.5 else 0)
        V,F=lathe(pr,36,(0,hy-.020),(.90,1.05),fold); o=mk('casque',V,F); recalc(o); add(o,'Head','or')
        for q in(1,-1):
            V,F=tube([(q*(.012+.064*k),hy-.1435+.034*k*k,h+.092+.016*k) for k in np.linspace(0,1,8)],[.010,.0125,.0135,.0135,.0125,.011,.008,.004],8,ellip=(1,1)); add(mk('oeil',V,F),'Head','noir')
        V,F=tube([(0,hy-.1505,h+.088),(0,hy-.150,h+.02),(0,hy-.146,h-.03)],[.0085,.0075,.004],8); add(mk('fente',V,F),'Head','noir')
        R=[(0,hy-.015+math.sin(a)*.150,h+.10+math.cos(a)*.165) for a in np.linspace(-1.15,2.35,26)]
        V,F=tube(R,[.013*(1 if 1<i<24 else .5) for i in range(26)],8,ellip=(.65,1.5)); add(mk('crete',V,F),'Head','or')
        V,F=lathe([(.100,h-.10),(.135,h-.075),(.128,h-.045)],28,(0,hy-.005),(1,1)); o=mk('gorg',V,F); solid(o,.012); add(o,'neck_01','or')
    else:
        # le Sonneur : la tête est une cloche
        h=hz-.10; pr=[(.232,h),(.246,h+.012),(.236,h+.03),(.205,h+.075),(.182,h+.15),(.170,h+.24),(.158,h+.31),(.128,h+.365),(.075,h+.395),(.03,h+.402),(.028,h+.43)]
        V,F=lathe(pr,44,(0,hy)); o=mk('cloche',V,F); recalc(o); solid(o,.014); add(o,'Head','bronze')
        for zz,rr in((.10,.199),(.27,.170),(.30,.163)): V,F=tube([(math.cos(a)*rr,hy+math.sin(a)*rr,h+zz) for a in np.linspace(0,2*math.pi,41)],[.007]*41,6,cap=False); add(mk('filet',V,F),'Head','bronze')
        V,F=tube([(0,hy+math.cos(a)*.05,h+.465+math.sin(a)*.05) for a in np.linspace(0,2*math.pi,21)],[.016]*21,8,cap=False); add(mk('anse',V,F),'Head','bronze')
        for q in(1,-1):
            V,F=tube([(q*(.03+.052*k),hy-.186+.030*k*k,h+.175+.030*k) for k in np.linspace(0,1,8)],[.011*math.sin(math.pi*(.15+.7*k)) for k in np.linspace(0,1,8)],8); add(mk('oeil',V,F),'Head','noir')
        Lc=[]
        for i in range(9): z=h+.03-.0*i; V,F=tube([(0,hy-.262+.02*0,0),(0,hy-.262,.001)],[.001]*2,3); 
        add(robe('jupon',1.04,.22,.255,.40,56,10,.028,.09,2,arm=arm,flare=1.),None,'tissu'); add(cape('cape',arm,.36,1.56,1.30,.27,4,18,18,back=.24),None,'tissu')
        # petites cloches à la ceinture
        L=[]
        for i in range(9):
            a=math.pi*(1.08+.84*i/8); x,y=math.cos(a)*.285,.028+math.sin(a)*.245; z=.96-.05*math.sin((a-math.pi)*1)*(1) ; r_=.038*(1.2 if i==4 else 1); V,F=lathe([(r_*1.15,z-.075),(r_*.95,z-.05),(r_*.75,z-.02),(r_*.5,z+.0),(.006,z+.008)],14,(x,y)); L.append((V,F))
        V,F=merge(L); o=mk('clochettes',V,F); recalc(o); add(o,'pelvis','bronze')
else:
    J=int(K[4]); f=1.0
    # robe longue + camail + manches larges + mante
    add(shell(me,arm,lambda v,W,G:(gw(W,G,'spine_01','spine_02','spine_03','clavicle_l','clavicle_r','pelvis','neck_01')>.5)&(v[:,2]>.98),.022,'torse',.010,8),None,'tissu')
    for s in 'lr':
        q=1 if s=='l' else -1; U,E,W_=B('upperarm_'+s),B('lowerarm_'+s),B('hand_'+s); L_=[]; pts=[];rad=[]
        for k in np.linspace(0,1,14): p=U.lerp(E,min(1,k*2)) if k<.5 else E.lerp(W_,(k-.5)*2); pts.append((p.x,p.y,p.z-.05*max(0,k-.35)**1.2)); rad.append(.085+.075*max(0,k-.3)**1.3)
        V,F=tube(pts,rad,18,.03,J,cap=False,ellip=(1,1.25)); o=mk('manche'+s,V,F); solid(o,.008); v=verts(o); k=np.abs(v[:,0]); e=np.clip((k-abs(E.x)+.06)/.12,0,1); cl=np.clip((abs(U.x)+.05-k)/.08,0,1); add(o,{'clavicle_'+s:cl*.6,'upperarm_'+s:(1-e)*(1-cl*.6),'lowerarm_'+s:e*(1-cl*.6)},'tissu')
        add(shell(me,arm,lambda v,W,G,s=s:(W[:,G['lowerarm_'+s]]<.7)&(np.abs(v[:,0])>abs(W_.x)-.06)&(v[:,0]*q>0),.004,'gant'+s,0,0),None,'or')
    add(robe('robe',1.10,.012,.150,.40,56,14,.028,.10,J,arm=arm,flare=1.25),None,'tissu'); add(cape('mante',arm,.33,1.54,1.46,.20,J,24,22,back=.29,rond=1.),None,'tissu2')
    V,F=lathe([(.045+.05,1.60),(.15,1.565),(.235,1.50),(.262,1.43),(.255,1.40)],32,(0,.035),(1.12,.82)); o=mk('pect',V,F); recalc(o); solid(o,.014); add(o,'spine_03','or')
    for k,r_ in enumerate((.0,.03)): V,F=tube([(math.cos(a)*(.262+r_*0)*1.13,.035+math.sin(a)*.262*.83,1.405-.03*k) for a in np.linspace(0,2*math.pi,33)],[.012]*33,8,cap=False); add(mk('tq',V,F),'spine_03','or')
    # capuche
    h=hz; V,F=lathe([(.17,h-.10),(.150,h-.03),(.142,h+.05),(.140,h+.12),(.125,h+.19),(.08,h+.235),(.002,h+.25)],30,(0,hy+.018),(1,1.12)); V=np.array(V)
    o=mk('capuche',V,[x for x in F if not (V[list(x)].mean(0)[1]<hy-.075 and V[list(x)].mean(0)[2]<h+.185 and abs(V[list(x)].mean(0)[0])<.095)]); recalc(o); solid(o,.012); add(o,'Head','tissu2')
    # masque d'or lisse, propre à chaque juge
    V=[];F=[];nx,nz=14,18
    for i in range(nz+1):
        for k in range(nx+1):
            u=k/nx*2-1; w=i/nz; z=h-.055+w*.245; wid=.088*math.sin(math.pi*(.16+.70*w))**.6; y=hy-.112-.030*(1-u*u)*math.sin(math.pi*w)-(.018*math.exp(-(u/.13)**2)*math.exp(-((w-.45)/.17)**2))+.014*math.exp(-((abs(u)-.42)/.2)**2-((w-.60)/.07)**2)+.05*abs(u)**2.6; V.append((u*wid,y,z))
    for i in range(nz):
        for k in range(nx): b=i*(nx+1)+k; F.append((b,b+1,b+nx+2,b+nx+1))
    o=mk('masque',V,F); solid(o,.008); add(o,'Head','or')
    ys=h-.055+.60*.245
    for q in(1,-1): V,F=tube([(q*(.020+.036*k),hy-.133+.014*k,ys+(.007*k if J!=2 else -.007*k)) for k in np.linspace(0,1,6)],[.0055,.007,.008,.007,.006,.003],6,ellip=(.7,1)); add(mk('oe',V,F),'Head','noir')
    # attribut : 1 Sonneur (cloche) 2 Jardinière (rameaux) 3 Orfèvre (disque) 4 Greffière (anneau brisé + aiguilles)
    A=[]
    if J==1: A.append(lathe([(.17,h+.16),(.150,h+.19),(.118,h+.26),(.108,h+.33),(.098,h+.365),(.072,h+.392),(.035,h+.405),(.022,h+.41),(.020,h+.44),(.002,h+.445)],30,(0,hy+.01)))
    if J==2:
        for i in range(11):
            a=(i-5)/5*1.25; p0=np.array([math.sin(a)*.12,hy+.02,h+.13+math.cos(a)*.10]); d=np.array([math.sin(a),.15,math.cos(a)]); l=.20+.10*math.cos(a*2); c=bez([p0,p0+d*l*.5+[.02,0,0],p0+d*l+[-.03*math.sin(i),0,0]],7); A.append(tube(c,np.linspace(.011,.003,7),6))
            for w in(3,5): s1=c[w]; dd=np.array([d[2]*(1 if i%2 else -1),0,abs(d[0])*.5+.4]); A.append(tube([s1,s1+dd*.045],[.005,.0015],5))
    if J==3:
        A.append(tube([(math.cos(a)*.185,hy+.10,h+.12+math.sin(a)*.185) for a in np.linspace(0,2*math.pi,41)],[.016]*41,8,cap=False))
        for i in range(12): a=2*math.pi*i/12; A.append(tube([(math.cos(a)*.10,hy+.10,h+.12+math.sin(a)*.10),(math.cos(a)*.18,hy+.10,h+.12+math.sin(a)*.18)],[.005,.009],6))
    if J==4:
        A.append(tube([(math.cos(a)*.23,hy+.09,h+.12+math.sin(a)*.23) for a in np.linspace(-.9,math.pi*1.62-.3,40)],[.013]*40,8))
        for i in range(9): a=math.pi*(.12+.76*i/8); l=.40 if i==4 else .33-.02*abs(i-4); A.append(tube([(math.cos(a)*.15,hy+.09,h+.12+math.sin(a)*.15),(math.cos(a)*l,hy+.09,h+.12+math.sin(a)*l)],[.007,.0015],6))
    V,F=merge(A); o=mk('coiffe',V,F); recalc(o); add(o,'Head','or'); bpy.data.objects.remove(me)
FN={'or':lambda m:m_or(m),'orp':lambda m:m_or(m,(.62,.50,.30),(.13,.09,.045),26.,(.22,.24,.20),.10),'blanc':lambda m:m_tissu(m,(.36,.335,.285),(.62,.59,.52),9.),'ivoire':lambda m:m_or(m,(.74,.69,.58),(.22,.18,.12),4.,(.4,.36,.28),.1),'noirmat':lambda m:m_tissu(m,(.030,.028,.028),(.070,.064,.058),16.),'or2':lambda m:m_or(m,(.36,.215,.075),(.05,.03,.015)),'bronze':lambda m:m_or(m,(.42,.25,.10),(.07,.045,.025),18.,(.10,.21,.17),.75),'maille':m_maille,'noir':m_noir,
 'tissu':lambda m:m_tissu(m,*{'garde':((.055,.045,.036),(.13,.105,.078)),'sonneur':((.030,.045,.040),(.075,.10,.088)),'juge1':((.03,.045,.04),(.075,.1,.09)),'juge2':((.05,.06,.045),(.13,.14,.11)),'juge3':((.05,.03,.02),(.12,.07,.045)),'juge4':((.16,.145,.12),(.33,.30,.25))}[K]),
 'tissu2':lambda m:m_tissu(m,(.022,.020,.018),(.055,.048,.04),7.)}
ks=list(dict.fromkeys(m for _,m in P)); M={k:bpy.data.materials.new(k) for k in ks}
for o,k in P: o.data.materials.clear(); o.data.materials.append(M[k]); 
nb=0
if not JUGE: P.sort(key=lambda x:x[0] is not me); nb=len(me.data.polygons)
for o,_ in P:
    for l in [l.name for l in o.data.uv_layers if o is not me]: o.data.uv_layers.remove(o.data.uv_layers[l])
O=join([o for o,_ in P],K); m=O.data
if not JUGE:  # corps caché sous l'armure : on allège
    import bmesh
bpy.context.view_layer.objects.active=O; tri=sum(len(p.vertices)-2 for p in m.polygons); cible=(24000 if AUBE else 14000) if not BIG else 22000
if tri>cible and JUGE is False:
    md=O.modifiers.new('d','DECIMATE'); md.ratio=cible/tri; bpy.ops.object.modifier_apply(modifier='d')
newuv(O,range(len(O.data.polygons)))
bake(O,[FN[k](M[k]) for k in ks],K,2048 if BIG or AUBE or K in('juge2','juge3','juge4') else 1024); export(arm,O,K)
z=1.95 if (BIG or JUGE) else 1.7
render(PV+K+'.png',[((0,-4.7,1.3),(0,0,1.0),60),((2.7,3.3,1.8),(0,0,1.0),60),((.6,-1.7,1.72),(0,0,1.66),62)],spp=16)
