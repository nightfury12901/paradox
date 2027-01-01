# Testing

| Command (Git Bash) | Checks |
|---|---|
| `tests/run_playthrough.sh` | plays start to finish through the real controls: 33 checks, in three parts at once, pictures in `_captures/play` |
| `tools/godot.sh 55 --headless res://tests/timeline_test.tscn` | repeated shifts, refused shifts, history, collision: 11 checks |
| `tools/godot.sh 75 --headless res://tests/abilities_test.tscn` | rewind and echo: limits, interruption, blocked paths, rules: 25 checks |
| `tools/godot.sh 50 --resolution 1920x1080 res://tests/perf.tscn` | frame rate; run alone |
| `tools/godot.sh 50 --resolution 1600x900 res://tests/poses.tscn` | pictures of animations and pause page |

1 January 2027, RTX 4050, 1080p: 424 to 519 fps, at most 171 draw calls and 362k triangles.
**Not tested:** Android, the Intel graphics chip, a gamepad, any exported build.
