"""Builds, rigs and animates the Broken Watchman. He faces -Y; a lantern stands where his head should be."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fight_clips import *

COAT, CAPE, LINING = (.20, .075, .070), (.25, .095, .080), (.10, .045, .05)     # oxblood serge, gone brown
LEATHER, BRASS, IRON = (.14, .09, .06), (.66, .47, .19), (.11, .11, .13)
TROUSER, BOOT = (.12, .12, .15), (.07, .055, .05)

reset()
rig = Rig('Watchman')
p = Part('Body', 0, 5)
# ---- greatcoat
p.weight = w_torso
p.loft([ell(.98, .182, .145), ell(1.08, .166, .132), ell(1.20, .178, .138), ell(1.34, .208, .148), ell(1.44, .215, .135), ell(1.505, .165, .105), ell(1.56, .08, .075)], COAT, mat='Cloth', lines=(0, 9), cap1=True)
p.loft([ell(1.030, .182, .148), ell(1.088, .178, .145)], LEATHER, ring_lines=('start', 'end'))
with p.push(at(0, -.150, 1.06)):
    p.ring(.022, .044, -.014, .004, 4, BRASS)
for i, z in enumerate((1.14, 1.20, 1.26)):
    for x in (-.062, .062):
        with p.push(at(x, -.136 - i * .003, z)):
            p.disc(.013, 0, 7, BRASS, 'Ink')
p.weight = w_skirt
n, g, rings = 26, .16, []
for z, rx, ry, cy in ((.30, .315, .29, .02), (.54, .285, .255, .012), (.74, .252, .218, .01), (.90, .215, .176, .005), (1.02, .182, .146, 0)):
    gg = g * (1 + (1.02 - z) * .8)
    r = ell(z, rx, ry, 0, cy, n, -math.pi / 2 + gg, 1.5 * math.pi - gg)
    k = .06 if z < .5 else .03
    rings.append([(x * (1 + k * math.sin(i * 1.9)), y * (1 + k * math.sin(i * 1.9)), zz + (.05 * max(0, math.sin(i * 2.7)) if z < .4 else 0)) for i, (x, y, zz) in enumerate(r)])
p.loft(rings, COAT, mat='Cloth', closed=False, lines=(6, 13, 20), ring_lines=('start',))
p.loft([[(x * .955, y * .955, z + .004) for x, y, z in r] for r in rings], LINING, mat='Cloth', closed=False, flip=True, ring_lines=('start',))
# ---- three tiers of cape, the top one short: a shape you know at forty paces
p.weight = lambda q: {'chest': 1.0, 'armL': .6 * lerp(.13, .27, q.x), 'armR': .6 * lerp(.13, .27, -q.x)}
for low, wide, tone in ((1.17, .318, COAT), (1.27, .300, CAPE), (1.37, .275, tuple(c * 1.2 for c in CAPE))):
    r0 = ell(low, wide, wide * .66, 0, .012, 26)
    r0 = [(x * (1 + .03 * math.sin(i * 1.7)), y * (1 + .03 * math.sin(i * 1.7)), z + abs(x) * .05) for i, (x, y, z) in enumerate(r0)]
    mid = low + (1.53 - low) * .55
    p.loft([r0, ell(mid, wide * .93, wide * .60, 0, .01, 26), ell(1.50, .185 + (1.37 - low) * .05, .125, 0, .003, 26), ell(1.56, .09, .082, 0, 0, 26)], tone, mat='Cloth', ring_lines=('start',), lines=(0, 13))
p.weight = only('chest')
p.loft([ell(1.545, .098, .092, 0, 0, 14), ell(1.615, .108, .104, 0, 0, 14)], COAT, mat='Cloth', ring_lines=('start', 'end'))
# ---- number plate, whistle on its chain, keys
with p.push(at(.085, -.168, 1.315) @ rot(-12, 'X')):
    p.extrude([(-.040, -.030), (.040, -.030), (.040, .018), (0, .034), (-.040, .018)], -.006, .006, BRASS, mat='Cloth')
    for x in (-.016, .006, .020):
        p.box((x, -.009, -.016), (.006, .005, .026), IRON, mat='Cloth')
pts = [(-.06, -.158, 1.40), (-.075, -.178, 1.33), (-.055, -.182, 1.27), (-.030, -.180, 1.22)]
for a, b in zip(pts, pts[1:]):
    p.beam(a, b, .007, .006, BRASS, mat='Cloth')
with p.push(at(-.028, -.186, 1.17)):
    p.cyl(.013, .015, .055, 8, BRASS, mat='Cloth')
p.weight = lambda q: {'hips': .6, 'sideR': .4}
with p.push(at(-.195, -.06, .93) @ rot(-70)):
    p.ring(.030, .038, -.004, .004, 12, IRON, mat='Cloth')
    for i, a in enumerate((-24, -6, 14, 30)):
        with p.push(rot(a, 'Y')):
            p.box((0, 0, -.13), (.009, .008, .10), (BRASS, IRON)[i % 2], mat='Cloth')
            p.box((.014, 0, -.12), (.022, .007, .020), (BRASS, IRON)[i % 2], mat='Cloth')
legs(p, TROUSER, BOOT, LEATHER)
arms(p, COAT, CAPE, (.10, .085, .08))
# ---- the bad leg: an iron brace with a clockwork knee
for s0, bone in ((1, 'thighR'), (-1, 'shinR')):
    p.weight = only(bone)
    for dx in (-.105, .088):
        a, b = ((-.095 + dx, -.005, .86), (-.098 + dx * .95, -.01, .55)) if s0 > 0 else ((-.098 + dx * .95, -.01, .54), (-.10 + dx * .8, .012, .12))
        p.beam(a, b, .016, .022, IRON, mat='Cloth', up=(0, 1, 0))
p.weight = only('shinR')
with p.push(at(-.208, -.01, .545) @ rot(90)):
    p.gear(.066, 10, .022, BRASS, 3, hub=.3)
with p.push(at(-.098, -.072, .545)):
    p.ring(0, .040, -.012, .012, 10, BRASS, mat='Cloth')
# ---- the lantern
p.weight = only('head')
Z, N = 1.630, 6
hexr = lambda r, z, t=math.pi / 6: [(math.cos(t + math.tau * i / N) * r, math.sin(t + math.tau * i / N) * r - .008, z) for i in range(N)]
p.loft([hexr(.060, Z - .03), hexr(.100, Z), hexr(.108, Z + .024)], BRASS, mat='Cloth', cap0=True, cap1=True, ring_lines=(1, 'end'))
p.loft([hexr(.092, Z + .024), hexr(.118, Z + .150), hexr(.122, Z + .225)], .95, mat='Glow')
for i in range(N):                      # leading, and one cracked pane
    a, b, d = hexr(.096, Z + .02)[i], hexr(.122, Z + .15)[i], hexr(.126, Z + .232)[i]
    p.beam(a, b, .014, .014, IRON, mat='Cloth'); p.beam(b, d, .014, .014, IRON, mat='Cloth')
mid = hexr(.120, Z + .15)
for i in range(N):
    p.beam(mid[i], mid[(i + 1) % N], .007, .008, IRON, mat='Cloth')
f0, f1 = Vector(hexr(.100, Z + .03)[3]), Vector(hexr(.128, Z + .2)[4])
for a, b in (((-.030, -.106, Z + .19), (-.004, -.107, Z + .135)), ((-.004, -.107, Z + .135), (-.026, -.102, Z + .09)), ((-.004, -.107, Z + .135), (.030, -.104, Z + .11))):
    p.beam(a, b, .005, .004, IRON, mat='Cloth', up=(0, 1, 0))
p.loft([hexr(.150, Z + .222), hexr(.154, Z + .238), hexr(.060, Z + .315), hexr(.045, Z + .33)], IRON, mat='Cloth', cap0=True, ring_lines=('start', 1, 2))
p.loft([hexr(.040, Z + .33), hexr(.040, Z + .375)], BRASS, mat='Cloth')
p.loft([hexr(.066, Z + .370), hexr(.050, Z + .395), hexr(.012, Z + .412)], IRON, mat='Cloth', cap0=True, cap1=True, ring_lines=('start',))
with p.push(at(0, -.008, Z + .435) @ rot(25)):
    p.ring(.020, .028, -.005, .005, 12, BRASS, mat='Cloth')
body = p.build(parent=rig.ob)
rig.bind(body)
watchman(rig)
rig.ob.animation_data.action = None
export('enemies/watchman', anim=True)
# ---- his truncheon, along +Z
reset()
p = Part('Truncheon', 0, 6)
with p.push(at(0, 0, -.11)):
    p.cyl(.017, .019, .20, 8, LEATHER, mat='Hull')
with p.push(at(0, 0, .09)):
    p.cyl(.034, .034, .022, 10, BRASS, mat='Hull')
    with p.push(at(0, 0, .022)):
        p.cyl(.022, .034, .50, 10, (.24, .15, .09), mat='Hull')
for z in (.22, .36, .50):
    with p.push(at(0, 0, z)):
        p.cyl(.036, .037, .024, 10, BRASS, mat='Hull')
with p.push(at(0, 0, .612)):
    p.cyl(.037, .026, .05, 10, IRON, mat='Hull')
p.build()
export('weapons/truncheon')
