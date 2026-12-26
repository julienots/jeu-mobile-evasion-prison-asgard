from lib import *
# ---------- matières or / bronze / tissu / maille
def m_or(mt,tone=(.58,.36,.115),dark=(.10,.055,.022),grav=30.,patine=(.10,.17,.14),pat=.25):
    t=NT(mt); p=t.pos(); s=t.n('SeparateXYZ',i_0=p); 
    # gravure : anneaux brisés + bandes
    w=t.n('TexWave',wave_type='BANDS',bands_direction='Z',i_Vector=p,i_Scale=grav,i_Distortion=0.).outputs[1]
    vo=t.n('TexVoronoi',feature='F1',i_Vector=p,i_Scale=17.).outputs[0]; zz=t.m('ADD',s.outputs[2],t.m('MULTIPLY',t.n('TexWave',wave_type='BANDS',bands_direction='X',wave_profile='TRI',i_Vector=p,i_Scale=9.).outputs[1],.012)); rg=t.m('MAXIMUM',t.ss(t.m('ABSOLUTE',t.m('SUBTRACT',t.m('FRACT',t.m('MULTIPLY',zz,13.)),.5)),.0,.07,1,0),t.ss(t.m('ABSOLUTE',t.m('SUBTRACT',t.m('FRACT',t.m('MULTIPLY',s.outputs[2],13.)),.12)),.0,.035,1,0))
    zone=t.ss(t.noise(2.2,1),.50,.54); gr=t.m('MULTIPLY',rg,zone); sc=t.img(PH+'metal_plate_h.jpg',2.2); ham=t.n('TexVoronoi',feature='SMOOTH_F1',i_Vector=p,i_Scale=42.).outputs[0]
    ht=t.m('ADD',t.m('SUBTRACT',t.m('MULTIPLY',ham,.35),t.m('MULTIPLY',gr,.9)),t.m('ADD',t.m('MULTIPLY',sc,.3),t.m('MULTIPLY',t.noise(90.,3),.1)))
    bp=t.n('Bump',i_Strength=.75,i_Distance=.0045,i_Height=ht).outputs[0]
    ao=t.n('AmbientOcclusion',samples=4,i_Distance=.12).outputs[1]; pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.50,.56)
    di=t.m('MAXIMUM',t.ss(ao,.35,.95,1,0),t.m('MULTIPLY',gr,.55)); di=t.m('MAXIMUM',di,t.ss(t.noise(4.5,6,rough=.55),.54,.74,0,.6))
    c=t.mix(di,tone,dark); c=t.mix(t.m('MULTIPLY',t.ss(t.noise(9.,6),.56,.7),pat),c,patine); c=t.mix(t.m('MULTIPLY',pt,.6),c,tuple(min(1,x*1.5) for x in tone))
    ro=t.m('ADD',t.m('ADD',.24,t.m('MULTIPLY',di,.4)),t.m('MULTIPLY',t.img(PH+'metal_plate_r.jpg',2.2),.14)); me_=t.m('SUBTRACT',1.,t.m('MULTIPLY',di,.35))
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=ro,i_2=me_).outputs[0]},bp)
def m_tissu(mt,a=(.045,.040,.036),b=(.10,.088,.072),sc=7.,uvn=False,metal=0.,rough=.86):
    t=NT(mt); h=t.img(PH+'rough_linen_h.jpg',sc); bp=t.n('Bump',i_Strength=.7,i_Distance=.003,i_Height=h).outputs[0]; ao=t.n('AmbientOcclusion',samples=4,i_Distance=.15).outputs[1]
    c=t.mix(t.ss(t.noise(5.,7),.35,.7),a,b); c=t.mix(1.,c,t.n('CombineColor',i_0=ao,i_1=ao,i_2=ao).outputs[0],'MULTIPLY')
    z=t.n('SeparateXYZ',i_0=t.pos()).outputs[2]; c=t.mix(t.ss(z,.0,.45,.65,0),c,(.05,.042,.034))
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=rough,i_2=metal).outputs[0]},bp)
def m_maille(mt):
    t=NT(mt); p=t.pos(); v=t.n('TexVoronoi',feature='F1',i_Vector=t.vm('MULTIPLY',p,(1,1,1.5)),i_Scale=95.,i_Randomness=.25).outputs[0]; r=t.ss(t.m('ABSOLUTE',t.m('SUBTRACT',v,.42)),.0,.2,1,0)
    bp=t.n('Bump',i_Strength=1.,i_Distance=.003,i_Height=r).outputs[0]; ao=t.n('AmbientOcclusion',samples=4,i_Distance=.12).outputs[1]
    c=t.mix(r,(.012,.011,.010),(.17,.15,.12)); c=t.mix(1.,c,t.n('CombineColor',i_0=ao,i_1=ao,i_2=ao).outputs[0],'MULTIPLY')
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=.42,i_2=t.m('MULTIPLY',r,.9)).outputs[0]},bp)
def m_noir(mt):
    t=NT(mt); return (mt,t,{'d':t.n('RGB').outputs[0] if 0 else t.mix(0.,(.004,.004,.004),(0,0,0)),'orm':t.n('CombineColor',i_0=1.,i_1=.9,i_2=0.).outputs[0]},None)
# ---------- pièces
def shell(me,arm,sel,off,name,thick=.012,smooth=2,shape=None):
    """plaque d'armure : portion du corps décollée, lissée, épaissie, garde les poids"""
    import bmesh
    o=me.copy(); o.data=me.data.copy(); o.name=name; bpy.context.scene.collection.objects.link(o)
    for m in list(o.modifiers): o.modifiers.remove(m)
    v=verts(o); n=norms(o); W,G=weights(o); s=sel(v,W,G)
    v2=v+n*off; setv(o,v2 if shape is None else shape(v2,n))
    bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if not all(s[x.index] for x in f.verts)],context='FACES')
    isl=[]; seen=set()
    for f in bm.faces:
        if f in seen: continue
        st=[f]; comp=[]; seen.add(f)
        while st:
            a=st.pop(); comp.append(a)
            for e in a.edges:
                for b in e.link_faces:
                    if b not in seen: seen.add(b); st.append(b)
        isl.append(comp)
    small=[f for c in isl if len(c)<25 for f in c]; bmesh.ops.delete(bm,geom=small,context='FACES')
    for _ in range(smooth): bmesh.ops.smooth_vert(bm,verts=bm.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.to_mesh(o.data); bm.free(); o.data.materials.clear()
    bpy.context.view_layer.objects.active=o
    if thick: md=o.modifiers.new('s','SOLIDIFY'); md.thickness=thick; md.offset=1; md.use_rim=True; bpy.ops.object.modifier_apply(modifier='s')
    o.data.shade_smooth(); return o
def dome(c,ax,r,h,seg=16,rings=6,lip=.0,flat=(1,1)):
    """calotte (épaulière, casque...)"""
    c=np.array(c,float); d=np.array(ax,float); d/=np.linalg.norm(d); a=np.cross(d,[0,1,0]); a/=np.linalg.norm(a); b=np.cross(d,a); V=[];F=[]
    for i in range(rings+1):
        t=i/rings*math.pi/2; q=math.sin(t)*r*(1+ (lip if i==rings else 0)); z=math.cos(t)*h
        for k in range(seg): f=2*math.pi*k/seg; V.append(c+d*z+a*math.cos(f)*q*flat[0]+b*math.sin(f)*q*flat[1])
    for i in range(rings):
        for k in range(seg): F.append((i*seg+k,(i+1)*seg+k,(i+1)*seg+(k+1)%seg,i*seg+(k+1)%seg))
    return np.array(V),F
def solid(o,th,arm=None):
    bpy.context.view_layer.objects.active=o; md=o.modifiers.new('s','SOLIDIFY'); md.thickness=th; md.offset=0; bpy.ops.object.modifier_apply(modifier='s'); return o
def lathe(prof,seg=28,c=(0,0),ell=(1,1),fold=None):
    V=[];F=[]
    for i,(r,z) in enumerate(prof):
        for k in range(seg):
            a=2*math.pi*k/seg; q=r*(1+(fold(a,i/(len(prof)-1)) if fold else 0)); V.append((c[0]+math.cos(a)*q*ell[0],c[1]+math.sin(a)*q*ell[1],z))
    for i in range(len(prof)-1):
        for k in range(seg): F.append((i*seg+k,i*seg+(k+1)%seg,(i+1)*seg+(k+1)%seg,(i+1)*seg+k))
    return np.array(V),F
def merge(L):
    V=[];F=[];k=0
    for a,b in L: V.append(a); F+=[tuple(int(i)+k for i in f) for f in b]; k+=len(a)
    return np.vstack(V),F
def robe(name,z0,z1,r0,r1,seg=48,rows=12,cy=.03,folds=.07,seed=0,open_=0.,ell=(1.08,.95),arm=None,flare=1.4):
    q=np.random.default_rng(seed); ph=q.uniform(0,6,4); fq=[7,11,16,5]
    f=lambda a,t:(folds*t)*sum(math.sin(a*k+p+t*1.2)*w for k,p,w in zip(fq,ph,(.5,.4,.25,.35)))
    pr=[(r0+(r1-r0)*(i/rows)**flare,z0+(z1-z0)*i/rows) for i in range(rows+1)]
    V,F=lathe(pr,seg,(0,cy),ell,f); V[-seg:,2]+=q.uniform(-.02,.035,seg)
    o=mk(name,V,F); recalc(o); solid(o,.012); v=verts(o); t=np.clip((z0-v[:,2])/(z0-z1),0,1); s=np.clip(v[:,0]/.12,-1,1)*.5+.5; leg=np.clip(t*1.15,0,.85); cf=np.clip((t-.45)*1.5,0,.75)
    bind(o,arm,{'pelvis':1-leg,'thigh_l':leg*(1-cf)*s,'thigh_r':leg*(1-cf)*(1-s),'calf_l':leg*cf*s,'calf_r':leg*cf*(1-s)}); return o
def cape(name,arm,w=.26,z0=1.50,L=1.18,y0=.17,seed=1,cols=14,rows=16,back=.10,rond=0.):
    V=[];F=[]
    for i in range(rows+1):
        t=i/rows
        for k in range(cols+1):
            u=k/cols*2-1; a=u*1.15; ww=w*(1+.55*t)*(1-rond*.34*(1-t)**5); y=.05+(y0-.05)*math.cos(a*.9)+back*t+.022*t*math.sin(u*13+t*2)+.012*math.sin(u*23); V.append((math.sin(a)*ww*1.08,y,z0-t*L+(.03*abs(u)-rond*.13*abs(u)**2.2)*(1-t)**2-rond*.10*abs(u)**3*t**3-(.05*math.sin(u*9+seed)*t**6)))
    for i in range(rows):
        for k in range(cols): b=i*(cols+1)+k; F.append((b,b+1,b+cols+2,b+cols+1))
    o=mk(name,V,F); solid(o,.008); v=verts(o); t=np.clip((z0-v[:,2])/L,0,1); s=np.clip(v[:,0]/.2,-1,1)*.5+.5
    a=np.clip(1-t*2.2,0,1); b=np.clip(1-np.abs(t-.42)*2.6,0,1); c=np.clip((t-.45)*1.8,0,1); S=a+b+c+1e-6
    bind(o,arm,{'spine_03':a/S,'spine_01':b/S,'pelvis':c/S*.5,'thigh_l':c/S*.5*s,'thigh_r':c/S*.5*(1-s)}); return o
def finish(arm,parts,name,size=1024,cams=None):
    """parts: liste (objet, clé matière) ; mats: dict clé->fonction"""
    pass
