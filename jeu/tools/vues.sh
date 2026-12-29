#!/bin/bash
# vues.sh sortie "vues" [args] : vues fixes de la ville, sans limite courte
sed 's/timeout 100/timeout 500/' "$(dirname "$0")/vue.sh" > /tmp/vue_l_$$.sh; o=$1; v=$2; shift 2; RES=${RES:-800x360} bash /tmp/vue_l_$$.sh $o --niv=res://scripts/niv_ville.gd --vues="$v" "$@"; rm /tmp/vue_l_$$.sh
