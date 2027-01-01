# Enemy bible

Twenty-five enemies, five to a region. Each has its own silhouette, rhythm and answer to the Core. None is a recolour.

## Shared system (`EnemyManager`, `scripts/enemies/`)
- **States:** Dormant → Notice → Approach → Circle → Windup → Strike → Recover, plus Stagger, Open, Held, Dead.
- **Senses:** sight cone (distance, angle, line of sight on layer 1) and hearing (run 9 m, walk 3 m, strike 14 m,
  Core use 12 m). Each enemy lists its own numbers in an `EnemyDefinition` resource.
- **Turns:** at most two enemies attack at once on PC and one on mobile; the rest circle. Nobody attacks from off screen without a
  sound first.
- **Fairness:** windup at least 0.45 s (small) or 0.8 s (heavy). Every windup has a pose, a **gold glint** on the weapon and a sound.
  Hitboxes are active only while the trail is drawn.
- **Poise, not health bars.** Hits fill poise. At full poise the enemy is **Open** for 2.5 s: its mainspring shows,
  gold. Ordinary hits hurt little; hits while Open hurt a great deal.
- **Death:** mechanisms unwind and fall into parts; echoes lose their lines and become blank paper; creatures fold.
  Bodies stay until the room is left.
- **Reset:** on Elias's defeat the encounter restarts from its trigger with all enemies as they were.

### Answer to the Core
✔ works · ✖ immune · ↺ special, see the row.
**Freeze** holds 3 s (bosses 1 s). **Rewind** returns it to where it was 3 s ago, undoing its action. **Accelerate**
runs its mechanism too fast. **Shift** leaves it behind in its era. **Echo** draws it.

## Region 1: the Clockwork City. *Lesson: machines have a mainspring.*
| # | Enemy | Silhouette and motion | Attacks | Freeze | Rewind | Accelerate | Shift | Echo | How to beat it |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **Clockwork Mite** (swarm of 5–9) *(built, but for accelerate)* | winding key on six wire legs, hand-sized; skitters and stops in time with a tick | nip: takes hold of the coat and slows him, costs nothing yet. It bites after 3 s, or at once when three hold on. A skipped second shakes all of them off | ✔ | ✖ too light | ✔ unwinds and dies | ✔ | ✔ whole swarm | They move only on the tick. Strike between ticks, or accelerate the group |
| 2 | **Rusted Sentinel** | 2.4 m, a door with arms; shield is a clock door, one side seized | shield shove; overhead drop; turning sweep | ✔ | ↺ closes its guard again | ✔ bursts the shield arm | ✔ | ✔ turns its back | Always turns to its good side. Get round the seized one |
| 3 | **Mechanical Crawler** | long low ladder of ribs, a saw for a head; runs along walls | lunge; saw ride across the floor; drop from ceiling | ↺ becomes a step to climb | ✔ goes back up the wall | ✔ overshoots, sticks in the wall | ✔ | ✔ | Dodge the lunge near a wall: the saw jams and it is Open |
| 4 | **Temporal Wisp** | a knot of gold thread with a dial for an eye, flickers between eras | ray that *ages* the floor; blink | ↺ the only way to touch it | ✖ | ✖ feeds it | ↺ it is in the other era half the time | ✖ | Shift to where it is, hold, strike |
| 5 | **Broken Watchman** *(built, but for accelerate)* | a man's height, lantern for a head, truncheon; limps on the beat | two-beat combo; lantern flash (breaks lock-on); whistle calls others | ✔ | ✔ forgets he saw you | ✔ hurries into his own swing | ✔ | ✔ arrests the echo | First real duel: teaches the counter. Silence the whistler first |

## Region 2: the Forgotten City. *Lesson: some things repeat; learn the repeat.*
| # | Enemy | Silhouette and motion | Attacks | Freeze | Rewind | Accelerate | Shift | Echo | How to beat it |
|---|---|---|---|---|---|---|---|---|---|
| 6 | **Hollow Citizen** | market clothes, blank dial, carrying something; repeats one errand | none unless his errand is blocked; then a clutching grab | ✔ | ✔ restarts the errand | ✔ finishes it and fades | ✔ | ✖ ignores | Do not fight. Let the errand end. Killing one is possible and is noted |
| 7 | **Memory Leech** | paper ribbon eel, letters crawling on it | latches to the Core: abilities cost double until shaken off | ✔ | ✔ gives back what it took | ✖ | ✖ follows | ✔ prefers echoes | Offer it an echo, then cut it while it feeds |
| 8 | **Broken Knight** | tall plate armour with nobody in it, half missing, the missing half drawn in gold line | long three-hit sword phrase; thrust; the *missing* arm also hits | ✔ | ↺ makes it whole and harder | ✔ rust runs, arm drops | ↺ in the past it is whole and kneels | ✔ | The gold-line arm can be countered but not blocked |
| 9 | **Echo Hound** | lean dog of bell metal, no head, a hanging bell in the chest | pounce; ring that shows Elias's recent path; pack circling | ✔ stops the bell | ✔ | ✔ bell cracks | ✔ loses scent | ↺ **always** chases the older trail | It follows where you *were*. Lead it in a loop, take it from behind |
| 10 | **Archive Guardian** | a lectern walking on four drawers, flies pages | fan of pages; stamp that *files* (roots) him; shuts doors | ✔ pages hang: a stair | ✔ pages return to it, hitting it | ✔ shreds itself | ✔ | ✔ reads to it | Send the pages home |

## Region 3: the Drowned District. *Lesson: be quiet.*
| # | Enemy | Silhouette and motion | Attacks | Freeze | Rewind | Accelerate | Shift | Echo | How to beat it |
|---|---|---|---|---|---|---|---|---|---|
| 11 | **Drowned Echo** | a person seen through water, always sinking, hair and coat rising | embrace that pulls him down | ✔ | ✔ | ✔ drowns again, gone | ↺ on dry land in the past, and grateful | ✖ | Shift beside it. It says thank you, and goes |
| 12 | **Deepwater Stalker** | 4 m, flat as a ray until it stands; lure is a stolen lantern | bite from below; drag | ✔ 2 s | ✖ | ✖ faster | ✔ | ✔ | Blind; hears. Throw sound, cross while it turns. Open only out of water |
| 13 | **Flooded Guardian** | diving bell on two hydraulic legs, one window | stamp wave; grapple chain; jet | ✔ | ✔ sucks its water back | ✔ pump bursts | ✔ | ✔ | Drain the room: on dry ground it cannot turn fast |
| 14 | **Memory Parasite** | barnacle of little drawers, whiskers of ink | makes an object *wrong*: lifts reversed, doors shut | ✔ | ✔ leaves the object | ✔ hatches, two small ones | ✔ | ✖ | Not a fight but a fault. Find it on the machine and cut it off |
| 15 | **Tideborn** (aquatic temporal creature) | a shoal that forms a shape: hand, gate, wall | surrounds; the current moves him | ✔ becomes solid, walkable | ✔ current reverses | ✔ scatters | ✖ | ✔ | A moving hazard. Use it as a bridge |

## Region 4: the Last Tomorrow. *Lesson: they know what you can do.*
| # | Enemy | Silhouette and motion | Attacks | Freeze | Rewind | Accelerate | Shift | Echo | How to beat it |
|---|---|---|---|---|---|---|---|---|---|
| 16 | **Temporal Enforcer** | slim, white, cape of plates; blade is a straight line of light; no wasted motion | four-beat phrase with one delayed beat; freezes *Elias* 0.6 s | ↺ parries it | ✔ | ✔ | ✔ | ✔ 1 s | Counter the delayed beat. Its freeze has a tell: it stands still first |
| 17 | **Fractured Machine** | two halves of two machines sharing a leg | changes attack set when struck hard | ✔ one half | ✔ other half | ✔ tears apart | ✔ | ✔ | Hold one half, break the other |
| 18 | **Future Echo** | Elias in violet line, one chapter older | copies his last 4 attacks in order | ✔ | ✔ | ✔ | ✔ | ↺ they fight each other | Fight badly on purpose, then well |
| 19 | **Null Stalker** | a cut-out with static edges; four-legged, upright when still | silences gadgets within 5 m; rush | ✖ | ✖ | ✖ | ✖ | ✖ | Steel only. Teaches that Elias can fight without the Core |
| 20 | **Artificial Guardian** | a hedge clipped like a man, wired with brass | vines; seed mortar; regrows | ✔ | ↺ back to a seedling | ✔ overgrows, roots itself | ✔ | ✔ | Rewind to a seedling, step on it |

## Region 5: the Fractured Core. *Lesson: everything at once, by rules already taught.*
| # | Enemy | Silhouette and motion | Attacks | Freeze | Rewind | Accelerate | Shift | Echo | How to beat it |
|---|---|---|---|---|---|---|---|---|---|
| 21 | **Fractured Knight** | a Broken Knight assembled in the wrong order, sword for a leg | the same phrase, backwards | ✔ | ↺ plays it forwards: easy to counter | ✔ | ✔ | ✔ | Rewind it, then fight the phrase you know |
| 22 | **Timeline Leech** | leech as long as a street, lives in two eras at once | drains the *era*: the floor of this one fades | ✔ | ✔ | ✖ | ↺ cut in both eras | ✔ | One cut in each era |
| 23 | **Broken Architect** | an abandoned cycle-Elias in an unfinished gold mask, kneeling until spoken to | uses freeze, shift and echo, one each | ✔ | ✔ | ✔ | ✔ | ✔ | Each has one ability and the weakness of it. One will not fight; let him be |
| 24 | **Null Entity** | a missing rectangle of the picture | erases what it passes through, for 10 s | ✖ | ✔ brings back what it erased | ✖ | ✔ | ✖ | Cannot be killed. Lead it through the thing you want gone |
| 25 | **Temporal Abomination** | three earlier enemies sharing one windup | uses the three in a fixed order | ✔ | ✔ | ✔ | ✔ | ✔ | Each third keeps its own weakness from its own region |

## Motion, sound, models
| Enemies | Motion source | Model |
|---|---|---|
| 1, 3, 10, 12, 13, 14, 15, 17, 20, 22, 24 | procedural or keyed in Blender | built for PARADOX |
| 2, 5, 8, 16, 21, 23, 25 | humanoid clips (see `ANIMATION_BIBLE.md`) retargeted, re-timed | built for PARADOX |
| 6, 11, 18 | humanoid clips, sampled at 12 poses a second so that they tick | built; 18 reuses Elias in line shader |
| 4, 7, 9, 19 | keyed in Blender | built for PARADOX |

Sound per enemy: notice, move, windup, strike, hurt, open, death (7). See `AUDIO_BIBLE.md`.
**Spawn rule:** enemies are placed, never rained. Each has a reason to be in that room, written on its marker.
