"""Épicéas enneigés : v_pin_1..4 (rameaux en cartes pliées, coussins de neige en surépaisseur) et leur vue lointaine cuite dans la moitié droite de tex/ville_pin.png.
COLOR : R ombre propre, V balancement, B hasard, A genre (0 écorce, .5 rameau, 1 coussin de neige). Lancer pins_tex.py avant."""
import sys,json;sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/ville')
from kit import *
from PIL import Image
TEX='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/';S='/tmp/claude-0/s/964121020925/scratchpad/lotc/';J=OUT+'ville_modules.json'
class A:
    def __init__(s,seed):s.V=[];s.N=[];s.C=[];s.F=[];s.U=[];s.r=random.Random(seed)
    def p(s,v,n,c):s.V.append(tuple(v));s.N.append(tuple(Vec(n).normalized()));s.C.append(c);return len(s.V)-1
    def f(s,i,uv):s.F.append(tuple(i));s.U.append(uv)
    def rameau(s,B,az,L,el,tomb,tex,nv=3,pli=.30,neige=0.,roulis=0.,H=12.,large=1.,centre=(0,0)):
        """carte pliée en toit ; el = angle de départ, tomb = chute au bout"""
        r=s.r;d=Vec((math.cos(az),math.sin(az),0));t=Vec((-math.sin(az),math.cos(az),0));rd=r.random();E=(.20,.45,.44,.30,.09) if nv==4 else (.22,.47,.34,.09) if nv==3 else (.32,.45,.10) if nv==2 else (.44,.26);cx,cy=tex%2*.25,tex//2*.5
        cb=r.uniform(-.16,.16);P=[];an=el;q=Vec(B)
        for j in range(nv+1):
            P.append((q.copy(),an));an2=lerp(el,el-tomb,min(1,(j+.6)/nv)**.8)+(.30 if j==nv-1 else 0);dd=(d+t*cb*j/nv).normalized();q=q+(dd*math.cos(an2)+Vec((0,0,math.sin(an2))))*L/nv;an=an2
        def nappe(dz,k,ext,genre):
            I=[]
            for j in range(nv+1):
                o,an_=P[j];v=j/nv;l=[]
                for i in(-1,0,1):
                    e=E[j]*ext*i;up=Vec((0,0,1))*math.cos(an_)-d*math.sin(an_);x=o+t*e*L*large-Vec((0,0,1))*abs(e)*L*pli*(1+.5*v)+up*dz*(1 if i==0 else .25)*(1-.5*v)*(j>0)+Vec((0,0,1))*e*L*roulis;n=d*.45*(.3+v)+Vec((0,0,1))*.95+t*i*.55
                    ci=math.hypot(x.x-centre[0],x.y-centre[1]);ao=min(1,.30+.75*ss(.05,.85,v))*lerp(.8,1,ss(0,H,x.z)) if genre<1 else min(1,.62+.4*v)
                    l.append((s.p(x,n,(ao,min(1,(v*L/4.)**1.4*(.6 if i==0 else 1)),rd,genre)),(cx+.25*(.5+e),cy+.5*v)))
                I.append(l)
            for j in range(nv):
                for i in(0,1):
                    a,b,c,e=I[j][i],I[j][i+1],I[j+1][i+1],I[j+1][i];g=((a,b,c),(a,c,e)) if i==0 else ((a,b,e),(b,c,e))
                    if j==nv-1 and nv>2:g=((a,b,c),(a,c,e)) if i==0 else ((a,b,e),(b,c,e))
                    for T in g:s.f([x[0] for x in T],[x[1] for x in T])
        nappe(0,0,1.,.5)
        if neige>0:nappe(neige,1,.80,1.)
    def croix(s,B,h,tex,n=2):
        """flèche : cartes dressées en croix"""
        cx,cy=tex%2*.25,tex//2*.5;rd=s.r.random()
        for k in range(n):
            a=k*pi/n+.4;d=Vec((math.cos(a),math.sin(a),0));I=[]
            for e,v in((-.34,.10),(.34,.10),(.30,.6),(-.30,.6),(0,1.)):I.append((s.p(Vec(B)+d*e*h*.62+Vec((0,0,(v-.10)*h)),d*e*2+Vec((0,0,.8)),(1,.5*v,rd,.5)),(cx+.25*(.5+e),cy+.5*v)))
            for T in((0,1,2),(0,2,3),(3,2,4)):s.f([I[i][0] for i in T],[I[i][1] for i in T])
    def tronc(s,L,R,n=7):
        rows=[]
        for j,(p,r_) in enumerate(zip(L,R)):
            c=(lerp(.55,.9,j/len(L)),0,.5,0);h=p[2];rows.append([(s.p(Vec(p)+Vec((math.cos(TAU*i/n),math.sin(TAU*i/n),0))*r_*(1+(.22*math.cos(TAU*i/n*3+1) if j==1 else 0)),(math.cos(TAU*i/n),math.sin(TAU*i/n),.1),c),(i/n,h*.25)) for i in range(n+1)])
        for j in range(len(L)-1):
            for i in range(n):
                a,b,c,d=rows[j][i],rows[j][i+1],rows[j+1][i+1],rows[j+1][i]
                for T in((a,b,c),(a,c,d)):s.f([x[0] for x in T],[x[1] for x in T])
    def objet(s,nom):
        me=bpy.data.meshes.new(nom);me.from_pydata(s.V,[],s.F);me.materials.append(bpy.data.materials.get('V_pin') or bpy.data.materials.new('V_pin'));u=me.uv_layers.new(name='UVMap').data
        for p,uv in zip(me.polygons,s.U):
            for li,q in zip(p.loop_indices,uv):u[li].uv=q
        me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));me.normals_split_custom_set_from_vertices(s.N);c=me.color_attributes.new('Col','BYTE_COLOR','POINT');me.color_attributes.active_color=c
        for i,q in enumerate(s.C):c.data[i].color_srgb=q
        o=bpy.data.objects.new(nom,me);bpy.context.scene.collection.objects.link(o);return o
def arbre(H,R,seed,forme='epicea',loin=False):
    s=A(seed);r=s.r;pen=r.uniform(-.02,.02)+(.05 if forme=='vieux' else 0);cb=r.uniform(.05,.14)
    ax=lambda z:Vec((pen*z+cb*math.sin(z/H*3.6)*(z/H),cb*math.sin(z/H*2.6+1)*(z/H),z));bas={'epicea':.10,'colonne':.13,'fuseau':.07,'vieux':.20}[forme];r0=R*.062+.07
    Z=[-1.2,.05,H*.12,H*.34,H*.60,H*.84,H*.985];s.tronc([ax(z) for z in Z],[r0*1.5,r0*1.35,r0*.98,r0*.75,r0*.5,r0*.24,.012])
    prof={'epicea':lambda w:(1-w)**.80*(1-.10*math.exp(-(w/.10)**2)),'colonne':lambda w:.94*(1-w)**.66*(1-.22*math.exp(-(w/.16)**2)),'fuseau':lambda w:(1-w**1.7)**1.0*(.80+.20*math.sin(w*9)),'vieux':lambda w:(1-w)**.62*(.72+.34*math.sin(w*7.5+.6))}[forme]
    az=r.uniform(0,TAU);w=0.;k=0;n=0;creux=r.uniform(0,TAU)
    pas={'epicea':.0150,'colonne':.0122,'fuseau':.0140,'vieux':.0205}[forme]
    while w<.955:
        z=lerp(H*bas,H*.965,w);l=R*prof(w)*r.uniform(.74,1.16)+.36+.25*w
        l*=1-.28*max(0,math.cos(az-creux))*(forme=='vieux')
        el=lerp(-.10,.62,w**1.3)+r.uniform(-.12,.12);tomb=lerp(.72,.35,w)*r.uniform(.7,1.3)
        if forme=='fuseau':el-=.42*(1-w);tomb*=1.15
        if forme=='colonne':el-=.12*(1-w)
        tx=r.choice({'epicea':(0,1,0,2),'colonne':(0,1,2,0),'fuseau':(1,1,0),'vieux':(2,2,0,3)}[forme])
        if w<.07 and forme!='fuseau' and r.random()<.6:tx=3;l*=.8
        g=l>R*.52;s.rameau(ax(z)-Vec((math.cos(az),math.sin(az),0))*.02,az,l,el,tomb,tx,3 if l>1.7 else 2 if l>.95 else 1,r.uniform(.22,.42)*(1.2 if forme=='fuseau' else 1),neige=.085+.05*r.random() if g and l>1.3 and tx!=3 and n%5<2 else 0,roulis=r.uniform(-.22,.22),H=H,large=r.uniform(.95,1.15)*(1.2 if w>.5 else 1))
        az+=2.399+r.uniform(-.38,.38);w+=pas*r.uniform(.55,1.45)*(1.12-.72*w)*(1.9 if forme=='vieux' and r.random()<.12 else 1);n+=1
    h=H*.13+.35;s.croix(ax(H*.90),h,1);return s,n
ESP={'v_pin_1':(12.,2.9,5,'epicea'),'v_pin_2':(18.,3.5,8,'colonne'),'v_pin_3':(14.5,2.05,21,'fuseau'),'v_pin_4':(11.5,3.2,34,'vieux')}
def materiau(mode):
    m=bpy.data.materials['V_pin'];m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();N=nt.nodes.new;L=nt.links.new
    t=N('ShaderNodeTexImage');t.image=bpy.data.images.load(TEX+'ville_pin.png',check_existing=True);t.image.colorspace_settings.name='Non-Color';t.image.alpha_mode='CHANNEL_PACKED';nn=N('ShaderNodeTexImage');nn.image=bpy.data.images.load(TEX+'ville_pin_n.png',check_existing=True);nn.image.colorspace_settings.name='Non-Color'
    v=N('ShaderNodeVertexColor');v.layer_name='Col';e=N('ShaderNodeEmission');tr=N('ShaderNodeBsdfTransparent');mx=N('ShaderNodeMixShader');o=N('ShaderNodeOutputMaterial');L(tr.outputs[0],mx.inputs[1]);L(e.outputs[0],mx.inputs[2]);L(mx.outputs[0],o.inputs[0])
    def M(op,*a):
        n=N('ShaderNodeMath');n.operation=op
        for i,x in enumerate(a):
            if isinstance(x,(int,float)):n.inputs[i].default_value=x
            else:L(x,n.inputs[i])
        return n.outputs[0]
    s=N('ShaderNodeSeparateColor');L(t.outputs[0],s.inputs[0]);cv=N('ShaderNodeSeparateColor');L(v.outputs[0],cv.inputs[0]);g=v.outputs[1];ec=M('LESS_THAN',g,.25);ne=M('GREATER_THAN',g,.75);vert=s.outputs[1]
    al=M('MAXIMUM',ec,M('MAXIMUM',M('GREATER_THAN',vert,.5),M('MULTIPLY',M('GREATER_THAN',t.outputs[1],.42),M('SUBTRACT',1.,ne))));L(al,mx.inputs[0])
    if mode=='v':
        c=N('ShaderNodeCombineColor');ecl=M('ADD',M('MULTIPLY',ec,.42),M('MULTIPLY',s.outputs[0],M('SUBTRACT',1.,ec)));gm=N('ShaderNodeSeparateColor');L(v.outputs[0],gm.inputs[0]);L(M('MULTIPLY',ecl,gm.outputs[0]),c.inputs[0]);L(M('MULTIPLY',vert,M('SUBTRACT',1.,ec)),c.inputs[1]);L(M('MAXIMUM',ec,s.outputs[2]),c.inputs[2]);L(c.outputs[0],e.inputs[0])
    else:
        nm=N('ShaderNodeNormalMap');nm.uv_map='UVMap';L(nn.outputs[0],nm.inputs[1]);q=N('ShaderNodeVectorTransform');q.vector_type='NORMAL';q.convert_from='WORLD';q.convert_to='CAMERA';ge=N('ShaderNodeNewGeometry');bf=N('ShaderNodeMix');bf.data_type='VECTOR';L(ge.outputs['Backfacing'],bf.inputs[0]);L(nm.outputs[0],bf.inputs[4]);fl=N('ShaderNodeVectorMath');fl.operation='SCALE';fl.inputs[3].default_value=-1;L(nm.outputs[0],fl.inputs[0]);L(fl.outputs[0],bf.inputs[5]);L(bf.outputs[1],q.inputs[0])
        a=N('ShaderNodeVectorMath');a.operation='MULTIPLY_ADD';a.inputs[1].default_value=(.5,.5,-.5);a.inputs[2].default_value=(.5,.5,.5);L(q.outputs[0],a.inputs[0]);L(a.outputs[0],e.inputs[0])
def cuit(o,H,W,mode):
    SC=bpy.context.scene;SC.render.engine='CYCLES';SC.cycles.samples=24;SC.cycles.use_denoising=False;SC.cycles.transparent_max_bounces=64;SC.render.film_transparent=True;SC.render.threads_mode='FIXED';SC.render.threads=2;SC.render.resolution_y=1024;SC.render.resolution_x=max(256,int(1024*W/H));SC.view_settings.view_transform='Raw';SC.render.image_settings.file_format='PNG';SC.render.image_settings.color_mode='RGBA';SC.render.image_settings.color_depth='16';materiau(mode)
    c=bpy.data.cameras.new('c');c.type='ORTHO';c.ortho_scale=max(H,W);co=bpy.data.objects.new('c',c);SC.collection.objects.link(co);SC.camera=co;co.location=(0,60,H/2);co.rotation_euler=(Vec((0,-1,0))).to_track_quat('-Z','Y').to_euler();SC.render.filepath=S+f'im_{mode}.png';bpy.ops.render.render(write_still=True);im=bpy.data.images.load(S+f'im_{mode}.png');im.colorspace_settings.name='Non-Color';w,h=im.size;a=np.array(im.pixels[:],np.float32).reshape(h,w,4)[::-1];bpy.data.images.remove(im);return a
def reduit(a,w,h):return np.dstack([np.asarray(Image.fromarray(a[...,i]).resize((w,h),Image.BOX if a.shape[1]>w else Image.BILINEAR)) for i in range(a.shape[2])])
if __name__=='__main__':
    z=np.load(S+'rameaux.npz');js=json.load(open(J));T=np.zeros((1024,2048,4),np.float32);NN=np.zeros((1024,2048,3),np.float32);NN[...]=(.5,.5,1.);T[:,:1024]=z['T'];NN[:,:1024]=z['N']
    for k,(nom,(H,R,seed,fo)) in enumerate(ESP.items()):
        bpy.ops.wm.read_factory_settings(use_empty=True);s,n=arbre(H,R,seed,fo);o=s.objet(nom);sortie(nom,[o]);t=tris(o);X=max(math.hypot(v[0],v[1]) for v in s.V);h=max(v[2] for v in s.V);dx=max(abs(v[0]) for v in s.V);dy=max(abs(v[1]) for v in s.V);h2=round(h+.15,2);W=round(2*X+.1,2)
        js[nom]={'r':round(X,2),'x':round(dx,2),'z':round(dy,2),'h':round(h,2),'tris':t,'toit':[],'tris_l':4,'tris_col':js.get(nom,js['v_pin_1']).get('tris_col'),'carte':[W,h2]};print(nom,t,'tri',n,'rameaux',js[nom]['carte'],flush=True)
        if '--nu' in sys.argv:continue
        a=cuit(o,h2,W,'v');b=cuit(o,h2,W,'n');al=a[...,3:4];q=lambda y:np.where(al>.004,y/np.maximum(al,.004),0)
        P=reduit(np.dstack([a[...,:3],al]),256,1024);al2=np.maximum(P[...,3:4],1e-3);cl=P[...,:3]/al2;cl=np.where(P[...,3:4]>.03,cl,np.array([.35,.0,.0]));nb=reduit(b[...,:3],256,1024)/al2;nb=np.where(P[...,3:4]>.03,nb,.5);nv=nb*2-1;nv/=np.maximum(np.linalg.norm(nv,axis=2,keepdims=True),.2);x=1024+k*256
        T[:,x:x+256]=np.dstack([cl[...,0:1],cl[...,1:2],cl[...,2:3],np.clip(P[...,3:4]*1.1,0,1)]);T[:,x:x+2,3]=0;T[:,x+254:x+256,3]=0;T[0:2,x:x+256,3]=0;NN[:,x:x+256]=nv*.5+.5
    json.dump(js,open(J,'w'),indent=1)
    if '--nu' not in sys.argv:
        Image.fromarray((np.clip(T,0,1)*255+.5).astype(np.uint8)).save(TEX+'ville_pin.png');Image.fromarray((np.clip(NN,0,1)*255+.5).astype(np.uint8)).save(TEX+'ville_pin_n.png')
        c=T[:,1024:];g=c[...,1:2];col=(np.array([.055,.105,.075])*2.6*c[...,:1]*(1-g)+g*.85*(.55+.45*NN[:,1024:,1:2]));v=.4*(1-c[...,3:4])+col*c[...,3:4];Image.fromarray((np.clip(v,0,1)**.6*255).astype(np.uint8)).save(S+'loin.png')
