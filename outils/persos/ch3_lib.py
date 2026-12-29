# Chapitre III : étoffes lourdes, capuches, glace. Complète armure.py
from armure import *
import bmesh,re
LOW='LOW' in os.environ; PT=0. if LOW else 1.   # version de foule : une seule peau, sans épaisseur
if LOW:
    def solid(o,th,arm=None): return o
    import armure as _a; _a.solid=solid
    _n=NT.n
    def _low(s,ty,**k):      # occlusion plus courte : une peau unique noircirait tout ce qu'un geste découvre
        if ty=='AmbientOcclusion': k['i_Distance']=k.get('i_Distance',.1)*.40
        return _n(s,ty,**k)
    NT.n=_low
def dec(o,n,brut=False):
    if LOW and not brut: n=n*(.30 if o.name.startswith(('pant','torse','corps','Super')) else .14)
    t=sum(len(p.vertices)-2 for p in o.data.polygons)
    if t>n: bpy.context.view_layer.objects.active=o; md=o.modifiers.new('d','DECIMATE'); md.ratio=n/t; bpy.ops.object.modifier_apply(modifier='d')
    return o
def envers(L):
    """double les étoffes d'une peau intérieure (perso.gdshader ne dessine pas l'envers)"""
    for o in L:
        if o.name.split('.')[0] in('haillon','chale','capuche'):
            bm=bmesh.new(); bm.from_mesh(o.data); r=bmesh.ops.duplicate(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:]); f=[x for x in r['geom'] if isinstance(x,bmesh.types.BMFace)]; bmesh.ops.reverse_faces(bm,faces=f); bm.normal_update()
            for v in {v for x in f for v in x.verts}: v.co+=v.normal*.004
            bm.to_mesh(o.data); bm.free()
GARDE=('capuche','robe','manteau','tunique','haillon','embleme','moufle','bottine','sangle','plaque')
POIDS={'pant':3.2,'ceint':.9,'col':.4,'fourrure':.5,'echarpe':.55,'ourlet':.45,'sac':.4,'torse':1.6,'visage':.6,'fib':.6,'barbe':.8,'c':.6}
def fond(L,n):
    """version de foule : soude les coutures, réduit chaque morceau selon son importance, laisse les jupes entières (une réduction les replie)"""
    T=lambda o:sum(len(p.vertices)-2 for p in o.data.polygons); nm=lambda o:re.sub(r'\W.*','',o.name)
    for o in L: bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0006); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(o.data); bm.free()
    J=[o for o in L if nm(o) in GARDE]; R=[o for o in L if o not in J]; w=lambda o:next((v for k,v in POIDS.items() if nm(o)==k or (len(k)>3 and nm(o).startswith(k))),1.) if o.name!='corps' else 2.; k=(n-sum(map(T,J)))/sum(T(o)*w(o) for o in R)
    for o in R: dec(o,max(6,T(o)*min(1,k*w(o))),True)
    print({o.name:T(o) for o in L})
def moufle(arm,s,k=1.):
    """main de foule : moufle à pouce, doigts repliés"""
    W=arm.data.bones['hand_'+s].head_local; M=arm.data.bones['middle_01_'+s].head_local; d=(M-W); L=d.length; q=1 if s=='l' else -1; Q=lambda t,z,y=0.: (W.x+d.x*t,W.y+d.y*t+y,W.z+d.z*t+z)
    a=tube([Q(-.35,0),Q(.25,0),Q(.85,-.002),Q(1.35,-.016),Q(1.62,-.040)],[.030*k,.037*k,.046*k,.040*k,.016*k],6,ellip=(1,.62)); b=tube([Q(.25,-.004,-.024*k),Q(.75,-.012,-.055*k),Q(1.12,-.022,-.058*k)],[.016*k,.017*k,.007*k],4)
    V,F=merge([a,b]); o=mk('moufle',V,F); recalc(o); bind(o,arm,'hand_'+s); return o
def bottine(arm,s,haut=.16,k=1.,r=.062):
    A=arm.data.bones['foot_'+s].head_local; T=arm.data.bones['ball_'+s].head_local; x=A.x; dx=(T.x-A.x)
    a=tube([(x,A.y+.004,haut),(x,A.y+.002,haut*.55+.03),(x+dx*.1,A.y-.012,.055)],[r*1.12*k,r*.98*k,r*k],7,cap=False); Y=A.y+.075*k; Z=T.y-.095*k
    b=tube([(x+dx*1.25*t,Y+(Z-Y)*t,h*k) for t,h in((0,.040),(.12,.046),(.42,.052),(.70,.044),(.92,.034),(1.,.028))],[.022*k,.046*k,.052*k,.054*k,.042*k,.016*k],8,ellip=(1.0,.84)); b[0][:,2]=np.maximum(b[0][:,2],.0)
    V,F=merge([a,b]); o=mk('bottine',V,F); recalc(o); v=verts(o); y=v[:,1]; t=np.clip((T.y+.02-y)/.04,0,1)*(v[:,2]<.12); c=np.clip((v[:,2]-.09)/.08,0,1); bind(o,arm,{'ball_'+s:t,'calf_'+s:c*(1-t),'foot_'+s:(1-c)*(1-t)}); return o
def moveb(arm,d,me=None):
    """décale des os au repos (sans tourner) : dos voûté"""
    bpy.context.view_layer.objects.active=arm; bpy.ops.object.mode_set(mode='EDIT')
    for n,v in d.items(): e=arm.data.edit_bones[n]; e.use_connect=False; e.translate(Vector(v))
    bpy.ops.object.mode_set(mode='OBJECT')
def grid(rows,cols,f,wrap=False):
    V=[];F=[]
    for i in range(rows+1):
        for k in range(cols+(0 if wrap else 1)): V.append(f(i/rows,k/cols))
    c=cols if wrap else cols+1
    for i in range(rows):
        for k in range(cols): b=i*c+k; q=i*c+(k+1)%c; F.append((b,q,q+c,b+c))
    return np.array(V),F
def capuche(H,W=.128,top=.25,av=.17,ar=.17,bas=-.115,k=1.,cols=32,rows=19,seed=0,pointe=.03,th=.014,evase=1.):
    """capuche ovoïde : bord avant courbe et affaissé, sommet vers l'arrière, étoffe qui retombe en plis sur la nuque"""
    if LOW: cols,rows=14,9
    hx,hy,hz=H; r=np.random.default_rng(seed); ph=r.uniform(0,6,4); ym=.030; zm=.070; T=top+.012+pointe*.5; sm=lambda x,a,b:(lambda t:t*t*(3-2*t))(min(1,max(0,(x-a)/(b-a)))); FR=.44
    def f(u,q):
        a=(q*2-1); s=1 if a>0 else -1; b=abs(a); lim=.62
        if u<FR: t=u/FR; y=-av+(ym+av)*t; ro=1-.13*(1-t)**2; zt=T-.078*(1-t)**2.3            # du bord au sommet du crâne
        else: t=(u-FR)/(1-FR)*math.pi/2; y=ym+(ar-ym)*math.sin(t); ro=max(0,math.cos(t))**.92 if u<.999 else 0.; zt=zm+(T-zm)*max(0,math.cos(t))**.80      # calotte arrière
        ba=max(0,(u-FR)/(1-FR)); w=W*ro
        if b<lim: g=b/lim*math.pi/2; x=w*math.sin(g); z=zm+(zt-zm)*math.cos(g)**.94; l=0.
        else: g=(b-lim)/(1-lim); l=g; x=w*(1-.13*math.sin(g*math.pi)*(1-ba)+.20*g*g*(1-ba*(1-evase)))+.052*evase*ba*g*g*(1-ba**6); z=zm+(bas-.050*ba*ba-zm)*g
        # bord avant : visière basse au front, tempes en retrait, retour vers le col
        e=(1-u)**2.2; y+=e*(.010*math.cos(b*math.pi/2)**2-.016*math.exp(-((b-.36)/.17)**2)+.034*sm(b,.42,.76)-.026*sm(b,.80,1.)); z-=(1-u)**4*(.016*math.exp(-(a/.17)**2)+.007*math.sin(a*7+ph[2]))
        # nuque : l'étoffe se creuse sous le crâne puis s'écarte en plis tombants
        nu=math.sin(ba*math.pi/2)**2; y+=nu*(l*l*(.034*evase-.050*(1-evase))-.026*math.exp(-((z+.020)/.060)**2)); d=(0 if LOW else .0125*evase)*math.cos((1-ba)*math.pi/2*6.2)*sm(l,.02,.75)*sm(ba,.05,.45)+.005*math.sin(a*11+ph[1])*(1-e)*sm(b,.1,.4)*(1-ba**3)
        n=np.array((x*s/max(W,.01),(y-ym)/max(ar,.01)*.9,(z-zm)/max(T,.01)*(1 if z>zm else 0))); n=n/max(1e-6,np.linalg.norm(n)); return (hx+(s*x+n[0]*d)*k,hy+(y+n[1]*d)*k,hz+(z+n[2]*d)*k)
    V,F=grid(rows,cols,f); o=mk('capuche',V,F); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=[v for v in bm.verts if abs(v.co.x-hx)<.006*k and v.co.y>hy+.04*k],dist=.0012*k); bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=.0002); bm.to_mesh(o.data); bm.free(); recalc(o); bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    if sum((v.normal.dot(v.co-Vector((hx,hy,hz+.08*k))) for v in bm.verts))<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    bm.to_mesh(o.data); bm.free(); bpy.context.view_layer.objects.active=o
    if not LOW: md=o.modifiers.new('s','SOLIDIFY'); md.thickness=th*k; md.offset=-1; bpy.ops.object.modifier_apply(modifier='s')
    # bord roulé
    R=[f(0,q) for q in np.linspace(0,1,cols+1)]; V2,F2=tube(R,[.011*k]*len(R),6); b=mk('ourlet',V2,F2); o.data.shade_smooth(); return [o,b]
def lie_capuche(L,arm,H,k=1.):
    """le bas de la capuche reste sur la nuque quand la tête s'incline"""
    for o in L:
        v=verts(o); n=np.clip((.045*k-(v[:,2]-H[2]))/(.15*k),0,1)*np.clip((v[:,1]-H[1]+.055*k)/(.115*k),0,1); n=n*n*(3-2*n)*.75; bind(o,arm,{'Head':1-n,'neck_01':n*.55,'spine_03':n*.45})
    return L
def visage(H,k=1.):
    V,F=lathe([(.002,-.05),(.045,-.035),(.068,.0),(.078,.06),(.080,.11),(.066,.16),(.036,.19),(.002,.198)],16,(0,0),(1,1.12)); V=V*k+np.array([H[0],H[1]-.012*k,H[2]]); o=mk('visage',V,F); recalc(o); return o
def chale(U,zn,LS,LF,LB,cy=.03,seed=0,seg=48,rows=10,plis=.013,r0=.085,yav=.185,yar=.175,arm_r=.085,pointu=0.,th=.011,effil=.02):
    """châle, pèlerine : suit le bras sur les côtés (pose en T), tombe devant et derrière"""
    r=np.random.default_rng(seed); ph=r.uniform(0,6,5); irr=r.uniform(-1,1,seg)
    def f(t,k):
        a=2*math.pi*k; c,s=math.cos(a),math.sin(a); w=abs(c)**2.1; X=r0+(U[0]+LS-r0)*t**.92; Yf=(yav if s<0 else yar); Y=r0*.95+(Yf-r0*.95)*min(1,(t*2.6))**.7+.02*t
        L=(LF if s<0 else LB)*(1+pointu*max(0,abs(s)-.75)*3*t); d=L*t**1.12; zs=zn+(U[2]+arm_r-zn)*min(1,t*(U[0]+LS)/max(U[0],.01))**.85-.03*max(0,t-.6)
        pl=plis*t**.8*(math.sin(a*9+ph[0])+.6*math.sin(a*15+ph[1]+t*2)+.45*math.sin(a*23+ph[2]))*(1-w*.55); ce=1-.38*(1-min(1,pointu*1.8))*min(1,t*1.8); x=math.copysign(abs(c)**ce,c)*(X+pl*.6); y=cy+math.copysign(abs(s)**(ce*.5+.5),s)*(Y+pl); z=(zn-d)*(1-w)+zs*w
        if t>.99: z+=effil*irr[int(round(k*seg))%seg]*(1-.6*w)
        return (x,y,z)
    V,F=grid(rows,seg,f,True); o=mk('chale',V,F); recalc(o); solid(o,th); return o
def lie_epaules(o,arm,U,pel=0.,t0=-.05,t1=.10):
    v=verts(o); x=np.abs(v[:,0]); e=np.clip((x-(U[0]+t0))/(t1-t0),0,1); e=e*e*(3-2*e); e*=1-.92*np.clip((U[2]+.035-v[:,2])/.13,0,1); L=v[:,0]>0; cl=np.clip(1-np.abs(x-U[0]*.62)/.10,0,1)*(1-e)*.55; bas=np.clip((1.30-v[:,2])/.30,0,1)*(1-e)
    bind(o,arm,{'upperarm_l':e*L,'upperarm_r':e*~L,'clavicle_l':cl*L,'clavicle_r':cl*~L,'spine_03':(1-e-cl)*(1-bas),'spine_01':(1-e-cl)*bas}); return o
def manches(arm,seed=0,r=.070,ev=.055,plis=.010,th=.008,n=20,seg=16,cut=1.,sous=0.):
    O=[]; q_=np.random.default_rng(seed)   # sous : longueur d'épaule couverte par la pèlerine, où la manche s'affine
    for s in 'lr':
        U,E,W=[arm.data.bones[b+s].head_local for b in('upperarm_','lowerarm_','hand_')]; pts=[];rad=[]
        for k in np.linspace(0,cut,n):
            p=(U+(U-E).normalized()*.05).lerp(E,k*2) if k<.5 else E.lerp(W,(k-.5)*2); pts.append((p.x,p.y,p.z-.30*ev*max(0,k-.5))); rad.append(r*(1+.18*math.exp(-((k-.5)/.12)**2))+ev*max(0,k-.45)**1.3*1.7+plis*(math.sin(k*41+q_.uniform(0,1))+.6*math.sin(k*67))*(.35+.65*math.exp(-((k-.52)/.22)**2)))
        if sous: rad=[q*(1-.42*float(np.clip((sous-(abs(p[0])-abs(U.x)))/.06,0,1))) for p,q in zip(pts,rad)]
        V,F=tube(pts,rad,seg,.02,seed+1,cap=False,ellip=(1,1.12)); o=mk('manche'+s,V,F); recalc(o); solid(o,th); v=verts(o); k=np.abs(v[:,0]); e=np.clip((k-abs(E.x)+.05)/.10,0,1); cl=np.clip((abs(U.x)+.04-k)/.08,0,1); bind(o,arm,{'clavicle_'+s:cl*.6,'upperarm_'+s:(1-e)*(1-cl*.6),'lowerarm_'+s:e*(1-cl*.6)}); O.append(o)
    return O
def echarpe(H,k=1.,r=.105,tours=3,seed=0,z=-.075,haut=.05,bout=True,ep=.030,dans=.100):
    r_=np.random.default_rng(seed); L=[]
    for i in range(tours):
        ph=r_.uniform(0,6); P=[((r+.012*(tours-i)+.006*math.sin(a*3+ph))*math.cos(a)*1.02,-.004+(r+.012*(tours-i)+.006*math.sin(a*2+ph))*math.sin(a)*1.12-.012,z+haut*i+.014*math.sin(a+ph)-.012*math.sin(a*2)) for a in np.linspace(0,2*math.pi,25)]; L.append(tube(P,[ep*(1+.14*math.sin(j*1.7+ph)) for j in range(25)],9,cap=False,ellip=(.72,1.15)))
    V,F=merge(L); V=np.array(V,float); ax=np.abs(V[:,0]); m=dans*.8; V[:,0]=np.sign(V[:,0])*np.where(ax>m,m+(dans-m)*np.tanh((ax-m)/(dans-m)),ax)   # l'écharpe reste sous la capuche
    o=mk('echarpe',V*k+np.array(H),F); recalc(o); return o
def cristal(p,d,L,r,seed=0,n=6):
    """aiguille de glace à facettes"""
    q=np.random.default_rng(seed); d=np.array(d,float); d/=np.linalg.norm(d); a=np.cross(d,[.3,.9,.2]); a/=np.linalg.norm(a); b=np.cross(d,a); V=[];F=[]; J=q.uniform(.75,1.2,n)
    for t,w in((-.12,.75),(.0,1.),(.62,.80)):
        for k in range(n): f=2*math.pi*k/n; V.append(np.array(p)+d*L*t+(a*math.cos(f)+b*math.sin(f))*r*w*J[k])
    V.append(np.array(p)+d*L+a*r*.25*q.uniform(-1,1))
    for i in range(2):
        for k in range(n): F.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
    for k in range(n): F.append((2*n+k,2*n+(k+1)%n,3*n))
    return np.array(V),F
# ------------------------------------------------ matières
def m_laine(mt,a,b,sc=6.5,plis=1.,galon=None,rapiece=None,rayures=None,givre=.5,rough=.92):
    """laine foulée : trame, grands plis cuits dans la normale, usure, ourlet givré, galon tissé"""
    t=NT(mt); p=t.pos(); X=t.n('SeparateXYZ',i_0=p).outputs; z=X[2]
    h=t.img(PH+'rough_linen_h.jpg',sc); fz=t.n('TexNoise',i_Vector=t.vm('MULTIPLY',p,(19,19,2.1)),i_Scale=1.,i_Detail=3.,i_Roughness=.45,i_Distortion=.35).outputs[0]
    ht=t.m('ADD',t.m('MULTIPLY',h,.05),t.m('ADD',t.m('MULTIPLY',fz,.9*plis),t.m('MULTIPLY',t.noise(55.,3),.08))); 
    c=t.mix(t.ss(t.noise(4.,7),.33,.68),a,b); c=t.mix(t.ss(fz,.38,.62,.45,0),c,tuple(x*.45 for x in a)); c=t.mix(t.ss(h,.40,.8,0,.13),c,tuple(min(1,x*1.5) for x in b))
    if rapiece:
        q=t.n('TexVoronoi',feature='F1',i_Vector=t.vm('MULTIPLY',p,(1,1,.75)),i_Scale=6.5,i_Randomness=.9); v=t.n('SeparateColor',i_0=q.outputs[1]).outputs; ed=t.n('TexVoronoi',feature='DISTANCE_TO_EDGE',i_Vector=t.vm('MULTIPLY',p,(1,1,.75)),i_Scale=6.5,i_Randomness=.9).outputs[0]
        on=t.ss(v[0],.60,.62); c=t.mix(on,c,t.mix(t.ss(v[1],.45,.55),*rapiece)); cout=t.m('MULTIPLY',t.m('MULTIPLY',t.ss(t.m('ABSOLUTE',t.m('SUBTRACT',ed,.045)),.006,.016,1,0),on),t.ss(t.n('TexWave',i_Vector=t.vm('MULTIPLY',p,(1,1,1)),i_Scale=26.,bands_direction='DIAGONAL').outputs[1],.4,.6)); c=t.mix(cout,c,(.40,.33,.22)); ht=t.m('ADD',ht,t.m('MULTIPLY',t.m('MULTIPLY',on,t.ss(ed,.0,.04)),.35))
    if rayures: c=t.mix(t.m('MULTIPLY',t.ss(t.m('ABSOLUTE',t.m('SUBTRACT',t.m('FRACT',t.m('MULTIPLY',z,rayures[1])),.5)),.12,.16,1,0),.8),c,rayures[0])
    if galon:
        g0,g1,cg=galon; bd=t.m('MULTIPLY',t.ss(z,g0,g0+.004),t.ss(z,g1-.004,g1,1,0)); ang=t.m('ARCTAN2',X[1],X[0]); tri=t.m('ABSOLUTE',t.m('SUBTRACT',t.m('FRACT',t.m('MULTIPLY',ang,9.)),.5)); zg=t.m('ABSOLUTE',t.m('SUBTRACT',t.m('DIVIDE',t.m('SUBTRACT',z,g0),g1-g0),t.m('ADD',.22,t.m('MULTIPLY',tri,1.1)))); lig=t.m('MAXIMUM',t.ss(zg,.08,.13,1,0),t.ss(t.m('ABSOLUTE',t.m('SUBTRACT',t.m('DIVIDE',t.m('SUBTRACT',z,g0),g1-g0),.5)),.42,.45)); c=t.mix(bd,c,tuple(x*.5 for x in a)); c=t.mix(t.m('MULTIPLY',bd,lig),c,cg)
    ao=t.n('AmbientOcclusion',samples=4,i_Distance=.14).outputs[1]; c=t.mix(t.ss(ao,.25,.95,.62,0),c,(.012,.010,.009))
    c=t.mix(t.m('MULTIPLY',t.ss(z,.0,.42,1,0),.55),c,(.045,.038,.031))
    if givre: gv=t.m('MULTIPLY',t.ss(z,.02,.26,1,0),t.ss(t.noise(26.,5),.46,.66)); c=t.mix(t.m('MULTIPLY',gv,givre),c,(.52,.54,.52))
    bp=t.n('Bump',i_Strength=.8,i_Distance=.017,i_Height=ht).outputs[0]
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=rough,i_2=0.).outputs[0]},bp)
def m_cuir(mt,a=(.050,.034,.022),b=(.12,.082,.05)):
    t=NT(mt); h=t.img(PH+'leather_red_02_h.jpg',4.); ao=t.n('AmbientOcclusion',samples=4,i_Distance=.1).outputs[1]; pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.50,.57,0,PT); c=t.mix(t.ss(t.noise(8.,6),.35,.7),a,b); c=t.mix(t.m('MULTIPLY',pt,.10),c,tuple(x*1.6 for x in b)); c=t.mix(t.ss(ao,.3,.95,.6,0),c,(.01,.008,.006))
    z=t.n('SeparateXYZ',i_0=t.pos()).outputs[2]; c=t.mix(t.m('MULTIPLY',t.ss(z,.0,.13,.7,0),t.ss(t.noise(30.,4),.48,.66)),c,(.40,.41,.39)); bp=t.n('Bump',i_Strength=.7,i_Distance=.004,i_Height=h).outputs[0]
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=.62,i_2=0.).outputs[0]},bp)
def m_vide(mt):
    t=NT(mt); return (mt,t,{'d':t.mix(0.,(.006,.0055,.005),(0,0,0)),'orm':t.n('CombineColor',i_0=.25,i_1=1.,i_2=0.).outputs[0]},None)
def m_glace(mt,clair=(.46,.56,.56),sombre=(.035,.075,.082),blanc=.55,sc=1.):
    """glace de tombe : fond sombre, veines blanches, givre sur le dessus"""
    t=NT(mt); p=t.pos(); ao=t.n('AmbientOcclusion',samples=4,i_Distance=.12).outputs[1]; n1=t.n('TexNoise',i_Vector=p,i_Scale=4.5*sc,i_Detail=7.,i_Roughness=.6,i_Distortion=.8).outputs[0]
    ed=t.n('TexVoronoi',feature='DISTANCE_TO_EDGE',i_Vector=t.vm('ADD',p,t.vm('SCALE',t.n('TexNoise',i_Vector=p,i_Scale=7.*sc).outputs[1],.10)),i_Scale=8.5*sc).outputs[0]; ve=t.ss(ed,.0,.035,1,0); pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.53,.63,0,PT)
    c=t.mix(t.ss(n1,.34,.68),sombre,tuple((x+y)*.27 for x,y in zip(clair,sombre))); c=t.mix(t.m('MULTIPLY',ve,.6),c,clair); c=t.mix(t.m('MULTIPLY',pt,.50),c,(.40,.49,.50))
    nz=t.n('SeparateXYZ',i_0=t.n('NewGeometry').outputs['Normal']).outputs[2]; gv=t.m('MULTIPLY',t.ss(t.m('ADD',nz,t.m('MULTIPLY',t.noise(24.,5),1.1)),1.0,1.45),blanc*1.5,clamp=True); c=t.mix(gv,c,(.40,.46,.47)); c=t.mix(t.ss(ao,.2,.9,.6,0),c,tuple(x*.4 for x in sombre))
    ht=t.m('ADD',t.m('MULTIPLY',ve,-.5),t.m('ADD',t.m('MULTIPLY',n1,.7),t.m('MULTIPLY',t.noise(38.,4),.18))); bp=t.n('Bump',i_Strength=.8,i_Distance=.010,i_Height=ht).outputs[0]
    ro=t.m('ADD',.14,t.m('ADD',t.m('MULTIPLY',gv,.62),t.m('MULTIPLY',n1,.18)))
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=ro,i_2=0.).outputs[0]},bp)
def m_noiror(mt,tone=(.045,.040,.036),dark=(.012,.011,.010),veine=(.78,.50,.17)):
    """acier basalte réparé à l'or : les fêlures sont coulées d'or"""
    t=NT(mt); p=t.pos(); ao=t.n('AmbientOcclusion',samples=4,i_Distance=.12).outputs[1]; pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.50,.57,0,PT)
    w=t.vm('ADD',p,t.vm('SCALE',t.n('TexNoise',i_Vector=p,i_Scale=9.,i_Detail=4.).outputs[1],.075)); ed=t.n('TexVoronoi',feature='DISTANCE_TO_EDGE',i_Vector=w,i_Scale=4.6).outputs[0]; zone=t.ss(t.noise(3.1,2),.47,.55); ve=t.m('MULTIPLY',t.ss(ed,.006,.022,1,0),zone); br=t.m('MULTIPLY',t.ss(ed,.02,.06,1,0),zone)
    sc=t.img(PH+'metal_plate_h.jpg',2.2); ham=t.n('TexVoronoi',feature='SMOOTH_F1',i_Vector=p,i_Scale=38.).outputs[0]; ht=t.m('ADD',t.m('ADD',t.m('MULTIPLY',ham,.4),t.m('MULTIPLY',sc,.3)),t.m('ADD',t.m('MULTIPLY',ve,.9),t.m('MULTIPLY',br,-.35))); bp=t.n('Bump',i_Strength=.75,i_Distance=.0045,i_Height=ht).outputs[0]
    di=t.m('MAXIMUM',t.ss(ao,.35,.95,1,0),t.ss(t.noise(5.,6),.5,.75,0,.6)); c=t.mix(di,tone,dark); c=t.mix(t.m('MULTIPLY',pt,.55),c,(.20,.17,.14)); c=t.mix(ve,c,veine)
    ro=t.m('ADD',t.m('ADD',.47,t.m('MULTIPLY',di,.24)),t.m('MULTIPLY',ve,-.04)); return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=ro,i_2=t.m('MAXIMUM',ve,.75)).outputs[0]},bp)
def jupe(name,arm,z0,z1,r0,r1,seg=48,rows=12,cy=.02,folds=.10,seed=0,ell=(1.08,.90),flare=1.1,np_=13,eff=.03,ouvert=0.):
    """robe à plis lourds : tuyaux inégaux qui naissent à la taille et s'ouvrent vers l'ourlet"""
    q=np.random.default_rng(seed); W=q.uniform(.6,1.5,np_); A=np.cumsum(W)/W.sum()*2*math.pi; A0=np.concatenate([[0],A[:-1]]); am=q.uniform(.55,1.25,np_); nz=q.uniform(-1,1,seg)
    def fold(a,t):
        a%=2*math.pi; i=int(np.searchsorted(A,a,side='right'))%np_; g=(a-A0[i])/(A[i]-A0[i]); tu=math.sin(math.pi*g)**.75-.62; return folds*am[i]*tu*(.10+.90*t**.9)+.012*math.sin(a*5+t*7+seed)*t
    if LOW: seg=26; rows=min(5,max(4,rows//2)); folds*=.6; nz=nz[:seg]
    pr=[(r0+(r1-r0)*(i/rows)**flare,z0+(z1-z0)*i/rows) for i in range(rows+1)]; V,F=lathe(pr,seg,(0,cy),ell,fold); V[-seg:,2]+=eff*nz
    if ouvert:
        F=[f for f in F if not (abs(V[list(f)].mean(0)[0])<ouvert*(z0-V[list(f)].mean(0)[2]) and V[list(f)].mean(0)[1]<cy)]
    o=mk(name,V,F); recalc(o)
    if eff>.05: dechire(o,.03,1,seed,lambda c:c.z>z0-.05)
    solid(o,.011); v=verts(o); t=np.clip((z0-.05-v[:,2])/(z0-z1),0,1); s=np.clip(v[:,0]/.12,-1,1)*.5+.5; s=s*s*(3-2*s); leg=np.clip(t*1.25,0,.88); kz=.54; cf=np.clip((kz+.05-v[:,2])/.45,0,.80); h=np.clip((v[:,2]-1.04)/.10,0,1)
    bind(o,arm,{'spine_01':(1-leg)*h,'pelvis':(1-leg)*(1-h),'thigh_l':leg*(1-cf)*s,'thigh_r':leg*(1-cf)*(1-s),'calf_l':leg*cf*s,'calf_r':leg*cf*(1-s)}); return o

def dechire(o,jit=.008,it=3,seed=0,garde=None):
    """bords arrachés : adoucit l'escalier des faces ôtées puis ébrèche"""
    q=np.random.default_rng(seed); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS'); B_=[v for v in bm.verts if v.is_boundary and (garde is None or not garde(v.co))]; st=set(B_)
    for _ in range(it):
        N={v:sum((e.other_vert(v).co for e in v.link_edges if e.is_boundary),Vector())/max(1,sum(e.is_boundary for e in v.link_edges)) for v in B_}
        for v in B_: v.co=v.co.lerp(N[v],.5)
    for v in B_:
        t=[e.other_vert(v).co-v.co for e in v.link_edges if not e.is_boundary]
        if t: v.co+=t[0].normalized()*q.uniform(-.2,1.)*jit
    bm.to_mesh(o.data); bm.free(); return o

def m_vieux(mt,tone=(.160,.102,.053),dark=(.032,.024,.016),vert=1.):
    """bronze de cloche vieilli : martelé, brun terne, vert-de-gris dans les creux, métal seulement là où l'usure l'a mis à nu"""
    t=NT(mt); p=t.pos(); z=t.n('SeparateXYZ',i_0=p).outputs[2]; ao=t.n('AmbientOcclusion',samples=6,i_Distance=.05).outputs[1]; pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.505,.575,0,PT)
    ham=t.n('TexVoronoi',feature='SMOOTH_F1',i_Vector=p,i_Scale=46.).outputs[0]; n1=t.noise(5.5,7,rough=.6); n2=t.noise(21.,6,rough=.6); ray=t.img(PH+'metal_plate_h.jpg',2.6)
    cr=t.m('MAXIMUM',t.ss(ao,.45,.95,1,0),t.ss(t.m('ADD',n1,t.m('MULTIPLY',n2,.45)),.66,.90)); vd=t.m('MULTIPLY',t.m('MULTIPLY',cr,t.ss(n2,.36,.56,.25,1)),.88*vert); us=t.m('MAXIMUM',pt,t.ss(t.noise(12.,5),.60,.76,0,.55))
    c=t.mix(t.ss(n1,.30,.70),tone,dark); c=t.mix(t.m('MULTIPLY',us,.55),c,tuple(min(1,x*1.7) for x in tone)); c=t.mix(t.ss(ao,.2,.7,.75,0),c,(.012,.011,.009)); c=t.mix(vd,c,t.mix(t.ss(n2,.4,.65),(.034,.066,.056),(.074,.122,.102)))
    ht=t.m('ADD',t.m('ADD',t.m('MULTIPLY',ham,.55),t.m('MULTIPLY',ray,.25)),t.m('ADD',t.m('MULTIPLY',vd,.22),t.m('MULTIPLY',n2,.22))); bp=t.n('Bump',i_Strength=.8,i_Distance=.0050,i_Height=ht).outputs[0]
    ro=t.m('ADD',t.m('ADD',.52,t.m('MULTIPLY',us,-.07)),t.m('ADD',t.m('MULTIPLY',vd,.18),t.m('MULTIPLY',n1,.08))); me_=t.m('ADD',.30,t.m('SUBTRACT',t.m('MULTIPLY',us,.62),t.m('MULTIPLY',vd,.30)),clamp=True); me_=t.m('MAXIMUM',me_,t.ss(vd,.0,.35,.62,.0))
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=ro,i_2=me_).outputs[0]},bp)

def seul(o):
    """ne garde que le plus grand morceau d'un seul tenant"""
    bm=bmesh.new(); bm.from_mesh(o.data); vu=set(); L=[]
    for v in bm.verts:
        if v in vu: continue
        st=[v]; vu.add(v); c=[]
        while st:
            a=st.pop(); c.append(a)
            for e in a.link_edges:
                b=e.other_vert(a)
                if b not in vu: vu.add(b); st.append(b)
        L.append(c)
    L.sort(key=len); bmesh.ops.delete(bm,geom=[v for c in L[:-1] for v in c],context='VERTS'); bm.to_mesh(o.data); bm.free(); return o
