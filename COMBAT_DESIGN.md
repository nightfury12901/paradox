# Combat design

Elias is an engineer with one good weapon and a feel for timing. A fight should look like someone finding the fault
in a machine that is trying to kill him. About a third of play time; never two fights without something between them.

## The weapon: the Escapement
The minute hand of the tower clock, hinged to a hilt built round an escape wheel. Folded, it hangs beside the Core.
Each swing advances the wheel by a tooth: it **ticks**, and blows landed on the tick are heavier.

| Chapter | Form | Adds |
|---|---|---|
| 1 | Minute hand: long, light | light chain, heavy, dodge cut |
| 2 | + Mainspring (Memory Keeper's gift) | charged heavy, plunging attack |
| 3 | + Seraphine's balance | counter window wider; counters give tension |
| 4 | + Hour hand: splits into two blades | directional and twin attacks |
| 5 | Both hands true | a finisher for every enemy kind |

## Controls
| Action | PC | Pad | Touch |
|---|---|---|---|
| Light | LMB | RT tap | Strike, tap |
| Heavy (hold to charge) | RMB | RT hold | Strike, hold |
| Dodge / timed evade | Space | A (see note) | Dodge |
| Counter | LMB during a glint | RT during a glint | Strike during a glint |
| Lock on | MMB, automatic by default | right stick click | automatic |
| Ability | R, F, Q, C (freeze), V (accelerate) | bumper wheel | one button, hold to choose |
| Finisher | E when Open | A when Open | the interact button |

*Note: on pads, A is use near an object and dodge otherwise; a prompt always wins.* Four touch buttons in total.

## Moves
Times at 60 fps: startup / active / recovery, in milliseconds.

| Move | Timing | Damage | Poise | Notes |
|---|---|---|---|---|
| Light 1, 2, 3 | 130/90/200, 120/90/210, 180/120/340 | 8, 8, 14 | 8, 8, 18 | dodge cancels recovery after 60 ms |
| Light 4 (from ch. 2) | 220/140/420 | 20 | 28 | forward step |
| Directional: back + light | 160/100/260 | 9 | 10 | steps away |
| Heavy | 340/120/420 | 24 | 34 | cannot be knocked out of it by small enemies |
| Charged heavy | +500 | 38 | 60 | breaks guards |
| Plunge | falling | 30 | 50 | from 1.5 m or more |
| Dodge | 50/320 safe/120 | | | 3.2 m |
| Dodge attack | 90/90/220 | 12 | 14 | |
| **Timed evade** | dodge within 140 ms of a hit | | | everything else slows to 35 % for 0.9 s; +25 tension |
| **Counter** | strike within 180 ms after a glint | 18 | 45 | opens light enemies at once; +20 tension |
| Finisher | 900–1600 | ends small, 120 on large | | safe throughout |

Input is buffered for 180 ms. Response is under 50 ms from press to first changed pose. Defaults are **Balanced**;
Story widens windows by 60 %, Hard narrows them by 25 %.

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
| 2 | **Ambush at the Lamps** | Ch1 plaza | crowd control, dodge | Lamps go out one by one; three Watchmen, then Mites from the drains. Lamps can be dropped |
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
turns it off. Blade trail is a brush stroke of gold that stays as drawn ink on the ground for 2 s. Blood is never
shown: what leaves an enemy is springs, paper or water. Enemies react to direction and strength: flinch, stagger, knock-down.
Every blow has a swing, a contact and a material layer of sound.

## Implementation
- `CombatManager` (autoload): turns, tension, hit resolution, hit-stop, slow-time (`Engine.time_scale` is not used;
  enemies read `EnemyManager.clock`, so that Elias stays responsive).
- `Hitbox`, `Hurtbox` (Area3D, layers 5 and 6); hits resolved once per swing per target, swept between frames.
- `MoveDefinition` resource: clip, timings, damage, poise, cancel windows. No numbers in code.
- `Fighter` component shared by Elias, echoes and humanoid enemies: a move an enemy does, Elias's echo could do.
- Layers: 1 world, 2 interactables, 3 player, 4 echo, 5 hits on enemies, 6 hits on player, 7 enemies.

## Tests that must pass
A bot with human reaction time (220 ms) wins every encounter on Balanced. No windup shorter than listed. A swing at 30
fps hits what it hits at 120. Echo, freeze and rewind on every enemy match the table in `ENEMY_BIBLE.md`.
