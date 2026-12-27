#!/bin/bash
# action.sh sortie --a=… --t=… : une planche
cd "${J:-/home/user/millionieme-hiver/jeu}"; o=$1; shift; rm -f ${o}_*.jpg
XDG_DATA_HOME=/tmp/ah$$ OMP_NUM_THREADS=1 timeout 200 xvfb-run -a -s "-screen 0 1400x800x24" godot --path . --fixed-fps 60 --resolution ${RES:-800x360} res://tools/action.tscn -- --o=$o "$@" > $o.log 2>&1
grep -E "ERROR|Parse|Invalid" -A2 $o.log | grep -vE "backtrace|^--|status < 0|^$" | sort | uniq -c | sort -rn | head -12; grep "^t=\|recoit" $o.log | cut -c1-230
python3 tools/mont.py $o.jpg ${COL:-3} ${L:-640} $(ls ${o}_*.jpg | sort -V); rm -rf /tmp/ah$$
