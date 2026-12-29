cd "$(dirname "$0")/.."; timeout 60 xvfb-run -a -s "-screen 0 1600x1000x24" godot --path . --resolution 1500x960 res://tools/galerie.tscn -- "$1" "$2" "$3" $4 $5 2>&1 | grep -E 'SCRIPT|Parse' | head
