"""monde.glb (sphère bosselée, 2 niveaux) et monde_eclats.glb (40 morceaux de croûte + coeur). Position d'origine rangée dans UV/UV2 (repère Godot)."""
import bpy,bmesh,math,numpy as np,random,sys
from mathutils import Vector,noise
OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/env/'
def reset(): bpy.ops.wm.read_factory_settings(use_empty=True)
def dep(d):
    v=Vector(d);return 1+.030*(noise.fractal(v*2.2,1,2.,4))+.018*abs(noise.fractal(v*5+Vector((9,3,1)),1,2.,3))-.010*max(0,noise.noise(v*3.1+Vector((4,4,4))))
def ico(s):
    bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=s,radius=1)
    for v in bm.verts: v.co=v.co.normalized()*dep(v.co.normalized())
    return bm
def mats(me):
    for n in('M_croute','M_coeur'):
        m=bpy.data.materials.get(n) or bpy.data.materials.new(n);me.materials.append(m)
def uvs(me,off=Vector()):
    a=me.uv_layers.new(name='A');b=me.uv_layers.new(name='B')
    for l in me.loops:
        p=me.vertices[l.vertex_index].co+off;g=(p.x,p.z,-p.y);a.data[l.index].uv=(g[0],1-g[1]);b.data[l.index].uv=(g[2],0)
def obj(n,bm,off=Vector()):
    me=bpy.data.meshes.new(n);bm.to_mesh(me);bm.free();mats(me);uvs(me,off);o=bpy.data.objects.new(n,me);bpy.context.scene.collection.objects.link(o);return o
def exp(n):
    bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=OUT+n+'.glb',use_selection=True,export_yup=True,export_animations=False,export_image_format='NONE',export_normals=True)
    print(n,sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects),len(bpy.data.objects))
reset();bm=ico(6)
for f in bm.faces:f.smooth=True
obj('Monde',bm);exp('monde')
reset();random.seed(4);N=40
S=[]
while len(S)<N:
    p=Vector((random.gauss(0,1),random.gauss(0,1),random.gauss(0,1))).normalized()*random.uniform(.35,1)**(1/3)*.95
    if all((p-q).length>.30 for q in S):S.append(p)
base=ico(5)
for i,c in enumerate(S):
    bm=base.copy();nb=sorted((q for q in S if q is not c),key=lambda q:(q-c).length)[:22]
    for q in nb:
        n=(q-c).normalized();m=(q+c)/2;g=bm.verts[:]+bm.edges[:]+bm.faces[:]
        if not bm.verts:break
        r=bmesh.ops.bisect_plane(bm,geom=g,plane_co=m,plane_no=n,clear_outer=True);ed=[e for e in r['geom_cut'] if isinstance(e,bmesh.types.BMEdge)]
        if ed:
            fr=bmesh.ops.holes_fill(bm,edges=ed,sides=0)['faces']
            for f in fr:f.material_index=1
    if len(bm.faces)<6:bm.free();continue
    inn=[f for f in bm.faces if f.material_index==1];bmesh.ops.triangulate(bm,faces=inn);inn=[f for f in bm.faces if f.material_index==1]
    for k in range(3):
        ed=[e for e in {e for f in bm.faces if f.material_index==1 for e in f.edges} if e.calc_length()>.20 and all(f.material_index==1 for f in e.link_faces)]
        if not ed:break
        bmesh.ops.subdivide_edges(bm,edges=ed,cuts=1,use_grid_fill=False);bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
    bm.normal_update();bd={v for f in bm.faces if f.material_index==0 for v in f.verts}
    for v in bm.verts:
        if v not in bd:
            d=noise.fractal(v.co*7+Vector((i*3.1,0,0)),1,2.,3);v.co+=(c-v.co)*(.10+.16*abs(d))+Vector((noise.noise(v.co*9),noise.noise(v.co*9+Vector((5,5,5))),noise.noise(v.co*9+Vector((9,1,5)))))*.035
    bm.normal_update()
    # arêtes franches entre croûte et cassure : sommets dédoublés
    e2=[e for e in bm.edges if len({f.material_index for f in e.link_faces})>1];bmesh.ops.split_edges(bm,edges=e2)
    for f in bm.faces:f.smooth=f.material_index==0 or True
    ce=sum((v.co for v in bm.verts),Vector())/len(bm.verts)
    for v in bm.verts:v.co-=ce
    o=obj('E%02d'%i,bm,ce);o.location=ce
exp('monde_eclats')
