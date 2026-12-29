from lib import *
reset(); o=imp(SRC+'base/Superhero_Male_FullBody.gltf')
for x in o: print(x.name,x.type,len(x.data.polygons) if x.type=='MESH' else '',tuple(round(v,3) for v in x.dimensions),x.parent and x.parent.name)
a=[x for x in o if x.type=='ARMATURE'][0]
for b in a.data.bones:
    if not any(k in b.name for k in ['index','middle','ring','pinky','thumb']): print(b.name,[round(v,3) for v in a.matrix_world@b.head_local],[round(v,3) for v in a.matrix_world@b.tail_local])
render(PV+'base.png',[((0,-4.6,1.1),(0,0,.95),60),((3.6,3,1.4),(0,0,.95),60)])
reset(); o=imp(SRC+'UAL1_Standard.glb'); a=[x for x in o if x.type=='ARMATURE'][0]
for n in ['pelvis','upperarm_l','hand_l','Head','calf_l']: b=a.data.bones[n]; print('UAL',n,[round(v,3) for v in a.matrix_world@b.head_local])
