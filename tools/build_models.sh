#!/bin/bash
# Rebuilds models in parallel: tools/build_models.sh [ground tower gears bridge winch houses props city gate elias]
B="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"
[ $# -eq 0 ] && set -- ground tower gears bridge winch houses props city gate elias
for n in "$@"; do
  if [ $n = elias ]; then "$B" -b -P tools/blender/elias.py 2>&1 | grep -E "Error|line " &
  else "$B" -b -P tools/blender/environment.py -- $n 2>&1 | grep -E "Error|line " & fi
done; wait
tools/godot.sh 100 --headless --import | grep -E "ERROR|WARNING" | sort | uniq -c
