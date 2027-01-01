#!/bin/bash
# Films the real game, frame by frame, upright. tools/film/record.sh take...   Takes: play1..7, duelN, ambushN, or a name in tests/film.gd.
# Three at a time. Raw films go to _captures/raw as mp4, what happened when to the .txt beside them.
mkdir -p _captures/raw
# Godot takes a film's size from the project; this file overrides it while we film and is taken away again.
[ -e override.cfg ] && { echo "override.cfg is already there; not touching it"; exit 1; }
trap 'rm -f override.cfg' EXIT
printf '[display]\nwindow/size/viewport_width=1080\nwindow/size/viewport_height=1920\n[editor]\nmovie_writer/mjpeg_quality=0.93\nmovie_writer/video_quality=0.93\n' > override.cfg
one(){ n=$1; case $n in
  gatewide) s=playthrough; a="--part=3 --view=0,5.2,2.5,0,4.2,-19,54";; pendwide) s=playthrough; a="--part=5 --view=0.6,6.6,10.3,0,5.2,-2,74";; crowdwide) s=combat_test; a="--part=6 --seed=2 --view=1.5,5.6,21.5,1.5,1.8,9,50";;
  play*) s=playthrough; a="--part=${n#play}";; duel*) s=combat_test; a="--part=3 --seed=${n#duel}";; ambush*) s=combat_test; a="--part=6 --seed=${n#ambush}";; *) s=film; a="--take=$n";; esac
  tools/godot.sh 500 --position 0,0 --fixed-fps 30 --write-movie "_captures/raw/$n.avi" res://tests/$s.tscn -- --cinema $a > _captures/raw/$n.txt
  ffmpeg -loglevel error -y -i _captures/raw/$n.avi -an -c:v libx264 -preset veryfast -crf 14 -pix_fmt yuv420p _captures/raw/$n.mp4 && rm -f _captures/raw/$n.avi; }
i=0; for t in "$@"; do one $t & i=$((i+1)); [ $((i%3)) = 0 ] && wait; done; wait
