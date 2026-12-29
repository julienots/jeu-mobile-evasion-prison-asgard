#!/bin/bash
# filmv.sh pas "debut fin" ... : planches du film par tronçon, 3 en parallèle → /tmp/film_DEBUT.jpg
cd "$(dirname "$0")/.."; p=$1; shift; i=0
for a in "$@"; do i=$((i+1)); (set -- $a; d=/tmp/fv_$1; rm -rf $d /tmp/film_$1.jpg; XDG_DATA_HOME=/tmp/fh$1 timeout ${MAX:-115} xvfb-run -a -s "-screen 0 1400x800x24" godot --path . --fixed-fps ${IPS:-10} --resolution ${RES:-640x288} -- --essai --etape=film --tfilm=$1 --photos=$d --pas=$p --duree=$(python3 -c "print(($2-$1)+6)") > $d.log 2>&1
grep -E "SCRIPT ERROR|SHADER ERROR|Parse" -A2 $d.log | grep -v backtrace | sort | uniq -c | sort -rn | head -6
python3 - $d /tmp/film_$1.jpg <<'P'
import sys,glob
from PIL import Image
f=sorted(glob.glob(sys.argv[1]+'/*.jpg')); I=[Image.open(x) for x in f]; I=[a for a in I if max(a.convert('L').getextrema())>25] or I
c=4; w,h=I[0].size; W=Image.new('RGB',(w*c,h*((len(I)+c-1)//c)))
for i,a in enumerate(I): W.paste(a,(i%c*w,i//c*h))
W.save(sys.argv[2],quality=85); print(sys.argv[2],len(I),'images')
P
) & [ $((i%3)) = 0 ] && wait; done; wait
