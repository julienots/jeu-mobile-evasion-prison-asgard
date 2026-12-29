import sys
from prison2 import *
BP=[(.50,0),(.485,.035),(.45,.075),(.40,.15),(.355,.27),(.325,.42),(.305,.57),(.285,.69),(.25,.775),(.19,.83),(.10,.86),(0,.865)]  # rayon,hauteur (fraction)
def bell(b,H,xf,n=28,crack=False,runes=True,clap=True,seed=0,D=1.):
    """cloche de hauteur H ; crack : fente dechiree"""
    r=random.Random(seed);rows=len(BP);nn=n
    def half(j):
        h=BP[j][1];return max(0,.34*(1-h/.72)**1.1+.05*math.sin(h*40+seed)) if h<.72 else 0
    def pt(i,j,inn):
        R_,h=BP[j];t=.045 if j<3 else .03;R_=max(0,(R_-(t if inn else 0)))*D;h=h-(t*.8 if inn and h>.6 else 0);c=half(j) if crack else 0;a=c+(TAU-2*c)*i/nn if crack else TAU*i/nn;return((R_*H*math.cos(a)),(R_*H*math.sin(a)),h*H)
    for inn in(0,1):
        b.grid(lambda u,v:xf(pt(round(u*nn),round(v*(rows-1)),inn)),nn,rows-1,'M_or',TAU*.42*H,H,flip=bool(inn),tint=.82 if not inn else .5)
    if crack:
        for i in(0,nn):
            js=range(rows-3);V=[];F=[]
            for j in js:V+=[xf(pt(i,j,0)),xf(pt(i,j,1))]
            for j in js[:-1]:q=(2*j,2*j+1,2*j+3,2*j+2);F.append(q if i==0 else q[::-1])
            b.add(V,F,'M_or',tint=1.)
    b.lathe([((.5-.045)*H*D,0),(.5*H*D,0)],nn,'M_or',xf,flip=True,tint=.9,a0=half(0) if crack else 0,a1=TAU-half(0) if crack else TAU)
    for h,R_,w in((.105,.43,.018),(.30,.35,.014),(.62,.298,.014),(.70,.283,.018)):
        c=(half(min(range(rows),key=lambda j:abs(BP[j][1]-h))) if crack else 0);b.lathe([(R_*H*D-.004*H,(h-w)*H),((R_+.016)*H*D,(h-w*.5)*H),((R_+.016)*H*D,(h+w*.5)*H),(R_*H*D-.012*H,(h+w)*H)],nn,'M_or',xf,a0=c+.03*(c>0),a1=TAU-c-.03*(c>0),tint=1.05)
    if runes:
        k=10
        for i in range(k):
            a=TAU*(i+.5)/k
            if crack and min(a,TAU-a)<.42:continue
            R_=.329*H*D;f=frame((R_*math.cos(a),R_*math.sin(a),.455*H),(-math.sin(a),math.cos(a),0),(-.10*math.cos(a),-.10*math.sin(a),1),(math.cos(a),math.sin(a),0))
            for p in glyph(.17*H,seed*31+i*7+1000):b.strip(p[::2] if len(p)>4 else p,.02*H,.012*H,'M_or',lambda q:xf(f((q[0],q[1],q[2]-.004*H))),tint=1.25)
    for q in range(3):  # anses
        a=math.pi*q/3;b.tube([xf((.1*H*x*math.cos(a),.1*H*x*math.sin(a),(.84+z)*H)) for x,z in((-1,0),(-.95,.07),(-.5,.125),(0,.14),(.5,.125),(.95,.07),(1,0))],.024*H,'M_or',6)
    if clap:
        b.tube([xf((0,0,.8*H)),xf((.02*H,0,.4*H)),xf((.03*H,0,.12*H))],[.016*H,.02*H,.028*H],'M_fer',6,cap=False);b.lathe([(0,-.02),(.05,0),(.075,.05),(.05,.11),(.02,.14)],10,'M_fer',lambda p:xf((p[0]*H+.03*H,p[1]*H,p[2]*H)))
def out(name,b,ang=52,**k):
    o=b.obj(name.capitalize(),ang);bake_ao([o],**{**dict(dist=2.5,rays=44,ground=-.02,floor_dirt=.15),**k});export(name,[o])
def tilt(ax,ay,p):
    q=Matrix.Rotation(ax,3,'X')@Matrix.Rotation(ay,3,'Y');return lambda v:tuple(q@Vector(v)+Vector(p))
def cloches():
    reset();b=B(1);bell(b,9,None or (lambda p:p),32,seed=1);out('cloche_grande',b,46,dist=4)
    reset();b=B(2);T=tilt(.0,1.02,(-2.2,0,3.75));bell(b,9,T,30,crack=True,clap=False,seed=2);out('cloche_fendue',b,46,dist=4)
    reset();b=B(3);T=tilt(-.5,.25,(0,0,-3.0));bell(b,9,T,30,clap=False,seed=3)
    # bourrelet de terre souleve
    rr=random.Random(3)
    for i in range(13):
        a=TAU*i/13+rr.uniform(-.2,.2);k=rr.uniform(.5,1.25);R_=4.3 if math.sin(a)<.3 else 4.0;b.rock((R_*math.cos(a)*1.02,R_*math.sin(a)-.2,.05),(k*1.3,k,k*.55),'M_falaise',1,i)
    out('cloche_enterree',b,46,dist=4)
    reset();b=B(4);bell(b,1.6,lambda p:p,18,seed=4,runes=False);out('cloche_petite',b,46,dist=.8)
def tour():
    reset();b=B(5);r=b.r;R0=4.4;top=lambda a:9.5+12.5*(.5+.5*math.cos(a-2.2))**1.4+1.1*math.sin(a*3);S=lambda p:((R0*(1-.008*p[1])+p[2])*math.cos(p[0]/R0),(R0*(1-.008*p[1])+p[2])*math.sin(p[0]/R0),p[1])
    ch=1.75;C=TAU*R0
    def holed(a,z):
        if abs(((a+math.pi/2+math.pi)%TAU)-math.pi)*R0<1.5*(1 if z<3 else .8) and z<4.6:return True
        for wa,wz in((2.6,8.2),(1.4,12.2),(2.7,16.2)):
            if abs(((a-wa+math.pi)%TAU)-math.pi)*R0<.95 and abs(z-wz)<1.3:return True
    for k in range(13):
        n=11;o=(k%2)*.5+r.uniform(-.1,.1)
        for i in range(n):
            u=(i+.5+o)*C/n;z=(k+.5)*ch;a=u/R0
            if z>top(a) or holed(a,z):continue
            edge_=z+ch>top(a);b.block(u,z,C/n*r.uniform(.95,.985),ch-.02,.95,'M_basalte' if k%6!=5 else 'M_marbre',S,bev=.1,jit=.04,chip=.45 if edge_ else .16,front=r.uniform(-.05,.08),rough=.05,tint=r.uniform(.85,1.2))
    # chainage dore, encadrement
    b.lathe([(R0+.02,8.65),(R0+.16,8.7),(R0+.16,9.0),(R0+.0,9.05)],30,'M_or',a0=.6,a1=3.9)
    # planchers casses et depart d'escalier interieur
    for i in range(13):a=-1.0+i*.36;b.block(a*3.,.9+i*.62,1.15,.34,1.35,'M_basalte',lambda p:((3.6-1.35+p[2]+1.35-.0)*math.cos(p[0]/3.),(3.6+p[2])*math.sin(p[0]/3.),p[1]),bev=.05,jit=.03,chip=.3)
    # eboulis cote bas
    rubble(b,26,3,lambda q:((lambda a,d:(d*math.cos(a),d*math.sin(a)))(-.95+q.gauss(0,.4),q.uniform(4.8,10.5))),1.5)
    out('tour_ruine',b,dist=4)
    reset();c=B(1)
    for i in range(16):
        a0=TAU*i/16;a=a0+TAU/32
        if abs(((a+math.pi/2+math.pi)%TAU)-math.pi)*R0<1.35:continue
        h=min(top(a),22);c.block(a*R0,h/2,C/16,h,.95,'M_col',S,bev=.01,jit=0,chip=0,rough=0)
    export('tour_ruine_col',[c.obj('Col',smooth=False)])
def arches():
    reset();b=B(6);r=b.r;Rm=4.15;Zc=5.
    for sx in(-1,1):
        z=0
        for i,h in enumerate((.6,1.5,1.5,1.4)):b.block(sx*Rm,z+h/2,1.5 if i==0 else 1.15,h-.02,1.75 if i==0 else 1.4,'M_basalte',lambda p:(p[0],-p[2],p[1]),bev=.09,jit=.02,front=.87 if i==0 else .7,tint=r.uniform(.9,1.15),chip=.25);z+=h
        b.block(sx*Rm,4.86,1.35,.26,1.6,'M_or',lambda p:(p[0],-p[2],p[1]),bev=.05,jit=0,chip=0,rough=0,front=.8)
    n=11;L=math.pi*Rm
    for i in range(n):
        g=i==n//2;b.block(L*(i+.5)/n,0,L/n-.025,1.15 if not g else 1.6,1.4 if not g else 1.6,'M_basalte' if not g else 'M_marbre',lambda p:(-(Rm+p[1])*math.cos(p[0]/Rm),-p[2],Zc+(Rm+p[1])*math.sin(p[0]/Rm)),bev=.09,jit=.02,front=.7 if not g else .8,tint=r.uniform(.9,1.15),chip=.2)
    b.tube([(-(3.52)*math.cos(t),-.72,Zc+3.52*math.sin(t)) for t in np.linspace(.05,2.5,14)],.07,'M_or',5);b.tube([(0,0,9.0),(0,0,8.2)],.06,'M_fer',5);out('arche',b)
    reset();b=B(7);column(b,0,0,8.,.72,'M_marbre');b.tube([(0+.98*math.cos(t),0,9.05+.98*math.sin(t)) for t in np.linspace(-1.2,3.6,14)],.14,'M_or',6,up=(0,1,0));out('pilier',b)
    reset();b=B(8);b.lathe([(1.26,0),(1.22,.45),(1.04,.6),(1.0,.8),(.8,.95),(.72,1.15),(.72,3.1),(.5,3.7),(.2,3.3),(0,3.4)],14,'M_marbre',lambda p:(p[0],p[1],p[2]+(.5*p[0] if p[2]>2.9 else 0)),wob=.02);b.lathe([(.7,1.2),(.82,1.24),(.82,1.4),(.7,1.44)],14,'M_or')
    T=tilt(1.5,0,(1.9,-.6,.62));q2=Matrix.Rotation(.6,3,'Z');b.lathe([(0,.25),(.4,.05),(.72,.3),(.69,3.6),(.4,3.9),(0,3.7)],14,'M_marbre',lambda p:tuple(q2@(Vector(T((p[0],p[1],p[2]-1.9))))),wob=.02);rubble(b,8,4,lambda q:(q.uniform(-1.8,2.4),q.uniform(-2,2)),.5,'M_marbre');out('pilier_brise',b)
def murs():
    reset();b=B(9);r=b.r;Rr=16.;S=lambda p:((Rr+p[2])*math.sin(p[0]/Rr),Rr-(Rr+p[2])*math.cos(p[0]/Rr),p[1]);tp=lambda u:4.9-3.4*((u+1.2)/5.)**2+.5*math.sin(u*2.4)
    for k in range(5):
        n=5;o=(k%2)*.5
        for i in range(-1,n+1):
            u=(i+.5+o-n/2)*1.75;z=(k+.5)*1.05
            if abs(u)>4.6 or z>tp(u):continue
            b.block(u,z,1.75*r.uniform(.94,.985),1.05-.02,.95,'M_basalte',S,bev=.08,jit=.035,chip=.35,front=.47+r.uniform(-.05,.06),rough=.04,tint=r.uniform(.85,1.2))
    rubble(b,14,5,lambda q:(q.uniform(-4.8,5),q.choice((-1,1))*q.uniform(.8,2.2)),.8);out('mur_ruine',b)
    reset();b=B(10);n=12
    for i in range(n):
        for j in range(3):w=[1.55,2.0,1.45][j];x=[-1.78,0,1.78][j];h=.3*(i+1);b.block(x,0,w-.02,.62,min(h,.75)+.02,'M_basalte',lambda p,i=i:(p[0],.25+i*.5+p[1],p[2]),bev=.05,jit=.012,chip=.16,front=h,tint=r.uniform(.85,1.12),rough=.012,noback=True)
    for sx in(-1,1):
        b.add([(sx*2.5,0,0),(sx*2.5,6.1,0),(sx*2.5,6.1,3.4),(sx*2.5,0,-.02)],[(0,1,2,3) if sx>0 else (3,2,1,0)],'M_basalte',tint=.8)
        for i in range(4):b.block(sx*2.78,.8+i*1.5,.55,1.46,1.5,'M_basalte',lambda p,i=i:(p[0],p[1],p[2]),bev=.07,jit=.02,chip=.2,front=.75+i*.9,tint=r.uniform(.9,1.2),noback=False)
    b.add([(-2.5,6.08,0),(2.5,6.08,0),(2.5,6.08,3.5),(-2.5,6.08,3.5)],[(3,2,1,0)],'M_basalte',tint=.8);out('escalier',b)
    reset();c=B(1);c.add([(-2.5,-.1,0),(2.5,-.1,0),(2.5,6,3.6),(-2.5,6,3.6),(-2.5,6.2,3.6),(2.5,6.2,3.6),(-2.5,6.2,0),(2.5,6.2,0)],[(0,1,2,3),(3,2,5,4),(4,5,7,6),(0,3,4,6),(1,7,5,2)],'M_col');export('escalier_col',[c.obj('Col',smooth=False)])
def tombes():
    reset();o=[]
    b=B(11);b.block(0,0,1.5,.7,.3,'M_basalte',None,bev=.06,front=.28);b.lathe([(.62,-.13),(.66,-.1),(.66,.1),(.62,.13),(.36,.13),(.33,.1),(.33,-.1),(.36,-.13),(.62,-.13)],16,'M_basalte',lambda p:(p[0]*math.cos(.1)+0,p[2],p[1]+.86),a0=2.1,a1=2.1+5.1,tint=1.15);b.block(0,.45,.42,.5,.24,'M_basalte',lambda p:(p[0],-p[2],p[1]),bev=.04,front=.12);o.append(b.obj('Tombe_1'))
    b=B(12)
    prof_=[(-.55,0),(-.52,.5),(-.4,1.0),(-.3,1.35),(-.12,1.55),(.12,1.55),(.3,1.35),(.4,1.0),(.52,.5),(.55,0)];k=len(prof_);V=[(x,y,z) for y,s in((-.14,.93),(-.1,1),(.1,1),(.14,.93)) for x,z in[(p[0]*s,p[1]*s) for p in prof_]];F=[tuple(range(k)),tuple(reversed(range(3*k,4*k)))]
    for q in range(3):F+=[(q*k+i+1,q*k+i,(q+1)*k+i,(q+1)*k+i+1) for i in range(k-1)]
    T=tilt(-.08,.05,(0,0,0));b.add(V,F,'M_marbre',T);xf=lambda p:T((p[0],-.135-p[2],p[1]))
    for p in glyph(.62,2042):b.strip([(x,y+.85) for x,y in(p[::2] if len(p)>4 else p)],.07,.03,'M_or',xf)
    b.block(0,0,1.45,.6,.22,'M_basalte',None,bev=.05,front=.2);o.append(b.obj('Tombe_2'))
    b=B(13);b.block(0,0,1.25,2.5,.75,'M_basalte',None,bev=.08,front=.75,jit=.01);b.block(.12,.1,1.42,2.7,.26,'M_marbre',lambda p:(p[0]*math.cos(.07)-p[1]*math.sin(.07),p[0]*math.sin(.07)+p[1]*math.cos(.07),p[2]+.76+.03*p[0]),bev=.08,front=.26,jit=.01,chip=.4)
    for i in(-1,0,1):
        for p in glyph(.6,2100+i):b.strip([(x+.1,y+i*.75) for x,y in(p[::2] if len(p)>4 else p)],.07,.03,'M_or',lambda p:(p[0],p[1],1.02+p[2]+.03*p[0]))
    o.append(b.obj('Tombe_3'));
    for i,q in enumerate(o):q.location.x=(i-1)*50.
    bpy.context.view_layer.update();bake_ao(o,dist=1.5,rays=44,ground=-.02,floor_dirt=.25)
    for q in o:q.location.x=0
    export('tombe',o)
def divers():
    reset();b=B(14)  # touffe : 5 cartes courbes
    me=[];V=[];F=[];UV=[];C=[]
    r=b.r
    for i in range(5):
        a=math.pi*i/5+r.uniform(-.2,.2);w=r.uniform(.95,1.2);h=r.uniform(.8,1.05);ox,oy=r.uniform(-.12,.12),r.uniform(-.12,.12);ln=r.uniform(-.22,.22);n=len(V)
        for j in range(4):
            t=j/3
            for s in(-1,1):V.append((ox+s*w/2*math.cos(a)-ln*t*t*math.sin(a),oy+s*w/2*math.sin(a)+ln*t*t*math.cos(a),h*t-.04));UV.append(((s+1)/2,t));C.append(t**1.4)
        F+=[(n+2*j,n+2*j+1,n+2*j+3,n+2*j+2) for j in range(3)]
    m=bpy.data.meshes.new('Herbe');m.from_pydata(V,[],F);m.materials.append(mat('M_herbe'));u=m.uv_layers.new(name='UVMap').data;c=m.color_attributes.new('Col','BYTE_COLOR','CORNER')
    for p in m.polygons:
        p.use_smooth=True
        for li,vi in zip(p.loop_indices,p.vertices):u[li].uv=UV[vi];c.data[li].color=(C[vi],.55+.45*UV[vi][1],1,1)
    m.normals_split_custom_set_from_vertices([(0,0,1)]*len(V));m.color_attributes.active_color=c;o=bpy.data.objects.new('Herbe',m);bpy.context.scene.collection.objects.link(o);export('herbe',[o])
    reset();b=B(15);b.lathe([(.62,0),(.6,.22),(.42,.34),(.34,.6),(.17,.75),(.13,1.2)],12,'M_basalte');pts=[(0,0,1.),(0,0,2.4),(.05,0,3.5),(.32,0,4.4),(.85,0,4.95),(1.4,0,4.9)];b.tube(pts,[.12,.1,.09,.085,.08,.05],'M_or',8);b.lathe([(.12,2.),(.2,2.06),(.2,2.2),(.12,2.26)],10,'M_or');P=[(1.4+.52*math.cos(t),0,4.15+.52*math.sin(t)) for t in np.linspace(1.75,7.0,16)];b.tube(P,.06,'M_or',6,up=(0,1,0));b.tube([(1.4,0,4.92),(1.4,0,4.5)],.025,'M_fer',5)
    V,F=ico(2);b.add([(v[0]*.27+1.4,v[1]*.27,v[2]*.27+4.15) for v in V],F,'M_lumiere');out('lampadaire_or',b,dist=1.5)
    reset();b=B(16);r=b.r;L=20.;zc=lambda y:-1.1*4*(y/L)*(1-y/L)
    for sx in(-1,1):
        n=12
        for i in range(n):
            y=(i+.5)*L/n;u=(0,0,1) if i%2 else (1,0,0);c=Vector((sx*2.1,y,zc(y)+.1));U=Vector(u);b.tube([tuple(c+Vector((0,1.12*math.cos(q),0))+U*.6*math.sin(q)) for q in np.linspace(0,TAU,12,endpoint=False)],.2,'M_os',6,closed=True,up=tuple(Vector((0,1,0)).cross(U)))
    y=.1
    while y<L-.6:
        w=r.uniform(.95,1.3)
        if r.random()>.06:b.block(0,y+w/2,3.9*r.uniform(.94,1.04),w-.06,.28,'M_basalte',lambda p,y=y,w=w:(p[0],p[1],p[2]+zc(y+w/2)+(p[1]-y-w/2)*(-1.1*4/L*(1-2*(y+w/2)/L))),bev=.05,jit=.03,chip=.3,front=.02,tint=r.uniform(.85,1.15))
        y+=w
    out('pont_chaine',b,ground=-50,floor_dirt=0);reset();c=B(1);c.grid(lambda u,v:(-2+4*u,L*v,zc(L*v)+.02),1,10,'M_col',1,1,face=lambda A:(0,0,1));export('pont_chaine_col',[c.obj('Col',smooth=False)])
def arene():
    reset();b=B(41);r=b.r;from prison2 import slabs
    slabs(b,((3.4,7.6,12),(8.0,12.6,18),(13.,17.6,24),(18.,23.4,32)));b.lathe([(23.5,-.1),(0,-.1)],40,'M_basalte',tint=.35);b.lathe([(23.9,-.4),(23.8,.02),(23.45,.05),(23.4,-.1)],64,'M_marbre')
    b.lathe([(3.1,-.12),(3.02,.02),(0,.02)],30,'M_marbre',tint=.95)
    for rr,w,a0,a1 in((3.25,.16,.5,6.),(7.8,.2,2.0,7.6),(12.8,.2,-1.1,4.5),(17.8,.24,1.9,7.7)):n=max(26,int(rr*(a1-a0)/.95));b.lathe([(rr+w,-.09),(rr+w*.75,.02),(rr-w*.75,.02),(rr-w,-.09)],n,'M_or',a0=a0,a1=a1)
    for i in range(20):
        a=TAU*i/20;xf=frame((10.3*math.cos(a),10.3*math.sin(a),.008),(-math.sin(a),math.cos(a),0),(-math.cos(a),-math.sin(a),0),(0,0,1))
        for p_ in glyph(1.9,3000+i*3):b.strip(p_[::2] if len(p_)>4 else p_,.15,.02,'M_or',xf,tint=.85)
    # cloche gravee au centre
    xf=frame((0,0,.02),(1,0,0),(0,1,0),(0,0,1))
    b.strip([(-1.25,-1.),(-.85,-.55),(-.7,.35),(-.38,.95),(0,1.1),(.38,.95),(.7,.35),(.85,-.55),(1.25,-1.)],.13,.03,'M_or',xf);b.strip([(-1.4,-1.05),(-.3,-1.05)],.13,.03,'M_or',xf);b.strip([(.3,-1.05),(1.4,-1.05)],.13,.03,'M_or',xf)
    out('arene_sol',b,dist=1.2,ground=None,floor_dirt=0);reset();c=B(1);c.lathe([(23.8,-.4),(23.8,.0),(0,.0)],40,'M_col');export('arene_sol_col',[c.obj('Col',smooth=False)])
def anneau():
    reset();b=B(42);r=b.r;R0=22.;zc=R0-1.
    P0=[(R0*math.cos(math.radians(t)),0,zc+R0*math.sin(math.radians(t))) for t in range(-262,41,6)]
    b.tube(P0,[1.75*(1+.04*math.sin(i*1.7)) for i in range(len(P0))],'M_basalte',10,up=(0,1,0),ell=.85)
    for k,w in((.922,.26),(1.075,.22)):b.tube([(x*k,-.9,zc+(z-zc)*k) for x,y,z in P0[1:-1]],w,'M_or',5,up=(0,1,0))
    for i in range(2,len(P0)-1,4):
        t=math.radians(-262+i*6);b.block(0,0,2.4,4.9,4.5,'M_basalte',frame((R0*math.cos(t),0,zc+R0*math.sin(t)),(-math.sin(t),0,math.cos(t)),(math.cos(t),0,math.sin(t)),(0,-1,0)),bev=.22,jit=.08,front=2.1,rough=.05,chip=.3)
    for i in range(8):t=math.radians(47+i*6+r.uniform(-2,2));b.rock((R0*math.cos(t)+r.uniform(-1.5,1.5),r.uniform(-1.5,1.5),zc+R0*math.sin(t)+r.uniform(-1.5,1.5)),[r.uniform(.4,1.4)]*3,'M_basalte',1,i)
    # chaine et poutre portant la cloche (sommet de cloche a z=37)
    for i in range(3):
        u=Vector((1,0,0)) if i%2 else Vector((0,1,0));c=Vector((0,0,36.3+i*1.75));b.tube([tuple(c+Vector((0,0,1.25*math.cos(q)))+u*.62*math.sin(q)) for q in np.linspace(0,TAU,12,endpoint=False)],.24,'M_os',6,closed=True,up=tuple(Vector((0,0,1)).cross(u)))
    out('anneau_geant',b,dist=5,ground=1.5)
if __name__=='__main__':[globals()[a]() for a in sys.argv[1:]]
