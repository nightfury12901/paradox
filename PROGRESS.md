# Progress

Last updated 1 January 2027. **Complete** here means: works in the game *and* a test has shown it.

## In one line
One outdoor place of thirty-nine is playable from start to a gate, with three of the five time abilities and three puzzles. There is no combat, no enemy, no sound, no saving and no phone build.

## Complete and tested
| Feature | Proof |
|---|---|
| Walk, run, camera, falling and being returned | playthrough, parts 1–3 |
| Interaction, carried item | playthrough |
| Shift, past and present, facts that change the present | timeline test, 11 checks |
| Rewind of objects | abilities test |
| Echo: repeats, presses plates, pulls levers, rules | abilities test, 25 checks in all |
| Puzzles: The Lost Gear, The Broken Bridge, Two of You | playthrough, 33 checks |
| Title, pause, objective, captions, dial | seen in films of the playthrough |
| New look; Elias hooded and masked | photographed in both eras; suites rerun afterwards |
| Speed on a laptop RTX 4050: 390–480 fps at 1080p | `tests/perf.tscn` |

## Written but not played by a person
Difficulty and length of the three puzzles; feel of the camera. Only bots have played since the change of look.

## Not started
| Area | State |
|---|---|
| Freeze, accelerate, future era | – |
| Jump, ledge, ladder, crouch, dodge | – |
| Combat, enemies (0 of 25), bosses (0 of 6) | designed only |
| Gadgets other than the Core | designed only |
| Regions: 1 partly (the square); 2–5 | designed only |
| People other than Elias | designed only |
| Quests, journal, collectables, progression | designed only |
| Saving, settings, remapping | – |
| Scenes (0 of 18), endings (0 of 4) | written only. The gate leads to an "end of chapter" card that is a placeholder |
| Sound and music | none |
| Touch, Android build, Windows export | none |

## Known problems
- Houses in the square are half-timbered, too near to the reference; to be replaced (`ART_DIRECTION.md`).
- The square is above the low-phone budget (379k triangles against 150k).
- Gamepad has bindings but has not been tried with a real pad.
- Lettering has capitals only.

## Blockers
| What | Needed from | Meanwhile |
|---|---|---|
| The two clock tower pictures were not attached to the brief | owner | the written description is followed |
| Android export templates not found; the editor's SDK path is wrong | the template download needs the owner's yes | everything else |
| A phone for measurements | owner | desktop profiling |

## Decisions made without asking (for the final review)
1. The look: star atlas, indigo and ivory instead of red and amber.
2. Everybody in Aethera wears a dial; no face in the game.
3. What Elias tried to undo: his daughter Imogen's death on the bridge whose gear he took.
4. What the Hollow Man is, and that standing still is the answer.
5. Forty-first cycle; the Architect is the ninth.
6. The weapon is the tower clock's own minute hand.
7. Bridge before tower mechanism in chapter 1's quest order.

## Checkpoints
| Commit | |
|---|---|
| first | playable square (pushed) |
| then | one commit per piece; `git log`. Local only |
