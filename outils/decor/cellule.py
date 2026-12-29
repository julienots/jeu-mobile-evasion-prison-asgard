import sys
from lib import *
R=14.;ZV=13.;H=20.;RO=1.7
CH=[0,1.45,2.9,4.3,5.75,7.15,8.55];HW=[3.65,3.95,3.45,3.8,3.35,2.45]  # assises et demi-largeur de l'ouverture
E=1.6
def prof(s):  # longueur d'arc -> r,z,normale (vers l'interieur)
    if s<=ZV:return R,s,-1,0
    t=min((s-ZV)/LD,1)*(len(T)-1);i=min(int(t),len(T)-2);f=t-i;a=T[i]*(1-f)+T[i+1]*f;r=RO+(R-RO)*math.cos(a);z=ZV+(H-ZV)*math.sin(a);nr,nz=-math.cos(a)/(R-RO),-math.sin(a)/(H-ZV);l=math.hypot(nr,nz);return r,z,nr/l,nz/l
_a=np.linspace(0,math.pi/2,400);_p=np.c_[(R-RO)*np.cos(_a),(H-ZV)*np.sin(_a)];_l=np.r_[0,np.cumsum(np.hypot(*np.diff(_p,axis=0).T))];LD=_l[-1];T=np.interp(np.linspace(0,LD,200),_l,_a)
def wall(Rc):  # local (u,s,w) -> monde
    def f(p):
        r,z,nr,nz=prof(p[1]);a=p[0]/Rc;q=r+nr*p[2];return(q*math.sin(a),q*math.cos(a),z+nz*p[2])
    return f
flatw=lambda p:((R-p[2])*math.sin(p[0]/R),(R-p[2])*math.cos(p[0]/R),p[1])
def ancrage(b,xf,big=1.):
    k=big;p=lambda v:xf((v[0]*k,v[1]*k,v[2]*k))
    b.lathe([(0,.5),(.62,.5),(.72,.42),(.74,.3),(1.2,.27),(1.3,.18),(1.34,.05),(1.5,.02),(1.52,-.25)][::-1],24,'M_fer',p,wob=.006)
    b.tube([p((1.32*math.cos(math.radians(a)),1.32*math.sin(math.radians(a)),.17)) for a in range(118,436,15)],.075*k,'M_or',6)
    for i in range(8):
        a=TAU*(i+.5)/8;x,y=1.0*math.cos(a),1.0*math.sin(a);b.lathe([(.13,.26),(.12,.36),(.05,.42),(0,.43)],6,'M_or',lambda v,x=x,y=y:p((v[0]+x,v[1]+y,v[2])))
    b.tube([p((x,0,z)) for x,z in((-.42,.4),(-.4,.85),(-.22,1.12),(0,1.2),(.22,1.12),(.4,.85),(.42,.4))],[.2*k,.17*k,.16*k,.17*k,.16*k,.17*k,.2*k],'M_fer',8,up=(.1,.3,1))
    b.tube([p((.0+.0*q,-.62+.8*math.cos(TAU*q/16),1.0+.14*math.sin(TAU*q/16)*0+.0)) if False else p((.8*math.sin(TAU*q/16),-.60+.8*math.cos(TAU*q/16),.98+.12*math.cos(TAU*q/16))) for q in range(16)],.15*k,'M_os',8,closed=True)
def plate_xf(ang,z):  # repere d'un ancrage mural a l'angle ang (depuis +Y, sens horaire vu du dessus)
    s,c=math.sin(ang),math.cos(ang);return frame((R*s-.06*s,R*c-.06*c,z),(c,-s,0),(0,0,1),(-s,-c,0))
def courses(b,which):
    """which='mur' : blocs de l'ouverture ; 'paroi' : le reste"""
    r=random.Random(77);bl=[]
    for k in range(6):
        z0,z1=CH[k],CH[k+1];hw=HW[k];n=3 if k in(0,2,4) else 4
        if k==5:n=2
        cut=[-hw]+sorted((-hw+2*hw*(i+r.uniform(-.13,.13))/n) for i in range(1,n))+[hw]
        for i in range(n):bl.append((cut[i],cut[i+1],z0,z1,'mur'))
        m=30;rest=TAU*R-2*hw;cc=[0]+[rest*(i+r.uniform(-.2,.2))/m for i in range(1,m)]+[rest]
        for i in range(m):bl.append((hw+cc[i],hw+cc[i+1],z0,z1,'bord' if i in(0,m-1) else 'paroi'))
    return [q for q in bl if q[4] in which]
def cellule():
    reset();b=B(5);r=b.r
    for u0,u1,z0,z1,t in courses(b,('paroi','bord')):
        f=r.uniform(-.03,.1);a=dict(bev=.075,jit=.022,tint=r.uniform(.8,1.12),front=f,rough=.045,chip=.13)
        if t=='bord':b.block((u0+u1)/2,(z0+z1)/2,u1-u0-.02,z1-z0-.02,E+f,'M_basalte',flatw,**a)
        else:b.block((u0+u1)/2,(z0+z1)/2,u1-u0-.012,z1-z0-.012,.12,'M_basalte',flatw,facade=True,**a)
    # linteau + assises hautes
    L=[(8.55,9.45,26)];L+=[(10.65,11.85,28),(11.85,13.,26)];n=0;s0=ZV
    for h,c in((1.7,26),(1.75,24),(1.8,22),(1.85,19),(1.85,16),(1.9,13),(1.9,10),(1.95,7)):
        k=LD/14.7;L.append((s0,s0+h*k,c));s0+=h*k
    for z0,z1,c in L:
        Rc=prof((z0+z1)/2)[0];C=TAU*Rc;off=r.uniform(0,3);cc=[C*(i+r.uniform(-.17,.17))/c+off for i in range(c)];cc.append(cc[0]+C)
        for i in range(c):
            f=r.uniform(-.03,.09);u=(cc[i]+cc[i+1])/2;d=((u+C/2)%C)-C/2
            full=z0<9 and abs(d)<4.6
            b.block(u,(z0+z1)/2,cc[i+1]-cc[i]-.012,z1-z0-.012,E+f if full else .12,'M_basalte',wall(Rc),bev=.075,jit=.022,tint=r.uniform(.78,1.1),front=f,rough=.045,facade=not full)
    # fond sombre des joints
    for k in range(6):
        a=HW[k]/R;b.lathe([(R+.1,CH[k]-(.2 if k==0 else 0)),(R+.1,CH[k+1])],40,'M_basalte',lambda p:(p[1],p[0],p[2]),a0=a,a1=TAU-a,tint=.3)
    pr=[(prof(s)[0]+.1*-prof(s)[2],prof(s)[1]-.1*prof(s)[3]) for s in np.linspace(8.55,ZV+LD,12)];b.lathe(pr,32,'M_basalte',flip=True,tint=.3)
    # bandeau d'or
    b.lathe([(13.98,9.42),(13.72,9.47),(13.7,9.6),(13.86,9.66),(13.86,10.44),(13.7,10.5),(13.72,10.63),(13.98,10.68)],72,'M_or',flip=True,tint=.95)
    for i in range(56):
        a=TAU*(i+.5)/56
        if min(abs(((a-TAU*(j+.5)/8+math.pi)%TAU)-math.pi) for j in range(8))<.075:continue
        xf=frame((13.86*math.sin(a),13.86*math.cos(a),10.05),(math.cos(a),-math.sin(a),0),(0,0,1),(-math.sin(a),-math.cos(a),0))
        for p in glyph(.62,i*7+3):b.strip(p[::2]if len(p)>4 else p,.085,.05,'M_os',xf,tint=1.25)
    # contreforts -> nervures
    for j in range(8):
        a=TAU*(j+.5)/8;S=[0,1.0];
        while S[-1]<ZV+LD-2.2:S.append(S[-1]+r.uniform(1.55,1.95))
        S[-1]=ZV+LD-.3
        for i in range(len(S)-1):
            s=(S[i]+S[i+1])/2;t=s/(ZV+LD);w=1.9*(1-t)**.55+.32 if i else 2.5;dep=(1.35 if i==0 else 1.0-.62*t**.8);rr=max(prof(s)[0],1.)
            def xf(p,a=a):
                q=prof(p[1]);k=q[0]+q[2]*p[2];return(k*math.sin(a)+p[0]*math.cos(a),k*math.cos(a)-p[0]*math.sin(a),q[1]+q[3]*p[2])
            if 9.3<s<10.75 and False:continue
            b.block(0,s,w*r.uniform(.96,1.04),S[i+1]-S[i]-.02,dep+.1,'M_basalte',xf,bev=.1,jit=.02,chip=.16,front=dep,tint=r.uniform(.85,1.15),rough=.03,noback=True)
        # agrafe d'or sur chaque nervure
        for sc in(ZV+.2,):
            b.block(0,sc,2.05,.5,1.0,'M_or',xf,bev=.07,jit=.0,chip=0,front=.92,rough=0)
    b.lathe([(2.35,19.55),(2.3,19.3),(1.95,19.22),(1.6,19.35),(1.55,19.75)],32,'M_or');b.lathe([(0,19.7),(1.6,19.7)],24,'M_basalte',flip=True,tint=.5)
    # sol : anneaux graves
    rings=[(0,1.5,1),(1.75,4.1,9),(4.45,7.0,14),(7.25,9.9,20),(10.25,12.1,26),(12.1,14.1,30)]
    for k,(r0,r1,n) in enumerate(rings):
        if n==1:
            b.lathe([(1.5,-.12),(1.44,0),(0,.0)],28,'M_basalte',tint=1.1);continue
        o=r.uniform(0,1)
        for i in range(n):
            a0=(i+o)/n*TAU;Rm=(r0+r1)/2
            xf=lambda p,Rm=Rm:((Rm+p[1])*math.cos(p[0]/Rm),(Rm+p[1])*math.sin(p[0]/Rm),p[2]) 
            ww=TAU*Rm/n;b.block(a0*Rm+ww/2,0,ww-.03,r1-r0-.03,.12,'M_basalte',lambda p,Rm=Rm:((Rm-p[1])*math.cos(p[0]/Rm),(Rm-p[1])*math.sin(p[0]/Rm),p[2]),bev=.045,jit=.012,chip=.1,facade=True,front=r.uniform(-.012,.012),rough=.008,tint=r.uniform(.82,1.12))
    b.lathe([(14.3,-.09),(0,-.09)],36,'M_basalte',tint=.3)
    for rr,a0,a1 in((1.625,.4,6.0),(4.275,1.9,7.7),(7.125,.1,5.7),(10.075,-1.3,4.55)):
        n=max(26,int(rr*(a1-a0)/.62));b.lathe([(rr+.17,-.08),(rr+.12,.015),(rr-.12,.015),(rr-.17,-.08)],n,'M_or',a0=a0,a1=a1)
    for k,(rr,n) in enumerate(((5.72,18),(11.2,32))):
        for i in range(n):
            a=TAU*(i+.25)/n;xf=frame((rr*math.cos(a),rr*math.sin(a),.012),(-math.sin(a),math.cos(a),0),(math.cos(a),math.sin(a),0),(0,0,-1) if False else (0,0,1))
            for p in glyph(1.3,100+i*5+k*61):b.strip([(-x,y) for x,y in (p[::2]if len(p)>4 else p)][::-1],.1,.018,'M_or',lambda q,xf=xf:xf((-q[0],q[1],q[2])),tint=.8)
    # seuil
    for i in range(4):b.block((i-1.5)*2.0,15.2-.35,1.96,2.3,.3,'M_basalte',lambda p:(p[0],p[1],p[2]),bev=.05,front=r.uniform(-.01,.01),rough=.01,tint=.95)
    o=b.obj('Cellule')
    # fissure du dome
    f=B(3);rf=f.r;ae=math.pi;pts=[]
    for i in range(17):
        t=i/16;s=ZV+LD-1.2-t*(LD+1.);pts.append((ae+(rf.uniform(-.55,.55)+.9*t)/max(3,prof(s)[0])*1.6,s,.26*(1-t)**.8*rf.uniform(.6,1.25)+.012))
    V=[];F=[]
    for i,(a,s,w) in enumerate(pts):
        q=prof(s);k=q[0]+q[2]*.17
        for sg in(-1,1):V.append((k*math.sin(a)+sg*w/2*math.cos(a),k*math.cos(a)-sg*w/2*math.sin(a),q[1]+q[3]*.17))
        if i:F.append((2*i-2,2*i-1,2*i+1,2*i))
    f.add(V,F,'M_fissure');fo=f.obj('Fissure',smooth=False)
    # verif orientation fissure : normale vers l'interieur
    if fo.data.polygons[4].normal.dot(Vector((0,0,8))-fo.data.polygons[4].center)<0:
        fo.data.flip_normals()
    an=[];J={'rayon':R,'hauteur':H,'ancrages':[],'fissure':[gd(V[2*i]) for i in(0,8,16)],'raccord_couloir':[0,0,-15.0],'epaisseur_mur':E,'ouverture':{'largeur':7.3,'hauteur':8.55,'centre':[0,4.2,-14.8]}}
    for j in range(4):
        a=math.radians(45+90*j);c=B(20+j);ancrage(c,plate_xf(a,7.),1.);ao=c.obj(f'Ancrage_{j+1}',40);an.append(ao)
        xf=plate_xf(a,7.);J['ancrages'].append({'objet':f'Ancrage_{j+1}','mur':gd(xf((0,0,0))),'anneau':gd(xf((0,-1.38,.86)))})
    bake_ao([o]+an,dist=3.2,rays=48,ground=-.2,floor_dirt=.22);
    fc=fo.data.color_attributes.new('Col','BYTE_COLOR','CORNER');fc.data.foreach_set('color',[1.]*4*len(fo.data.loops))
    export('cellule',[o,fo]+an);json.dump(J,open(OUT+'cellule.json','w'),indent=1)
    # collision : paroi lisse + sol + contreforts
    reset();c=B(1)
    for k in range(6):a=HW[k]/R;c.lathe([(R-.1,CH[k]),(R-.1,CH[k+1])],36,'M_col',lambda p:(p[1],p[0],p[2]),a0=a,a1=TAU-a)
    c.lathe([(R-.1,8.55),(R-.1,ZV),(11,17),(5,19.4),(0,19.8)],24,'M_col',flip=True);c.lathe([(16.5,0),(0,0)],24,'M_col')
    for j in range(8):
        a=TAU*(j+.5)/8;c.lathe([(1.25,0),(1.05,1),(1.,6)],8,'M_col',lambda p,a=a:(p[0]+13.6*math.sin(a),p[1]+13.6*math.cos(a),p[2]))
    for sg in(-1,1):
        for e,f in((0,(0,1,2,3)),(.04,(3,2,1,0))):c.add([(sg*3.5+e,13.6,0),(sg*3.5+e,15.7,0),(sg*3.4+e,15.7,8.5),(sg*3.4+e,13.6,8.5)],[f],'M_col')
    export('cellule_col',[c.obj('Col',smooth=False)])
def mur():
    import bmesh
    reset();r=random.Random(9);pcs=[];whole=[]
    for i,(u0,u1,z0,z1,t) in enumerate(courses(None,('mur',))):
        b=B(200+i);f=b.r.uniform(-.03,.1);b.block((u0+u1)/2,(z0+z1)/2,u1-u0-.02,z1-z0-.02,E+f,'M_basalte',flatw,bev=.075,jit=.022,chip=.13,tint=b.r.uniform(.8,1.12),front=f,rough=.045);o=b.obj(f'b{i}');whole.append(o)
        # motif : anneau brise geant grave sur la face interieure
    rg=B(300)
    def ringseg(a0,a1,rr,w,h):
        n=max(3,int(abs(a1-a0)/11));P=[(rr*math.cos(math.radians(a0+(a1-a0)*k/n)),4.25+rr*math.sin(math.radians(a0+(a1-a0)*k/n))) for k in range(n+1)];return P,w,h
    bake_ao(whole,dist=2.,rays=40,ground=0,floor_dirt=.2)
    # fracture
    for o in whole:
        c=sum((v.co for v in o.data.vertices),Vector())/len(o.data.vertices);sz=o.dimensions;n=3 if sz.x>2.45 else 2
        seeds=[c+Vector(((k+.5)/n-.5)*0 for k in range(3))]*0
        for k in range(n):t=((k+.5)/n-.5)*sz.x*.95;a=c.x/R;seeds.append(c+Vector((t+r.uniform(-.18,.18),-t*math.tan(a)+r.uniform(-.35,.35),r.uniform(-.38,.38))))
        for si,s in enumerate(seeds):
            bm=bmesh.new();bm.from_mesh(o.data);uv=bm.loops.layers.uv.active;col=bm.loops.layers.color.get('Col') or bm.loops.layers.color.active
            for q in seeds:
                if q is s:continue
                nn=(q-s).normalized();res=bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(q+s)/2,plane_no=nn,clear_outer=True);ed=[e for e in res['geom_cut'] if isinstance(e,bmesh.types.BMEdge)]
                fl=bmesh.ops.holes_fill(bm,edges=ed,sides=0)['faces'];nf=[]
                for fc in fl:
                    ce=fc.calc_center_median();pk=bmesh.ops.poke(bm,faces=[fc]);nf+=pk['faces']
                    for v in pk['verts']:v.co+=nn*r.uniform(-.10,.02)+Vector((r.uniform(-.1,.1),0,r.uniform(-.1,.1)))
                ax=max(range(3),key=lambda k:abs(nn[k]));iu,iv=((1,2),(0,2),(0,1))[ax]
                for fc in nf:
                    fc.smooth=True
                    for l in fc.loops:
                        l[uv].uv=(l.vert.co[iu],l.vert.co[iv])
                        if col:l[col]=(1.,.97,.92,1)
                    fc.tag=True
            bm.normal_update();me=bpy.data.meshes.new('m');bm.to_mesh(me);bm.free()
            if len(me.polygons)<4:continue
            me.materials.append(mat('M_basalte'));cc=sum((v.co for v in me.vertices),Vector())/len(me.vertices);me.transform(Matrix.Translation(-cc));p=bpy.data.objects.new(f'Bloc_{len(pcs):02d}',me);p.location=cc;bpy.context.scene.collection.objects.link(p);finish(p,48);k=me.color_attributes.get('Col');assert k,'couleur perdue';me.color_attributes.active_color=k;me.color_attributes.render_color_index=me.color_attributes.find('Col');pcs.append(p)
    export('mur_blocs',pcs)
    for o in bpy.context.selected_objects:o.select_set(False)
    for o in whole:o.select_set(True)
    bpy.context.view_layer.objects.active=whole[0];bpy.ops.object.join();whole[0].name='Mur'
    g=B(4)
    for k in range(6):a=HW[k]/R-.004;g.lathe([(R+.8,CH[k]),(R+.8,CH[k+1])],6,'M_basalte',lambda p:(p[1],p[0],p[2]),a0=-a,a1=a,tint=.22);g.lathe([(R+.81,CH[k]),(R+.81,CH[k+1])],6,'M_basalte',lambda p:(p[1],p[0],p[2]),a0=-a,a1=a,flip=True,tint=.22)
    fd=g.obj('Fond');bake_ao([fd],dist=.1,rays=4);[x.select_set(False) for x in bpy.context.selected_objects];fd.select_set(True);whole[0].select_set(True);bpy.context.view_layer.objects.active=whole[0];bpy.ops.object.join();export('mur_intact',[whole[0]])
def petits():
    def path(n=16,L=.9,W=.5,rad=.085):
        a=L/2-rad;w=W/2-rad+.02;s=a-w;P=[]
        for i in range(n):
            t=TAU*(i+.5)/n;x,y=math.cos(t),math.sin(t);P.append(Vector((math.copysign(s,x)*(abs(x)>.05)+w*x*1.02,w*y,0)))
        return P
    def link(b,P,closed,ends=False):
        n=len(P);b.tube(P,[.085*(1+.07*math.sin(i*2.3)) for i in range(n)],'M_os',8,closed=closed,cap=True)
        return b
    def collars(b,sides):
        for sy in sides:
            y=sy*(.25-.085+.02);b.tube([(x,y,0) for x in(-.1,-.085,.085,.1)],[.088,.108,.108,.088],'M_or',8,cap=False)
            for k in(-1,1):b.tube([(k*.17-.012,y,0),(k*.17+.012,y,0)],[.1,.1],'M_os',8,cap=True)
    reset();b=B(1);link(b,path(),True);collars(b,(-1,1));o=b.obj('Maillon',60);bake_ao([o],dist=.5,rays=60,strength=.9);export('maillon',[o])
    reset();P=path();os_=[]
    # casse : sur un cote droit (y>0) et en diagonale sur le cote oppose
    for k,(lo,name) in enumerate(((0,'Moitie_A'),(8,'Moitie_B'))):
        b=B(4+k);half=[P[(4+lo+i)%16] for i in range(8)];d0=(half[0]-half[1]).normalized();d1=(half[-1]-half[-2]).normalized();half=[half[0]+d0*.06]+half+[half[-1]+d1*(.02 if k else .1)]
        n0=len(b.V);link(b,half,False)
        rr=random.Random(k)
        for i in range(n0,len(b.V)):
            v=Vector(b.V[i])
            for e,d in((half[0],d0),(half[-1],d1)):
                if (v-e).length<.13 and abs((v-e).dot(d))<.02:v+=d*rr.uniform(-.05,.05)
            b.V[i]=tuple(v)
        os_.append(b.obj(name,50))
    bake_ao(os_,dist=.5,rays=60);export('maillon_brise',os_)
    reset();b=B(6);b.lathe([(.15,-.09),(.19,-.1),(.215,-.085),(.205,-.055),(.198,-.05),(.198,.05),(.205,.055),(.215,.085),(.19,.1),(.15,.09),(.15,-.09)],24,'M_os')
    for sg in(-1,1):b.lathe([(.206,sg*.07-.012),(.224,sg*.07-.008),(.224,sg*.07+.008),(.206,sg*.07+.012)],24,'M_or')
    for i in range(9):
        a=TAU*(i+1)/11+.3;xf=frame((.198*math.cos(a),.198*math.sin(a),0),(-math.sin(a),math.cos(a),0),(0,0,1),(math.cos(a),math.sin(a),0))
        for p in glyph(.075,i*3+500):b.strip(p[::2]if len(p)>4 else p,.011,.007,'M_or',xf)
    b.tube([(.0+.19+.0*t,.075*math.sin(t),.075*math.cos(t)) if False else (.255+.085*math.cos(t),0,.085*math.sin(t)) for t in [TAU*i/14 for i in range(14)]],.026,'M_os',8,closed=True,up=(0,1,0))
    b.block(-.2,0,.05,.2,.1,'M_fer',lambda p:(p[0],p[2]+.05,p[1]),bev=.012,jit=0,chip=0,rough=0)
    o=b.obj('Menotte',45);bake_ao([o],dist=.3,rays=60);export('menotte',[o])
    reset();b=B(7);ancrage(b,frame((0,0,0),(1,0,0),(0,0,1),(0,-1,0)));o=b.obj('Ancrage',40);bake_ao([o],dist=1.5,rays=60);export('ancrage',[o])
if __name__=='__main__':globals()[sys.argv[1]]()
