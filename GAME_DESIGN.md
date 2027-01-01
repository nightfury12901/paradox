# Game design

**PARADOX** · single player · third person · narrative time-manipulation adventure · Godot 4.8 · Android first, Windows second · English

**In one breath:** you wake in a stopped city with a machine on your back that can call things back to what they were.
You mend it, piece by piece, and find out that you broke it.

**Pillars**
1. **Time is a tool you hold**, with rules you can rely on.
2. **The past is real.** What you do there is why the present is different.
3. **Everything is somebody's.** Every machine was made, every ruin was lived in.
4. **Dread by rules.** The thing that frightens you is consistent. That is why it is frightening.
5. **A page from a clockmaker's star atlas.** One art direction, held to everywhere.

**Shape:** five chapters in five regions, 11–14 hours for the story, 18–20 with everything. Roughly 40 % exploring,
30 % puzzles, 20 % combat, 10 % story scenes.

## The loop
See something that should work → find what is missing → find *when* it was not → bring that across → the place
changes, and something about Elias is clearer → a new way opens.

## Time
| Ability | In the world | In a fight | Limits | Key | State |
|---|---|---|---|---|---|
| **Shift** | the whole place, another era | leaves attackers behind | not during a shift or recording | Q | built (two eras) |
| **Rewind** | one object back along its path, held 7 s | undoes an enemy's last 3 s | last 12 s of movement, 9 m | R | built (objects) |
| **Echo** | records Elias up to 10 s, then he repeats | a decoy and a second blade | no items; one (two from ch. 5) | F | built (objects and plates) |
| **Freeze** | one moving thing, 6 s | 3 s | one at a time | C | to build |
| **Accelerate** | one mechanism, eight times, 5 s | overruns a machine | not living things | V | to build |

## The six gadgets
| Gadget | Given | Purpose | Improvements (one each in two later chapters) |
|---|---|---|---|
| **Chronos Core** | Ch1, chamber | the five abilities | longer hold · second echo · wider reach |
| **Temporal Compass** | Ch1, Quill | needle leans to the nearest disturbance; does not say which kind | hums for memories · shows the height |
| **Temporal Lens** | Ch2, Archivist | see what an object was; hidden writing; echoes' next step | sees through one wall · reads re-cut names |
| **Phase Key** | Ch2, Royal Seal | opens what is sealed between eras | opens Initiative doors · wakes old machines |
| **Mechanical Grapple** | Ch3, aqueduct | reach ledges, pull spans and levers | pulls shields and small enemies · second line |
| **Echo Beacon** | Ch4, transit | a mark that echoes start from, and that shows what has changed | two marks · holds an echo's last pose twice as long |

One gadget button. The gadget that fits what is being looked at is chosen by itself; holding the button opens the ring.

## Progression
Nothing is bought and nothing has levels. Elias gets better because he found or mended something.
```
Core      Shift ─ Rewind ─ Echo ──┬─ Freeze ─ Accelerate ─ Future shift ─ Second echo
Escapement  Minute hand ── Mainspring ── Her balance ── Hour hand ── True
Gadgets     Compass ── Lens, Phase Key ── Grapple ── Beacon
Health      5 numerals, +1 for each five restored clocks (to 8)
Journal     opens with the first note; fills itself
```
**Restored clocks:** four in each region. Each is a checkpoint, a light on the map, safe ground, and a step towards health.

## Exploration
| Collectable | Count | Why it is worth finding |
|---|---|---|
| Hidden memories | 15 (3 a region) | short playable echoes; needed for the secret ending |
| Chronos Research | 12 pages (2, 3, 3, 3, 1) | how it works and who wrote which line; needed |
| Cycle records | 7 (5 in ch. 4, 2 in ch. 5) | the Architect's history; needed |
| Journals and letters | 40 | the people of Aethera |
| Lost artefacts | 10 (2 a region) | placed on a shelf in Quill's workshop, which fills up; he talks about each |
| Re-cut statues | 9 | the missing king |

No map markers for any of these. The compass leans.

## Interface
Minimal and made of the Core: one dial (bottom left) shows era, tension, health numerals and what is running.
Objective: one line, top right, fades. Prompt beside the object. **Journal** is a star atlas: Story, Characters, Regions, Memories, Research, Secrets.
**Menu:** Continue, New game, Chapters, Settings, Credits, Exit. **Pause:** Resume, Journal, Inventory, Settings, Main menu.

**Settings:** difficulty, hints, subtitles (size, speaker, backing), remapping, toggle or hold, camera speed and inversion,
shake, flashes, line thickness, high-contrast prompts, horror intensity (fewer chases, same story), quality, resolution scale, volumes.

## Saving
Automatic at clocks, puzzles and doors; three slots; versioned, written to a second file then swapped. Contents: facts,
quests, puzzles, bosses, collectables, abilities, gadgets, talked-to, place, settings (kept apart). Android: also saved when the app loses focus.

## Where things are written
Story `STORY_BIBLE` · world `WORLD_BIBLE` · people `CHARACTER_BIBLE` · places `LEVEL_DESIGN` · quests `QUEST_FLOW` · puzzles `PUZZLE_DESIGN` ·
fights `COMBAT_DESIGN`, `ENEMY_BIBLE`, `BOSS_DESIGN` · scenes `CINEMATIC_SCRIPT` · motion `ANIMATION_BIBLE` · look `ART_DIRECTION` ·
sound `AUDIO_BIBLE` · phones `MOBILE_DESIGN` · files `ASSET_MANIFEST` · state `PROGRESS`.
