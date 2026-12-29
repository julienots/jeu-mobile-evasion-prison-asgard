#!/bin/bash
# multi.sh sortie.jpg colonnes "args1" "args2" ... : prises en parallèle (3 max)
o=$1; c=$2; shift 2; i=0; rm -f /tmp/mm_*; for a in "$@"; do i=$((i+1)); (eval "COL=9 bash /home/user/millionieme-hiver/jeu/tools/vue.sh /tmp/mm_$i $a") & [ $((i%3)) = 0 ] && wait; done; wait
python3 - $o $c <<'P'
import sys,glob
from PIL import Image
f=sorted([x for x in glob.glob('/tmp/mm_*_*.jpg')],key=lambda s:[int(q) for q in s[8:-4].split('_')]); I=[Image.open(x) for x in f]; c=int(sys.argv[2]); w,h=I[0].size; W=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for i,a in enumerate(I): W.paste(a,(i%c*w,i//c*h))
W.save(sys.argv[1])
P
