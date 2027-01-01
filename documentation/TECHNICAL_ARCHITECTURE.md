# Technical architecture

Renderer: Compatibility. Everything in the look works there, including the shift wave.

| System | File | Job |
|---|---|---|
| TimelineManager (autoload) | `scripts/timeline/timeline_manager.gd` | active era, facts of history, the shift wave |
| TemporalObject | `scripts/timeline/temporal_object.gd` | which eras a thing exists in, and which fact it needs or is ended by |
| TimelineProfile | `resources/timelines/*.tres` | colours and light of an era |
| ChronosManager (autoload) | `scripts/core/chronos_manager.gd` | abilities, and whether they may be used now |
| GameManager (autoload) | `scripts/core/game_manager.gd` | input map, carried item, messages, restart |
| Interactable | `scripts/interaction/interactable.gd` | needs, gives, sets a fact; all set in the inspector |
| Puzzle, PuzzleDefinition | `scripts/puzzles/` | ordered facts and a hint for each |
| Player, CameraRig | `scripts/player/`, `scripts/camera/` | movement, use, shift, fall and rewind |
| TemporalRecorder | `scripts/temporal/temporal_recorder.gd` | add under any Node3D to make it rewindable |
| EchoRecorder, EchoTake, TemporalEcho | `scripts/temporal/` | recording Elias, and the echo that repeats him |
| PressurePlate, twin_gate | `scripts/puzzles/` | plates for Elias or an echo; a gate needing several at once |

## Rewind
A recorder samples its parent's transform 30 times a second, up to 12 seconds, **only while it moves**, so waiting
never erases the past. Rewinding plays the samples backwards, holds the first moment for 7 seconds, then lets the
same future happen again. It does not touch physics, facts or carried items.

## Echo
Up to 10 seconds of Elias's position, animation and uses are stored per physics step. Ending the recording carries
him back to where it began. The echo then repeats it, and its last moment stands for 12 seconds.
- It presses plates, and uses anything marked `echo_can_use` under the same conditions as Elias.
- It never gives, takes or needs a carried item.
- It comes apart if its path is blocked or the floor is gone, and when the era shifts. One echo at a time.
- What Elias really did while recording stays done: only he is taken back, not the world.

## Facts
Anything done in the past sets a **fact** (`bridge_lowered`). Objects in any era may depend on facts, which is
how the past changes the present without puzzle code knowing about scenery.

## The shift
`shift_to(era, origin)` grows a sphere. Shaders draw the old era outside it and the new era inside;
objects leaving are cut away and objects arriving are revealed. Collision changes when the wave reaches an
object's origin. A second shift is refused until the first ends.

## Building
- `tools/build_models.sh [names]` rebuilds models from Blender, in parallel. Editable copies: `tools/blender/scenes/`.
- `tools/build_scenes.py` wrote the first scenes. **Rerunning it overwrites edits made in Godot.**
- `tools/make_font.py`, `tools/make_noise.py` make the lettering and the ink texture.

## The look
`ink_common.gdshaderinc` holds the sky and fog colours (`sky_base`), so that walls fade into the same sheet the sky is painted on. An era's fog **alpha** is
how whole its heavens are. `ink.gdshader` is for architecture, `ink_cloth.gdshader` (the same, both sides, fine line) for people and small things;
change one, change the other. The whitest wash on cloth glows a little, which is what keeps masks readable.

## Places and saving
`World` (the main scene's script) loads one `Place` at a time; `go_to(place, spawn)` fades through a door. `SaveManager` (autoload) writes JSON
to `user://saves/slot_N.json` through a second file, keeping the last good copy; call `SaveManager.reached()` at doors and clocks.
`TimelineManager.places` keeps where things were left in the past (`MovedThing`). `Place.may_shift()` says where a shift would put him inside something.

## Fights
`CombatManager` (autoload) keeps turns, tension, numerals, lock-on and the enemies' clock. `Fighter` runs a `MoveDefinition`; `Spellcasting` is Elias's side,
`Enemy` and its `EnemyDefinition` the other. Things the Core can hold join the group `freezable`. Details in `COMBAT_DESIGN.md`.
`Ambush` stages a set-piece under one `TemporalObject`, puts it all back when Elias is undone, and sets one fact when won. Anything added to a `TemporalObject`
while the game runs needs `collect_again()`. The Mite has no skeleton: its script moves its body, key and six legs.

## Systems still to be written
BossManager, QuestManager, DialogueManager, JournalManager, GadgetManager, InventoryManager, ProgressionManager,
AudioManager, UIManager. Present managers keep their names. New ones are autoloads only if they must outlive a scene; they talk by signals and facts.
Each gets a headless test before it gets a user.
