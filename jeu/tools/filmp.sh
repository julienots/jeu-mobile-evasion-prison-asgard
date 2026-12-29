#!/bin/bash
# filmp.sh "tfilm camf" ... : images fixes du film avec caméra libre → /tmp/fp.jpg
cd "$(dirname "$0")/.."; i=0; rm -rf /tmp/fp_*
for a in "$@"; do i=$((i+1)); (set -- $a; XDG_DATA_HOME=/tmp/fq$i timeout 60 xvfb-run -a -s "-screen 0 1400x800x24" godot --path . --fixed-fps 10 --resolution ${RES:-800x360} -- --essai --etape=film --tfilm=$1 --camf=$2 --photos=/tmp/fp_$i --pas=.5 --duree=${D:-6} > /tmp/fp_$i.log 2>&1; grep -E "SCRIPT ERROR" -A2 /tmp/fp_$i.log | head -4) & [ $((i%4)) = 0 ] && wait; done; wait
python3 - <<'P'
import glob
from PIL import Image
I=[]
for d in sorted(glob.glob('/tmp/fp_*/')):
    f=[Image.open(x) for x in sorted(glob.glob(d+'*.jpg'))]; f=[a for a in f if max(a.convert('L').getextrema())>60]
    if f: I.append(f[int(__import__("os").environ.get("K",len(f)//2))])
w,h=I[0].size; W=Image.new('RGB',(w*2,h*((len(I)+1)//2)))
for i,a in enumerate(I): W.paste(a,(i%2*w,i//2*h))
W.save('/tmp/fp.jpg',quality=88)
P
