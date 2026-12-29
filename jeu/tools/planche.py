import glob,sys
from PIL import Image
# planche.py motif largeur colonnes sortie
f=sorted(glob.glob(sys.argv[1])); w=int(sys.argv[2]); c=int(sys.argv[3]); I=[Image.open(x) for x in f]; I=[i.resize((w,i.height*w//i.width)) for i in I]; h=I[0].height
W=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for i,x in enumerate(I): W.paste(x,(i%c*w,i//c*h))
W.save(sys.argv[4],quality=88); print([x.split('/')[-1] for x in f])
