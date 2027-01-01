#!/bin/bash
# All seven parts of the playthrough, three at a time. Pictures go to _captures/play.
part(){ tools/godot.sh 100 --resolution 1280x720 --position $(($1*60)),40 res://tests/playthrough.tscn -- --film=_captures/play --part=$1 > _captures/part$1.log 2>&1 & }
part 1; part 2; part 4; part 7; wait
part 3; part 5; part 6; wait
cat _captures/part[1234567].log
