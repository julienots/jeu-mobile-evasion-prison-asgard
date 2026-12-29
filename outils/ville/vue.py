"""Planche : vue.py sortie W H spp nom[:x:y:rot] ... [--cam x,y,z --but x,y,z --fov f] ; range les modules et rend en Cycles avec les tableaux de textures"""
import sys,math,bpy
sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/decor')
from lib import OUT,TEX
from mathutils import Vector
T='/tmp/claude-0/s/964121020925/scratchpad/ville/'
def matiere(m):
    m.use_nodes=True;nt=m.node_tree;nt.nodes.clear();N=nt.nodes.new;L=nt.links.new;b=N('ShaderNodeBsdfPrincipled');o=N('ShaderNodeOutputMaterial');L(b.outputs[0],o.inputs[0])
    def M(op,*a):
        n=N('ShaderNodeMath');n.operation=op
        for i,x in enumerate(a):
            if isinstance(x,(int,float)):n.inputs[i].default_value=x
            else:L(x,n.inputs[i])
        return n.outputs[0]
    u1=N('ShaderNodeUVMap');u1.uv_map='UVMap';u2=N('ShaderNodeUVMap');u2.uv_map='UVMap.001';s1=N('ShaderNodeSeparateXYZ');s2=N('ShaderNodeSeparateXYZ');L(u1.outputs[0],s1.inputs[0]);L(u2.outputs[0],s2.inputs[0])
    lay=M('ROUND',s2.outputs[0]);v=M('DIVIDE',M('ADD',M('SUBTRACT',10.,M('MINIMUM',lay,10.)),M('ADD',M('MULTIPLY',M('FRACT',s1.outputs[1]),.998),.001)),11.);c=N('ShaderNodeCombineXYZ');L(s1.outputs[0],c.inputs[0]);L(v,c.inputs[1])
    t=[]
    for k in('d','n','arm'):
        x=N('ShaderNodeTexImage');x.image=bpy.data.images.load(TEX+f'ville_{k}.png',check_existing=True);x.interpolation='Linear'
        if k!='d':x.image.colorspace_settings.name='Non-Color'
        L(c.outputs[0],x.inputs[0]);t.append(x)
    va=N('ShaderNodeVertexColor');va.layer_name='Color';mx=N('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;L(t[0].outputs[0],mx.inputs[6]);L(va.outputs[0],mx.inputs[7]);L(mx.outputs[2],b.inputs['Base Color'])
    se=N('ShaderNodeSeparateColor');L(t[2].outputs[0],se.inputs[0]);L(se.outputs[1],b.inputs['Roughness']);L(se.outputs[2],b.inputs['Metallic']);nm=N('ShaderNodeNormalMap');nm.uv_map='UVMap';L(t[1].outputs[0],nm.inputs[1]);L(nm.outputs[0],b.inputs['Normal'])
    L(t[0].outputs[0],b.inputs['Emission Color']);L(M('MULTIPLY',M('COMPARE',lay,6.,.1),FENE),b.inputs['Emission Strength'])
    d=N('ShaderNodeBsdfDiffuse');d.inputs[0].default_value=(.80,.85,.90,1);ms=N('ShaderNodeMixShader');L(M('GREATER_THAN',lay,10.5),ms.inputs[0]);L(b.outputs[0],ms.inputs[1]);L(d.outputs[0],ms.inputs[2]);L(ms.outputs[0],o.inputs[0])   # neige et glaçons
    if NEIGE:
        g=N('ShaderNodeNewGeometry');sp=N('ShaderNodeSeparateXYZ');L(g.outputs['Normal'],sp.inputs[0]);nz=N('ShaderNodeMapRange');nz.inputs[1].default_value=.45;nz.inputs[2].default_value=.7;L(sp.outputs[2],nz.inputs[0]);d=N('ShaderNodeBsdfDiffuse');d.inputs[0].default_value=(.8,.85,.9,1);ms=N('ShaderNodeMixShader');L(nz.outputs[0],ms.inputs[0]);L(b.outputs[0],ms.inputs[1]);L(d.outputs[0],ms.inputs[2]);L(ms.outputs[0],o.inputs[0])
FENE=1.6;NEIGE='--neige' in sys.argv
def scene(a):
    pass
if __name__=='__main__':
    A=sys.argv[1:];op={}
    for k in('--cam','--but','--fov','--sol','--soleil'):
        if k in A:i=A.index(k);op[k]=A[i+1];del A[i:i+2]
    A=[x for x in A if x!='--neige'];out,W,H,spp=A[0],int(A[1]),int(A[2]),int(A[3]);bpy.ops.wm.read_factory_settings(use_empty=True);x0=0;S=bpy.context.scene;hm=0;rows=[]
    for e in A[4:]:
        q=e.split(':');av=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=OUT+q[0]+'.glb');ob=[o for o in bpy.data.objects if o not in av and o.type=='MESH'];bb=[o.matrix_world@Vector(c) for o in ob for c in o.bound_box];r=max(max(abs(p.x),abs(p.y)) for p in bb);hm=max(hm,max(p.z for p in bb))
        if len(q)>2:px,py=float(q[1]),float(q[2])
        else:px,py=x0+r,0;x0+=2*r+2
        ro=math.radians(float(q[3]) if len(q)>3 else (25 if len(q)<=2 else 0))
        for o in ob:
            from mathutils import Matrix;o.matrix_world=Matrix.Translation((px,py,0))@Matrix.Rotation(ro,4,'Z')@o.matrix_world
    if x0>0:
        for o in S.objects:
            if o.type=='MESH' and len(A[4].split(':'))<=2:o.location.x-=x0/2
    for m in bpy.data.materials:matiere(m)
    if op.get('--sol','1')=='1':
        bpy.ops.mesh.primitive_plane_add(size=2000);g=bpy.data.materials.new('sol');g.use_nodes=True;g.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.30,.33,.36,1) if not NEIGE else (.75,.8,.85,1);bpy.context.object.data.materials.append(g)
    S.render.engine='CYCLES';S.cycles.samples=spp;S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.render.threads_mode='FIXED';S.render.threads=3;S.render.resolution_x,S.render.resolution_y=W,H;S.render.image_settings.file_format='JPEG';S.view_settings.view_transform='AgX'
    fov=float(op.get('--fov',38));c=bpy.data.cameras.new('c');c.angle=math.radians(fov);c.clip_end=5000;co=bpy.data.objects.new('c',c);S.collection.objects.link(co);S.camera=co
    if '--cam' in op:p=Vector([float(z) for z in op['--cam'].split(',')]);b=Vector([float(z) for z in op['--but'].split(',')])
    else:
        w=max(x0,hm*W/H*1.15);d=w/2/math.tan(c.angle/2)*1.08;p=Vector((0,d*.97,d*.26+hm*.25));b=Vector((0,0,hm*.44))
    co.location=p;co.rotation_euler=(b-p).to_track_quat('-Z','Y').to_euler();sd=[float(z) for z in op.get('--soleil','-.55,.75,.62').split(',')]
    l=bpy.data.lights.new('s','SUN');l.energy=3.6;l.color=(1,.86,.68);l.angle=.02;lo=bpy.data.objects.new('s',l);lo.rotation_euler=(-Vector(sd)).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(lo)
    S.world=bpy.data.worlds.new('w');S.world.use_nodes=True;S.world.node_tree.nodes['Background'].inputs[0].default_value=(.42,.52,.62,1);S.world.node_tree.nodes['Background'].inputs[1].default_value=.55;S.render.filepath=T+out;bpy.ops.render.render(write_still=True)
