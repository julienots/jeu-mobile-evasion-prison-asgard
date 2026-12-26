"""Planche de spectrogrammes. python3 voir.py sortie.png fichier..."""
import sys,subprocess,numpy as np,matplotlib;matplotlib.use('Agg');import matplotlib.pyplot as plt,io,soundfile as sf
def load(p):
    if p.endswith('.wav'): x,sr=sf.read(p,always_2d=True);return x.T,sr
    b=subprocess.run(['ffmpeg','-loglevel','error','-i',p,'-f','wav','-'],capture_output=True).stdout;x,sr=sf.read(io.BytesIO(b),always_2d=True);return x.T,sr
if __name__=='__main__':
    fs=sys.argv[2:];c=1 if len(fs)<=4 else 6;r=-(-len(fs)//c)
    fig,ax=plt.subplots(r,c,figsize=(17,(3.2 if c==1 else 2.1)*r),squeeze=False)
    for a in ax.flat: a.axis('off')
    for a,p in zip(ax.flat,fs):
        x,sr=load(p);a.axis('on');m=x.mean(0)
        a.specgram(m+1e-9,NFFT=2048,noverlap=1024 if len(m)<2e6 else 0,Fs=sr,cmap='magma',vmin=-130,vmax=-30);a.set_yscale('symlog',linthresh=200);a.set_ylim(20,18000)
        b=a.twinx();k=max(1,len(m)//1500);e=np.abs(m[:len(m)//k*k]).reshape(-1,k).max(1);b.plot(np.arange(len(e))*k/sr,e,c='cyan',lw=.6);b.set_ylim(0,2);b.axis('off')
        a.set_title(p.split('/')[-1],fontsize=8);a.tick_params(labelsize=6)
    plt.tight_layout();plt.savefig(sys.argv[1],dpi=75)
