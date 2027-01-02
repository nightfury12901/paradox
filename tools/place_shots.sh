#!/bin/bash
# tools/place_shots.sh place "facts" "name:x,y,z,yaw,pitch,era;..."   pictures of one place to _captures/places
tools/godot.sh ${4:-55} --resolution 960x540 --position 40,40 res://tests/shot.tscn -- --out=_captures/places --place=$1 ${2:+--facts=$2} "--shots=$3" 2>&1 | sort | uniq -c | sort -rn | head -12 | sed "s/^/[$1] /"
