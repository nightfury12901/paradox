#!/bin/bash
# The five regions after the workshop, pictured in both times. tools/all_shots.sh -> _captures/places/sheet_*.jpg
tools/place_shots.sh foundry "iron_poured" "fo1:0,0.1,24,0,0.12,1;fo2:0,0.1,24,0,0.12,0;fo3:0,0.1,-5,0,0.12,1;fo4:0,0.1,-41,0,0.1,1" &
tools/place_shots.sh forgotten "seed_planted" "ct1:0,0.1,42,0,0.1,1;ct2:0,0.1,42,0,0.1,0;ct3:3,0.1,-4,0.2,0.1,1;ct4:0,4.7,-49,0,0.05,1" &
tools/place_shots.sh drowned "" "dr1:0,0.1,42,0,0.1,1;dr2:0,0.1,42,0,0.1,0;dr3:0,0.1,20,0,0.15,1;dr4:0,0.1,-42,0,0.05,1" &
wait
tools/place_shots.sh morrow "bridge_true" "mo1:0,0.1,42,0,0.1,1;mo2:0,0.1,42,0,0.1,0;mo3:0,0.1,12,0,0.15,1;mo4:0,0.1,-47,0,0.05,1" &
tools/place_shots.sh core "boots_found,name_known" "co1:0,0.1,44,0,0.1,1;co2:0,0.1,44,0,0.1,0;co3:0,0.7,18,0,0.12,1;co4:0,0.7,-24,0,0.05,1" &
tools/place_shots.sh workshop "drawing_read,quill_met" "wo1:1,0.1,3.5,0,0.2,1;wo2:3.5,0.1,-0.5,-0.6,0.3,1;wo3:0,0.1,-1,1.2,0.2,1;wo4:0,0.1,-1,3.1,0.2,1" &
wait
cd _captures/places
for r in fo ct dr mo co wo; do ffmpeg -v error -y -i ${r}1.png -i ${r}2.png -i ${r}3.png -i ${r}4.png -filter_complex "[0][1]hstack[a];[2][3]hstack[b];[a][b]vstack,scale=1600:-1" sheet_$r.jpg; done
