#!/bin/sh
# execute un script decor en filtrant le bavardage de Blender
python3 "$@" 2>&1 | grep -vE 'INFO|ERROR (Draco|Mesh)|^$|Saved'
