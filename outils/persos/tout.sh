cd /home/user/millionieme-hiver/outils/persos
for k in heros garde sonneur juge4 juge1 juge2 juge3; do echo "== $k"; if [ $k = heros ]; then python3 heros.py; else python3 garde.py $k; fi 2>&1 | grep -E 'tris|Error|error'; done; echo FINI
