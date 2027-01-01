# Puzzle design

## Promises
Every puzzle: shows its parts before its problem · can be solved only by understanding · has one rule new, all
others known · answers each action within a second · cannot be broken or made unwinnable · remembers that it is done.

**Hints** (`PuzzleDefinition.steps`): after 90 s without progress Elias remarks on the *problem*; after 4 min on the
*part*; on request (hold H) he says the next step. Off, gentle, or always, in Settings.
**Reset:** lever by the exit, or leave the room. Facts that are history stay; loose parts go home.

## The heart of it: change the past, use it in the present
The owner's rule (1 January 2027): the puzzles are solved *with* the time powers, and above all like this: **go to the past, move
something, come back, and what was moved then is what helps now.**
- Every new place has at least one puzzle of this kind, and it is on the main way, not in a corner.
- The present shows the lack first: a ledge too high, a gap, a plate with nothing on it. The past shows the thing that could mend it.
- What he moves is a real object he pushes, carries, turns or hangs up, and he chooses where it goes. Not only a lever that sets a fact.
- In the present it stands where he left it, with the years on it: a cupboard has lost its doors but bears his weight, a sapling is a tree.
- Put in the wrong place it is simply of no use; he can go back and move it again. Nothing can be lost for good.
- No other power may get round it. A puzzle that can be solved without touching time is not finished.

Built so far of this kind: The Same Room, The Broken Bridge, The Suspended Elevator. Those three set a fact. The Cupboard is the first where he chooses the place.

## Framework
Built: `TimelineManager` facts, `TemporalObject`, `Interactable`, `PuzzleDefinition`, `TemporalRecorder`, `EchoRecorder`,
`PressurePlate`. `MovedThing` (pushed and pulled in the past; its place is kept in the history and the save, and its aged twin stands there in the present). To build: `GearSocket`, `Pendulum`, `Valve/WaterLevel`, `LightBeam`, `Dial` (symbols), `MovingPlatform`, `LoopRoom`.
A puzzle is a scene plus a definition resource. It knows facts, never other puzzles.

## When each ability arrives
| Ability | Chapter | Taught by |
|---|---|---|
| Shift past/present | 1 | The Broken Bridge |
| Rewind | 1 | The Lost Gear |
| Echo | 1 | Two of You |
| Freeze | 1, underground engine | The Frozen Pendulum |
| Lens, Phase Key | 2 | The Memory Archive, The Royal Seal |
| Accelerate, Grapple | 3 | The Water Clock, The Broken Aqueduct |
| Shift to the future, Beacon | 4 | The Future's Shadow, The Infinite Corridor |
| (Compass) | 1 | the Clockmaker's gift |

No puzzle may need something from a later row.

## Chapter 1: the Clockwork City
| Puzzle | Set-up | Solution | Uses |
|---|---|---|---|
| **The Lost Gear** *(built)* | The gear seized on the winch breaks off and rolls into the chasm | Stand by its path and rewind; take it while it is held | rewind |
| **1 The Broken Bridge** *(built)* | Broken now; in the past raised, its winch missing a gear | Carry the present's gear to the past, fit it, lower the bridge, come back | shift |
| **Two of You** *(built)* | A portcullis on two plates 18 m apart | Record standing on one; stand on the other | echo |
| **The Same Room** *(built)* | The chamber door is rusted shut | In the past the key is still in it. Unlocked then is unlocked now | shift |
| **2 The Missing Clock Hand** *(put aside: the Escapement is found in the tower floor for now)* | The plaza dial has no minute hand, so its door cannot open at 11:52 | The hand's *shadow* still falls in the past: follow it to where it was buried. It becomes the Escapement | shift, looking |
| **3 The Frozen Pendulum** *(built)* | A pendulum is stopped across a gap; running, it is too quick to ride | Start it, freeze it at the top of its swing, ride it across | freeze, jump |
| **4 The Clockmaker's Door** | Three dials: bread, lamp, bell. No numbers | Each hour is found in the workshop's past: when the bread was stamped, the lamp lit, the bell rung | observation |
| **The Cupboard** *(built)* | The stair to the loft has rotted away, and the loft is too high to reach | In the past, push the tall cupboard under the loft's edge. In the present it still stands there, without its doors: climb it | shift, moving things |
| **5 The Three Gear Sequence** | Three shafts must turn together; each gear falls out after 7 s | Rewind the slowest first, echo the second, hold the third by hand | rewind + echo |
| **6 The Observatory Alignment** | Star rings, whole in the past sky and broken in the present | Turn the rings in the present to match the sky seen in the past | shift, memory |
| **7 The Tower Heart** | Four drive trains, one power | Route the shafts; freeze the brake while an echo holds the clutch | all |
| **8 The Suspended Elevator** *(built; comes straight after the pendulum)* | A lift stuck between floors, cable cut in the present | Raise it in the past to where the present's wreck makes a stair | shift |

## Chapter 2: the Forgotten City
| Puzzle | Set-up | Solution | Uses |
|---|---|---|---|
| **1 The Cathedral Bell** | Three shards; each falls back after being lifted | Call the shards back in the order they broke, last first; the bell holds because it agrees with itself | rewind order |
| **2 The Memory Archive** | A catalogue whose titles change with the era | The lens shows which entry never changed: that is the true one | lens |
| **3 The Fallen Monument** | A king's statue lies across the road | Rewind it half-way; stop it with a freeze as a ramp | rewind + freeze |
| **4 The Empty Marketplace** | Citizens repeat one afternoon; the key is in a moving hand | Learn the loop, then block one errand so that two meet and the key is set down | observation |
| **5 The King's Last Message** | A letter with every name missing | Statues across the region were re-cut; the first name under each re-cutting spells it | lens, exploration |
| **6 The Royal Seal** | A door that opens only for a ring with a gap | The gap is where the Core's light must fall; mirrors, two eras | light, phase key |
| **7 The Memory Garden** | Four beds flower only in the right season | Each bed is tended by an echo: give each its tool | shift, kindness |
| **8 The Forgotten Passage** | A wall where a corridor should be | The corridor was bricked up *after* the map was drawn. Arrive before the bricks | shift |

## Chapter 3: the Drowned District
| Puzzle | Set-up | Solution | Uses |
|---|---|---|---|
| **1 The Drowned Gate** | A sluice that opens only dry | Freeze the inflow, swim the gap, turn the wheel from within | freeze |
| **2 The Water Clock** | Twelve bowls fill in turn over an hour | Accelerate the one that holds the others back | accelerate |
| **3 The Sunken Library** | Books float to the ceiling when flooded | Flood to reach the gallery, drain to walk it: two books, one trip | water level |
| **4 The Broken Aqueduct** | Channels missing between pillars | Grapple pulls a span; rewind holds it while water crosses | grapple + rewind |
| **5 The Final Recording** | Her message has been cut and re-joined | Put the pieces in order by her cuffs, not by her words | attention |
| **6 The Pressure Chamber** | Two doors, never both shut | An echo cranks one while Elias passes the other | echo + water |
| **7 The Submerged Elevator** | A car that sinks under his weight | Let it sink, accelerate the pump beneath: it rises with the water | accelerate |
| **8 The Three Water Levels** | High, middle, low: each opens one thing and shuts another | Find the order in which nothing already opened is needed again | planning |

## Chapter 4: the Last Tomorrow
| Puzzle | Set-up | Solution | Uses |
|---|---|---|---|
| **1 The Future's Shadow** | A door exists only as a shadow in the present | Build what casts it, in the past; walk through it in the future | three eras |
| **2 The Infinite Corridor** | It repeats; something differs each time | Mark it with the beacon. Walk *towards what changed*; turn back when nothing has | beacon |
| **3 The Missing Researcher** | Seven desks, eight cups | Reconstruct the day; the eighth was erased, and his chair is the key | lens |
| **4 The Architect's Machine** | A machine that undoes each step | Do the steps in reverse: it will mend them into place | rewind, inverted |
| **5 The Identity Paradox** | A lock that asks for Elias's name, hand and age | Two of the three are the Architect's. Use his glove | story |
| **6 The Collapsing Timeline** | Floors vanish in a fixed rhythm | Each floor is missing in only one era. Shift on the beat | rhythm |
| **7 The Observation Tower** | Five telescopes, five regions | Aim each at the clock the player mended in it | memory of the game |
| **8 The Multiple Elias Sequence** | Four plates, one echo | The Future Echoes copy him too. Be copied | echo, enemies |

## Chapter 5: the Fractured Core
| Puzzle | Set-up | Solution | Uses |
|---|---|---|---|
| **1 The Hall of Memories** | Scenes from the game with one thing wrong | Set right what really happened, as *this* player did it | recall |
| **2 The Broken Beginning** | The Awakening Chamber, scattered across the sky | Rebuild it; the last piece is the gear | rewind, platforms |
| **3 The Five Timelines** | One bridge from five bridges | Each region's span works by that region's rule | all |
| **4 The Infinite Staircase** | It climbs for ever | Go down, backwards, looking up | looking |
| **5 The Final Recording** | The whole message at last | Stand where she stood; say nothing; let it play | patience |
| **6 The Temporal Anchor** | Three weights: what was, is, could be | Put on each a thing the player has carried | meaning |
| **7 The Two Elias Paradox** | Two doors, each held by the other | Trust the Architect to hold his | echo, trust |
| **8 The Last Mechanism** | The brake Seraphine drove in | It can be pulled, broken, turned back, or shared | the ending |

Optional puzzles and their rewards are in `QUEST_FLOW.md`.

## Testing
Each puzzle has an automated solution, and a test that the *wrong* actions neither solve nor break it. Target times for a new
player: 3–8 minutes, multi-stage up to 15.
