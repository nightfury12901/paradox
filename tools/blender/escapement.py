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
