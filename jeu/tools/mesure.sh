#!/bin/bash
# mesure.sh args… : banc de vitesse (voir mesure.gd)
cd "${JEU:-$(dirname "$0")/..}"; X=/tmp/mes_$$; XDG_DATA_HOME=$X OMP_NUM_THREADS=1 timeout ${MAX:-110} xvfb-run -a godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution ${RES:-640x288} res://tools/mesure.tscn -- "$@" 2>&1 | grep "MESURE\|SCRIPT ERR\|SHADER ERR\|shader.*:[0-9]\|Parse" ; rm -rf $X
