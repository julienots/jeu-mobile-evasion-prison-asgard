"""Boîte à outils de synthèse du Millionième Hiver. Tout est généré, aucun échantillon externe."""
import numpy as np, scipy.signal as S, soundfile as sf, os, subprocess
SR=44100; OUT='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/audio/'
rng=np.random.default_rng(1)
def seed(n):
    global rng; rng=np.random.default_rng(n)
def n_(d): return int(round(d*SR))
def t_(d): return np.arange(n_(d))/SR
def noise(d): return rng.standard_normal(n_(d))
def pink(d):
    n=n_(d);f=np.fft.rfftfreq(n,1/SR);X=np.fft.rfft(rng.standard_normal(n));X/=np.sqrt(np.maximum(f,20));x=np.fft.irfft(X,n);return x/x.std()
def brown(d):
    n=n_(d);f=np.fft.rfftfreq(n,1/SR);X=np.fft.rfft(rng.standard_normal(n));X/=np.maximum(f,18);x=np.fft.irfft(X,n);return x/x.std()
def bp(x,a,b,o=2): return S.sosfilt(S.butter(o,[a,min(b,SR*.49)],'band',fs=SR,output='sos'),x,axis=-1)
def lp(x,f,o=2): return S.sosfilt(S.butter(o,min(f,SR*.49),'low',fs=SR,output='sos'),x,axis=-1)
def hp(x,f,o=2): return S.sosfilt(S.butter(o,f,'high',fs=SR,output='sos'),x,axis=-1)
def ad(d,a,k,c=None):
    """attaque a (s), décroissance exponentielle de constante k (s)"""
    t=t_(d);e=np.exp(-np.maximum(t-a,0)/k)*np.clip(t/max(a,1e-4),0,1)**1.5
    return e*fadeout(np.ones(len(t)),min(.02,d/4))
def fadeout(x,d):
    x=x.copy();n=min(n_(d),x.shape[-1]);x[...,-n:]*=np.cos(np.linspace(0,np.pi/2,n))**2;return x
def fadein(x,d):
    x=x.copy();n=min(n_(d),x.shape[-1]);x[...,:n]*=np.sin(np.linspace(0,np.pi/2,n))**2;return x
def env(pts,d):
    """courbe lissée par points (t,valeur)"""
    p=np.array(pts,float);return np.interp(t_(d),p[:,0],p[:,1])
def sweep(f0,f1,d,k=None):
    t=t_(d);f=f1+(f0-f1)*np.exp(-t/(k or d/4));return np.sin(2*np.pi*np.cumsum(f)/SR)
def svf(x,fc,q=1.0,mode='bp'):
    """filtre à fréquence variable, par blocs avec état continu"""
    B=128;out=np.empty_like(x);zi=np.zeros((1,2));fc=np.broadcast_to(fc,x.shape)
    for i in range(0,len(x),B):
        f=float(np.clip(fc[i],20,18000));b,a=(S.iirpeak(f,q,fs=SR) if mode=='bp' else S.butter(2,f,mode,fs=SR))
        sos=np.r_[b,a][None] if len(b)==3 else None
        out[i:i+B],zi=S.sosfilt(sos,x[i:i+B],zi=zi)
    return out
def modal(f,g,k,d,exc=None,jitter=0):
    """somme de modes amortis (cloche, métal, pierre). k = constante de temps en s"""
    t=t_(d);x=np.zeros(len(t))
    for a,b,c in zip(f,g,k):
        if a<SR*.45: x+=b*np.exp(-t/c)*np.sin(2*np.pi*a*t+rng.uniform(0,.6))
    if exc is not None: x=S.oaconvolve(x,exc)[:len(t)]
    n=n_(.0008);x[:n]*=np.linspace(0,1,n);return fadeout(x,d*.3)
def add(dst,x,at,g=1.0,pan=0.0):
    """ajoute x (mono ou stéréo) dans dst (mono ou stéréo) à l'instant at"""
    i=n_(at) if at>=0 else 0
    if i>=dst.shape[-1]: return
    m=min(x.shape[-1],dst.shape[-1]-i)
    if dst.ndim==1: dst[i:i+m]+=g*(x if x.ndim==1 else x.mean(0))[...,:m]
    elif x.ndim==1:
        a=(pan+1)*np.pi/4;dst[0,i:i+m]+=g*1.414*np.cos(a)*x[:m];dst[1,i:i+m]+=g*1.414*np.sin(a)*x[:m]
    else: dst[:,i:i+m]+=g*x[:,:m]
def ir(d,rt,bright=5000,pre=.012,seed_=5,early=8):
    """réponse impulsionnelle stéréo : premières réflexions + queue diffuse dont les aigus meurent plus vite"""
    r=np.random.default_rng(seed_);n=n_(d);t=np.arange(n)/SR;o=np.zeros((2,n))
    for c in range(2):
        w=r.standard_normal(n);y=np.zeros(n)
        for lo,hi,m in [(60,250,1.15),(250,900,1.),(900,2800,.72),(2800,bright+2900,.4)]:
            y+=bp(w,lo,hi)*np.exp(-6.9*t/(rt*m))*(1. if lo<900 else .8)
        y*=np.clip(t/.03,0,1)**.5;p=n_(pre);o[c,p:]=y[:n-p]
        for _ in range(early):
            k=n_(r.uniform(.006,.07));o[c,k]+=r.uniform(-1,1)*3
    return o/np.sqrt((o**2).sum(1,keepdims=True))
_IR={}
def room(kind):
    if kind not in _IR: _IR[kind]={'cell':lambda:ir(2.2,1.7,4200,seed_=3),'cath':lambda:ir(5.5,4.8,3600,.03,9),'space':lambda:ir(8,7.5,2400,.05,12),'plate':lambda:ir(1.2,.8,7000,.004,4)}[kind]()
    return _IR[kind]
def reverb(x,kind='cell',wet=.3,dry=1.,tail=True):
    x2=np.stack([x,x]) if x.ndim==1 else x;h=room(kind)
    w=np.stack([S.oaconvolve(x2[c],h[c]) for c in (0,1)]);y=wet*w;y[:,:x2.shape[1]]+=dry*x2
    return y if tail else y[:,:x2.shape[1]]
def sat(x,g=1.): return np.tanh(x*g)/np.tanh(max(g,1e-6)) if g>0 else x
def comp(x,th=.25,ratio=3,att=.004,rel=.12):
    m=np.abs(x).max(0) if x.ndim>1 else np.abs(x)
    k=max(1,n_(.001));m=np.maximum.reduceat(m,np.arange(0,len(m),k));e=np.zeros(len(m));s=0.
    ca,cr=np.exp(-.001/att),np.exp(-.001/rel)
    for i,v in enumerate(m): s=v+(s-v)*(ca if v>s else cr);e[i]=s
    g=np.where(e>th,(np.maximum(e,1e-9)/th)**(1/ratio-1),1.)
    g=np.interp(np.arange(x.shape[-1]),np.arange(len(g))*k,g);return x*g
def limit(x,peak=.84):
    """limiteur à anticipation, sans saturation dure"""
    from scipy.ndimage import minimum_filter1d,uniform_filter1d
    m=np.abs(x).max(0) if x.ndim>1 else np.abs(x);g=np.minimum(1,peak/np.maximum(m,1e-9));w=n_(.005)
    g=uniform_filter1d(minimum_filter1d(g,2*w+1),w);return x*g
def grains(d,dens,fr=(300,3000),dur=(.004,.05),amp=1.,q=6,pw=2.2):
    """éboulement : petits chocs de pierre résonants, densité variable dens (par s, scalaire ou courbe)"""
    x=np.zeros(n_(d));dc=np.broadcast_to(dens,x.shape);tot=dc.sum()/SR;k=rng.poisson(tot)
    c=np.cumsum(dc);c=c/c[-1];pos=np.searchsorted(c,rng.uniform(0,1,k))
    for p in pos:
        f=np.exp(rng.uniform(np.log(fr[0]),np.log(fr[1])));l=rng.uniform(*dur)*(600/f)**.35
        m=n_(l*5);t=np.arange(m)/SR;s=np.zeros(m)
        for r in (1,1.53,2.31): s+=np.sin(2*np.pi*f*r*rng.uniform(.96,1.04)*t+rng.uniform(0,6))*np.exp(-t/l*r**.6)/r
        s+=.6*rng.standard_normal(m)*np.exp(-t/(l*.25));s[:12]*=np.linspace(0,1,12)
        a=rng.uniform(.05,1)**pw*(500/f)**.25;e=min(m,len(x)-p);x[p:p+e]+=a*s[:e]
    return amp*x
def trim(x,th=.004):
    m=np.abs(x).max(0) if x.ndim>1 else np.abs(x);i=np.argmax(m>th*m.max());return x[...,max(0,i-20):]
def cut_tail(x,db=-62):
    m=np.abs(x).max(0) if x.ndim>1 else np.abs(x);w=n_(.02);e=np.array([m[i:i+w].max() for i in range(0,len(m),w)]);k=np.nonzero(e>m.max()*10**(db/20))[0]
    return x[...,:min(x.shape[-1],(k[-1]+2)*w)]
def level(x,rms_db,win=.05):
    """aligne le pic de RMS court terme"""
    m=(x if x.ndim==1 else x.mean(0))**2;w=n_(win)
    r=np.sqrt(np.convolve(m,np.ones(w)/w,'same').max()) if len(m)>w else np.sqrt(m.mean());return x*10**(rms_db/20)/r
def telephone(x):
    """rend les graves audibles sur haut-parleur de téléphone : harmoniques du sub + présence"""
    b=lp(x,170);p=np.abs(b).max()+1e-9
    return x+.55*p*hp(lp(np.tanh(3*b/p),1400),190)+.45*hp(x,450)
def wav(name,x,rms_db=-14,stereo=False,tr=True,fo=.02,peak=.86):
    if not stereo and x.ndim>1: x=x.mean(0)
    x=telephone(hp(x,24))
    if tr: x=cut_tail(trim(x))
    x=fadeout(x,min(fo,x.shape[-1]/SR/4));x=limit(level(x,rms_db),peak)
    sf.write(OUT+name+'.wav',x.T,SR,subtype='PCM_16');return x
def ogg(name,x,lufs=-18,q=5,loop=False):
    import pyloudnorm as pl
    L=n_(1)
    if loop: x=np.concatenate([x[:,-L:],x,x[:,:L]],1)   # traitement circulaire, raccord intact
    x=hp(x,24)
    l=pl.Meter(SR).integrated_loudness(x.T);x=limit(x*10**((lufs-l)/20),.84)
    if loop: x=x[:,L:-L]
    if loop:   # part d'un point où le grave passe par zéro : l'encodeur Vorbis ne crée pas de marche au raccord
        b=lp(np.concatenate([x[:,-L:],x],1),300)[:,L:];k=n_(.005)
        c=np.abs(b).sum(0)+k*np.abs(np.gradient(b,axis=1)).sum(0);x=np.roll(x,-int(c[:n_(2 if name.startswith('amb') else .001)].argmin()),1)
    p=f'/tmp/{name}.wav';sf.write(p,x.T,SR,subtype='FLOAT')
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',p,'-c:a','libvorbis','-q:a',str(q),OUT+name+'.ogg'],check=True);os.remove(p);return x
def wrap(x,d):
    """replie la queue au début : boucle mathématiquement parfaite de durée d"""
    n=n_(d);o=x[:,:n].copy();r=x[:,n:]
    while r.shape[1]>0: m=min(n,r.shape[1]);o[:,:m]+=r[:,:m];r=r[:,m:]
    return o
