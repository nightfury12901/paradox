# Asset manifest

Status words: **in** (in the game), **have** (on this machine, not in the game), **build** (we make it), **need** (the owner fetches it).
Nothing below stops the work: everything marked *need* has a stated fallback.

## For the owner: what to fetch
Put files in `C:/Users/CHINMAY MISHRA/Downloads/paradox_assets/` in the folders named here. Keep any licence text.

### 1. Pictures (most useful)
| Folder | What | Why | Without it |
|---|---|---|---|
| `references/` | the **painterly clock tower illustration** named in the brief | primary visual reference; it was never attached | we follow the written description |
| `references/` | the **clock tower blockout** (picture, or the Godot/Blender file) | composition reference; no such scene exists in this project | as above |

### 2. Mixamo (free, needs an Adobe account). FBX Binary, **Without Skin**, 30 fps, no key reduction, "In Place" ticked where offered
| Search for | For | Fallback |
|---|---|---|
| *Climbing Ladder*, *Climbing Up Wall* | tower, engine | keyed by hand |
| *Hanging Idle*, *Braced Hang Shimmy* | ledges | keyed |
| *Crouched Sneaking Left*, *Crouched Sneaking Right* | hiding | CC0 crouch walk |
| *Running Slide*, *Falling To Landing* | escapes | CC0 jump land |
| *Great Sword Slash*, *Great Sword Jump Attack*, *Great Sword Casting* | Broken Knight, Fractured Knight | owner's earlier takes |
| *Standing Torch Idle 01*, *Standing Melee Attack Downward* | Broken Watchman | owner's earlier takes |
| *Mutant Walking*, *Mutant Swiping* | Sentinel, Abomination | owner's earlier takes |
| *Sitting Idle*, *Sitting Talking*, *Writing* | Architect, Archivist | keyed |
| *Old Man Idle* | Quill | keyed |

Names are as they appeared in Mixamo's library when last known; if one is missing, the nearest match will do.

### 3. Sound (recordings, free licences; CC0 best). WAV or Ogg
| Set | Amount | Good places |
|---|---|---|
| clocks: pocket, wall, tower; winding; chime; strike from inside | 25 | freesound.org (CC0 filter), Sonniss GDC bundles |
| gears, ratchets, chains, winches, pistons, steam | 40 | same |
| bells: whole, cracked, far; bell-metal scrapes | 12 | same |
| water: drips, drain, flood, under water, hull | 25 | same |
| electrical hum, radio interference, tram | 12 | same |
| paper: pages, tearing, drawers | 12 | same |
| sword: whoosh, metal on iron, on stone, on paper | 30 | have some: Kenney, Sonniss |
| music: see `AUDIO_BIBLE.md` | 15 to 25 pieces | Kevin MacLeod is usable but already heard in Hollow Knight |

### 4. For Android
A phone to test on, and later a **release signing key** made by the owner (never in the repository).
Godot 4.8 export templates: Godot → Editor → Manage Export Templates → Download.

### Not needed
Character, enemy or building models. Downloaded ones have faces, photo textures and other people's designs; ours are built to the style.

## In the game
| Asset | File | Made by |
|---|---|---|
| Elias, 7 clips | `assets/characters/elias.glb` | `tools/blender/elias.py` |
| Square, tower, houses, city, two eras | `assets/environments/` | `tools/blender/environment.py` |
| Gears, bridge, winch, gate, plates, lamps, stones | `assets/props/` | same |
| Lettering | `assets/fonts/paradox_scratch.ttf` | `tools/make_font.py` |
| Ink noise | `shaders/ink_noise.png` | `tools/make_noise.py` |

Everything so far is original. `documentation/ASSET_CREDITS.md` gets a line before anything else comes in.

## On this machine, may be used
Base: `C:/Users/CHINMAY MISHRA/Downloads/hollowknight_stage1_wip/hollowknight/assets/`

| What | Where | Licence | Public repository |
|---|---|---|---|
| 42 CC0 clips (swords, dodge, jump, climb, hit, death, crouch, push) | `characters/kael_v5/kael_v5.glb` | CC0, Quaternius | yes |
| Duelist 33, steps 21, people 31, sentinel 39, breaker 20, folk 14, dragon 9, water 4, others 22 | `characters/mixamo/*.glb` | Mixamo | **no** |
| Loose takes: Bayonet Stab, Carrying, Crying, Kneeling Idle, Slash Advance, Smash, Swimming, Terrified, Treading Water, Upward Thrust, Walking, two dances | `Downloads/*.fbx` | Mixamo | **no** |
| Zombie pack: walk, run, crawl, attack, bite, scream, deaths | `Downloads/Scary Zombie Pack.zip` | Mixamo | **no** |
| Kenney impact sounds | `Downloads/hollowknight_stage1_wip/kenney_impact-sounds.zip` | CC0 | yes |
| Recorded sounds, 258 files | `audio/recorded/` | partly Sonniss | **no** |
| 18 pieces of music | `audio/music/` | CC BY 4.0 | yes, credited |

**Looked at and refused:** `characters/cast/hollow_man.glb` shares a name with ours but is that game's character; the Sketchfab bodies
(armoured women, knights, angels) have other artists' designs and would not look drawn; Megascans are photographs.

## To build (Blender, by script)
| Chapter | Characters | Enemies and boss | Places |
|---|---|---|---|
| 1 | Quill, Seraphine, the Escapement (5 forms), the Hollow Man | 1–5, Clockwork Sentinel | A, B, D, F, G, H; houses replaced |
| 2 | Archivist, citizens (6 from parts) | 6–10, Memory Keeper | 8 |
| 3 | Ferryman and boat, Ines | 11–15, Drowned Warden | 8, water shader |
| 4 | Architect, Halloran | 16–20 | 8, future line shader |
| 5 | Imogen's things | 21–25, True Form | 7 |
| All | gadgets (5), interface symbols, collectables (artefacts 10) | | |
