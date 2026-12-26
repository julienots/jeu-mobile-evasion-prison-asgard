"""Scans Poly Haven -> decimes, textures jpg, origine au sol."""
import sys
from lib import *
L={'namaqualand_boulder_02':('ph_rocher_a',2200,1),'namaqualand_boulder_03':('ph_rocher_b',2600,1),'namaqualand_boulder_05':('ph_rocher_c',1400,1),'namaqualand_cliff_02':('ph_falaise_a',3000,1),'rock_face_02':('ph_falaise_b',2800,1),'rock_face_01':('ph_falaise_c',2600,1),'gothic_statue':('ph_statue',7000,1),'dead_tree_trunk_02':('ph_arbre_couche',2600,1),'dead_quiver_trunk':('ph_arbre_mort',2400,1),'tree_stump_01':('ph_souche',2000,1),'marble_bust_01':('ph_buste',5000,1),'rock_moss_set_01':('ph_rochers_set',3000,1)}
def do(n):
    nm,T,_=L[n];reset();bpy.ops.import_scene.gltf(filepath=f'/opt/tk/ph/mod/{n}/{n}.gltf');ob=[o for o in bpy.data.objects if o.type=='MESH']
    for o in bpy.data.objects:o.select_set(o in ob)
    bpy.context.view_layer.objects.active=ob[0]
    if len(ob)>1:bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active;bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM');bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    t=tris(o)
    if t>T:m=o.modifiers.new('d','DECIMATE');m.ratio=T/t;bpy.ops.object.modifier_apply(modifier='d')
    v=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',v);v=v.reshape(-1,3);c=(v.min(0)+v.max(0))/2;z=np.percentile(v[:,2],1.5);o.data.transform(Matrix.Translation((-c[0],-c[1],-z)));o.name=o.data.name=nm
    for a in list(o.data.color_attributes):o.data.color_attributes.remove(a)
    bpy.ops.object.shade_smooth()
    import os
    for im in bpy.data.images:
        if im.size[0]>1024:im.scale(1024,1024)
        if 'arm' in im.name.lower() or 'rough' in im.name.lower() or 'metal' in im.name.lower():im.scale(512,512)
    for im in bpy.data.images:
        if 'diff' in im.name.lower():   # etalonnage palette : pierre grise-ocre, mousse eteinte
            a=np.empty(im.size[0]*im.size[1]*4,np.float32);im.pixels.foreach_get(a);a=a.reshape(-1,4);l=(a[:,:3]@np.array([.3,.59,.11],np.float32))[:,None];k=.55 if n in('gothic_statue','marble_bust_01') else .28;t=np.array([1.06,.97,.84],np.float32);m=l.mean();l2=np.clip((l-m)*1.1+m*.55+.10,0,1);a[:,:3]=np.clip((l2+(a[:,:3]-l)*k)*t,0,1);im.pixels.foreach_set(a.ravel());im.update();im.pack()
    if n=='marble_bust_01':
        for q in o.data.materials[0].node_tree.nodes:
            if q.type=='BSDF_PRINCIPLED':
                for z_,v_ in(('Metallic',0.),('Roughness',.72)):
                    [o.data.materials[0].node_tree.links.remove(l) for l in list(q.inputs[z_].links)];q.inputs[z_].default_value=v_
    for x in bpy.data.objects:x.select_set(x==o)
    bpy.ops.export_scene.gltf(filepath=OUT+nm+'.glb',use_selection=True,export_format='GLB',export_image_format='JPEG',export_jpeg_quality=85,export_animations=False)
    print(nm,n,tris(o),'tris',[round(x,2) for x in o.dimensions],os.path.getsize(OUT+nm+'.glb')//1024,'Ko',[(i.name,tuple(i.size)) for i in bpy.data.images if i.size[0]],flush=True)
if __name__=='__main__':[do(n) for n in(sys.argv[1:] or L)]
