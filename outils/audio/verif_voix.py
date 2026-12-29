"""Intelligibilité par transcription, avant et après traitement."""
import sys,json,soundfile as sf,scipy.signal as S
from faster_whisper import WhisperModel
from difflib import SequenceMatcher
import unicodedata,re
W=WhisperModel('small',compute_type='int8',cpu_threads=2);A='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/audio/';J=json.load(open(A+'voix.json'))
c=lambda t:re.sub(r'[^a-z ]','',unicodedata.normalize('NFD',t.lower()).replace("'",' '))
for n,v in J.items():
    if len(sys.argv)>1 and n not in sys.argv[1].split(','): continue
    o=[]
    for p in ('/opt/tk/voix/brut/'+n+'.wav',A+v['fichier']):
        x,sr=sf.read(p,always_2d=True);y=S.resample_poly(x.mean(1),160,int(sr/100)).astype('float32')
        t=' '.join(g.text for g in W.transcribe(y,language='fr',beam_size=3)[0]).strip();o.append((round(SequenceMatcher(None,c(v['texte']),c(t)).ratio(),2),t))
    print(n,v['duree'],v['parole'],'|',*o[0],'|',*o[1],flush=True)
