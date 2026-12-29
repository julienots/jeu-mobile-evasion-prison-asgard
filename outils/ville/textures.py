"""Tableaux de textures de la ville : 8 couches de 1024 empilées (0 basalte 1 marbre 2 ardoise 3 bois 4 or 5 pavé 6 fenêtre 7 glace)."""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
O='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/tex/';N=1024
yy,xx=np.mgrid[:N,:N].astype(np.float32)/N
def fft(seed,beta=2.2,lo=1,hi=512,aniso=(1,1)):
    r=np.random.default_rng(seed);f=np.fft.fft2(r.normal(size=(N,N)));k=np.fft.fftfreq(N)*N;kx,ky=np.meshgrid(k*aniso[0],k*aniso[1])
    q=np.hypot(kx,ky);q[0,0]=1;w=q**(-beta/2)*(q>=lo)*(q<=hi);w[0,0]=0;x=np.fft.ifft2(f*w).real;return (x/x.std()).astype(np.float32)
def u(x):a,b=np.percentile(x,[1,99]);return np.clip((x-a)/(b-a),0,1)
def nrm(h,s):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s
    n=np.dstack([-dx,dy,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2,keepdims=True);return n*.5+.5
def hexc(h):return np.array([int(h[i:i+2],16)/255 for i in(1,3,5)],np.float32)
def ramp(t,*st):xs=[s[0] for s in st];cs=np.array([hexc(s[1]) for s in st]);return np.dstack([np.interp(t,xs,cs[:,i]) for i in range(3)])
def ss(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def L(n):return [np.asarray(Image.open(O+n+k+'.jpg').convert('RGB')).astype(np.float32)/255 for k in('_d','_n','_arm')]
D=[];NN=[];A=[]
def pose(d,n,a):D.append(np.clip(d,0,1));NN.append(n);A.append(np.clip(a,0,1))
d,n,a=L('basalte');pose(np.clip(d*1.22,0,1),n,a)
pose(*L('marbre'))
def ecailles(nx=6,ny=8):
    r=np.random.default_rng(4);best=np.full((N,N),-9.,np.float32);idv=np.zeros((N,N),np.float32);edge=np.zeros((N,N),np.float32)
    X=xx+fft(1,2.6,2,30)*.0022;Y=yy+fft(2,2.6,2,30)*.0022;T=r.random((ny,nx));dc=r.uniform(-.012,.012,(ny,nx))
    for j in range(-2,ny+3):
        for i in range(-1,nx+1):
            jj=j%ny;ii=i%nx;cx=(i+.5+(jj%2)*.5)/nx;yb=(j+1)/ny+dc[jj,ii];w=.5/nx*.965;dx=(X-cx+.5)%1-.5;q=np.abs(dx)/w
            bas=yb-.62/ny*(1-np.sqrt(np.clip(1-q**2.2,0,1)));d=(bas-Y)*ny;m=(q<1)&(d>0)&(d<2.05)
            h=np.where(m,1.-d*.46-(q**6)*.05+T[jj,ii]*.04,-9);k=h>best;best=np.where(k,h,best);idv=np.where(k,T[jj,ii],idv);edge=np.where(k,np.minimum(d,(1-q)*2.2),edge)
    return np.maximum(best,-.1),idv,np.clip(edge,0,1)
h,idv,e=ecailles();f=u(fft(7,1.5,4,500));strie=u(fft(8,1.3,6,512,(1,9)))
hh=h*.9+ss(0,.10,e)*.12+(f-.5)*.05+(strie-.5)*.03;ao=ss(-.35,.75,h)*.55+.45;ao*=.8+.2*ss(0,.08,e)
c=ramp(np.clip(idv*.62+f*.25+strie*.18,0,1),(0,'#2f3533'),(.4,'#465150'),(.75,'#5f6b66'),(1,'#857f6c'))
usure=(ss(.12,.0,e)*(.35+.65*f))[...,None];c=c*(1-usure*.5)+hexc('#a8a390')*usure*.5;mousse=(ss(.70,.95,u(fft(9,2.4,2,60)))*ss(.7,.2,h)*.55)[...,None];c=c*(1-mousse)+hexc('#5c6a4a')*mousse
pose(c*(.45+.55*ao[...,None]),nrm(hh*7,2.6),np.dstack([ao,.52+.3*f-.15*usure[...,0],np.zeros((N,N))]))
def bois():
    r=np.random.default_rng(12);W=r.uniform(.75,1.3,7);W/=W.sum();B=np.r_[0,np.cumsum(W)];pl=np.clip(np.searchsorted(B,xx,side='right')-1,0,6);t=(xx-B[pl])/W[pl]
    dec=r.random(7);T=r.random(7);H=np.zeros((N,N),np.float32);wv=fft(13,3,1,8,(1.,.6))*.012;g=np.zeros((N,N),np.float32)
    for i in range(7):
        s=fft(20+i,1.25,2,512,(.55,11)); v=np.sin((t*(5+3*T[i])+wv*11+fft(40+i,3,1,10,(1,2.))*.45)*6.283);g=np.where(pl==i,s*.5+v*.55,g)
    n=u(g);bord=np.minimum(t,1-t)*W[pl]*N;j=ss(1.5,9,bord);bout=((yy+dec[pl])%1)*N;bout=np.minimum(bout,N-bout);j2=ss(1.0,5,bout)
    return n,T[pl],j*j2,np.minimum(ss(0,26,bord),1)
g,t,j,rd=bois();c=ramp(np.clip(g*.72+t*.36,0,1),(0,'#1f1712'),(.35,'#3a2b20'),(.7,'#5a4533'),(1,'#7d6550'));gris=(u(fft(60,2.3,2,60))*.38)[...,None];c=c*(1-gris)+hexc('#6d675d')*(.55+.45*g[...,None])*gris
c=c*(.16+.84*j[...,None]);pose(c,nrm(((g-.5)*.16+rd*.55+j*.75)*3,2.4),np.dstack([.25+.75*j,.72+.2*(1-g),np.zeros((N,N))]))
pose(*L('or'))
pose(*L('pave'))
def fenetre():
    X=xx-.5;Y=yy-.5;R=np.hypot(X,Y);an=np.arctan2(Y,X);r=np.random.default_rng(9);pl=np.zeros((N,N),np.float32);col=np.zeros((N,N,3),np.float32)
    pal=[hexc(q) for q in('#f3dca6','#ecc27a','#f6ead0','#d9a765','#bcd0c0','#e9d3a8','#f0c98c')]
    def plomb(d,w=.0062):
        nonlocal pl;pl=np.maximum(pl,1-ss(w*.75,w*1.25,d))
    # fond : losanges à plombs, raccordables
    a=(xx+yy)*8;b=(xx-yy)*8;ia=np.floor(a).astype(int)%8;ib=np.floor(b).astype(int)%8;q=np.r_[0,0,2,2,5,5,0,6];lut=r.integers(0,len(pal),(8,8));base=np.array(pal)[lut[ia,ib]]
    fa=np.minimum(a%1,1-a%1)/8/1.414;fb=np.minimum(b%1,1-b%1)/8/1.414;D0=np.minimum(fa,fb)
    dehors=R>.462;col=np.where(dehors[...,None],base*.9,col);pd=np.where(dehors,1-ss(.0045,.0075,D0),0)
    rs=[0,.085,.20,.33,.452];ns=[1,6,12,18]
    for k in range(4):
        m=(R>=rs[k])&(R<rs[k+1]);n=ns[k];ph=k*.21;z=((an/6.28318+ph)%1)*n;i=np.floor(z).astype(int)%n;c_=np.array(pal)[r.integers(0,len(pal),n)][i];col=np.where(m[...,None],c_,col)
        if n>1:dd=np.minimum(z%1,1-z%1)/n*6.28318*R;pl=np.where(m,np.maximum(pl,1-ss(.004,.0075,dd)),pl)
        plomb(np.abs(R-rs[k+1]),.0065)
    # anneau brisé : plomb épais, avec un manque
    br=(np.abs(((an+.8)/6.28318)%1-.5)<.41);pl=np.maximum(pl,np.where(br,1-ss(.011,.016,np.abs(R-.265)),0));pl=np.maximum(pl,1-ss(.012,.018,np.abs(R-.462)));pl=np.maximum(pl,pd)
    return col,pl,R
col,pl,R=fenetre();bul=u(fft(71,1.9,3,200));gl=u(fft(72,2.8,2,20));c=col*(.80+.14*bul+.12*gl)[...,None];pb=ramp(bul,(0,'#15120f'),(1,'#3b342b'));p=pl[...,None]
hf=ndi.gaussian_filter(pl,2.2,mode='wrap')*1.7+gl*.35+bul*.10;pose(c*(1-p)+pb*p,nrm(hf*2.,2.),np.dstack([1-pl*.25,.12+.10*bul+pl*.45,pl*.6]))
def glace():
    wx,wy=fft(81,2.6,1,60)*26,fft(82,2.6,1,60)*26
    def W(x):return ndi.map_coordinates(x,[(yy*N+wy)%N,(xx*N+wx)%N],order=1,mode='grid-wrap')
    f=np.zeros((N,N),np.float32)
    for s,(lo,hi,w,e_) in zip((83,84,85),((1,9,1.,.07),(3,20,.75,.06),(8,46,.45,.06))):f=np.maximum(f,w*np.exp(-np.abs(W(fft(s,2.2,lo,hi)))/e_))
    b=u(W(fft(86,2.6,1,60)));g=u(fft(87,1.0,20,512));return f,b,g
f,b,g=glace();c=ramp(np.clip(b*.75+g*.2,0,1),(0,'#7fa09f'),(.35,'#a4bfbd'),(.7,'#cfdcd8'),(1,'#f1f3ee'));q=np.clip(f,0,1)[...,None];c=c*(1-q*.55)+hexc('#f7f8f4')*q*.55
pose(c,nrm((b*.9-f*.35+g*.10)*2.6,1.8),np.dstack([.8+.2*b,.16+.5*np.clip(b-.45,0,1)+.2*g+f*.2,np.zeros((N,N))]))
if __name__=='__main__':
    for k,X in(('d',D),('n',NN),('arm',A)):Image.fromarray((np.vstack(X)*255+.5).clip(0,255).astype(np.uint8)).save(O+f'ville_{k}.png',compress_level=6)
    w=Image.new('RGB',(2048,1536))
    for i in range(8):
        im=Image.fromarray((D[i]*255).astype(np.uint8)).resize((256,256));no=Image.fromarray((NN[i]*255).astype(np.uint8)).resize((256,256))
        x=(i%4)*512;y=(i//4)*768
        for a_ in(0,1):
            for b_ in(0,1):w.paste(im,(x+a_*256,y+b_*256))
        w.paste(no,(x,y+512));w.paste(Image.fromarray((A[i]*255).astype(np.uint8)).resize((256,256)),(x+256,y+512))
    w.save('/tmp/claude-0/s/964121020925/scratchpad/ville/tex.jpg',quality=88)
