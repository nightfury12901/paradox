#!/bin/bash
# All three parts of the playthrough at once. Pictures go to _captures/play.
for p in 1 2 3; do tools/godot.sh 80 --resolution 1600x900 --position $((p*60)),40 res://tests/playthrough.tscn -- --film=_captures/play --part=$p > _captures/part$p.log & done; wait
cat _captures/part[123].log
