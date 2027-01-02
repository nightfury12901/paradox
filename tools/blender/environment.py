"""Builds every model of the Clockwork Square. blender -b -P tools/blender/environment.py [-- name ...]"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink_kit import *

BRONZE, IRON, DARK = (.34, .26, .17), .15, .07
ONLY = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []


def arch(w, spring, rise, n=6, base=0.0):
    """Pointed arch outline in XZ, counter-clockwise from bottom left."""
    h = w / 2
    R = (h * h + rise * rise) / (2 * h)
    right = []
    a1 = math.atan2(rise, R - h)
    for i in range(n + 1):
        a = a1 * i / n
        right.append((h - R + R * math.cos(a), spring + R * math.sin(a)))
    left = [(-x, z) for x, z in reversed(right[:-1])]
    return [(-h, base), (h, base)] + right + left


def arch_frame(p, w, spring, rise, t, y0, y1, tone=.42, n=6, legs=True, base=0.0):
    inner, outer = arch(w, spring, rise, n, base)[1:], arch(w + 2 * t, spring, rise + t * 1.5, n, base)[1:]
    inner, outer = inner + [(-w / 2, base)], outer + [(-w / 2 - t, base)]
    for i in range(len(inner) - 1):
        if not legs and (i == 0 or i == len(inner) - 2):
            continue
        q = [inner[i], outer[i], outer[i + 1], inner[i + 1]]
        if (Vector(q[3]) - Vector(q[0])).length > 1e-5:
            p.extrude(q, y0, y1, tone * p.rng.uniform(.88, 1.1))


def lancet(p, w, spring, rise, y, glow=.8, frame=.18, bars=2, mat='Glow'):
    """Tall pointed window on a wall facing -Y at depth y."""
    with p.push(at(0, y, 0)):
        p.poly([(x, -.03, z) for x, z in arch(w, spring, rise)], glow if mat == 'Glow' else .03, mat=mat)
        arch_frame(p, w, spring, rise, frame, -.22, 0)
        p.box((0, -.12, -.14), (w + frame * 3, .36, .16), .44)
        for i in range(1, bars):
            x = -w / 2 + w * i / bars
            p.box((x, -.06, 0), (.07, .07, spring + rise * .8), DARK)
        for k in range(1, int(spring / .9) + 1):
            p.box((0, -.06, k * .9), (w, .05, .05), DARK)


def paving(p, x0, x1, y0, y1, size=1.0, hole=None, broken=0.0, tone=.25, under=True):
    rng = p.rng
    y = y0
    while y < y1:
        h = size * rng.uniform(.75, 1.2)
        x = x0 - rng.random() * size
        while x < x1:
            w = size * rng.uniform(.8, 1.75)
            cx, cy = x + w / 2, y + h / 2
            if x0 < cx < x1 and not (hole and hole(cx, cy)) and rng.random() >= broken:
                g, j = .010, .065
                q = [(x + g, y + g), (x + w - g, y + g), (x + w - g, y + h - g), (x + g, y + h - g)]
                q = [(a + rng.uniform(-j, j) * .5, b + rng.uniform(-j, j) * .5) for a, b in q]
                if rng.random() < .22:      # knocked corner
                    k = rng.randrange(4)
                    a, b, c = q[k - 1], q[k], q[(k + 1) % 4]
                    f = rng.uniform(.12, .28)
                    m = lambda s, t: (t[0] + (s[0] - t[0]) * f, t[1] + (s[1] - t[1]) * f)
                    q[k:k + 1] = [m(a, b), m(c, b)]
                z = rng.uniform(-.018, .018)
                tx, ty = rng.uniform(-.012, .012), rng.uniform(-.012, .012)
                top = [(a, b, z + (a - cx) * tx + (b - cy) * ty) for a, b in q]
                k = rng.uniform(.78, 1.16)
                v, dark = (tuple(c * k for c in tone), tuple(c * k * .5 for c in tone)) if isinstance(tone, tuple) else (tone * k, tone * k * .5)
                p.poly(top, v)
                n = len(q)
                for i in range(n):
                    a, b = top[i], top[(i + 1) % n]
                    p.poly([(a[0], a[1], -.14), (b[0], b[1], -.14), b, a], dark, sharp=[False, False, True, False])
            x += w
        y += h
    if under:
        p.poly([(x0, y0, -.09), (x1, y0, -.09), (x1, y1, -.09), (x0, y1, -.09)], .07, sharp=[False] * 4)


def cliff(p, pts, depth=24, tone=.3, seed=3):
    """Blocky retaining wall under a ground edge; pts run left to right as seen from outside."""
    rng = random.Random(seed)
    for a, b in zip(pts, pts[1:]):
        A, B = Vector((*a, 0)), Vector((*b, 0))
        L, d = (B - A).length, (B - A).normalized()
        out = Vector((d.y, -d.x, 0))
        z, row = 0, 0
        while z > -depth:
            h = 1.1 + row * .22
            s = -rng.random() * 2
            while s < L:
                w = rng.uniform(1.6, 3.2) + row * .2
                u, v = max(s, 0), min(s + w, L)
                if v - u > .15:
                    o = out * rng.uniform(.02, .35)
                    P = [A + d * u, A + d * v]
                    f = [P[0] + o + Vector((0, 0, z - h + .03)), P[1] + o + Vector((0, 0, z - h + .03)), P[1] + o + Vector((0, 0, z - .03)), P[0] + o + Vector((0, 0, z - .03))]
                    k = [q - o * 1 - out * .3 for q in f]
                    t = tone * rng.uniform(.8, 1.12) * (1 - row * .03)
                    p.poly(f, t, STONE)
                    p.poly([f[3], f[2], k[2], k[3]], t)
                    p.poly([k[0], k[1], f[1], f[0]], t * .5)
                    p.poly([f[1], k[1], k[2], f[2]], t * .7)
                    p.poly([k[0], f[0], f[3], k[3]], t * .7)
                s += w
            z -= h
            row += 1


def rock(p, c, r, tone=.36, flat=1.0):
    """Angular fragment."""
    rng = p.rng
    n = rng.choice([5, 6, 7])
    a = [math.tau * (i + rng.uniform(-.25, .25)) / n for i in range(n)]
    with p.push(at(*c) @ rot(rng.uniform(-25, 25), 'X') @ rot(rng.uniform(-25, 25), 'Y')):
        lv = [(.55, -.75), (1.0, -.1), (.72, .62)]
        R = [[(math.cos(t) * r * k * rng.uniform(.85, 1.15), math.sin(t) * r * k * rng.uniform(.85, 1.15), z * r * flat) for t in a] for k, z in lv]
        for i in range(2):
            p.hexa(R[i], R[i + 1], tone * rng.uniform(.85, 1.1))
        p.poly(R[0][::-1], tone * .6)


def chain(p, a, b, sag=0.0, link=.34, tone=.12):
    a, b = Vector(a), Vector(b)
    n = max(2, int((b - a).length / link))
    pt = lambda t: a.lerp(b, t) - Vector((0, 0, sag * 4 * t * (1 - t)))
    for i in range(n):
        q, r = pt((i - .12) / n), pt((i + 1.12) / n)
        p.beam(q, r, .15 if i % 2 else .05, .05 if i % 2 else .15, tone)


# ------------------------------------------------------------------ ground
def ground():
    for era in ('past', 'present'):
        reset()
        p = Part('Ground', .03, 5)
        rng = random.Random(9)
        lip = [(-26, 0)]
        for i in range(1, 27):
            x = -26 + 2 * i
            lip.append((x, 0 if era == 'past' or abs(x) < 6 else -rng.uniform(0, 1.5)))
        edge = lambda x: lip[max(0, min(26, int((x + 26) / 2)))][1]
        paving(p, -26, 26, -36, 0, hole=lambda x, y: y > edge(x) - .25, broken=0 if era == 'past' else .022)
        cliff(p, lip[::-1])
        p.build()
        q = Part('Island', .03, 6)
        L = [(-15, 14), (-4, 14), (4, 14), (15, 14)] if era == 'past' else [(-15, 15.2), (-9, 14.4), (-4, 14), (4, 14), (8, 14.8), (15, 16)]
        paving(q, -15, 15, 14, 44, hole=(lambda x, y: y < 14.2) if era == 'past' else (lambda x, y: y < 14.2 + max(0, abs(x) - 4) * .2))
        cliff(q, L, seed=8)
        cliff(q, [(-15, 44), (-15, L[0][1])], seed=4)
        cliff(q, [(15, L[-1][1]), (15, 44)], seed=5)
        q.build()
        w = Part('Parapet', .03, 7)
        for side in (-1, 1):
            x = 3.6
            while x < 25:
                n = w.rng.uniform(1.5, 2.3)
                gone = era == 'present' and w.rng.random() < .38 and x > 5
                h = .95 if not gone else w.rng.uniform(.12, .35)
                w.box((side * (x + n / 2), -.55 if not gone else -1.0, 0), (n - .05, .5, h), .36 * w.rng.uniform(.85, 1.1), STONE)
                if not gone:
                    w.box((side * (x + n / 2), -.55, h), (n + .03, .66, .16), .44)
                x += n
            w.box((side * 3.1, -.6, 0), (.95, .95, 1.5), .4, STONE)
            w.box((side * 3.1, -.6, 1.5), (1.15, 1.15, .2), .46)
            w.box((side * 3.1, -.6, 1.7), (.9, .9, .7), .42, taper=.05)
        w.build()
        col_box((0, -18, -2), (52, 36, 2))
        col_box((0, 29, -2), (30, 30, 2))
        for s in (-1, 1):
            col_box((s * 14.6, -.55, 0), (22.8, .5, 1.1))
            col_box((s * 26.2, -18, 0), (.5, 36, 6))
            col_box((s * 15.2, 29, 0), (.5, 30, 6))
            col_box((s * 9.3, 14.3, 0), (11.6, .3, 4))
        col_box((0, -36.2, 0), (52, .5, 6))
        export('environments/ground_' + era)


# ------------------------------------------------------------------- tower
DIAL_Z = 23.0


def tower_shaft(p, era):
    ruin = era == 'present'
    # stepped foot
    for i, (w, h) in enumerate([(15.4, .5), (14.6, .5), (13.8, 1.6)]):
        p.box((0, 0, [0, .5, 1.0][i]), (w, w, h), .38 - i * .02, STONE, taper=.985 if i == 2 else 1)
    p.box((0, 0, 2.6), (12.6, 12.6, 14.4), .33, STONE, taper=.97)
    p.box((0, 0, 17), (12.9, 12.9, .55), .43)
    p.box((0, 0, 17.55), (12.0, 12.0, 11.2), .35, STONE)
    p.box((0, 0, 28.75), (13.2, 13.2, .5), .44)
    p.box((0, 0, 29.25), (14.0, 14.0, .45), .40)
    # corner buttresses with set-offs
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 6.2, sy * 6.2
            z = 0
            for w, h in ((3.0, 7.0), (2.5, 6.5), (2.0, 7.5), (1.6, 7.5)):
                p.box((x, y, z), (w, w, h), .38, STONE, taper=.97)
                p.box((x, y, z + h), (w * 1.06, w * 1.06, .28), .45)
                p.box((x, y, z + h + .28), (w * 1.02, w * 1.02, .5), .36, SHINGLE, taper=.8)
                z += h + .4
    for s in range(4):
        with p.push(rot(90 * s)):
            # string courses and blind arcade
            p.box((0, -6.33, 12.2), (9.6, .3, .35), .45)
            if s:
                for x in (-2.6, 0, 2.6):
                    with p.push(at(x, -6.25, 4)):
                        lancet(p, 1.1, 4.8, 1.5, 0, .55 if not ruin else .28, bars=2, mat='Glow' if (x + s) % 2 and not ruin or x == 0 else 'Ink')
            for x in [-3.9 + .78 * i for i in range(11)]:
                p.box((x, -6.55, 28.1), (.34, .5, .62), .42)
    # ---- front: portal
    with p.push(at(0, -6.35, 1.0)):
        for i, (w, t, y) in enumerate([(5.6, .55, -1.5), (4.9, .4, -1.05), (4.2, .38, -.65)]):
            arch_frame(p, w - .5, 3.3, 2.7 - i * .25, t, y, .2, .45 - i * .05, n=7)
        p.poly([(x, -.1, z) for x, z in arch(3.8, 3.3, 2.3)], .025)
        # gable over the portal
        p.extrude([(-3.9, 6.0), (3.9, 6.0), (0, 10.6)], -1.3, 0, .36, STONE)
        p.beam((-4.1, -1.35, 5.9), (0, -1.35, 10.75), .34, .5, .46, up=(0, 1, 0))
        p.beam((4.1, -1.35, 5.9), (0, -1.35, 10.75), .34, .5, .46, up=(0, 1, 0))
        p.box((0, -1.35, 10.7), (.28, .28, 1.3), .44, taper=.5)
        p.box((0, -1.35, 11.3), (.95, .2, .2), .44)
        p.ring(.72, .98, -1.42, -1.2, 20, .45)
        with p.push(at(0, 0, 7.7)):
            p.ring(.78, 1.05, -1.5, -1.25, 24, .46)
            p.disc(.8, -1.34, 24, .9 if not ruin else .5)
            for i in range(6):
                with p.push(rot(60 * i, 'Y')):
                    p.box((0, -1.4, 0), (.07, .06, .8), DARK)
        for s in (-1, 1):
            p.box((s * 3.7, -1.1, -1), (1.1, 1.3, 7.0), .4, STONE, taper=.96)
            p.box((s * 3.7, -1.1, 6.0), (1.25, 1.45, .3), .46)
            p.box((s * 3.7, -1.1, 6.3), (.9, .9, 2.4), .42, taper=.04)
    for i in range(5):
        p.box((0, -7.9 - .45 * i, 0), (6.4 + i * .5, .46, .95 - i * .19), .42)
    # ---- front: the open gear chamber
    with p.push(at(0, -6.1, 12.7)):
        p.extrude([(-3.0, 0), (3.0, 0), (3.0, 4.1), (-3.0, 4.1)], -.12, 0, .03)
        for s in (-1, 1):
            p.box((s * 3.25, -.3, -.2), (.5, .8, 4.6), .42, STONE)
        for s in (-1, 0, 1):
            p.box((s * 1.5, -.15, .1), (.2, .2, 4.2), IRON)
    # ---- clock stage
    with p.push(at(0, -6.0, DIAL_Z)):
        p.ring(4.15, 4.75, -.75, .1, 48, .44, joints=3)
        p.ring(3.85, 4.15, -.5, .1, 48, BRONZE)
        p.disc(3.9, -.2, 48, .85 if not ruin else .78)
        p.ring(2.55, 2.68, -.27, -.2, 40, DARK, mat='Ink')
        p.ring(3.62, 3.72, -.27, -.2, 48, DARK, mat='Ink')
        for h in range(12):
            with p.push(rot(30 * h, 'Y')):
                bars = [1, 2, 3, 2, 1, 2, 3, 3, 2, 1, 2, 2][h - 1]
                for b in range(bars):
                    p.box(((b - (bars - 1) / 2) * .24, -.25, 2.78), (.13, .07, .78), DARK)
        for m in range(60):
            if m % 5:
                with p.push(rot(6 * m, 'Y')):
                    p.box((0, -.25, 3.5), (.05, .05, .15), DARK)
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.ring(.5, .72, -.3, .1, 14, .42) if False else None
                with p.push(at(sx * 4.5, 0, sz * 4.4)):
                    p.ring(.42, .66, -.35, .1, 14, .43)
                    p.disc(.42, -.1, 14, .05, 'Ink')
        if ruin:
            # a wedge of the dial has been lost to somewhere else
            p.poly([(.9, -.3, .5), (3.95, -.3, .9), (3.6, -.3, 2.0), (1.9, -.3, 1.7)], .02)
            p.poly([(1.9, -.3, 1.7), (3.6, -.3, 2.0), (2.5, -.3, 3.1)], .02)
            for a, b in (((.9, .5), (-1.2, -.9)), ((-1.2, -.9), (-1.6, -3.2)), ((-1.2, -.9), (-3.5, -.6)), ((1.9, 1.7), (.4, 3.7))):
                p.beam((a[0], -.24, a[1]), (b[0], -.24, b[1]), .06, .05, .02)


def belfry(p, broken=False):
    for sx in (-1, 1):
        for sy in (-1, 1):
            if broken and sx == 1 and sy == -1:
                p.box((sx * 5.1, sy * 5.1, 0), (2.5, 2.5, 2.2), .36, STONE)
                rock(p, (sx * 5.1, sy * 5.1, 2.5), 1.1)
                continue
            p.box((sx * 5.1, sy * 5.1, 0), (2.5, 2.5, 8.2), .36, STONE)
            p.box((sx * 5.1, sy * 5.1, 8.2), (2.9, 2.9, .35), .45)
            p.box((sx * 5.1, sy * 5.1, 8.55), (2.0, 2.0, 1.2), .38, STONE)
            p.box((sx * 5.1, sy * 5.1, 9.75), (1.9, 1.9, 5.2), .33, SHINGLE, taper=.03)
            p.box((sx * 5.1, sy * 5.1, 14.5), (.16, .16, 1.3), IRON)
    for s in range(4):
        with p.push(rot(90 * s)):
            p.poly([(-3.9, -4.3, 0), (3.9, -4.3, 0), (3.9, -4.3, 7.9), (-3.9, -4.3, 7.9)], .04)
            p.box((0, -5.1, 0), (.9, 1.2, 7.0), .4, STONE)
            for x in (-2.15, 2.15):
                with p.push(at(x, -5.2, 0)):
                    if broken and s == 0 and x > 0:
                        continue
                    arch_frame(p, 2.5, 4.6, 2.3, .42, -.45, .5, .42)
                    for k in range(7):
                        p.box((0, .1, .35 + k * .78), (2.5, .7, .1), .2, PLANK, r=rot(28, 'X'))
            if not (broken and s in (0, 1)):
                p.box((0, -5.3, 7.7), (8, 1.5, .5), .43)


def spire(p, z0=0, z1=24.0, base=5.3):
    n = 8
    k = lambda z: base * (1 - z / 25.0)
    a = [math.tau * (i + .5) / n for i in range(n)]
    zs = [z0]
    while zs[-1] < z1 - .1:
        zs.append(min(z1, zs[-1] + 4.2))
    for u, v in zip(zs, zs[1:]):
        p.hexa([(math.cos(t) * k(u) * 1.03, math.sin(t) * k(u) * 1.03, u) for t in a], [(math.cos(t) * k(v), math.sin(t) * k(v), v) for t in a], .30, SHINGLE)
    p.poly([(math.cos(t) * k(z0), math.sin(t) * k(z0), z0 + .02) for t in reversed(a)], .08)
    if z0 < 3:
        for s in range(4):
            with p.push(rot(90 * s) @ at(0, -4.35, .3)):
                p.extrude([(-1.1, 0), (1.1, 0), (1.1, 2.4), (0, 4.6), (-1.1, 2.4)], -.55, 1.6, .36)
                lancet(p, .9, 1.6, .9, -.56, .7)
    if z1 > 23:
        p.box((0, 0, 23.6), (.22, .22, 3.4), IRON)
        with p.push(at(0, 0, 25.6)):
            p.ring(.5, .68, -.08, .08, 18, BRONZE)
            p.box((0, 0, -.08), (1.9, .12, .16), IRON)


def tower():
    for era in ('past', 'present'):
        reset()
        p = Part('Shaft', .05, 11)
        tower_shaft(p, era)
        p.build()
        b = Part('Belfry', .05, 12)
        with b.push(at(0, 0, 29.7)):
            belfry(b, era == 'present')
            if era == 'past':
                b.box((0, 0, 8.2), (11.2, 11.2, .6), .42)
                with b.push(at(0, 0, 8.8)):
                    spire(b)
            else:
                b.box((-1.2, 1.2, 8.2), (8.6, 8.6, .6), .42)
        b.build()
        for s in (-1, 1):
            col_box((s * 4.55, 0, 0), (5.4, 13.6, 12))
        col_box((0, 1.5, 0), (14, 10.5, 12))
        ramp = Part('Steps-convcolonly')        # the steps are walked as a slope
        ramp.extrude([(-4.2, 0), (4.2, 0), (4.2, .01), (-4.2, .01)], -10.2, -10.19)
        ramp.extrude([(-3.2, 0), (3.2, 0), (3.2, .97), (-3.2, .97)], -7.75, -4.5)
        ramp.build()
        export('environments/tower_' + era)
    # the parts of the spire that are still falling
    reset()
    for name, z0, z1 in (('SpireLow', 0, 8.4), ('SpireMid', 8.4, 15.2), ('SpireTop', 15.2, 24)):
        q = Part(name, .05, int(z1))
        with q.push(at(0, 0, -(z0 + z1) / 2)):
            spire(q, z0, z1)
        rr = q.rng
        for i in range(5):
            a = rr.random() * math.tau
            r = 5.3 * (1 - z0 / 25) * .8
            rock(q, (math.cos(a) * r, math.sin(a) * r, -(z1 - z0) / 2 - .2), rr.uniform(.5, 1.1))
        q.build()
    q = Part('Corner', .05, 3)
    with q.push(at(0, 0, -5)):
        q.box((0, 0, 0), (2.5, 2.5, 5.4), .36, STONE)
        q.box((0, 0, 5.4), (2.9, 2.9, .35), .45)
        q.box((0, 0, 5.75), (1.9, 1.9, 5.2), .33, SHINGLE, taper=.03)
        rock(q, (0, 0, 0), 1.5)
    q.build()
    export('environments/tower_fragments')
    reset()
    for nm, L, w in (('HourHand', 2.2, .34), ('MinuteHand', 3.3, .24)):
        h = Part(nm, 0, 2)
        h.extrude([(-w * .35, -.7), (w * .35, -.7), (w * .5, L * .62), (-w * .5, L * .62)], -.06, .04, .025)
        h.extrude([(-w * 1.5, L * .62), (w * 1.5, L * .62), (0, L)], -.06, .04, .025)
        with h.push(at(0, 0, 0)):
            h.ring(.0001, .34, -.1, .05, 16, .03)
        with h.push(at(0, 0, L * .48)):
            h.ring(.12, .3, -.07, .05, 14, .03)
        h.build()
    export('props/clock_hands')
    reset()
    d = Part('Door', .01, 4)
    d.extrude(arch(3.7, 3.3, 2.25), -.12, .12, .17, PLANK)
    for z in (.7, 2.0, 3.3):
        d.box((0, -.15, z), (3.5, .08, .2), IRON)
        for x in (-1.5, -.9, -.3, .3, .9, 1.5):
            d.box((x, -.21, z + .05), (.1, .08, .1), .3)
    with d.push(at(0, -.2, 2.1)):
        d.gear(.85, 12, .16, BRONZE, 4)
    d.beam((-1.9, -.28, 1.3), (1.9, -.28, 1.3), .26, .2, .22, PLANK)
    d.build()
    col_box((0, -.15, 0), (3.8, .5, 5))
    export('props/tower_door_past')
    reset()
    d = Part('Door', .03, 4)
    with d.push(at(-1.9, -.3, 0) @ rot(-76)):
        d.extrude([(0, 0), (1.75, 0), (1.75, 2.2), (1.2, 3.1), (.7, 4.6), (0, 3.4)], -.1, .1, .15, PLANK)
        for z in (.7, 2.0):
            d.box((.85, -.13, z), (1.6, .07, .2), IRON)
    with d.push(at(4.95, -2.15, -.98) @ rot(-15, 'X')):        # the other leaf, set aside against the wall
        d.extrude([(0, 0), (1.75, .2), (1.6, 3.6), (.9, 4.3), (0, 3.9)], -.1, .1, .15, PLANK)
    for i in range(6):
        rock(d, (d.rng.uniform(-1.6, 1.8), d.rng.uniform(-1.8, .2), .1), d.rng.uniform(.12, .32))
    d.build()
    export('props/tower_door_present')


def gears():
    for nm, R, T in (('gear_large', 2.0, 20), ('gear_medium', 1.25, 13), ('gear_giant', 7.0, 30)):
        reset()
        p = Part('Gear', .0, T)
        p.gear(R, T, .32 * (R ** .5), BRONZE, 6 if R > 5 else 5)
        if R > 5:
            p.ring(R * .5, R * .56, -.3, .3, 32, tuple(c * .8 for c in BRONZE))
        p.build()
        export('props/' + nm)
    reset()
    p = Part('Gear', .04, 8)
    p.gear(5.2, 24, .9, tuple(c * .8 for c in BRONZE), 5, missing=(3, 4, 11, 17))
    p.build()
    export('props/gear_fallen')


# ------------------------------------------------------------------ bridge
def deck(p, y0, y1, ruin=False, aged=False, tone=.27):
    """Long planks under iron bands, so that a raised leaf reads as a drawbridge."""
    L, m = y1 - y0, (y0 + y1) / 2
    for x in (-1.9, 0, 1.9):
        p.box((x, m, -.62), (.28, L, .46), IRON)
    n = 11
    for i in range(n):
        x = -2.15 + 4.3 * (i + .5) / n
        if (ruin and p.rng.random() < .25) or (aged and i in (3, 8)):
            e = L * p.rng.uniform(.3, .6)
            p.box((x, y0 + e / 2, -.16), (4.3 / n - .02, e, .14), tone * .8, PLANK, r=rot(1.5))
            continue
        cut = p.rng.uniform(0, 1.3) if ruin else 0
        p.box((x, m - cut / 2, -.16), (4.3 / n - .015, L - .04 - cut, .15), tone * p.rng.uniform(.78, 1.14), PLANK, r=rot(p.rng.uniform(-1, 1) * (1.2 if ruin else .2)))
    for k in range(4):
        y = y0 + L * (k + .5) / 4
        p.box((0, y, -.02), (4.36, .2, .035), IRON)
        for i in range(0, n, 2):
            p.box((-2.15 + 4.3 * (i + .5) / n, y, .01), (.09, .09, .05), BRONZE)
    for s in (-1, 1):
        p.box((s * 2.16, m, -.3), (.12, L, .42), IRON)
        for i in range(3):
            y = y0 + .2 + (L - .4) * i / 2
            if not (ruin and p.rng.random() < .5):
                p.box((s * 2.16, y, .1), (.15, .15, .85), IRON)
                p.box((s * 2.16, y, .95), (.24, .24, .2), BRONZE, taper=.5)
        if not ruin:
            for i in range(2):
                ya = y0 + .2 + (L - .4) * i / 2
                chain(p, (s * 2.16, ya, .86), (s * 2.16, ya + (L - .4) / 2, .86), .2, .24)


def bridge():
    # Abutments: fixed piers on both banks, in every era.
    for era in ('past', 'present'):
        reset()
        p = Part('Piers', .03, 21)
        for y, s in ((.9, 1), (13.1, -1)):
            p.box((0, y, -9), (5.6, 1.9, 8.3), .34, STONE, taper=.96)
            p.box((0, y, -.7), (5.9, 2.0, .4), .43)
            p.box((0, y, -.3), (4.6, 1.9, .3), .36)
            for sx in (-1, 1):
                p.box((sx * 2.75, y, -.3), (.75, 1.5, 3.0), .39, STONE)
                p.box((sx * 2.75, y, 2.7), (.95, 1.7, .22), .46)
                with p.push(at(sx * 2.75, y, 3.5) @ rot(90)):
                    p.gear(.62, 12, .2, BRONZE, 4)
                p.box((sx * 2.75, y, 2.9), (.2, .5, .7), IRON)
                col_box((sx * 2.75, y, -.3), (.75, 1.5, 3.4))
        p.build()
        for y in (.9, 13.1):
            col_box((0, y, -3), (4.8, 1.9, 3))
        export('props/bridge_piers_' + era)
    # A leaf is hinged at its origin and reaches 5.15 m towards +Y.
    for nm, aged in (('bridge_leaf', False), ('bridge_leaf_aged', True)):
        reset()
        p = Part('Leaf', .0 if not aged else .05, 22)
        deck(p, 0, 5.12, aged=aged, tone=.27 if not aged else .22)
        p.box((0, 5.02, -.66), (4.1, .2, .62), IRON)
        if aged:
            for i in range(9):        # roots and wire that have grown to hold it
                x = p.rng.uniform(-2, 2)
                chain(p, (x, .3, -.5), (x + p.rng.uniform(-1, 1), 5, -.5), p.rng.uniform(.3, 1.3), .5, .1)
        p.build()
        col_box((0, 2.56, -.5), (4.3, 5.13, .5))
        for s in (-1, 1):
            col_box((s * 2.0, 2.56, 0), (.14, 5.13, 1.2))
        export('props/' + nm)
    reset()
    p = Part('Wreck', .04, 23)
    with p.push(at(0, 1.9, -.25) @ rot(-64, 'X')):
        deck(p, 0, 4.4, True)
    with p.push(at(.7, 12.0, -.3) @ rot(180) @ rot(-78, 'X') @ rot(9, 'Y')):
        deck(p, 0, 2.6, True)
    for s in (-1, 1):
        chain(p, (s * 2.75, 1.5, 3.3), (s * 2.3, 3.4, -4.2), .5)
        chain(p, (s * 2.75, 12.5, 3.3), (s * 2.9, 11.6, -5), .2)
    p.build()
    for i in range(7):
        q = Part('Float%d' % i, .03, 30 + i)
        if i % 2:
            q.box((0, 0, -.06), (2.6, .32, .12), .25, PLANK)
            q.box((.1, .36, -.06), (2.0, .32, .12), .22, PLANK)
        else:
            rock(q, (0, 0, 0), q.rng.uniform(.35, .7))
        o = q.build()
        r = random.Random(i + 50)
        o.location = (r.uniform(-2.2, 2.2), 3.2 + i * 1.15, r.uniform(-2.4, .9))
        o.rotation_euler = [r.uniform(-.6, .6) for _ in range(3)]
    export('props/bridge_wreck')


def winch():
    for era in ('past', 'present'):
        reset()
        ruin = era == 'present'
        p = Part('Winch', .04 if ruin else .01, 31)
        tn = .2 if ruin else .27
        p.box((0, 0, 0), (2.5, 1.7, .28), .38, STONE)
        for s in (-1, 1):
            for q in (-1, 1):
                p.beam((s * .85, q * .65, .28), (s * .85, q * .12, 2.0), .2, .2, tn, PLANK)
            p.box((s * .85, 0, .9), (.16, 1.1, .16), tn, PLANK)
            p.box((s * .85, 0, 1.9), (.3, .5, .3), IRON)
        with p.push(at(-.72, 0, 1.45) @ rot(90, 'Y')):
            p.cyl(.36, .36, 1.44, 12, tn, PLANK)
            for z in (.1, 1.26):
                with p.push(at(0, 0, z)):
                    p.cyl(.52, .52, .09, 14, IRON)
        for i in range(8):
            with p.push(at(-.5 + i * .14, 0, 1.45) @ rot(90)):
                p.ring(.36, .43, -.045, .045, 14, .12)
        chain(p, (0, .4, 1.5), (-3.2, .5, .1), .1)
        # the train of gears on the front face, with one empty axle
        with p.push(at(-.55, -.95, 1.5)):
            p.gear(.5, 12, .12, BRONZE, 4)
        p.box((.35, -.78, .28), (1.3, .1, 1.6), IRON)
        p.beam((.42, -1.15, 1.18), (.42, -.7, 1.18), .12, .12, .4)
        with p.push(at(.86, -.95, .7)):
            p.gear(.3, 8, .12, BRONZE, 3)
        p.build()
        h = Part('Lever', 0, 2)
        h.beam((0, 0, 0), (0, 0, 1.5), .09, .09, .2)
        h.box((0, 0, 1.45), (.15, .15, .34), .42)
        with h.push(at(0, 0, 0)):
            h.ring(.06, .2, -.08, .08, 14, IRON)
        o = h.build()
        o.location = (1.35, -.35, .5)
        o.rotation_euler[1] = math.radians(-32)
        p = Part('LeverBase', .0, 2)
        p.box((1.35, -.35, .0), (.5, .7, .5), IRON)
        p.build()
        col_box((0, 0, 0), (2.5, 1.9, 2.2))
        export('props/winch_' + era)
    reset()
    p = Part('CarriedGear', 0, 3)
    p.gear(.42, 10, .13, (.46, .33, .17), 4)
    p.build()
    export('props/carried_gear')


# ------------------------------------------------------------------ houses
def house(p, w, d, floors, seed, ruin, roof=1.25):
    """A clockmakers' terrace house facing -Y, standing on the origin: dressed stone, tall arched windows under hoods,
    iron bands at each floor, and a barrel roof with a dial in its gable."""
    rng = random.Random(seed)
    z = 0
    wall, trim, iron = .40, .52, .15
    for f in range(floors):
        h = 3.3 if f == 0 else 2.9
        out = .35 * min(f, 1)
        W, D = w + out, d + out
        x0, y0 = W / 2, D / 2
        p.box((0, 0, z), (W, D, h), .34 if f == 0 else wall, STONE)
        p.box((0, 0, z + h - .22), (W + .34, D + .34, .22), trim if f else iron)
        for sx in (-1, 1):
            for sy in (-1, 1):
                with p.push(at(sx * x0, sy * y0, z)):
                    p.cyl(.30 if f else .36, .27 if f else .32, h - .2, 8, trim, smooth=True, caps=False)
        for s in range(4):
            LW, off = (W, y0) if s % 2 == 0 else (D, x0)
            with p.push(rot(90 * s) @ at(0, -off, z)):
                if f:
                    n = max(2, round(LW / 2.5))
                    for i in range(n):
                        cx = -LW / 2 + LW * (i + .5) / n
                        with p.push(at(cx, 0, .55)):
                            if s != 2 and (i + f + s) % 3 != 2:
                                lit = (not ruin and rng.random() < .85) or (ruin and rng.random() < .3)
                                p.poly([(x, -.06, zz) for x, zz in arch(1.0, 1.15, .5, 6)], rng.uniform(.7, 1) if lit else .03, mat='Glow' if lit else 'Ink')
                                arch_frame(p, 1.0, 1.15, .5, .17, -.16, .05, trim, 6)
                                for xx in (-.17, .17):
                                    p.box((xx, -.1, 0), (.06, .08, 1.45), iron)
                                p.box((0, -.1, 1.12), (1.0, .08, .07), iron)
                                p.box((0, -.2, -.16), (1.5, .42, .16), trim)
                                if ruin and not lit:
                                    p.beam((-.5, -.2, .2), (.5, -.2, 1.1), .2, .06, .2)
                            elif rng.random() < .6:
                                with p.push(at(0, 0, .85)):
                                    p.ring(.34, .50, -.14, .05, 16, trim)
                                    p.gear(.33, 10, .10, (.34, .26, .16), 4, missing=(2, 3) if ruin else ())
                            else:
                                arch_frame(p, .9, 1.1, .45, .14, -.10, .05, trim, 5)
                elif s == 0:
                    with p.push(at(-LW * .22, 0, 0)):
                        p.extrude(arch(1.35, 1.8, .7, 6), -.08, .05, .12, PLANK)
                        arch_frame(p, 1.35, 1.8, .7, .28, -.26, .05, trim, 6)
                        p.box((0, -.5, 0), (2.0, .9, .18), .4)
                    with p.push(at(LW * .22, 0, .75)):
                        lit = not ruin
                        p.poly([(x, -.06, zz) for x, zz in arch(1.9, 1.0, .8, 8)], .85 if lit else .03, mat='Glow' if lit else 'Ink')
                        arch_frame(p, 1.9, 1.0, .8, .2, -.2, .05, trim, 8)
                        for xx in (-.5, 0, .5):
                            p.box((xx, -.11, 0), (.07, .09, 1.55), iron)
                        p.box((0, -.11, .95), (1.9, .09, .07), iron)
                        p.box((0, -.3, -.14), (2.3, .5, .14), .2)
        z += h
    W, D = w + .35, d + .35
    rh = W * .40 * roof
    up = lambda t: rh * (1 - min(t, 1.0) ** 2.3) - max(0, t - 1) * rh * .9      # a barrel, a little pointed
    steps = [1.1, .92, .72, .48, .24, 0.0]
    for s in (0, 1):
        with p.push(rot(180 * s) @ at(0, -D / 2, z)):
            half = [(W / 2 * t, up(t)) for t in (1.0, .92, .8, .66, .48, .28, 0.0)]
            p.extrude(half + [(-x, zz) for x, zz in half[-2::-1]], 0, .3, wall)
            for (x1, z1), (x2, z2) in zip(half, half[1:]):
                for q in (-1, 1):
                    p.beam((q * x1, -.06, z1), (q * x2, -.06, z2), .24, .22, trim, up=(0, 1, 0))
            r = min(W * .17, rh * .30)
            with p.push(at(0, -.08, rh * .46)):
                lit = not ruin or seed % 2
                p.disc(r, 0, 20, .9 if lit else .05, 'Glow' if lit else 'Ink')
                p.ring(r * .95, r * 1.25, -.12, .1, 20, trim)
                for a, L in ((20 + seed * 47, .8), (200 + seed * 29, .55)):
                    with p.push(rot(a, 'Y')):
                        p.box((0, -.05, 0), (.10, .04, r * L), .08)
    strips = max(4, int(D / 1.3))
    for side in (-1, 1):
        for i in range(strips):
            ya, yb = -D / 2 - .35 + (D + .7) * i / strips, -D / 2 - .35 + (D + .7) * (i + 1) / strips
            top = 0
            if ruin:
                r = rng.random()
                if r < .28:
                    continue
                if r < .55:
                    top = rng.choice((1, 2))
            tn = .25 * rng.uniform(.9, 1.08)
            for k in range(len(steps) - 1 - top):
                lo, hi = steps[k], steps[k + 1]
                dx, dz = W / 2 * (lo - hi), up(hi) - up(lo)
                L = math.hypot(dx, dz)
                P = lambda t, y, o: (side * (W / 2 * t + o * dz / L), y, up(t) + z + o * dx / L)
                b_ = [P(lo, ya, 0), P(lo, yb, 0), P(hi, yb, 0), P(hi, ya, 0)]
                t_ = [P(lo, ya, .2), P(lo, yb, .2), P(hi, yb, .2), P(hi, ya, .2)]
                if side < 0:
                    b_, t_ = b_[::-1], t_[::-1]
                p.poly(t_, tn, SHINGLE, sharp=None if ruin else [k == 0 and side > 0, (i == strips - 1) == (side > 0) and i in (0, strips - 1), k == 0 and side < 0, (i == 0) == (side > 0) and i in (0, strips - 1)])
                if ruin or k == 0 or i in (0, strips - 1):
                    p.poly(b_[::-1], .1)
                    for e in range(4):
                        m = (e + 1) % 4
                        p.poly([b_[e], b_[m], t_[m], t_[e]], tn * .8)
        if ruin:
            for i in range(int(D / 1.1)):
                y = -D / 2 + .4 + i * 1.1
                for k in range(1, len(steps) - 1):
                    p.beam((side * W / 2 * steps[k], y, z + up(steps[k])), (side * W / 2 * steps[k + 1], y, z + up(steps[k + 1])), .14, .14, .12)
    if not ruin:
        p.box((0, 0, z + rh + .1), (.35, D + .8, .2), iron)
        for i in range(-1, 2):
            with p.push(at(0, i * D * .4, z + rh + .3)):
                p.cyl(.09, .01, .7, 6, iron)
    cx, cy = W * .27, D * .12
    ch = rh * (.75 if not ruin else .5)
    with p.push(at(cx, cy, z)):
        p.cyl(.52, .44, ch + 1.9, 10, .33, STONE)
        with p.push(at(0, 0, ch + 1.9)):
            p.cyl(.58, .58, .25, 10, iron)


HOUSES = {'a': (8.5, 9.0, 2, 3, 1.3), 'b': (7.0, 9.5, 3, 6, 1.45), 'c': (10.5, 8.5, 2, 9, 1.05)}


def houses():
    for k, (w, d, f, seed, roof) in HOUSES.items():
        for era in ('past', 'present'):
            reset()
            p = Part('House', .11 if era == 'past' else .22, seed)
            house(p, w, d, f, seed, era == 'present', roof)
            p.build()
            col_box((0, 0, 0), (w, d, 6))
            export('environments/house_%s_%s' % (k, era))


# ------------------------------------------------------------------- props
def tree(p, leaves):
    rng = p.rng
    tips = []

    def limb(a, d, L, r, lv):
        b = a + d * L
        ax = Vector((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4()
        with p.push(Matrix.Translation(a) @ ax):
            p.cyl(r, r * .66, L * 1.04, 6 if lv < 2 else 4, .13, smooth=False, caps=False)
        if lv == 4:
            tips.append(b)
            return
        for i in range(3 if lv < 3 else 2):
            n = (d + Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-.15, .75))) * .75).normalized()
            limb(b, n, L * rng.uniform(.62, .82), r * .62, lv + 1)
    limb(Vector((0, 0, 0)), Vector((.08, .03, 1)).normalized(), 2.6, .34, 0)
    if leaves:
        for t in tips:
            for _ in range(3):
                c = t + Vector((rng.uniform(-.5, .5), rng.uniform(-.5, .5), rng.uniform(-.3, .5)))
                with p.push(Matrix.Translation(c) @ rot(rng.uniform(0, 360)) @ rot(rng.uniform(-50, 50), 'X')):
                    s = rng.uniform(.3, .62)
                    p.poly([(-s, 0, 0), (-s * .2, -s * .7, .05), (s, -s * .2, 0), (s * .5, s * .7, .08), (-s * .4, s * .6, 0)], (.34, .29, .17), mat='Cloth')


def lamp_post(p, ruin):
    with p.push(rot(7, 'Y') if ruin else Matrix()):
        p.box((0, 0, 0), (.62, .62, .35), .34, taper=.85)
        with p.push(at(0, 0, .35)):
            p.cyl(.15, .08, 3.3, 8, .13, smooth=False)
        pts = [(0, 3.6), (.1, 4.1), (.42, 4.45), (.85, 4.5), (1.15, 4.3)]
        for a, b in zip(pts, pts[1:]):
            p.beam((a[0], 0, a[1]), (b[0], 0, b[1]), .1, .1, .13)


def lamp_head(p):
    p.box((0, 0, .9), (.05, .05, .12), .13)
    p.box((0, 0, .68), (.52, .52, .22), .13, taper=.25)
    p.box((0, 0, .08), (.3, .3, .6), .95, taper=1.3, mat='Glow')
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.beam((sx * .16, sy * .16, .05), (sx * .21, sy * .21, .7), .045, .045, .1)
    p.box((0, 0, 0), (.4, .4, .08), .13)


def props():
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset()
        p = Part('Lamp', .01, 2)
        lamp_post(p, ruin)
        with p.push((rot(7, 'Y') if ruin else Matrix()) @ at(1.15, 0, 3.35)):
            lamp_head(p)
        p.build()
        col_box((0, 0, 0), (.45, .45, 4))
        export('props/lamp_' + era)
        if ruin:                    # the same lamp in two pieces, for the ones that can be let fall
            reset()
            p = Part('Post', .01, 2)
            lamp_post(p, True)
            p.build()
            col_box((0, 0, 0), (.45, .45, 4))
            export('props/lamp_post')
            reset()
            p = Part('Head', 0, 3)
            lamp_head(p)
            p.build()
            export('props/lamp_head')
            reset()
            p = Part('Drain', 0, 4)         # a grate in the paving, for what lives below it
            with p.push(rot(-90, 'X')):
                p.ring(.50, .66, -.045, .05, 24, BRONZE, joints=3)
                p.disc(.50, .02, 24, .03, 'Ink')
            for i in range(5):
                x = -.36 + i * .18
                L = 2 * math.sqrt(.50 ** 2 - x * x)
                p.box((x, 0, -.01), (.055, L, .045), tuple(c * .8 for c in BRONZE))
            p.box((0, 0, -.015), (.98, .05, .045), tuple(c * .8 for c in BRONZE))
            p.build()
            export('props/drain')
        reset()
        p = Part('Tree', .03, 14)
        tree(p, not ruin)
        p.build()
        q = Part('Planter', .03, 3)
        q.box((0, 0, 0), (2.5, 2.5, .6), .38, STONE)
        q.box((0, 0, .6), (2.7, 2.7, .14), .45)
        q.build()
        col_box((0, 0, 0), (2.5, 2.5, 2))
        export('props/tree_' + era)
        reset()
        # the clockmaker's bench
        p = Part('Bench', .02 if not ruin else .06, 5)
        p.box((0, 0, .92), (2.6, 1.0, .12), .26, PLANK)
        for sx in (-1, 1):
            for sy in (-1, 1):
                if not (ruin and sx > 0 and sy < 0):
                    p.box((sx * 1.15, sy * .38, 0), (.14, .14, .92), .2)
        p.box((0, .47, 1.04), (2.6, .07, .9), .22, PLANK)
        p.box((0, 0, .3), (2.3, .8, .07), .2, PLANK)
        for x, z, r in ((-.95, 1.5, .2), (-.45, 1.62, .13), (.9, 1.55, .24)):
            with p.push(at(x, .38, z)):
                p.gear(r, 9, .05, BRONZE, 3)
        p.poly([(-.35, -.38, 1.05), (.45, -.34, 1.05), (.4, .22, 1.05), (-.4, .18, 1.05)], (.62, .56, .44))
        for k in range(4):
            p.box((.0, -.24 + k * .11, 1.052), (.5 - k * .07, .012, .002), .1)
        p.box((.85, -.1, 1.04), (.34, .3, .44), .2)
        with p.push(at(.85, -.27, 1.27)):
            p.disc(.12, 0, 14, .9 if not ruin else .25)
        if not ruin:
            p.box((-1.0, -.1, 1.04), (.12, .12, .2), .6)
            p.box((-1.0, -.1, 1.25), (.05, .05, .1), 1.0, mat='Glow')
        p.build()
        col_box((0, 0, 0), (2.6, 1.0, 1.3))
        export('props/bench_' + era)
    reset()
    p = Part('Crates', .02, 8)
    for c, s, a in (((0, 0, 0), 1.0, 8), ((1.15, .2, 0), .85, -14), ((.35, .1, 1.0), .75, 27)):
        with p.push(at(*c) @ rot(a)):
            p.box((0, 0, .03), (s * .94, s * .94, s * .92), .24, PLANK)
            for q in range(4):
                with p.push(rot(90 * q) @ at(0, -s * .48, 0)):
                    for z in (0, s * .88):
                        p.box((0, 0, z), (s, .06, .11), .17)
                    for x in (-.45, .45):
                        p.box((x * s, 0, 0), (.1, .06, s), .17)
                    p.beam((-.4 * s, 0, .1), (.4 * s, 0, s * .88), .1, .05, .17, up=(0, 1, 0))
    with p.push(at(-1.0, .25, 0)):
        for a, b, z, h in ((.33, .42, 0, .5), (.42, .33, .5, .5)):
            with p.push(at(0, 0, z)):
                p.cyl(a, b, h, 12, .22, PLANK, caps=z > 0)
        for z, r in ((.15, .375), (.82, .375)):
            with p.push(at(0, 0, z)):
                p.cyl(r + .01, r + .01, .07, 12, .1)
    p.build()
    col_box((.3, .1, 0), (2.8, 1.1, 1.2))
    export('props/crates')
    reset()
    p = Part('Rubble', .03, 17)
    for i in range(17):
        a, r = p.rng.random() * math.tau, p.rng.random() ** .6 * 2.1
        s = p.rng.uniform(.16, .62) * (1.15 - r / 3)
        rock(p, (math.cos(a) * r, math.sin(a) * r, s * .35), s)
    p.build()
    col_box((0, 0, 0), (2.4, 2.4, .8))
    export('props/rubble')
    for i in range(3):
        reset()
        p = Part('Chunk', .07, 40 + i)
        if i == 0:          # a piece of tower wall with half a window in it
            p.extrude([(-1.7, -1.3), (-.5, -1.9), (.3, -1.2), (-.62, 1.5), (-1.3, 1.8), (-1.9, .6)], -.5, .5, .36, STONE)
            p.extrude([(-.5, -1.9), (1.2, -1.5), (1.9, -.7), (.3, -.9)], -.5, .5, .34, STONE)
            with p.push(at(.72, 0, -.9)):
                for a0, a1 in ((2.9, 2.35), (2.3, 1.8), (1.75, 1.3)):
                    p.ring(1.35, 1.8, -.62, .62, 2, .44, a1, a0)
            for x, z, r in ((-1.2, -1.6, .55), (1.1, -1.4, .5), (1.9, -1.2, .28)):
                rock(p, (x, 0, z), r)
        elif i == 1:
            rock(p, (0, 0, 0), 1.35)
            for c, r in (((1.3, .4, .5), .5), ((-1.2, -.4, .7), .36), ((.5, -.9, 1.1), .24), ((-.3, .7, -1.3), .42)):
                rock(p, c, r)
        else:               # paving that took its earth with it
            paving(p, -1.7, 1.7, -1.4, 1.4, .8, broken=.12)
            for c, r in (((0, 0, -.75), 1.35), ((.9, .4, -.55), .9), ((-.9, -.5, -.5), .85), ((.1, .1, -1.7), .6)):
                rock(p, c, r, .3, .8)
        p.build()
        export('props/chunk_%d' % i)
    reset()
    p = Part('Wall', .05, 19)            # low boundary wall, 6 m, with hanging lights
    for r in range(4):
        x = -3 - (r % 2) * .5
        while x < 3:
            n = p.rng.uniform(.8, 1.5)
            a, b = max(x, -3), min(x + n, 3)
            if b - a > .1:
                p.box(((a + b) / 2, p.rng.uniform(-.04, .04), r * .62), (b - a - .04, .7, .59), .35 * p.rng.uniform(.8, 1.15), STONE)
            x += n
    p.box((0, 0, 2.48), (6.1, .9, .2), .44)
    for x in (-1.9, 0.1, 2.0):
        chain(p, (x - .95, -.42, 2.35), (x + .95, -.42, 2.35), .35, .22)
        with p.push(at(x, -.45, 1.5)):
            p.box((0, 0, .28), (.08, .08, .2), .1)
            p.box((0, 0, 0), (.24, .24, .16), .9, taper=.2, mat='Glow')
            with p.push(rot(180, 'X')):
                p.box((0, 0, -.28), (.01, .01, .01), .1)
            p.box((0, 0, -.2), (.05, .05, .2), .9, taper=4.8, mat='Glow')
    p.build()
    col_box((0, 0, 0), (6, .8, 4))
    export('props/wall')
    reset()
    p = Part('Smoke', .1, 4)
    for i in range(7):
        with p.push(at(math.sin(i * 1.3) * .5, 0, i * 1.0)):
            rock(p, (0, 0, 0), .35 + i * .13, .3, 1.2)
    p.build()
    export('props/smoke')


def gate():
    reset()
    p = Part('Gate', .01, 61)
    top = lambda x: 3.25 + math.sqrt(max(0, 1 - (abs(x) / 1.95) ** 1.6)) * 2.1
    for i in range(7):
        x = -1.62 + i * .54
        p.box((x, 0, .24), (.15, .15, top(x) - .24), IRON)
        with p.push(at(x, 0, .24) @ rot(180, 'X')):
            p.box((0, 0, 0), (.2, .2, .24), .3, taper=.05)
    for z in (.7, 1.6, 2.5, 3.4, 4.3):
        w = 3.5 if z < 3.3 else (3.3 if z < 4 else 2.3)
        p.box((0, -.03, z), (w, .17, .15), IRON)
        for i in range(7):
            x = -1.62 + i * .54
            if abs(x) < w / 2:
                p.box((x, -.13, z + .02), (.1, .06, .1), BRONZE)
    with p.push(at(0, -.16, 2.5)):
        p.gear(.78, 14, .14, BRONZE, 4)
        for s in (-1, 1):       # two figures, hand to hand across the dial
            with p.push(at(s * .2, -.1, 0)):
                p.box((0, 0, -.28), (.1, .05, .36), (.62, .5, .3), taper=.5)
                p.ring(.0, .065, -.03, .03, 10, (.62, .5, .3)) if False else None
                with p.push(at(0, 0, .17)):
                    p.ring(.01, .07, -.03, .03, 10, (.62, .5, .3))
    p.build()
    col_box((0, 0, 0), (3.8, .26, 5.2))
    export('props/tower_gate')
    reset()
    p = Part('Frame', .0, 62)
    for s in range(4):
        with p.push(rot(90 * s)):
            p.extrude([(-.95, 0), (.95, 0), (.9, .07), (-.9, .07)], -.95, -.74, .42)
    p.build()
    t = Part('Top', .0, 63)
    t.box((0, 0, -.02), (1.44, 1.44, .09), BRONZE)
    with t.push(at(0, 0, .075) @ rot(-90, 'X')):
        t.ring(.5, .58, -.012, .012, 28, tuple(c * 1.5 for c in BRONZE))
        for i in range(12):
            with t.push(rot(30 * i, 'Y')):
                t.box((0, 0, .36), (.035, .02, .1), tuple(c * 1.5 for c in BRONZE))
    for s in (-1, 1):           # where to stand
        t.box((s * .11, -.02, .068), (.1, .27, .012), .07)
    t.build()
    export('props/pressure_plate')
    reset()
    p = Part('Lamp', .0, 64)
    with p.push(at(0, 0, 0)):
        p.disc(.3, -.1, 20, 1.0)
    p.build()
    f = Part('Bezel', .0, 65)
    f.ring(.28, .46, -.18, .05, 20, BRONZE)
    f.build()
    export('props/gate_lamp')
    reset()
    p = Part('Channel', .01, 66)        # bronze strip let into the paving, running to the steps
    for i in range(9):
        p.box((-.27 - i * .5, 0, -.03), (.47, .16, .055), tuple(c * p.rng.uniform(.85, 1.15) for c in BRONZE))
    p.build()
    export('props/floor_channel')


# ---------------------------------------------------------------- far city
def far_tower(p, x, y, w, h, kind, rng, tilt=0):
    with p.push(at(x, y, -16) @ rot(rng.uniform(-20, 20)) @ rot(tilt, 'Y')):
        p.box((0, 0, 0), (w, w, h), .3, STONE, taper=.9)
        p.box((0, 0, h), (w * 1.08, w * 1.08, w * .1), .35)
        z = h + w * .1
        for s in range(4):
            with p.push(rot(90 * s)):
                for q in range(2):
                    if rng.random() < .6:
                        xx = rng.uniform(-.3, .3) * w
                        zz = rng.uniform(.55, .9) * h
                        p.poly([(xx - .5, -w * .5, zz), (xx + .5, -w * .5, zz), (xx + .5, -w * .485, zz + 2), (xx - .5, -w * .485, zz + 2)], .7, mat='Glow')
        if kind == 0:
            p.box((0, 0, z), (w * .95, w * .95, w * 2.2), .28, SHINGLE, taper=.02)
            for sx in (-1, 1):
                for sy in (-1, 1):
                    p.box((sx * w * .45, sy * w * .45, z), (w * .2, w * .2, w * .9), .3, taper=.03)
        elif kind == 1:      # observatory
            with p.push(at(0, 0, z)):
                R, n = w * .55, 12
                for i in range(4):
                    a, b = math.pi / 2 * i / 4, math.pi / 2 * (i + 1) / 4
                    with p.push(at(0, 0, R * math.sin(a))):
                        p.cyl(R * math.cos(a), max(R * math.cos(b), .01), R * (math.sin(b) - math.sin(a)), n, .28, smooth=False, caps=False)
                p.beam((0, 0, R * .5), (R * 1.2, -R * .6, R * 1.5), R * .25, R * .25, .2)
        else:                # dial tower
            with p.push(at(0, -w * .48, h * .84)):
                p.ring(w * .3, w * .37, -.5, .2, 24, .36)
                p.disc(w * .3, -.2, 24, .7)
                p.box((0, -.3, 0), (w * .03, .1, w * .24), .03)
                p.box((w * .07, -.3, 0), (w * .16, .1, w * .03), .03)
            p.box((0, 0, z), (w * .9, w * .9, w * .9), .28, SHINGLE, taper=.3)


def city():
    for era in ('past', 'present'):
        reset()
        ruin = era == 'present'
        p = Part('City', .3, 51)
        rng = random.Random(77)
        for i in range(46):
            a = math.radians(-172 + 344 * i / 45 + rng.uniform(-3, 3))
            R = rng.uniform(62, 125)
            x, y = math.sin(a) * R, math.cos(a) * R
            h, w, k = rng.uniform(22, 50) * (1 + R / 260), rng.uniform(7, 13), rng.randrange(3)
            tilt = rng.uniform(-13, 13) if ruin and rng.random() < .5 else 0
            if abs(math.degrees(a)) < 16:
                h *= .55
            far_tower(p, x, y, w, h, k, rng, tilt)
        for i in range(40):          # roofs between the towers
            a = math.radians(-175 + 350 * i / 39)
            R = rng.uniform(50, 74)
            w, d, h = rng.uniform(8, 15), 10, rng.uniform(14, 25)
            with p.push(at(math.sin(a) * R, math.cos(a) * R, -14) @ rot(-math.degrees(a) + rng.uniform(-25, 25))):
                p.box((0, 0, 0), (w, d, h), .3)
                p.extrude([(-w / 2 - .6, h), (w / 2 + .6, h), (0, h + w * .62)], -d / 2 - .5, d / 2 + .5, .27)
                if rng.random() < (.8 if not ruin else .35):
                    p.poly([(-.7, -d / 2 - .1, h - 3), (.7, -d / 2 - .1, h - 3), (.7, -d / 2 - .1, h - 1.2), (-.7, -d / 2 - .1, h - 1.2)], .8, mat='Glow')
        p.build()
        if ruin:
            for i in range(16):      # whole streets that never landed
                q = Part('Adrift%d' % i, .2, 60 + i)
                r = q.rng
                w = r.uniform(4, 9)
                q.box((0, 0, 0), (w, w * .8, w * .7), .32, STONE)
                q.extrude([(-w / 2 - .4, w * .7), (w / 2 + .4, w * .7), (0, w * 1.35)], -w * .45, w * .45, .27)
                rock(q, (0, 0, -w * .1), w * .55, .3, .9)
                o = q.build()
                a = math.radians(r.uniform(-75, 75)) if i < 11 else math.radians(r.uniform(90, 270))
                R = r.uniform(48, 95)
                o.location = (math.sin(a) * R, math.cos(a) * R + 5, r.uniform(20, 46))
                o.rotation_euler = (r.uniform(-.4, .4), r.uniform(-.4, .4), r.uniform(0, 6))
        export('environments/city_' + era)


for name, fn in dict(ground=ground, tower=tower, gears=gears, bridge=bridge, winch=winch, houses=houses, props=props, city=city, gate=gate).items():
    if not ONLY or name in ONLY:
        fn()
