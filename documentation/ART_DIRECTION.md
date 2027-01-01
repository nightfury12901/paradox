# Art direction

Decided 1 January 2027: **pen and wash, one colour per era.** This replaces the painterly region
palettes in parts IX and 10-14 of the design document. The reference is the gameplay recording supplied
that day. We take its drawing language (ink edges, hatching, grey wash, flat coloured distance, glowing
windows), not its characters, buildings or setting.

## Rules
1. Surfaces are grey wash. Strong colour belongs to the sky, lit windows, clock faces, the Core and Elias's scarf.
2. Every hard edge carries a pen line that swells and breaks. Small faces get a finer line.
3. Shade is hatching, at a constant density on screen.
4. Distance is flat colour, like cut paper, darker with each row.
5. Broken things float. Only in the present.

| Era | Distance and sky | Glow | File |
|---|---|---|---|
| Past | amber | warm gold | `resources/timelines/past.tres` |
| Present | red | orange | `resources/timelines/present.tres` |
| Future (not built) | violet-blue | pale blue | |

## How models carry the drawing
`tools/blender/ink_kit.py` stores, per face: metres across the face (UV), distance to the nearest drawn edge
(UV2.x), a pattern number (UV2.y: plain, masonry, shingles, planks) and the wash colour (vertex colour).
`shaders/ink.gdshader` draws from that. A downloaded model has none of it and will look wrong until it is
passed through the same preparation.
