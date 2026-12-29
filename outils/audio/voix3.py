"""Voix du chapitre III. Textes : jeu/assets/textes3.json. python3 voix3.py brut|mix [clé,clé]
brut : plusieurs prises par réplique, la mieux comprise par transcription est gardée ; mix : traitement par personnage."""
import json,sys,os,re,unicodedata,zlib,numpy as np,scipy.signal as S,soundfile as sf
import dsp,voix; from dsp import *; from voix import shift,chuchote,eq,pad,lent
from difflib import SequenceMatcher
T3=json.load(open('/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/textes3.json'));B3='/opt/tk/voix/brut3/';os.makedirs(B3,exist_ok=True)
VO={'aube':'F3','halvar':'M4','liv':'F4','enfant':'F2','maud':'F2','orm':'M3','vieux':'M1','vieille':'F5','femme':'F5','homme':'M1','garde':'M2','fin':'M5'}
VI={'aube':.76,'halvar':.84,'liv':.84,'enfant':.95,'maud':.80,'orm':.84,'vieux':.74,'vieille':.70,'femme':.84,'homme':.86,'garde':.80,'fin':.70}
# scène : (vitesse x, demi-tons, effort -1 murmure .. +1 crié)
def jeu(k,r):
    s=k.split('_')[0]
    if s=='g3': return (1.12,1.5,1.) if r=='liv' else (1.05,1.,.8)
    if k in('g4_e','g4_c','g4_d'): return .92,0,-.75
    if s=='g4': return .94,0,-.55
    if s=='g1': return (.94,0,-.25) if r in('aube','liv') else (1.04,.6,.6)
    if s=='g5': return (1.08,1.2,.9) if k=='g5_a' else (.93,-.4,-.25)
    if s=='g6': return .92,0,-.35
    if k in('m5_c','m2_b','m4_a','m4_b'): return 1.14,1.6,1.
    if s=='m5': return 1.,.4,.45
    if k in('m2_c','m3_d'): return 1.08,.4,.3
    if s=='m6': return .94,0,-.2
    if k=='u_chute': return .93,1.,.35
    if s=='u' and 'merci' not in k: return 1.16,1.8,1.
    if s=='u': return .96,0,-.2
    if k.startswith('p_peur'): return 1.1,.8,.1
    if k.startswith('p_ami_2'): return 1.1,.8,.8
    if s in('a1','a2','a5','a8') and k.endswith('_b'): return .92,-.2,-.35
    return 1.,0,0.
DIT={}   # texte prononcé quand la synthèse bute (l'affiché ne change pas)
if os.path.exists(B3+'dit.json'): DIT=json.load(open(B3+'dit.json'))
c_=lambda t:re.sub(r' +',' ',re.sub(r'[^a-z0-9 ]',' ',unicodedata.normalize('NFD',t.lower()).encode('ascii','ignore').decode())).strip()
def cles():
    f=sys.argv[2].split(',') if len(sys.argv)>2 and sys.argv[2]!='reste' else None
    return [k for k in T3 if f is None or any(k.startswith(x) for x in f)]
def entends(W,x,sr):
    y=S.resample_poly(x,16000,sr).astype('float32');return ' '.join(g.text for g in W.transcribe(np.r_[np.zeros(3000,'f4'),y,np.zeros(6000,'f4')],language='fr',beam_size=3)[0]).strip()
def brut(prises=4):
    from supertonic import TTS; from faster_whisper import WhisperModel
    T=TTS(intra_op_num_threads=2)
    for k,i,t in(('g6_c',0,'Non.'),('g6_c',1,'Dors.'),('g6_e',0,'Moi.')): np.random.seed(31);sf.write(B3+f'{k}_{i}.wav',T.synthesize(t,T.get_voice_style('M5'),lang='fr',total_steps=24,speed=.7)[0].squeeze(),T.sample_rate)   # la pierre : mot par mot
    W=WhisperModel('small',compute_type='int8',cpu_threads=2);R=json.load(open(B3+'brut.json')) if os.path.exists(B3+'brut.json') else {}
    for k in cles():
        if 'reste' in sys.argv and os.path.exists(B3+k+'.wav'): continue
        r,t=T3[k];d=DIT.get(k,t);v=VI[r]*jeu(k,r)[0];best=(-1,)
        for q in range(prises):
            np.random.seed(31+q*17);w,_=T.synthesize(d,T.get_voice_style(VO[r]),lang='fr',total_steps=24,speed=max(v,.7));x=w.squeeze().astype(float);x=lent(x,T.sample_rate,min(1,v/.7)*(.92 if len(d)<14 else 1))
            h=entends(W,x,T.sample_rate);s=SequenceMatcher(None,c_(d),c_(h)).ratio()
            if s>best[0]: best=(s,x,h)
            if s>.985: break
        sf.write(B3+k+'.wav',best[1],T.sample_rate);R[k]=[round(best[0],2),best[2]]
        json.dump(R,open(B3+'brut.json','w'),ensure_ascii=False,indent=0)
        if best[0]<.93: print(k,round(best[0],2),d,'|',best[2],flush=True)
    json.dump(R,open(B3+'brut.json','w'),ensure_ascii=False,indent=0);print('brut',len(R),'moyenne',round(np.mean([a[0] for a in R.values()]),3))
def tremble_(x,f=5.4,p=.012,a=.16):
    """voix âgée : hauteur et volume qui chevrotent, irrégulièrement"""
    n=len(x);t=np.arange(n)/SR;l=np.interp(t,np.arange(0,t[-1]+.6,.3),dsp.rng.uniform(.3,1,len(np.arange(0,t[-1]+.6,.3))));ph=2*np.pi*f*t+1.5*np.sin(2*np.pi*.6*t)
    d=p/(2*np.pi*f)*SR*np.sin(ph)*l;return np.interp(np.arange(n)+d,np.arange(n),x)*(1-a*l*(.5+.5*np.sin(ph+1)))
def souffle(x,g):
    c=chuchote(x);m=min(len(x),len(c));c=c[:m]/np.sqrt((c[:m]**2).mean());return x[:m]*(1-.35*g)+hp(c,500)*np.sqrt((x**2).mean())*g
def crie(x,e):
    """effort : le timbre se tend, le médium passe devant, la dynamique se serre"""
    x=x/np.abs(x).max();y=x+e*.9*bp(x,1100,3600,1)-e*.35*lp(x,260,1);return sat(y/np.abs(y).max(),1+1.5*e)
def pers(k,r,x):
    _,dt,e=jeu(k,r);x=x/np.abs(x).max();P=lambda y,s:shift(y,s,False)
    if r=='aube': y=P(x,-.8+dt);ro=('cath',.10)
    elif r=='halvar': y=shift(x,-1.6);y=P(y,-.6+dt) if dt else P(y,-.6);y=y+.16*lp(shift(x,-13.6),900)[:len(y)] if len(shift(x,-13.6))>=len(y) else y;ro=('cath',.09)
    elif r in('liv','enfant'): y=shift(x,2.6 if r=='liv' else 3.2);y=P(y,2.4+dt*.7);y=y-.35*lp(y,230,1);ro=('plate',.07)
    elif r=='maud': y=shift(x,-1.2);y=P(y,-.8+dt);y=eq(y,1700,3);ro=('plate',.09)
    elif r=='orm': y=shift(x,-2.6);y=P(y,.4+dt);y=sat(y,1.3);ro=('cell',.10)
    elif r=='vieux': y=tremble_(P(shift(x,-1.4),-2.6+dt),5.2,.012,.18);y=souffle(y,.16);ro=('plate',.08)
    elif r=='vieille': y=tremble_(P(shift(x,.4),-1.6),5.,.018,.26);y=souffle(y,.30);ro=('plate',.06)
    elif r=='femme': y=P(shift(x,.5),1.+dt);ro=('plate',.10)
    elif r=='homme': y=P(shift(x,.4),.4+dt);ro=('plate',.10)
    elif r=='garde': y=P(shift(x,-.6),-.2);y=eq(y,800,2);ro=('cell',.09)
    elif r=='fin':   # la pierre parle : grand corps, octave du dessous, grain de roche dans l'enveloppe
        y=shift(shift(x,-1.5),-3.,False);s=shift(x,-16.5);m=min(len(y),len(s));y=y[:m]+.35*lp(s[:m],420);en=np.sqrt(np.maximum(lp(y**2,14),0));en/=en.max()
        g=grains(m/SR+.01,220*np.clip(en[np.minimum(np.arange(n_(m/SR+.01)),m-1)],0,1)+.01,(160,1500),(.003,.02))[:m];g/=np.abs(g).max()+1e-9
        y=y/np.abs(y).max()+.09*g*en+.18*np.sin(2*np.pi*41*np.arange(m)/SR)*en;y=sat(y,1.2);y=y+.8*hp(y,1200);return reverb(pad(y,.1),'cath',.13)
    if e>0: y=crie(y,e)
    elif e<0: y=souffle(lp(y,9000),-.42*e)
    y=np.asarray(y);y=pad(y,.1)
    if e>=.8: ro=(ro[0],ro[1]*1.5)
    if e<=-.5: ro=(ro[0],ro[1]*.7)
    return reverb(y,*ro)
def mots(k,i):
    x,_=sf.read(B3+f'{k}_{i}.wav');return fadeout(trim(x,.004),.03)
LE={'g6_f':.76,'g6_g':.80,'g1_e':.84,'g6_a':.88,'g6_b':.82}
def mix():
    import pyloudnorm as pl;P=OUT+'voix3.json';J=json.load(open(P)) if os.path.exists(P) else {}
    for k in cles():
        r,t=T3[k];e=jeu(k,r)[2];dsp.seed(zlib.crc32(k.encode())%10**6);x,sr=sf.read(B3+k+'.wav');assert sr==SR
        x=np.r_[np.zeros(n_(.012)),fadein(trim(x,.003),.002)];q=np.nonzero(np.abs(x)>.006*np.abs(x).max())[0];x=fadeout(x[:q[-1]+n_(.05)],.03)
        if k=='g6_c':   # deux mots, un silence entre les deux
            x=np.r_[lent(mots(k,0),SR,.72),np.zeros(n_(.75)),lent(mots(k,1),SR,.70)]
        elif k=='g6_e': x=lent(mots(k,0),SR,.70)
        elif k in LE: x=lent(x,SR,LE[k])
        y=cut_tail(hp(pers(k,r,x),45 if r!='fin' else 34),-40 if r!='fin' else -52);y=comp(y/np.abs(y).max(),.3,2.5);y=fadeout(y,.35 if y.shape[1]>SR*1.6 else .12);z=y if y.shape[1]>n_(.5) else np.pad(y,((0,0),(0,n_(.5))))
        l=-16+(1. if e>=.8 else -1.5*(e<=-.5)) +(1. if r=='fin' else 0);y=limit(y*10**((l-pl.Meter(SR).integrated_loudness(z.T))/20),.86);y=y.mean(0)*1.06;y=y*min(1,.88/np.abs(y).max());sf.write(OUT+'voix_'+k+'.wav',y,SR,subtype='PCM_16')
        J[k]={'fichier':f'voix_{k}.wav','duree':round(len(y)/SR,3),'parole':round(len(x)/SR,3),'role':r,'texte':t}
    json.dump(J,open(P,'w'),ensure_ascii=False,indent=1);print('mix',len(J))
def verif():
    from faster_whisper import WhisperModel;from choix_voix import f0
    W=WhisperModel('small',compute_type='int8',cpu_threads=2);J=json.load(open(OUT+'voix3.json'));m=[]
    for k in cles():
        x,sr=sf.read(OUT+'voix_'+k+'.wav',always_2d=True);x=x.mean(1);h=entends(W,x,sr);s=SequenceMatcher(None,c_(T3[k][1]),c_(h)).ratio();m.append(s)
        if s<.9 or T3[k][0] in('fin','vieille'): print(k,T3[k][0],round(s,2),J[k]['duree'],f0(x,sr),T3[k][1],'|',h,flush=True)
    print('verif',len(m),round(float(np.mean(m)),3))
if __name__=='__main__': {'brut':brut,'mix':mix,'verif':verif}[sys.argv[1]]()
