# La vraie forme : l'être sous la pierre. Même squelette que heros.py.
from armure import *
arm,me=body({'spine_02':(1.0,1,1.04,None),'spine_03':(1.17,1.0,1.16,None),'spine_01':(.94,1,.98,None),'pelvis':(1.0,1,1.04,None),'neck_01':(1.18,1,1.18,None),
 'clavicle':(1.15,1.18,1.18,None),'upperarm':(1.20,1.04,1.20,(0,.035,0)),'lowerarm':(1.20,1.06,1.20,(0,.012,0)),'hand':(1.18,1.3,1.18,(0,.02,0)),
 'thigh':(1.12,1,1.12,None),'calf':(1.12,1,1.12,None),'foot':(1.15,1.1,1.12,None),'ball':(1.15,1.1,1.1,None),'Head':(.97,1.0,.97,None)})
bpy.context.view_layer.update()
hd=lambda b: np.array(arm.data.bones[b].head_local)
H=hd('Head'); hx,hy,hz=H; v=verts(me); n=norms(me); W,G=weights(me); head=W[:,G['Head']]
r=v-H; fr=head*np.clip((-r[:,1]-.02)/.08,0,1); top=r[head>.9][:,2].max(); eye=top*.50
g=lambda x,z,s: np.exp(-(((np.abs(r[:,0])-x)/s[0])**2+((r[:,2]-z)/s[1])**2))
# visage sculpté : arcade, orbites, pommettes, joues creuses, menton
v[:,1]-=fr*g(.028,eye+.024,(.036,.010))*.018; v[:,1]+=fr*g(.031,eye-.001,(.015,.010))*.013
v[:,1]-=fr*g(.044,eye-.032,(.016,.012))*.009; v[:,1]+=fr*g(.040,eye-.066,(.016,.020))*.010; v[:,1]-=fr*g(0,-.012,(.022,.016))*.012
v[:,0]*=1+head*np.exp(-((r[:,2]-.012)/.022)**2)*.09
v+=n*(snoise(v,22,3)*.0012)[:,None]
setv(me,v); corps=[me]; armure=[]; voile=[]
def add(o,b,L=armure):
    if b: bind(o,arm,b)
    L.append(o); return o
zt=hz+top
# yeux : amandes de lumière
for q in (1,-1):
    V,F=tube([(q*(.017+.032*k),hy-.0905*1.0+.012*k*k,hz+eye-.004+.010*k) for k in np.linspace(0,1,7)],[.0015,.0050,.0062,.0060,.0050,.0032,.001],8,ellip=(1,.9)); 
    P=V.copy(); 
    from scipy.spatial import cKDTree
    fv=v[(head>.9)]; 
    for i in range(len(V)):
        d=((fv[:,0]-V[i,0])**2+(fv[:,2]-V[i,2])**2); P[i,1]=0
    c=[(q*(.017+.032*k),hz+eye-.004+.010*k) for k in np.linspace(0,1,7)]; yy=[]
    for (x,z) in c: d=(fv[:,0]-x)**2+(fv[:,2]-z)**2; near=fv[d<.011**2]; yy.append(near[:,1].min() if len(near) else hy-.09)
    for i in range(7): V[i*8:(i+1)*8,1]+=yy[i]-(hy-.0905+.012*(i/6)**2)+.0015
    add(mk('oeil',V,F),'Head',corps)
# cornes entières, lisses, striées ; la droite est refaite en éclats flottants
def corne(s,cut=None):
    L=bez([(s*.050,hy-.005,zt-.050),(s*.17,hy+.005,zt-.045),(s*.275,hy-.0,zt+.05),(s*.245,hy-.08,zt+.24),(s*.13,hy-.12,zt+.36)],44); R=np.linspace(.0375,.0035,44)**1.0
    R=R*(1+.045*np.sin(np.arange(44)*2.1)*np.linspace(1,.2,44)); return L,R
L,R=corne(1); add(mk('corneG',*tube(L,R,14,.0,3,ellip=(1,1.22))),'Head',corps)
L,R=corne(-1); a=0
for k,(i0,i1) in enumerate([(0,21),(22,26),(27,31),(32,36),(37,44)]):
    c=L[i0:i1].copy(); 
    if k: c+=np.array([-.012*k*.6,.006*(k%2),.010*k])
    rr=R[i0:i1].copy(); V,F=tube(c,rr,14,.0,k,ellip=(1,1.22)); q=np.random.default_rng(k)
    if k<4: V[-14:]+=q.uniform(-.009,.009,(14,3))
    if k: V[:14]+=q.uniform(-.009,.009,(14,3))
    add(mk('corneD%d'%k,V,F),'Head',corps)
# griffes
for s in 'lr':
    for f in ('thumb','index','middle','ring','pinky'):
        b=f+'_03_'+s; 
        if b not in G: continue
        q=W[:,G[b]]>.6; p0=hd(b); pts=v[q]; 
        if len(pts)<4: continue
        d=pts.mean(0)-p0; d/=np.linalg.norm(d); e=(pts-p0)@d; tip=pts[e>e.max()*.72].mean(0); up=np.array([0,0,1.])
        V,F=tube([tip-d*.008,tip+d*.010,tip+d*.026-up*.003,tip+d*.040-up*.009],[.0075,.0072,.0045,.0008],8); add(mk('gr',V,F),b,corps)
nbody=len(corps)
# ---- armure noire
gw=lambda W,G,*k: sum(W[:,G[x]] for x in k)
for s in 'lr':
    q=1 if s=='l' else -1
    # lames superposées : avant-bras (axe x) et tibias (axe z)
    def lames(sel,ax,t0,t1,num,b,flare,wtop=1.0):
        P=v[sel]; o1,o2=[i for i in range(3) if i!=ax]
        for i in range(num):
            a0=t0+(t1-t0)*i/num; a1=t0+(t1-t0)*(i+1.32)/num; prof=[0,.12,.5,.88,1.]; V=[];F=[]; seg=22
            for j,pp in enumerate(prof):
                tt=a0+(a1-a0)*pp; sl=P[np.abs(P[:,ax]-tt)<.022]
                c1,c2=(sl[:,o1].min()+sl[:,o1].max())/2,(sl[:,o2].min()+sl[:,o2].max())/2; r1=(sl[:,o1].max()-sl[:,o1].min())/2; r2=(sl[:,o2].max()-sl[:,o2].min())/2; ex=.004+[.000,.004,.006,.009,.016][j]*flare
                for k in range(seg):
                    f=2*math.pi*k/seg; pt_=[0,0,0]; dent=(.016*max(0,math.cos(f*2+math.pi*(ax==2)))**4)*(j==4)
                    pt_[ax]=tt+(t1-t0)/abs(t1-t0)*dent; pt_[o1]=c1+math.cos(f)*(r1+ex); pt_[o2]=c2+math.sin(f)*(r2+ex); V.append(pt_)
            for j in range(len(prof)-1):
                for k in range(seg): F.append((j*seg+k,j*seg+(k+1)%seg,(j+1)*seg+(k+1)%seg,(j+1)*seg+k))
            o=mk('la%d'%i,V,F); recalc(o); solid(o,.006); add(o,b)
    xe_=abs(hd('lowerarm_'+s)[0]); xh_=abs(hd('hand_'+s)[0]); lames(W[:,G['lowerarm_'+s]]>.5,0,q*(xh_-.012),q*(xe_+.075),4,'lowerarm_'+s,1.0)
    zk=hd('calf_'+s)[2]; za=hd('foot_'+s)[2]; lames(W[:,G['calf_'+s]]>.5,2,za+.045,zk-.055,4,'calf_'+s,1.0)
    U=hd('upperarm_'+s); num=4 if s=='l' else 2
    for i in range(num):
        k=1.0 if s=='l' else .86
        c=(U[0]+q*(-.006+.046*i),U[1],U[2]+.010-.013*i); V,F=dome(c,(q*(.50+.30*i),0,1-.17*i),(.100-.006*i)*k,(.072-.005*i)*k,24,7,.07,(1,1.05)); z=(V-np.array(c)); 
        ed=np.arange(len(V))//24==7; ang=np.arange(len(V))%24; V[ed]+=np.array([q*.012,0,-.010])*(np.cos(ang[ed]*math.pi/4)[:,None]*.5+.5)
        o=mk('ep%d'%i,V,F); solid(o,.008); m=len(o.data.vertices); w=min(1.,.40+.20*i); add(o,{'clavicle_'+s:np.full(m,1-w),'upperarm_'+s:np.full(m,w)})
# trois lames sur l'épaule gauche (reste des orgues de basalte)
U=hd('upperarm_l')
for i,(dx,l) in enumerate([(-.035,.17),(.012,.22),(.058,.14)]):
    p=np.array([U[0]+dx,U[1]+.015,U[2]+.070-.012*i]); d=np.array([.45+.18*i,.30,1.]); d/=np.linalg.norm(d); C=bez([p-d*.03,p+d*l*.5+np.array([.02,0,0]),p+d*l+np.array([-.03,.02,.0])],9)
    V,F=tube(C,np.linspace(.024,.002,9)**1.,4,0,0,ellip=(.45,1.5)); add(mk('lame%d'%i,V,F,smooth=False),{'clavicle_l':np.full(len(V),.6),'upperarm_l':np.full(len(V),.4)})
V,F=tube([(math.cos(a)*.176,.030+math.sin(a)*.140,1.035+.010*math.cos(a*2)) for a in np.linspace(0,2*math.pi,41)],[.026]*41,8,cap=False,ellip=(.5,1.25)); add(mk('ceint',V,F),'pelvis')
y0=.030-.140-.016
V,F=tube([(math.sin(a)*.052,y0,1.032+math.cos(a)*.052) for a in np.linspace(.35,2*math.pi-.25,34)],[.003]+[.0095]*32+[.003],8); add(mk('boucle',V,F),'pelvis')
V,F=dome((0,y0+.010,1.032),(0,-1,.0001),.044,.012,24,4) if 0 else lathe([(.045,0),(.036,.008),(.001,.012)],24); V=np.array([(x,y0+.010-z,1.032+y) for x,y,z in V]); add(mk('disque',V,F),'pelvis')
# ---- voile : lueur noire en lanières (UV propres, v le long)
q=np.random.default_rng(11); VV=[];FF=[];UU=[];CC=[];WW={}
def lan(C,w,nrm,wts,cid,sg):
    """C: points ; w: largeurs ; nrm: vecteur 'largeur' ; wts: t->dict os/poids"""
    k=len(VV); m=len(C)
    for i in range(m):
        t=i/(m-1); wd=np.array(nrm(t),float); wd/=np.linalg.norm(wd)
        for s_ in (-1,1):
            j=len(VV); VV.append(C[i]+wd*w[i]*s_); UU.append((.5+.5*s_,t)); CC.append((cid,sg,t,1))
            for b,x in wts(t).items(): WW.setdefault(b,{})[j]=x
        if i: FF.append((k+2*i-2,k+2*i-1,k+2*i+1,k+2*i))
# crinière
hv=np.where((head>.92)&(r[:,2]>.045)&(np.abs(r[:,0])<.085)&(r[:,1]>-.045))[0]; hv=hv[q.permutation(len(hv))]; sel=[]
for i in hv:
    if all(np.linalg.norm(v[i]-v[j])>.018 for j in sel): sel.append(i)
print('meches',len(sel))
for i in sel[:58]:
    p=v[i]; d0=n[i]*.7+np.array([0,.6,.30]); d0/=np.linalg.norm(d0); l=q.uniform(.34,.62)*(1.05-.5*max(0,(hz+.10-p[2])/.1)); side=np.array([p[0]*1.3,0,0])
    C=bez([p-n[i]*.010,p+d0*l*.35+side*.5,p+np.array([0,.30*l+.10,.02*l])+side*1.6,p+np.array([q.uniform(-.04,.04),.34*l+.10,-.80*l])+side*2.2],9); w=np.array([.014,.026,.032,.032,.030,.026,.020,.012,.002])*q.uniform(.8,1.25)
    ax=np.array([1.,0,0])*.9+np.cross(n[i],[0,1,0])*.6+q.normal(0,.25,3)
    lan(C,w,lambda t,ax=ax:ax,lambda t:{'Head':max(0,1-t*1.1),'spine_03':min(1,t*1.1)},q.uniform(),.25)
# cape en lambeaux
for i in range(13):
    u=(i-6)/6; x0=u*.235; l=q.uniform(1.02,1.34)*(1-.10*abs(u)); y=.055+.105*math.cos(u*1.2); C=[]
    for k in range(13): t=k/12; C.append(np.array([x0*(1+.50*t)+.015*math.sin(t*5+i),y+.10*t+.045*math.sin(t*3.0)+.018*math.sin(i*2.1+t*3),1.505-.02*abs(u)-t*l]))
    w=np.array([.030]+[.036]*9+[.030,.018,.002])*q.uniform(.9,1.2); sr=.5+.5*np.clip(u*1.6,-1,1)
    def wt(t,sr=sr):
        a=max(0,1-t*2.2); b=max(0,1-abs(t-.42)*2.6); c=min(1,max(0,(t-.45)*1.8)); S=a+b+c+1e-6; return {'spine_03':a/S,'spine_01':b/S,'pelvis':c/S*.6,'thigh_l':c/S*.4*sr,'thigh_r':c/S*.4*(1-sr)}
    lan(C,w,lambda t,u=u:(1,-.55*u,0),wt,q.uniform(),1.)
# pagne de lueur : lanières longues, ouvertes sur les cuisses
for ring in range(2):
    for i in range(17):
        a=2*math.pi*(i+.5*ring)/17; ca,sa=math.cos(a),math.sin(a); fb=abs(sa); l=(.42+.34*fb**2)*q.uniform(.85,1.1)*(1 if ring==0 else .62); C=[]
        for k in range(9): t=k/8; C.append(np.array([ca*(.170+.012*ring+.075*t**.8),.030+sa*(.136+.012*ring+.095*t**.8),1.045-t*l]))
        w=np.array([.036,.038,.040,.040,.038,.034,.027,.017,.002])*(1.05 if ring==0 else .8); s_=.5+.5*np.clip(ca*1.8,-1,1)
        lan(C,w,lambda t,ca=ca,sa=sa:(-sa,ca,0),lambda t,s_=s_:{'pelvis':1-min(.72,t*1.15),'thigh_l':min(.72,t*1.15)*s_,'thigh_r':min(.72,t*1.15)*(1-s_)},q.uniform(),.6)
VO=mk('voile',VV,FF)
for b,D in WW.items():
    gg=VO.vertex_groups.new(name=b)
    for j,x in D.items():
        if x>.004: gg.add([j],float(x),'REPLACE')
uv=VO.data.uv_layers.new(name='UVMap'); ca=VO.data.color_attributes.new('Col','FLOAT_COLOR','POINT')
for lp in VO.data.loops: uv.data[lp.index].uv=UU[lp.vertex_index]
for j,c in enumerate(CC): ca.data[j].color=c
print('voile',len(FF)*2)
# ---- matières
peau=bpy.data.materials.new('peau'); corne_m=bpy.data.materials.new('corne'); noir=bpy.data.materials.new('noir'); oeil=bpy.data.materials.new('oeil')
sp3=hd('spine_03')[2]; ZC=hd('clavicle_l')[2]-.105; ua=hd('upperarm_l'); ze=ua[2]; xe=hd('lowerarm_l')[0]; xh=hd('hand_l')[0]; print('ZC',ZC,ze,xe,xh)
def mat_peau(mt):
    t=NT(mt); p=t.pos(); s=t.n('SeparateXYZ',i_0=p); x=t.m('ABSOLUTE',s.outputs[0]); X=s.outputs[0]; y=s.outputs[1]; z=s.outputs[2]; M=lambda a,b:t.m('MULTIPLY',a,b); A=lambda a,b:t.m('ADD',a,b); S=lambda a,b:t.m('SUBTRACT',a,b); mx=lambda a,b:t.m('MAXIMUM',a,b)
    wob=M(S(t.noise(16.,4),.5),.010)
    def trait(e,w): return t.ss(t.m('ABSOLUTE',A(e,wob)),w*.45,w,1,0)
    front=t.ss(y,-.02,.02,1,0); back=t.ss(y,.03,.07); torse=t.ss(x,.20,.24,1,0)
    d=t.m('SQRT',A(M(X,X),M(S(z,ZC),S(z,ZC)))); an=t.m('ARCTAN2',X,S(z,ZC)); gap=lambda c,w:t.ss(t.m('ABSOLUTE',S(an,c)),w,w+.06)
    c=M(trait(S(d,.047),.0070),gap(.75,.20)); c=mx(c,M(trait(S(d,.082),.0045),gap(-1.9,.55))); c=mx(c,M(M(trait(S(d,.118),.0035),gap(2.6,.9)),gap(-.4,.35)))
    for ang in (.62,1.25,1.95): c=mx(c,M(trait(M(S(t.m('ABSOLUTE',an),ang),d),.0036),M(t.ss(d,.086,.092),t.ss(d,.15,.20,1,0))))
    c=M(M(c,front),torse); disc=M(M(t.ss(d,.043,.047,1,0),front),torse)
    # ligne des clavicules vers les bras, puis le long du bras
    cl=M(trait(S(z,A(ZC+.075,M(x,.16))),.0045),M(M(t.ss(x,.05,.09),t.ss(x,.20,.24,1,0)),front)); c=mx(c,cl)
    bras=t.ss(x,.24,.28); lb=M(trait(S(z,ze+.012),.0042),M(M(bras,front),t.ss(x,xh-.02,xh+.05,1,0))); c=mx(c,lb)
    for q_,w in ((.10,.0045),(.125,.0030),(.30,.0045)): c=mx(c,M(trait(S(x,A(xe-.30+q_,M(t.m('SINE',M(y,60.)),.004))),w),bras))
    # abdomen, cou, visage
    c=mx(c,M(M(trait(X,.0040),front),M(t.ss(z,1.02,1.06),t.ss(z,ZC-.09,ZC-.085,1,0))))
    for k in range(4): zz=ZC-.135-.052*k; c=mx(c,M(M(trait(A(S(z,zz),M(x,-.55)),.0036),front),t.ss(x,.018+.018*(3-k)*.6,.026+.018*(3-k)*.6,1,0)))
    ez=hz+eye; c=mx(c,M(M(trait(S(x,A(.034,M(S(ez,z),.12))),.0030),t.ss(y,hy-.05,hy-.03,1,0)),M(t.ss(z,hz-.02,hz-.005),t.ss(z,ez-.018,ez-.012,1,0)))); c=mx(c,M(M(trait(X,.0028),t.ss(y,hy-.06,hy-.04,1,0)),t.ss(z,ez+.030,ez+.036)))
    c=mx(c,M(trait(S(x,.052),.0035),M(M(t.ss(z,ZC+.10,ZC+.12),t.ss(z,hz-.02,hz-.01,1,0)),front)))
    # dos : colonne et vertèbres
    c=mx(c,M(M(M(trait(X,.0045),back),torse),t.ss(z,1.06,1.10)))
    vt=t.m('ABSOLUTE',S(t.m('FRACT',M(z,22.)),.5)); c=mx(c,M(M(M(t.ss(vt,.0,.09,1,0),t.ss(x,.020,.034,1,0)),back),M(t.ss(z,1.10,1.12),t.ss(z,1.50,1.54,1,0))))
    for q_,w in ((.70,.0045),(.725,.003),(.55,.004)): c=mx(c,M(trait(S(z,A(q_,M(t.m('SINE',M(y,50.)),.004))),w),t.ss(z,.80,.85,1,0)))
    # veines organiques
    dd=t.vm('ADD',t.vm('MULTIPLY',p,(1,1,.7)),t.vm('SCALE',t.n('TexNoise',i_Vector=p,i_Scale=6.,i_Detail=5.).outputs[1],.10)); vo=t.n('TexVoronoi',feature='DISTANCE_TO_EDGE',i_Vector=dd,i_Scale=8.).outputs[0]
    zone=mx(t.ss(x,xh-.06,xh+.10),mx(M(torse,t.ss(d,.10,.30,.75,0)),t.ss(z,.05,.30,1,0))); vein=M(M(t.ss(vo,.0,.016,1,0),t.ss(t.noise(7.),.44,.56)),A(.25,zone)); c=mx(M(c,A(.72,M(t.noise(30.,3),.5))),M(vein,.85))
    gl=t.m('MINIMUM',c,1.)
    nb=t.n('NormalMap',i_Color=t.img(SRC+'base/T_Superhero_Male_Normal.png',box=False,uv='UVMap'),uv_map='UVMap',i_Strength=1.7).outputs[0]
    po=t.n('TexVoronoi',feature='SMOOTH_F1',i_Vector=p,i_Scale=230.).outputs[0]; ht=A(A(M(po,.10),M(t.noise(60.,5),.22)),A(M(t.img(PH+'dark_rock_02_h.jpg',3.4),.35),M(gl,-1.2)))
    bp=t.n('Bump',i_Strength=.8,i_Distance=.0042,i_Height=ht); t.t.links.new(nb,bp.inputs['Normal'])
    ao=t.n('AmbientOcclusion',samples=4,i_Distance=.14).outputs[1]; pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.51,.60)
    k=t.mix(t.ss(t.noise(4.,7),.35,.68),(.034,.028,.024),(.074,.061,.051)); k=t.mix(M(pt,.40),k,(.15,.125,.10)); k=t.mix(t.ss(x,xh-.16,xh+.02,0,.8),k,(.018,.015,.013)); k=t.mix(t.ss(z,.05,.35,.8,0),k,(.018,.015,.013))
    k=t.mix(1.,k,t.n('CombineColor',i_0=t.ss(ao,.1,.95,.25,1),i_1=t.ss(ao,.1,.95,.22,1),i_2=t.ss(ao,.1,.95,.20,1)).outputs[0],'MULTIPLY'); k=t.mix(disc,k,(.001,.001,.001)); k=t.mix(gl,k,(.55,.50,.42))
    ro=t.m('ADD',.36,A(M(t.noise(45.,4),.22),M(disc,.4)))
    return (mt,t,{'d':k,'orm':t.n('CombineColor',i_0=ao,i_1=ro,i_2=gl).outputs[0]},bp.outputs[0])
def mat_corne(mt):
    t=NT(mt); p=t.pos(); z=t.n('SeparateXYZ',i_0=p).outputs[2]; w=t.noise(26.,6,t.vm('MULTIPLY',p,(1,1,3.))); ao=t.n('AmbientOcclusion',samples=4,i_Distance=.10).outputs[1]
    bp=t.n('Bump',i_Strength=.8,i_Distance=.004,i_Height=t.m('ADD',w,t.m('MULTIPLY',t.noise(120.,3),.2))).outputs[0]
    k=t.mix(t.ss(w,.3,.7),(.020,.017,.015),(.075,.062,.050)); k=t.mix(t.ss(z,zt+.12,zt+.34),k,(.58,.50,.38)); hand=t.ss(t.m('ABSOLUTE',t.n('SeparateXYZ',i_0=p).outputs[0]),.5,.55); k=t.mix(hand,k,(.016,.014,.012))
    gl=t.m('MULTIPLY',t.ss(w,.60,.66),t.ss(z,zt+.05,zt+.25,.0,.9)); return (mt,t,{'d':k,'orm':t.n('CombineColor',i_0=ao,i_1=.42,i_2=gl).outputs[0]},bp)
def mat_noir(mt):
    t=NT(mt); p=t.pos(); s=t.n('SeparateXYZ',i_0=p); ham=t.n('TexVoronoi',feature='SMOOTH_F1',i_Vector=p,i_Scale=55.).outputs[0]; ao=t.n('AmbientOcclusion',samples=4,i_Distance=.10).outputs[1]; pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.545,.64)
    x=t.m('ABSOLUTE',s.outputs[0]); l=t.m('ABSOLUTE',t.m('SUBTRACT',t.m('FRACT',t.m('MULTIPLY',t.m('ADD',x,t.m('MULTIPLY',s.outputs[2],1.0)),11.)),.5)); gr=t.m('MULTIPLY',t.ss(l,.0,.045,1,0),t.ss(t.noise(3.5,2),.47,.52))
    ht=t.m('ADD',t.m('MULTIPLY',ham,.35),t.m('ADD',t.m('MULTIPLY',t.img(PH+'metal_plate_h.jpg',2.4),.4),t.m('MULTIPLY',gr,-1.))); bp=t.n('Bump',i_Strength=.8,i_Distance=.004,i_Height=ht).outputs[0]
    k=t.mix(t.ss(t.noise(8.,6),.35,.7),(.022,.019,.017),(.060,.050,.041)); k=t.mix(t.m('MULTIPLY',pt,.6),k,(.22,.18,.13)); k=t.mix(t.m('MULTIPLY',gr,.8),k,(.50,.44,.34)); k=t.mix(t.ss(ao,.2,.8,.7,0),k,(.008,.007,.006))
    return (mt,t,{'d':k,'orm':t.n('CombineColor',i_0=ao,i_1=t.m('ADD',.30,t.m('MULTIPLY',t.noise(20.,5),.25)),i_2=t.m('MULTIPLY',gr,.65)).outputs[0]},bp)
def mat_oeil(mt): t=NT(mt); return (mt,t,{'d':t.mix(0.,(1.,.95,.82),(1,1,1)),'orm':t.n('CombineColor',i_0=1.,i_1=.5,i_2=1.).outputs[0]},None)
nb=len(me.data.polygons)
for o in corps: o.data.materials.clear(); o.data.materials.append(peau if o is me else oeil if o.name.startswith('oeil') else corne_m)
for o in armure: o.data.materials.clear(); o.data.materials.append(noir)
narm0=None; ncorps=sum(len(o.data.polygons) for o in corps)
O=join(corps+armure,'vrai'); newuv(O,range(nb,len(O.data.polygons)))
idx=np.array([0 if O.data.materials[p.material_index].name!='noir' else 1 for p in O.data.polygons])
bake(O,[mat_peau(peau),mat_corne(corne_m),mat_oeil(oeil),mat_noir(noir)],'vrai')
for o in (O,VO):
    o.parent=arm
    if not any(m.type=='ARMATURE' for m in o.modifiers): md=o.modifiers.new('a','ARMATURE'); md.object=arm
bpy.ops.wm.save_as_mainfile(filepath=PV+'vrai.blend',check_existing=False)
vm=bpy.data.materials.new('voile'); nt=NT(vm); nt.t.links.new(nt.n('BsdfDiffuse',i_Color=(.02,.018,.016,1)).outputs[0],nt.out.inputs[0]); VO.data.materials.append(vm)
render(PV+'vrai.png',[((0,-4.4,1.3),(0,0,1.0),60),((2.8,3.2,1.8),(0,0,1.05),60),((.5,-1.5,1.62),(0,0,1.62),70)])
O.data.materials.clear(); O.data.materials.append(bpy.data.materials.new('corps')); O.data.materials.append(bpy.data.materials.new('armure')); O.data.polygons.foreach_set('material_index',idx); O.data.update()
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in (O,VO,arm)]
bpy.ops.export_scene.gltf(filepath=OUT+'vrai.glb',use_selection=True,export_animations=False,export_skins=True,export_yup=True,export_tangents=True,export_image_format='NONE',export_vertex_color='ACTIVE')
print('vrai tris',sum(len(p.vertices)-2 for p in O.data.polygons)+len(VO.data.polygons)*2)
