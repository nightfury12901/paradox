"""The Clockwork Mite: a winding key on six wire legs. Separate parts; scripts/enemies/mite.gd moves them. Faces -Y."""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink_kit import *
BRASS, IRON, ENAMEL, RED = (.66, .47, .19), (.13, .13, .16), (.86, .82, .70), (.42, .12, .09)

reset()                                             # body: origin at its middle
p = Part('Body', 0, 3)
ring = lambda r, y, k=.86: [(math.cos(math.tau * i / 14) * r, y, math.sin(math.tau * i / 14) * r * k) for i in range(14)]
p.loft([ring(.050, .155), ring(.100, .130), ring(.118, .05), ring(.118, -.06), ring(.098, -.115)], BRASS, mat='Cloth', cap0=True, cap1=True, ring_lines=(1, 2, 3, 'end'))
p.loft([ring(.123, .035), ring(.123, .005)], IRON, mat='Cloth', ring_lines=('start', 'end'))
with p.push(at(0, -.118, 0)):                       # one dial, no numbers left on it
    p.disc(.078, 0, 14, ENAMEL, 'Cloth'); p.ring(.074, .094, -.012, .006, 14, IRON, mat='Cloth')
    for a, L in ((35, .060), (-100, .042)):
        with p.push(rot(a, 'Y')):
            p.box((0, -.007, 0), (.010, .005, L), RED, mat='Cloth')
for s in (-1, 1):                                   # pincers, cut like a pair of clock hands
    p.beam((s * .045, -.115, -.070), (s * .075, -.195, -.085), .018, .014, IRON, mat='Cloth')
    p.beam((s * .075, -.195, -.085), (s * .012, -.255, -.080), .016, .012, IRON, mat='Cloth')
with p.push(at(0, .02, .09)):
    p.cyl(.030, .022, .05, 8, IRON, mat='Cloth')
p.build()
export('enemies/mite_body')
reset()                                             # key: turns about its stem
p = Part('Key', 0, 4)
p.cyl(.013, .013, .13, 6, BRASS, mat='Cloth')
for s in (-1, 1):
    with p.push(at(s * .078, 0, .180)):
        p.ring(.040, .078, -.010, .010, 14, BRASS, mat='Cloth')
p.box((0, 0, .115), (.050, .026, .09), BRASS, mat='Cloth')
p.build()
export('enemies/mite_key')
reset()                                             # one leg along +X from the hip
p = Part('Leg', 0, 5)
p.beam((0, 0, 0), (.130, 0, .105), .018, .018, IRON, mat='Cloth')
p.beam((.130, 0, .105), (.265, 0, -.205), .014, .014, IRON, mat='Cloth')
with p.push(at(.130, 0, .105)):
    p.ring(0, .019, -.013, .013, 8, BRASS, mat='Cloth')
p.build()
export('enemies/mite_leg')
