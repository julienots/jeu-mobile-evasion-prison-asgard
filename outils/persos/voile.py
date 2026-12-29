# Étoffe et crinière du héros : cape et pagne drapés par simulation (PBD numpy), plis fins cuits en normales, mèches de cheveux.
# python3 voile.py [sim|tex|mesh] ; remplace le seul maillage « voile » de vrai.glb. Le corps ne bouge pas.
import bpy, sys, os, json, math, numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import map_coordinates, gaussian_filter, zoom
from PIL import Image
PV='/opt/tk/pv/'; OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/chars/'; TMP='/tmp/claude-0/s/964121020925/scratchpad/d/'; PHC='/opt/tk/phc/'
rng=np.random.default_rng(23)
bpy.ops.wm.open_mainfile(filepath=PV+'vrai.blend'); arm=bpy.data.objects['Armature']; O=bpy.data.objects['vrai']; VO=bpy.data.objects['voile']
nv=len(O.data.vertices); BV=np.empty(nv*3); O.data.vertices.foreach_get('co',BV); BV=BV.reshape(-1,3); BN=np.empty(nv*3); O.data.vertices.foreach_get('normal',BN); BN=BN.reshape(-1,3); KD=cKDTree(BV)
gi={g.name:g.index for g in O.vertex_groups}; HW=np.zeros(nv)
for v in O.data.vertices:
    for g in v.groups:
        if g.group==gi['Head']: HW[v.index]=g.weight
ss=lambda a,b,x: (lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def bruit(n,m,cell,seed,octv=4):
    """bruit fractal n x m, cellule en pixels (y,x)"""
    q=np.random.default_rng(seed); out=np.zeros((n,m)); amp=1.; tot=0
    for o in range(octv):
        a,b=max(2,int(n/cell[0])+3),max(2,int(m/cell[1])+3); g=q.random((a,b)); y=np.linspace(0,min(a-2,n/cell[0]),n); x=np.linspace(0,min(b-2,m/cell[1]),m); Y,X=np.meshgrid(y,x,indexing='ij'); out+=amp*map_coordinates(g,[Y,X],order=1,mode='nearest'); tot+=amp; amp*=.55; cell=(max(1,cell[0]/2),max(1,cell[1]/2))
    return out/tot
# ---------- tissu
def drape(P,pin,Lh,Lv,ferme,pas=520,it=14,marge=.012,vent=0.):
    """P (r,c,3) ; pin masque ; longueurs au repos horizontales (r,c-1 ou c) et verticales (r-1,c)"""
    r,c,_=P.shape; X=P.copy(); V=np.zeros_like(X); w=np.where(pin,0.,1.)
    def lien(ia,ib,L,k):
        A=X[ia];B=X[ib]; d=B-A; l=np.linalg.norm(d,axis=-1)+1e-9; wa=w[ia];wb=w[ib]; s=(k*(l-L)/l/np.maximum(wa+wb,1e-9))[...,None]*d; X[ia]=A+s*wa[...,None]; X[ib]=B-s*wb[...,None]
    J=np.arange(c)
    def paires(e):  # (cols a, cols b) sans conflit
        L=[]
        if ferme:
            for k in range(e+1): a=J[(J//e)%2==0][:] if k==0 else J[(J//e)%2==1]; L.append((a,(a+e)%c)); 
            return L[:2]
        for k in (0,1): a=J[:c-e]; a=a[(a//e)%2==k]; L.append((a,a+e))
        return L
    Ld=lambda a,b,i: None
    for n in range(pas):
        dt=1/60.; V*=.985; V[...,2]-=9.8*dt; V[...,1]+=vent*dt*math.sin(n*.05); X0=X.copy(); X+=V*dt*w[...,None]
        for _ in range(it):
            for a,b in paires(1): lien(np.ix_(range(r),a),np.ix_(range(r),b),Lh[:,a],1.)
            for k in (0,1): R=np.arange(k,r-1,2); lien(np.ix_(R,J),np.ix_(R+1,J),Lv[R],1.)
            for a,b in paires(1):
                for k in (0,1):
                    R=np.arange(k,r-1,2); D=np.sqrt(Lh[R][:,a]**2+Lv[R][:,a]**2); lien(np.ix_(R,a),np.ix_(R+1,b),D,.35); lien(np.ix_(R,b),np.ix_(R+1,a),D,.35)
            for a,b in paires(3): lien(np.ix_(range(r),a),np.ix_(range(r),b),Lh[:,a]*3,.05)
            for k in (0,1): R=np.arange(r-3); R=R[(R//3)%2==k]; lien(np.ix_(R,J),np.ix_(R+3,J),Lv[R]*3,.05)
        cum=np.concatenate([np.zeros((1,c)),np.cumsum(Lv,0)])[...,None]; dd=X-P[:1]; l=np.linalg.norm(dd,axis=-1,keepdims=True); X=np.where(l>cum*1.0,P[:1]+dd*cum/np.maximum(l,1e-9),X)   # longe : pas d'étirement sous le poids
        if n%2==0 or n>pas-20:
            d,i=KD.query(X.reshape(-1,3),workers=1); q=X.reshape(-1,3); h=((q-BV[i])*BN[i]).sum(1); m=(h<marge)&(d<.09); q=q+np.where(m,marge-h,0)[:,None]*BN[i]; q=np.where(w.reshape(-1,1)>0,q,X.reshape(-1,3)); X=q.reshape(X.shape)
        V=(X-X0)/dt; X=np.where(w[...,None]>0,X,P); sp=np.linalg.norm(V,axis=-1,keepdims=True); V*=np.minimum(1,3./np.maximum(sp,1e-6))
    return X
def sim():
    # pagne : anneau froncé sous la ceinture
    def jupe(L,rx,ry,plein,seed,r,c,m):
        a=np.arange(c)/c*2*np.pi; ca,sa=np.cos(a),np.sin(a); per=np.pi*2*math.sqrt((rx*rx+ry*ry)/2); tt=np.linspace(0,1,r); P=np.zeros((r,c,3)); ph=np.random.default_rng(seed).uniform(0,6)
        for i in range(r): rr=1+.42*tt[i]+(.02+.20*tt[i])*np.cos(a*13+ph+np.sin(a*3)); P[i]=np.stack([ca*rx*rr,.030+sa*ry*rr,np.full(c,1.024)-tt[i]*L*.97],1)
        pin=np.zeros((r,c),bool); pin[0]=True; Lh=np.repeat((per*(1.02+plein*tt)/c)[:,None],c,1); Lv=np.full((r-1,c),L/(r-1)); return drape(P,pin,Lh,Lv,True,pas=360,marge=m)
    J1=jupe(.66,.160,.124,1.25,3,44,144,.012); J2=jupe(.36,.171,.135,1.0,8,26,120,.030)
    global KD,BV,BN; s0=(BV,BN,KD); nj=[normales(J,True)[0] for J in (J1,J2)]; nj=[n*np.sign((n*(J-np.array([0,.03,0]))*[1,1,0]).sum()) for n,J in zip(nj,(J1,J2))]; BV=np.vstack([BV,J1.reshape(-1,3),J2.reshape(-1,3)]); BN=np.vstack([BN]+[n.reshape(-1,3) for n in nj]); KD=cKDTree(BV)
    # cape : froncée sur les épaules, ourlet large
    r,c=84,96; u=np.linspace(-1,1,c); t=np.linspace(0,1,r); LONG=1.27; W=.80+.42*t**1.1
    x0=u*.245; top=np.stack([x0,.075+.100*np.cos(u*1.25)+.010*np.cos(u*24),1.512-.030*u**2],1); P=np.zeros((r,c,3))
    for i in range(r): P[i]=np.stack([x0*(1+.62*t[i]),top[:,1]+.10*t[i]+.030*np.cos(u*24+.6*np.sin(u*5))*(.35+t[i])+.004*rng.normal(size=c),top[:,2]-t[i]*LONG*.98],1)
    pin=np.zeros((r,c),bool); pin[0]=True; Lh=np.repeat((W/(c-1))[:,None],c,1); Lv=np.full((r-1,c),LONG/(r-1)); C=drape(P,pin,Lh,Lv,False,vent=1.2); BV,BN,KD=s0
    np.savez(TMP+'drape.npz',C=C,J1=J1,J2=J2); print('drape',C.min((0,1)),C.max((0,1)),J1.min((0,1)),J1.max((0,1)))
# ---------- repères
def normales(X,ferme):
    du=np.gradient(X,axis=1) if not ferme else (np.roll(X,-1,1)-np.roll(X,1,1))/2; dv=np.gradient(X,axis=0); N=np.cross(du,dv); return N/np.linalg.norm(N,axis=-1,keepdims=True),du,dv
def ech(X,y,x,ferme,o=3):
    """échantillonne la grille aux coordonnées 0..1 (tableaux)"""
    r,c=X.shape[:2]; Y=y*(r-1)
    if ferme: X=np.concatenate([X[:,-6:],X,X[:,:7]],1); XX=x*c+6
    else: XX=x*(c-1)
    return np.stack([map_coordinates(X[...,k],[Y,XX],order=o,mode='nearest') for k in range(X.shape[2])],-1)
GR={'C':(26,36,False),'J1':(9,54,True),'J2':(6,42,True)}
def basse(X,n):
    r,c,f=GR[n]; y=np.linspace(0,1,r+1); x=np.linspace(0,1,c+1); Y,XX=np.meshgrid(y,x,indexing='ij'); S=X
    k=1.0; S=gaussian_filter(X,(k,k,0),mode=('nearest','wrap' if f else 'nearest','nearest')); return ech(S,Y,XX,f),Y,XX
def cuit(X,n,H,W,micro):
    """normales tangentes et creux de la grande maille vus depuis la petite, + hauteur fine micro (m)"""
    f=GR[n][2]; y=(np.arange(H)+.5)/H; x=(np.arange(W)+.5)/W; Y,XX=np.meshgrid(y,x,indexing='ij')
    A=ech(X,Y,XX,f,3).astype(np.float32); L,_,_=basse(X,n); r,c=L.shape[:2]
    nl,du,dv=normales(L,False)
    if f: nl[:,0]=nl[:,-1]=(nl[:,0]+nl[:,-1])/2; du[:,0]=du[:,-1]=(du[:,0]+du[:,-1])/2
    lin=lambda G: np.stack([map_coordinates(G[...,k],[Y*(r-1),XX*(c-1)],order=1,mode='nearest') for k in range(3)],-1)
    N=lin(nl); N/=np.linalg.norm(N,axis=-1,keepdims=True); T=lin(du); T-=N*(T*N).sum(-1,keepdims=True); T/=np.linalg.norm(T,axis=-1,keepdims=True); B=np.cross(N,T)
    N=-N; B=-B if False else B
    dA_u=np.gradient(A,axis=1); dA_v=np.gradient(A,axis=0); lu=np.linalg.norm(dA_u,axis=-1); lv=np.linalg.norm(dA_v,axis=-1); n0=-np.cross(dA_u,dA_v); n0/=np.linalg.norm(n0,axis=-1,keepdims=True)
    gu=np.gradient(micro,axis=1)/np.maximum(lu,2e-4); gv=np.gradient(micro,axis=0)/np.maximum(lv,2e-4); nh=n0-dA_u/lu[...,None]*gu[...,None]-dA_v/lv[...,None]*gv[...,None]; nh/=np.linalg.norm(nh,axis=-1,keepdims=True)
    D=dA_v-N*(dA_v*N).sum(-1,keepdims=True); D/=np.linalg.norm(D,axis=-1,keepdims=True)
    tx=(nh*T).sum(-1); ty=(nh*D).sum(-1); tz=(nh*N).sum(-1)   # x vers +u, y vers le bas de l'étoffe
    s=(W*.035,); As=np.stack([gaussian_filter(A[...,k],(H*.02,W*.030),mode=('nearest','wrap' if f else 'nearest')) for k in range(3)],-1); cr=((A-As)*N).sum(-1)
    return tx,ty,np.maximum(tz,.15),cr
def etoffe(X,n,H,W,seed,fentes,frange,hem=.0):
    q=np.random.default_rng(seed); y=(np.arange(H)+.5)/H; x=(np.arange(W)+.5)/W; Y,XX=np.meshgrid(y,x,indexing='ij'); per=GR[n][2]
    pl=bruit(H,W,(H/9,W/14),seed,5); fr=bruit(H,W,(H/40,W/30),seed+1,3); mic=pl*.004+fr*.0022+bruit(H,W,(H/90,W/9),seed+2,3)*.0018
    tx,ty,tz,cr=cuit(X,n,H,W,mic)
    # bord déchiré : chaque fil de chaîne a sa longueur, fentes en V, trous rongés
    b1=np.interp(x,np.linspace(0,1,15),q.random(15)); 
    if per: b1=np.interp(x,np.linspace(0,1,15),np.r_[(z:=q.random(14)),z[0]])
    b2=gaussian_filter(q.random(W),W*.010,mode='wrap'); b2=(b2-b2.min())/(np.ptp(b2)+1e-9); fil=gaussian_filter(q.random(W),.9,mode='wrap'); fil=(fil-fil.min())/np.ptp(fil)
    bord=1-hem-.10*b1-.07*b2-frange*fil**3; base=1-hem-.10*b1-.07*b2-frange*.62
    d=(bord[None]-Y)*H   # px au-dessus du bord
    alpha=ss(-1.2,1.2,d); fr_=ss(0.,H*.07,(base[None]-Y)*H)   # 0 dans la frange
    if not per:
        cote=np.minimum(XX,1-XX)*W; lim=W*(.004+.016*bruit(H,W,(H/50,W),seed+5,3)); alpha*=ss(-1,1,cote-lim); fr_=np.minimum(fr_,ss(0,W*.03,cote-lim))
    for (xc,haut,larg) in fentes:   # déchirures sinueuses, bords rongés fil à fil
        p=gaussian_filter(q.normal(size=H),H*.045); p=(p-p[int(haut*H)])/(np.abs(p).max()+1e-9)*larg*q.uniform(.5,1.1); p2=gaussian_filter(q.normal(size=H),H*.012); p2/=np.abs(p2).max(); p3=gaussian_filter(q.normal(size=(H,2)),(2.2,0)); p3/=np.abs(p3).max()
        s_=np.clip((y-haut)/(1-haut),0,1); hw=larg*.62*s_**q.uniform(.55,1.1)*(1+.45*p2)+(s_>0)*.0016; dx=XX-(xc+p)[:,None]
        if per: dx=(dx+.5)%1-.5
        hw2=np.where(dx<0,(hw+.004*p3[:,0]*(s_>0))[:,None],(hw+.004*p3[:,1]*(s_>0))[:,None]); e=(np.abs(dx)-hw2)*W; ici=(s_>0)[:,None]; alpha*=np.where(ici,ss(-1.,1.,e),1.); fr_=np.minimum(fr_,np.where(ici,ss(0,W*.022,e),1.))
    trous=np.zeros((H,W)); 
    for _ in range(6 if n=='C' else 4):
        cx,cy=q.uniform(.08,.92),q.uniform(.35,.85); rr=q.uniform(.008,.020); e=np.hypot((XX-cx)*W/H*1.,(Y-cy)*.62)/rr+ (bruit(H,W,(H/60,W/60),int(q.integers(1e6)),3)-.5)*2.2; alpha*=ss(.92,1.05,e); fr_=np.minimum(fr_,ss(.9,1.9,e))
    # la trame se clairseme près des bords : fils écartés
    fx=.5+.5*np.sin(XX*W*2*np.pi/6.); fy=.5+.5*np.sin(Y*H*2*np.pi/6.); clair=np.maximum(fx,fy*ss(.15,.6,fr_)); alpha*=np.where(clair>1-ss(0,.35,fr_)*1.0-.42,1,.0)
    # couleur : brun fumé, usure claire sur les crêtes, poussière d'os au bas, taches
    lin=np.array(Image.open(PHC+'rough_linen_h.jpg').convert('L').resize((1024,1024))).astype(float)/255; lt=np.tile(lin,(H//1024+1,W//1024+1))[:H,:W]
    crn=np.clip(cr/np.percentile(np.abs(cr),95),-1.3,1.3); t1=bruit(H,W,(H/6,W/5),seed+7,5); t2=bruit(H,W,(H/26,W/18),seed+8,4); st=bruit(H,W,(H/5,W/60),seed+9,3)
    c0=np.array([.265,.215,.180]); c1=np.array([.390,.335,.285]); c2=np.array([.155,.128,.112]); k=ss(.32,.68,t1*.6+t2*.4)[...,None]; C=c0*(1-k)+c1*k*.55+c0*k*.45
    C=C*(1-.55*ss(.52,.72,t2*.5+st*.5)[...,None])+c2*.55*ss(.52,.72,t2*.5+st*.5)[...,None]
    C*= (1+.36*np.clip(crn,0,1.3)-.42*np.clip(-crn,0,1.3)*-(-1))[...,None] if False else (1+.34*np.clip(crn,0,1.3)-.34*np.clip(-crn,0,1.3))[...,None]
    us=(ss(.35,1.,crn)*ss(.45,.65,t2)*.5+(1-fr_)*.45)[...,None]; C=C*(1-us)+np.array([.54,.475,.395])*us
    bas=(ss(.55,1.,Y)*ss(.40,.66,t2*.5+t1*.5)*.42)[...,None]; C=C*(1-bas)+np.array([.47,.43,.38])*bas
    C*=(.86+.28*lt)[...,None]; ao=np.clip(.80+.22*crn,.35,1)*(1-.35*(1-ss(0,.05,Y)))
    return np.clip(C,.05,.9),alpha,tx,ty,tz,ao
def meches(H=1024,W=1024,N=8):
    w=W//N; C=np.zeros((H,W,3)); A=np.zeros((H,W)); TX=np.zeros((H,W)); AO=np.ones((H,W)); X=np.arange(w); t=(np.arange(H)+.5)/H
    for k in range(N):
        q=np.random.default_rng(100+k); hz=np.full((H,w),-9.); al=np.zeros((H,w)); tx=np.zeros((H,w)); ton=np.zeros((H,w)); dense=k<2; n=[230,190,120,110,95,80,46,26][k]
        for i in range(n):
            a=q.uniform(-1,1); x0=w/2+a*(w*.46 if k<6 else w*.36); fin=q.uniform(.55,1.) if not dense else q.uniform(.86,1.1); if_=q.uniform(0,6.28); tip=w/2+a*w*.40*(1-.80*q.uniform(.6,1.))+q.normal(0,5)
            if dense: tip=w/2+a*w*.47
            s=t/fin; xc=x0+(tip-x0)*np.clip(s,0,1)**1.5+np.sin(t*q.uniform(5,11)+if_)*q.uniform(.8,3.6)*t; ep=q.uniform(1.0,2.3)*np.clip((1-s)*5,0,1)**.6; z=q.random(); tn=q.normal(0,1)
            d=(X[None]-xc[:,None])/np.maximum(ep[:,None],.35); cov=np.clip(1.35-np.abs(d),0,1)*(s<1)[:,None]; m=(cov>.25)&(z+.2*(1-np.minimum(np.abs(d),1))>hz)
            al=np.maximum(al,cov); hz=np.where(m,z,hz); tx=np.where(m,np.clip(d,-1,1),tx); ton=np.where(m,tn,ton)
        prof=np.clip(hz,0,1); x_=slice(k*w,(k+1)*w); br=(1+.22*ton)*(.55+.60*prof); T=t[:,None]
        col=np.array([.235,.185,.150])*(1-ss(.35,1.,T)[...,None])+np.array([.40,.345,.29])*ss(.35,1.,T)[...,None]; gris=(ton>1.35)[...,None]; col=np.where(gris,np.array([.40,.365,.32]),col)
        C[:,x_]=np.clip(col*br[...,None],.04,.9); A[:,x_]=al; TX[:,x_]=tx*.75; AO[:,x_]=.35+.65*prof
        # marge : la couleur déborde sous l'alpha
    return C,A,TX,np.zeros((H,W)),np.sqrt(1-np.clip(TX,-1,1)**2),AO
def deborde(C,A):
    """étale la couleur dans les zones transparentes pour les mipmaps"""
    w=(A>.3).astype(float); o=C*w[...,None]; ww=w.copy(); acc=o.copy(); 
    for s in (2,6,20,60):
        g=gaussian_filter(w,s); q=np.stack([gaussian_filter(o[...,k],s) for k in range(3)],-1); m=(ww<.02)&(g>1e-4); acc[m]=(q/np.maximum(g,1e-6)[...,None])[m]; ww=np.where(m,1,ww)
    return np.where((A>.3)[...,None],C,np.where((ww>.02)[...,None],acc,C.mean((0,1))))
def tex():
    Z=np.load(TMP+'drape.npz'); S=2048; D=np.zeros((S,S,4)); M=np.zeros((S,S,3))
    def pose(y,x,R):
        C,A,tx,ty,tz,ao=R; H,W=A.shape; A=np.clip(A,0,1); C=deborde(C,A); nz=np.sqrt(tx**2+ty**2+tz**2); D[y:y+H,x:x+W]=np.dstack([C,A]); M[y:y+H,x:x+W]=np.dstack([tx/nz*.5+.5,ty/nz*.5+.5,ao])
    F=[(.13,.60,.030),(.27,.74,.022),(.41,.52,.026),(.56,.70,.034),(.66,.80,.02),(.79,.57,.030),(.90,.72,.025)]
    pose(0,0,etoffe(Z['C'],'C',2048,1024,31,F,.050))
    # angle 0 = +x (gauche), .25 = dos, .75 = devant ; ouvert sur les cuisses
    pose(0,1024,etoffe(Z['J1'],'J1',640,1024,41,[(.0,.40,.050),(.5,.36,.055),(.655,.30,.034),(.845,.34,.036),(.12,.55,.03),(.25,.70,.03),(.38,.58,.03),(.75,.72,.02)],.080))
    pose(640,1024,etoffe(Z['J2'],'J2',384,1024,51,[(.06,.5,.03),(.18,.62,.03),(.30,.45,.03),(.44,.55,.03),(.57,.45,.03),(.68,.60,.025),(.82,.55,.03),(.93,.48,.03)],.11))
    pose(1024,1024,meches())
    Image.fromarray((np.clip(D,0,1)*255).astype(np.uint8),'RGBA').save(OUT+'voile_d.png'); Image.fromarray((np.clip(M,0,1)*255).astype(np.uint8)).save(OUT+'voile_c.png'); print('tex ok')
# ---------- maillage
def mesh():
    Z=np.load(TMP+'drape.npz'); VV=[];FF=[];UU=[];CC=[];WW={}
    def som(p,uv,col,w):
        j=len(VV); VV.append(p); UU.append(uv); CC.append(col); s=sum(w.values()) or 1
        for b,x in w.items():
            if x/s>.004: WW.setdefault(b,{})[j]=x/s
        return j
    def wc(t): a=max(0,1-t*1.9); b=max(0,1-abs(t-.42)*2.4); c=max(0,(t-.45)*1.8); return {'spine_03':a,'spine_01':b,'pelvis':c}
    def nappe(X,n,ou,groupe,poids):
        P,Y,XX=basse(X,n); r,c=P.shape[:2]; ux,uy,uw,uh=ou; id=np.empty((r,c),int)
        for i in range(r):
            for j in range(c): id[i,j]=som(P[i,j],(ux+XX[i,j]*uw,1-(uy+Y[i,j]*uh)),(groupe,XX[i,j],Y[i,j],.5),poids(P[i,j],Y[i,j]))
        for i in range(r-1):
            for j in range(c-1): FF.append((id[i,j],id[i,j+1],id[i+1,j+1],id[i+1,j]))
    e=.5/2048; nappe(Z['C'],'C',(e,e,.5-2*e,1-2*e),0.,lambda p,t:wc(t))
    def wj(p,t): s_=.5+.5*np.clip(p[0]/.20*1.8,-1,1); k=min(.72,t*1.15); return {'pelvis':1-k,'thigh_l':k*s_,'thigh_r':k*(1-s_)}
    nappe(Z['J1'],'J1',(.5+e,e,.5-2*e,632/2048),1.,wj); nappe(Z['J2'],'J2',(.5+e,640/2048+e,.5-2*e,374/2048),1.,lambda p,t:wj(p,t*.6))
    # col roulé : bourrelet d'étoffe qui couvre l'attache et se perd sur les épaules
    n=30; m=9; u=np.linspace(-1.06,1.06,n); L=np.stack([u*.262,.066+.098*np.cos(u*1.28),1.520-.040*u**2+.006*np.sin(u*9)],1); T=np.gradient(L,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); id=np.empty((n,m),int)
    for i in range(n):
        f=(1-abs(u[i]/1.06)**5); R0=(.012+.022*f)*(1+.16*math.sin(u[i]*13+1)); a_=np.cross(T[i],[0,0,1.]); a_/=np.linalg.norm(a_); b_=np.cross(a_,T[i])
        for k in range(m):
            q=2*math.pi*k/(m-1)+u[i]*2.2; rr=R0*(1+.14*math.cos(3*q+u[i]*8)); p=L[i]+a_*math.cos(q)*rr*1.05+b_*math.sin(q)*rr*1.15; id[i,k]=som(p,(.03+.44*(i/(n-1)),1-(.02+.10*k/(m-1))),(0.,.5+.4*u[i],0.,.5),{'spine_03':1.-.35*abs(u[i])**3,'clavicle_l' if u[i]>0 else 'clavicle_r':.35*abs(u[i])**3})
    for i in range(n-1):
        for k in range(m-1): FF.append((id[i,k],id[i+1,k],id[i+1,k+1],id[i,k+1]))
    # crinière
    H=np.array(arm.data.bones['Head'].head_local); r=BV-H; top=r[HW>.9][:,2]; hd=(HW>.92); q=np.random.default_rng(12); hz=H[2]; hy=H[1]
    crane=np.where(hd&(r[:,2]>.030)&(np.abs(r[:,0])<.088)&(r[:,1]>-.050)&((BV-H)[:,2]<.21))[0]; crane=crane[q.permutation(len(crane))]
    # calotte : le cuir chevelu disparaît sous une couche de cheveux couchés
    ang=np.linspace(-1,1,13); lon=np.linspace(0,1,9); id=np.empty((9,13),int); tete=BV[hd]; tn=BN[hd]; kd=cKDTree(tete); cen=H+np.array([0,.012,.085])
    for i,t in enumerate(lon):
        for j,a in enumerate(ang):
            th=-.50+t*2.23; dr=np.array([math.sin(a*1.45)*1.,0,0]); ph=a*1.42; d=np.array([math.sin(ph),math.cos(ph)*math.sin(th),math.cos(ph)*math.cos(th)]); s=((tete-cen)@d); lat=np.linalg.norm(tete-cen-np.outer(s,d),axis=1); ok=(lat<.026)&(s>0); R=s[ok].max() if ok.any() else .09
            id[i,j]=som(cen+d*(min(R,.135)+.008),(.5+.0625*(.06+.88*(a+1)/2),1-(.5+.5*(.02+.60*t))),(.5,.5+.5*a*.6,0.,q.uniform()),{'Head':1.})
    for i in range(8):
        for j in range(12): FF.append((id[i,j],id[i,j+1],id[i+1,j+1],id[i+1,j]))
    def lock(p,nr,l,larg,ty,ouv,vol,ns=9,lisse=0.):
        side=p[0]; C=[]; d0=nr*.55*vol+np.array([0,.75,.22*vol]); d0/=np.linalg.norm(d0)
        P0=p-nr*.004; P1=p+d0*l*.30+np.array([side*.25,0,0]); P2=p+np.array([side*.75*ouv+q.normal(0,.012),.20*l+.055,-.28*l]); P3=p+np.array([side*1.05*ouv+q.normal(0,.03),.16*l+.060+q.normal(0,.018),-.86*l])
        ph=q.uniform(0,6.28); am=q.uniform(.004,.013); 
        for t in np.linspace(0,1,ns): C.append((1-t)**3*P0+3*t*(1-t)**2*P1+3*t*t*(1-t)*P2+t**3*P3+np.array([math.sin(t*9+ph),math.cos(t*7+ph)*.6,0])*am*t)
        C=np.array(C)
        # au dehors du crâne, du cou et du dos
        for _ in range(3):
            dd,i=KD.query(C[1:]); h=((C[1:]-BV[i])*BN[i]).sum(1); mg=.012+.010*q.random(); C[1:]+=np.where((h<mg)&(dd<.07),mg-h,0)[:,None]*BN[i]
        T=np.gradient(C,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); idc=q.uniform(); u=np.clip(.5+p[0]*4.,0,1); tw=q.normal(0,.5); j0=[]
        ut0=.5+.0625*ty
        for i,t in enumerate(np.linspace(0,1,ns)):
            ext=C[i]-np.array([0,.02,min(C[i][2],hz+.09)]); ext-=T[i]*(ext@T[i]); ext/=np.linalg.norm(ext)+1e-9; w_=np.cross(T[i],ext); a=tw*t; w2=w_*math.cos(a)+ext*math.sin(a); wd=larg*(.55+.55*math.sin(min(1,t*1.6+.15)*math.pi*.62))*(1-.25*t); row=[]
            wt={'Head':max(0,1-t*1.25),'spine_03':min(1,t*1.25)}
            for k in (-1,0,1): row.append(som(C[i]+w2*wd*k*.5+ext*(.0 if k else larg*.16),(ut0+.0625*(.04+.92*(k+1)/2),1-(.5+.5*(.004+.992*t))),(.5,u,t,idc),wt))
            if i:
                for k in (0,1): FF.append((j0[k],j0[k+1],row[k+1],row[k]))
            j0=row
    sel=[]
    for i in crane:
        if all(np.linalg.norm(BV[i]-BV[j])>.0165 for j in sel): sel.append(i)
    print('racines',len(sel)); sel=sorted(sel[:92],key=lambda i:BV[i][1]-BV[i][2]*.6)
    for k,i in enumerate(sel):
        haut=np.clip((r[i][2]-.05)/.12,0,1); l=q.uniform(.50,.74)*(.80+.25*haut); lock(BV[i],BN[i],l,q.uniform(.036,.058),int(q.choice([2,3,4,5])),q.uniform(.7,1.25),.45+.75*haut*q.uniform(.6,1.2))
    for i in sel[::5]: lock(BV[i],BN[i],q.uniform(.45,.80),q.uniform(.030,.05),int(q.choice([6,7])),q.uniform(.9,1.7),q.uniform(1.,1.7))
    bpy.data.objects.remove(VO); me=bpy.data.meshes.new('voile'); me.from_pydata([tuple(x) for x in VV],[],[tuple(int(y) for y in x) for x in FF]); me.update(); o=bpy.data.objects.new('voile',me); bpy.context.scene.collection.objects.link(o); me.shade_smooth()
    for b,D in WW.items():
        g=o.vertex_groups.new(name=b)
        for j,x in D.items(): g.add([j],float(x),'REPLACE')
    uv=me.uv_layers.new(name='UVMap'); ca=me.color_attributes.new('Col','FLOAT_COLOR','POINT')
    for lp in me.loops: uv.data[lp.index].uv=UU[lp.vertex_index]
    for j,c in enumerate(CC): ca.data[j].color=c
    # nœuds de la simulation du jeu (repère Godot du squelette : x, z, -y)
    g=lambda p:[round(float(p[0]),4),round(float(p[2]),4),round(float(-p[1]),4)]; N=[]
    for i in range(5):
        for j in range(5): p=ech(gaussian_filter(Z['C'],(3,5,0)),np.array([i/4]),np.array([j/4]),False)[0]; N.append({'p':g(p),'w':{b:round(x/sum(wc(i/4).values()),3) for b,x in wc(i/4).items() if x>0}})
    json.dump({'cape':N},open(OUT+'voile.json','w'))
    vm=bpy.data.materials.new('voile'); me.materials.append(vm); o.parent=arm; md=o.modifiers.new('a','ARMATURE'); md.object=arm
    # corps et armure : deux surfaces, comme vrai.py
    src=json.load(open(TMP+'surf.json')) if os.path.exists(TMP+'surf.json') else None
    if src is None: raise SystemExit('surf.json manquant')
    O.data.materials.clear(); O.data.materials.append(bpy.data.materials.new('corps')); O.data.materials.append(bpy.data.materials.new('armure')); O.data.polygons.foreach_set('material_index',src); O.data.update()
    bpy.ops.object.select_all(action='DESELECT'); [x.select_set(True) for x in (O,o,arm)]
    bpy.ops.export_scene.gltf(filepath=OUT+'vrai.glb',use_selection=True,export_animations=False,export_skins=True,export_yup=True,export_tangents=True,export_image_format='NONE',export_vertex_color='ACTIVE')
    print('voile tris',sum(len(f)-2 for f in FF),'sommets',len(VV))
for k in (sys.argv[1:] or ['sim','tex','mesh']): globals()[k]()
