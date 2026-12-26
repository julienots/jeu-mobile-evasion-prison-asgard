cd /home/user/millionieme-hiver/jeu; timeout 90 xvfb-run -a -s "-screen 0 1600x1000x24" godot --path . --resolution 1600x1000 res://tools/galerie3.tscn -- "$@" 2>&1 | grep -E 'SCRIPT|Parse' | head
