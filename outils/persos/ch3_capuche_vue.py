# aperçu rapide des capuches seules, en argile : profil, dos, trois-quarts, face
import sys
from ch3_lib import *
reset(); A=[((.0,0,0),.126,.262,.175,.185,2,.03),((.62,0,0),.136,.262,.165,.170,6,.01),((1.24,0,0),.124,.250,.170,.195,12,.0)]
m=bpy.data.materials.new('a'); m.use_nodes=True; m.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.35,.33,.30,1)
n=bpy.data.materials.new('n'); n.use_nodes=True; n.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.004,.004,.004,1)
for j,rot in enumerate((0,90,180,40)):
    for i,(c,W,t,a,b,sd,po) in enumerate(A):
        O=capuche((0,0,0),W,t,a,b,seed=sd,pointe=po); v=visage((0,0,0)); v.data.materials.clear(); v.data.materials.append(n); [(o.data.materials.clear(),o.data.materials.append(m)) for o in O]
        for o in O+[v]: o.matrix_world=Matrix.Translation(((i-1)*.55,0,(1.5-j)*.62))@Matrix.Rotation(math.radians(rot),4,'Z')
        print(sum(len(p.vertices)-2 for p in O[0].data.polygons))
render(sys.argv[-1],[((0,-9,.35),(0,0,.05),130)],(1000,1400),12)
