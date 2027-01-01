# Audio bible

**Rule from the owner: recordings only.** Nothing is synthesised in code. Recordings may be cut, layered, slowed or reversed.
Silence is a sound here: in Aethera something is always ticking, so the player notices when it stops.

## Places
| Region | Bed | Detail | Music |
|---|---|---|---|
| Clockwork City | wind, distant machinery | ticking that is never quite together until clocks are mended | solo clarinet and clock |
| Forgotten City | empty streets | bells far off; a market heard through a wall | strings, sparse, in a church |
| Drowned District | water, hull groans, muffled | drips, chains, one lamp buzzing | low piano, harmonium |
| Last Tomorrow | electrical hum, interference (recorded mains and radio) | trams that do not arrive | bowed metal |
| Fractured Core | all clocks at once | bells reversed | full ensemble |

Under water everything passes a low-pass and his own breathing is heard.

## The five beats
Each ability has a start, a held loop and an end. **Shift:** a great clock's strike heard from inside. **Rewind:** ratchet pulled back. **Freeze:** a hand laid on a bell.
**Accelerate:** a watch wound too far. **Echo:** his own footsteps, recorded on the spot and played back.
Gadgets: lens (glass on brass), grapple (line, ratchet, bite), beacon (tuning fork), key (tumblers), compass (a needle settling).

## Creatures
Seven sounds each: notice, move, windup, strike, hurt, open, death. Families: region 1 springs and iron; 2 paper, plate, bells; 3 water, hull, breath; 4 glass and current; 5 the earlier four, wrongly joined.
**Windups are audible and unique**: a player who cannot see the enemy can still counter.

## The Hollow Man
No sound of his own. As he comes, things stop, in this order: wind (20 m), machinery (14), clocks (10), cloth and echo (7), Elias's footsteps (4). At arm's length, nothing at all, then a child's hum, very low in the mix, only if the player stands still.

## Music
Four-note **hour** motif (the tower chime). Imogen's tune is the same four notes upside-down; it is hummed in the opening and not heard whole until scene 13.
| Theme | Layers |
|---|---|
| Exploration, each region | 2, often silent for minutes |
| Combat, each region | 3, follow threat |
| Six boss themes | 3, follow phase |
| Scenes: opening, warning, signature, her recording, origin | through-composed |
| Four endings | the same theme, resolved four ways (The Loop does not resolve) |

Music is off for four seconds after every boss.

## Voice
Text first; all lines work without sound. Small vocal sounds (breath, effort, a laugh) come from recordings. Full voices would need actors: a decision for the handover.

## What we already have (in the Hollow Knight project)
| | Count | Licence | Public repository |
|---|---|---|---|
| Music by Kevin MacLeod | 18 | CC BY 4.0, credit needed | yes, with credit |
| Kenney Impact Sounds | pack | CC0 | yes |
| Sonniss GDC recordings (cut) | part of 258 | in games, **not** passed on | **no**: `assets/private/` |
| Older made sounds (`audio/combat`) | 157 | ours, synthesised | do not use |

Reusing the other game's music would make the two sound alike; it is for placeholders. What is needed is in `ASSET_MANIFEST.md`.

## Engine
`AudioManager`: buses Master, Music, Ambience, World, Voice, UI, Under. Ogg for music and beds, WAV for short. At most 24 voices on a phone, nearest first.
Three takes of anything heard often. Subtitles can also name sounds (*[ticking stops]*).
