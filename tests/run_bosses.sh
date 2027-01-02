#!/bin/bash
# Every keeper fought by the bot, all four at once. tests/run_bosses.sh [seed] [level] [film]
S=${1:-1}; L=${2:-1}
go(){ tools/godot.sh 150 --resolution 800x450 --position $5,40 res://tests/boss_test.tscn -- --place=$1 --needs=$2 --at=$3 --hands=$4 --seed=$S --level=$L ${FILM:+--film=_captures/boss_$1} > _captures/boss_$1_$S.log 2>&1 & }
FILM=$3
go foundry iron_crossed 0,0.05,-41 "" 20; go forgotten reading_gate 0,4.65,-48 ember 220; go drowned seraphine_heard,sluice_open 0,0.05,-41 ember,ink 420; go morrow wall_gone 0,0.05,-45 ember,ink,tide 620; wait
grep -hE "ERROR:.*res|^BOSS|SCRIPT" _captures/boss_*_$S.log | sort | uniq -c
if [ -n "$FILM" ]; then cd _captures; for p in foundry forgotten drowned morrow; do mkdir -p seq; rm -f seq/*; i=0; for f in $(ls boss_$p/*.jpg | awk 'NR%8==4' | head -10); do i=$((i+1)); cp $f seq/$i.jpg; done
ffmpeg -v error -y -i seq/%d.jpg -vf "scale=400:-1,tile=5x2" -frames:v 1 -update 1 bosses_$p.jpg; done; ffmpeg -v error -y -i bosses_foundry.jpg -i bosses_forgotten.jpg -i bosses_drowned.jpg -i bosses_morrow.jpg -filter_complex vstack=4 b1.jpg; fi
