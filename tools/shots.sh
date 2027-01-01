#!/bin/bash
# tools/shots.sh folder "name:x,y,z,yaw,pitch,era;..."
tools/godot.sh 55 --resolution 1600x900 --position 40,40 res://tests/shot.tscn -- --out=_captures/$1 "--shots=$2" | grep -v DONE | sort | uniq -c | sort -rn | head -${3:-25}
