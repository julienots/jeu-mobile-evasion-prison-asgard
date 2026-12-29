"""Couches ajoutées aux tableaux de la ville : 2 et 3 refaites (ardoise inégale, bois fendu), 8 moellons, 9 enduit, 10 pierre de taille. S'appuie sur textures.py."""
import textures as T
from textures import *
def bosse(x,s):return ndi.gaussian_filter(x,s,mode='wrap')
def cellules(seed,nx,ny,rx,ry,jit=.38,dec=True):
    """pavage de Voronoï raccordable en rangs : distances aux deux plus proches, numéro, position relative"""
    r=np.random.default_rng(seed);w1,w2=fft(seed+1,2.6,2,40)*.0035,fft(seed+2,2.6,2,40)*.0035;X=(xx+w1);Y=(yy+w2);d1=np.full((N,N),9.,np.float32);d2=d1.copy();idc=np.zeros((N,N),np.int32);DX=np.zeros((N,N),np.float32);DY=DX.copy()
    J=r.uniform(-jit,jit,(ny,nx,2));P=r.uniform(.72,1.35,(ny,nx))
    for j in range(ny):
        for i in range(nx):
            cx=(i+.5+(j%2)*.5*dec+J[j,i,0])/nx;cy=(j+.5+J[j,i,1]*.55)/ny;dx=((X-cx+.5)%1-.5)*rx;dy=((Y-cy+.5)%1-.5)*ry;d=(np.abs(dx)**2.6+np.abs(dy)**2.6)**(1/2.6)/P[j,i]**.35
            m=d<d1;d2=np.where(m,d1,np.minimum(d2,d));d1=np.where(m,d,d1);idc=np.where(m,j*nx+i,idc);DX=np.where(m,dx,DX);DY=np.where(m,dy,DY)
    return d1,d2,idc,DX,DY
g1,g2,g3,g4=[u(fft(200+i,b,l,512)) for i,(b,l) in enumerate(((1.0,24),(1.7,6),(2.3,2),(.6,60)))]
def fissures(seed,w=.05,lo=2,hi=24):
    a=fft(seed,2.1,lo,hi);m=ss(.50,.8,u(fft(seed+1,2.6,1,10)));return np.exp(-np.abs(a)/w)*m
def moellons():
    r=np.random.default_rng(31);nx,ny=6,9;d1,d2,i,dx,dy=cellules(31,nx,ny,6.,9.);n=nx*ny;e=d2-d1;j=ss(.05,.20,e+ (g1-.5)*.07+(g2-.5)*.05);tx,ty=r.normal(0,.55,n),r.normal(0,.45,n);hh=r.uniform(.55,1.,n)
    pl=dx*tx[i]*.55+dy*ty[i]*.55;dome=1-np.clip(1-e*1.9,0,1)**2.6
    # facettes de taille : deux plans cassés par pierre
    a=r.uniform(0,6.28,n);fa=np.abs(dx*np.cos(a[i])+dy*np.sin(a[i])+.05)*.55;ecl=ss(.62,.80,g2)*.30
    h=j*(dome*.62*hh[i]+pl*.40-fa*.34-ecl*.5+.42)+(1-j)*(.12+g1*.04)+ (g1-.5)*.035+(g2-.5)*.17
    t=r.random(n)[i];c=ramp(np.clip(t*.60+g2*.30+(g1-.5)*.34,0,1),(0,'#2f2924'),(.35,'#463d35'),(.65,'#62574c'),(1,'#857968'));bl=(r.random(n)[i]>.80)[...,None]*.5;c=c*(1-bl)+hexc('#5d6464')*(.55+.8*g2[...,None])*bl
    mo=ramp(g1*.4+g2*.6,(0,'#7d7566'),(1,'#aca28f'));c=c*(1-.55*np.exp(-((e-.17)/.07)**2))[...,None];q=j[...,None];c=c*q+mo*(1-q);li=(ss(.74,.92,u(fft(233,1.9,5,200)))*ss(.4,.7,h)*.55)[...,None];c=c*(1-li)+hexc('#8f8a63')*li
    b=bosse(h,14);cav=np.clip((h-b)*2.2+.62,0,1);ao=.38+.62*np.clip(cav,0,1);c=c*(.52+.48*np.clip(ao*1.25,0,1))[...,None];pose(c*1.05,nrm(bosse(h,.7)*9.5,3.),np.dstack([ao,.74+.2*g1,np.zeros((N,N))]))
def enduit():
    tr=u(fft(241,2.4,2,90,(1.,1.7)));gr=u(fft(242,.7,40,512));f=np.maximum(fissures(243,.030,2,26),.7*fissures(245,.026,5,60));tal=u(fft(247,2.0,3,60,(.6,2.)));pq=ss(.80,.86,u(fft(249,1.6,8,120)))
    h=bosse(tr,2.)*.75+bosse(tal,1.5)*.55+(gr-.5)*.022-f*.30-pq*.30;c=ramp(np.clip(tr*.45+tal*.35+gr*.2,0,1),(0,'#a3937b'),(.35,'#c0b196'),(.7,'#d3c6ac'),(1,'#e2d8c2'))
    s=ss(.50,.86,u(fft(251,2.3,1,40,(3.,.5))))[...,None]*.40;c=c*(1-s)+hexc('#8c7a60')*s;c=c*(1-pq[...,None]*.35)+hexc('#9c8a6e')*pq[...,None]*.35;c=c*(1-np.clip(f,0,1)*.62)[...,None];b=bosse(h,10);ao=np.clip(.80+(h-b)*.9,.35,1)
    pose(c,nrm(bosse(h,.6)*7,2.6),np.dstack([ao,.82+.12*gr,np.zeros((N,N))]))
def taille():
    r=np.random.default_rng(61);H=r.uniform(.78,1.3,7);H/=H.sum();B=np.r_[0,np.cumsum(H)];wv=fft(62,2.6,1,30)*.0022;Y=(yy+wv)%1;ra=np.clip(np.searchsorted(B,Y,side='right')-1,0,6);v=np.minimum(Y-B[ra],B[ra+1]-Y)*N;idc=np.zeros((N,N),np.int32);du=np.zeros((N,N),np.float32);X0=(xx+fft(63,2.6,1,30)*.0020)%1;U=np.zeros((N,N),np.float32);k=0
    for q in range(7):
        m=int(r.integers(3,5));W=r.uniform(.7,1.4,m);W/=W.sum();C=np.r_[0,np.cumsum(W)];x=(X0+r.random())%1;c=np.clip(np.searchsorted(C,x,side='right')-1,0,m-1);z=ra==q;idc=np.where(z,k+c,idc);du=np.where(z,np.minimum(x-C[c],C[c+1]-x)*N,du);U=np.where(z,x-C[c]-W[c]/2,U);k+=m
    cr=u(fft(64,1.8,10,300));d=-np.log(np.exp(-du/6)+np.exp(-v/6))*6;d=d-ss(.55,.95,cr)*16*np.exp(-np.maximum(d,0)/18);j=ss(1.5,6.5,d);ar=1-np.exp(-np.maximum(d-2,0)/9);t=r.random(k)[idc];hh=r.normal(0,.10,k)[idc];tx=r.normal(0,1.4,k)[idc]*U
    ci=u(fft(65,1.0,20,512,(1.,5.)));f=fissures(66,.028,2,20)*.8;tr=ss(.80,.88,u(fft(68,1.4,14,160)))
    h=j*(.55+ar*.42+hh+tx*.6)+(1-j)*.10+(ci-.5)*.035+(g2-.5)*.15-f*.26-tr*.20*j;c=ramp(np.clip(t*.52+g2*.30+ci*.2,0,1),(0,'#8f8370'),(.35,'#ac9f88'),(.7,'#c4b89f'),(1,'#d8cdb6'));s=(ss(.52,.9,u(fft(69,2.2,1,60,(5.,.45))))*.42)[...,None];c=c*(1-s)+hexc('#6f614d')*s
    q=j[...,None];c=c*q+ramp(g1,(0,'#6a5f4f'),(1,'#93866f'))*(1-q);c=c*(1-f*.6-tr*.18)[...,None];b=bosse(h,12);ao=np.clip(.72+(h-b)*1.1,.30,1)*(.55+.45*j);pose(c*(.6+.4*ao)[...,None],nrm(bosse(h,.6)*8,3.),np.dstack([ao,.78+.14*ci,np.zeros((N,N))]))
def ardoise():
    """bardeaux de pierre : largeurs, longueurs et épaisseurs inégales, bouts cassés, quelques-uns glissés"""
    r=np.random.default_rng(71);ny=8;best=np.full((N,N),-9.,np.float32);idv=np.zeros((N,N),np.float32);ed=idv.copy();bo=idv.copy();X=xx+fft(72,2.4,2,60)*.0018;Y=yy+fft(73,2.2,2,80)*.0020
    for jj in range(ny):
        m=int(r.integers(6,9));W=r.uniform(.6,1.5,m);W/=W.sum();C=np.r_[0,np.cumsum(W)]+r.random()
        for i in range(m):
            cx=(C[i]+C[i+1])/2;w=W[i]/2*.972;rx=(X-cx+.5)%1-.5;q=np.abs(rx)/w;t=r.random();ep=r.uniform(.7,1.35);inc=r.uniform(-.10,.10);yb=(jj+1)/ny+r.uniform(-.016,.016)+(r.random()<.10)*r.uniform(.015,.035);ar=r.uniform(.18,.62);cs=r.uniform(-.5,.5)
            for per in(-1,0,1):
                d=(yb+per-Y)*ny-ar*(1-np.sqrt(np.clip(1-np.clip(q,0,1)**r.uniform(2.0,3.4),0,1)))-np.maximum(0,rx/w*cs)*.30*(t>.6);k_=(q<1)&(d>0)&(d<2.15);h=np.where(k_,1.+.17*ep-d*.47+rx/w*inc-(np.clip(q,0,1)**8)*.05,-9);k=h>best;best=np.where(k,h,best);idv=np.where(k,t,idv);ed=np.where(k,np.minimum(d*1.3,(1-q)*2.4),ed);bo=np.where(k,d,bo)
    h=np.maximum(best,-.1);e=np.clip(ed,0,1);cl=u(fft(74,1.2,8,512,(1,5)));e2=e+(bosse(g1,1.)-.5)*.30;hh=h*1.15+ss(0,.16,e2)*.20+(cl-.5)*.05+(g2-.5)*.09+(np.floor(cl*3.99)/4)*.035;ao=np.clip(ss(-.30,.80,h)*.6+.42,0,1)*(.70+.30*ss(0,.10,e))
    c=ramp(np.clip(idv*.66+g2*.22+cl*.16,0,1),(0,'#262b2b'),(.3,'#3a4343'),(.55,'#4d5854'),(.8,'#66675a'),(1,'#7f7563'));us=(ss(.16,.0,e2)*(.3+.7*g1))[...,None]*.6;c=c*(1-us)+hexc('#a59d8a')*us;mo=(ss(.66,.92,u(fft(76,2.0,3,120)))*ss(.9,.2,bo)*.6)[...,None];c=c*(1-mo)+hexc('#56633f')*mo
    pose(c*(.35+.65*ao[...,None]),nrm(bosse(hh,.6)*8.5,3.),np.dstack([ao,.50+.36*g1,np.zeros((N,N))]))
def planches():
    r=np.random.default_rng(81);n=7;W=r.uniform(.72,1.34,n);W/=W.sum();B=np.r_[0,np.cumsum(W)];X=(xx+fft(82,3.,1,8)*.0016)%1;p=np.clip(np.searchsorted(B,X,side='right')-1,0,n-1);t=(X-B[p])/W[p];dec=r.random(n);T_=r.random(n);incl=r.normal(0,.35,n);g=np.zeros((N,N),np.float32);fe=g.copy();no=g.copy()
    for i in range(n):
        dy=np.zeros((N,N),np.float32);kn=g*0
        for z in range(int(r.integers(1,4))):   # nœuds : le fil les contourne
            kx=r.uniform(.2,.8);ky=r.random();ax=(t-kx)*W[i]*7;ay=((yy-ky+.5)%1-.5)*7;q=np.exp(-(ax**2*9+ay**2*2.2));kn=np.maximum(kn,np.exp(-(ax**2*70+ay**2*34)));dy+=np.sign(ax)*q*.20
        fil=np.sin((t+dy+fft(90+i,3.,1,7,(1.,2.5))*.045)*(9+7*T_[i])*6.283+fft(100+i,2.,1,60,(.5,8.))*.8);fi=fft(110+i,1.1,4,512,(.5,14));s=fft(120+i,1.8,2,200,(.45,16));z=p==i;g=np.where(z,fil*.42+fi*.55,g);fe=np.where(z,np.exp(-np.abs(s)/.045)*ss(.5,.85,u(fft(130+i,2.4,1,20))),fe);no=np.where(z,kn,no)
    gg=u(g);bord=np.minimum(t,1-t)*W[p]*N;bord=bord-ss(.6,1.,u(fft(140,1.4,6,300)))*7;j=ss(1.,8,bord);bt=((yy+dec[p])%1)*N;bt=np.minimum(bt,N-bt);j2=ss(1.5,5,bt);rd=np.minimum(ss(0,30,bord),1);cl=np.zeros((N,N),np.float32)
    for i in range(n):      # clous
        for sy in(-20,20):
            for sx in(.22,.78):x0=B[i]+W[i]*sx;y0=((1-dec[i])%1)+sy/N;d=np.hypot(((X-x0+.5)%1-.5)*N,((yy-y0+.5)%1-.5)*N);cl=np.maximum(cl,ss(7,4,d))
    c=ramp(np.clip(gg*.62+T_[p]*.42,0,1),(0,'#1d1510'),(.3,'#38291d'),(.6,'#594430'),(.85,'#7a6146'),(1,'#947b5b'));gr=(u(fft(141,2.,2,90,(1.,3.)))*.62)[...,None];c=c*(1-gr)+hexc('#8a8478')*(.42+.62*gg[...,None])*gr;c=c*(1-no*.6)[...,None];c=c*(1-fe*.75)[...,None];J=j*j2;c=c*(.10+.90*J[...,None]);c=c*(1-cl[...,None]*.7)+hexc('#2a2622')*cl[...,None]*.7
    h=(gg-.5)*.24+rd*.42+J*.85+incl[p]*(t-.5)*.5-fe*.55-no*.05+cl*.16;pose(c,nrm(bosse(h,.5)*4.6,3.),np.dstack([np.clip(.22+.78*J-fe*.4,0,1),np.clip(.68+.24*(1-gg)-cl*.2,0,1),cl*.6]))
if __name__=='__main__':
    n0=len(D);ardoise();planches();moellons();enduit();taille();D[2],NN[2],A[2]=D[n0],NN[n0],A[n0];D[3],NN[3],A[3]=D[n0+1],NN[n0+1],A[n0+1]
    for L_ in(D,NN,A):del L_[n0:n0+2]
    for k,X in(('d',D),('n',NN),('arm',A)):
        im=(np.vstack(X)*255+.5).clip(0,255).astype(np.uint8);im=(im//8*8+4) if k=='arm' else im
        if k=='arm':im=im.reshape(im.shape[0]//2,2,im.shape[1]//2,2,3).mean((1,3)).astype(np.uint8)     # rugosité à demi-taille : la place gagnée va au relief (ville_n en haute qualité, sinon les blocs 4x4 se voient en lumière rasante)
        Image.fromarray(im).save(O+f'ville_{k}.png',compress_level=9)
    w=Image.new('RGB',(2560,1536))
    for q,i in enumerate((2,3,8,9,10)):
        # aperçu éclairé de côté
        n=NN[i]*2-1;l=np.clip(n@np.array([-.62,.45,.62]),0,1);im=D[i]*(.25+1.25*l[...,None])*(.4+.6*A[i][...,:1]);im=np.clip(im,0,1)**.8;w.paste(Image.fromarray((im*255).astype(np.uint8)).resize((512,512),Image.LANCZOS),(q*512,0));w.paste(Image.fromarray((im[:512,:512]*255).astype(np.uint8)),(q*512,512));w.paste(Image.fromarray((D[i]*255).astype(np.uint8)).resize((512,512)),(q*512,1024))
    w.save('/tmp/claude-0/s/964121020925/scratchpad/lotc/murs.jpg',quality=88)
