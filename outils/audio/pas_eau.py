# Pas dans une flaque : choc mou de la pierre + claque d'eau + gouttes qui retombent
import numpy as np, wave, os
from scipy.signal import butter, sosfilt
SR=44100; D=os.path.join(os.path.dirname(__file__),'../../jeu/assets/audio')
def bp(x,a,b): return sosfilt(butter(2,[a,b],'band',fs=SR,output='sos'),x)
for k in range(1,5):
    g=np.random.default_rng(700+k); n=int(SR*.62); t=np.arange(n)/SR; x=np.zeros(n)
    x+=.55*np.sin(2*np.pi*(62+6*k)*t*(1-.35*t))*np.exp(-t*26)                       # masse
    cl=g.standard_normal(n); x+=.85*bp(cl,500,3800+300*k)*np.exp(-t*(20+k))*np.clip(t/.004,0,1)  # claque
    x+=.35*bp(g.standard_normal(n),2500,9000)*np.exp(-((t-.055)/.05)**2)             # voile d'eau
    for _ in range(9+k):                                                             # gouttes : bulles qui montent en fréquence
        t0=g.uniform(.05,.42); f=g.uniform(900,2600); u=np.clip(t-t0,0,None); x+=(t>t0)*g.uniform(.05,.16)*np.sin(2*np.pi*(f*u+f*2.2*u*u))*np.exp(-u*g.uniform(45,95))
    x*=np.clip((n/SR-t)/.05,0,1); x=np.tanh(1.3*x/np.abs(x).max()); x=x/np.abs(x).max()*.8
    w=wave.open(f'{D}/pas_eau_{k}.wav','wb'); w.setparams((1,2,SR,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
