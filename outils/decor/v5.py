import sys
from render import *
k=sys.argv[1];reset();load('ile');L=json.load(open(OUT+'ile_layout.json'));src={}
bl=lambda p:Vector((p[0],-p[2],p[1]))
cams={'a':[('u1',(0,-182,26.5),(0,152,28),70),('u2',(330,-330,150),(0,0,-15),50)],'b':[('u3',(3,-64,8),(-3,-20,9),75),('u4',(-100,-12,17),(-122,14,21),75)],'c':[('u5',(-40,-46,9),(-122,14,18),70),('u6',(-80,82,23.5),(-98,100,22),75)],'d':[('u7',(0,90,23.5),(0,150,36),70),('u8',(0,126,31.5),(0,190,42),80)],'e':[('u9',(0,0,420),(0,1,0),62)],'f':[('u10',(-26,-150,24),(10,-60,8),70),('u11',(70,40,30),(-60,-40,5),70)],'i':[('x1',(122,-34,20),(122,30,20),70),('x2',(0,150,34),(24,190,36),75)],'j':[('x3',(-6,136,32),(28,128,30),75),('x4',(-150,-60,24),(-160,-40,30),70)],'k':[('x5',(260,-260,-20),(0,0,-30),60),('x6',(30,30,18),(62,22,20),75)],'h':[('v1',(3,-64,8),(-3,-20,9),75),('v2',(-40,-46,9),(-122,14,18),70),('v3',(-60,-80,30),(-160,-40,24),70)],'g':[('u12',(-150,-330,-60),(0,0,-20),60)]}[k]
def inst(m,name,M):
    for o in src[name]:c=o.copy();bpy.context.scene.collection.objects.link(c);c.matrix_world=M@o['bm'] if False else M@base[o.name]
base={}
for p in L['props']:
    a=p['a'];f='tombe' if a.startswith('tombe') else a
    if a not in src:
        n=load(f)
        if f=='tombe':
            for o in n:
                if o.name.split('.')[0].lower()!=a:bpy.data.objects.remove(o)
            n=[o for o in bpy.data.objects if o.name.split('.')[0].lower()==a]
        n=[o for o in n if o.type=='MESH'];src[a]=n
        for o in n:base[o.name]=o.matrix_world.copy();o.location.z-=1000
    inst(0,a,Matrix.Translation(bl(p['p']))@Matrix.Rotation(math.radians(p['r']),4,'Z')@Matrix.Rotation(math.radians(p.get('rx',0)),4,'X')@Matrix.Scale(p['s'],4))
h=[o for o in load('herbe')][0];h.location.z-=1000
r=random.Random(1)
for x,y,z,s in L['herbe']:c=h.copy();bpy.context.scene.collection.objects.link(c);c.matrix_world=Matrix.Translation(bl((x,y,z)))@Matrix.Rotation(r.uniform(0,6),4,'Z')@Matrix.Scale(s,4)
for n,c,t,f in cams:shot(n,c,t,f,[],sun=((-.75,-.35,.42),5),amb=.7,bg=(.45,.42,.36),res=(720,405) if k!='e' else (600,600),spp=16)
