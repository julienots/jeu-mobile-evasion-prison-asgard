cd /home/user/millionieme-hiver/jeu
for f in ${@:-scripts/*.gd}; do timeout 25 godot --headless --path . --check-only -s res://$f 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | paste - - | grep -v "Identifier \"G\"\|Identifier not found: G\b" | sed "s#^#[$f] #" ; done | sort -u | head -40
