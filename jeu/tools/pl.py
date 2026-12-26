import sys,glob
from PIL import Image,ImageDraw
p=sys.argv[1]; c=int(sys.argv[2]); a=int(sys.argv[3]) if len(sys.argv)>3 else 0; b=int(sys.argv[4]) if len(sys.argv)>4 else 999; w=int(sys.argv[5]) if len(sys.argv)>5 else 640
f=sorted(glob.glob(p+'_[0-9]*.jpg'))[a:b]; I=[Image.open(x) for x in f]; h=int(w*I[0].height/I[0].width); W=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for i,x in enumerate(I): x=x.resize((w,h)); ImageDraw.Draw(x).text((6,4),f[i][-7:-4],fill=(255,255,0)); W.paste(x,(i%c*w,i//c*h))
W.save(p+'.jpg')
