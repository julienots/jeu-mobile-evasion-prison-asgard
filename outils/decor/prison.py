import sys
from lib import *
W=4.;HV=4.5;HA=4.5
_a=np.linspace(0,math.pi,600);_p=np.c_[-W*np.cos(_a),HA*np.sin(_a)];_l=np.r_[0,np.cumsum(np.hypot(*np.diff(_p,axis=0).T))];LA=_l[-1];ST=2*HV+LA
def P(s):
    if s<HV:return -W,s,1,0
    if s>HV+LA:return W,ST-s,-1,0
    a=float(np.interp(s-HV,_l,_a));nx,nz=math.cos(a)/W,-math.sin(a)/HA;l=math.hypot(nx,nz);return -W*math.cos(a),HV+HA*math.sin(a),nx/l,nz/l
ID=lambda x,y,z:(x,y,z)
def bend(R=12.,sg=1):  # virage : y = longueur d'arc le long de l'axe, vers +X
    def f(x,y,z):a=y/R;q=R-x;return(R-q*math.cos(a),q*math.sin(a),z)
    return f
def surf(wp):
    def S(p):x,z,nx,nz=P(p[1]);return wp(x+nx*p[2],p[0],z+nz*p[2])
    return S
def window(b,S,uc,vc,a,bb,hw,hh,depth=1.3,n=16,inward=None,ring=.42,gold=True):
    Rm=(a+bb)/2+ring/2
    for i in range(n):
        q=TAU*Rm*(i+.5)/n;b.block(q,0,TAU*Rm/n-.02,ring,.12,'M_basalte',lambda p:S((uc+(a+ring/2+p[1])*math.cos(-p[0]/Rm),vc+(bb+ring/2+p[1])*math.sin(-p[0]/Rm),p[2])),bev=.05,jit=.012,facade=True,front=.13,rough=.015,tint=b.r.uniform(.95,1.2))
    ca=math.atan2(hh,hw);co=(ca,math.pi-ca,math.pi+ca,TAU-ca)
    def snap(u):f=TAU*u;q=min(co,key=lambda v:abs(v-f));return q if abs(q-f)<TAU/64 else f  # un rayon passe pile par chaque coin du cadre
    def fond(u,t):
        f=snap(u);c,s_=math.cos(f),math.sin(f);k=min(hw/max(abs(c),1e-6),hh/max(abs(s_),1e-6))*1.05;x0,y0=(a+.004)*c,(bb+.004)*s_;return S((uc+x0+(k*c-x0)*t,vc+y0+(k*s_-y0)*t,-.2))
    def pan(u,t):
        f=snap(u);c,s_=math.cos(f),math.sin(f);k=min(hw/max(abs(c),1e-6),hh/max(abs(s_),1e-6));x0,y0=(a+ring-.06)*c,(bb+ring-.06)*s_;x1,y1=k*c,k*s_;g=min(1,t*2);return S((uc+x0+(x1-x0)*g,vc+y0+(y1-y0)*g,.02-(.25 if t>.9 else 0)))
    c=Vector(S((uc,vc,3.)));b.grid(pan,32,2,'M_basalte',(hw+hh)*4,2.,face=lambda A:c-A,tint=.8);b.grid(fond,32,1,'M_basalte',(hw+hh)*4,2.,face=lambda A:c-A,tint=.3)
    e=Vector(S((uc,vc,-depth/2)));b.grid(lambda u,t:S((uc+a*math.cos(TAU*u),vc+bb*math.sin(TAU*u),.05-(depth+.05)*t)),24,1,'M_basalte',TAU*Rm,depth,face=lambda A:e-A,tint=.9)
    if gold:b.tube([S((uc+(a+.04)*math.cos(t),vc+(bb+.04)*math.sin(t),.13)) for t in [math.radians(q) for q in range(70,401,15)]],.075,'M_or',5)
def tunnel(b,L,wp,wins=(),hole=None,ribs=(0,),floor=True,ncol=5,runes=True):
    """ossature : hole(y,s)->True si le bloc manque"""
    S=surf(wp);r=b.r;cs=[0,1.5,3.05,4.5,6.1];m=7;rest=(ST-2*6.1)/m;cs=cs+[6.1+rest*i for i in range(1,m)]+[ST-q for q in(6.1,4.5,3.05,1.5,0)]
    hwx=2.
    def inwin(y,s):return any(abs(y-wy)<hwx-.01 and abs(s-ws)<2.3 for wy,ws in wins)
    for k in range(len(cs)-1):
        s0,s1=cs[k],cs[k+1];sm=(s0+s1)/2;seg=[(0,L)]
        for wy,ws in wins:
            if abs(sm-ws)<2.3:seg=[q for a,b_ in seg for q in((a,min(b_,wy-hwx)),(max(a,wy+hwx),b_)) if q[1]-q[0]>.15]
        for a,e in seg:
            n=max(1,round((e-a)/2.35+(k%2)*.3));cc=[a]+[a+(e-a)*(i+r.uniform(-.17,.17))/n for i in range(1,n)]+[e]
            for i in range(n):
                y=(cc[i]+cc[i+1])/2;d=hole and hole(y,sm)
                if d==1:continue
                f=r.uniform(-.03,.08);full=d==2
                b.block(y,sm,cc[i+1]-cc[i]-.012,s1-s0-.012,(1.0+f) if full else .12,'M_basalte',S,bev=.07,jit=.02,front=f,tint=r.uniform(.78,1.12),rough=.04,facade=not full,chip=.4 if full else .13)
    N=max(6,int(L/1.));sk=(lambda i,j:(hole and hole((i+.5)*L/N,(j+.5)*ST/26)) or inwin((i+.5)*L/N,(j+.5)*ST/26))
    mid=Vector(wp(0,L/2,3));b.grid(lambda u,v:S((u*L,v*ST,-.1)),N,26,'M_basalte',L,ST,face=lambda A:mid-A,tint=.3,skip=sk)
    for wy,ws in wins:window(b,S,wy,ws,1.35,1.85,hwx+.03,2.33)
    for y in ribs:
        q=[0,1.0];n=15
        q+=[1.0+(ST-2.)*(i+r.uniform(-.1,.1))/n for i in range(1,n)]+[ST-1.,ST]
        for i in range(len(q)-1):
            sm=(q[i]+q[i+1])/2
            if hole and hole(y,sm):continue
            pl=i in(0,len(q)-2);dep=.78 if pl else .5;b.block(y,sm,1.3 if pl else .92*r.uniform(.96,1.04),q[i+1]-q[i]-.02,dep+.1,'M_basalte',S,bev=.08,jit=.015,front=dep,tint=r.uniform(.9,1.18),rough=.02,noback=True,chip=.18)
        for s in(HV+.2,ST-HV-.2):b.block(y,s,1.06,.34,.6,'M_or',S,bev=.05,jit=0,chip=0,front=.58,rough=0,noback=True)
    if floor:
        ny=max(2,round(L/2.));xs=[-4.05,-2.35,-.8,.8,2.35,4.05]
        for i in range(5):
            o=r.uniform(-.4,.4)*(i!=2)
            cc=[0]+[L*(j)/ny+o for j in range(1,ny)]+[L]
            for j in range(ny):
                y=(cc[j]+cc[j+1])/2
                b.block((xs[i]+xs[i+1])/2,y,xs[i+1]-xs[i]-.03,cc[j+1]-cc[j]-.03,.12,'M_basalte',lambda p:wp(*p),bev=.045,jit=.01,facade=True,front=r.uniform(-.012,.012),rough=.008,tint=r.uniform(.8,1.12))
        b.grid(lambda u,v:wp(-4.4+8.8*u,L*v,-.09),2,max(2,int(L/2)),'M_basalte',8.8,L,face=lambda A:(0,0,1),tint=.3)
        for sx in(-1,1):b.strip([(sx*.8,L*t/8+.12*(1-t/4)) for t in range(9)],.11,.02,'M_or',lambda p:wp(*p),tint=.9)
        if runes:
            for j in range(ny):
                xf=lambda q,y=(j+.5)*L/ny:wp(q[0],y+q[1],q[2]+.01)
                for p in glyph(.95,900+j*7+int(L*10)):b.strip(p[::2] if len(p)>4 else p,.09,.018,'M_or',xf,tint=.85)
def col_tunnel(L,wp,name,hole=None,wall=True):
    reset();c=B(1);S=surf(wp);N=max(4,int(L/2));mid=Vector(wp(0,L/2,3))
    c.grid(lambda u,v:S((u*L,v*ST,.03)),N,14,'M_col',1,1,face=lambda A:mid-A,skip=(lambda i,j:hole and hole((i+.5)*L/N,(j+.5)*ST/14)==1));c.grid(lambda u,v:wp(-4.2+8.4*u,L*v,0),1,N,'M_col',1,1,face=lambda A:(0,0,1));return c
def rubble(b,n,seed,area,big=1.,m='M_basalte'):
    r=random.Random(seed);out=[]
    for i in range(n):
        x,y=area(r);k=big*r.uniform(.25,1.)**1.6;a=r.uniform(0,TAU);t=r.uniform(-.5,.5);q=Matrix.Rotation(a,3,'Z')@Matrix.Rotation(t,3,'X')@Matrix.Rotation(r.uniform(-.4,.4),3,'Y');sz=(k*r.uniform(.9,1.6),k*r.uniform(.7,1.1),k*r.uniform(.6,1.));z=sz[2]*.33
        b.block(0,0,*sz,m,lambda p,q=q,x=x,y=y,z=z,h=sz[2]:tuple(q@Vector((p[0],p[1],p[2]+h/2))+Vector((x,y,z))),bev=.07*k+.02,jit=.06*k,chip=.45,rough=.05*k,tint=r.uniform(.85,1.2));out.append((x,y,k))
    return out
def couloir():
    reset();b=B(11);tunnel(b,12,ID,wins=((3,3.75),(9,3.75),(3,ST-3.75),(9,ST-3.75)),ribs=(0,6));o=b.obj('Couloir');bake_ao([o],dist=2.8,rays=40,floor_dirt=.2);export('couloir',[o])
    c=col_tunnel(12,ID,'c');export('couloir_col',[c.obj('Col',smooth=False)])
def hole_c(y,s):
    d=((y-6.6)/3.6)**2+((s-ST/2-.8)/5.4)**2+.22*math.sin(y*3+s*2);return 1 if d<1 else(2 if d<1.75 else 0)
def casse():
    reset();b=B(12);tunnel(b,12,ID,wins=((3,3.75),(9,ST-3.75)),hole=hole_c,ribs=(0,6));
    ar=lambda r:((lambda s:(s*r.uniform(1.9,3.5)))(r.choice((-1,1))),r.uniform(3,10.5));rb=rubble(b,26,4,ar,1.5)+rubble(b,22,8,lambda r:(r.uniform(-3.4,3.4),r.uniform(2.5,11)),.42)
    # troncon de nervure tombe
    for i in range(4):
        a=.35;b.block(0,0,.92,1.45,.7,'M_basalte',lambda p,i=i:(1.1+(-2.2+i*1.5)*math.cos(a)*.9-p[0]*math.sin(a)+p[1]*math.cos(a),7.4+(-2.2+i*1.5)*math.sin(a)+p[0]*math.cos(a)+p[1]*math.sin(a),p[2]+.6+.06*i),bev=.08,chip=.35)
    o=b.obj('Couloir_casse');bake_ao([o],dist=2.8,rays=40,floor_dirt=.12);export('couloir_casse',[o])
    c=col_tunnel(12,ID,'c',hole=hole_c)
    for x,y,k in rb:
        if k>.55:c.rock((x,y,k*.3),(k*.75,k*.75,k*.62),'M_col',1,int(k*99))
    for i in range(1):c.block(1.1+.05,7.45,5.6,.95,.7,'M_col',lambda p:((p[0]-1.1)*math.cos(.35)-(p[1]-7.4)*math.sin(.35)+1.1,(p[0]-1.1)*math.sin(.35)+(p[1]-7.4)*math.cos(.35)+7.4,p[2]+.62),bev=.01,jit=0,chip=0,rough=0)
    export('couloir_casse_col',[c.obj('Col',smooth=False)])
def virage():
    L=12*math.pi/4;reset();b=B(13);tunnel(b,L,bend(),wins=((L/2,3.75),),ribs=(0,L/2+2.4) if False else (0,),runes=True);o=b.obj('Couloir_virage');bake_ao([o],dist=2.8,rays=40,floor_dirt=.2);export('couloir_virage',[o])
    c=col_tunnel(L,bend(),'c');export('couloir_virage_col',[c.obj('Col',smooth=False)]);e=bend()(0,L,0);json.dump({'entree':[0,0,0],'sortie':gd(e),'rotation_y_sortie_deg':-45,'longueur':round(L,3)},open(OUT+'couloir_virage.json','w'))
def arc(hw,hv,ha,n):  # contour d'arche : bas gauche -> bas droit
    return [(-hw,0)]+[(-hw*math.cos(math.pi*i/n),hv+ha*math.sin(math.pi*i/n)) for i in range(n+1)]+[(hw,0)]
def porte():
    reset();b=B(14);S=surf(ID);r=b.r;OW,OV,OA=3.2,4.3,3.7
    # tympan entre l'ouverture (6,4x8) et le couloir
    out=arc(4.15,4.5,4.65,24);inn=arc(OW,OV,OA,24)
    for y,sg in((-.0,-1),(1.1,1)):b.grid(lambda u,v:(lambda i:(lambda A,Bb,f:((A[0]*(1-v)+Bb[0]*v),y,(A[1]*(1-v)+Bb[1]*v)))(inn[i],out[i],0))(min(26,round(u*26))),26,1,'M_basalte',20,1,face=lambda A:(0,sg,0),tint=.9)
    # voussoirs des deux faces
    LI=[0]
    for i in range(1,len(inn)):LI.append(LI[-1]+math.dist(inn[i],inn[i-1]))
    def ip(s):
        s=min(max(s,0),LI[-1]-1e-4);i=max(j for j in range(len(LI)) if LI[j]<=s+1e-9);i=min(i,len(inn)-2);f=(s-LI[i])/(LI[i+1]-LI[i]);A,Bb=inn[i],inn[i+1];x,z=A[0]+(Bb[0]-A[0])*f,A[1]+(Bb[1]-A[1])*f
        if z<OV:return x,z,-math.copysign(1,x)*-1*-1,0
        nx,nz=x/OW**2,(z-OV)/OA**2;l=math.hypot(nx,nz) or 1;return x,z,nx/l,nz/l
    n=19
    for i in range(n):
        s0,s1=LI[-1]*i/n,LI[-1]*(i+1)/n;sm=(s0+s1)/2
        def xf(p):
            x,z,nx,nz=ip(p[1]);
            if z<OV:nx=math.copysign(1,x);nz=0
            q=.38-p[2];return(x+nx*q,.55+p[0],z+nz*q)
        g=i==n//2;b.block(0,sm,1.75 if not g else 2.0,s1-s0-.02,.75,'M_or' if g else 'M_basalte',xf,bev=.08,jit=.012,chip=.1,front=.4 if not g else .5,tint=r.uniform(.95,1.2),noback=False,rough=.02)
    for y in(-.36,1.46):b.tube([(x*1.16+0,y,z*1.0+(.42 if z>OV else 0)) for x,z in inn[0:]],.07,'M_or',5)
    for i in range(6):b.block(-2.7+i*1.08,.55,1.05,1.7,.12,'M_basalte',None,bev=.04,facade=True,front=r.uniform(-.01,.01),rough=.006,jit=.008)
    f=b.obj('Cadre')
    lv=[]
    for sg,nm in((-1,'Battant_G'),(1,'Battant_D')):
        c=B(15);top=lambda x:OV+OA*math.sqrt(max(0,1-(x/OW)**2));T=.2
        def pt(u,v,y):x=sg*(.015+(OW-.03)*u);return(x,.55+y,.03+(top(x*.999)-.06)*v)
        for sy in(-1,1):c.grid(lambda u,v:pt(u,v,sy*T),10,10,'M_or',3.2,8,face=lambda A:(0,sy,0),tint=.92)
        c.grid(lambda u,v:pt(0,v,-T+2*T*u),1,6,'M_or',.4,8,face=lambda A:(-sg,0,0));c.grid(lambda u,v:pt(u,1,-T+2*T*v),12,1,'M_or',4,.4,face=lambda A:(0,0,1));c.grid(lambda u,v:pt(1,v*.5,-T+2*T*u),1,2,'M_or',.4,4,face=lambda A:(sg,0,0))
        for sy in(-1,1):
            xf=frame((0,.55+sy*T,0),(1,0,0) if sy<0 else (-1,0,0),(0,0,1),(0,sy,0));m=1 if sy<0 else -1
            # grand anneau brise a cheval sur les battants
            for R0,w,h,mm in((2.35,.34,.13,'M_os'),(1.72,.12,.07,'M_or')):
                a0,a1=(98,262) if sg*m<0 else (-76,82);k=14;Pt=[(R0*math.cos(math.radians(a0+(a1-a0)*i/k)),4.15+R0*math.sin(math.radians(a0+(a1-a0)*i/k))) for i in range(k+1)]
                if R0<2:Pt=Pt[2:-4]
                c.strip(Pt,w,h,mm,xf,tint=1.1)
            for z in(.55,7.) if False else (.55,1.25):c.strip([(sg*m*.15,z),(sg*m*3.05,z)],.16,.07,'M_os',xf)
            for j in range(4):
                a=math.radians((118+j*42) if sg*m<0 else (-62+j*42));ctr=(2.03*0+1.05*math.cos(a)*0+2.86*math.cos(a),4.15+2.86*math.sin(a))
                if abs(ctr[0])<2.85:
                    for p in glyph(.6,j*11+sg*3+60):c.strip([(x+ctr[0],y+ctr[1]) for x,y in(p[::2] if len(p)>4 else p)],.07,.05,'M_os',xf,tint=1.2)
            for j in range(3):
                for p in glyph(.5,j*13+sg*5+160):c.strip([(x+sg*m*(.6+j*.95),y+.9) for x,y in(p[::2] if len(p)>4 else p)],.06,.04,'M_os',xf,tint=1.2)
        o=c.obj(nm);o.data.transform(Matrix.Translation((-sg*OW,-.55,0)));o.location=(sg*OW,.55,0);lv.append(o)
    bpy.context.view_layer.update();bake_ao([f]+lv,dist=2.,rays=40,ground=0,floor_dirt=.15);export('porte',[f]+lv)
    json.dump({'profondeur':1.1,'charnieres':{o.name:gd(o.location) for o in lv},'ouverture':[6.4,8.0]},open(OUT+'porte.json','w'))
    reset();c=B(1)
    for sg in(-1,1):c.block(sg*3.72,.55,1.05,1.75,9,'M_col',lambda p:(p[0],p[1],p[2]+9),bev=.02,jit=0,chip=0,rough=0)
    c.block(0,.55,6.6,1.7,1.1,'M_col',lambda p:(p[0],p[1],p[2]+9.1),bev=.02,jit=0,chip=0,rough=0);c.grid(lambda u,v:(-4+8*u,-.3+1.7*v,0),1,1,'M_col',1,1,face=lambda A:(0,0,1));export('porte_col',[c.obj('Col',smooth=False)])
if __name__=='__main__':globals()[sys.argv[1]]()
