import sys
from prison2 import *
def throne(b,xf,k):
    """trone de juge, face vers +w ; k = embleme"""
    r=b.r;add=lambda v:xf(v)
    # socle a degres arrondis
    for i,(rr,z0,z1) in enumerate(((4.4,0,1.1),(3.7,1.1,2.1),(3.,2.1,3.0))):b.lathe([(rr+.12,z0),(rr+.12,z0+.1),(rr,z0+.18),(rr,z1-.2),(rr+.14,z1-.12),(rr+.14,z1),(rr*.75,z1)],28,'M_marbre',add,tint=1-.04*i);b.lathe([(rr+.13,z1-.16),(rr+.2,z1-.13),(rr+.2,z1-.03),(rr+.13,z1)],28,'M_or',add)
    Z=3.;bl=lambda *a,**q:b.block(*a,**q);wx=lambda p:xf((p[0],-p[2],p[1]))  # u=x, v=haut, w=vers l'avant(-y local)
    bl(0,Z+.85,2.9,1.7,2.4,'M_marbre',wx,bev=.12,jit=.0,chip=.08,front=1.1,rough=0)
    for sx in(-1,1):
        bl(sx*1.65,Z+1.45,.62,2.9,2.5,'M_marbre',wx,bev=.14,jit=0,chip=.08,front=1.2,rough=0);b.tube([wx((sx*1.65,Z+2.95+.1*math.sin(t*3),-1.2+2.5*t)) for t in(0,.25,.5,.75,1.)],[.26,.3,.3,.32,.2],'M_or',8)
    # dossier en ogive courbe
    n=9;H=8.2
    for i in range(n):
        x=(i-(n-1)/2)*.44;h=H*(1-abs(x/2.6)**2.2*.42)+.0;bl(x,Z+h/2,.42,h,.55,'M_marbre',wx,bev=.09,jit=0,chip=.15,front=-.75+.16*(x/2)**2*2,rough=0,tint=r.uniform(.92,1.05))
    b.tube([wx((x,Z+H*(1-abs(x/2.6)**2.2*.42)+.1,-1.0+.32*(x/2)**2)) for x in np.linspace(-2.1,2.1,13)],.13,'M_or',6)
    c=(0,Z+6.1);f=-.7
    b.tube([wx((c[0]+1.25*math.cos(math.radians(a)),c[1]+1.25*math.sin(math.radians(a)),f)) for a in range(-60,241,15)],.12,'M_or',6)
    g=lambda P,w=.12:b.strip(P,w,.12,'M_or',lambda p:wx((c[0]+p[0],c[1]+p[1],f-.03+p[2])))
    if k==0:  # cloche
        b.lathe([(.62,-.6),(.5,-.35),(.38,.1),(.3,.4),(.12,.55),(0,.56)],12,'M_or',lambda p:wx((c[0]+p[0],c[1]+p[2],f+.0+p[1]*.6)));g([(-.1,-.62),(0,-.8),(.1,-.62)])
    elif k==1:  # branche
        g([(0,-.95),(.05,-.3),(-.04,.3),(0,.95)])
        for s_,y in((1,-.5),(-1,-.2),(1,.1),(-1,.4)):g([(0,y),(s_*.35,y+.18),(s_*.62,y+.5)],.1)
    elif k==2:  # etoile d'orfevre
        for q in range(6):a=q*TAU/6+.2;g([(.25*math.cos(a),.25*math.sin(a)),(.95*math.cos(a),.95*math.sin(a))],.16)
        g([(.42*math.cos(a),.42*math.sin(a)) for a in np.linspace(0,TAU,13)],.1)
    else:  # plume et lignes
        g([(-.6,-.75),(-.1,-.1),(.55,.85)],.16);g([(-.75,-.85),(.2,-.85)],.1);g([(.05,.0),(.5,.15)],.1);g([(.25,.35),(.7,.5)],.1)
def tribunal():
    reset();b=B(51);r=b.r
    # sol en anneaux de marbre
    for i,(r0,r1,n) in enumerate(((4.6,8.6,12),(9.2,13.4,18),(14.,19.,26),(19.6,24.4,32),(25.,29.6,38))):
        o=r.uniform(0,1);Rm=(r0+r1)/2;ww=TAU*Rm/n
        for j in range(n):b.block((j+o)*ww,0,ww-.03,r1-r0-.03,.12,'M_marbre' if (i+j*(i==2))%4!=3 or i!=2 else 'M_basalte',lambda p,Rm=Rm:((Rm-p[1])*math.cos(p[0]/Rm),(Rm-p[1])*math.sin(p[0]/Rm),p[2]),bev=.04,jit=.0,chip=.06,facade=True,front=r.uniform(-.008,.008),rough=.0,tint=r.uniform(.88,1.06))
    b.lathe([(30.2,-.09),(0,-.09)],48,'M_basalte',tint=.35)
    for rr,w,a0,a1 in((8.9,.3,.5,6.2),(13.7,.3,2.0,7.9),(19.3,.3,0,TAU),(24.7,.3,-1.2,4.7)):n=int(rr*(a1-a0)/1.3);b.lathe([(rr+w,-.08),(rr+w*.75,.02),(rr-w*.75,.02),(rr-w,-.08)],n,'M_or',a0=a0,a1=a1)
    b.lathe([(31.2,-1.2),(31.2,-.5),(30.6,-.35),(30.6,.25),(30.3,.38),(29.8,.38),(29.65,.02)],72,'M_marbre');b.lathe([(31.23,-.95),(31.4,-.9),(31.4,-.62),(31.2,-.56)],72,'M_or')
    # cercle de condamnation : disque noir en creux, anneau brise, runes, 4 ancrages
    b.lathe([(4.55,-.02),(4.35,.16),(3.9,.18),(3.7,-.02),(0,-.02)],36,'M_basalte',tint=1.);b.lathe([(4.22,.165),(4.18,.21),(4.05,.21),(4.0,.165)],34,'M_or',a0=.9,a1=TAU+.35)
    for i in range(12):
        a=TAU*i/12;xf=frame((2.9*math.cos(a),2.9*math.sin(a),-.02),(-math.sin(a),math.cos(a),0),(-math.cos(a),-math.sin(a),0),(0,0,1))
        for p in glyph(1.,700+i*3):b.strip(p[::2] if len(p)>4 else p,.09,.03,'M_or',xf)
    for i in range(20):
        a=TAU*(i+.5)/20;xf=frame((11.3*math.cos(a),11.3*math.sin(a),.0),(-math.sin(a),math.cos(a),0),(-math.cos(a),-math.sin(a),0),(0,0,1))
        for p in glyph(1.9,740+i*3):b.strip(p[::2] if len(p)>4 else p,.14,.02,'M_or',xf)
    AN=[]
    for i in range(4):
        a=math.radians(45+90*i);x,y=6.6*math.cos(a),6.6*math.sin(a);b.lathe([(.75,0),(.72,.18),(.5,.3),(.42,.55),(0,.6)],14,'M_fer',lambda p:(p[0]+x,p[1]+y,p[2]));b.tube([(x+.42*math.cos(t)*math.cos(a),y+.42*math.cos(t)*math.sin(a),.72+.42*math.sin(t)) for t in np.linspace(0,TAU,12,endpoint=False)],.11,'M_os',6,closed=True,up=(-math.sin(a),math.cos(a),0));AN.append(gd((x,y,1.1)))
    # trones
    J=[]
    for k,d in enumerate((-51,-17,17,51)):
        a=math.radians(d);h=1.2 if k in(1,2) else 0.;c=(21.8*math.sin(a),21.8*math.cos(a),h);x=(math.cos(a),-math.sin(a),0);y=(math.sin(a),math.cos(a),0);xf=frame(c,x,y,(0,0,1))
        if h:b.lathe([(5.3,0),(5.3,.1),(5.15,.2),(5.15,h-.2),(5.3,h-.1),(5.3,h),(3.5,h)],32,'M_marbre',lambda p:(p[0]+c[0],p[1]+c[1],p[2]))
        throne(b,xf,k);J.append({'juge':['Sonneur','Jardiniere','Orfevre','Greffiere'][k],'assise':gd(xf((0,-.2,4.72))),'sol':gd(xf((0,0,0))),'devant':gd(xf((0,-6.2,-h))),'rotation_y_deg':round(-d,1)})
    # colonnes en couronne, certaines brisees et flottantes
    CO=[]
    for i,d in enumerate((-78,-100,-124,-148,78,100,124,148)):
        a=math.radians(d);x,y=27.8*math.sin(a),27.8*math.cos(a);h=[9.5,12.5,5.,11,12.5,4.2,9.5,12][i]
        if h>9.4:column(b,x,y,h,.9,'M_marbre')
        else:
            b.lathe([(1.6,0),(1.55,.5),(1.3,.7),(1.0,1.1),(.92,h-.5),(.7,h),(.3,h-.2),(0,h-.35)],12,'M_marbre',lambda p:(p[0]+x,p[1]+y,p[2]+(.4*p[0] if p[2]>h-.6 else 0)),wob=.03)
            q=Matrix.Rotation(.35,3,'X')@Matrix.Rotation(-.25,3,'Y');b.lathe([(0,.3),(.4,.1),(.88,.3),(.92,3.2),(1.1,3.5),(1.6,4.2),(1.62,4.6),(0,4.6)],12,'M_marbre',lambda p:tuple(q@Vector(p)+Vector((x*1.05,y*1.05,h+2.4))),wob=.03)
    r2=random.Random(5)
    for i in range(11):
        a=math.radians(r2.uniform(60,300));q=Matrix.Rotation(r2.uniform(0,3),3,'X')@Matrix.Rotation(r2.uniform(0,3),3,'Z');R0=r2.uniform(36,52);z=r2.uniform(-6,16);k=r2.uniform(.8,1.7);L=r2.uniform(2.5,6)
        b.lathe([(0,.2),(.5,0),(.95,.25),(.92,L-.3),(.6,L),(0,L-.3)],10,'M_marbre',lambda p:tuple(q@Vector(p)*k+Vector((R0*math.sin(a),R0*math.cos(a),z))),wob=.05)
    # grand anneau brise
    P0=[(27*math.cos(math.radians(t)),38,15+27*math.sin(math.radians(t))) for t in range(108,391,6)];b.tube(P0,1.7,'M_marbre',10,up=(0,1,0),ell=.8);b.tube([(x*.93,y-1.0,15+(z-15)*.93) for x,y,z in P0[1:-1]],.3,'M_or',6,up=(0,1,0));b.tube([(x*1.06,y-1.0,15+(z-15)*1.06) for x,y,z in P0[1:-1]],.22,'M_or',6,up=(0,1,0))
    for i in range(1,len(P0)-1,3):
        t=math.radians(108+i*6);b.block(0,0,2.1,4.6,4.4,'M_marbre',frame((27*math.cos(t),38,15+27*math.sin(t)),(-math.sin(t),0,math.cos(t)),(math.cos(t),0,math.sin(t)),(0,-1,0)),bev=.25,jit=.05,front=2.0,rough=0,chip=.2)
    for i in range(9):t=math.radians(38+i*7+r2.uniform(-3,3));b.rock((27*math.cos(t)+r2.uniform(-2,2),38+r2.uniform(-3,3),15+27*math.sin(t)+r2.uniform(-2,2)),[r2.uniform(.5,1.8)]*3,'M_marbre',1,i)
    # dessous
    def und(u,v):a=TAU*u;k=(1-v)**.65;q=30.6*k*(1+.16*noise.noise(Vector((math.cos(a)*2,math.sin(a)*2,v*3)))*(v>0));return(q*math.cos(a),q*math.sin(a),-1.2-22*v*(1+.35*noise.noise(Vector((math.cos(a)*3,math.sin(a)*3,v*2+9)))))
    b.grid(und,48,9,'M_falaise',190,30,face=lambda A:(A[0],A[1],-20))
    o=b.obj('Tribunal');bake_ao([o],dist=5.,rays=32,strength=.8,dirt=.1,lo=.25);export('tribunal',[o]);json.dump({'rayon':30,'trones':J,'condamnation':[0,.0,0],'ancres_chaines':AN,'grand_anneau':{'centre':[0,15,-38],'rayon':27},'arrivee':[0,0,26]},open(OUT+'tribunal.json','w'),indent=1)
def champ():
    reset();b=B(61);r=random.Random(8);CR=[(r.uniform(-52,52),r.uniform(-52,52),r.uniform(3,7)) for _ in range(16)]+[(-14,22,14),(26,-20,11),(-34,-28,9)]
    def hz(x,y):
        z=2.6*noise.fractal(Vector((x*.025,y*.025,3)),1.,2.,4)+.5*noise.noise(Vector((x*.15,y*.15,1)))
        for cx,cy,cr in CR:
            d=math.hypot(x-cx,y-cy)/cr*(1+.12*noise.noise(Vector((x*.2,y*.2,cr))))
            if d<1.9:z+=cr*.2*((d*d-1) if d<1 else math.exp(-((d-1)*3.2)**2)*.35*1.0 if d>1 else 0)+(cr*.07*math.exp(-((d-1)*4)**2) if d<1 else 0)
        e=max(0,max(abs(x),abs(y))-50)/10;return z-e*e*7
    N=72;b.grid(lambda u,v:(lambda x,y:(x,y,hz(x,y)))((u-.5)*120,(v-.5)*120),N,N,'M_basalte',120,120,face=lambda A:(0,0,1),tint=1.15)
    def pt(x,y):return Vector((x,y,hz(x,y)))
    for i in range(46):
        cl=r.choice(((-6,4),(12,14),(-22,-8),(20,-32),(4,-18),(30,24)));x,y=cl[0]+r.gauss(0,8),cl[1]+r.gauss(0,8)
        if abs(x)>54 or abs(y)>54:continue
        L=r.uniform(3.2,4.6);d=Vector((r.gauss(0,.28),r.gauss(0,.28),1)).normalized();p=pt(x,y)-d*.4;up=i%5!=0;q=d.to_track_quat('Z','Y').to_matrix();T=lambda v:tuple(q@Vector(v)+p)
        b.tube([T((0,0,0)),T((0,0,L*(1 if up else .6)))],[.055,.045],'M_fer',5)
        if up:b.lathe([(.05,L-.1),(.11,L+.05),(.06,L+.18),(.2,L+.42),(.12,L+.9),(0,L+1.35)],4,'M_or',lambda v:T((v[0],v[1]*.35,v[2])))
        if up and i%4==0:b.grid(lambda u,v:T((.06+1.05*u+.12*math.sin(v*5),.16*math.sin(u*6+v*3),L-.35-2.1*v*(1-.35*u*abs(math.sin(i+u*3))))),4,6,'M_tissu',1,2);b.grid(lambda u,v:T((.06+1.05*u+.12*math.sin(v*5),.16*math.sin(u*6+v*3)-.01,L-.35-2.1*v*(1-.35*u*abs(math.sin(i+u*3))))),4,6,'M_tissu',1,2,flip=True)
    for i in range(20):
        x,y=r.uniform(-45,45)*.8,r.uniform(-45,45)*.8;p=pt(x,y)+Vector((0,0,.25));d=Vector((r.gauss(0,.6),r.gauss(0,.6),1)).normalized();q=d.to_track_quat('Z','Y').to_matrix();T=lambda v:tuple(q@Vector(v)+p);k=r.uniform(.9,1.2)
        b.lathe([(.95*k,-.06),(.98*k,0),(.9*k,.06),(.86*k,.03),(.4*k,.16),(.34*k,.26),(.2*k,.32),(0,.33)],16,'M_or',T,wob=.012,a1=TAU if i%3 else 4.6);b.lathe([(0,-.02),(.95*k,-.06)],16,'M_fer',T,flip=True,a1=TAU if i%3 else 4.6)
    for i in range(34):x,y=r.uniform(-54,54),r.uniform(-54,54);k=r.uniform(.4,2.6)**1.2;b.rock(tuple(pt(x,y)+Vector((0,0,k*.15))),(k*1.2,k,k*.8),'M_basalte',2 if k>1.4 else 1,i,tint=1.1)
    # vestige d'anneau
    b.tube([(-14+13*math.cos(math.radians(t)),26,-1+hz(-14,26)+13*math.sin(math.radians(t))) for t in range(-8,140,8)],1.1,'M_marbre',8,up=(0,1,0),ell=.8)
    o=b.obj('Champ');bake_ao([o],dist=4,rays=28,strength=.85,dirt=.2);export('champ',[o]);json.dump({'sol_centre':gd(pt(0,0)),'hauteurs_z':[gd(pt(0,y)) for y in range(-40,41,10)],'grille':{'pas':5,'x0':-50,'z0':-50,'y':[[round(hz(-50+5*i,-(-50+5*j)),2) for i in range(21)] for j in range(21)]}},open(OUT+'champ.json','w'))
def geole():
    reset();b=B(71);r=b.r;R0=200;g=math.radians(27);A0,A1=math.pi/2+g,math.pi/2+TAU-g
    pf=[(-13,-9),(-9,-16),(6,-17),(14,-8),(15,6),(10,9),(9,15),(2,20),(-8,17),(-10,8),(-14,6)]
    def ring(u,v):
        a=A0+(A1-A0)*u;i=v*len(pf);j=int(i)%len(pf);f=i-int(i);p,q=pf[j],pf[(j+1)%len(pf)];x=p[0]+(q[0]-p[0])*f;z=p[1]+(q[1]-p[1])*f;e=min(u,1-u);k=1-max(0,.012-e)/.012*.5*(1+math.sin(j*2.4));w=1+.05*noise.noise(Vector((a*14,j,0)))
        a+= (0 if e>.004 else (1 if u<.5 else -1)*-.05*noise.noise(Vector((j*1.7,u*3,4))));return((R0+x*w*k)*math.cos(a),(R0+x*w*k)*math.sin(a),z*w*k)
    b.grid(ring,116,11,'M_basalte',1100,110,face=lambda A:Vector((A[0],A[1],0)).normalized()*0+Vector((0,0,1)) if A[2]>10 else ((A[0],A[1],0) if math.hypot(A[0],A[1])>R0 else (-A[0],-A[1],-5)))
    for u in(0,1):
        pts=[ring(u,j/11) for j in range(11)];c=sum(map(Vector,pts),Vector())/11;b.add(pts+[tuple(c)],[((j+1)%11,j,11) if u==0 else (j,(j+1)%11,11) for j in range(11)],'M_basalte',tint=.6)
    n=52
    for i in range(n):  # contreforts
        a=A0+(A1-A0)*(i+.5)/n;F=lambda s,h:frame(((R0+s)*math.cos(a),(R0+s)*math.sin(a),h),(-math.sin(a),math.cos(a),0),(0,0,1),(math.cos(a),math.sin(a),0))
        b.block(0,0,4.2,30,7,'M_basalte',F(17,-4),bev=.8,jit=.5,rough=.3,noback=True);b.block(0,0,3.4,26,5,'M_basalte',lambda p:F(-15,-3)((-p[0],p[1],-p[2])),bev=.8,jit=.5,rough=.3,noback=True)
        for h in(-6,1,): 
            for q in(-1.6,1.6):b.lathe([(1.1,0),(0,.05)],6,'M_lumiere',lambda p:F(15.6,h)((p[0]+q*2.4+3.4*0,p[1]*1.7,p[2]))) if i%3 else None
    b.tube([((R0+15.8)*math.cos(a),(R0+15.8)*math.sin(a),7) for a in np.linspace(A0+.03,A1-.03,90)],1.1,'M_or',5);b.tube([((R0+2)*math.cos(a),(R0+2)*math.sin(a),20.4) for a in np.linspace(A0+.05,A1-.05,90)],1.0,'M_or',5)
    for i in range(13):  # tours et geoles suspendues
        a=A0+(A1-A0)*(i+.5)/13;big=i in(3,6,9);H=(95 if big else r.uniform(38,62));w=13 if big else r.uniform(6.5,9);X=lambda p:((R0+p[0])*math.cos(a)-p[1]*math.sin(a),(R0+p[0])*math.sin(a)+p[1]*math.cos(a),p[2])
        b.lathe([(w*1.25,5),(w*1.2,16),(w,20),(w*.92,H*.55),(w*1.18,H*.6),(w*1.2,H*.66),(w*.8,H*.68),(w*.7,H*.84),(w*.88,H*.87),(w*.95,H*.93),(w*.6,H*.94),(0,H*.92)],12,'M_basalte',X,wob=w*.03);rt=r.uniform(0,6);b.tube([X((0,w*1.15*math.cos(math.radians(t)),H*.94+w*.95+w*1.15*math.sin(math.radians(t)))) for t in range(int(rt*60),int(rt*60)+290,22)],[w*.17]*14,'M_or',5,up=(math.cos(a),math.sin(a),0));b.lathe([(w*1.2,H*.61),(w*1.3,H*.62),(w*1.3,H*.65),(w*1.2,H*.66)],14,'M_or',X);b.lathe([(w*.72,H*.83),(w*.93,H*.85),(w*.93,H*.87),(w*.7,H*.88)],12,'M_or',X)
        b.lathe([(0,-H*.75),(w*.15,-H*.6),(w*.55,-H*.4),(w*.9,-H*.3),(w*1.1,-14),(w*1.1,-5)],10,'M_basalte',X,wob=w*.05)
        for q in range(8):
            t=TAU*q/8
            for h in(H*.35,H*.76):s_=w*(.96 if h<H*.5 else .77);b.lathe([(.9,0),(0,.05)],6,'M_lumiere',lambda p:X((s_*math.cos(t)-p[0]*math.sin(t)+p[2]*math.cos(t),s_*math.sin(t)+p[0]*math.cos(t)+p[2]*math.sin(t),h+p[1]*2.2)))
    # chaines tendues sur la breche + vers le coeur
    def ch(P,Q,k,sag):
        P,Q=Vector(P),Vector(Q);n=int((Q-P).length/(k*3.1));pr=P
        for i in range(n):
            t=(i+.5)/n;c=P.lerp(Q,t)-Vector((0,0,sag*4*t*(1-t)));d=(P.lerp(Q,t+.02)-Vector((0,0,sag*4*(t+.02)*(1-t-.02)))-c).normalized();s_=d.cross(Vector((0,0,1))).normalized();u=s_.cross(d) if i%2 else s_
            b.tube([tuple(c+d*k*2.05*math.cos(q)+u*k*1.15*math.sin(q)) for q in np.linspace(0,TAU,8,endpoint=False)],k*.36,'M_os',4,closed=True,up=tuple(d.cross(u)))
    e=lambda a,s,z:((R0+s)*math.cos(a),(R0+s)*math.sin(a),z)
    ch(e(A0-.0,10,4),e(math.pi/2+.13,14,-18),3.2,4);ch(e(A1,8,2),e(math.pi/2-.16,0,14),3.2,3);ch(e(A0,-8,-6),e(math.pi/2+.05,-22,-26),2.6,6)
    ce=[]
    for q in(20,140,260):a=math.radians(q);ch(e(a,-15,0),(34*math.cos(a),34*math.sin(a),6),3.6,16)
    b.lathe([(0,-52),(6,-38),(20,-20),(30,-9),(33,0),(33,10),(29,14),(29,22),(25,33),(16,42),(6,47),(0,48)],22,'M_basalte',wob=.8);b.lathe([(33,2),(35,3),(35,8),(33,9)],26,'M_or');b.lathe([(29,20),(30.5,21),(30.5,23),(28.5,24)],26,'M_or')
    for i in range(9):
        a=TAU*i/9;b.block(0,0,5,44,6,'M_basalte',frame((33*math.cos(a),33*math.sin(a),6),(-math.sin(a),math.cos(a),0),(-.18*math.cos(a),-.18*math.sin(a),1),(math.cos(a),math.sin(a),0)),bev=1.,jit=.6,rough=.4,front=2.5)
    r3=random.Random(3)
    for i in range(34):a=math.pi/2+r3.uniform(-g,g);k=r3.uniform(1.5,9)*(1-.5*abs(a-math.pi/2)/g*0);b.rock(e(a,r3.gauss(0,16),r3.gauss(0,14)),(k*1.3,k,k),'M_basalte',1 if k<6 else 2,i)
    b.L=[(l[0]/10,l[1]/10,None if l[2] is None else l[2]/10) for l in b.L];o=b.obj('Geole_ext',45);bake_ao([o],dist=30,rays=24,strength=.8,lo=.3,dirt=.12);export('geole_ext',[o])
if __name__=='__main__':globals()[sys.argv[1]]()
