#!/bin/bash
# bot3.sh args… : partie automatique du chapitre III, son dossier de sauvegarde à part
cd "$(dirname "$0")/.."; X=/tmp/hb3_$$; XDG_DATA_HOME=$X OMP_NUM_THREADS=1 timeout ${MAX:-600} xvfb-run -a godot --path . --rendering-method gl_compatibility --resolution ${RES:-640x288} --fixed-fps ${FPS:-30} -- --bot3 --etape=ville "$@" 2>&1 | grep -v "ALSA\|leaked\|in use\|Leaked\|cleanup\|^$\|Godot Engine\|OpenGL\|audio\|WARNING\|status < 0\|backtrace"; rm -rf $X
