#!/bin/bash
# The Mites, the ambush step by step, and the whole fight three times (Balanced twice, Hard once). tests/run_ambush.sh [film folder]
run(){ tools/godot.sh 110 --resolution ${4:-640x360} --position $2,40 res://tests/combat_test.tscn -- $1 > _captures/ambush$3.log 2>&1 & }
run --part=4 20 1; run "--part=5 ${1:+--film=$1/close}" 170 2 960x540; run "--part=6 --seed=1 ${1:+--film=$1}" 320 3 960x540; run "--part=6 --seed=2" 470 4; run "--part=6 --seed=3 --level=2" 620 5; wait
cat _captures/ambush[12345].log
