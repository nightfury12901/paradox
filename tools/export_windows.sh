#!/bin/bash
# Makes the Windows copy next to the project: tools/export_windows.sh VERSION
# TEMPLATE may point at windows_release_x86_64.exe for Godot 4.8. The preset holds local paths, so it is not in git.
V=${1:-0.9.0}; OUT="../paradox_export/PARADOX_$V"; mkdir -p "$OUT"
T=${TEMPLATE:-$(cygpath -m "$USERPROFILE")/Downloads/hollowknight_stage1_wip/_export/templates/windows_release_x86_64.exe}
cat > export_presets.cfg <<P
[preset.0]

name="Windows"
platform="Windows Desktop"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="tests/*,_captures/*,trailers/*,tools/*,documentation/*,references/*,*.md"
export_path="$OUT/PARADOX.exe"

[preset.0.options]

custom_template/debug=""
custom_template/release="$T"
debug/export_console_wrapper=0
binary_format/embed_pck=false
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
application/modify_resources=false
P
tools/godot.sh 280 --headless --export-release Windows "$OUT/PARADOX.exe" | grep -E "ERROR|WARN" | head
cat > "$OUT/READ ME.txt" <<R
PARADOX $V
Start PARADOX.exe. Keep PARADOX.pck beside it.
WASD walk, Shift run, Space jump (in a fight: dodge), E use, Q change time, R rewind, C freeze, F echo.
Left mouse strikes, right mouse is the hour stroke, 1 to 5 or X choose a clock hand, Esc pauses (sound levels are there).
Music by Kevin MacLeod (incompetech.com), CC BY 4.0. All credits are shown at the end of the game.
R
ls -la "$OUT"
