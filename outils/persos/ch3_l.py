import bpy
# version allégée de l'ombre du Froid, mêmes textures
bpy.ops.wm.open_mainfile(filepath='/opt/tk/pv/givre.blend')
o=[x for x in bpy.data.objects if x.type=='MESH'][0]; a=[x for x in bpy.data.objects if x.type=='ARMATURE'][0]
bpy.context.view_layer.objects.active=o; m=o.modifiers.new('d','DECIMATE'); m.ratio=1500/sum(len(p.vertices)-2 for p in o.data.polygons); bpy.ops.object.modifier_move_to_index(modifier='d',index=0); bpy.ops.object.modifier_apply(modifier='d')
o.data.materials.clear(); o.data.materials.append(bpy.data.materials.new('givre_l')); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); a.select_set(True)
bpy.ops.export_scene.gltf(filepath='/home/user/millionieme-hiver/jeu/assets/chars/givre_l.glb',use_selection=True,export_animations=False,export_skins=True,export_yup=True,export_tangents=True,export_image_format='NONE'); print('givre_l tris',sum(len(p.vertices)-2 for p in o.data.polygons))
