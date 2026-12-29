import bpy, math, os, numpy as np
from mathutils import Vector, Matrix
SRC='/opt/tk/src/'; OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/chars/'; PV='/opt/tk/pv/'; os.makedirs(PV,exist_ok=True); os.makedirs(OUT,exist_ok=True)
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def imp(p): 
    b=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p); return [o for o in bpy.data.objects if o not in b]
def look(cam,tgt):
    d=Vector(tgt)-cam.location; cam.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
def render(path,cams,res=(600,800),spp=24,lights=None,bg=(.05,.055,.06)):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=spp; s.cycles.use_denoising=True; s.cycles.device='CPU'; s.render.threads_mode='FIXED'; s.render.threads=3
    s.render.resolution_x,s.render.resolution_y=res; s.view_settings.view_transform='AgX'
    w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*bg,1); w.node_tree.nodes['Background'].inputs[1].default_value=1.2
    for loc,e,sz,c in lights or [((-3,-4,5),500,2,(1,.92,.8)),((4,3,4),700,1.5,(1,.8,.5)),((3,-4,1),90,3,(.6,.8,.8))]:
        l=bpy.data.lights.new('a','AREA'); l.energy=e; l.size=sz; l.color=c; o=bpy.data.objects.new('a',l); s.collection.objects.link(o); o.location=loc; look(o,(0,0,1))
    ims=[]
    for i,(loc,tgt,lens) in enumerate(cams):
        c=bpy.data.cameras.new('c'); c.lens=lens; o=bpy.data.objects.new('c',c); s.collection.objects.link(o); o.location=loc; look(o,tgt); s.camera=o
        s.render.filepath=f'/tmp/_r{os.getpid()}_{i}.png'; bpy.ops.render.render(write_still=True); ims.append(s.render.filepath)
    from PIL import Image
    I=[Image.open(p).convert('RGB') for p in ims]; W=Image.new('RGB',(sum(i.width for i in I),I[0].height)); x=0
    for i in I: W.paste(i,(x,0)); x+=i.width
    W.save(path)
PH='/opt/tk/phc/'
rng=np.random.default_rng(7)
def body(scales, keep_hands=True, F=False):
    """corps de base, proportions modifiées par os, pose de repos réappliquée"""
    reset(); obs=imp(SRC+'base/Superhero_%s_FullBody.gltf'%('Female' if F else 'Male'))
    arm=[o for o in obs if o.type=='ARMATURE'][0]; me=[o for o in obs if o.name.lower().startswith('superhero') and o.type=='MESH'][0]
    for o in obs:
        if o not in (arm,me): bpy.data.objects.remove(o)
    bpy.context.view_layer.objects.active=arm; arm.select_set(True)
    for b in arm.data.bones:
        base=b.name.split('_')[0]
        if base not in ('index','middle','ring','pinky','thumb'): b.inherit_scale='NONE'
    bpy.ops.object.mode_set(mode='POSE')
    for n,(sx,sy,sz,loc) in scales.items():
        for s in ('_l','_r'):
            pb=arm.pose.bones.get(n+s) or (arm.pose.bones.get(n) if s=='_l' else None)
            if pb is None: continue
            pb.scale=(sx,sy,sz); 
            if loc: pb.location=loc
    bpy.context.view_layer.update()
    dg=bpy.context.evaluated_depsgraph_get(); ev=me.evaluated_get(dg); co=np.empty(len(ev.data.vertices)*3); ev.data.vertices.foreach_get('co',co)
    me.data.vertices.foreach_set('co',co); me.data.update()
    bpy.ops.pose.armature_apply(selected=False); bpy.ops.object.mode_set(mode='OBJECT')
    return arm,me
def verts(o):
    a=np.empty(len(o.data.vertices)*3); o.data.vertices.foreach_get('co',a); return a.reshape(-1,3)
def setv(o,a): o.data.vertices.foreach_set('co',a.reshape(-1)); o.data.update()
def norms(o):
    a=np.empty(len(o.data.vertices)*3); o.data.vertices.foreach_get('normal',a); return a.reshape(-1,3)
def weights(o):
    W=np.zeros((len(o.data.vertices),len(o.vertex_groups)))
    for v in o.data.vertices:
        for g in v.groups: W[v.index,g.group]=g.weight
    return W/np.maximum(W.sum(1,keepdims=True),1e-6),{g.name:g.index for g in o.vertex_groups}
def snoise(p,scale,seed=0,oct=3):
    from mathutils import noise
    q=p*scale+seed*17.3; return np.array([noise.fractal(Vector(x),1.0,2.0,oct) for x in q])
def mk(name,v,f,mat=None,smooth=True):
    m=bpy.data.meshes.new(name); m.from_pydata([tuple(x) for x in v],[],[tuple(x) for x in f]); m.validate(); m.update()
    o=bpy.data.objects.new(name,m); bpy.context.scene.collection.objects.link(o)
    if smooth: m.shade_smooth()
    if mat: m.materials.append(mat)
    return o
def tube(pts,rad,n=10,rough=0,seed=0,cap=True,ellip=(1,1),twist=0):
    """balayage le long d'une courbe ; rad liste de rayons"""
    r=np.random.default_rng(seed); P=np.array(pts,float); T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True)
    up=np.array([0,0,1.]) if abs(T[0][2])<.9 else np.array([1.,0,0]); V=[];F=[]
    N=np.cross(T[0],up); N/=np.linalg.norm(N)
    for i in range(len(P)):
        N=N-T[i]*N.dot(T[i]); N/=np.linalg.norm(N); B=np.cross(T[i],N)
        for k in range(n):
            a=2*math.pi*k/n+twist*i; q=rad[i]*(1+rough*r.uniform(-1,1)); V.append(P[i]+N*math.cos(a)*q*ellip[0]+B*math.sin(a)*q*ellip[1])
    for i in range(len(P)-1):
        for k in range(n): F.append((i*n+k,i*n+(k+1)%n,(i+1)*n+(k+1)%n,(i+1)*n+k))
    if cap: F.append(tuple(range(n))[::-1]); F.append(tuple((len(P)-1)*n+k for k in range(n)))
    return np.array(V),F
def bez(ps,n=14):
    ps=np.array(ps,float); out=[]
    for t in np.linspace(0,1,n):
        q=ps.copy()
        while len(q)>1: q=q[:-1]*(1-t)+q[1:]*t
        out.append(q[0])
    return np.array(out)
def bind(o,arm,bones):
    """bones: nom ou dict nom->poids(array)"""
    if isinstance(bones,str): bones={bones:np.ones(len(o.data.vertices))}
    for b,w in bones.items():
        g=o.vertex_groups.new(name=b)
        for i,x in enumerate(w):
            if x>.004: g.add([i],float(x),'REPLACE')
def join(objs,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    if len(objs)>1: bpy.ops.object.join()
    objs[0].name=name; return objs[0]
def recalc(o):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
def newuv(o,smart=None,angle=1.15):
    """UV 'bake' : islands existants + projection auto des parties ajoutées, empaquetés"""
    m=o.data; 
    if 'UVMap' not in m.uv_layers: m.uv_layers.new(name='UVMap')
    m.uv_layers['UVMap'].active=True
    u=m.uv_layers.new(name='bake',do_init=True); m.uv_layers.active=u
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.context.scene.tool_settings.use_uv_select_sync=True
    if smart is not None:
        sel=np.zeros(len(m.polygons),bool); sel[smart]=True
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
        m.polygons.foreach_set('select',sel); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.uv.smart_project(angle_limit=angle,island_margin=.004); bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(margin=.004,rotate=True); bpy.ops.object.mode_set(mode='OBJECT')
# ---- noeuds
class NT:
    def __init__(s,mat): 
        mat.use_nodes=True; s.t=mat.node_tree; s.t.nodes.clear(); s.out=s.t.nodes.new('ShaderNodeOutputMaterial')
    def n(s,ty,**k):
        x=s.t.nodes.new('ShaderNode'+ty)
        for a,v in k.items():
            if a.startswith('i_'):
                key=a[2:]; key=int(key) if key.isdigit() else key.replace('_',' ')
                if isinstance(v,bpy.types.NodeSocket): s.t.links.new(v,x.inputs[key])
                else: x.inputs[key].default_value=v
            else: setattr(x,a,v)
        return x
    def m(s,op,a,b=0.,c=None,clamp=False):
        x=s.n('Math',operation=op,use_clamp=clamp,i_0=a,i_1=b)
        if c is not None:
            if isinstance(c,bpy.types.NodeSocket): s.t.links.new(c,x.inputs[2])
            else: x.inputs[2].default_value=c
        return x.outputs[0]
    def ss(s,v,a,b,lo=0.,hi=1.): return s.n('MapRange',interpolation_type='SMOOTHSTEP',i_0=v,i_1=a,i_2=b,i_3=lo,i_4=hi).outputs[0]
    def mix(s,f,a,b,mode='MIX'):
        x=s.n('MixRGB',blend_type=mode); 
        for i,v in enumerate((f,a,b)):
            if isinstance(v,bpy.types.NodeSocket): s.t.links.new(v,x.inputs[i])
            else: x.inputs[i].default_value=v if i==0 else (*v[:3],1)
        return x.outputs[0]
    def pos(s): return s.n('NewGeometry').outputs['Position']
    def vm(s,op,a,b): 
        x=s.n('VectorMath',operation=op,i_0=a)
        if isinstance(b,bpy.types.NodeSocket): s.t.links.new(b,x.inputs[1])
        elif op=='SCALE': x.inputs['Scale'].default_value=b
        else: x.inputs[1].default_value=b
        return x.outputs[0]
    def noise(s,sc,det=5,co=None,rough=.55): return s.n('TexNoise',i_Vector=co or s.pos(),i_Scale=sc,i_Detail=det,i_Roughness=rough).outputs[0]
    def img(s,f,sc=1.,box=True,col=False,uv=None,co=None):
        im=bpy.data.images.load(f,check_existing=True); im.colorspace_settings.name='sRGB' if col else 'Non-Color'
        if box: return s.n('TexImage',image=im,projection='BOX',projection_blend=.25,i_Vector=s.vm('SCALE',co or s.pos(),sc)).outputs[0]
        return s.n('TexImage',image=im,i_Vector=s.n('UVMap',uv_map=uv).outputs[0]).outputs[0]
def bake(o,mats_out,base,size=2048,spp=1):
    size=int(os.environ.get('SIZE',size))
    """mats_out: liste de (mat, NT, dict(passe->socket), normal_socket). Produit base_{d,orm,n}.jpg"""
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.render.threads_mode='FIXED'; s.render.threads=3; s.cycles.use_denoising=False
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; o.data.uv_layers['bake'].active=True; o.data.uv_layers['bake'].active_render=True
    res={}
    for p in ['d','orm','n']+(['p'] if 'p' in mats_out[0][2] else []):
        im=bpy.data.images.new(base+p,size,size,alpha=False,float_buffer=False); im.colorspace_settings.name='sRGB' if p=='d' else 'Non-Color'
        for mat,nt,ps,nrm in mats_out:
            t=nt.n('TexImage',image=im); nt.t.nodes.active=t
            if p=='n': bs=nt.n('BsdfDiffuse',i_Normal=nrm) if nrm else nt.n('BsdfDiffuse'); nt.t.links.new(bs.outputs[0],nt.out.inputs[0])
            else: e=nt.n('Emission',i_Color=ps[p]); nt.t.links.new(e.outputs[0],nt.out.inputs[0])
        s.cycles.samples=({'d':2,'orm':6,'n':2} if size<2000 else {'d':4,'orm':16,'n':4}).get(p,1)
        s.render.bake.margin=12
        bpy.ops.object.bake(type='NORMAL' if p=='n' else 'EMIT')
        im.filepath_raw=OUT+base+'_'+p+'.png'; im.file_format='PNG'; im.save(); res[p]=im
    # matériau final
    M=bpy.data.materials.new(base); nt=NT(M)
    d=nt.n('TexImage',image=res['d']).outputs[0]; r=nt.n('SeparateColor',i_0=nt.n('TexImage',image=res['orm']).outputs[0]); nm=nt.n('NormalMap',i_Color=nt.n('TexImage',image=res['n']).outputs[0]).outputs[0]
    b=nt.n('BsdfPrincipled',i_Base_Color=d,i_Roughness=r.outputs[1],i_Metallic=r.outputs[2],i_Normal=nm); nt.t.links.new(b.outputs[0],nt.out.inputs[0])
    o.data.materials.clear(); o.data.materials.append(M)
    for pl in o.data.polygons: pl.material_index=0
    for l in [l.name for l in o.data.uv_layers if l.name!='bake']: o.data.uv_layers.remove(o.data.uv_layers[l])
    return M
def export(arm,o,name):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); arm.select_set(True); o.parent=arm
    if not any(m.type=='ARMATURE' for m in o.modifiers): md=o.modifiers.new('a','ARMATURE'); md.object=arm
    mats=[m for m in o.data.materials]; clean=bpy.data.materials.new(name)
    bpy.ops.wm.save_as_mainfile(filepath=PV+name+'.blend',check_existing=False)
    o.data.materials.clear(); o.data.materials.append(clean)
    bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',use_selection=True,export_animations=False,export_skins=True,export_yup=True,export_tangents=True,export_image_format='NONE')
    o.data.materials.clear(); [o.data.materials.append(m) for m in mats]
    print(name,'tris',sum(len(p.vertices)-2 for p in o.data.polygons),'verts',len(o.data.vertices))
