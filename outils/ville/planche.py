"""Planche contact de tous les modules : une vignette par module (+ version lointaine si --loin, collision si --col)."""
import sys,os,json,math,bpy
sys.path.insert(0,'/home/user/jeu-mobile-evasion-prison-asgard/outils/ville');import vue
from vue import *
from PIL import Image,ImageDraw,ImageFont
suf='_l' if '--loin' in sys.argv else '_col' if '--col' in sys.argv else '';W,H,COL=(400,340,7) if not suf else (230,200,11);J=json.load(open(OUT+'ville_modules.json'));L=[a for a in sys.argv[1:] if a[0]!='-'] or [k for k in J if not k.startswith("v_pin")];V=[]
for nom in L:
    if os.path.exists(T+'vig/'+nom+suf+'.jpg') and '--garde' in sys.argv:V.append((nom,T+'vig/'+nom+suf+'.jpg',J[nom]));continue
    bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;bpy.ops.import_scene.gltf(filepath=OUT+nom+suf+'.glb');ob=[o for o in bpy.data.objects if o.type=='MESH'];P=[o.matrix_world@v.co for o in ob for v in o.data.vertices];pend=nom in('v_glacon','v_lanterne','v_cordage')
    lo=[min(p[i] for p in P) for i in range(3)];hi=[max(p[i] for p in P) for i in range(3)];lo[2]=lo[2] if pend else max(lo[2],0)
    for m in bpy.data.materials:
        if suf!='_col':vue.matiere(m)
        else:m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.6,.45,.3,1)
    bpy.ops.mesh.primitive_plane_add(size=3000,location=(0,0,lo[2]-.4 if pend else 0));g=bpy.data.materials.new('sol');g.use_nodes=True;g.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.30,.33,.36,1);bpy.context.object.data.materials.append(g)
    S.render.engine='CYCLES';S.cycles.samples=12;S.cycles.use_denoising=True;S.cycles.max_bounces=3;S.render.threads_mode='FIXED';S.render.threads=3;S.render.resolution_x,S.render.resolution_y=W,H;S.render.image_settings.file_format='JPEG';S.view_settings.view_transform='AgX'
    c=bpy.data.cameras.new('c');c.angle=math.radians(34);c.clip_end=5000;co=bpy.data.objects.new('c',c);S.collection.objects.link(co);S.camera=co;b=Vector([(lo[i]+hi[i])/2 for i in range(3)]);d=Vector((.62,.95,.36 if nom!='v_quai' else .7)).normalized();rt=d.cross(Vector((0,0,1))).normalized();up=rt.cross(d);k=0
    Q=[p for p in P if p.z>=lo[2]-.01]
    ta=math.tan(c.angle/2)
    for p in Q:q=p-b;k=max(k,abs(q.dot(rt))/ta+q.dot(d),abs(q.dot(up))/(ta*H/W)+q.dot(d))
    co.location=b+d*k*1.08;co.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
    l=bpy.data.lights.new('s','SUN');l.energy=3.6;l.color=(1,.86,.68);l.angle=.02;lo_=bpy.data.objects.new('s',l);lo_.rotation_euler=(-Vector((-.35,.8,.62))).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(lo_);S.world=bpy.data.worlds.new('w');S.world.use_nodes=True;bg=S.world.node_tree.nodes['Background'];bg.inputs[0].default_value=(.42,.52,.62,1);bg.inputs[1].default_value=.55
    f=T+'vig/'+nom+suf+'.jpg';S.render.filepath=f;bpy.ops.render.render(write_still=True);V.append((nom,f,J[nom]))
R=-(-len(V)//COL);im=Image.new('RGB',(COL*W,R*H),(20,24,30));D=ImageDraw.Draw(im);ft=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17 if not suf else 12)
for i,(n,f,j) in enumerate(V):x,y=i%COL*W,i//COL*H;im.paste(Image.open(f),(x,y));D.text((x+8,y+6),f"{n[2:]}  {j['tris'+suf] if suf else j['tris']} tri",(255,255,255),font=ft)
im.save(T+f'planche{suf}.jpg',quality=88)
