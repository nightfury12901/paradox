# Quest flow

`QuestManager` holds quests as resources: steps are facts; a step is done when its fact is set, in whatever order the player does them. Completing nothing early can block anything later.
Objective text is what Elias would say, one line.

## Main quests
| Ch | # | Quest | Done when | Opens |
|---|---|---|---|---|
| 1 | 1 | Awakening | he stands | |
| | 2 | Find the Chronos Core | `core_taken` *(built)* | shift |
| | 3 | Escape the chamber | `chamber_left` *(built)* | plaza |
| | 4 | Cross the broken bridge | `bridge_solved` *(built)* | tower door |
| | 5 | Restore the tower mechanism | `gate_raised`, `watchman_1_fallen`, `pendulum_crossed`, `lift_solved`, `clock_restored` *(built)* | Escapement; freeze; upper floors |
| | 5b | Cross the square: the ambush at the lamps | `ambush_won` *(built)* | – |
| | 5c | Follow the lit window; reach the loft | `workshop_entered`, `cupboard_moved`, `drawing_read` *(built)* | – |
| | 6 | Find the Clockmaker | spoken to | compass |
| | 7 | Investigate the observatory | rings aligned | engine key |
| | 8 | Enter the underground engine | three gears | |
| | 9 | Activate the tower heart | Sentinel done | viaduct |
| | 10 | Discover Seraphine's warning | seen | chapter 2 |
| 2 | 1 | Reach the Forgotten City | | |
| | 2 | Open the Grand Gate | monument | market |
| | 3 | Investigate the marketplace | key | archive |
| | 4 | Find the Royal Archive | lens | garden, cathedral |
| | 5 | Reconstruct the Cathedral Bell | bell rings | aqueduct (later), undercity |
| | 6 | Explore the palace | seal | phase key |
| | 7 | Discover the history of the Initiative | king's rooms | |
| | 8 | Find the Memory Sanctum | passage | |
| | 9 | Confront the Memory Keeper | the signature | chapter 3; Mainspring |
| 3 | 1 | Enter the Drowned District | | |
| | 2 | Restore the water gate | gate, aqueduct | grapple |
| | 3 | Reach the residential quarter | her house | |
| | 4 | Discover the Water Clock | bowls | accelerate; levels |
| | 5 | Explore the submerged library | two books | |
| | 6 | Find the Ferryman | crossed | facility |
| | 7 | Enter the research facility | pressure chamber | |
| | 8 | Reconstruct the final experiment | recording in order | |
| | 9 | Discover the truth about the Great Fracture | Warden; recording | chapter 4; her balance |
| 4 | 1 | Enter the future | shadow door | third era |
| | 2 | Discover the transit network | beacon | |
| | 3 | Explore the temporal laboratories | the hunt | |
| | 4 | Recover the Architect's research | researcher's chair | |
| | 5 | Reach the Observation Tower | telescopes | |
| | 6 | Navigate the Infinite Corridor | out | |
| | 7 | Enter the Architect's Archive | coats | |
| | 8 | Discover the truth about the loops | Machine | |
| | 9 | Confront the Architect | mask | chapter 5; hour hand |
| 5 | 1 | Enter the Fractured Core | | |
| | 2 | Navigate the Hall of Memories | | |
| | 3 | Reconstruct the original experiment | Broken Beginning | The Beginning |
| | 4 | Find the Architect's final memory | played | |
| | 5 | Discover the origin of the Hollow Man | stood still, or arrows | |
| | 6 | Reach the Original Temporal Anchor | weights | |
| | 7 | Confront the Architect | stages 1–4 | |
| | 8 | Decide the fate of Aethera | the choice | an ending |

Chapter 2 opens up after the Archive: garden, cathedral and palace can be done in any order. Chapter 3 after the Water Clock: library, crossing, old observatory.

## Side quests
★ needed for The Paradox.

| Ch | Quest | Given by | What happens | Reward |
|---|---|---|---|---|
| 1 | ★ The Clockmaker's Missing Blueprints | Quill | three sheets, in three eras of the same drawer; the third is the winch | longer hold; his shelf |
| 1 | Three Abandoned Clocks | compass | mend three street clocks | health; lit streets |
| 1 | The Hidden Workshop | a draught | under Quill's floor: a small dial, unfinished | ◆ |
| 1 | Lost Research Notes | desk in F | | ✎ ✎ |
| 1 | The Lamplighter's Last Lamp | Tam | hang a lamp where there is no post | he lights the plaza in the present |
| 2 | Lost Family Letters | Archivist | five letters to five doors | artefact |
| 2 | The Marketplace Clock | Widow Harrow | the afternoon reaches evening at last | health |
| 2 | ★ The Identity of the Missing King | first statue | nine statues; a name said aloud in the palace | wider reach |
| 2 | The Hidden Children's Chamber | chalk arrows | hide and seek | ◆; arrows now appear in ch. 5 |
| 2 | The Memory Garden in Full | garden | all four seasons at once | ◆ |
| 3 | The Missing Journal | library | Seraphine's, with a name cut out | ✎ |
| 3 | The Aqueduct Restored | entrance | water to the upper city: ch. 2 fountains run | shortcut |
| 3 | ★ The Three Preserved Memories | old observatory | hers, his, and one from behind a small mask | her clasp |
| 3 | The Hidden Passage | third landing | a street the sea never found | artefact |
| 3 | Four Seconds | Ines Carrow | free her from a rescue that fails by four seconds | grapple line |
| 4 | Failed Experiment Records | laboratories | | ✎ |
| 4 | ★ Previous Versions of Elias | the coats | five coats, five things in their pockets | records |
| 4 | The Garden That Waited | gardens | let one thing die properly | artefact |
| 4 | The Hidden Chamber | corridor | where he sleeps. A bowl, covered | changes a line in ch. 5 |
| 4 | Fragments of the Loops | compass | | second echo sooner |
| 5 | ★ The Small Boots | Collapsing City | carry them to the winch | |
| 5 | The Truth, to Quill | Hall of Memories | say it | Quill stops repeating |
| 5 | Goodbyes | every echo helped | each is somewhere here | endings show them |

## State that endings read
`memories == 15 · story_sides == 5 · research == 12 · cycle_records == 7 · hollow_origin` → The Paradox. `broken_beginning` → The Beginning.
Nothing needed is missable: the Threshold allows return to every region until the Heart's door closes, and the game says so at that door.

## Changes from the brief
Main quest order in chapter 1: the bridge comes before the tower mechanism, because the tower stands beyond it (and that part is built). Nothing was removed.
