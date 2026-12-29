#!/bin/bash
# vue.sh prefixe args... -> planche prefixe.jpg
cd "${JEU:-/home/user/millionieme-hiver/jeu}"; o=$1; shift; rm -f ${o}_*.jpg
XDG_DATA_HOME=/tmp/vh$$ timeout 100 xvfb-run -a -s "-screen 0 1400x800x24" godot --path . --fixed-fps 20 --resolution ${RES:-960x432} res://tools/vue.tscn -- --o=$o "$@" > $o.log 2>&1
grep -E "SCRIPT ERROR|SHADER ERROR|Parse|draw calls" -A2 $o.log | grep -vE "backtrace|^--" | sort | uniq -c | sort -rn | head -12
python3 - $o ${COL:-2} <<'P'
import sys,glob
from PIL import Image
f=sorted(glob.glob(sys.argv[1]+'_*.jpg'),key=lambda s:int(s.split('_')[-1][:-4])); I=[Image.open(x) for x in f]; c=min(int(sys.argv[2]),len(I)); w,h=I[0].size
W=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for i,a in enumerate(I): W.paste(a,(i%c*w,i//c*h))
W.save(sys.argv[1]+'.jpg')
P
