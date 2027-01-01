# Testing

| Command (Git Bash) | Checks |
|---|---|
| `tests/run_playthrough.sh` | plays start to finish through the real controls: 70 checks, in six parts, three at once, pictures in `_captures/play` |
| `tools/godot.sh 55 --headless res://tests/timeline_test.tscn` | repeated shifts, refused shifts, history, collision: 11 checks |
| `tools/godot.sh 75 --headless res://tests/abilities_test.tscn` | rewind and echo: limits, interruption, blocked paths, rules: 25 checks |
| `tests/run_combat.sh [film folder]` | combat rules, time powers, three duels: 51 checks |
| `tools/godot.sh 100 --headless res://tests/movement_test.tscn` | jump, ledges, climbing, freeze, the pendulum: 21 checks |
| `tools/godot.sh 60 --headless res://tests/save_test.tscn` | round trip, damaged files, slots: 17 checks, in its own folder |
| `tools/godot.sh 50 --headless res://tests/menu_test.tscn` | title page, new game, continue, pause: 9 checks, in its own folder |
| `tools/godot.sh 50 --resolution 1920x1080 res://tests/perf.tscn [-- --place=tower]` | frame rate; run alone |
| `tools/godot.sh 50 --resolution 1600x900 res://tests/poses.tscn` | pictures of animations and pause page |

1 January 2027, RTX 4050, 1080p: square 349 to 436 fps, at most 191 draw calls and 379k triangles; tower at most 116 and 139k.
**Not tested:** Android, the Intel graphics chip, a gamepad, any exported build.
