# Combat design

Elias is **more mage than swordsman** (the owner's decision, 1 January 2027). He never holds a weapon: he casts through the
Chronos Core, and a clock's hand follows him and strikes when asked. A fight should look like someone finding the fault
in a machine that is trying to kill him. About a third of play time; never two fights without something between them.

## The weapon: the Escapement
A clock's hand, found standing in the tower floor. It rests beside the Core, hovers at his shoulder in a fight, and grows
to almost three times its length to strike. Until he has it (`escapement_taken`) he cannot fight at all.

| Chapter | Form | Adds |
|---|---|---|
| 1 *(built)* | Minute hand | seconds (darts), hour stroke, returned blow, skipped second, midnight |
| 2 | + Mainspring (Memory Keeper's gift) | held hour stroke; a fall from above |
| 3 | + Seraphine's balance | counter window wider; counters give more tension |
| 4 | + Hour hand: two hands in the air | strikes from two sides |
| 5 | Both hands true | a finisher for every enemy kind |

## Controls
| Action | PC | Pad | Touch |
|---|---|---|---|
| Seconds (darts) | LMB | RT | Strike, tap |
| Hour stroke | RMB | RB | Strike, hold |
| Skipped second (blink) | Space in a fight, Ctrl always | LT, or A in a fight | Dodge |
| Jump | Space out of a fight | A | Dodge |
| Counter | LMB during a glint | RT during a glint | Strike during a glint |
| Lock on, let go | MMB or T, automatic by default | right stick click | automatic |
| Mark the next enemy round | Tab or wheel | D-pad right | to come |
| Ability | R, F, Q, C (freeze), V (accelerate, to come) | X, B, Y, LB | one button, hold to choose |
| Finisher | E when Open | A when Open | the interact button |

*Note: on pads, A is use near an object and dodge otherwise; a prompt always wins.* Four touch buttons in total.

## Moves
Times at 60 fps: startup / active / recovery, in milliseconds.

| Move | Timing | Damage | Poise | Notes |
|---|---|---|---|---|
| Seconds 1, 2, 3 *(built)* | 130/90/200, 120/90/210, 180/120/340 | 6, 6, 10 | 3, 3, 8 | darts; reach 16 m, half damage past 9 m; the third casts three |
| Hour stroke *(built)* | 340/120/420 | 22 | 22 | sweep of 220°, 4.3 m; small enemies cannot knock him out of it |
| Returned blow *(built)* | 70/90/380 | 18 | 45 | strike during a glint; +20 tension |
| Skipped second *(built)* | 180 ms, safe 320 | | | 3.2 m; leaves a gold ghost |
| **Timed evade** *(built)* | within 140 ms of a hit | | | everything else slows to 35 % for 0.9 s; +25 tension |
| Midnight *(built)* | 740/120/560 | ends small, 120 on large | | E when Open; gives one numeral back; safe throughout |
| Held hour stroke, fall from above | chapter 2 | 38, 30 | 60, 50 | |

The glint shows 0.34 s before the blow lands on Balanced. (The first design said 180 ms, which nobody with a 220 ms reaction can answer.)
Numbers live in `resources/moves/*.tres`, written by `tools/build_scenes.py`.

Input is buffered for 180 ms. Response is under 50 ms from press to first changed pose. Defaults are **Balanced**;
Story widens windows by 60 %, Hard narrows them by 25 %.

## A crowd
Each kind takes turns among its own: one Watchman at a time, two Mites. Those waiting stand off and come round from other sides.
Nobody begins a blow from outside the picture until he has been outside it for 1.5 s, and a glint outside the picture shows at its edge.
Something within 2.8 m takes the mark from someone farther than 4.5 m.

## Tension
One resource, shown as the arc round the Core dial, 0–100. Filled by hits (+4), counters and timed evades. Spent on
time in combat:

| Ability | Cost | On an enemy |
|---|---|---|
| Freeze | 25 | held 3 s; stored hits land together when it ends |
| Rewind | 25 | three seconds back: position, guard, action |
| Accelerate | 35 | mechanisms overrun; see the enemy's row |
| Echo | 20 | repeats Elias's last 4 s; draws enemies |
| Shift | 0, 2 s between uses | leaves attackers behind; they wait at the same spot |
| Temporal finisher | 50 | one blow that lands in three eras |

Outside combat abilities are free, so puzzles never wait on a bar.

## Health and defeat
Five **numerals** on the dial. A light hit takes one, a heavy two. Restored at true clocks and by finishers (one).
At zero the Core does what it does: the last few seconds run backwards, and he stands at the last true clock.
No lost items, no walk longer than 30 s.

## Environmental combat
Each arena offers at least two of these, visible before the fight starts:
freeze moving machinery (a stopped piston is cover, a running one is a weapon) · cut a suspended load · open a
steam valve · send a projectile home (rewind) · raise or lower a platform with enemies on it · an echo on a plate ·
knock an enemy across an era where there is no floor.

## The eleven set-piece encounters
| # | Encounter | Where | Purpose | Beats |
|---|---|---|---|---|
| 1 | **The Watchman on the Stair** | Ch1 tower interior | first duel; counter | He salutes, and the salute turns into a windup. One enemy, no tricks. Slow-motion prompt once |
| 2 | **Ambush at the Lamps** *(built)* | Ch1 plaza | crowd control, dodge | Lamps go out one by one; three Watchmen (85 % of their health). When the first falls five Mites come out of the drains, when the second falls four more. A lamp can be let fall, by hand at its post or by the hour stroke: 55 damage within 2 m, once each |
| 3 | **The Running Bridge** | Ch1 approach to the engine | moving ground | A chain bridge winds itself in, 60 s. Two Sentinels; freeze the drum to stop losing ground |
| 4 | **Engine Floor** | Ch1 underground engine | environment | Four pistons, three waves, no wave bigger than five. Accelerate a piston to clear a lane |
| 5 | **The Cathedral Guardian** | Ch2 cathedral | rewind in combat | One Broken Knight whole in the past. Ring the bell to stagger it; it kneels when the bell is complete |
| 6 | **The Long Gallery** | Ch2 palace | stamina, style | One unbroken corridor, five short fights, doors opening onto other afternoons. Few walls for the camera to hit |
| 7 | **Pressure** | Ch3 research facility | fighting half-submerged | Water rises with the fight; Guardian pair; the room drains if the pump is hurt |
| 8 | **Out of the Dark** | Ch3, then Ch4 | escape | The Hollow Man. No combat. See his rules |
| 9 | **Laboratory Nine** | Ch4 laboratories | enemies who use time | Enforcers and a Null Stalker: the Core is silent for the middle third |
| 10 | **The Duel** | Ch4 chamber | identity | The Architect |
| 11 | **Eight Minutes** | Ch5 Heart | everything | The final confrontation |

## Feel
Hit-stop 45 ms light, 90 heavy, 140 finisher; nothing for the player's own hurt beyond 60. Shake only for heavy, bosses and falling things; a slider
turns it off. Spells are drawn: dials of gold line on the air and the ground, a brush stroke behind the great hand. Blood is never
shown: what leaves an enemy is springs, paper or water. Enemies react to direction and strength: flinch, stagger, knock-down.
Every blow has a swing, a contact and a material layer of sound.

## Implementation
- `CombatManager` (autoload): turns, tension, hit resolution, hit-stop, slow-time (`Engine.time_scale` is not used;
  enemies read `CombatManager.clock`, so that Elias stays responsive).
- No hitbox areas. A `Hurtbox` is a capsule; a blow is a sector test and a dart a swept path, once per swing per target.
- `MoveDefinition` resource: clip, timings, damage, poise, cancel windows. No numbers in code.
- `Fighter` component shared by Elias, echoes and humanoid enemies: a move an enemy does, Elias's echo could do.
- Collision layers: 1 world, 2 interactables, 3 player, 4 echo, 7 enemies.

## Tests that must pass
A bot with human reaction time (220 ms) wins every encounter on Balanced. No windup shorter than listed. A swing at 30
fps hits what it hits at 120. Echo, freeze and rewind on every enemy match the table in `ENEMY_BIBLE.md`.
