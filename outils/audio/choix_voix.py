"""Casting : hauteur et intelligibilité de chaque voix Supertonic 3 en français."""
import numpy as np,scipy.signal as S
from supertonic import TTS
from faster_whisper import WhisperModel
from difflib import SequenceMatcher
T=TTS(intra_op_num_threads=2);W=WhisperModel('small',compute_type='int8',cpu_threads=2)
P="Le rocher s'est levé. Tu n'as plus de nom. Asgard a froid."
def f0(x,sr):
    r=[]
    for i in range(0,len(x)-4096,2048):
        s=x[i:i+4096]*np.hanning(4096)
        if s.std()<.015: continue
        a=np.fft.irfft(abs(np.fft.rfft(s,16384))**2)[:4096];lo,hi=int(sr/350),int(sr/60);k=lo+a[lo:hi].argmax()
        if a[k]>.35*a[0]: r.append(sr/k)
    return round(np.median(r)) if r else 0
if __name__=='__main__':
    for v in ['M1','M2','M3','M4','M5','F1','F2','F3','F4','F5']:
        w,d=T.synthesize(P,T.get_voice_style(v),lang='fr',total_steps=16,speed=.92);x=w.squeeze();sr=T.sample_rate
        y=S.resample_poly(x,16000,sr).astype('float32');t=' '.join(g.text for g in W.transcribe(y,language='fr')[0]).strip()
        print(v,sr,f0(x,sr),round(len(x)/sr,2),round(SequenceMatcher(None,P.lower(),t.lower()).ratio(),2),t,flush=True)
