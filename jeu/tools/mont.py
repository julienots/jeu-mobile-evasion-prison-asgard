import sys
from PIL import Image
# mont.py sortie colonnes largeur images…
o,c,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); I=[Image.open(x).convert('RGB') for x in sys.argv[4:]]; I=[i.resize((w,int(w*i.height/i.width))) for i in I]; h=I[0].height
W=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for k,i in enumerate(I): W.paste(i,(k%c*w,k//c*h))
W.save(o,quality=90)
