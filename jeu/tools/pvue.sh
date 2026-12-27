#!/bin/bash
# pvue.sh args… : planche matière des personnages (voir persos_vue.gd)
cd "$(dirname "$0")/.."; X=/tmp/pv_$$; XDG_DATA_HOME=$X OMP_NUM_THREADS=1 timeout 110 xvfb-run -a -s "-screen 0 2000x1300x24" godot --audio-driver Dummy --path . --resolution ${RES:-1500x940} res://tools/persos_vue.tscn -- "$@" 2>&1 | grep -E 'SCRIPT|Parse|ERROR|SHADER|^tri|at:' | head -${N:-12}; rm -rf $X
