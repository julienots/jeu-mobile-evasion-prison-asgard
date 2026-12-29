#!/bin/bash
# film3.sh g2 sortie [pas] : joue un film du chapitre III et range une image toutes les <pas> secondes
case $1 in g1) K=0;; fenetres) K=1;; g2) K=2;; g3|g4) K=4;; g5) K=5;; g6) K=6;; *) K=${1/0/1};; esac
rm -f $2_[0-9]*.jpg; MAX=${MAX:-400} RES=${RES:-800x360} FPS=20 "$(dirname "$0")/bot3.sh" --m3=${M3:-$K} --film=$1 --photos=$2 --pas=${3:-1.6} --duree=200 > $2.txt 2>&1; python3 "$(dirname "$0")/pl.py" $2 4 0 200 480
