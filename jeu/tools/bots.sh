#!/bin/bash
# bots.sh maxsec "args1" "args2"… : parties automatiques en parallèle (3 max)
m=$1; shift; i=0; cd "$(dirname "$0")/.."; for a in "$@"; do i=$((i+1)); (rm -rf /tmp/hb_$i; mkdir -p /tmp/hb_$i; XDG_DATA_HOME=/tmp/hb_$i timeout $m godot --headless --path . --fixed-fps 30 -- --essai --bot --pas=99999 $a > /tmp/bot_$i.txt 2>&1) & [ $((i%3)) = 0 ] && wait; done; wait
i=0; for a in "$@"; do i=$((i+1)); echo "=== $a"; grep -v -E "Paged|cleanup|leaked|still in use|resource.cpp|^\s*$" /tmp/bot_$i.txt | cut -c1-190 | awk '{k=$0; sub(/^t=[0-9]+ /,"",k); if(k!=p) print; p=k}' | tail -${N:-40}; done
