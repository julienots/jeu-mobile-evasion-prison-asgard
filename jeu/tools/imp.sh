#!/bin/bash
# importe puis règle les textures 3D (VRAM + mipmaps + normales)
cd /home/user/millionieme-hiver/jeu; exec 9>/tmp/imp.lock; flock 9
godot --headless --import > /tmp/imp.log 2>&1
n=0; for f in $(find assets/tex assets/chars assets/env -name '*.jpg.import' -o -name '*.png.import' 2>/dev/null | grep -v heros_p | grep -vE "tex/ville_(d|n|arm)\.png"); do
 if grep -q 'compress/mode=0' $f; then n=1; sed -i 's#compress/mode=0#compress/mode=2#; s#mipmaps/generate=false#mipmaps/generate=true#; s#detect_3d/compress_to=1#detect_3d/compress_to=0#' $f; case $f in *_n.*|*nor_gl*) sed -i 's#compress/normal_map=0#compress/normal_map=1#' $f;; esac; fi; done
[ $n = 1 ] && godot --headless --import >> /tmp/imp.log 2>&1
grep -E 'SCRIPT ERROR|Parse Error|ERROR: Fail' /tmp/imp.log | sort | uniq -c | head; echo import ok
