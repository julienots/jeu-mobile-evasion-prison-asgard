#!/bin/bash
# menus.sh : menus et roue au toucher, trois chapitres, écran long (20:9) et 16:9
cd "$(dirname "$0")/.."; r(){ XDG_DATA_HOME=/tmp/hm_$1_$2 OMP_NUM_THREADS=1 timeout 100 xvfb-run -a godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution $2 res://tools/menus.tscn -- --etape=$1 > /tmp/menus_$1_$2.txt 2>&1; rm -rf /tmp/hm_$1_$2; }
for R in ${RES:-640x288 640x360}; do for e in ile univers ville; do r $e $R & done; wait; done
for R in ${RES:-640x288 640x360}; do for e in ile univers ville; do echo "== $e $R"; grep -E "^KO|BILAN|SCRIPT ERROR|SHADER ERROR" -A1 /tmp/menus_${e}_$R.txt | cut -c1-220; done; done
