# Art direction

**A page from a clockmaker's star atlas.** Iron-gall ink, watercolour washes, ruled engraving, gold leaf. The world is
drawn on the sheet, and where time broke and was mended, the mend is gold.

Decided 1 January 2027, after the owner asked that we should not copy the reference video and that no face be shown.

## The five marks of the style
1. **The heavens are a chart.** Orbit rings and constellations are ruled in gold across the sky. Whole in the past, broken in the
   present, multiplied in the future, tangled in the Core.
2. **Coloured ink.** Brown by daylight, blue-black at night. Never black.
3. **Ruled shading.** Straight, parallel engraver's cuts that get wider with the dark and cross in the deepest. No scribble.
4. **Watercolour.** Real local colour (sandstone, bronze, blue cloth), drifting warm and cool, pooling at edges.
5. **Gold leaf** beside some lines. It marks what has been mended, what can be used and what is about to strike. If
   something is gold, it means something.

## Not ours
The video the owner supplied shows another studio's game. We learned from it that drawn 3D works. We do not take its things:

| It has | We have |
|---|---|
| black, grey and red with one glowing accent | indigo, ivory, bronze, Prussian blue, gold |
| a flat red night sky | charted skies that change with the era |
| loose diagonal scribble over grey | ruled engraving over coloured wash |
| a hero in black rags and red, glowing red blades | a tailored blue hooded coat, a dial for a face, a clock's hand |
| a tall man in a wide black hat with a lantern | no such figure. The Ferryman's hat is reed and his boat comes first |
| scratched captions on a torn black strip | engraved capitals between two gold rules |
| skeletons, coffins, guillotines | mechanisms, echoes, paper, water |

**Still too near and to be replaced in the Clockwork City pass:** the half-timbered houses around the square. They become narrow stone
houses with brass ribs, external shafts and dial windows. Round yellow clock faces stay (the game is about clocks) but get enamel, blued hands and a moon dial.

## Colour by era and region
| | Sky high | Sky low | Ink | Lamps |
|---|---|---|---|---|
| Past | celadon | ivory gold | brown | pale gold |
| Present | indigo | umber dusk | blue-black | amber |
| Future | violet | pale steel | violet-grey | electric blue |
| Core | black | white | gold on black | crimson |

| Region | Washes | Region's drawing habit |
|---|---|---|
| Clockwork City | umber, bronze, sandstone, amber, muted gold, charcoal | exploded diagrams: parts hang apart, with thin gold leader lines |
| Forgotten City | sandstone, faded crimson, dull green, aged gold | margins: climbing foliage and lettering on the walls |
| Drowned District | deep teal, oxidised copper, muted blue, dark green, pale gold | wet paper: washes run downwards, ink feathers |
| Last Tomorrow | steel, electric blue, violet, pale gold, charcoal | blueprint: white line on blue, unfinished edges |
| Fractured Core | black, violet, gold, crimson, white | every sheet at once, torn and overlapped |

An era is set in `resources/timelines/*.tres`. The alpha of its fog colour says how whole its heavens are (1 unbroken, 0 broken).

## Composition
The owner's two pictures (a painterly clock tower, and the blockout) are named in the brief but are **not in the project yet**; see
`ASSET_MANIFEST.md`. Until they arrive we hold to what the brief says of them: one monumental tower; a circular platform; giant gears;
floating broken architecture; a warm atmospheric sky; dramatic low perspective. From every open place the tower is visible.
Foreground dark, middle lit, distance flat and lighter or darker by one step per row.

## Characters
Read by silhouette at 40 m. One strong shape, one colour, clean hems. Masks are the whitest thing in the frame. The Hollow Man alone has no hatching.

## How models carry the drawing
`tools/blender/ink_kit.py` stores per face: metres across it (UV), distance to the nearest drawn edge (UV2.x), pattern (UV2.y: plain,
masonry, shingles, planks), wash (vertex colour). Shaders draw from that. **A downloaded model has none of this** and must go through the same preparation: reduce, flatten
its textures to face colours, mark its creases, bake the distances. Photographic textures are never used.

## Effects
Shift: a ring of gold on paper. Rewind: a trail of gold lozenges. Echo: gold hatching in the air. Freeze: the wash drains out of the thing and only line is left.
Accelerate: its lines smear along the motion. Blade: a brush stroke of gold that dries on the ground.

## Budget
Phone: 120 draw calls, 200k triangles, one shadowed light, no texture but the noise. Details in `MOBILE_DESIGN.md`.
