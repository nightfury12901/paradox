#!/bin/bash
# Rebuilds models in parallel: tools/build_models.sh [ground tower gears bridge winch houses props city gate elias]
B="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"
[ $# -eq 0 ] && set -- ground tower gears bridge winch houses props city gate elias escapement watchman mite in_chamber in_tower in_pendulum in_things in_workshop in_front
for n in "$@"; do
  case $n in fig_*) "$B" -b -P tools/blender/figures.py -- ${n#fig_} 2>&1 | grep -E "Error|line " & continue;; reg_*) "$B" -b -P tools/blender/regions.py -- ${n#reg_} 2>&1 | grep -E "Error|line |EXPORTED" & continue;; in_*) "$B" -b -P tools/blender/interiors.py -- ${n#in_} 2>&1 | grep -E "Error|line " & continue;; esac
  if [ -f tools/blender/$n.py ] && [ $n != environment ]; then "$B" -b -P tools/blender/$n.py 2>&1 | grep -E "Error|line " & continue; fi
  "$B" -b -P tools/blender/environment.py -- $n 2>&1 | grep -E "Error|line " &
done; wait
tools/godot.sh 100 --headless --import | grep -E "ERROR|WARNING" | sort | uniq -c
