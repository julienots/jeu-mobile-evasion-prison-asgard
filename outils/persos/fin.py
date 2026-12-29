# Détail fin partagé par tous les personnages : fin_a = pierre (rv normale, b hauteur), fin_b = trame (rv normale), b rayures du métal
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter
OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/chars/'; P='/opt/tk/phc/'; S=512
def raccord(a,m=64):
    """rend l'image répétable par fondu des bords"""
    n=a.shape[0]; b=a[:n-m,:n-m].copy(); w=np.linspace(0,1,m); b[:,:m]=a[:n-m,:m]*w+a[:n-m,n-m:]*(1-w); c=b.copy(); t=a[n-m:,:n-m]; c[:m]=b[:m]*w[:,None]+t*(1-w)[:,None]; return c
def lis(f,z): im=Image.open(P+f).convert('L'); w=im.width; k=int(w*z); im=im.crop((40,40,40+k,40+k)).resize((S+64,S+64),Image.LANCZOS); return raccord(np.asarray(im).astype(float)/255)
def nor(h,f): gx=(np.roll(h,-1,1)-np.roll(h,1,1))*f; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*f; l=np.sqrt(1+gx*gx+gy*gy); return -gx/l*.5+.5,-gy/l*.5+.5
def cent(h,s=60): h=h-gaussian_filter(h,s,mode='wrap'); h/=np.percentile(np.abs(h),98)*2; return np.clip(h+.5,0,1)
r=np.random.default_rng(4)
p=cent(lis('dark_rock_02_h.jpg',.95)*.7+lis('rock_boulder_cracked_h.jpg',.9)*.5,14); gr=gaussian_filter(r.random((S,S)),.8,mode='wrap'); gr=cent(gr,8); p=np.clip(p*.8+gr*.2,0,1); x,y=nor(gaussian_filter(p,.6,mode='wrap'),3.2)
Image.fromarray((np.dstack([x,y,p])*255).clip(0,255).astype(np.uint8)).save(OUT+'fin_a.png')
t=cent(lis('rough_linen_h.jpg',.24),30); x,y=nor(gaussian_filter(t,.5,mode='wrap'),2.4)
im=Image.new('L',(S*2,S*2),0); d=ImageDraw.Draw(im)
for i in range(150):
    a=r.normal(.5,.5) if i%3 else r.uniform(0,3.14); l=r.uniform(40,520); cx,cy=r.uniform(0,S*2,2); g=int(r.uniform(40,230)); 
    for ox in(-S*2,0,S*2):
        for oy in(-S*2,0,S*2): d.line([(cx+ox,cy+oy),(cx+ox+np.cos(a)*l,cy+oy+np.sin(a)*l)],fill=g,width=1 if i%7 else 2)
ra=np.asarray(im.resize((S,S),Image.LANCZOS)).astype(float)/255; br=gaussian_filter(r.random((S,S)),(.5,7),mode='wrap'); ra=np.clip(ra*1.3*.6+cent(br,30)*.35,0,1)
Image.fromarray((np.dstack([x,y,ra])*255).clip(0,255).astype(np.uint8)).save(OUT+'fin_b.png'); print('ok')
