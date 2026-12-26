import sys,os
from ch3_lib import *
K=sys.argv[1]
if 'OUTD' in os.environ: import lib as _li; _li.OUT=os.environ['OUTD']
HAB=K.startswith('hab') or K in('maud','orm'); NOM=K; G_={'maud':'hab_1','orm':'hab_2'}.get(K,K)
F_=G_=='hab_1'
SC={'hab_1':{'Head':(1,1,1,None),'hand':(1.0,1.0,1.0,None)},
 'hab_2':{'spine_01':(1.26,1,1.34,None),'spine_02':(1.24,1,1.30,None),'spine_03':(1.2,1,1.22,None),'pelvis':(1.2,1,1.25,None),'clavicle':(1.12,1.08,1.12,None),'upperarm':(1.22,1,1.22,None),'lowerarm':(1.2,.96,1.2,None),'hand':(1.25,1.1,1.25,None),'thigh':(1.12,1,1.12,None),'calf':(1.1,1,1.1,None),'foot':(1.15,1.05,1.15,None),'ball':(1.15,1.05,1.15,None)},
 'hab_3':{'spine_01':(.92,.92,.95,None),'spine_02':(.90,.90,.92,None),'spine_03':(.86,.88,.88,None),'clavicle':(.86,.80,.86,None),'upperarm':(.95,.88,.95,None),'lowerarm':(.98,.86,.98,None),'hand':(1.12,1.05,1.12,None),'foot':(1.18,1.1,1.18,None),'ball':(1.18,1.1,1.18,None)},
 'hab_4':{'spine_03':(.98,1,1.05,None),'upperarm':(.92,1,.92,None),'lowerarm':(.92,1,.92,None),'thigh':(.95,1,.95,None)}}
arm,me=body(SC.get(G_,{}),F=F_)
if G_=='hab_4': moveb(arm,{'neck_01':(0,-.055,-.050),'Head':(0,-.125,-.105)})
B=lambda n: arm.data.bones[n].head_local
H=B('Head'); U=B('upperarm_l'); zn=B('neck_01').z; P=[]
def add(o,b,m):
    for x in (o if isinstance(o,(list,tuple)) else [o]):
        if b: bind(x,arm,b)
        x.data.materials.clear(); P.append((x,m))
gw=lambda W,G,*k: sum(W[:,G[x]] for x in k)
def mains(m,n=560,off=.003,prof=.05):
    for s in 'lr':
        if LOW: P.append((moufle(arm,s,1.18 if G_=='hab_2' else 1.),m)); continue
        q=1 if s=='l' else -1; x0=abs(B('hand_'+s).x)-prof; o=shell(me,arm,lambda v,W,G:(v[:,0]*q>x0),off,'main'+s,0,0); add(dec(o,n),None,m)
def pieds(m,n=360,off=.013,haut=.16):
    for s in 'lr':
        if LOW: P.append((bottine(arm,s),m)); continue
        o=shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'foot_'+s,'ball_'+s,'calf_'+s)>.5)&(v[:,2]<haut),off,'pied'+s,.010,3); add(dec(o,n),None,m)
def torse(m,n=700,off=.022,z=1.0,zh=9.):
    if LOW: off*=.35
    o=shell(me,arm,lambda v,W,G:(gw(W,G,'spine_01','spine_02','spine_03','clavicle_l','clavicle_r','pelvis','neck_01','upperarm_l','upperarm_r')>.5)&(v[:,2]>z)&(v[:,2]<zh)&(np.abs(v[:,0])<U.x+.03),off,'torse',0,10); add(dec(o,n),None,m)
def ceinture(z,rx,ry,r=.014,m='cuir',cy=.03,n=28): V,F=tube([(math.cos(a)*rx,cy+math.sin(a)*ry,z+.006*math.sin(a*2)) for a in np.linspace(0,2*math.pi,n+1)],[r]*(n+1),6,cap=False,ellip=(.6,1.7)); add(mk('ceint',V,F),'spine_01',m)
if G_=='hab_1':
    torse('laine'); add(jupe('robe',arm,1.19,.012,.128,.33,52,12,.015,.17,3,(1.06,.92),1.1),None,'laine'); ceinture(1.10,.148,.134,.015,'corde',.015)
    V,F=tube([(.055,-.122,1.10),(.062,-.150,.98),(.058,-.182,.86),(.066,-.20,.78)],[.009,.011,.010,.014],6); add(mk('bout',V,F),'pelvis','corde')
    for o in manches(arm,2,.066,.075): add(o,None,'laine')
    c=chale(U,zn+.03,.15,.34,.46,seed=4,pointu=.55,plis=.013,yav=.180,yar=.160); lie_epaules(c,arm,U); add(c,None,'chale')
    add(lie_capuche(capuche(H,.126,.262,.175,.185,seed=2),arm,H),None,'chale'); add(echarpe(H,1.,.088,2,3,-.085,.035,ep=.025),'neck_01','chale'); add(visage(H),'Head','vide')
    # fibule : anneau brisé
    V,F=tube([(math.cos(a)*.026,-.196,zn-.085+math.sin(a)*.026) for a in np.linspace(.4,2*math.pi-.4,18)],[.0055]*18,6); add(mk('fib',V,F),'spine_03','or'); mains('laineb'); pieds('cuir')
if G_=='hab_2':
    torse('laine',off=.013); add(jupe('manteau',arm,1.18,.47,.176,.285,48,8,.012,.13,5,(1.06,.96),1.0,11),None,'laine')
    for s in 'lr':
        o=shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'thigh_'+s,'calf_'+s)>.5)&(v[:,2]>.20)&(v[:,2]<.86),.018,'pant'+s,0,6); add(dec(o,420),None,'laineb')
        if LOW: P.append((bottine(arm,s,.36,1.12,.076),'cuir'))
        else: o=shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'calf_'+s,'foot_'+s,'ball_'+s)>.5)&(v[:,2]<.36),.024,'botte'+s,.012,4); add(dec(o,560),None,'cuir')
        for i in range(0 if LOW else 4): k=B('calf_'+s); V,F=tube([(k.x+math.cos(a)*(.080+.002*i),.075+math.sin(a)*(.092),.15+.05*i+.012*math.sin(a)) for a in np.linspace(0,2*math.pi,15)],[.008]*15,5,cap=False); add(mk('sangle',V,F),'calf_'+s,'corde')
    ceinture(1.08,.200,.186,.020,'cuir',.012)
    for x,y,z,r in((.15,-.155,.985,.050),(-.17,-.13,.98,.042)): V,F=dome((x,y,z),(x*.7,-1,0),r*1.15,r*.42,12,4,0,(1,1)); V[:,2]=z-.02+(V[:,2]-z)*1.25; add(mk('sac',V,F),'pelvis','cuir')
    for o in manches(arm,5,.086,.035,.013,sous=.10): add(o,None,'laine')
    for s in 'lr': W_=B('hand_'+s); q=1 if s=='l' else -1; V,F=tube([(W_.x-q*x,W_.y,W_.z) for x in(.10,.07,.03,.0)],[.074,.085,.084,.072],14,.05,3); add(mk('fourrure',V,F),'lowerarm_'+s,'toison')
    c=chale(U,zn+.03,.12,.27,.30,seed=9,plis=.011,yav=.235,yar=.200,r0=.105,arm_r=.105); lie_epaules(c,arm,U); add(c,None,'peler'); 
    V,F=tube([(math.cos(a)*.150,.02+math.sin(a)*.150,zn+.005+.016*math.sin(a)) for a in np.linspace(0,2*math.pi,29)],[.036+.007*math.sin(i*2.3) for i in range(29)],8,cap=False); LOW or add(mk('col',V,F),'spine_03','toison')
    add(lie_capuche(capuche(H,.136,.262,.165,.170,seed=6,pointe=.01,k=1.03),arm,H),None,'peler'); add(visage(H,1.04),'Head','vide'); add(echarpe((H[0],H[1],H[2]+.005),1.,.080,3,1,-.055,.042,ep=.029),'Head','echarpe'); mains('laineb',620)
if G_=='hab_3':
    k=1.30; torse('laine',500,.018); add(jupe('tunique',arm,1.12,.42,.122,.240,42,9,.015,.13,2,(1.14,.95),.72,10),None,'laine')
    for s in 'lr':
        o=shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'thigh_'+s,'calf_'+s)>.5)&(v[:,2]>.18)&(v[:,2]<.80),.014,'pant'+s,0,6); add(dec(o,320),None,'laineb')
        if LOW: P.append((bottine(arm,s,.30,1.12,.076),'cuir'))
        else: o=shell(me,arm,lambda v,W,G,s=s:(gw(W,G,'calf_'+s,'foot_'+s,'ball_'+s)>.5)&(v[:,2]<.30),.024,'botte'+s,.012,4); add(dec(o,460),None,'cuir')
    for o in manches(arm,7,.062,.075,.010): add(o,None,'laine')
    o=cape('cape',arm,.20,zn+.02,zn-.02,.19,5,20,14,back=.22,rond=1.); add(o,None,'cape')
    c=chale(U,zn+.045,.13,.27,.30,seed=12,plis=.012,yav=.165,yar=.175); lie_epaules(c,arm,U); add(c,None,'cape')
    Hh=(H[0],H[1],H[2]+.0); add(lie_capuche(capuche(Hh,.128,.262,.165,.165,-.075,k,seed=8,pointe=.02),arm,Hh,k),None,'cape'); add(visage(Hh,k),'Head','vide')
    V,F=tube(bez([(0,H[1]+.02*k,H[2]+.235*k),(0,H[1]+.17*k,H[2]+.31*k),(.01,H[1]+.27*k,H[2]+.24*k),(.02,H[1]+.27*k,H[2]+.06*k)],9),np.array([.050,.062,.060,.052,.042,.032,.023,.014,.004])*k,10); add(mk('queue',V,F),'Head','cape')
    add(echarpe((H[0],H[1],H[2]),k,.076,3,4,-.092,.036,ep=.026),'neck_01','echarpe')
    for q,l in((1,.36),(-1,.28)):
        y0=.19; V,F=tube([(q*.035+.02,-.165,zn-.02),(q*.055+.02,-y0-.012,zn-.10),(q*.050+.03,-y0-.02,zn-l*.65),(q*.062+.02,-y0-.028,zn-l)],[.030,.036,.038,.040],8,ellip=(.32,1.25)); o=mk('pan%d'%q,V,F); v=verts(o); t=np.clip((zn-.06-v[:,2])/.25,0,1); add(o,{'spine_03':1-t,'spine_01':t},'echarpe')
    mains('laineb',480,.005)
if G_=='hab_4':
    torse('laine',zh=1.525); add(jupe('manteau',arm,1.17,.10,.138,.32,50,11,.012,.18,11,(1.05,.95),1.05,12,.045),None,'laine'); ceinture(1.08,.160,.150,.015,'corde',.012)
    for o in manches(arm,11,.066,.055,.012): add(o,None,'laine')
    # bosse du dos + pèlerine
    c=chale(U,zn+.005,.13,.30,.42,cy=-.005,seed=15,plis=.014,yav=.175,yar=.235); v=verts(c); b=np.exp(-((v[:,2]-1.40)/.13)**2-(v[:,0]/.16)**2)*(v[:,1]>.05); v[:,1]+=.055*b; v[:,2]+=.03*b; setv(c,v); lie_epaules(c,arm,U); add(c,None,'peler')
    add(lie_capuche(capuche(H,.124,.250,.170,.195,-.115,seed=12,pointe=.0,evase=.4),arm,H),None,'peler'); add(visage(H),'Head','vide')
    # barbe : mèches d'étoffe grise, sans visage
    L=[]
    for i in range(9): a=(i-4)/4; L.append(tube(bez([(a*.050,H[1]-.085+.02*abs(a),H[2]+.015),(a*.060,H[1]-.125,H[2]-.05),(a*.035,H[1]-.125,H[2]-.14-.05*(1-abs(a))),(a*.016,H[1]-.115,H[2]-.19-.075*(1-abs(a)))],6),[.016,.022,.020,.015,.010,.002],6))
    V,F=merge(L); o=mk('barbe',V,F); recalc(o); add(o,'Head','barbe'); V,F=tube([(math.cos(a)*.104,.004+math.sin(a)*.100,zn+.004+.010*math.sin(a)) for a in np.linspace(0,2*math.pi,25)],[.034+.005*math.sin(i*2.1) for i in range(25)],7,cap=False); add(mk('col',V,F),'spine_03','peler'); mains('laineb'); pieds('cuir')
gris=((.060,.058,.055),(.150,.144,.134)); brun=((.060,.042,.028),(.155,.112,.075)); vert=((.038,.060,.055),(.085,.130,.118)); OR=(.52,.34,.11)
C={'hab_1':{'laine':(*gris,dict(galon=(.10,.155,OR))),'chale':(*vert,dict(rayures=None)),'laineb':((.05,.045,.04),(.12,.105,.09),{})},
 'maud':{'laine':((.075,.082,.062),(.185,.195,.150),dict(galon=(.10,.17,(.13,.27,.20)))),'chale':((.12,.105,.082),(.31,.28,.225),{}),'laineb':((.05,.06,.045),(.12,.14,.10),{})},
 'hab_2':{'laine':(*brun,dict(galon=(.515,.555,(.30,.24,.16)))),'peler':((.040,.038,.037),(.105,.10,.094),{}),'laineb':((.045,.043,.042),(.10,.096,.09),{}),'echarpe':((.036,.058,.054),(.09,.135,.122),dict(rayures=((.25,.22,.17),38.))),'toison':((.16,.135,.105),(.36,.32,.26),dict(plis=.4))},
 'orm':{'laine':((.030,.026,.024),(.085,.070,.060),dict(galon=(.515,.555,OR))),'peler':((.055,.034,.026),(.128,.076,.052),{}),'laineb':((.03,.027,.025),(.075,.066,.058),{}),'echarpe':((.13,.115,.09),(.32,.285,.23),{}),'toison':((.05,.042,.035),(.14,.115,.09),dict(plis=.4))},
 'hab_3':{'laine':((.095,.085,.070),(.235,.212,.175),dict(galon=(.435,.475,OR))),'cape':((.036,.056,.056),(.082,.124,.120),dict(galon=(.09,.15,(.34,.30,.23)))),'laineb':((.055,.045,.036),(.13,.105,.082),{}),'echarpe':((.36,.215,.055),(.70,.45,.135),dict(rayures=((.42,.26,.075),44.),givre=.0))},
 'hab_4':{'laine':((.052,.046,.040),(.135,.120,.102),dict(rapiece=((.17,.115,.066),(.060,.095,.086)))),'peler':((.075,.070,.064),(.185,.175,.158),dict(rapiece=((.115,.075,.045),(.21,.19,.155)))),'laineb':((.05,.044,.038),(.12,.105,.09),{}),'barbe':((.20,.19,.175),(.46,.44,.41),dict(plis=.8))}}[K]
FN={k:(lambda m,v=v:m_laine(m,v[0],v[1],**{a:b for a,b in v[2].items() if b is not None})) for k,v in C.items()}
FN.update(cuir=m_cuir,vide=m_vide,corde=lambda m:m_laine(m,(.12,.085,.05),(.27,.20,.125),plis=.2,givre=0.),**{'or':lambda m:m_or(m,(.62,.42,.15),(.13,.09,.045),26.,(.22,.24,.20),.10)})
ks=list(dict.fromkeys(m for _,m in P)); M={k:bpy.data.materials.new(k) for k in ks}
for o,k in P:
    o.data.materials.clear(); o.data.materials.append(M[k])
    for l in [l.name for l in o.data.uv_layers]: o.data.uv_layers.remove(o.data.uv_layers[l])
bpy.data.objects.remove(me); print({o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o,_ in P}); LOW and fond([o for o,_ in P],int(os.environ['LOW'])); O=join([o for o,_ in P],K)
if LOW:
    import lib, armure
    newuv(O,range(len(O.data.polygons)),.9); N='foule_'+os.environ['NF']; lib.OUT=S_=os.environ['SORTIE']; bake(O,[FN[k](M[k]) for k in ks],N,512); export(arm,O,N); sys.exit(0)
dec(O,9000)
newuv(O,range(len(O.data.polygons))); bake(O,[FN[k](M[k]) for k in ks],K,1024); export(arm,O,K)
render(PV+K+'.png',[((0,-4.7,1.3),(0,0,1.0),60),((2.7,3.3,1.8),(0,0,1.0),60),((.6,-1.7,1.72),(0,0,1.6),62)],spp=16)
