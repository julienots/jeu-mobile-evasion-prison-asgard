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
# lance (axe Z, prise à 0) : hampe, viroles, fer en feuille avec anneau brisé
def lame(z0,L,W,T,n=12,curve=0):
    V=[];F=[]
    for i in range(n+1):
        t=i/n; w=W*math.sin(math.pi*min(1,.18+.82*t))**.8*(1-.0*t) if t<1 else .002; x=curve*t*t
        V+=[(x-w,0,z0+L*t),(x,-T*(1-t*.7),z0+L*t),(x+w,0,z0+L*t),(x,T*(1-t*.7),z0+L*t)]
    for i in range(n):
        for k in range(4): F.append((i*4+k,i*4+(k+1)%4,i*4+4+(k+1)%4,i*4+4+k))
    F+=[(3,2,1,0)]; return np.array(V),F
zz=np.linspace(-1.05,1.05,16)
fin([(tube([(0,0,z) for z in zz],[.019]*16,10),'M_fer'),(tube([(0,0,z) for z in (-1.13,-1.08,-1.0)],[.004,.026,.022],10),'M_or'),(lame(1.10,.46,.062,.016),'M_or'),(tube([(0,0,z) for z in (.98,1.02,1.10,1.14)],[.024,.034,.03,.016],12),'M_or'),
 (tube([(math.sin(a)*.105,0,1.17+math.cos(a)*.105-.02) for a in np.linspace(1.0,2*math.pi-1.0,24)],[.004]+[.0095]*22+[.004],8),'M_or'),(c(.024,.35,12,.007),'M_or'),(c(.024,-.35,12,.007),'M_or')],'lance',0)
# glaive
fin([(lame(.12,.92,.05,.013,14,.05),'M_or'),(tube([(0,0,-.13),(0,0,-.05),(0,0,.05),(0,0,.12)],[.018,.022,.020,.018],10),'M_fer'),(tube([(-.13,0,.16),(-.07,0,.118),(0,0,.108),(.07,0,.118),(.13,0,.16)],[.008,.016,.021,.016,.008],8),'M_or'),(tube([(0,0,-.19),(0,0,-.165),(0,0,-.13)],[.012,.031,.016],10),'M_or')],'glaive',0)
# bouclier rond bombé (face -Y), umbo et anneau brisé
V,F=lathe([(.50,0.0),(.49,.035),(.40,.075),(.25,.105),(.12,.115),(.001,.118)],40); V=np.array([(x,-z,y) for x,y,z in V]); L=[((V,F),'M_or')]
V2,F2=lathe([(.115,.10),(.10,.15),(.06,.185),(.001,.195)],20); V2=np.array([(x,-z,y) for x,y,z in V2]); L.append(((V2,F2),'M_fer'))
L.append((tube([(math.cos(a)*.50,0,math.sin(a)*.50) for a in np.linspace(0,2*math.pi,49)],[.020]*49,8,cap=False),'M_fer'))
L.append((tube([(math.cos(a)*.31,-.099,math.sin(a)*.31) for a in np.linspace(.5,2*math.pi-.4,40)],[.012]*40,6),'M_fer'))
for a in np.linspace(0,2*math.pi,13)[:-1]: L.append((tube([(math.cos(a)*.43,-.05,math.sin(a)*.43),(math.cos(a)*.43,-.08,math.sin(a)*.43)],[.017,.009],8),'M_or'))
fin(L,'bouclier',0)
# marteau du Sonneur : battant de cloche
L=[(tube([(0,0,z) for z in np.linspace(-.75,.95,12)],[.028]*12,10),'M_fer'),(tube([(0,0,-.82),(0,0,-.78),(0,0,-.72)],[.01,.05,.03],12),'M_or')]
V,F=lathe([(.03,.80),(.10,.84),(.17,.93),(.215,1.05),(.21,1.16),(.165,1.26),(.10,1.33),(.06,1.37),(.055,1.42),(.001,1.44)],28); L.append(((V,F),'M_or')); L+= [(c(.217,1.05,28,.014),'M_fer'),(c(.172,1.255,28,.012),'M_fer'),(c(.172,.925,28,.012),'M_fer')]
for a in np.linspace(0,2*math.pi,7)[:-1]: L.append((tube([(math.cos(a)*.19,math.sin(a)*.19,1.10),(math.cos(a)*.30,math.sin(a)*.30,1.11)],[.045,.006],6),'M_fer'))
fin(L,'marteau',0)
