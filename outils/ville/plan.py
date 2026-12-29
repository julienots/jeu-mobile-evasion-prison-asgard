"""Plan de la ville : hauteurs, rues, bâtiments, lieux. Sorties : ville.json, ville_sol.png. x=est, z=sud, y=haut."""
import numpy as np, json, math, random, base64, os, sys
from PIL import Image
J='/home/user/jeu-mobile-evasion-prison-asgard/jeu/assets/'; R=random.Random(77); rng=np.random.default_rng(5)
N=385; PAS=4.0; D=(N-1)*PAS/2
def bruit(X,Z,e,s):
    r=np.random.default_rng(s); G=r.random((64,64)); x=X/e+31.3; z=Z/e+17.7; i=np.floor(x).astype(int); j=np.floor(z).astype(int); f=x-i; g=z-j; f=f*f*(3-2*f); g=g*g*(3-2*g); a=lambda p,q:G[(j+q)%64,(i+p)%64]
    return (a(0,0)*(1-f)+a(1,0)*f)*(1-g)+(a(0,1)*(1-f)+a(1,1)*f)*g
def fbm(X,Z,e,s,o=4): return sum(bruit(X,Z,e/2**k,s+k)*.5**k for k in range(o))/sum(.5**k for k in range(o))
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
Q=[(0,0,0,130),(330,40,-10,130),(40,310,8,140),(-320,60,14,140),(-30,-335,52,120)] # x,z,alt,rayon
def base(X,Z):
    r=np.hypot(X,Z); th=np.degrees(np.arctan2(Z,X))
    w=np.zeros_like(X); h=np.zeros_like(X)
    for x,z,a,ra in Q: k=1/(np.maximum(np.hypot(X-x,Z-z)-ra*.45,8)**2.6); w+=k; h+=k*a
    ville=h/w
    # dehors : collines, crêtes au nord
    deh=10+fbm(X,Z,150,3)*46-14+ss(430,700,-Z+np.abs(X)*.25)*95*(.35+fbm(X,Z,110,9))
    dl=np.hypot(X+150,(Z-590)*1.15); deh=deh*ss(95,150,dl)+(-3)*(1-ss(95,150,dl))
    de=np.hypot(X-330,Z-480); deh=deh*(.35+.65*ss(60,170,de))+6*(.65-.65*ss(60,170,de))
    k=ss(425,500,r); H=ville*(1-k)+deh*k
    # bords : le vide
    bord=735+(fbm(X,Z,120,21)-.5)*110; H=H-ss(bord-34,bord+26,r)**2*260
    s=np.where((th>-24)&(th<30),1.,0.)
    lx=368+8*np.sin(Z*.045)+5*np.sin(Z*.13)            # quai du Port
    ang=ss(-30,-22,th)*(1-ss(28,36,th)); H=H-ss(lx,lx+16,X)*ang*260
    return H
gx=np.linspace(-D,D,N); X,Z=np.meshgrid(gx,gx); H=base(X,Z)
RINGS=[(60,13),(120,11),(185,10),(250,10),(330,11),(400,10)]
RAD=[0,35,68,95,125,155,180,212,242,266,300,334]; LR=9.0
LIEUX={"foyers":[["Le Cœur",0,-40,0],["Le Port",296,-14,1.57],["Les Toits de Verre",78,318,3.14],["La Forge",-318,18,-1.57],["Les Hauts",58,-318,0]],
"beffrois":[["Beffroi du Marché",-92,88],["Beffroi des Quais",232,-140],["Beffroi des Serres",176,232],["Beffroi du Puits",-196,262],["Beffroi des Cendres",-300,-150],["Beffroi du Col",176,-320]],
"palais":[-30,-398],"cloche":[-30,-330],"serre":[20,322],"tour":[-292,88]}
plats=[] # x,z,rayon plein, rayon fondu, hauteur ou None
def plat(x,z,a,b,h=None): plats.append((x,z,a,b,h))
plat(0,0,46,70,0); 
for n,x,z,a in LIEUX["foyers"]: plat(x,z,13,22)
for n,x,z in LIEUX["beffrois"]: plat(x,z,11,18)
plat(-30,-398,44,60,56); plat(-30,-330,33,46,52); plat(20,322,20,30); plat(-292,88,13,22); plat(-320,60,30,46,14)
def h_at(x,z,A=None):
    A=H if A is None else A; u=min(max((x+D)/PAS,0),N-1.001); v=min(max((z+D)/PAS,0),N-1.001); i=int(u);j=int(v);f=u-i;g=v-j
    # même découpe en triangles que le maillage
    a,b,c,d=A[j,i],A[j,i+1],A[j+1,i],A[j+1,i+1]
    return float(a+(b-a)*f+(c-a)*g if f+g<1 else d+(c-d)*(1-f)+(b-d)*(1-g))
def aplatit(H,L):
    H=H.copy()
    for x,z,a,b,h in L:
        h=h_at(x,z,H) if h is None else h; r=np.hypot(X-x,Z-z); k=1-ss(a,b,r); H=H*(1-k)+h*k
    return H
H=aplatit(H,plats)
M=json.load(open(J+'env/ville_modules.json')) if os.path.exists(J+'env/ville_modules.json') else {}
DEF={"v_maison_1":(5,6),"v_maison_2":(5.5,6.5),"v_maison_3":(6,7),"v_maison_4":(6.5,7.5),"v_maison_5":(7,8),"v_maison_6":(7,9),"v_haute_1":(6,6),"v_haute_2":(6.5,6.5),"v_haute_3":(7,7),"v_halle":(7,17),"v_serre":(9,14),"v_atelier":(8,9),"v_cheminee":(4,4),"v_tente":(3,4)}
def emp(m): return (M[m]["x"],M[m]["z"]) if m in M else DEF.get(m,(4,4))
def rue(x,z):
    """distance signée au bord de la rue la plus proche (négatif = sur la rue)"""
    r=math.hypot(x,z); a=math.degrees(math.atan2(z,x)); d=1e9
    if r<48: return r-48
    for q,l in RINGS: d=min(d,abs(r-q)-l/2)
    for t in RAD:
        da=(a-t+180)%360-180
        if abs(da)<60 and 40<r<440: d=min(d,abs(math.sin(math.radians(da))*r)-LR/2)
    return d
occ=[] # x,z,rayon
def libre(x,z,r): return all((x-a)**2+(z-b)**2>(r+c)**2 for a,b,c in occ)
for n,x,z,a in LIEUX["foyers"]: occ.append((x,z,15))
for n,x,z in LIEUX["beffrois"]: occ.append((x,z,13))
occ+=[(-30,-398,46),(-30,-330,36),(20,322,22),(-292,88,15),(0,0,50),(-322,54,27),(50,318,22),(40,300,14)]
def quartier(x,z):
    b=min(range(5),key=lambda i:math.hypot(x-Q[i][0],z-Q[i][1])*(1.25 if i==0 else 1)); return b
O=[] # [module, x,y,z, rot(rad), echelle, quartier, teinte]
MIX={0:["v_maison_1","v_maison_2","v_maison_3","v_maison_4","v_maison_5","v_maison_6","v_haute_1","v_haute_2","v_haute_3"],1:["v_maison_1","v_maison_2","v_maison_3","v_halle","v_tente","v_haute_1"],2:["v_maison_2","v_maison_4","v_maison_5","v_serre","v_haute_2"],3:["v_atelier","v_atelier","v_maison_3","v_maison_6","v_halle","v_cheminee"],4:["v_haute_1","v_haute_2","v_haute_3","v_maison_6","v_maison_5"]}
pads=[]
def ajoute(m,x,z,a,s=1.0,pad=True,r=None):
    ex,ez=emp(m); ex*=s; ez*=s; rr=math.hypot(ex,ez)*.80 if r is None else r
    if not libre(x,z,rr*.92): return False
    if h_at(x,z)<-40: return False
    occ.append((x,z,rr*.92)); O.append([m,x,0,z,a,s,quartier(x,z)]); 
    if pad: pads.append((x,z,rr*.8,rr*1.25,None))
    return True
for q,l in RINGS:
    for cote in (-1,1):
        if q==400 and cote==1: continue
        a=R.uniform(0,3)
        while a<360:
            t=math.radians(a); x0,z0=q*math.cos(t),q*math.sin(t); k=quartier(x0,z0); m=R.choice(MIX[k]); s=R.uniform(.92,1.12); ex,ez=emp(m); rr=q+cote*(l/2+ez*s+1.0); x,z=rr*math.cos(t),rr*math.sin(t); w=2*ex*s+R.uniform(.6,3.5)
            da=math.degrees(w/rr); ok=R.random()<(.95 if q<300 else .84)
            # pas sur un rayon, pas dans le vide
            if ok and all(abs(math.sin(math.radians((a-tt+180)%360-180))*rr)>LR/2+ex*s+.4 or abs((a-tt+180)%360-180)>60 for tt in RAD) and h_at(x,z)>-40 and h_at(x+8*math.cos(t),z+8*math.sin(t))>-40:
                # façade (-Z local) vers la rue : direction rue = -cote*(cos,sin)
                dx,dz=-cote*math.cos(t),-cote*math.sin(t); ajoute(m,x,z,math.atan2(-dx,-dz)+R.uniform(-.05,.05),s)
            a+=da
# seconde rangée : cours et ruelles, plus serré près du centre
for i in range(9000):
    r=R.uniform(70,424)**1.0; t=R.uniform(0,2*math.pi); x,z=r*math.cos(t),r*math.sin(t); k=quartier(x,z)
    if len(O)>700: break
    m=R.choice([q for q in MIX[k] if q not in("v_halle","v_cheminee")]); s=R.uniform(.9,1.2); ex,ez=emp(m)
    if rue(x,z)<max(ex,ez)*s+1.2 or h_at(x,z)<-40 or h_at(x+14*math.cos(t),z+14*math.sin(t))<-40: continue
    a=t+R.choice([0,math.pi/2,math.pi,-math.pi/2])+R.uniform(-.25,.25); ajoute(m,x,z,-a+math.pi/2,s)
print('bâtiments',len(O))
H=aplatit(H,pads); H=aplatit(H,plats)
# remparts et portes
PORTES=[95,180,242,300,35]
n=0; a=31.
while a<336:
    t=math.radians(a); x,z=432*math.cos(t),432*math.sin(t); p=[g for g in PORTES if abs((a-g+180)%360-180)<1.6]
    dx,dz=math.cos(t),math.sin(t)
    if p: t=math.radians(p[0]); x,z=432*math.cos(t),432*math.sin(t); O.append(["v_porte",x,0,z,math.atan2(-math.cos(t),-math.sin(t)),1.0,quartier(x,z)]); occ.append((x,z,16)); a=p[0]+3.4
    elif any(0<=(g-a)<3.4 for g in PORTES): a+=.3; continue
    else: O.append(["v_rempart",x,0,z,math.atan2(-dx,-dz),1.0,quartier(x,z)]); occ.append((x,z,11)); n+=1; a+=math.degrees(23.2/432)
print('remparts',n)
for nom,x,z,a in LIEUX["foyers"]: O.append(["v_foyer",x,0,z,a,1.0,quartier(x,z)])
for nom,x,z in LIEUX["beffrois"]: O.append(["v_beffroi",x,0,z,math.atan2(x,z),1.0,quartier(x,z)])
O+= [["v_socle",0,0,0,0,1.0,0],["v_palais",-30,0,-398,math.pi,1.0,4],["v_grandecloche",-30,0,-352,0,1.0,4],["v_serre",20,0,322,math.pi,1.35,2]]  # la tour penchée est posée par l'histoire
# quais et navires
QU=[-116,-66,40,96,146]
quais=[]
for z in QU:
    x=378+8*math.sin(z*.045)+5*math.sin(z*.13); quais.append([x,-10.4,z]); O.append(["v_quai",x+6,-10.4,z,-math.pi/2,1.0,1]); 
navires=[[quais[i][0]+(34 if i%2 else 30),-13.5+R.uniform(-1,1),QU[i]+R.choice([-13,13]),R.uniform(-.1,.1)] for i in (0,1,3,4)]
# petits objets : lampes, bancs, étals…
P=[]
def petit(m,x,z,a,s=1.0,r=1.0):
    if libre(x,z,r) and h_at(x,z)>-40: occ.append((x,z,r)); P.append([m,x,0,z,a,s,quartier(x,z)]); return True
    return False
for q,l in RINGS:
    k=int(2*math.pi*q/26)
    for i in range(k):
        t=2*math.pi*i/k; c=1 if i%2 else -1; rr=q+c*(l/2-.7); dx,dz=-c*math.cos(t),-c*math.sin(t); x,z=rr*math.cos(t),rr*math.sin(t)
        if min(abs(math.sin(math.radians((math.degrees(t)-tt+180)%360-180))*rr) for tt in RAD if abs((math.degrees(t)-tt+180)%360-180)<60)>5.5: petit("v_lampe",x,z,math.atan2(-dx,-dz),1.0,.6)
        if R.random()<.55:
            t2=t+12/q; m=R.choice(["v_tonneaux","v_bois","v_banc","v_charrette","v_banc"]); rr=q+c*(l/2-.2); petit(m,rr*math.cos(t2),rr*math.sin(t2),math.atan2(math.cos(t2)*c,math.sin(t2)*c),1.0,1.3)
for i in range(18):
    t=2*math.pi*i/18+.1; 
    if min(abs((math.degrees(t)-tt+180)%360-180) for tt in RAD)>7: petit("v_etal",40*math.cos(t),40*math.sin(t),math.atan2(math.cos(t),math.sin(t)),1.0,2.0)
for t in RAD:
    for r in range(80,430,46):
        c=R.choice([-1,1]); a=math.radians(t); x=r*math.cos(a)-c*math.sin(a)*(LR/2-.6); z=r*math.sin(a)+c*math.cos(a)*(LR/2-.6); petit("v_lampe",x,z,math.atan2(-c*math.sin(a),c*math.cos(a)),1.0,.6)
# cours intérieures : puits, bois, tentes, statues, sapins
for i in range(2200):
    r=R.uniform(75,425); t=R.uniform(0,2*math.pi); x,z=r*math.cos(t),r*math.sin(t)
    if rue(x,z)<3: continue
    m=R.choice(["v_pin_1","v_tonneaux","v_bois","v_tente","v_puits","v_statue2","v_roc_1","v_pin_1","v_banc"]); petit(m,x,z,R.uniform(0,6.28),R.uniform(.85,1.1),{"v_pin_1":2.2,"v_tente":3.6,"v_puits":2.4,"v_statue2":2.2,"v_roc_1":2.6}.get(m,1.4))
# le campement : ils vivent contre la pierre chaude
Rc=random.Random(12); camp=[]; F0=LIEUX["foyers"][0]
def poste(m,x,z,a,s,r):
    if x*x+z*z<23**2 or (z>0 and abs(x)<8.5) or math.hypot(x-F0[1],z-F0[2])<15.5+r or any(math.hypot(x-u,z-v)<q+r for u,v,q in [(9,25,5.5),(17,21,4),(12,17.5,3)]) or any(math.hypot(x-u,z-v)<q+r for u,v,q in camp): return
    ta=math.degrees(math.atan2(z,x))
    if any(abs(math.sin(math.radians(ta-tt))*math.hypot(x,z))<3.6+r for tt in RAD if abs((ta-tt+180)%360-180)<60): return
    camp.append((x,z,r)); P.append([m,x,0,z,a,s,0])
for i in range(700):
    rr=Rc.uniform(24.5,45); t=Rc.uniform(0,2*math.pi); m=Rc.choice(["v_tente","v_tente","v_tente","v_etal","v_banc","v_banc","v_tonneaux","v_bois","v_lampe"]); x,z=rr*math.cos(t),rr*math.sin(t)
    if m=="v_tente" and rr<30: m="v_banc"
    poste(m,x,z,math.atan2(-x,-z)+Rc.uniform(-.3,.3),Rc.uniform(.9,1.1),{"v_tente":3.3,"v_etal":2.2,"v_bois":1.6,"v_tonneaux":1.4,"v_lampe":1.0}.get(m,1.4))
    if len(camp)>=58: break
print('campement',len(camp)); print('petits en ville',len(P))
# dehors : forêt, rochers, épaves
def pente(x,z): return max(abs(h_at(x+3,z)-h_at(x-3,z)),abs(h_at(x,z+3)-h_at(x,z-3)))/6
nd=0
for i in range(9000):
    r=R.uniform(446,722); t=R.uniform(0,2*math.pi); x,z=r*math.cos(t),r*math.sin(t)
    if h_at(x,z)<-10 or h_at(x+10*math.cos(t),z+10*math.sin(t))<-20: continue
    if math.hypot(x+150,(z-590)*1.15)<112 or math.hypot(x-330,z-480)<95: continue
    if any(abs(math.sin(math.radians((math.degrees(t)-g+180)%360-180))*r)<8 and abs((math.degrees(t)-g+180)%360-180)<60 for g in PORTES): continue
    d=float(fbm(np.array([[x]]),np.array([[z]]),90,40)[0,0]); p=pente(x,z)
    if p<.55 and d>.50 and R.random()<.55: nd+=petit(R.choice(["v_pin_1","v_pin_2","v_pin_2"]),x,z,R.uniform(0,6.28),R.uniform(.75,1.25),2.6)
    elif R.random()<.05: nd+=petit(R.choice(["v_roc_1","v_roc_2"]),x,z,R.uniform(0,6.28),R.uniform(.7,1.4),5)
print('dehors',nd)
epaves=[]
for i in range(60):
    if len(epaves)>=7: break
    x,z=330+R.uniform(-78,78),480+R.uniform(-70,70)
    if h_at(x,z)>-5 and h_at(x,z)<30 and petit("v_epave",x,z,R.uniform(0,6.28),R.uniform(.9,1.15),15): epaves.append([x,0,z])
# hauteurs finales
for L in (O,P):
    for o in L:
        if o[0] not in("v_quai",): o[2]=h_at(o[1],o[3])
        o[1:]=[round(v,3) if isinstance(v,float) else v for v in o[1:]]
# sol : R pavé, G roche, B neige épaisse, A glace
n2=768; g2=np.linspace(-D,D,n2); X2,Z2=np.meshgrid(g2,g2); r=np.hypot(X2,Z2); th=np.degrees(np.arctan2(Z2,X2)); d=r-47.
for q,l in RINGS: d=np.minimum(d,np.abs(r-q)-l/2)
for t in RAD+PORTES: da=(th-t+180)%360-180; w=np.where((np.abs(da)<60)&(r>40)&(r<(436 if t in RAD else 452)),np.abs(np.sin(np.radians(da))*r)-LR/2,1e3); d=np.minimum(d,w)
for f in LIEUX["foyers"]: d=np.minimum(d,np.hypot(X2-f[1],Z2-f[2])-15)
for f in LIEUX["beffrois"]: d=np.minimum(d,np.hypot(X2-f[1],Z2-f[2])-11)
d=np.minimum(d,np.hypot(X2+30,Z2+330)-34); d=np.minimum(d,np.hypot(X2+30,Z2+398)-46)
port=(X2>286)&(th>-26)&(th<32); d=np.where(port,np.minimum(d,-2),d)
pav=1-ss(-1.,2.6,d+(fbm(X2,Z2,9,60)-.5)*3.)
# chemins dehors, dans l'axe des portes
ch=np.full_like(r,1e3)
for t in PORTES: da=(th-t+180)%360-180; ch=np.where((np.abs(da)<60)&(r>436)&(r<700),np.minimum(ch,np.abs(np.sin(np.radians(da))*r+14*np.sin(r*.03))-3),ch)
gy,gxx=np.gradient(H,PAS); pen=np.hypot(gy,gxx); im=Image.fromarray(pen.astype(np.float32)).resize((n2,n2),Image.BICUBIC); roche=ss(.62,1.0,np.asarray(im))
lac=1-ss(84,93,np.hypot(X2+150,(Z2-590)*1.15)); neige=ss(425,470,r)*(1-(1-ss(0,3,ch))*.7)
Image.fromarray((np.stack([pav,roche,neige,1-lac*.999],-1)*255).astype(np.uint8),'RGBA').save(J+'tex/ville_sol.png')
# lieux de jeu
y=lambda x,z:[round(x,2),round(h_at(x,z),2),round(z,2)]
POI={"foyers":[{"nom":n,"p":y(x,z),"r":a} for n,x,z,a in LIEUX["foyers"]],"beffrois":[{"nom":n,"p":y(x,z)} for n,x,z in LIEUX["beffrois"]],"cloche":y(-30,-330),"palais":y(-30,-398),"serre":y(20,322),"tour":y(-292,88),"lac":y(-150,590),"epaves":[y(e[0],e[2]) for e in epaves],"col":y(400*math.cos(math.radians(300))*1.62,400*math.sin(math.radians(300))*1.62),"quais":[[round(v,2) for v in q] for q in quais],"navires":[[round(v,2) for v in q] for q in navires]}
TOITS=[o for o in O if o[0].startswith("v_maison") or o[0].startswith("v_haute")]
R.shuffle(TOITS); L=[]
for o in TOITS:
    if len(L)>=28: break
    m=M.get(o[0],{}); t=(m.get("toit") or [[0,14,0]])[0]; s=o[5]; c,sn=math.cos(o[4]),math.sin(o[4]); p=[o[1]+(t[0]*c+t[2]*sn)*s,o[2]+t[1]*s+1.6,o[3]+(-t[0]*sn+t[2]*c)*s]
    if all(math.dist(p,q)>58 for q in L): L.append([round(v,2) for v in p])
for x,z in [(-150,590),(-90,560),(330,480),(300,430),(380,510),(-520,120),(-480,-260),(324,-560),(420,-420),(520,300),(-420,420),(60,520)]:
    h=h_at(x,z)
    if h>-8: L.append([x,round(h+1.8,2),z])
POI["lanternes"]=L
print('lanternes',len(L),'H',H.min(),H.max(),'porte',POI["col"],POI["quais"][0])
hq=np.clip((H+300)/600*65535,0,65535).astype('<u2')
json.dump({"n":N,"pas":PAS,"h":base64.b64encode(hq.tobytes()).decode(),"o":O,"p":P,"poi":POI,"rues":RINGS,"rad":RAD,"portes":PORTES},open(J+'env/ville.json','w'),separators=(',',':'),ensure_ascii=False)
if '-v' in sys.argv:
    im=Image.fromarray(np.stack([pav*160+40,np.clip(np.asarray(Image.fromarray(H.astype(np.float32)).resize((n2,n2)))*1.2+60,0,255),neige*120+60],-1).astype(np.uint8)); from PIL import ImageDraw; dr=ImageDraw.Draw(im); f=lambda v:(v+D)/(2*D)*n2
    for L,c in((P,(90,200,120)),(O,(240,220,180))):
        for o in L: ex,ez=emp(o[0]); q=max(1,min(ex,ez)/2); dr.ellipse([f(o[1])-q,f(o[3])-q,f(o[1])+q,f(o[3])+q],fill=c)
    for q in POI["lanternes"]: dr.ellipse([f(q[0])-2,f(q[2])-2,f(q[0])+2,f(q[2])+2],fill=(255,180,0))
    im.save(sys.argv[-1])

# carte du jeu : plan gravé, os sur basalte
from PIL import ImageDraw, ImageFilter
m2=2048; RC=640.; gm=np.linspace(-RC,RC,m2); XM,ZM=np.meshgrid(gm,gm); im_h=Image.fromarray(H.astype(np.float32)); ech=lambda A:np.asarray(A)
def lu(A,nn): return np.asarray(Image.fromarray(A.astype(np.float32)).transform((m2,m2),Image.AFFINE,(2*RC/m2/(2*D/(nn-1)),0,(D-RC)/(2*D/(nn-1)),0,2*RC/m2/(2*D/(nn-1)),(D-RC)/(2*D/(nn-1))),Image.BICUBIC))
from scipy.ndimage import gaussian_filter
h=gaussian_filter(lu(H,N),7); pv=lu(pav,n2); ne=lu(neige,n2); la=lu(lac,n2); gy,gx=np.gradient(h,2*RC/m2); om=np.clip(.62+(-gx*.8-gy*.8),.12,1.25); vide=ss(-24,-60,h)
rgb=np.stack([np.full_like(h,x) for x in (58.,51.,46.)],-1)*om[...,None]; rgb+=(pv*78)[...,None]*np.array([1,.93,.82]); rgb+=(ne*26)[...,None]*np.array([.92,1,1.06])*om[...,None]; rgb=rgb*(1-la[...,None]*.6)+la[...,None]*.6*np.array([63,120,122]); rgb=rgb*(1-vide[...,None])+vide[...,None]*np.array([13,13,15])
niv=np.abs((h/14)%1-.5); rgb*=(1-.16*ss(.47,.5,niv)*(1-pv))[...,None]
cm=Image.fromarray(np.clip(rgb,0,255).astype(np.uint8)); dr=ImageDraw.Draw(cm); f=lambda v:(v+RC)/(2*RC)*m2; k=m2/(2*RC)
def toit(o,c1,c2):
    ex,ez=emp(o[0]); ex=max(ex,3)*o[5]/2*k*1.45; ez=max(ez,3)*o[5]/2*k*1.45; c_,s_=math.cos(o[4]),math.sin(o[4]); X,Z=f(o[1]),f(o[3]); n_=14; pts=[]
    for i in range(n_): t=2*math.pi*i/n_; u=abs(math.cos(t))**.6*math.copysign(ex,math.cos(t)); v=abs(math.sin(t))**.6*math.copysign(ez,math.sin(t)); pts.append((X+u*c_+v*s_,Z-u*s_+v*c_))
    dr.polygon([(a+2.5,b+3) for a,b in pts],fill=(16,13,11)); dr.polygon(pts,fill=c1); e=(1 if ex>=ez else 0); L_=max(ex,ez)*.8; dr.line([(X-(c_ if e else s_)*L_,Z+(s_ if e else -c_)*L_),(X+(c_ if e else s_)*L_,Z-(s_ if e else -c_)*L_)],fill=c2,width=2)
for o in P:
    if o[0].startswith("v_pin"): X,Z=f(o[1]),f(o[3]); dr.ellipse([X-3,Z-3,X+3,Z+3],fill=(44,58,50))
for o in O: toit(o,{"v_palais":(201,151,63),"v_grandecloche":(201,151,63),"v_serre":(63,143,131)}.get(o[0],(196,182,152)),(92,80,66))
cm.resize((1024,1024),Image.LANCZOS).save(J+'ui/carte_ville.png')
