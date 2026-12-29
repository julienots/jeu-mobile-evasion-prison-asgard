"""Apercu Cycles d'un GLB avec les matieres : render.py sortie glb[,glb] camx,y,z tx,y,z [fov] [lumiere x,y,z,puissance ...] (repere Blender)"""
import sys,bpy,math,os
from mathutils import Vector
from lib import *
def setup_mat(m,terrain=False):
    n=m.name.split('.')[0]
    if not n.startswith('M_'):return
    k=n[2:];nt=m.node_tree;nt.nodes.clear();N=nt.nodes.new;L=nt.links.new;b=N('ShaderNodeBsdfPrincipled');o=N('ShaderNodeOutputMaterial');L(b.outputs[0],o.inputs[0]);va=N('ShaderNodeVertexColor');va.layer_name='Color' if False else ''
    def img(f,nc=False):
        t=N('ShaderNodeTexImage');t.image=bpy.data.images.load(f,check_existing=True)
        if nc:t.image.colorspace_settings.name='Non-Color'
        return t
    def pbr(k,sc=1.):
        uv=N('ShaderNodeTexCoord');mp=N('ShaderNodeMapping');mp.inputs['Scale'].default_value=(sc,)*3;L(uv.outputs['UV'],mp.inputs[0]);r=[img(TEX+k+s,i>0) for i,s in enumerate(('_d.jpg','_n.jpg','_arm.jpg'))]
        for t in r:L(mp.outputs[0],t.inputs[0])
        return r
    SC={'basalte':.4,'marbre':.3,'or':.5,'os':1.2,'falaise':.16,'pave':.4,'sol':.35,'fer':.7}
    if k=='herbe':
        t=img(TEX+'herbe_d.png');L(t.outputs[0],b.inputs['Base Color']);L(t.outputs[1],b.inputs['Alpha']);b.inputs['Roughness'].default_value=.8;return
    if k in('lumiere','fissure'):
        b.inputs['Emission Color'].default_value=(1,.75,.4,1) if k=='lumiere' else (.02,.02,.02,1);b.inputs['Emission Strength'].default_value=12 if k=='lumiere' else 0;b.inputs['Base Color'].default_value=(.02,.02,.02,1);return
    if k=='terrain':
        s=N('ShaderNodeSeparateColor');L(va.outputs[0],s.inputs[0]);a,p,f=pbr('sol',.3),pbr('pave',.35),pbr('falaise',.1);x=N('ShaderNodeMix');x.data_type='RGBA';y=N('ShaderNodeMix');y.data_type='RGBA'
        L(s.outputs[1],x.inputs[0]);L(a[0].outputs[0],x.inputs[6]);L(p[0].outputs[0],x.inputs[7]);L(s.outputs[2],y.inputs[0]);L(x.outputs[2],y.inputs[6]);L(f[0].outputs[0],y.inputs[7]);mu=N('ShaderNodeVectorMath');mu.operation='SCALE';L(y.outputs[2],mu.inputs[0]);L(s.outputs[0],mu.inputs[3]);L(mu.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.9;return
    if not os.path.exists(TEX+k+'_d.jpg'):return
    d,n_,arm=pbr(k,SC.get(k,.5));mx=N('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;L(d.outputs[0],mx.inputs[6]);L(va.outputs[0],mx.inputs[7]);L(mx.outputs[2],b.inputs['Base Color']);s=N('ShaderNodeSeparateColor');L(arm.outputs[0],s.inputs[0]);L(s.outputs[1],b.inputs['Roughness']);L(s.outputs[2],b.inputs['Metallic']);nm=N('ShaderNodeNormalMap');L(n_.outputs[0],nm.inputs['Color']);L(nm.outputs[0],b.inputs['Normal'])
def load(g):
    b=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=OUT+g+'.glb' if '/' not in g else g);n=[o for o in bpy.data.objects if o not in b]
    for m in bpy.data.materials:
        if not m.get('ok'):m['ok']=1;setup_mat(m)
    return n
def shot(out,cam,tgt,fov=60,lights=(),sun=(None,3),amb=.25,res=(640,360),spp=24,cull=True,bg=(.5,.6,.65)):
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=spp;s.cycles.use_denoising=True;s.cycles.max_bounces=4;s.render.threads_mode='FIXED';s.render.threads=2;s.render.resolution_x,s.render.resolution_y=res;s.view_settings.view_transform='AgX'
    for o in [o for o in s.objects if o.type in('CAMERA','LIGHT')]:bpy.data.objects.remove(o)
    c=bpy.data.cameras.new('c');c.angle=math.radians(fov);c.clip_end=5000;co=bpy.data.objects.new('c',c);s.collection.objects.link(co);co.location=cam;co.rotation_euler=(Vector(tgt)-Vector(cam)).to_track_quat('-Z','Y').to_euler();s.camera=co
    for x,y,z,p in lights:l=bpy.data.lights.new('l','POINT');l.energy=p;l.color=(1,.86,.66);l.shadow_soft_size=.4;lo=bpy.data.objects.new('l',l);lo.location=(x,y,z);s.collection.objects.link(lo)
    if sun[0]:l=bpy.data.lights.new('s','SUN');l.energy=sun[1];l.color=(1,.88,.68);l.angle=.02;lo=bpy.data.objects.new('s',l);lo.rotation_euler=(-Vector(sun[0])).to_track_quat('-Z','Y').to_euler();s.collection.objects.link(lo)
    if not s.world:s.world=bpy.data.worlds.new('w');s.world.use_nodes=True
    s.world.node_tree.nodes['Background'].inputs[0].default_value=(*bg,1);s.world.node_tree.nodes['Background'].inputs[1].default_value=amb;s.render.filepath=PREV+out+'.png';bpy.ops.render.render(write_still=True)
