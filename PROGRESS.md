# Progress

Last updated 1 January 2027. **Complete** here means: works in the game *and* a test has shown it.

## In one line
Four places of thirty-nine are playable in one line: the Awakening Chamber, the square, the clock tower and the Clockmaker's Workshop, with four of the five time abilities, seven puzzles, two enemies, one set-piece fight and saving. There is no sound, nobody to talk to and no phone build.

## Complete and tested
| Feature | Proof |
|---|---|
| Walk, run, camera, falling and being returned | playthrough, parts 1–3 |
| Interaction, carried item | playthrough |
| Shift, past and present, facts that change the present | timeline test, 11 checks |
| Rewind of objects | abilities test |
| Echo: repeats, presses plates, pulls levers, rules | abilities test, 25 checks in all |
| Puzzles: The Same Room, The Lost Gear, The Broken Bridge, Two of You, The Frozen Pendulum, The Suspended Elevator, The Cupboard | playthrough, seven parts, 87 checks |
| Jump, ledges, hanging, climbing; freeze | movement test, 21 checks |
| Combat: darts, hour stroke, returned blow, blink, timed evade, midnight, numerals, tension | combat test, 42 rule checks and three duels |
| Enemy: the Broken Watchman. Two stand in the tower's past | the same, and playthrough part 5 |
| Enemy: the Clockwork Mite. Set-piece: the Ambush at the Lamps, lamps that can be let fall, all put back when Elias is undone | ambush test, 37 checks, three whole fights among them |
| A thing moved in the past that stands there in the present, wherever he chose; kept in the save; ways round the puzzle tried | moved test, 20 checks |
| Places, doors, three save slots, damaged files, title page, continue | save test 17 checks, menu test 9 |
| Title, pause, objective, captions, dial | seen in films of the playthrough |
| New look; Elias hooded and masked | photographed in both eras; suites rerun afterwards |
| Speed on a laptop RTX 4050 at 1080p: square 349–436 fps; tower 214–252, measured while the laptop was running slow | `tests/perf.tscn` |

## Written but not played by a person
Everything since the change of look: only bots have played. Least certain: how hard the Watchman is (bots with a 220 ms reaction beat him in 4 to 18 s without losing a numeral; standing still loses four in ten seconds), the pendulum's timing, and the camera in small rooms.
The ambush: the 220 ms bot wins in 20 to 23 s and loses one numeral; answering only a third to a half of the glints it still won, losing two, with two or three grabs; standing still is undone in 12 s. The test starts the fight in the square; the playthrough test walks up to it but does not fight it.
The second Watchman, on the tower's second floor, has not been fought by a test.

## Not started
| Area | State |
|---|---|
| Accelerate, future era | – |
| Ladder, crouch | – |
| Enemies 23 of 25, bosses (0 of 6) | designed only |
| Gadgets other than the Core | designed only |
| Regions: 1 partly (four places of eight); 2–5 | designed only |
| People other than Elias | designed only |
| Quests, journal, collectables, progression | designed only |
| Settings page (only difficulty exists), remapping | – |
| Scenes (0 of 18), endings (0 of 4) | written only. Reading the drawing in the workshop's loft leads to an "as far as the page is drawn" card that is a placeholder |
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
6. The weapon is a clock's hand from the tower, which floats and is never held (the owner asked for a mage, not a swordsman).
6b. It is found standing in the tower floor; The Missing Clock Hand is put aside for now. Freeze is learned at the pendulum, not in the engine.
7. Bridge before tower mechanism in chapter 1's quest order.

## Checkpoints
| Commit | |
|---|---|
| first | playable square (pushed) |
| then | one commit per piece; `git log`. Local only |
