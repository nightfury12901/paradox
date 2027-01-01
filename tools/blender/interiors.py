"""Rooms: the Awakening Chamber, the inside of the clock tower, and what moves in it.
blender -b -P tools/blender/interiors.py [-- chamber tower pendulum things]
Places here are written in Godot's axes (x east, y up, z south) and turned by gb() and g()."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
MINE = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
sys.argv = sys.argv[:sys.argv.index('--') + 1] + ['none'] if '--' in sys.argv else sys.argv + ['--', 'none']     # borrow its helpers, build none of its models
from environment import *
BRASS, WOOD, OAK, PLASTER, STEEL, CHALK = (.62, .44, .18), (.26, .17, .10), (.34, .23, .13), (.50, .47, .42), (.24, .30, .42), (.95, .88, .66)
STONEC = (.36, .34, .36)
g = lambda x, y, z: (x, -z, y)


def gb(p, x0, x1, y0, y1, z0, z1, tone, pat=PLAIN, **kv):
    p.box(((x0 + x1) / 2, -(z0 + z1) / 2, y0), (x1 - x0, z1 - z0, y1 - y0), tone, pat, **kv)


def solid(x0, x1, y0, y1, z0, z1):
    col_box(((x0 + x1) / 2, -(z0 + z1) / 2, y0), (x1 - x0, z1 - z0, y1 - y0))


def ramp(x0, x1, ya, yb, za, zb):
    """Collision for a stair: a wedge from (ya, za) to (yb, zb)."""
    import ink_kit
    ink_kit._cols += 1
    q = Part('Col%d-convcolonly' % ink_kit._cols)
    lo = min(ya, yb) - .3
    q.hexa([g(x0, lo, za), g(x1, lo, za), g(x1, lo, zb), g(x0, lo, zb)], [g(x0, ya, za), g(x1, ya, za), g(x1, yb, zb), g(x0, yb, zb)], bottom=True)
    q.build()


def stair(p, x0, x1, ya, yb, za, zb, tone=STONEC, skip=lambda i, n: False, rail=None):
    n = round(abs(yb - ya) / .19)
    for i in range(n):
        if skip(i, n):
            continue
        a, b = za + (zb - za) * i / n, za + (zb - za) * (i + 1) / n
        top = ya + (yb - ya) * (i + 1) / n
        gb(p, x0, x1, top - .30, top, min(a, b) - .02, max(a, b) + .03, tuple(c * p.rng.uniform(.85, 1.12) for c in tone))
    for x in (x0 + .06, x1 - .06):
        p.beam(g(x, ya - .28, za), g(x, yb - .28, zb), .14, .34, WOOD, PLANK)
    if rail is not None:
        for i in range(0, n + 1, 4):
            if not skip(min(i, n - 1), n):
                z, y = za + (zb - za) * i / n, ya + (yb - ya) * i / n
                p.beam(g(rail, y, z), g(rail, y + 1.0, z), .05, .05, IRON)
        if not skip(0, n):
            p.beam(g(rail, ya + 1.0, za), g(rail, yb + 1.0, zb), .07, .06, BRASS)


def cut(x0, x1, z0, z1, k=15.5):
    """A rectangle (Blender axes, counter-clockwise) trimmed to the tower's eight walls."""
    pts = [(x0, -z1), (x1, -z1), (x1, -z0), (x0, -z0)]
    for a, b in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
        out = []
        for i, p in enumerate(pts):
            q = pts[(i + 1) % len(pts)]
            dp, dq = k - a * p[0] - b * p[1], k - a * q[0] - b * q[1]
            if dp >= 0:
                out.append(p)
            if dp * dq < 0:
                t = dp / (dp - dq)
                out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
        pts = out
    return pts


def floor(p, rects, y, tone, broken=0.0, board=False):
    for x0, x1, z0, z1 in rects:
        o = cut(x0, x1, z0, z1)
        p.hexa([(a, b, y - .42) for a, b in o], [(a, b, y - .10) for a, b in o], WOOD if board else .16, PLANK if board else PLAIN, bottom=True)
        with p.push(at(0, 0, y)):
            paving(p, x0, x1, -z1, -z0, 1.0 if not board else .8, broken=broken, tone=tone, hole=lambda a, b: abs(a) + abs(b) > 15.3, under=False)
        solid(x0, x1, y - .4, y, z0, z1)


# ------------------------------------------------------------- the chamber
def chamber():
    W, D, Ht = 4.5, 3.5, 3.5
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset()
        rng = random.Random(5)
        p = Part('Chamber', .012, 11)
        floor(p, [(-W, W, -D, D)], 0, .30 if not ruin else .24, .0, True)
        wall = PLASTER if not ruin else (.33, .32, .35)
        gb(p, -W - .5, W + .5, 0, Ht, -D - .5, -D, wall, PLAIN)
        gb(p, -W - .5, -W, 0, Ht, -D, D, wall, PLAIN)
        gb(p, W, W + .5, 0, Ht, -D, D, wall, PLAIN)
        for x0, x1, y0, y1 in ((-W - .5, 1.55, 0, Ht), (2.85, W + .5, 0, Ht), (1.55, 2.85, 2.35, Ht)):        # south, with the door
            gb(p, x0, x1, y0, y1, D, D + .5, wall, PLAIN)
        for a in ((-W - .5, W + .5, -D - .5, -D), (-W - .5, -W, -D, D), (W, W + .5, -D, D), (-W - .5, 1.55, D, D + .5), (2.85, W + .5, D, D + .5)):
            solid(a[0], a[1], 0, Ht, a[2], a[3])
        solid(1.55, 2.85, 2.35, Ht, D, D + .5)
        # stone footing, oak rail, posts and roof beams
        for z, x0, x1 in ((-D + .03, -W, W), (D - .03, -W, 1.5), (D - .03, 2.9, W)):
            gb(p, x0, x1, 0, .55, z - .05, z + .05, STONEC, STONE); gb(p, x0, x1, .55, .66, z - .08, z + .08, OAK, PLANK)
        for x in (-W + .03, W - .03):
            gb(p, x - .05, x + .05, 0, .55, -D, D, STONEC, STONE); gb(p, x - .08, x + .08, .55, .66, -D, D, OAK, PLANK)
        for x in (-W + .12, -1.5, 1.35, W - .12):
            for z in (-D + .12, D - .12):
                gb(p, x - .12, x + .12, 0, Ht, z - .12, z + .12, OAK, PLANK)
            gb(p, x - .12, x + .12, Ht - .30, Ht, -D, D, OAK, PLANK)
        gb(p, -W, W, Ht, Ht + .2, -D, D, .13, PLANK)
        # round window in the north wall, the sky's only way in
        with p.push(at(2.9, D - .02, 2.15)):
            p.disc(.52, -.03, 20, .85 if not ruin else .5); p.ring(.52, .68, -.12, .02, 20, STONEC, joints=2)
            for i in range(3):
                with p.push(rot(60 * i, 'Y')):
                    p.box((0, -.06, -.5), (.035, .03, 1.0), IRON)
        # door frame
        for x in (1.47, 2.93):
            gb(p, x - .10, x + .10, 0, 2.5, D - .12, D + .2, OAK, PLANK)
        gb(p, 1.37, 3.03, 2.35, 2.55, D - .14, D + .2, OAK, PLANK)
        # ---- the desk under the clock
        gb(p, -.35, 1.55, .74, .81, -D + .12, -D + .88, OAK, PLANK)
        for x in (-.25, 1.45):
            for z in (-D + .2, -D + .8):
                gb(p, x - .04, x + .04, 0, .74, z - .04, z + .04, WOOD)
        gb(p, .95, 1.50, .32, .74, -D + .18, -D + .82, WOOD, PLANK)
        for y in (.38, .56):
            gb(p, 1.0, 1.45, y, y + .15, -D + .82, -D + .85, OAK); gb(p, 1.2, 1.26, y + .06, y + .09, -D + .85, -D + .88, BRASS)
        solid(-.35, 1.55, 0, .81, -D, -D + .9)
        for i in range(7 if not ruin else 11):     # papers: in order, later not
            a = rng.uniform(-6, 6) if not ruin else rng.uniform(-80, 80)
            x, z, y = (.0 + .22 * (i % 4), -D + .35 + .25 * (i // 4), .815 + i * .002) if not ruin or i < 4 else (rng.uniform(-1.2, 2.2), rng.uniform(-2.2, -.6), .012 + i * .002)
            with p.push(at(*g(x, y, z)) @ rot(a)):
                p.poly([(-.10, -.14, 0), (.10, -.14, 0), (.10, .14, 0), (-.10, .14, 0)], (.80, .74, .60), mat='Cloth')
        with p.push(at(*g(1.25, .81, -D + .4))):
            p.cyl(.05, .035, .10, 8, .1, mat='Cloth'); p.beam((0, 0, .08), (.05, .03, .30), .008, .012, CHALK, mat='Cloth')
        # ---- chair: overturned in the present
        with p.push(at(*g(.5, 0, -1.75)) if not ruin else at(*g(.1, .22, -1.25)) @ rot(40) @ rot(-96, 'X')):
            for x in (-.2, .2):
                for y in (-.2, .2):
                    p.box((x, y, 0), (.045, .045, .45 if y > 0 or True else .45), WOOD)
                p.box((x, -.2, .45), (.045, .045, .55), WOOD)
            p.box((0, 0, .45), (.46, .46, .04), OAK, PLANK)
            for z in (.65, .80, .93):
                p.box((0, -.2, z), (.40, .03, .06), OAK)
        # ---- the clock on the wall, stopped at 11:52 in every year but one
        with p.push(at(*g(.6, 2.15, -D + .02))):
            p.extrude([(-.34, -.62), (.34, -.62), (.34, .36), (0, .62), (-.34, .36)], -.22, 0, OAK, PLANK)
            with p.push(at(0, -.23, .06)):
                p.disc(.25, 0, 20, (.82, .76, .62), 'Cloth'); p.ring(.24, .29, -.03, .01, 20, BRASS, mat='Cloth')
                for i in range(12):
                    with p.push(rot(30 * i, 'Y')):
                        p.box((0, -.006, .19), (.012, .006, .035), IRON, mat='Cloth')
                for a, L, w in ((48 if ruin else -12, .20, .014), (4 if ruin else 80, .13, .020)):
                    with p.push(rot(-a, 'Y')):
                        p.box((0, -.014, -.03), (w, .006, L), IRON, mat='Cloth')
            p.box((0, -.235, -.50), (.30, .01, .22), .05)
            p.beam((.02, -.245, -.32), (.02 if not ruin else .07, -.245, -.50), .014, .01, BRASS)
            with p.push(at(.02 if not ruin else .07, -.25, -.52)):
                p.disc(.045, 0, 10, BRASS, 'Cloth')
        # ---- cradle: two arms shaped to hold something round
        with p.push(at(*g(2.6, 0, -.9))):
            p.cyl(.36, .30, .12, 12, STONEC); p.cyl(.16, .12, .80, 10, STEEL)
            with p.push(at(0, 0, 1.18)):
                p.ring(.25, .31, -.05, .05, 20, BRASS, math.radians(160), math.radians(380), joints=2)
                for s in (-1, 1):
                    p.beam((s * .28, 0, .10), (s * .34, 0, .30), .05, .05, BRASS)
            p.cyl(.05, .05, .01, 6, .1)
            for i in range(4):
                with p.push(rot(45 + 90 * i)):
                    p.beam((.12, 0, .55), (.42, 0, .02), .035, .05, BRASS)
        solid(2.3, 2.9, 0, 1.0, -1.2, -.6)
        # ---- west wall: a cot in the past, its frame in the present
        gb(p, -W + .15, -W + .30, 0, .62, -D + .2, -D + 1.2, OAK, PLANK); gb(p, -W + 2.15, -W + 2.28, 0, .48 if not ruin else .2, -D + .2, -D + 1.2, OAK, PLANK)
        with p.push(rot(0) if not ruin else at(0, 0, -.06) @ rot(1.5, 'Y')):
            gb(p, -W + .25, -W + 2.2, .22, .34, -D + .2, -D + 1.2, WOOD, PLANK)
        if not ruin:
            gb(p, -W + .28, -W + 2.14, .34, .46, -D + .24, -D + 1.16, (.66, .62, .54), mat='Cloth')
            gb(p, -W + .95, -W + 2.18, .44, .50, -D + .20, -D + 1.20, (.20, .30, .42), mat='Cloth')
            gb(p, -W + .36, -W + .78, .46, .56, -D + .36, -D + 1.02, (.82, .78, .68), mat='Cloth')
        solid(-W, -W + 2.3, 0, .45, -D, -D + 1.25)
        # forty marks by the bed, in fives
        if ruin:
            for k in range(8):
                x0, y0 = -W + .30 + (k % 4) * .44, 1.55 - (k // 4) * .36
                for i in range(4):
                    x = x0 + i * .075 + rng.uniform(-.006, .006)
                    p.beam(g(x, y0, -D + .012), g(x + rng.uniform(-.012, .012), y0 + .22, -D + .012), .010, .012, CHALK, mat='Cloth')
                p.beam(g(x0 - .04, y0 + .04, -D + .014), g(x0 + .27, y0 + .19, -D + .014), .010, .012, CHALK, mat='Cloth')
        # a child's chalk sun, low by the door, in both
        with p.push(at(*g(W - .07, .98, 1.6)) @ rot(-90)):
            c = CHALK if not ruin else tuple(v * .8 for v in CHALK)
            p.ring(.085, .100, -.004, .002, 14, c, mat='Cloth')
            for i in range(9):
                with p.push(rot(40 * i + 7, 'Y')):
                    p.box((0, 0, .13), (.013, .006, rng.uniform(.05, .10)), c, mat='Cloth')
        # shelf
        for y in (1.25, 1.75):
            gb(p, W - .34, W - .02, y, y + .05, -2.9, -1.5, OAK, PLANK)
            z = -2.8
            while z < -1.6 and not (ruin and y > 1.5):
                w = rng.uniform(.05, .09)
                gb(p, W - .28, W - .06, y + .05, y + .05 + rng.uniform(.2, .30), z, z + w - .006, rng.choice([(.30, .12, .10), (.14, .22, .32), (.36, .28, .12), (.20, .26, .18)]), mat='Cloth')
                z += w
        if ruin:
            for i in range(12):
                rock(p, g(rng.uniform(-3.8, 3.8), .05, rng.choice([-1, 1]) * rng.uniform(2.3, 3.1)), rng.uniform(.05, .16), .3)
            for i in range(5):
                gb(p, *(lambda x: (x, x + .22))(rng.uniform(-3.6, 3.4)), .0, .05, *(lambda z: (z, z + .16))(rng.uniform(-2, 2.6)), (.3, .12, .1), mat='Cloth')
        p.build()
        export('environments/chamber_' + era)
    reset()
    p = Part('Door', 0, 13)
    for i in range(6):
        gb(p, -.62 + i * .207, -.62 + i * .207 + .2, 0, 2.3, -.05, .05, OAK, PLANK)
    for y in (.35, 1.85):
        gb(p, -.64, .64, y, y + .12, -.08, .08, IRON)
    gb(p, .30, .56, .95, 1.25, -.10, .10, BRASS)
    with p.push(at(*g(.43, 1.10, -.11)) @ rot(180)):
        p.ring(.04, .065, -.03, .0, 12, BRASS)
    with p.push(at(*g(.43, 1.10, .11))):
        pass
    p.build()
    col_box((0, 0, 0), (1.28, .16, 2.3))
    export('props/chamber_door')
    reset()                                   # the Core in its cradle
    p = Part('Core', 0, 14)
    p.ring(.118, .142, -.05, .0, 24, BRASS, joints=2, mat='Cloth'); p.ring(0, .105, -.028, .0, 20, .07, mat='Cloth')
    for i in range(12):
        with p.push(rot(30 * i, 'Y')):
            p.box((0, -.032, .092), (.007 if i % 3 else .012, .006, .018), BRASS, mat='Cloth')
    for z0, r0, z1, r1 in ((-.034, 0, 0, .026), (0, .026, .034, 0)):
        for i in range(6):
            a, b = math.tau * i / 6, math.tau * (i + 1) / 6
            P = lambda r, t, z: (math.cos(t) * r, -.058 + math.sin(t) * r * .7, z)
            f = [P(r0, a, z0), P(r0, b, z0), P(r1, b, z1), P(r1, a, z1)]
            p.poly(f[1:] if r0 == 0 else f[:3], 1.0, sharp=[False] * 3, mat='Core')
    p.build()
    export('props/core')


# ------------------------------------------------------- inside the tower
A, TOP = 11.0, 24.0
F1, F2, F3, F4 = 4.5, 9.0, 13.5, 18.0
SHAFT = (-1.6, 1.6, -9.6, -6.4)


def tower_in():
    side = 2 * A * math.tan(math.pi / 8)
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset()
        rng = random.Random(21)
        w = Part('Walls', .03, 22)
        t = Part('Trim', 0, 23)
        # 0 north, 1 north-west, 2 west ... 4 south, 6 east, 7 north-east
        for i in range(8):
            with w.push(rot(45 * i) @ at(0, A, 0)), t.push(rot(45 * i) @ at(0, A, 0)):
                z = 0.0
                while z < TOP - .01:
                    h = 1.5
                    gone = ruin and ((i == 1 and 9.5 < z < 20) or (i == 7 and 14 < z < 22) or (i == 5 and 6 < z < 10))
                    edge = ruin and ((i == 1 and 8 < z < 21) or (i == 7 and 13 < z < 23) or (i == 5 and 5 < z < 11.5))
                    if gone:
                        for s in (-1, 1):            # teeth of masonry left at both sides
                            L = rng.uniform(.5, 1.9)
                            w.box((s * (side / 2 - L / 2), .45, z), (L, .9, h), .30 * rng.uniform(.85, 1.1), STONE)
                    elif i == 4 and z < 3.5:
                        for s in (-1, 1):
                            w.box((s * (side / 4 + .95), .45, z), (side / 2 - 1.9, .9, h), .30, STONE)
                        if z > 2.9:
                            w.box((0, .45, 3.9), (3.9, .9, z + h - 3.9), .30, STONE)
                    else:
                        k = rng.uniform(.9, 1.08)
                        if edge:
                            n = 3
                            for j in range(n):
                                if rng.random() < .8:
                                    w.box((-side / 2 + side * (j + .5) / n, .45, z), (side / n, .9, h * rng.uniform(.5, 1)), .30 * k, STONE)
                        else:
                            w.box((0, .45, z), (side + .05, .9, h), .30 * k, STONE)
                    z += h
                # corner ribs, string courses at each floor, blind arches
                t.box((-side / 2, -.10, 0), (.62, .62, TOP), .40, STONE)
                t.box((-side / 2, -.10, 0), (.86, .86, .8), .44, taper=.9)
                for y in (F1, F2, F3, F4):
                    if not (ruin and ((i == 1 and 9 < y < 20) or (i == 7 and y > 13.6) or (i == 5 and y == F2))):
                        t.box((0, -.06, y - .55), (side, .34, .22), .44)
                for y in (0, F1, F2, F3):
                    if i == 4 and y == 0:
                        with t.push(at(0, -.02, 0)):
                            arch_frame(t, 3.7, 2.4, 1.6, .42, -.30, .06, .46)
                        continue
                    if ruin and ((i == 1 and y >= F2) or (i == 7 and y >= F3) or (i == 5 and y in (F1, F2))):
                        continue
                    if i % 2 == 0 and i != 4 or y >= F2:
                        with t.push(at(0, 0, y + 1.0)):
                            lancet(t, 1.35, 1.6, .95, -.02, .85 if not ruin else .5, .20)
                    else:
                        with t.push(at(0, 0, y + .0)):
                            arch_frame(t, 2.6, 2.1, 1.3, .22, -.16, .04, .40)
        w.build()
        # ---- the back of the great dial, high in the south wall
        with t.push(at(0, -A + .12, 21.3) @ rot(180)):
            t.disc(2.35, -.03, 40, 1.0 if not ruin else .62)
            t.ring(2.30, 2.70, -.34, .1, 40, BRASS, joints=2); t.ring(1.55, 1.62, -.10, 0, 40, IRON); t.ring(.0, .22, -.5, 0, 14, BRASS)
            for i in range(12):
                with t.push(rot(30 * i, 'Y')):
                    t.box((0, -.07, 1.66), (.10 if i % 3 else .18, .05, .55), IRON)
                    t.box((0, -.05, .2), (.045, .04, 1.4), IRON)
        # ---- floors, in Godot's axes
        deck = .33 if not ruin else .26
        brk = 0.0 if not ruin else .10
        W0 = [(-11, 11, -11, 11)] if not ruin else [(-11, 11, 3, 11), (-11, 11, -11, -4.5), (5, 11, -4.5, 3), (-11, -5, -4.5, 3)]
        floor(t, W0, 0, deck, brk)
        east, west = [(5.2, 8.5, -9.5, 3.6), (8.5, 11, -9.5, -3.9)], [(-11, -5.2, -9.5, 8.0)]
        floor(t, east + west, F1, deck, brk * .5)
        H = [(-11, SHAFT[0], -11, -6.4), (SHAFT[1], 11, -11, -6.4), (SHAFT[0], SHAFT[1], -11, -9.6)]
        f2 = H + [(-11, -3.6, -6.4, -3.9), (-8.4, -3.6, -3.9, 6.5), (-11, -8.4, 3.6, 6.5), (-3.6, 3.6, -6.4, -1.5)]
        f2 += [(3.6, 11, -6.4, 6.5), (-3.6, 3.6, 1.5, 6.5), (-11, 11, 6.5, 11)] if not ruin else [(3.6, 7.2, -6.4, 2.0)]
        floor(t, f2, F2, deck, brk * .5)
        f3 = H + [(-1.9, 1.9, -6.4, -1.2), (1.9, 11, -6.4, 1.2)]
        f3 += [(-11, -1.9, -6.4, 1.2), (-11, 11, 1.2, 11)] if not ruin else [(-5.5, -1.9, -6.4, -2.0), (4.0, 11, 1.2, 5.0)]
        floor(t, f3, F3, deck, brk * .5)
        floor(t, [(-11, 8.4, -11, 11), (8.4, 11, 3.3, 11), (8.4, 11, -11, -4.2)], F4, deck, 0)
        for y, fl in ((F1, east + west), (F2, f2), (F3, f3)):        # beams under each floor; torn ends in the present
            for x0, x1, z0, z1 in fl:
                x = x0 + .5
                while x < x1:
                    lim = 15.3 - abs(x)
                    za, zb = max(z0, -lim), min(z1, lim)
                    if zb > za + .3:
                        gb(t, x - .11, x + .11, y - .74, y - .42, za, zb + (rng.uniform(.1, .7) if ruin else 0), WOOD, PLANK)
                    x += 1.7
        # brass kerbs round the pendulum's way, so the drop can be seen
        for x0, x1, z0, z1, y in ((5.2, 5.3, -9.5, 3.6, F1), (-5.3, -5.2, -9.5, 8.0, F1)):
            gb(t, x0, x1, y - .44, y + .05, z0, z1, BRASS)
        # ---- stairs
        if not ruin:
            stair(t, 8.6, 10.9, 0, F1, 3.6, -3.9); ramp(8.6, 11, 0, F1, 3.6, -3.9)
            stair(t, -10.9, -8.5, F1, F2, 3.6, -3.9, rail=-8.55); ramp(-11, -8.5, F1, F2, 3.6, -3.9)
            for i in range(17):                            # the screen beside the lower stair
                z = 3.55 - i * .46
                t.beam(g(8.45, 0, z), g(8.45, F1, z), .05, .05, IRON)
            for y in (.9, 2.2, 3.5):
                gb(t, 8.40, 8.50, y, y + .07, -3.9, 3.7, BRASS)
            solid(8.38, 8.52, 0, F1, -3.9, 3.9); gb(t, 8.25, 8.6, 0, 4.4, 3.6, 3.95, .42, STONE)
            gb(t, 8.25, 11, 3.55, 4.4, 3.6, 3.95, .42, STONE); solid(8.25, 11, 3.55, 4.5, 3.6, 3.95)
        else:
            stair(t, 8.6, 10.9, 0, F1, 3.6, -3.9, skip=lambda i, n: i < n - 4)
            stair(t, -10.9, -8.5, F1, F2, 3.6, -3.9, skip=lambda i, n: 2 < i < n - 3)
        stair(t, 8.6, 10.9, F3, F4, -4.2, 3.3, rail=8.65); ramp(8.6, 11, F3, F4, -4.2, 3.3)
        # ---- the lift's four rails, and the beam the pendulum hangs from
        for x in (SHAFT[0] + .08, SHAFT[1] - .08):
            for z in (SHAFT[2] + .08, SHAFT[3] - .08):
                gb(t, x - .06, x + .06, F1 if ruin else 0, F4 - .4, z - .06, z + .06, IRON)
        gb(t, -3.2, 3.2, F4 - 1.1, F4 - .45, -.35, .35, WOOD, PLANK)
        for s in (-1, 1):
            gb(t, s * .5 - .1, s * .5 + .1, F4 - 1.35, F4 - .4, -.5, .5, BRASS)
        # ---- roof
        for i in range(4):
            with t.push(rot(45 * i)):
                t.box((0, 0, TOP - .5), (A * 2.1, .45, .5), WOOD, PLANK)
        t.poly([(math.cos(a) * 12.4, math.sin(a) * 12.4, TOP) for a in [-math.tau * (i + .5) / 8 for i in range(8)]], .07)
        if ruin:
            for x, z, r in ((-7, -7.5, .7), (-6.2, 8.6, .8), (7.5, -7, .9), (3.5, 8.9, .5), (-9.4, 1.0, .6), (9.0, 9.2, .7)):
                for k in range(3):
                    rock(t, g(x + rng.uniform(-.7, .7), r * .35, z + rng.uniform(-.7, .7)), r * rng.uniform(.4, 1), .32)
            for k in range(6):
                t.beam(g(rng.uniform(5.4, 8), .2, rng.uniform(-3, 9)), g(rng.uniform(5.4, 8), rng.uniform(.3, 1.2), rng.uniform(-3, 9)), .2, .24, WOOD, PLANK)
        t.build()
        for i in range(8):                                 # walls that stop him
            a = math.radians(45 * i)
            R = rot(45 * i)
            if i == 4:
                for s in (-1, 1):
                    c = R @ Vector((s * (side / 4 + .95), A + .45, 0)); col_box(c, (side / 2 - 1.9, .9, TOP), R)
                c = R @ Vector((0, A + .45, 4.0)); col_box(c, (3.9, .9, TOP - 4.0), R)
            else:
                col_box(R @ Vector((0, A + .45, 0)), (side + .4, .9, TOP), R)
        export('environments/tower_in_' + era)


# ----------------------------------------------------- what moves in there
def pendulum():
    reset()
    p = Part('Rods', 0, 31)                                # hangs from its origin
    L = 12.85
    for y in (-.62, .62):
        p.beam((0, y, 0), (0, y, -L - .15), .11, .09, STEEL)
        for z in (3, 6, 9, 11.4):
            p.box((0, y, -z), (.20, .16, .16), BRASS)
    for z in (.3, 3, 6, 9):
        p.box((0, 0, -z - .05), (.09, 1.24, .12), BRASS)
    with p.push(at(0, 0, -L - 1.35)):                      # the bob, a brass lens under the step
        for s in (-1, 1):
            with p.push(rot(0 if s < 0 else 180)):
                p.loft([[(math.cos(math.tau * i / 28) * r, y, math.sin(math.tau * i / 28) * r) for i in range(28)] for r, y in ((1.15, 0), (1.0, -.17), (.66, -.30), (.22, -.36))], BRASS, mat='Hull', cap1=True, ring_lines=(1, 2))
        p.ring(1.08, 1.20, -.06, .06, 28, IRON)
    p.beam((0, 0, -L - .2), (0, 0, -L - .5), .16, .9, IRON)
    p.build()
    export('props/pendulum_rods')
    reset()
    p = Part('Step', 0, 32)
    for i in range(6):
        p.box((-.85 + i * .34, 0, -.09), (.32, 1.9, .09), OAK, PLANK)
    for y in (-.95, .95):
        p.box((0, y, -.16), (2.1, .08, .2), BRASS)
    p.build()
    col_box((0, 0, -.2), (2.1, 1.9, .2))
    export('props/pendulum_step')


def things():
    reset()                                                # lift cage, whole
    p = Part('Cage', 0, 41)
    w = 1.42
    p.box((0, 0, -.16), (3.0, 3.0, .16), OAK, PLANK)
    for x in (-w, w):
        for y in (-w, w):
            p.box((x, y, 0), (.10, .10, 2.7), BRASS)
    for z in (1.0, 2.6):
        for s in (-1, 1):
            p.box((0, s * w, z), (2.9, .07, .08), BRASS) if not (s < 0 and z < 2) else None
            p.box((s * w, 0, z), (.07, 2.9, .08), BRASS)
    for s in (-1, 1):
        for i in range(7):
            p.beam((s * w, -1.2 + i * .4, 0), (s * w, -1.2 + i * .4, 2.6), .03, .03, IRON)
    p.box((0, 0, 2.7), (3.0, 3.0, .10), WOOD, PLANK)
    p.ring(.10, .20, -.05, .05, 12, IRON) if False else None
    with p.push(at(0, 0, 2.95)):
        p.ring(.12, .22, -.05, .05, 12, IRON)
    p.build()
    col_box((0, 0, -.16), (3.0, 3.0, .16)); col_box((-w, 0, 0), (.1, 3, 2.6)); col_box((w, 0, 0), (.1, 3, 2.6)); col_box((0, w, 0), (3, .1, 2.6))
    export('props/lift')
    reset()                                                # the same cage three hundred years on: a crushed step
    p = Part('Wreck', .01, 42)
    p.box((0, 0, -.16), (3.0, 3.0, .16), (.24, .17, .12), PLANK)
    for x, y, a, h in ((-w, -w, 62, 1.3), (w, -w, -74, 1.0), (-w, w, 30, .7), (w, w, -40, 1.1)):
        with p.push(at(x, y, 0) @ rot(a, 'Y')):
            p.box((0, 0, 0), (.10, .10, h), (.34, .22, .12))
    for i in range(5):
        p.beam((-1.3, -1.2 + i * .5, .03), (.2 + i * .2, -1.0 + i * .45, .10), .03, .03, IRON)
    p.build()
    col_box((0, 0, -.5), (3.0, 3.0, .5))
    export('props/lift_wreck')
    reset()
    p = Part('Cable', 0, 43)
    for i in range(10):
        p.box((0, 0, i), (.07, .07, .98), IRON)
    p.build()
    export('props/cable')
    for era, tone in (('past', BRASS), ('present', (.28, .17, .10))):      # a lever on a toothed quadrant
        reset()
        p = Part('Console', 0, 44)
        p.box((0, 0, 0), (.62, .44, .78), IRON, taper=.86)
        p.box((0, 0, .78), (.66, .48, .07), tone)
        with p.push(at(0, -.02, .84)):
            p.ring(.20, .28, -.05, .05, 16, tone, 0, math.pi, joints=1)
        for s in (-1, 1):
            p.box((s * .28, -.2, .1), (.04, .05, .5), tone)
        p.build()
        col_box((0, 0, 0), (.62, .44, .9))
        export('props/console_' + era)
    reset()
    p = Part('Lever', 0, 45)
    p.beam((0, -.02, 0), (0, -.02, .62), .05, .035, BRASS); p.box((0, -.02, .60), (.10, .09, .16), WOOD)
    p.build()
    export('props/lever')
    reset()                                                # grille that closes the stair
    p = Part('Grille', 0, 46)
    for i in range(9):
        p.box((-1.12 + i * .28, 0, 0), (.06, .06, 3.5), IRON)
        p.box((-1.12 + i * .28, 0, 3.5), (.10, .10, .12), IRON, taper=.1)
    for z in (.25, 1.5, 2.9):
        p.box((0, 0, z), (2.45, .10, .10), BRASS)
    with p.push(at(0, -.07, 1.95)):
        p.ring(.18, .26, -.03, .03, 16, BRASS); p.beam((0, 0, 0), (-.03, 0, .2), .03, .03, BRASS)
    p.build()
    col_box((0, 0, 0), (2.5, .2, 3.6))
    export('props/grille')
    reset()                                                # the drive of the great clock, with its winding wheel
    p = Part('Drive', 0, 47)
    for x in (-1.7, 1.7):
        p.box((x, 0, 0), (.34, 1.5, 2.5), IRON, taper=.8); p.box((x, 0, 0), (.6, 1.8, .22), BRASS)
    p.box((0, 0, 2.4), (3.9, .30, .26), IRON)
    p.cyl(.01, .01, .01, 6, IRON)
    with p.push(at(0, 0, 1.35) @ rot(90)):
        p.cyl(.01, .01, .01, 6, IRON)
    with p.push(at(-1.7, 0, 1.35) @ rot(90, 'Y')):
        p.cyl(.34, .34, 3.4, 16, WOOD, PLANK)
        for i in range(7):
            with p.push(at(0, 0, .5 + i * .38)):
                p.cyl(.37, .37, .10, 16, (.44, .36, .22))
    p.build()
    col_box((0, 0, 0), (4, 1.5, 2.4))
    export('props/drive')
    reset()
    p = Part('Wheel', 0, 48)                               # turned by hand
    p.ring(.50, .60, -.05, .05, 24, BRASS)
    for i in range(6):
        with p.push(rot(60 * i, 'Y')):
            p.box((0, 0, .08), (.05, .05, .44), BRASS); p.box((0, 0, .56), (.06, .07, .22), WOOD)
    p.ring(0, .12, -.10, .10, 12, IRON)
    p.build()
    export('props/winding_wheel')
    reset()                                                # broken stone where the Escapement stands in the floor
    p = Part('Wound', .01, 49)
    for i in range(9):
        a = math.tau * i / 9
        with p.push(rot(math.degrees(a)) @ at(.26 + .08 * (i % 3), 0, -.03) @ rot(-22 - 8 * (i % 2), 'Y')):
            p.box((0, 0, 0), (.34, .22, .10), .30)
    p.build()
    export('props/wound')
    reset()                                                # hanging lamp ring
    p = Part('Corona', 0, 50)
    with p.push(rot(90, 'X')):
        p.ring(1.05, 1.15, -.05, .05, 24, BRASS)
    for i in range(6):
        a = math.tau * i / 6
        x, y = math.cos(a) * 1.1, math.sin(a) * 1.1
        p.cyl(.01, .01, .01, 5, IRON)
        p.beam((x, y, 0), (0, 0, 1.3), .02, .02, IRON)
        with p.push(at(x, y, .05)):
            p.cyl(.06, .08, .05, 8, BRASS, mat='Cloth')
            p.loft([[(math.cos(b) * r, math.sin(b) * r, z) for b in [math.tau * k / 6 for k in range(6)]] for r, z in ((.05, .05), (.07, .14), (.02, .26))], 1.0, mat='Glow')
    p.beam((0, 0, 1.3), (0, 0, 3.0), .03, .03, IRON)
    p.build()
    export('props/corona')


for name, fn in dict(chamber=chamber, tower=tower_in, pendulum=pendulum, things=things).items():
    if not MINE or name in MINE:
        fn()
