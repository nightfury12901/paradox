# Working on PARADOX

Read this, then `PROGRESS.md` (what is real today), then the document for the area you are touching.

## What this is
A narrative time-manipulation adventure in Godot 4.8 (GDScript, Compatibility renderer, Jolt), Android first, Windows second.
All models are built by Python in Blender 5.3. It is a separate game from Hollow Knight, which lives elsewhere and must not be changed from here.

## Order of authority
1. What the owner says now. 2. `documentation/MASTER_PROMPT.md`. 3. The bibles in this folder. 4. `documentation/ORIGINAL_DESIGN_DOCUMENT.md`.
If two bibles disagree, fix the one that is wrong in the same commit.

## How to work
- **Do not stop to ask creative questions.** Decide in keeping with the bibles, write the decision down, go on. Collect
  questions for the final handover. Still ask before anything destructive, costly, public, or outside this project.
- A feature is done when it works in the game and a test has shown it. Never mark untested work complete. Say plainly
  what was not tested.
- Extend what exists. Look at who uses a file before replacing it.
- Never invent an asset path, or say an asset is in when it is not.
- If truly blocked: try another way, write the blocker in `PROGRESS.md`, continue with something else.

## Git
- Remote: `https://github.com/nightfury12901/paradox.git`, branch `main`. **The repository is public.**
- Small commits, one finished piece each (at least fifty across the game), at the real time each is finished.
- **Do not push until the owner says so** (1 January 2027). Never force-push.
- No Claude co-author line or attribution in commits or pull requests.
- Never commit: Mixamo motion files, Sonniss recordings, Fab/Megascans assets, keys, `.env` files. They belong in
  `assets/private/` (git-ignored), and the game must run without them.

## The owner's standing wishes
- **Elias is a mage, not a swordsman** (1 January 2027). He never holds a weapon.
- **No face is ever shown.** Everybody is masked or hooded.
- The look must be our own. The owner's reference video is another studio's game: see the "Not ours" list in `ART_DIRECTION.md`.
- No synthesised sound. Recordings only, and the owner judges them by ear.
- Do not download from Fab or other stores in a browser. Write exactly what is needed in `ASSET_MANIFEST.md`; the owner fetches it.

## Commands
| | |
|---|---|
| Play | `PLAY.bat` |
| Rebuild models | `tools/build_models.sh [names]` |
| Rebuild scenes (**overwrites edits made in Godot**) | `python tools/build_scenes.py` |
| Run Godot with a time limit | `tools/godot.sh SECONDS args` |
| Photograph the game | `tools/shots.sh folder "name:x,y,z,yaw,pitch,era"` |
| All of the playthrough | `tests/run_playthrough.sh` |
| Ability rules | `tools/godot.sh 75 --headless res://tests/abilities_test.tscn` |
| Era shift | `tools/godot.sh 55 --headless res://tests/timeline_test.tscn` |
| Fights | `tests/run_combat.sh`, `tests/run_ambush.sh` |
| Jumping, freeze · saves · title page | `tools/godot.sh 100 --headless res://tests/movement_test.tscn` · `save_test` · `menu_test` |
| Speed (run alone) | `tools/godot.sh 50 --resolution 1920x1080 res://tests/perf.tscn` |

Run the three suites together; they do not disturb each other. Look at pictures of anything visual before calling it finished.

## Code
Typed GDScript. Small scripts, one job. Signals between systems. Data in Resources, not code. Anything done in the past
is a **fact** in `TimelineManager.history`; scenery reads facts and never knows about puzzles.
Godot 4.8 only: check `https://docs.godotengine.org/en/4.8/` if unsure of an API. Avoid Forward+ features.
Details: `documentation/TECHNICAL_ARCHITECTURE.md`.

## Traps already met
- The Compatibility renderer converts `FOG` to sRGB twice; `ink_common.gdshaderinc` undoes it.
- `instance uniform` does not compile in sky shaders (`IS_SKY` guard).
- A tween cannot fade a shader parameter that has never been set. Set it once in `_ready`.
- On small objects use the `Cloth` material: the wall material's line is wide enough to cover them.
