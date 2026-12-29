"""Boite a outils decor. Repere Blender : Z haut, +Y = avant du jeu (-Z Godot)."""
import bpy,math,random,json,os
import numpy as np
from mathutils import Vector,Matrix,noise
from mathutils.bvhtree import BVHTree
OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/env/';TEX='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/';PREV='/tmp/claude-0/s/964121020925/scratchpad/decor/'
TAU=math.tau
def gd(v):return [round(v[0],3),round(v[2],3),round(-v[1],3)]      # blender -> godot
def reset():bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n):
    m=bpy.data.materials.get(n)
    if not m:m=bpy.data.materials.new(n);m.use_nodes=True
    return m
def frame(o,x,y,z):
    """placement local(u,v,w)->monde : o + u*x + v*y + w*z"""
    o,x,y,z=map(np.asarray,(o,x,y,z));return lambda p:o+p[0]*x+p[1]*y+p[2]*z
class B:
    """Accumulateur : sommets monde + sommets locaux (UV projetees dans l'espace local, en metres)."""
    def __init__(s,seed=1):s.V=[];s.L=[];s.F=[];s.M=[];s.T=[];s.mats=[];s.r=random.Random(seed);s.uo=(0,0)
    def mi(s,m):
        if m not in s.mats:s.mats.append(m)
        return s.mats.index(m)
    def add(s,vs,fs,m,xf=None,tint=1.,uvoff=True):
        n=len(s.V);k=s.mi(m);o=(s.r.uniform(0,7),s.r.uniform(0,7),s.r.uniform(0,7)) if uvoff else (0,0,0)
        for v in vs:s.V.append(tuple(xf(v)) if xf else tuple(v));s.L.append((v[0]+o[0],v[1]+o[1],v[2]+o[2]))
        for f in fs:s.F.append(tuple(n+i for i in f));s.M.append(k);s.T.append(tint)
    # bloc taille : u largeur, v hauteur, w epaisseur (w=0 face avant, vers -w). facade=True : sans cotes/dos
    def block(s,cu,cv,w,h,d,m,xf=None,bev=.06,jit=.03,chip=.12,facade=False,rough=.03,tint=1.,front=0.,noback=False):
        r=s.r;V=[];P={}
        for sx in(0,1):
            for sy in(0,1):
                for sz in(0,1):
                    if facade and not sz:continue
                    c=[cu+(sx-.5)*w,cv+(sy-.5)*h,front-(1-sz)*d];c=[c[0]+r.uniform(-jit,jit),c[1]+r.uniform(-jit,jit),c[2]+(r.uniform(-jit,jit) if sz else 0)]
                    b=bev*r.uniform(.6,1.4)
                    if sz and r.random()<chip:b=min(w,h,d)*r.uniform(.15,.3)
                    b=min(b,w*.42,h*.42,d*.42);dx,dy,dz=[(-1 if q else 1)*b for q in(sx,sy,sz)]
                    if facade and sz:dz=-(c[2]+d)
                    P[sx,sy,sz]=len(V);V+=[(c[0],c[1]+dy,c[2]+dz),(c[0]+dx,c[1],c[2]+dz),(c[0]+dx,c[1]+dy,c[2])]
        p=lambda x,y,z,a:P[x,y,z]+a;F=[]
        q=[p(0,0,1,2),p(1,0,1,2),p(1,1,1,2),p(0,1,1,2)]
        if rough>0:
            cx=[sum(V[i][k] for i in q)/4+(r.uniform(-.18,.18)*(w,h,0)[k] if k<2 else r.uniform(-rough,rough*1.2)) for k in range(3)];V.append(tuple(cx));e=len(V)-1
            F+=[(q[i],q[(i+1)%4],e) for i in range(4)]
        else:F.append(tuple(q))
        F+=[(p(0,0,1,1),p(1,0,1,1),p(1,0,1,2),p(0,0,1,2)),(p(0,1,1,2),p(1,1,1,2),p(1,1,1,1),p(0,1,1,1)),(p(0,0,1,0),p(0,0,1,2),p(0,1,1,2),p(0,1,1,0)),(p(1,0,1,2),p(1,0,1,0),p(1,1,1,0),p(1,1,1,2))]
        F+=[(p(0,0,1,0),p(0,0,1,1),p(0,0,1,2)),(p(1,0,1,1),p(1,0,1,0),p(1,0,1,2)),(p(0,1,1,1),p(0,1,1,0),p(0,1,1,2)),(p(1,1,1,0),p(1,1,1,1),p(1,1,1,2))]
        if not facade:
            K=len(F);F+=[(p(0,0,0,0),p(0,0,1,0),p(0,1,1,0),p(0,1,0,0)),(p(1,0,1,0),p(1,0,0,0),p(1,1,0,0),p(1,1,1,0)),(p(0,0,0,1),p(1,0,0,1),p(1,0,1,1),p(0,0,1,1)),(p(0,1,1,1),p(1,1,1,1),p(1,1,0,1),p(0,1,0,1)),(p(0,0,0,2),p(0,1,0,2),p(1,1,0,2),p(1,0,0,2))]
            F+=[(p(0,0,0,2),p(1,0,0,2),p(1,0,0,1),p(0,0,0,1)),(p(0,1,0,1),p(1,1,0,1),p(1,1,0,2),p(0,1,0,2)),(p(0,0,0,2),p(0,0,0,0),p(0,1,0,0),p(0,1,0,2)),(p(1,0,0,0),p(1,0,0,2),p(1,1,0,2),p(1,1,0,0))]
            F+=[(p(0,0,0,1),p(0,0,0,0),p(0,0,0,2)),(p(1,0,0,0),p(1,0,0,1),p(1,0,0,2)),(p(0,1,0,0),p(0,1,0,1),p(0,1,0,2)),(p(1,1,0,1),p(1,1,0,0),p(1,1,0,2))]
            F+=[(p(0,0,0,0),p(0,0,0,1),p(0,0,1,1),p(0,0,1,0)),(p(1,0,0,1),p(1,0,0,0),p(1,0,1,0),p(1,0,1,1)),(p(0,1,0,1),p(0,1,0,0),p(0,1,1,0),p(0,1,1,1)),(p(1,1,0,0),p(1,1,0,1),p(1,1,1,1),p(1,1,1,0))]
            if noback:F=F[:K]+F[K:K+4]+F[-4:]
        s.add(V,F,m,xf,tint)
    def grid(s,fn,nu,nv,m,lu,lv,closed_u=False,flip=False,tint=1.,closed_v=False,skip=None,face=None):
        """nappe parametree fn(i/nu,j/nv)->monde ; UV = (u*lu, v*lv)"""
        n=len(s.V);k=s.mi(m);ou,ov=s.r.uniform(0,7),s.r.uniform(0,7)
        for j in range(nv+1):
            for i in range(nu+1):s.V.append(tuple(fn(i/nu,j/nv)));s.L.append((i/nu*lu+ou,j/nv*lv+ov,None))
        if face is not None:
            j,i=nv//2,nu//2;a=n+j*(nu+1)+i;A,X,Y=[Vector(s.V[q]) for q in(a,a+1,a+nu+1)];flip=(X-A).cross(Y-A).dot(Vector(face(A)))<0
        for j in range(nv):
            for i in range(nu):
                if skip and skip(i,j):continue
                a=n+j*(nu+1)+i;f=(a,a+1,a+nu+2,a+nu+1);s.F.append(f[::-1] if flip else f);s.M.append(k);s.T.append(tint)
    def lathe(s,prof,n,m,xf=None,a0=0,a1=TAU,wob=0,flip=False,tint=1.):
        """profil [(r,z)] tourne autour de Z (de bas en haut, faces vers l'exterieur)"""
        ln=[0]
        for i in range(1,len(prof)):ln.append(ln[-1]+math.dist(prof[i],prof[i-1]))
        R=max(p[0] for p in prof);nv=len(prof)-1;w=[s.r.uniform(-wob,wob) for _ in range((n+1)*(nv+1))]
        if a1-a0>TAU-1e-4:
            for j in range(nv+1):w[j*(n+1)+n]=w[j*(n+1)]
        base=len(s.V);k=s.mi(m);ou,ov=s.r.uniform(0,7),s.r.uniform(0,7)
        for j in range(nv+1):
            for i in range(n+1):
                a=a0+(a1-a0)*i/n;r=prof[j][0]+w[j*(n+1)+i]*(prof[j][0]>1e-4);p=(r*math.cos(a),r*math.sin(a),prof[j][1]);s.V.append(tuple(xf(p)) if xf else p);s.L.append((R*(a1-a0)*i/n+ou,ln[j]+ov,None))
        for j in range(nv):
            for i in range(n):
                a=base+j*(n+1)+i;f=(a,a+1,a+n+2,a+n+1);s.F.append(f[::-1] if flip else f);s.M.append(k);s.T.append(tint)
    def tube(s,pts,rad,m,n=8,closed=False,ell=1.,up=(0,0,1),cap=True,tint=1.):
        """balayage circulaire ; rad scalaire ou liste ; ell aplatit selon la normale 'up'"""
        P=[Vector(p) for p in pts];N=len(P);rs=rad if hasattr(rad,'__len__') else [rad]*N;ln=0;base=len(s.V);k=s.mi(m);ou=s.r.uniform(0,7);Rm=max(rs);rows=N+1 if closed else N
        for j in range(rows):
            jj=j%N;t=(P[(jj+1)%N]-P[jj-1]) if closed else (P[min(jj+1,N-1)]-P[max(jj-1,0)]);t.normalize();a=t.cross(Vector(up))
            if a.length<1e-4:a=t.cross(Vector((1,.1,0)))
            a.normalize();b=a.cross(t)
            if j:ln+=(P[jj]-P[jj-1]).length
            for i in range(n+1):
                q=TAU*i/n;s.V.append(tuple(P[jj]+a*math.cos(q)*rs[jj]+b*math.sin(q)*rs[jj]*ell));s.L.append((TAU*Rm*i/n+ou,ln,None))
        for j in range(rows-1):
            for i in range(n):a=base+j*(n+1)+i;s.F.append((a,a+1,a+n+2,a+n+1));s.M.append(k);s.T.append(tint)
        if cap and not closed:
            for e,rv in((0,True),(N-1,False)):
                o=base+e*(n+1);c=len(s.V);s.V.append(tuple(P[e]));s.L.append((ou,ln*(e>0),None))
                for i in range(n):f=(o+i,o+i+1,c);s.F.append(f[::-1] if rv else f);s.M.append(k);s.T.append(tint)
    def strip(s,pts,w,h,m,xf,tint=1.):
        """filet grave en relief : polyligne 2D (u,v), section trapeze, hauteur h"""
        N=len(pts);V=[];F=[]
        for i,p in enumerate(pts):
            a=pts[max(i-1,0)];b=pts[min(i+1,N-1)];tx,ty=b[0]-a[0],b[1]-a[1];l=math.hypot(tx,ty) or 1;nx,ny=-ty/l,tx/l
            ex,ey=(-tx/l*w*.3,-ty/l*w*.3) if i==0 else ((tx/l*w*.3,ty/l*w*.3) if i==N-1 else (0,0))
            for o,z in((-.5,0),(0,h),(.5,0)):V.append((p[0]+nx*o*w+ex*(z==0),p[1]+ny*o*w+ey*(z==0),z))
        for i in range(N-1):
            for q in range(2):a=i*3+q;F.append((a+1,a,a+3,a+4))
        F+=[(0,1,2),((N-1)*3+2,(N-1)*3+1,(N-1)*3)];s.add(V,F,m,xf,tint)
    def rock(s,c,sz,m,sub=2,seed=0,xf=None,flat=.55,tint=1.):
        bpy_ico=ico(sub);r=random.Random(seed);pl=[(Vector((r.gauss(0,1),r.gauss(0,1),r.gauss(0,1))).normalized(),r.uniform(flat,1)) for _ in range(9)];o=Vector((r.uniform(0,50),r.uniform(0,50),r.uniform(0,50)));V=[]
        for v in bpy_ico[0]:
            v=Vector(v);k=1.
            for n_,d in pl:
                q=v.dot(n_)
                if q>d:k=min(k,d/q)
            k*=1+.16*noise.fractal(v*1.8+o,1.,2.,3);V.append((c[0]+v.x*k*sz[0],c[1]+v.y*k*sz[1],c[2]+v.z*k*sz[2]))
        s.add(V,bpy_ico[1],m,xf,tint)
    def obj(s,name,bev_angle=52,smooth=True):
        me=bpy.data.meshes.new(name);me.from_pydata(s.V,[],s.F)
        for m in s.mats:me.materials.append(mat(m))
        me.polygons.foreach_set('material_index',s.M);uv=me.uv_layers.new(name='UVMap').data;L=s.L
        for p in me.polygons:
            vi=list(p.vertices)
            if L[vi[0]][2] is None:
                for li,i in zip(p.loop_indices,vi):uv[li].uv=L[i][:2]
            else:
                a,b,c=[Vector(L[i]) for i in(vi[0],vi[1],vi[-1])];n=(b-a).cross(c-a);ax=max(range(3),key=lambda k:abs(n[k]));iu,iv=((1,2),(0,2),(0,1))[ax] if ax!=0 else (2,1)
                if ax==1:iu,iv=0,2
                for li,i in zip(p.loop_indices,vi):uv[li].uv=(L[i][iu],L[i][iv])
        at=me.attributes.new('tint','FLOAT','FACE');at.data.foreach_set('value',s.T)
        o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
        if smooth:finish(o,bev_angle)
        return o
_ico={}
def ico(sub):
    if sub not in _ico:
        import bmesh;bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1);bm.verts.index_update();_ico[sub]=([tuple(v.co) for v in bm.verts],[tuple(v.index for v in f.verts) for f in bm.faces]);bm.free()
    return _ico[sub]
def finish(o,ang=52):
    me=o.data;me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));me.set_sharp_from_angle(angle=math.radians(ang))
    bpy.context.view_layer.objects.active=o
    for x in bpy.context.selected_objects:x.select_set(False)
    o.select_set(True);md=o.modifiers.new('wn','WEIGHTED_NORMAL');md.keep_sharp=True;md.weight=80;bpy.ops.object.modifier_apply(modifier='wn')
_dirs=None
def bake_ao(objs,dist=2.5,rays=40,strength=.85,occl=None,ground=None,dirt=.18,lo=.18,extra=None,floor_dirt=0.):
    """AO + salissure en couleur de sommet (coin de face)."""
    V=[];F=[]
    for o in (occl or objs):
        n=len(V);mw=o.matrix_world;V+=[mw@v.co for v in o.data.vertices];F+=[tuple(n+i for i in p.vertices) for p in o.data.polygons]
    if ground is not None:n=len(V);V+=[Vector((x,y,ground)) for x,y in((-999,-999),(999,-999),(999,999),(-999,999))];F.append((n,n+1,n+2,n+3))
    t=BVHTree.FromPolygons(V,F);r=np.random.default_rng(1);d=r.normal(size=(rays,3));d/=np.linalg.norm(d,axis=1)[:,None];d=[Vector(x) for x in d]
    for o in objs:
        me=o.data;mw=o.matrix_world;rot=mw.to_3x3();cn=me.corner_normals;c=me.color_attributes.get('Col') or me.color_attributes.new('Col','BYTE_COLOR','CORNER');cache={};T=[x.value for x in me.attributes['tint'].data] if 'tint' in me.attributes else None;out=np.ones((len(me.loops),4),np.float32)
        for p in me.polygons:
            tt=T[p.index] if T else 1.
            for li,vi in zip(p.loop_indices,p.vertices):
                n=rot@Vector(cn[li].vector);n.normalize();key=(vi,round(n.x*3),round(n.y*3),round(n.z*3));a=cache.get(key)
                if a is None:
                    pt=mw@me.vertices[vi].co;ce=mw@p.center;q=pt+(ce-pt)*.04+n*.015;s=0;w=0
                    for x in d:
                        k=x.dot(n)
                        if k<0:x=-x;k=-k
                        w+=k;h=t.ray_cast(q,x,dist)
                        if h[0] is not None:s+=k*(1-(h[3]/dist)**.7*.6)
                    a=1-strength*s/w;a*=1-dirt*(.5+.5*noise.noise(pt*.45))-dirt*.5*(.5+.5*noise.noise(pt*2.1))
                    if floor_dirt:a*=1-floor_dirt*math.exp(-max(pt.z,0)/1.2)
                    if extra:a*=extra(pt)
                    a=max(lo,min(1,a));cache[key]=a
                g=a*tt;out[li,:3]=(min(1,g),min(1,g*.985),min(1,g*.96))
        c.data.foreach_set('color',out.ravel());me.color_attributes.active_color=c
def tris(o):return sum(len(p.vertices)-2 for p in o.data.polygons)
def export(name,objs):
    for o in bpy.data.objects:o.select_set(o in objs)
    for o in objs:
        a=o.data.attributes.get('tint')
        if a:o.data.attributes.remove(a)
    bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',use_selection=True,export_format='GLB',export_yup=True,export_apply=False,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_active_vertex_color_when_no_material=True,export_image_format='NONE',export_animations=False,export_extras=False)
    print(f'{name}: {sum(tris(o) for o in objs)} tris, {len(objs)} objets, {os.path.getsize(OUT+name+".glb")//1024} Ko',flush=True)
def bronze(sz,seed):
    """glyphe original : anneaux brises + traits. Renvoie des polylignes dans [-.5,.5]^2 * sz"""
    r=random.Random(seed);o=[];g=lambda x:round(x*4)/4
    a=r.choice([0,90,180,270])+r.choice([25,45,65]);sp=r.choice([200,250,290]);R=.34 if r.random()<.6 else .24;n=8
    o.append([(R*math.cos(math.radians(a+sp*i/n)),R*math.sin(math.radians(a+sp*i/n))) for i in range(n+1)])
    k=r.randint(0,4)
    if k==0:o+=[[(0,-.48),(0,.48)]]
    elif k==1:o+=[[(-.3,-.48),(.0,0),(.0,.48)]]
    elif k==2:o+=[[(0,-.48),(0,.1)],[(-.22,.48),(0,.22),(.22,.48)]]
    elif k==3:o+=[[(-.1,-.48),(.12,-.08),(-.12,.08),(.1,.48)]]
    else:o+=[[(-.3,.46),(.3,.46)],[(0,.46),(0,-.1)],[(-.18,-.46),(.18,-.46)]]
    return [[(x*sz,y*sz) for x,y in p] for p in o]
glyph=bronze
