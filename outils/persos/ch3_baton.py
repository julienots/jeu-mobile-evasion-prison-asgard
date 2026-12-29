from armure import *
reset()
def fin(L,name,mats):
    obs=[]
    for (V,F),m in L:
        o=mk('p',V,F); recalc(o); mt=bpy.data.materials.get(m) or bpy.data.materials.new(m); o.data.materials.append(mt); obs.append(o)
    O=join(obs,name); m=O.data
    for e in (O.modifiers.new('b','BEVEL'),): e.width=.004; e.segments=1; e.limit_method='ANGLE'; e.angle_limit=.9
    bpy.context.view_layer.objects.active=O; bpy.ops.object.modifier_apply(modifier='b')
    m.uv_layers.new(name='UVMap'); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.cube_project(cube_size=1.0); bpy.ops.object.mode_set(mode='OBJECT')
    ca=m.color_attributes.new('Col','BYTE_COLOR','POINT'); z=verts(O); nn=norms(O)
    for i in range(len(z)): k=.78+.22*nn[i][2]; ca.data[i].color=(k,k,k,1)
    bpy.ops.object.select_all(action='DESELECT'); O.select_set(True); bpy.ops.export_scene.gltf(filepath='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/chars/'+name+'.glb',use_selection=True,export_animations=False,export_yup=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False)
    render(PV+name+'.png',[((1.5,-3,.6),(0,0,.2),45)],(500,400),8); print(name,len(m.polygons)); bpy.data.objects.remove(O)
c=lambda r,z,n=24,t=.01,x=0,y=0: tube([(x+math.cos(a)*r,y+math.sin(a)*r,z) for a in np.linspace(0,2*math.pi,n+1)],[t]*(n+1),8,cap=False)
# bâton du vieillard : branche noueuse (axe Z, prise à 0, 1,45 m), tête en crosse brisée, ligature d'or
q=np.random.default_rng(4); z=np.linspace(-.79,.62,15); P=[(.014*math.sin(t*4.1)+.008*math.sin(t*9),.012*math.sin(t*5.3+1),t) for t in z]; R=[.0165+.004*math.sin(k*1.9)+.0035*q.uniform(-1,1) for k in range(15)]; R[0]=.011
x0,y0,_=P[-1]; P+=[(x0+.07*(1-math.cos(a)),y0,.62+.085*math.sin(a)+.02*a) for a in np.linspace(.4,3.5,9)]; R+=list(np.linspace(.019,.008,9))
fin([(tube(P,R,8,.10,2),'M_tissu'),(tube([(x0-.01,y0,.56),(x0-.012,y0-.03,.53),(x0-.02,y0-.055,.55)],[.012,.010,.004],6),'M_tissu'),(c(.022,.50,12,.006,P[13][0],P[13][1]),'M_or'),(c(.022,.515,12,.006,P[13][0],P[13][1]),'M_or'),(c(.021,.485,12,.005,P[13][0],P[13][1]),'M_or')],'baton',0)
