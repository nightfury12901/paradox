# Animation bible

**Rule:** motion says who somebody is before the costume does. Poses are strong enough to read as drawings. Fights are animated at full rate;
echoes at 12 poses a second, so that they tick.

## Sources (checked 1 January 2027)
| Source | Have | Licence | May be in the public repository |
|---|---|---|---|
| Built in Blender for PARADOX | idle, walk, run, shift, interact, pull, fall | ours | yes |
| Quaternius Universal Animation Library 1 and 2 (in the Hollow Knight project, `kael_v5.glb`, 42 clips) | swords, dodge, jumps, climbs, hits, death, push, crouch | CC0 | yes |
| Mixamo takes downloaded by the owner (`assets/characters/mixamo/*.glb` there; 13 loose `.fbx` and `Scary Zombie Pack.zip` in Downloads) | ~140 | use in games, **not** redistribution of the files | **no**: `assets/private/` only |

Retargeting: a Blender script copies world-space rotation differences from the source skeleton (`pelvis, spine_01…`) to ours (`hips, spine, chest…`),
then re-times key poses to `COMBAT_DESIGN.md`. Coat, scarf and Core bones are simulated by rule on top, as in `elias.py`.
Exported game files contain retargeted motion. Any made from Mixamo also stay out of the repository.

## Elias
| Need | State | Source clip |
|---|---|---|
| idle, walk, run, fall, interact, shift, pull | **built** | ours |
| sprint | to do | `Sprint_Loop` |
| jump start, air, land | to do | `Jump_Start`, `Jump_Loop`, `Jump_Land` |
| climb ledge, ladder | ledge to do; **ladder missing** | `ClimbUp_1m`; need *Climbing Ladder* |
| crouch idle and walk, hide | to do | `Crouch_Idle_Loop`, `Crouch_Fwd_Loop` |
| inspect, kneel and mend | to do | `PickUp_Table`, `Fixing_Kneeling` |
| dodge in four directions | roll to do; **side and back steps** | `Roll`, `KxSideA–D`, `KxAbout` (private) |
| casting 1–3 | built | keyed (`tools/blender/fight_clips.py`) |
| heavy, finisher, cast, blink | built | keyed; held stroke and fall from above in chapter 2 |
| counter, hit, knockdown, rise, jump, climb, hang, wake | built | keyed, and CC0 motion turned on to our rig |
| two hands in the air (ch. 4) | to do | keyed from the casting set |
| flinch, stagger, knock-down, get up | to do | `Hit_Chest`, `Hit_Head`, `Hit_Knockback`, `LayToIdle` |
| death | to do | `Death01` |
| core: freeze, rewind, accelerate, echo | to do | `Spell_Simple_*`, additive upper body |
| lens, grapple, beacon, key, compass | to do | keyed |
| swim, tread | to do | `KxSwim`, `KxTread` (private) |
| finishers (one per humanoid kind, one per machine kind) | to do | keyed in pairs |
| lie and wake; sit; lower the Core; lift something small | to do | `LayToIdle` + keyed |

**AnimationTree:** base state machine (ground, air, crouch, water, combat) → upper-body layer for the Core and gadgets → additive lean and breath.
Blends 80–160 ms; attacks enter in 50.

## The cast
| | Source | Signature |
|---|---|---|
| Seraphine | `Idle_Talking_Loop`, `Walk_Loop`, keyed | folds her cuffs; leads with the shoulder |
| The Architect | `Dx*` duelist set (private), CC0 swords as fallback | never repositions his feet; turns small things over, as Elias does |
| Quill | keyed, upper body only | taps twice before every answer |
| The Archivist | keyed | folds down to your height |
| The Ferryman | keyed pole loop | stops poling exactly when you think of something |
| The Hollow Man | keyed by hand, no library motion | feet land where they should not; the coat lags by nine frames |

## Enemies and bosses: clip lists
Every enemy: idle, notice, move, circle (if it circles), each attack (windup, strike, recover), hurt in two directions, stagger, open, held
(a pose), death in two ways. Sources in `ENEMY_BIBLE.md`.

| Boss | Beyond that list |
|---|---|
| Clockwork Sentinel | wake from wall; turret spin, stall and jam (procedural ring); gear throw; shield up and broken; kneel; offer |
| Memory Keeper | lower the head; six arms solved by IK to targets; page storm; cradle a light; read |
| Drowned Warden | rise; swim; surface slam; chain cast and haul; valve turn; flood stagger; go dark |
| The Architect | sit and talk; courtesy parry; three compass phrases; rewind his own wound; fold the room; mask break |
| The Hollow Man | walk (seen, unseen); pause at a clock; look at drawings; take; kneel; come undone |
| Final | both men rebuild the machine from either side: 14 paired clips |

Gait for non-humans (Crawler, Hound, Lectern, Tideborn) is procedural: feet planted by ray, body carried by springs.

## Checks
No foot slides more than 4 cm in a loop. Every attack's strike frame matches its `MoveDefinition` within one frame. Each clip is photographed from two
sides (`tests/poses.tscn`) before it is accepted.
