"""The Escapement: the tower clock's minute hand, with an escape wheel for a boss. No grip: it is never held. Stands along +Z."""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink_kit import *
STEEL, GOLD, _ = (.46, .58, .80), (.86, .62, .22), 0


def boss(p):
    with p.push(rot(90)):           # the short tail every clock hand has, with a crescent to balance it
        p.extrude([(-.012, -.19), (.012, -.19), (.020, .07), (-.020, .07)], -.007, .007, STEEL, mat='Hull')
    with p.push(at(0, 0, -.235) @ rot(90)):
        for i in range(8):
            a, b = math.radians(160 + 27.5 * i), math.radians(160 + 27.5 * (i + 1))
            k = lambda q: .002 + .026 * math.sin((q - math.radians(160)) / math.radians(220) * math.pi)
            P = lambda q, r: (math.cos(q) * r, math.sin(q) * r)
            p.extrude([P(a, .066 - k(a)), P(a, .066 + k(a) * .35), P(b, .066 + k(b) * .35), P(b, .066 - k(b))], -.009, .009, GOLD, mat='Hull')
    # escape wheel: fifteen hooked teeth, standing across the hand as a guard
    with p.push(at(0, 0, .125) @ rot(90)):
        p.ring(.046, .060, -.011, .011, 20, GOLD, mat='Hull')
        for i in range(15):
            with p.push(rot(24 * i, 'Y')):
                p.extrude([(-.004, .058), (.010, .058), (-.005, .084)], -.008, .008, GOLD, mat='Hull')
        for i in range(4):
            with p.push(rot(45 + 90 * i, 'Y')):
                p.box((0, 0, .012), (.009, .012, .038), GOLD, mat='Hull')
        p.ring(.0, .017, -.019, .019, 10, STEEL, mat='Hull')


def blade(p, z0, z1, hinge=0):
    """A Breguet hand: long tapering bar, a pierced moon, a spear point. Thick spine, gold line along the edge."""
    L = z1 - z0
    with p.push(at(0, 0, z0) @ rot(90)):
        moon = L * .70
        w = lambda z: .030 - .010 * z / moon
        for a, b in ((0, moon * .5), (moon * .5, moon - .052)):
            for y0, y1, tone, x0, x1 in ((-.007, .007, STEEL, -1, .55), (-.0045, .0045, (.95, .90, .74), .55, 1)):
                p.extrude([(w(a) * x0, a), (w(a) * x1, a), (w(b) * x1, b), (w(b) * x0, b)], y0, y1, tone, mat='Hull')
        with p.push(at(0, 0, moon)):
            p.ring(.034, .058, -.008, .008, 20, STEEL, mat='Hull')
            p.ring(.029, .035, -.005, .005, 20, GOLD, mat='Hull')
        t0 = moon + .052
        p.extrude([(-.018, t0), (.010, t0), (.006, L * .93), (0, L), (-.012, L * .90)], -.006, .006, STEEL, mat='Hull')
        p.extrude([(.010, t0), (.020, t0 + .01), (.013, L * .90), (0, L), (.006, L * .93)], -.004, .004, (.95, .90, .74), mat='Hull')


reset()
p = Part('Escapement', 0, 71)
boss(p)
blade(p, .17, 1.20)
p.build()
export('weapons/escapement')

# ------------------------------------------------ the hands he wins: one idea each, all of them clock hands
def hand(name, draw):
    reset()
    q = Part('Hand', 0, 80)
    draw(q)
    q.build()
    export('weapons/hand_' + name)


def wheel(q, col, n=12, r=.060):
    with q.push(at(0, 0, .125) @ rot(90)):
        q.ring(r * .74, r, -.012, .012, 20, col, mat='Hull')
        for i in range(n):
            with q.push(rot(360 / n * i, 'Y')):
                q.extrude([(-.006, r * .96), (.008, r * .96), (0, r * 1.4)], -.008, .008, col, mat='Hull')
        q.ring(0, .018, -.02, .02, 10, STEEL, mat='Hull')


def strip(q, pts, th, col, edge=None):
    """A flat blade through (left, right, z) rungs."""
    with q.push(rot(90)):
        for (a0, b0, z0), (a1, b1, z1) in zip(pts, pts[1:]):
            q.extrude([(a0, z0), (b0, z0), (b1, z1), (a1, z1)], -th, th, col, mat='Hull')
            if edge:
                q.extrude([(b0, z0), (b0 + .012, z0), (b1 + .012, z1), (b1, z1)], -th * .5, th * .5, edge, mat='Hull')


def ember(q):           # a flame that has been filed to an edge
    wheel(q, (.80, .34, .12), 9)
    strip(q, [(-.015, .015, -.24), (-.02, .02, .17), (-.035, .030, .30), (-.012, .050, .45), (-.045, .016, .62), (-.010, .040, .80), (-.028, .010, .98), (-.004, .004, 1.22)], .008, (.34, .10, .07), (1, .62, .2))
    with q.push(rot(90)):
        for z, s in ((.40, 1), (.57, -1), (.76, 1)):
            q.extrude([(s * .02, z), (s * .10, z + .11), (s * .012, z + .06)][::s], -.006, .006, (.95, .50, .16), mat='Hull')


def nib(q):             # a pen
    wheel(q, (.55, .12, .16), 6)
    strip(q, [(-.010, .010, -.34), (-.016, .016, .17), (-.012, .012, .74), (-.050, .050, .80), (-.058, .058, .90), (-.026, .026, 1.08), (-.002, .002, 1.24)], .008, (.10, .09, .13), (.72, .16, .2))
    with q.push(at(0, 0, .90) @ rot(90)):
        q.ring(.008, .018, -.012, .012, 12, GOLD, mat='Hull')
        q.box((0, 0, .02), (.005, .022, .26), (.72, .16, .2), mat='Hull')
    with q.push(rot(90)):
        for i in range(7):       # the feather, going back
            for s in (-1, 1):
                q.extrude([(s * .008, .20 + i * .065), (s * (.085 - i * .006), .12 + i * .065), (s * .008, .245 + i * .065)][::s], -.003, .003, (.86, .82, .76), mat='Hull')


def tide(q):            # a trident, and a crescent under it
    wheel(q, (.30, .62, .66), 8)
    strip(q, [(-.014, .014, -.24), (-.018, .018, .17), (-.012, .012, .80), (-.020, .020, .96), (-.003, .003, 1.26)], .008, (.14, .32, .38), (.72, .95, 1))
    with q.push(rot(90)):
        for s in (-1, 1):
            for p0, p1, w in (((.01, .78), (.09, .84), .016), ((.09, .84), (.105, .96), .015), ((.105, .96), (.085, 1.14), .011)):
                a, b = Vector((s * p0[0], 0, p0[1])), Vector((s * p1[0], 0, p1[1]))
                q.beam(a, b, w * 1.6, .014, (.30, .62, .66), mat='Hull', up=(0, 1, 0))
        q.ring(.10, .118, -.006, .006, 20, (.72, .95, 1), a0=math.pi * 1.1, a1=math.pi * 1.9, mat='Hull')


def storm(q):           # a crooked line
    wheel(q, (.48, .38, .70), 15, .05)
    strip(q, [(-.014, .014, -.22), (-.016, .016, .17), (-.05, -.005, .42), (.005, .06, .46), (-.045, .005, .78), (.010, .055, .82), (-.004, .004, 1.24)], .008, (.24, .18, .40), (.92, .84, 1))


for n_, f_ in (('ember', ember), ('ink', nib), ('tide', tide), ('storm', storm)):
    hand(n_, f_)
