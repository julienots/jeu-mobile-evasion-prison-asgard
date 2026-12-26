"""Ciels des univers : nébuleuses (les étoiles sont faites par le shader)"""
from mondes import * 
def ciel(n,A,B,C,s,den,noir):
    q=P*1.5;w=np.stack([fbm(q+k*13,5,s+k) for k in range(3)],-1);w2=np.stack([fbm(q+2.6*w+k*5,5,s+9+k) for k in range(3)],-1);f=fbm(q+2.9*w2,7,s+20);r=fbm(q*1.6+2.2*w2,6,s+30,ridge=True)
    band=np.exp(-((P@np.array([.35,.86,-.36],np.float32)+.35*(w[...,0]-.5))/.42)**2);d=ss(f,.38,.80)*(.25+.95*band)*den;c=mix(A,B,ss(w2[...,0],.38,.64));c=mix(c,C,ss(r,.52,.80)*.85)
    p=ss(fbm(q*2.3+1.7*w,6,s+40),.50,.66)*band*.85;x=c*(d*(1-p))[...,None]*1.25+np.asarray(noir)
    rng=np.random.default_rng(s);x=x+rng.uniform(-.5,.5,x.shape)*.006;Image.fromarray((np.clip(x,0,1)**(1/2.2)*255+.5).astype(np.uint8)).save(OUT+f'ciel_{n}.jpg',quality=92);print(n,flush=True)
if __name__=='__main__':
    L={'verre':((.02,.16,.15),(.10,.42,.34),(.85,.92,.74),300,1.,(.002,.006,.007)),'forge':((.20,.035,.012),(.62,.20,.045),(1.,.72,.34),340,1.05,(.007,.003,.002)),
       'blanc':((.80,.76,.66),(.93,.90,.82),(.38,.33,.26),380,.95,(.42,.39,.34)),'trame':((.05,.045,.04),(.22,.19,.15),(.70,.62,.48),420,.55,(.001,.001,.001))}
    for k,v in L.items(): ciel(k,*v)
