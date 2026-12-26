#!/bin/bash
# ecrans.sh "largeurxhauteur args" ... en parallèle → /tmp/ec_N_*.jpg
cd "$(dirname "$0")/.."; i=0; rm -f /tmp/ec_*; for a in "$@"; do i=$((i+1)); (set -- $a; r=$1; shift; XDG_DATA_HOME=/tmp/he$i timeout 110 xvfb-run -a -s "-screen 0 2000x1400x24" godot --path . --fixed-fps 20 --resolution $r res://tools/ecrans.tscn -- --o=/tmp/ec_$i "$@" > /tmp/ec_$i.log 2>&1; grep -E "SCRIPT ERROR" -A2 /tmp/ec_$i.log | head -6) & [ $((i%3)) = 0 ] && wait; done; wait; ls /tmp/ec_*.jpg | wc -l
