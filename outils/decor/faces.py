"""Controle des faces inversees : dos = magenta. Rapporte le % de pixels au dos par vue."""
import sys
from render import *
from vues import V
m=bpy.data.materials
for g in sys.argv[1:]:
    reset();n=load(g)
    mt=bpy.data.materials.new('chk');mt.use_nodes=True;nt=mt.node_tree;nt.nodes.clear();ge=nt.nodes.new('ShaderNodeNewGeometry');e=nt.nodes.new('ShaderNodeEmission');mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.inputs[6].default_value=(0,.3,0,1);mx.inputs[7].default_value=(1,0,1,1);nt.links.new(ge.outputs['Backfacing'],mx.inputs[0]);nt.links.new(mx.outputs[2],e.inputs[0]);o=nt.nodes.new('ShaderNodeOutputMaterial');nt.links.new(e.outputs[0],o.inputs[0])
    for q in n:
        if q.type=='MESH':
            for i in range(len(q.data.materials)):q.data.materials[i]=mt
    r=[]
    for i,(c,t,f) in enumerate(V[g]):
        shot('bf_'+g+str(i),c,t,f,[],res=(320,180),spp=1,amb=0,bg=(0,0,0));im=bpy.data.images.load(PREV+'bf_'+g+f'{i}.png',check_existing=False);a=np.empty(320*180*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(-1,4);r.append(round(100*float(((a[:,0]>.4)&(a[:,1]<.35)).mean()),2))
    print('DOS',g,r,flush=True)
