#!/bin/bash
# pmvt.sh args… : essai de mouvement du héros (voir persos_mvt.gd) ; SANS=1 : sans image, mesure du glissement
cd "$(dirname "$0")/.."; X=/tmp/pm_$$; if [ -n "$SANS" ]; then C="godot --headless"; else C="xvfb-run -a -s '-screen 0 1400x800x24' godot --resolution ${RES:-400x330}"; fi
eval XDG_DATA_HOME=$X OMP_NUM_THREADS=1 timeout 110 $C --audio-driver Dummy --path . --fixed-fps ${FPS:-60} res://tools/persos_mvt.tscn -- "$@" 2>&1 | grep -E 'SCRIPT|Parse|glissement|v=' | grep -v vsync | head -${N:-12}; rm -rf $X
