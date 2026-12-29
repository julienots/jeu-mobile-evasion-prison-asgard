from lib import *
arm,me=body({'spine_02':(1.10,1,1.14,None),'spine_03':(1.24,1.0,1.30,None),'spine_01':(1.02,1,1.05,None),'pelvis':(1.04,1,1.1,None),'neck_01':(1.35,1,1.35,None),
 'clavicle':(1.25,1.18,1.3,None),'upperarm':(1.36,1.04,1.36,(0,.035,0)),'lowerarm':(1.42,1.06,1.42,(0,.012,0)),'hand':(1.42,1.3,1.42,(0,.02,0)),
 'thigh':(1.22,1,1.22,None),'calf':(1.24,1,1.24,None),'foot':(1.3,1.1,1.25,None),'ball':(1.3,1.1,1.2,None),'Head':(1.0,1.0,1.0,None)})
bpy.context.view_layer.update()
H=arm.data.bones['Head'].head_local.copy(); print('tete',H)
v=verts(me); n=norms(me); W,G=weights(me)
fing=sum(W[:,i] for k,i in G.items() if k.split('_')[0] in('index','middle','ring','pinky','thumb')); head=W[:,G['Head']]
fine=1-.75*np.clip(fing+head*.8,0,1)
# pierre : bosses larges + facettes (plaques Voronoi)
from scipy.spatial import cKDTree
seeds=v[rng.choice(len(v),520,replace=False)]+rng.normal(0,.01,(520,3)); D,I=cKDTree(seeds).query(v+np.stack([snoise(v,9,k)*.012 for k in range(3)],1),k=2)
plate=rng.uniform(-.006,.013,520)[I[:,0]]; crack=np.exp(-((D[:,1]-D[:,0])/.007)**2)
v=v+n*((snoise(v,5,1)*.012+snoise(v,16,2)*.006+plate-crack*.009)*fine)[:,None]
# visage : arcade lourde, orbites creuses, mâchoire de pierre
hx,hy,hz=H; r=v-np.array([hx,hy,hz]); fr=head*np.clip((-r[:,1]-.02)/.08,0,1)
g=lambda x,y,z,s: np.exp(-(((np.abs(r[:,0])-x)/s[0])**2+((r[:,2]-z)/s[1])**2))
print('tete dims',r[head>.9].min(0),r[head>.9].max(0))
top=r[head>.9][:,2].max(); eye=top*.50
v[:,1]-=fr*g(.028,0,eye+.026,(.04,.012))*.020; v[:,1]+=fr*g(.032,0,eye,(.016,.011))*.016; v[:,0]*=1+head*np.exp(-((r[:,2]-.01)/.03)**2)*.10
setv(me,v); parts=[me]
def add(o,b): bind(o,arm,b); parts.append(o); return o
def ridge(P,R,k=.09): return [q*(1+(k if i%2 else -k*.5)) for i,q in enumerate(R)]
zt=hz+top
# cornes : une entière, une brisée
L=bez([(.055,hy-.01,zt-.045),(.17,hy+.0,zt-.03),(.27,hy-.02,zt+.06),(.25,hy-.10,zt+.25),(.16,hy-.13,zt+.33)],30); R=np.linspace(.043,.006,30)**1.0
add(mk('corneG',*tube(L,ridge(L,R),12,.05,3,ellip=(1,1.25))),'Head')
Rr=bez([(-.055,hy-.01,zt-.045),(-.17,hy+.0,zt-.03),(-.27,hy-.02,zt+.06),(-.25,hy-.10,zt+.25)],24)[:13]; RR=np.linspace(.043,.024,24)[:13]
V,F=tube(Rr,ridge(Rr,RR),12,.05,4,ellip=(1,1.25)); V[-12:]+=rng.uniform(-.016,.016,(12,3)); add(mk('corneD',V,F),'Head')
# barbe et crête : éclats de basalte
def shard(p,d,l,w,seed,ns=5):
    d=np.array(d,float); d/=np.linalg.norm(d); p=np.array(p,float); V,F=tube([p-d*w*.8,p+d*l*.35,p+d*l*.8,p+d*l],[w,w*.92,w*.55,w*.08],ns,.16,seed); return V,F
def merge(L):
    V=[];F=[];k=0
    for a,b in L: V.append(a); F+=[tuple(i+k for i in f) for f in b]; k+=len(a)
    return np.vstack(V),F
B=[]
for i in range(26):
    a=rng.uniform(-1.25,1.25); rr=.068; y=hy-.012-math.cos(a)*rr; x=math.sin(a)*rr*.92; z=hz-.005+abs(a)*.028+rng.uniform(-.012,.01)
    B.append(shard((x,y+.012,z),(x*.6,-.35*math.cos(a)-.05,-1),rng.uniform(.08,.19)*(1.25-abs(a)*.5),rng.uniform(.012,.02),i))
add(mk('barbe',*merge(B),smooth=False),'Head')
# orgues basaltiques : épaules et haut du dos
def cols(c,dirn,num,rad,lmin,lmax,seed):
    q=np.random.default_rng(seed); out=[]; d=np.array(dirn,float); d/=np.linalg.norm(d); a=np.cross(d,[0,1,0]); a/=np.linalg.norm(a); b=np.cross(d,a); w=.031; pts=[]
    for i in range(-4,5):
        for j in range(-4,5):
            u=(i+.5*(j%2))*w*1.9; t=j*w*1.65
            if u*u+t*t<rad*rad: pts.append((u,t))
    for u,t in pts[:num]:
        k=1-(u*u+t*t)/(rad*rad); l=lmin+(lmax-lmin)*k*q.uniform(.55,1.15); dd=d+a*u*2.2+b*t*2.2+q.normal(0,.05,3); dd/=np.linalg.norm(dd); p=np.array(c)+a*u+b*t; r0=w*q.uniform(.95,1.12)
        V,F=tube([p-dd*.05,p+dd*l*.6,p+dd*l],[r0,r0*.97,r0*.86],6,.03,seed+len(out)); tilt=np.cross(dd,[.3,.2,1]); V[-6:]+=np.outer((V[-6:]-V[-6:].mean(0))@tilt,dd)*.5; out.append((V,F))
    return merge(out)
U=arm.data.bones['upperarm_l'].head_local; S=arm.data.bones['spine_03']
for s,b in ((1,'l'),(-1,'r')):
    o=mk('col'+b,*cols((s*(U.x+.012),U.y+.03,U.z+.055),(s*.55,.42,1),40,.115 if s>0 else .095,.03,.19 if s>0 else .12,20+s),smooth=False); m=len(o.data.vertices); add(o,{'clavicle_'+b:np.full(m,.65),'upperarm_'+b:np.full(m,.35)})
for k,(z,l) in enumerate([(1.49,.16),(1.38,.15),(1.27,.11),(1.17,.07)]):
    add(mk('dos%d'%k,*cols((0,.135-.02*k*(k>1),z),(0,1,.75),14,.062,.03,l,50+k),smooth=False),{'spine_03':np.full(10**5,1.)} if 0 else ('spine_03' if z>1.3 else 'spine_02'))
# pagne : lanières de cuir et maille lourde
def pagne():
    Vs=[];Fs=[];Wp=[];Wl=[];Wr=[];k=0
    for ring,(z0,ln,off) in enumerate([(1.0,.46,.0),(1.015,.27,.014)]):
        for i in range(18):
            a=2*math.pi*(i+.5*ring)/18; w=.036; L_=ln*(1.18 if abs(math.sin(a))>.8 else .8)*rng.uniform(.86,1.08); ca,sa=math.cos(a),math.sin(a)
            for r_ in range(6):
                t=r_/5; rx,ry=.185+off+.045*t**.8,.150+off+.055*t**.8; ww=w*(1-.25*t) if r_<5 else w*.25
                for q in (-1,1):
                    Vs.append((ca*rx-sa*q*ww,.028+sa*ry+ca*q*ww,z0-t*L_)); lw=min(.75,t*1.1); s_=np.clip(ca*1.6,-1,1); Wp.append(1-lw); Wl.append(lw*(.5+.5*s_)); Wr.append(lw*(.5-.5*s_))
                if r_: Fs.append((k+r_*2-2,k+r_*2-1,k+r_*2+1,k+r_*2))
            k+=12
    o=mk('pagne',Vs,Fs); md=o.modifiers.new('s','SOLIDIFY'); md.thickness=.008; bpy.context.view_layer.objects.active=o
    W0=[Wp,Wl,Wr]; bind(o,arm,{'pelvis':np.array(Wp),'thigh_l':np.array(Wl),'thigh_r':np.array(Wr)}); bpy.ops.object.modifier_apply(modifier='s'); return o
pg=pagne(); parts.append(pg)
V,F=tube([(math.cos(a)*.197,.03+math.sin(a)*.163,1.012+.006*math.sin(a*3)) for a in np.linspace(0,2*math.pi,37)],[.024]*37,8,.05,9,cap=False,ellip=(.6,1.35)); add(mk('ceinture',V,F),'pelvis')
# matériaux
stone=bpy.data.materials.new('st'); cuir=bpy.data.materials.new('cu')
def ordre(t,P,al):
    # ordre de chute des plaques : bras gauche, bras droit, jambes, torse, tête
    s=t.n('SeparateXYZ',i_0=P); x,z=s.outputs[0],s.outputs[2]
    g=t.ss(x,.20,.24); d=t.ss(x,-.24,-.20,1,0); j=t.ss(z,.80,.98,1,0); te=t.ss(z,1.52,1.58)
    o=t.m('ADD',.66,0.); 
    for m_,v in ((j,.46),(te,.84),(g,.02),(d,.22)): o=t.m('ADD',t.m('MULTIPLY',o,t.m('SUBTRACT',1.,m_)),t.m('MULTIPLY',m_,v))
    return t.n('CombineColor',i_0=t.m('ADD',o,t.m('MULTIPLY',al,.17)),i_1=al,i_2=0.).outputs[0]
def mat_stone(mt,horn=False,base=True):
    t=NT(mt); p=t.pos(); d=t.vm('ADD',p,t.vm('SCALE',t.n('TexNoise',i_Vector=p,i_Scale=7.,i_Detail=4.).outputs[1],.05))
    v1=t.n('TexVoronoi',feature='DISTANCE_TO_EDGE',i_Vector=d,i_Scale=9.5).outputs[0]; v2=t.n('TexVoronoi',feature='DISTANCE_TO_EDGE',i_Vector=d,i_Scale=26.).outputs[0]
    vc=t.n('TexVoronoi',i_Vector=d,i_Scale=9.5); cell=t.n('SeparateColor',i_0=vc.outputs[1]); od=ordre(t,vc.outputs[2],cell.outputs[2])
    msk=t.ss(t.noise(4.),.5,.62); wd=t.ss(t.noise(5.5),.35,.68,.009,.05); c1=t.ss(v1,.0,wd,1,0); c2=t.m('MULTIPLY',t.ss(v2,.0,.05,1,0),msk); ck=t.m('MAXIMUM',c1,t.m('MULTIPLY',c2,.7))
    h1=t.img(PH+'dark_rock_02_h.jpg',1.5); h2=t.img(PH+'rock_boulder_cracked_h.jpg',2.6)
    ht=t.m('ADD',t.m('ADD',t.m('MULTIPLY',h1,1.7),t.m('MULTIPLY',h2,.95)),t.m('ADD',t.m('MULTIPLY',cell.outputs[0],.55),t.m('MULTIPLY',t.noise(48.,6,rough=.7),.5))); ht=t.m('SUBTRACT',ht,t.m('MULTIPLY',ck,1.5))
    nb=t.n('NormalMap',i_Color=t.img(SRC+'base/T_Superhero_Male_Normal.png',box=False,uv='UVMap'),uv_map='UVMap',i_Strength=1.35).outputs[0] if base else None
    bp=t.n('Bump',i_Strength=1.,i_Distance=.011,i_Height=ht); 
    if nb: t.t.links.new(nb,bp.inputs['Normal'])
    A=t.img(PH+'dark_rock_02_d.jpg',1.5,col=True); Bc=t.n('HueSaturation',i_Saturation=.42,i_Value=.50,i_Color=t.img(PH+'rock_face_03_d.jpg',1.9,col=True)).outputs[0]
    c=t.mix(t.ss(t.noise(3.2,6),.40,.66),t.mix(1.,A,(1.75,1.68,1.6),'MULTIPLY'),Bc); c=t.mix(t.m('MULTIPLY',cell.outputs[1],.45),c,t.mix(1.,c,(.42,.40,.38),'MULTIPLY'))
    up=t.ss(t.n('SeparateXYZ',i_0=bp.outputs[0]).outputs[2],.35,.95); c=t.mix(t.m('MULTIPLY',t.m('MULTIPLY',up,t.ss(t.noise(11.),.4,.65)),.4),c,(.36,.335,.29))
    pt=t.ss(t.n('NewGeometry').outputs['Pointiness'],.505,.56); c=t.mix(t.m('MULTIPLY',pt,.4),c,(.34,.31,.27))
    ao=t.n('AmbientOcclusion',samples=4,i_Distance=.16).outputs[1]; c=t.mix(t.m('MULTIPLY',ck,.93),c,(.012,.010,.009)); c=t.mix(1.,c,t.n('CombineColor',i_0=t.ss(ao,.0,.9,.2,.74),i_1=t.ss(ao,.0,.9,.18,.71),i_2=t.ss(ao,.0,.9,.16,.67)).outputs[0],'MULTIPLY')
    ro=t.m('SUBTRACT',t.m('ADD',.62,t.m('MULTIPLY',t.img(PH+'dark_rock_02_r.jpg',1.5),.35)),t.m('MULTIPLY',ck,.4),clamp=True)
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=ro,i_2=ck).outputs[0],'p':od},bp.outputs[0])
def mat_cuir(mt):
    t=NT(mt); h=t.img(PH+'leather_red_02_h.jpg',5.); bp=t.n('Bump',i_Strength=.8,i_Distance=.004,i_Height=h); ao=t.n('AmbientOcclusion',samples=4,i_Distance=.08).outputs[1]
    c=t.mix(t.ss(t.noise(14.),.35,.7),(.030,.024,.019),(.085,.066,.048)); c=t.mix(1.,c,t.n('CombineColor',i_0=ao,i_1=ao,i_2=ao).outputs[0],'MULTIPLY')
    return (mt,t,{'d':c,'orm':t.n('CombineColor',i_0=ao,i_1=.72,i_2=0.).outputs[0],'p':t.n('CombineColor',i_0=t.m('ADD',.62,t.m('MULTIPLY',t.noise(9.),.3)),i_1=.5,i_2=0.).outputs[0]},bp.outputs[0])
s2=bpy.data.materials.new('st2')
nb=len(me.data.polygons)
for o in parts: o.data.materials.clear(); o.data.materials.append(stone if o is me else cuir if o.name in('pagne','ceinture') else s2)
O=join(parts,'heros'); newuv(O,range(nb,len(O.data.polygons)))
bake(O,[mat_stone(stone),mat_stone(s2,base=False),mat_cuir(cuir)],'heros')
export(arm,O,'heros')
render(PV+'heros.png',[((0,-4.4,1.3),(0,0,1.0),60),((2.8,3.2,1.8),(0,0,1.05),60),((.5,-1.5,1.62),(0,0,1.62),70)])
