"""Voix de synthèse (Supertonic 3) puis traitement par personnage."""
import json,sys,os,re,numpy as np,scipy.signal as S,subprocess,soundfile as sf
import dsp; from dsp import *
L={ # nom : (rôle, texte, vitesse)
'film_1':('greffiere',"Il éteignait les étoiles, pour écouter le silence.",0.69),'film_2':('greffiere',"Nous avons envoyé nos armées. Il n'en est rien resté.",0.71),
'film_3':('greffiere',"Alors, les quatre juges d'Asgard se sont levés.",0.71),'film_4a':('sonneur',"Ton poing.",0.68),'film_4b':('jardiniere',"Ton pas.",0.63),
'film_4c':('orfevre',"Ton ombre.",0.68),'film_4d':('greffiere',"Ton nom.",0.63),'film_5':('greffiere',"La mort serait une grâce. Nous te condamnons, à un million d'hivers.",0.67),
'film_8':('lueur',"Réveille-toi.",0.63),'lueur_1':('lueur',"Tire.",0.63),'lueur_2':('lueur',"Encore.",0.63),'lueur_3':('lueur',"La dernière.",0.65),'lueur_4':('lueur',"Ils ont peur de toi.",0.67),
'lueur_5':('lueur',"Saute.",0.63),'lueur_6':('lueur',"Un soleil de moins.",0.65),'lueur_7':('lueur',"Le Sonneur garde ton poing. Va le reprendre.",0.69),
'boss_1':('sonneur',"Le rocher s'est levé. Sonné !",0.75),'boss_2':('sonneur',"Tu n'as plus de nom.",0.71),'boss_3':('sonneur',"Asgard a froid.",0.69),'boss_mort':('sonneur',"Mon soleil.",0.61)}
VOIX={'greffiere':'F5','jardiniere':'F2','orfevre':'M1','sonneur':'M2','lueur':'M5'}
BRUT='/opt/tk/voix/brut/';os.makedirs(BRUT,exist_ok=True)
def shift(x,demi,formant=True):
    """transposition : par rééchantillonnage + étirement (décale aussi les formants : corps plus grand)"""
    r=2**(demi/12);sf.write('/tmp/v.wav',x,SR);subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/v.wav','-af',f'rubberband=pitch={r}:formant={"shifted" if formant else "preserved"}:pitchq=quality:transients=smooth','/tmp/v2.wav'],check=True);return sf.read('/tmp/v2.wav')[0]
def chuchote(x):
    """remplace la voix par du souffle en gardant l'enveloppe spectrale (vocodeur LPC par trames)"""
    n=1024;h=256;w=np.hanning(n);x=np.r_[np.zeros(n),S.lfilter([1,-.94],[1],x),np.zeros(n)];o=np.zeros(len(x))
    for i in range(0,len(x)-n,h):
        s=x[i:i+n]*w;r=np.correlate(s,s,'full')[n-1:n+45]
        if r[0]<1e-7: continue
        r[0]*=1.0005;import scipy.linalg as la;a=la.solve_toeplitz(r[:-1],r[1:]);e=np.sqrt(max(r[0]-a@r[1:],1e-12)/n)
        o[i:i+n]+=S.lfilter([e],np.r_[1,-a],dsp.rng.standard_normal(n))*w
    return S.lfilter([1],[1,-.6],o)[n:-n]
def eq(x,f,g,q=1.):
    b,a=S.iirpeak(f,q,fs=SR);return x+(10**(g/20)-1)*S.lfilter(b,a,x)
def pad(x,d): return np.r_[x,np.zeros(n_(d))]
def traite(role,x,sec=1.):
    x=x/np.abs(x).max()
    if role=='greffiere': y=shift(x,-1.5)*.9;y=y+.22*shift(x,-13.5)[:len(y)];return reverb(eq(pad(y,.1),3200,3),'cath',.16*sec)
    if role=='jardiniere': y=shift(x,-.5);return reverb(pad(y+.18*shift(x,11.5)[:len(y)]*.5,.1),'cath',.24*sec)
    if role=='orfevre': y=hp(shift(x,-3.),110);return reverb(eq(pad(sat(y,1.3),.1),1900,4),'cath',.18*sec)
    if role=='sonneur':
        y=shift(x,-4.);s=shift(x,-12.)[:len(y)];y=sat(y+.30*lp(s,1500)*(.5+.5*sec),1.3);y=y+.07*S.oaconvolve(y,metal_ir())[:len(y)];return reverb(eq(eq(pad(y,.1),2400,5),4200,4),'cath',.15*sec)
    if role=='lueur':
        g=shift(x,-3.5);c=chuchote(shift(x,-1.5));m=min(len(g),len(c));c=c[:m]/np.abs(c).max();g=g[:m]/np.abs(g).max()
        b=pad(lp(g,5000)*.8+hp(c,300)*.6,.1);o=np.stack([b,b]);r=reverb(hp(pad(c,.05),400),'cath',.15,0.);n=max(r.shape[1],o.shape[1]);y=np.zeros((2,n));y[:,:o.shape[1]]+=o;y+=r;return y
def metal_ir():
    from sfx import CL
    x=modal([110*a for a,_,_ in CL],[g for _,g,_ in CL],[.5*c for _,_,c in CL],1.2);return x/np.abs(x).sum()*12
def lent(x,sr,r):
    if r>.995: return x
    sf.write('/tmp/l.wav',x,sr);subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/l.wav','-af',f'rubberband=tempo={r}:formant=preserved:pitchq=quality','/tmp/l2.wav'],check=True);return sf.read('/tmp/l2.wav')[0]
def brut():
    from supertonic import TTS
    T=TTS(intra_op_num_threads=2)
    for n,(r,t,v) in L.items():
        best=None
        for k in range(1):
            np.random.seed(11);w,_=T.synthesize(t,T.get_voice_style(VOIX[r]),lang='fr',total_steps=24,speed=max(v,.7))
        x=w.squeeze().astype(float);x=lent(x,T.sample_rate,min(1,v/.7)*(.9 if len(t)<14 else 1));sf.write(BRUT+n+'.wav',x,T.sample_rate)
if __name__=='__main__':
    if 'brut' in sys.argv: brut()
    J={}
    for i,(n,(r,t,_)) in enumerate(L.items()):
        dsp.seed(100+i);x,sr=sf.read(BRUT+n+'.wav');x=np.r_[np.zeros(n_(.012)),fadein(trim(x,.003),.002)];e=np.nonzero(np.abs(x)>.006*np.abs(x).max())[0];x=fadeout(x[:e[-1]+n_(.05)],.03)
        y=cut_tail(hp(traite(r,x,.4 if n.startswith('film_4') else 1.),45),-50);y=comp(y/np.abs(y).max(),.3,2.5);y=fadeout(y,.15)
        import pyloudnorm as pl
        z=y if y.shape[1]>n_(.5) else np.pad(y,((0,0),(0,n_(.5))))
        y=limit(y*10**((-16-pl.Meter(SR).integrated_loudness(z.T))/20),.86);sf.write(OUT+'voix_'+n+'.wav',y.T,SR,subtype='PCM_16')
        J[n]={'fichier':f'voix_{n}.wav','duree':round(y.shape[1]/SR,3),'parole':round(len(x)/SR,3),'role':r,'texte':t.replace('Sonné','Sonnez').replace('poing','Poing').replace('Ton pas','Ton Pas').replace('ombre','Ombre').replace('Ton nom','Ton Nom')}
    json.dump(J,open(OUT+'voix.json','w'),ensure_ascii=False,indent=1);print({k:(v['duree'],v['parole']) for k,v in J.items()})
