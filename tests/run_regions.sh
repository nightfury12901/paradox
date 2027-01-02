#!/bin/bash
# Plays the chapters after the workshop, three at a time. tests/run_regions.sh [names...]; pictures go to _captures/regions
run(){ tools/godot.sh ${3:-170} --resolution 800x450 --position $2,40 res://tests/regions_test.tscn -- --film=_captures/regions --region=$1 > _captures/region_$1.log 2>&1 & }
[ $# -eq 0 ] && set -- quill foundry forgotten drowned morrow core
i=0; for r in "$@"; do run $r $((i*200+20)); i=$((i+1)); [ $((i%3)) -eq 0 ] && wait; done; wait
for r in "$@"; do grep -E "FAIL|REGION|ERROR|SCRIPT" _captures/region_$r.log | sort | uniq -c | sort -rn | head -14; done
