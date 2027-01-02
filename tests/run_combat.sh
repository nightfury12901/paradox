#!/bin/bash
# Rules, time powers and three duels (Balanced twice, Hard once) at once. tests/run_combat.sh [film folder]
run(){ tools/godot.sh 100 --resolution ${4:-640x360} --position $2,40 res://tests/combat_test.tscn -- $1 > _captures/combat$3.log & }
run --part=1 20 1; run --part=2 220 2; run "--part=3 --seed=1 ${1:+--film=$1}" 420 3 960x540; run "--part=3 --seed=2 --level=2" 620 4; run "--part=3 --seed=5" 700 5; run "--part=7 ${1:+--film=$1/hands}" 120 7 960x540; wait
cat _captures/combat[123457].log
