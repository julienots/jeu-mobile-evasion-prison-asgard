"""Génère plusieurs prises par réplique et garde la plus intelligible (whisper), à débit posé."""
import sys,shutil,numpy as np,soundfile as sf,scipy.signal as S,unicodedata,re
from voix import *; from supertonic import TTS; from faster_whisper import WhisperModel
from difflib import SequenceMatcher
T=TTS(intra_op_num_threads=1);W=WhisperModel('small',compute_type='int8',cpu_threads=1)
c=lambda t:re.sub(r'[^a-z ]','',unicodedata.normalize('NFD',t.lower()).replace("'",' ')).strip()
A={'film_4a':"Ton poing !",'film_4b':"Ton pas !",'film_4c':"Ton ombre !",'film_4d':"Ton nom !",'lueur_1':"Tire !",'lueur_5':"Saute !",'boss_mort':"Mon soleil !"}
def ecoute(x,sr):
    y=np.r_[np.zeros(6000),S.resample_poly(x,160,sr//100),np.zeros(6000)].astype('float32')
    s=list(W.transcribe(y,language='fr',beam_size=3,condition_on_previous_text=False)[0]);return ' '.join(g.text for g in s).strip(),(np.mean([g.avg_logprob for g in s]) if s else -9)
if __name__=='__main__':
    p,q=int(sys.argv[1]),int(sys.argv[2])
    for n,(r,t,v) in [i for i in L.items() if len(sys.argv)<4 or i[0] in sys.argv[3].split(',')][p::q]:
        court=len(t)<16;b=None
        for k in range(7 if court else 3):
            np.random.seed(20+k);tx=[t,A.get(n,t)][k%2]
            w,_=T.synthesize(tx,T.get_voice_style(VOIX[r]),lang='fr',total_steps=24,speed=max(v,.7));x=lent(trim(w.squeeze().astype(float),.02),T.sample_rate,.82 if court else min(1,v/.7)*.94) if False else w.squeeze().astype(float)
            h,lpb=ecoute(x,T.sample_rate);s=SequenceMatcher(None,c(t),c(h)).ratio()+.15*max(lpb,-2)
            if b is None or s>b[0]: b=(s,h,x)
            if s>(.88 if court else .9): break
        f=f'/tmp/lent{p}.wav';sf.write(f,b[2],T.sample_rate);tempo=(1. if n in ('film_4b','film_4d','lueur_5') else .88) if court else .92
        subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f,'-af',f'rubberband=tempo={tempo}:formant=preserved:pitchq=quality',BRUT+n+'.wav'],check=True)
        x,sr=sf.read(BRUT+n+'.wav');print(n,'| essais',k+1,'|',b[1],'| ralenti:',ecoute(x,sr)[0],flush=True)
