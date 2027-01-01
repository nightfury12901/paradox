#!/bin/bash
# tools/godot.sh SECONDS args...   runs Godot 4.8 on this project with a hard time limit
T=$1; shift
timeout -k 3 $T "$(cygpath "$USERPROFILE")/Downloads/Godot_v4.8-stable_win64.exe/Godot_v4.8-stable_win64.exe" --path . "$@" 2>&1 | grep -vE '^\s*$|^Godot Engine|^OpenGL API|^ +at: |Vulkan'
