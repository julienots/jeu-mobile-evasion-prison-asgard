import sys
from prison import *
R=20.
def cyl(R):return lambda p:((R-p[2])*math.sin(p[0]/R),(R-p[2])*math.cos(p[0]/R),p[1])
DO=[math.pi,math.radians(60),math.radians(-60)];WI=[math.radians(q) for q in(-20,20,100,140,-100,-140)]
ZC=[0,1.0,2.6,4.2,5.8,7.3,8.8];HD=[4,4,4,3.9,3.5,2.45]
def slabs(b,rings,seed=0):
    r=b.r
    for r0,r1,n in rings:
        o=r.uniform(0,1);Rm=(r0+r1)/2;ww=TAU*Rm/n
        for i in range(n):b.block((i+o)*ww,0,ww-.03,r1-r0-.03,.12,'M_basalte',lambda p,Rm=Rm:((Rm-p[1])*math.cos(p[0]/Rm),(Rm-p[1])*math.sin(p[0]/Rm),p[2]),bev=.045,jit=.012,facade=True,front=r.uniform(-.012,.012),rough=.008,tint=r.uniform(.82,1.12))
def column(b,x,y,h,r=.72,m='M_basalte',seed=0,trim='M_or'):
    xf=lambda p:(p[0]+x,p[1]+y,p[2]);b.lathe([(r*1.75,0),(r*1.7,.45),(r*1.45,.6),(r*1.4,.8),(r*1.12,.95),(r,1.15),(r*1.03,h*.4),(r*.9,h-1.25),(r*1.05,h-1.0),(r*1.45,h-.45),(r*1.7,h-.38),(r*1.72,h)],12,m,xf,wob=.012)
    for z in(1.3,h-1.4):b.lathe([(r*.98,z-.12),(r*1.12,z-.08),(r*1.12,z+.08),(r*.98,z+.12)],14,trim,xf)
def salle():
    reset();b=B(31);r=b.r;S=cyl(R);C=TAU*R;ev=sorted([(d%TAU*R,'d') for d in DO]+[(w%TAU*R,'w') for w in WI])
    for k in range(6):
        z0,z1=ZC[k],ZC[k+1];seg=[];cur=None
        iv=[(u-(HD[k] if t=='d' else 2.8),u+(HD[k] if t=='d' else 2.8),t) for u,t in ev if not(t=='w' and k==0)]
        for i,(a,e,t) in enumerate(iv):
            n_=iv[(i+1)%len(iv)];seg.append((e,n_[0]+(C if i==len(iv)-1 else 0),t,n_[2]))
        for a,e,ta,tb in seg:
            n=max(1,round((e-a)/2.5));cc=[a]+[a+(e-a)*(i+r.uniform(-.15,.15))/n for i in range(1,n)]+[e]
            for i in range(n):
                full=(i==0 and ta=='d')or(i==n-1 and tb=='d');f=r.uniform(-.03,.09)
                b.block((cc[i]+cc[i+1])/2,(z0+z1)/2,cc[i+1]-cc[i]-.012,z1-z0-.012,1.4+f if full else .12,'M_basalte',S,bev=.075,jit=.02,front=f,facade=not full,tint=r.uniform(.8,1.12),rough=.04)
    for z0,z1,n,sk in((8.8,9.6,46,0),(9.6,11.2,42,0),(11.2,12.9,40,.1),(12.9,14.3,38,.55)):
        o=r.uniform(0,2)
        for i in range(n):
            if r.random()<sk:continue
            u=(i+o)*C/n;nd=min(abs((u-d*R+C/2)%C-C/2) for d in DO);full=z0>11 or nd<4.6;f=r.uniform(-.03,.09)
            b.block(u,(z0+z1)/2,C/n*r.uniform(.94,.985),z1-z0-.012,(1.3 if z0>11 else 1.4)+f if full else .12,'M_basalte',S,bev=.075,jit=.025,front=f,facade=not full,noback=z0<11,tint=r.uniform(.8,1.12),rough=.04,chip=.35 if z0>11 else .13)
    # fond
    for k in range(6):
        ds=sorted(((d%TAU)*R,HD[k]) for d in DO)
        for i in range(3):
            a=(ds[i][0]+ds[i][1])/R;e=(ds[(i+1)%3][0]-ds[(i+1)%3][1]+(C if i==2 else 0))/R;N=24
            def sk(i_,j_,a=a,e=e,k=k):t=a+(e-a)*(i_+.5)/N;return k>0 and any(abs((t-w+math.pi)%TAU-math.pi)*R<2.75 for w in WI)
            b.grid(lambda u,v:S(((a+(e-a)*u)*R,ZC[k]-(.15 if k==0 and v==0 else 0)+(ZC[k+1]-ZC[k])*v,-.1)),N,1,'M_basalte',30,1.5,face=lambda A:(-A[0],-A[1],0),tint=.3,skip=sk)
    b.lathe([(R+.1,8.8),(R+.1,12.6)],48,'M_basalte',flip=True,tint=.3)
    for w in WI:window(b,S,w*R,4.9,2.0,3.1,2.83,3.9,depth=1.4,n=18)
    slabs(b,((2.8,6.5,12),(6.8,10.5,18),(10.8,14.6,24),(14.6,20.2,32)));b.lathe([(R+1,-.09),(0,-.09)],36,'M_basalte',tint=.3);b.lathe([(2.42,-.12),(2.36,.0),(0,0)],28,'M_basalte',tint=1.1)
    for rr,a0,a1 in((2.62,.4,6.0),(6.65,1.9,7.5),(10.65,-1.1,4.3)):n=max(26,int(rr*(a1-a0)/.8));b.lathe([(rr+.18,-.08),(rr+.13,.015),(rr-.13,.015),(rr-.18,-.08)],n,'M_or',a0=a0,a1=a1)
    for i in range(20):
        a=TAU*i/20;xf=frame((8.65*math.cos(a),8.65*math.sin(a),.012),(-math.sin(a),math.cos(a),0),(-math.cos(a),-math.sin(a),0),(0,0,1))
        for p in glyph(1.5,300+i*5):b.strip(p[::2] if len(p)>4 else p,.12,.018,'M_or',xf,tint=.85)
    # colonnes, galerie, nervures
    CA=[math.radians(15+30*i) for i in range(12)];rc=15.7;cols=[]
    for i,a in enumerate(CA):
        x,y=rc*math.sin(a),rc*math.cos(a);cols.append((x,y));column(b,x,y,9.45)
    b.lathe([(20.1,9.45),(14.6,9.45),(14.45,9.6),(14.5,10.0),(14.75,10.15),(20.1,10.15)],60,'M_basalte',flip=True);b.lathe([(14.44,9.7),(14.36,9.76),(14.36,9.9),(14.46,9.96)],60,'M_or',flip=True)
    for i in range(36):
        a=TAU*(i+.5)/36;b.lathe([(.2,0),(.1,.12),(.17,.45),(.09,.8),(.16,.95)],6,'M_basalte',lambda p,a=a:(p[0]+14.85*math.sin(a),p[1]+14.85*math.cos(a),p[2]+10.12))
    b.tube([(14.85*math.sin(t),14.85*math.cos(t),11.12) for t in [math.radians(q) for q in range(20,357,6)]],.13,'M_or',6)
    bro={3:.42,8:.6}
    for i,a in enumerate(CA):
        n=8;lim=bro.get(i,1.)
        def xr(p,a=a):
            t=p[1]/16.;f=t*math.pi/2;q=5.2+(rc-5.2)*math.cos(f);z=10.1+8.6*math.sin(f);nr,nz=-math.cos(f),-math.sin(f);k=q+nr*p[2];return(k*math.sin(a)+p[0]*math.cos(a),k*math.cos(a)-p[0]*math.sin(a),z+nz*p[2])
        for j in range(n):
            if (j+.5)/n>lim:continue
            w=1.05-.45*j/n;b.block(0,16*(j+.5)/n,w,16/n-.03,1.0-.3*j/n,'M_basalte',xr,bev=.08,jit=.02,front=.45-.1*j/n,tint=r.uniform(.9,1.15),rough=.03,noback=True)
    b.tube([(5.2*math.sin(t),5.2*math.cos(t),18.65) for t in [math.radians(q) for q in range(-150,151,12)]],.55,'M_or',8,ell=.75)
    o=b.obj('Salle');bake_ao([o],dist=3.5,rays=36,floor_dirt=.2);export('salle',[o])
    en=[{'pos':gd((20.9*math.sin(d),20.9*math.cos(d),0)),'rotation_y_deg':round(-math.degrees(d)%360,1)} for d in DO];json.dump({'rayon':R,'entrees':en,'note':'poser un couloir a pos avec rotation_y : il part vers l exterieur','colonnes':[gd((x,y,0)) for x,y in cols]},open(OUT+'salle.json','w'),indent=1)
    reset();c=B(1)
    for k in range(3):
        a=DO[[0,2,1][k]]
    ds=sorted(d%TAU for d in DO)
    for i in range(3):
        a=ds[i]+4./R;e=ds[(i+1)%3]-4./R+(TAU if i==2 else 0);c.grid(lambda u,v:S(((a+(e-a)*u)*R,v*14,.05)),14,1,'M_col',1,1,face=lambda A:(-A[0],-A[1],0))
        d=ds[i]
        for sg in(-1,1):
            for e,f in((0,(0,1,2,3)),(.04,(3,2,1,0))):c.add([S((d*R+sg*4+e,z,w)) for z,w in((0,.1),(0,-1.5),(9,-1.5),(9,.1))],[f],'M_col')
    c.lathe([(22,0),(0,0)],24,'M_col')
    for x,y in cols:c.lathe([(1.25,0),(1.2,.8),(.78,1.),(.75,9)],8,'M_col',lambda p:(p[0]+x,p[1]+y,p[2]))
    export('salle_col',[c.obj('Col',smooth=False)])
def edge(x):return 17.6+2.*math.sin(x*.9+1)*.8+1.1*math.sin(x*2.3)-.035*x*x
def corniche():
    reset();b=B(33);r=b.r
    ho=lambda y,s:1 if y>(9.5-7.*math.sin(math.pi*s/ST)**.7) else 2
    tunnel(b,12,ID,hole=ho,ribs=(0,),floor=False)
    xs=[-8.,-6.1,-4.1,-2.35,-.8,.8,2.35,4.1,6.1,8.];top=[]
    for i in range(9):
        y=.0+r.uniform(-.5,0)*0;xm=(xs[i]+xs[i+1])/2
        while True:
            h=r.uniform(1.7,2.4);
            if y+h*.6>edge(xm):break
            z=r.uniform(-.015,.015);e=edge(xm)-y;tilt=0 if e>4 else r.uniform(.0,.05)
            b.block(xm,y+h/2,xs[i+1]-xs[i]-.03,h-.03,.75,'M_basalte',lambda p,z=z,y=y,tilt=tilt:(p[0],p[1],p[2]+z-tilt*(p[1]-y)),bev=.055,jit=.015,chip=.12 if e>4 else .6,front=0,rough=.01,tint=r.uniform(.8,1.12));y+=h
    b.grid(lambda u,v:(-7.9+15.8*u,.0+v*(edge(-7.9+15.8*u)-1.6),-.1),16,1,'M_basalte',15,17,face=lambda A:(0,0,1),tint=.3)
    for sx in(-1,1):b.strip([(sx*.8,15*t/9) for t in range(10)],.11,.02,'M_or',None,tint=.9)
    for i,(c,s,sub) in enumerate((((0,7.5,-4.3),(8.6,9.6,4.1),3),((-2.5,4,-9),(4.6,5.5,5),2),((3.5,10,-7.5),(3.6,4.2,4.2),2),((-5.5,12.8,-3.2),(2.6,3.4,2.8),2),((5.8,3.,-4),(3,4,3.4),2))):b.rock(c,s,'M_falaise',sub,40+i)
    # anneau brise au bord
    for a0,a1 in((-41,38),(148,221)):
        k=max(8,int((a1-a0)/6));pt=[(7.*math.cos(math.radians(a0+(a1-a0)*i/k)),14.2,4.6+7.*math.sin(math.radians(a0+(a1-a0)*i/k))) for i in range(k+1)]
        b.tube(pt,[.62*(1+.05*math.sin(i*2)) for i in range(k+1)],'M_basalte',8,up=(0,1,0));b.tube([(x*.915,y,4.6+(z-4.6)*.915) for x,y,z in pt[1:-1]],.13,'M_or',5,up=(0,1,0))
    rubble(b,16,5,lambda r:(r.choice((-1,1))*r.uniform(3.9,7.2),r.uniform(3,13)),1.3);rubble(b,16,6,lambda r:(r.uniform(-7,7),r.uniform(3,15)),.35)
    for x,y,h in((-6.7,2.2,3.2),(6.8,3.5,1.6)):b.lathe([(1.1,0),(1.05,.4),(.75,.7),(.72,h),(.5,h+.25),(0,h+.05)],12,'M_basalte',lambda p,x=x,y=y,h=h:(p[0]+x,p[1]+y,p[2]+(.35*p[0] if p[2]>h-.1 else 0)))
    o=b.obj('Corniche');bake_ao([o],dist=3.,rays=36);export('corniche',[o])
    reset();c=B(1);n=16
    c.grid(lambda u,v:(-8+16*u,v*(edge(-8+16*u)-.4),0),n,1,'M_col',1,1,face=lambda A:(0,0,1));c.grid(lambda u,v:(-8+16*u,edge(-8+16*u)-.4,-3*v),n,1,'M_col',1,1,face=lambda A:(0,1,0))
    for sg in(-1,1):c.block(sg*4.5,3.5,1.1,7,3.4,'M_col',lambda p:(p[0],p[1],p[2]+3.4),bev=.01,jit=0,chip=0,rough=0);c.lathe([(.8,0),(.8,3)],8,'M_col',lambda p:(p[0]+sg*6.75,p[1]+2.8,p[2]))
    for a in(-20,0,20,160,180,200):c.rock((7*math.cos(math.radians(a)),14.2,4.6+7*math.sin(math.radians(a))),(.8,.8,1.6),'M_col',1,a)
    export('corniche_col',[c.obj('Col',smooth=False)])
    json.dump({'depart_saut':gd((0,edge(0)-1.5,0)),'bord':[gd((x,edge(x),0)) for x in(-6,-3,0,3,6)]},open(OUT+'corniche.json','w'))
if __name__=='__main__':globals()[sys.argv[1]]()
