import bpy,sys
src,dst=sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src); o=[x for x in bpy.data.objects if x.type=='MESH'][0]; bpy.context.view_layer.objects.active=o; o.select_set(True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=.0002); bpy.ops.object.mode_set(mode='OBJECT')
n=len(o.data.polygons); m=o.modifiers.new('d','DECIMATE'); m.ratio=2600/n; bpy.ops.object.modifier_apply(modifier='d'); bpy.ops.object.shade_smooth(); o.name='Rocher'
bpy.ops.export_scene.gltf(filepath=dst,export_format='GLB',use_selection=True,export_yup=True,export_tangents=True); print('rocher',n,len(o.data.polygons))
