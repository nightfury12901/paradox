# Mobile design

Android is the first platform. Everything is designed for a 6-inch screen held in two hands, then given to PC.

## Targets
| | Low | Middle | High |
|---|---|---|---|
| Example class | 4 GB, Adreno 610 | 6 GB, Adreno 642 | 8 GB, Adreno 730 |
| Frame rate | steady 30 | 45–60 | 60 |
| Render scale | 0.6 | 0.8 | 1.0 |
| Draw calls | 120 | 180 | 250 |
| Triangles in view | 150k | 250k | 400k |
| Shadows | Elias's blob | one light, 1024 | one light, 2048 |
| Gold leaf, paper grain, stars | grain off, stars simple | all | all |
| Echo and gear trails | half | full | full |

Memory under 1.2 GB; package under 500 MB (no photo textures makes this easy). Heat: no more than 5 % slower after twenty minutes.

**Now (1 January 2027, laptop RTX 4050, 1080p, editor build):** 390–480 fps, up to 191 draw calls and 379k triangles. This says nothing about phones.
No Android build has been made. The present square is **over the low budget** and needs the work below.

## How we get there
- Compatibility renderer (OpenGL ES 3). One ink shader with three quality levels chosen by a global uniform; on Low, one noise read instead of three, and ruling in one octave.
- Merge static scenery by era and by 20 m cell; the other era's cells are not drawn except during a shift.
- LOD: Blender exports 100 / 40 / 15 %. Beyond 60 m buildings are single flat cards (they are drawn that way in any case).
- `MultiMesh` for stones, debris, pages, candles. Visibility ranges on all props. Occluders in streets and interiors.
- At most 8 skinned characters in view on Low. Enemies beyond 25 m animate at 15 Hz.
- Textures: only noise, fonts and UI; ETC2/ASTC.
- Places stream by door; nothing loads in a fight.

## Touch
```
┌───────────────────────────────────────────────┐
│ ‖  objective                                  │
│                                     (gadget)  │
│                                 (Core)        │
│   move, left half:              [STRIKE]      │
│   stick appears                (dodge)        │
│   under the thumb        look: drag anywhere  │
└───────────────────────────────────────────────┘
```
- Four buttons at most: **Strike** (hold for heavy), **Dodge**, **Core**, **Gadget**. Strike turns into the action's name near something usable.
- **Core:** tap uses the last ability; hold opens a ring of five, and time slows to 30 % while it is open.
- Buttons at least 9 mm (48 dp), 2 mm apart, inside the safe area, can be moved and scaled, and mirrored for the left hand.
- Running: push the stick to its rim. Lock-on and facing are automatic. Aiming: drag, with friction on targets.
- Everything can be done with two thumbs. No simultaneous three-finger input, no shaking, no tilting (gyro look is an option).
- Haptics: tick on each blade tooth; a long fall when the Hollow Man is near (can be turned off).

## Habits of the platform
Autosave when focus is lost; resume in the same second, paused. Play in five-minute pieces: a clock is never more than five minutes away. Back button = pause. Calls and headphones pulled out pause the game.
Works offline, no permissions, no adverts, no account. Landscape, 16:9 to 21:9, notch-safe.

## Building
Needed on this machine: Godot 4.8 **export templates** (not found in `%APPDATA%/Godot/export_templates`), the Android SDK path in the editor settings (it points to a folder that does not exist; an SDK is present in
`%LOCALAPPDATA%/Android/Sdk`), a JDK (23 and 27 present; 17 is the version Godot asks for, so check), a release keystore (the owner's).
Test on a real phone. Emulators do not show speed or heat.
