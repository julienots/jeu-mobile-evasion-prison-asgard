#!/bin/bash
# jeu.sh <dossier photos> <temps max> args...
cd /home/user/millionieme-hiver/jeu; d=$1; m=$2; shift 2; rm -rf $d; mkdir -p $d
HOME=$d/h XDG_DATA_HOME=$d/h timeout $m xvfb-run -a -s "-screen 0 1400x800x24" godot --path . --resolution ${RES:-1120x504} -- --essai --photos=$d "$@" > $d/log.txt 2>&1
grep -E "SCRIPT ERROR|Parse Error|SHADER ERROR|Invalid|^t=|FIN" -A2 $d/log.txt | grep -vE "^--|GDScript backtrace" | sort | uniq -c | sort -rn | head -${N:-30}
