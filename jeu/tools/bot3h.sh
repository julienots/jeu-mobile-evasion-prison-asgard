#!/bin/bash
# bot3h.sh args… : comme bot3.sh, sans image, plus rapide
cd "$(dirname "$0")/.."; X=/tmp/hb3_$$; XDG_DATA_HOME=$X OMP_NUM_THREADS=1 timeout ${MAX:-600} godot --headless --audio-driver Dummy --path . --fixed-fps ${FPS:-30} -- --bot3 --etape=ville "$@" 2>&1 | grep -v "leaked\|in use\|Leaked\|cleanup\|^$\|Godot Engine\|WARNING\|backtrace"; rm -rf $X
