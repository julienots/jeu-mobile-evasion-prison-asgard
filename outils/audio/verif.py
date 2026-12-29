"""Contrôle technique : pics, attaque, écrêtage, raccords de boucle."""
import glob,os,numpy as np,soundfile as sf
from voir import load
A='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/audio/';pb=[];tot=0;L={}
for p in sorted(glob.glob(A+'*.*')):
    n=os.path.basename(p)
    if not n.endswith(('.wav','.ogg')): continue
    x,sr=load(p);m=np.abs(x).max(0);pk=20*np.log10(m.max()+1e-9);tot+=os.path.getsize(p);L[n]=x.shape[1]/sr
    pre=np.argmax(m>.01*m.max())/sr*1000;flat=int((np.diff(np.nonzero(m>.999*m.max())[0])==1).sum())
    r=[]
    if pk>-1: r.append(f'pic {pk:.2f}')
    if flat>8: r.append(f'plateau {flat}')
    if not np.isfinite(x).all(): r.append('NaN')
    loop=n.startswith(('amb_','mus_')) and n[4:-4] not in ('film','mort','victoire','souvenir','etoile','hiver') or n in('chaine_tension.wav','foyer_boucle.wav','chute_vent.wav','foule_murmure.wav')
    if not loop and n!='mus_film.ogg' and pre>10 and not n.startswith(('coup_vide','lance','coup_lourd','lueur_s','lueur_a','soleil','fleche','voix')): r.append(f'attaque {pre:.0f} ms')
    if not loop and m[-40:].max()>.01*m.max(): r.append('fin coupée')
    if loop:
        j=np.concatenate([x[:,-sr//2:],x[:,:sr//2]],1);d=np.abs(np.diff(j,2,axis=1)).max(0);c=len(d)//2;w=d[c-30:c+30].max();q=np.quantile(np.abs(np.diff(x,2,axis=1)).max(0),.9995)
        e=lambda a:np.sqrt((a**2).mean())+1e-9;s=20*np.log10(e(x[:,:sr//10])/e(x[:,-sr//10:]));print(f'boucle {n:20s} {L[n]:7.3f}s saut/99.95e centile {w/q:.2f}  écart niveau {s:+.1f} dB')
        if w>1.6*q: r.append('clic au raccord')
    if r: pb.append((n,r))
print(len(L),'fichiers',round(tot/1e6,1),'Mo');print('PROBLÈMES',*pb,sep='\n ') if pb else print('aucun problème')
