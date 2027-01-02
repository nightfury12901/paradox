"""The five places after the workshop, each built twice, and the things only they have.
blender -b -P tools/blender/regions.py -- foundry | forgotten | drowned | morrow | core | props
Places are written in Godot's axes (x east, y up, z south). A building's front looks south; turn 90 looks east."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WANT = sys.argv[sys.argv.index('--') + 1:]
sys.argv = sys.argv[:sys.argv.index('--') + 1] + ['none']
from interiors import *
import ink_kit
mul = lambda c, k: tuple(v * k for v in c)
GOLD = (.86, .62, .22)


def put(x, y, z, turn=0):
    return at(*g(x, y, z)) @ rot(turn)


def colpoly(pts, y0, y1):
    """A convex solid over an outline in (x, z)."""
    o = [(x, -z) for x, z in pts]
    if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(o, o[1:] + o[:1])) < 0:
        o.reverse()
    ink_kit._cols += 1
    q = Part('Col%d-convcolonly' % ink_kit._cols)
    q.hexa([(a, b, y0) for a, b in o], [(a, b, y1) for a, b in o], bottom=True)
    q.build()


def colwall(ax, az, bx, bz, y0, y1, t=.5):
    d = math.hypot(bx - ax, bz - az)
    nx, nz = -(bz - az) / d * t / 2, (bx - ax) / d * t / 2
    colpoly([(ax + nx, az + nz), (bx + nx, bz + nz), (bx - nx, bz - nz), (ax - nx, az - nz)], y0, y1)


def slab(p, x0, x1, z0, z1, y, tone, size=1.1, broken=0.0, deep=1.2, side=None, pat=STONE, board=False):
    gb(p, x0, x1, y - deep, y - .10, z0, z1, side or tone, pat)
    if board:
        gb(p, x0, x1, y - .11, y - .01, z0, z1, tone, PLANK)
    else:
        with p.push(at(0, 0, y)):
            paving(p, x0, x1, -z1, -z0, size, broken=broken, tone=tone, under=False)
    solid(x0, x1, y - deep, y, z0, z1)


def wall(p, x0, x1, y0, y1, z0, z1, tone, pat=STONE, cap=None):
    gb(p, x0, x1, y0, y1, z0, z1, tone, pat)
    if cap:
        gb(p, x0 - .12, x1 + .12, y1, y1 + .22, z0 - .12, z1 + .12, cap)
    solid(x0, x1, y0, y1, z0, z1)


def round_floor(p, cx, cz, r, y, tone, trim, n=24, rings=(.35, .68, 1.0), deep=1.4, glow=None, broken=0.0, side=None):
    """A court like a dial: rings of slabs, a raised rim, hours marked on it."""
    rng = p.rng
    pt = lambda a, k: (cx + math.cos(a) * r * k, -cz + math.sin(a) * r * k)
    p.hexa([(*pt(math.tau * i / n, 1), y - deep) for i in range(n)], [(*pt(math.tau * i / n, 1), y - .08) for i in range(n)], side or mul(tone, .6) if isinstance(tone, tuple) else tone * .6, STONE, bottom=True)
    last = 0.0
    for ri, k in enumerate(rings):
        m = 8 if ri == 0 else 16 * ri
        off = rng.random()
        for i in range(m):
            if rng.random() < broken:
                continue
            a, b = math.tau * (i + off + .012 / (ri + .5)) / m, math.tau * (i + 1 + off - .012 / (ri + .5)) / m
            lo, hi = last + .008, k - .008
            mid = (a + b) / 2
            t = mul(tone, rng.uniform(.84, 1.12)) if isinstance(tone, tuple) else tone * rng.uniform(.84, 1.12)
            q = [pt(a, hi), pt(mid, hi), pt(b, hi)] + ([pt(b, lo), pt(a, lo)] if last else [pt(0, 0)])
            p.hexa([(*v, y - .09) for v in q], [(*v, y + rng.uniform(-.008, .004)) for v in q], t)
        last = k
    with p.push(at(cx, -cz, y) @ rot(-90, 'X')):
        for k in rings[:-1]:
            p.ring(r * k - .09, r * k + .09, -.025, .02, 64, trim)
        if glow:
            p.ring(r * rings[0] * .55, r * rings[0] * .60, -.02, .0, 48, glow, mat='Glow')
    for i in range(12):
        a = math.tau * i / 12
        with p.push(at(*pt(a, .90), y) @ rot(math.degrees(a))):
            p.box((0, 0, 0), (r * .10, .16 if i % 3 else .34, .03), trim)
    colpoly([(cx + math.cos(math.tau * i / n) * r, cz + math.sin(math.tau * i / n) * r) for i in range(n)], y - deep, y)


def ring_wall(cx, cz, r, y0, y1, gaps, n=32):
    """Keeps people in a round court, except at the gaps (degrees, 0 = north, clockwise; half width)."""
    for i in range(n):
        a = 360 * (i + .5) / n
        if any(abs((a - c + 180) % 360 - 180) < w for c, w in gaps):
            continue
        q = [math.radians(360 * k / n - 90) for k in (i, i + 1)]
        colwall(cx + math.cos(q[0]) * r, cz + math.sin(q[0]) * r, cx + math.cos(q[1]) * r, cz + math.sin(q[1]) * r, y0, y1)


def about(cx, cz, r, deg):
    """A point on a circle, degrees clockwise from north, and the turn that makes a front look at its centre."""
    a = math.radians(deg - 90)
    return cx + math.cos(a) * r, cz + math.sin(a) * r, 180 - deg + 180


def portal(p, x, y, z, turn, w, h, thick, tone, over=1.2, side=1.0, rise=None, trim=None, collide=True):
    """A way through a wall: two jambs, a round arch, and something on top."""
    rise = rise or w / 2
    with p.push(put(x, y, z, turn)):
        for s in (-1, 1):
            p.box((s * (w / 2 + side / 2), 0, 0), (side, thick, h), tone, STONE)
            p.box((s * (w / 2 + side / 2), 0, h), (side + .2, thick + .24, .26), trim or tone)
        arch_frame(p, w, h + .2, rise, .55, -thick / 2 - .08, thick / 2 + .08, .5 if trim is None else .6, 8, legs=False)
        o = [(-w / 2 - side, h + .26), (-w / 2, h + .26)] + [(a, b) for a, b in arch(w, h + .2, rise, 8)[:1:-1]] + [(w / 2, h + .26), (w / 2 + side, h + .26), (w / 2 + side, h + rise + over), (-w / 2 - side, h + rise + over)]
        for i in range(8):                               # the wall above, cut round the arch
            a, b = math.pi * i / 8, math.pi * (i + 1) / 8
            q = [(-math.cos(a) * w / 2, h + .2 + math.sin(a) * rise), (-math.cos(b) * w / 2, h + .2 + math.sin(b) * rise), (-math.cos(b) * w / 2, h + rise + over), (-math.cos(a) * w / 2, h + rise + over)]
            p.extrude(q[::-1], -thick / 2, thick / 2, tone)
        for s in (-1, 1):
            p.box((s * (w / 2 + side / 2), 0, h + .26), (side, thick, rise + over - .26), tone, STONE)
        p.box((0, 0, h + rise + over), (w + side * 2 + .4, thick + .4, .3), trim or tone)
    if collide:
        c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
        for k in (-1, 1):
            ax, bx = k * w / 2, k * (w / 2 + side)
            colwall(x + ax * c, z - ax * s, x + bx * c, z - bx * s, y, y + h + rise + over, thick)


def dome(p, r, tone, n=16, rows=5, lines=True, squash=1.0, mat='Ink', holes=()):
    for i in range(rows):
        a, b = math.pi / 2 * i / rows, math.pi / 2 * (i + 1) / rows
        for j in range(n):
            if (i, j) in holes:
                continue
            u, v = math.tau * j / n, math.tau * (j + 1) / n
            q = lambda e, t: (math.cos(t) * r * math.cos(e), math.sin(t) * r * math.cos(e), math.sin(e) * r * squash)
            pts = [q(a, u), q(a, v), q(b, v), q(b, u)] if i < rows - 1 else [q(a, u), q(a, v), q(b, v)]
            p.poly(pts, mul(tone, p.rng.uniform(.9, 1.08)) if isinstance(tone, tuple) else tone * p.rng.uniform(.9, 1.08), mat=mat)


FAR = [False]       # the city round about is drawn with fewer strokes


def window(p, x, y, z, w, h, lit, frame=.5, bars=1):
    """A round-headed window in a wall whose face is at y."""
    if FAR[0]:
        with p.push(at(x, y, z)):
            p.poly([(a, -.03, b) for a, b in arch(w, h, w / 2, 2)], lit if lit else .05, mat='Glow' if lit else 'Ink')
        return
    with p.push(at(x, y, z)):
        o = arch(w, h, w / 2, 5)
        p.poly([(a, -.03, b) for a, b in o], lit if lit else .05, mat='Glow' if lit else 'Ink')
        arch_frame(p, w, h, w / 2, w * .16, -.14, 0, frame, 5)
        p.box((0, -.08, -.1), (w * 1.5, .22, .12), frame)
        for i in range(1, bars + 1):
            p.box((-w / 2 + w * i / (bars + 1), -.05, 0), (.045, .03, h + w * .4), DARK)


def pipe(p, pts, r, tone):
    for a, b in zip(pts, pts[1:]):
        A, B = Vector(g(*a)), Vector(g(*b))
        d = B - A
        with p.push(Matrix.Translation(A) @ Vector((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4()):
            p.cyl(r, r, d.length, 10, tone)
            for k in range(int(d.length / 2.2) + 1):
                with p.push(at(0, 0, k * 2.2)):
                    p.cyl(r * 1.22, r * 1.22, .14, 10, mul(tone, 1.3))


# =================================================================== the foundry
BRICK, SOOT, IRONC, RUST = (.34, .15, .11), (.15, .12, .13), (.20, .19, .22), (.36, .19, .11)


def furnace(p, hot, rng):
    p.box((0, .9, 0), (4.4, 2.6, 5.6), BRICK, STONE, taper=.86)
    with p.push(at(0, -.42, .5)):
        o = arch(1.9, 1.0, .95, 6)
        p.poly([(a, -.02, b) for a, b in o], .95 if hot else .18, mat='Glow')
        arch_frame(p, 1.9, 1.0, .95, .34, -.22, .1, .55, 6)
        for i in range(5):
            p.box((-.76 + .38 * i, -.12, 0), (.08, .08, 1.7), IRONC)
    for z in (2.9, 4.4):
        p.box((0, .9, z), (4.3 - z * .1, 2.7, .18), IRONC)
    with p.push(at(0, 1.0, 5.6)):
        p.cyl(.95, .62, 9.0, 10, mul(BRICK, .8), STONE, smooth=False)


def foundry():
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset()
        rng = random.Random(70)
        p = Part('Foundry', .012, 71)
        b = mul(BRICK, .8 if ruin else 1.0)
        floor_t, iron = ((.20, .17, .18) if ruin else (.34, .27, .22)), RUST if ruin else IRONC
        # ---- the landing, with the stair from the workshop
        slab(p, -8, 8, 8, 28, 0, floor_t, 1.5, .03 if ruin else 0, 5.5, b)
        wall(p, -9, 9, 0, 9, 28, 29, b)
        slab(p, -9, 9, -30, -2, 0, floor_t, 1.5, .03 if ruin else 0, 5.5, b)
        for s in (-1, 1):
            for z0, z1, x in ((8, 28, 8), (-30, -2, 9)):
                solid(*(sorted((s * x, s * (x + 1)))), 0, 9, z0, z1)
                n = round((z1 - z0) / 5)
                for i in range(n + 1):                         # piers and the girders they carry
                    z = z0 + (z1 - z0) * i / n
                    gb(p, *sorted((s * (x - .1), s * (x + 1.3))), 0, 10, z - .7, z + .7, b, STONE)
                    gb(p, *sorted((s * (x - .4), s * (x + 1.4))), 0, .9, z - .9, z + .9, SOOT, STONE)
                    if i < n:
                        zz = z + (z1 - z0) / n / 2
                        gb(p, *sorted((s * (x + .3), s * (x + .8))), 0, 9, z, z + (z1 - z0) / n, mul(b, .72), STONE)
                        if i % 2 == 0:
                            with p.push(put(s * (x - .55 + 1.0), 0, zz, -90 * s)):
                                furnace(p, not ruin or (i == 0 and s > 0), rng)
                            solid(*sorted((s * (x - 1.0), s * x)), 0, 5, zz - 2.2, zz + 2.2)
                        else:
                            pipe(p, [(s * (x - .1), 1 + k * .55, z + 1.0) for k in (0, 12)], .2, iron); pipe(p, [(s * (x - .1), 5.6, z + .7), (s * (x - .1), 5.6, z + 4.3)], .26, mul(iron, 1.2))
        for z in (25.5, 20, 12, -6, -14, -22, -28):             # roof trusses over the way, open to the night
            if ruin and z in (12, -14):
                with p.push(put(1.5, 0, z) @ rot(28, 'Y')):
                    p.beam((-7, 0, 4.0), (4, 0, 4.0), .34, .5, iron)
                continue
            for y in (8.4, 9.7):
                p.beam(g(-9.5, y, z), g(9.5, y, z), .30, .34, iron)
            for i in range(9):
                x = -9 + 2 * i
                p.beam(g(x, 8.4 if i % 2 else 9.7, z), g(x + 2, 9.7 if i % 2 else 8.4, z), .12, .14, iron)
        for i, (x, z, r) in enumerate([(-3.5, 24, 1.3), (4.2, -11, 1.6), (-4.4, -24.5, 1.9)]):     # driving wheels overhead
            with p.push(put(x, 7.2, z, 20 * i)):
                p.gear(r, 14, .35, GOLD if not ruin else RUST, 5)
            p.beam(g(x, 7.2, z - 1.2), g(x, 7.2, z + 1.2), .16, .16, iron)
        # ---- the channel: iron runs here, both then and now
        p.poly([g(-60, -3.4, 8.2), g(60, -3.4, 8.2), g(60, -3.4, -2.2), g(-60, -3.4, -2.2)], .9, mat='Molten')
        for s in (-1, 1):
            for z0 in (8, -2):
                gb(p, *sorted((s * 8, s * 60)), -6, 0, *((z0, z0 + 3) if z0 > 0 else (z0 - 3, z0)), b, STONE)
                for x in range(13, 58, 9):
                    with p.push(put(s * x, 0, 11.5 if z0 > 0 else -5.5)):
                        h = rng.uniform(8, 21)
                        p.cyl(1.7, 1.15, h, 10, mul(b, .8), STONE, smooth=False)
                        with p.push(at(0, 0, h)):
                            p.cyl(1.35, 1.35, .5, 10, SOOT)
        # the mould he could not have cast alone: a trough of sand from bank to bank
        if not ruin:
            for s in (-1, 1):
                p.beam(g(s * 1.55, -.35, 8.1), g(s * 1.55, -.35, -2.1), .35, .7, OAK, PLANK)
            p.beam(g(0, -.62, 8.1), g(0, -.62, -2.1), 2.9, .3, (.42, .34, .24))
            for z in (6, 3, 0):
                p.beam(g(-2.6, -.95, z), g(2.6, -.95, z), .3, .3, WOOD, PLANK)
                for s in (-1, 1):
                    p.beam(g(s * 2.3, -.9, z), g(s * 3.2, -5, z + .4), .22, .22, WOOD, PLANK)
            wall(p, -2.4, 2.4, 0, 4.2, -3.0, -2.5, IRONC, PLAIN)                                      # a fire door, shut
            for x in (-1.6, -.5, .6, 1.7):
                gb(p, x - .08, x + .08, .1, 4.1, -2.5, -2.38, RUST)
            for s in (-1, 1):
                wall(p, *sorted((s * 2.4, s * 9)), 0, 3.2, -3.0, -2.5, b)
        else:
            for x, z, r in ((-5.2, -3.4, 30), (5.8, -4.0, -20), (6.6, 10, 50)):
                for k in range(5):
                    rock(p, g(x + rng.uniform(-1, 1), .25, z + rng.uniform(-.8, .8)), rng.uniform(.25, .6), .3)
        # ---- the way through to the bell court, and the hammer's frame
        for s in (-1, 1):
            wall(p, *sorted((s * 1.7, s * 9.6)), 0, 9, -37, -30, b)
        gb(p, -1.7, 1.7, 6.2, 9, -37, -30, b, STONE)
        slab(p, -1.7, 1.7, -37.5, -30, 0, iron, 1.0, 0, 3)
        portal(p, 0, 0, -29.7, 0, 3.4, 3.6, .5, mul(b, 1.3), .8, .8, 1.3, iron, False)
        gb(p, -1.68, 1.68, .0, .05, -34.5, -32.3, GOLD if not ruin else RUST)
        for s in (-1, 1):
            gb(p, *sorted((s * 1.35, s * 1.7)), 0, 6.2, -34.2, -32.6, iron)
        # ---- the bell court
        cx, cz, r = 0, -53, 16
        round_floor(p, cx, cz, r, 0, floor_t, GOLD if not ruin else RUST, glow=.9, broken=.02 if ruin else 0, deep=6, side=b)
        ring_wall(cx, cz, r - .3, 0, 9, [(0, 9), (180, 9)])
        for i in range(16):
            x, z, t = about(cx, cz, r + .6, 22.5 * i)
            if i in (0, 8):
                continue
            with p.push(put(x, 0, z, t)):
                h = 11 if not ruin or i % 3 else 6.5
                p.box((0, .3, 0), (1.5, 1.5, h), b, STONE)
                p.box((0, .3, 0), (1.9, 1.9, 1.0), SOOT, STONE)
                if h > 7:
                    p.box((0, .3, h), (2.0, 2.0, .4), iron)
                    p.box((0, -.55, 3.4), (.34, .3, .6), .95, mat='Glow')
                    p.box((0, -.55, 4.0), (.5, .46, .12), iron); p.box((0, -.55, 3.3), (.44, .4, .1), iron)
            x2, z2, t2 = about(cx, cz, r + .6, 22.5 * i + 11.25)
            if i not in (7, 15):
                with p.push(put(x2, 0, z2, t2)):
                    p.box((0, .4, 0), (5.0, .5, 3.2 if not ruin else rng.uniform(1.6, 3.2)), mul(b, .8), STONE)
                    p.box((0, .4, 9.6), (5.0, .5, .7), iron) if not ruin or i % 2 else None
        for a, h in ((40, 24), (130, 30), (215, 22), (300, 33)):     # the great chimneys of the works
            x, z, t = about(cx, cz, 30, a)
            with p.push(put(x, -8, z, t)):
                p.cyl(4.6, 2.9, h + 8, 12, mul(b, .9), STONE, smooth=False)
                for k in range(3):
                    with p.push(at(0, 0, 10 + k * 7)):
                        p.cyl(4.3 - k * .5, 4.3 - k * .5, .5, 12, iron)
        with p.push(put(0, 17, -78)):                             # the works clock, for once the right way up
            p.disc(6.4, 0, 48, .9 if not ruin else .55); p.ring(6.2, 7.3, -.6, .6, 48, GOLD if not ruin else RUST, joints=4)
            for i in range(12):
                with p.push(rot(30 * i, 'Y')):
                    p.box((0, -.15, 4.9), (.35, .15, 1.0), IRON)
        portal(p, 0, 0, -69.8, 0, 3.4, 4.2, 1.4, b, 2.0, 2.2, None, iron)
        slab(p, -3, 3, -76, -69, 0, floor_t, 1.2, 0, 4, b)
        wall(p, -4, 4, 0, 8, -77, -76, b); wall(p, -4, -3, 0, 8, -76, -70.5, b); wall(p, 3, 4, 0, 8, -76, -70.5, b)
        p.build()
        export('environments/foundry_' + era)


# =================================================================== the forgotten city
BONE, BONED, CRIM, INKY = (.80, .76, .68), (.58, .53, .48), (.52, .09, .11), (.12, .09, .11)
COVERS = [CRIM, INKY, (.20, .22, .30), (.48, .36, .18), (.30, .10, .14), (.16, .24, .22)]


def book(p, w, d, t, col, rng, title=True):
    """Lying down, spine to the front."""
    p.box((0, 0, 0), (w, d, t * .12), col); p.box((0, 0, t * .88), (w, d, t * .12), col)
    p.box((0, -d * .47, t * .12), (w, d * .06, t * .76), mul(col, .9))
    p.box((0, d * .02, t * .12), (w * .94, d * .90, t * .76), BONE, PLANK)
    for s in (-1, 1):
        p.box((s * w * .36, -d * .505, t * .05), (w * .03, .05, t * .9), GOLD)
    if title:
        p.box((0, -d * .505, t * .35), (w * .34, .05, t * .3), BONE)


def book_tower(p, rng, n, w=4.0, lean=1.0):
    z = 0
    for i in range(n):
        ww, dd, t = w * rng.uniform(.75, 1.05), w * .8 * rng.uniform(.8, 1.05), rng.uniform(.5, 1.1)
        with p.push(at(rng.uniform(-.2, .2) * lean, rng.uniform(-.2, .2) * lean, z) @ rot(rng.uniform(-14, 14) * lean)):
            book(p, ww, dd, t, rng.choice(COVERS), rng)
        z += t
    return z


def pigeonholes(p, w, h, rng, ruin, cell=.8):
    """A wall that is one cabinet: every hole somebody's papers. Front at y 0."""
    nx, nz = max(1, int(w / cell)), max(1, int(h / cell))
    cw, ch = w / nx, h / nz
    p.box((0, .35, 0), (w, .7, h), BONED)
    for i in range(nx + 1):
        p.box((-w / 2 + i * cw, -.05, 0), (.09, .14, h), BONE)
    for k in range(nz + 1):
        p.box((0, -.05, k * ch - .04), (w, .14, .09), BONE)
    for i in range(nx):
        for k in range(nz):
            x, z = -w / 2 + (i + .5) * cw, k * ch
            u = rng.random()
            if u < (.55 if ruin else .12):
                p.box((x, -.005, z + .06), (cw - .14, .02, ch - .16), .06)
            elif u < .85:
                for q in range(3):
                    p.box((x - cw * .22 + q * cw * .2, -.05, z + .06), (cw * .15, .10, ch * rng.uniform(.45, .8)), rng.choice(COVERS + [BONE, BONE]))
            else:
                p.box((x, -.04, z + .06), (cw - .14, .06, ch - .16), (.38, .24, .14)); p.box((x, -.08, z + ch * .4), (.16, .05, .05), GOLD)


def bone_house(p, w, d, h, rng, ruin, top=0):
    lit = lambda: .9 if not ruin and rng.random() < .65 else 0
    p.box((0, d / 2, 0), (w, d, h), BONE if not ruin else mul(BONE, .9), STONE)
    p.box((0, d / 2, 0), (w + .3, d + .3, .8), BONED, STONE)
    floors = max(1, int(h / 3.6))
    for f in range(floors):
        z = f * 3.6 + 1.0
        p.box((0, d / 2, z + 2.55), (w + .36, d + .36, .22), BONED)
        n = max(1, int(w / 2.1))
        for i in range(n):
            if f == 0 and i == n // 2:
                with p.push(at(-w / 2 + w * (i + .5) / n, 0, -.95)):
                    p.poly([(a, -.04, b) for a, b in arch(1.15, 1.9, .57, 5)], CRIM if not ruin else .05, PLANK); arch_frame(p, 1.15, 1.9, .57, .2, -.2, 0, .6, 5)
                continue
            window(p, -w / 2 + w * (i + .5) / n, 0, z + .2, .85, 1.25, lit(), .62)
    with p.push(at(0, d / 2, h)):
        if top == 0:
            p.cyl(w * .44, w * .44, 1.3, 16, BONED)
            with p.push(at(0, 0, 1.3)):
                holes = {(i, j) for i in range(1, 5) for j in range(2, 7)} if ruin and rng.random() < .6 else ()
                dome(p, w * .46, (.62, .20, .18) if not ruin else (.66, .58, .52), holes=holes)
                with p.push(at(0, 0, w * .46)):
                    p.cyl(.10, .02, 1.5, 6, GOLD)
        elif top == 1:
            book_tower(p, rng, 5, w * .8)
        else:
            for x in (-w * .4, 0, w * .4):
                p.box((x, 0, 0), (.3, d * .9, 1.5), BONED)
            p.box((0, 0, 1.5), (w + .4, d + .4, .3), BONE)


def bone_column(p, h, r=.42, broken=False):
    p.cyl(r * 1.5, r * 1.35, .35, 8, BONED, smooth=False)
    with p.push(at(0, 0, .35)):
        p.cyl(r, r * .84, h - .8, 12, BONE, smooth=False, top=broken)
    if not broken:
        p.box((0, 0, h - .45), (r * 2.9, r * 2.9, .45), BONE, taper=1.15)


def forgotten():
    G = 4.6
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset()
        rng = random.Random(80)
        p = Part('Forgotten', .012, 81)
        pave = (.66, .62, .56) if ruin else (.70, .56, .52)
        br = .035 if ruin else 0
        # ---- the terrace he comes in on, and the street of shelves
        slab(p, -9, 9, 26, 46, 0, pave, 1.4, br, 9, BONED)
        slab(p, -6.5, 6.5, 4, 26, 0, pave, 1.2, br, 9, BONED)
        for s in (-1, 1):
            for z in range(28, 46, 3):
                p.box(g(s * 8.6, 0, z), (.34, .34, 1.0), BONE, taper=.8)
            if True:
                gb(p, *sorted((s * 8.35, s * 8.85)), 1.0, 1.2, 26, 46, BONE); solid(*sorted((s * 8.3, s * 9)), 0, 2.4, 26, 46)
            solid(*sorted((s * 6.4, s * 9)), 0, 7, 25.4, 26.2)
        wall(p, -9, 9, 0, 1.0, 45.4, 46, BONED); solid(-9, 9, 0, 4, 45.5, 46)
        for s in (-1, 1):
            solid(*sorted((s * 6.5, s * 8)), 0, 8, 4, 26)
            for i, z in enumerate((23.2, 17.6, 12.0, 6.6)):
                with p.push(put(s * 6.5, 0, z, -90 * s)):
                    if (i + (s > 0)) % 2 == 0:
                        pigeonholes(p, 5.2, 6.4, rng, ruin)
                        p.box((0, .35, 6.4), (5.6, 1.1, .4), BONE)
                        with p.push(at(0, 1.6, 6.8 if not ruin else 6.5)):
                            book_tower(p, rng, 4 if ruin else 3, 3.0, 1.6 if ruin else .5)
                    else:
                        bone_house(p, 5.2, 5, 7.4 + rng.uniform(0, 3.6), rng, ruin, (i + (s > 0)) % 3)
        for i, (x, z, n) in enumerate([(-4.9, 20.4, 3), (4.7, 14.6, 2), (-4.6, 8.6, 4)]):
            with p.push(put(x, 0, z, 30 * i)):
                book_tower(p, rng, n if ruin else 1, 1.5)
            colpoly([(x - .7, z - .6), (x + .7, z - .6), (x + .7, z + .6), (x - .7, z + .6)], 0, .8 * n if ruin else .9)
        # ---- the court
        slab(p, -14, 14, -24, 4, 0, pave, 1.5, br, 9, BONED)
        for s in (-1, 1):
            wall(p, *sorted((s * 6.5, s * 14)), 0, 6.4, 4, 4.8, BONE, STONE, BONED)
            wall(p, *sorted((s * 14, s * 14.8)), 0, 6.4, -24, 4.8, BONE, STONE, BONED)
            for z in (1, -5.5, -12, -18.5):
                with p.push(put(s * 13.1, 0, z)):
                    bone_column(p, 5.6 if not ruin or (z != -5.5 and s * z != 12) else 2.4, .42, ruin and (z == -5.5 or s * z == 12))
                solid(*sorted((s * 12.6, s * 13.6)), 0, 5.6, z - .5, z + .5)
                if z > -18 and not ruin:
                    gb(p, *sorted((s * 12.7, s * 13.9)), 5.6, 6.1, z - 6.5, z, BONE)
                window_z = z - 3.2
                with p.push(put(s * 14, 0, window_z, -90 * s)):
                    window(p, 0, 0, 1.4, 1.6, 2.4, .8 if not ruin else 0, .6, 2)
        portal(p, 0, 0, 4.4, 0, 4.4, 4.2, 1.0, BONE, 1.4, 1.4, None, BONED)
        # the planter in the middle
        with p.push(put(0, 0, -17.6)):
            p.cyl(2.1, 2.0, .55, 8, BONED, STONE, smooth=False)
            p.cyl(1.7, 1.7, .60, 8, (.20, .14, .11), smooth=False)
        colpoly([(math.cos(math.tau * i / 8) * 2.1, -17.6 + math.sin(math.tau * i / 8) * 2.1) for i in range(8)], 0, .55)
        # the wall of the gallery: doors shut then, buried now
        wall(p, -14.8, 14.8, 0, G - .05, -26, -24, BONE, STONE)
        gb(p, -14.8, 14.8, G - .5, G - .05, -24.3, -24, BONED)
        for x in (-10, -5.4, 5.4, 10):
            with p.push(put(x, 0, -23.98)):
                pigeonholes(p, 3.2, 3.6, rng, ruin, .72)
        with p.push(put(0, 0, -23.95)):
            p.poly([(a, -.05, b) for a, b in arch(3.2, 2.4, 1.3, 7)], CRIM if not ruin else .05, PLANK); arch_frame(p, 3.2, 2.4, 1.3, .4, -.4, .05, .62, 7)
            if not ruin:
                p.box((0, -.12, 0), (.08, .1, 3.5), GOLD); p.box((0, -.2, 1.5), (1.5, .12, .5), BONE)
            else:
                for k in range(9):
                    with p.push(at(rng.uniform(-1.3, 1.3), rng.uniform(-.9, 0), .3 * (k // 3)) @ rot(rng.uniform(0, 360)) @ rot(rng.uniform(-24, 24), 'X')):
                        book(p, 1.5, 1.1, .34, rng.choice(COVERS), rng)
        # ---- the gallery
        slab(p, -9, 9, -44, -26, G, pave, 1.3, br * .6, 6, BONED); slab(p, -9, 9, -26.1, -24, G, pave, 1.2, 0, .4, BONED)
        for s in (-1, 1):
            wall(p, *sorted((s * 9, s * 9.8)), G, G + 6.6, -44, -24, BONE, STONE, BONED)
            for i, z in enumerate((-28, -35.2, -41.5)):
                with p.push(put(s * 9, G, z, -90 * s)):
                    pigeonholes(p, 4.4, 5.4, rng, ruin)
            gb(p, *sorted((s * 2.1, s * 14.6)), G, G + 1.0, -24.5, -24.1, BONE) if not ruin else None
            solid(*sorted((s * 2.1, s * 9)), G, G + 1.9, -24.5, -24.1)
            if ruin:
                for x in (2.4, 3.6, 5.0, 7.4):
                    p.box(g(s * x, G, -24.3), (.3, .3, .9), BONE, taper=.8)
                gb(p, *sorted((s * 4.8, s * 9)), G + .9, G + 1.05, -24.5, -24.1, BONE)
        if not ruin:
            wall(p, -2.1, 2.1, G, G + 1.0, -24.5, -24.1, BONE); solid(-2.1, 2.1, G, G + 3.4, -24.5, -24.1)
        # ---- the reading room, whose roof has gone
        cx, cz, r = 0, -60.5, 16
        round_floor(p, cx, cz, r, G, pave, CRIM, broken=br * .7, deep=10, side=BONED)
        ring_wall(cx, cz, r - .4, G, G + 9, [(0, 9), (180, 9)])
        for i in range(16):
            x, z, t = about(cx, cz, r + .4, 22.5 * i)
            if i in (0, 8):
                continue
            with p.push(put(x, G, z, t)):
                tall = not ruin or i % 4 != 1
                bone_column(p, 9 if tall else 4, .62, not tall)
            if i in (7, 15):
                continue
            x, z, t = about(cx, cz, r + 1.0, 22.5 * i + 11.25)
            with p.push(put(x, G, z, t)):
                h = 7.6 if not ruin or i % 5 else 3.4
                pigeonholes(p, 5.2, h, rng, ruin, 1.0)
                if not ruin or i % 3 == 0:
                    p.box((0, .3, 9.0), (6.0, 1.2, .7), BONE)
        with p.push(put(cx, G + 9.7, cz)):                       # ribs of the dome
            for i in range(12):
                a = math.tau * (i + .5) / 12
                for k in range(6):
                    if ruin and (k > 2 or (i * 7 + k) % 4 == 0) and k > 0:
                        continue
                    e, f = math.pi / 2 * k / 6.6, math.pi / 2 * (k + 1) / 6.6
                    q = lambda t: (math.cos(a) * 16.4 * math.cos(t), math.sin(a) * 16.4 * math.cos(t), math.sin(t) * 13)
                    p.beam(q(e), q(f), .5, .6, BONE)
            if not ruin:
                with p.push(at(0, 0, 12.9) @ rot(90, 'X')):
                    p.ring(2.0, 2.7, -.3, .3, 24, GOLD)
        portal(p, 0, G, -44.4, 0, 3.8, 3.8, .9, BONE, 1.6, 2.4, None, BONED)
        for s in (-1, 1):
            wall(p, *sorted((s * 4.2, s * 9.8)), G, G + 6.6, -45, -44, BONE, STONE, BONED)
        portal(p, 0, G, -77.0, 0, 3.4, 4.2, 1.2, BONE, 1.6, 2.2, None, CRIM)
        slab(p, -3, 3, -84, -76, G, pave, 1.2, 0, 6, BONED); wall(p, -4, 4, G, G + 7, -85, -84, BONE); wall(p, -4, -3, G, G + 7, -84, -77.6, BONE); wall(p, 3, 4, G, G + 7, -84, -77.6, BONE)
        # ---- the city round about: domes, and books the size of houses
        FAR[0] = True
        for i in range(34):
            a = 360 * i / 34 + rng.uniform(-3, 3)
            rr = rng.uniform(38, 92)
            x, z = math.sin(math.radians(a)) * rr, -18 - math.cos(math.radians(a)) * rr * 1.25
            if abs(x) < 24:
                x += 26 if x >= 0 else -26
            with p.push(put(x, -14, z, rng.choice((-90 if x > 0 else 90, 0, 180)))):
                if i % 3 == 0:
                    with p.push(at(0, 0, 0)):
                        p.box((0, 0, 0), (9, 9, 12), BONED, STONE)
                    with p.push(at(0, 0, 12)):
                        book_tower(p, rng, rng.randint(6, 13), 8.0, 1.2)
                else:
                    bone_house(p, rng.uniform(8, 13), 9, rng.uniform(18, 34), rng, ruin, 0 if i % 3 == 1 else 2)
        FAR[0] = False
        p.build()
        export('environments/forgotten_' + era)
    # ---- what grows from one seed in three hundred years
    reset()
    rng = random.Random(7)
    p = Part('Tree', .02, 82)
    bark = (.72, .68, .62)
    def limb(a, b, r0, r1, n=8):
        A, B = Vector(a), Vector(b)
        with p.push(Matrix.Translation(A) @ Vector((0, 0, 1)).rotation_difference(B - A).to_matrix().to_4x4()):
            p.cyl(r0, r1, (B - A).length * 1.03, n, bark, PLANK, smooth=False, caps=False)
    P0, P1, P2, P3 = (0, 0, 0), (-.3, .1, 2.6), (.1, .8, 5.6), (-.5, 1.6, 9.5)
    limb(P0, P1, 1.35, 1.0, 10); limb(P1, P2, 1.0, .85, 10); limb(P2, P3, .85, .5, 10)
    step = lambda x, y, z, w, d: (p.hexa([(x - w / 2, -z - d / 2, y - .5), (x + w / 2, -z - d / 2, y - .4), (x + w / 2, -z + d / 2, y - .45), (x - w / 2, -z + d / 2, y - .5)], [(x - w / 2, -z - d / 2, y - .06), (x + w / 2, -z - d / 2, y), (x + w / 2, -z + d / 2, y - .02), (x - w / 2, -z + d / 2, y - .04)], mul(bark, .9), PLANK, bottom=True), solid(x - w / 2, x + w / 2, y - .5, y, z - d / 2, z + d / 2))
    limb((0, 0, .3), (2.9, -.5, -.3), .62, .35); limb((0, 0, .5), (-2.8, -1.4, -.3), .6, .3); limb((0, 0, .3), (-1.6, 2.4, -.3), .6, .3)
    step(2.1, 1.35, .9, 1.9, 1.5); limb((.5, 0, .4), (2.2, -.9, 1.0), .55, .4)        # roots and burrs to climb by
    step(1.5, 2.75, -1.3, 1.9, 1.7); limb((0, .2, 1.8), (1.7, 1.3, 2.4), .5, .4)
    step(-.2, 4.15, -3.0, 2.2, 1.8); limb((0, .6, 3.0), (-.2, 3.0, 3.8), .6, .42)
    ramp(-1.05, .85, 4.15, 4.66, -3.3, -7.7)                                    # the branch that reached the gallery
    p.hexa([g(-.95, 3.7, -3.3), g(.75, 3.7, -3.3), g(.55, 4.25, -7.7), g(-.75, 4.25, -7.7)], [g(-1.0, 4.14, -3.3), g(.8, 4.14, -3.3), g(.6, 4.64, -7.7), g(-.8, 4.64, -7.7)], mul(bark, .9), PLANK, bottom=True)
    limb((-.2, 2.8, 3.6), (-.1, 8.0, 4.1), .42, .22)
    col_box((0, 0, 0), (1.9, 1.9, 9))
    for i in range(11):                                        # a crown of leaves that are pages
        a = math.tau * i / 11
        b = Vector(P2).lerp(Vector(P3), rng.random())
        e = b + Vector((math.cos(a) * rng.uniform(3, 6.2), math.sin(a) * rng.uniform(3, 6.2), rng.uniform(1.0, 4.2)))
        limb(b, e, .32, .10, 6)
        for _ in range(26):
            c = b.lerp(e, rng.uniform(.45, 1.1)) + Vector((rng.uniform(-1.2, 1.2), rng.uniform(-1.2, 1.2), rng.uniform(-.8, 1.0)))
            with p.push(Matrix.Translation(c) @ rot(rng.uniform(0, 360)) @ rot(rng.uniform(-60, 60), 'X')):
                s = rng.uniform(.26, .46)
                p.poly([(-s * .7, -s, 0), (s * .7, -s, 0), (s * .7, s, .1), (-s * .7, s, .06)], rng.choice([(.94, .90, .82), (.90, .84, .74), (.86, .30, .28)]), mat='Cloth')
    p.build()
    export('props/page_tree')


# =================================================================== the drowned district
TIMBER, TARRED, HULLC, TILE = (.34, .30, .24), (.11, .15, .16), (.15, .30, .30), (.52, .24, .16)


def boat_hull(p, L, w, h, tone, up=True):
    """An upturned hull for a roof: along X, keel uppermost."""
    rings = []
    for i in range(9):
        t = -1 + 2 * i / 8
        k = (1 - abs(t) ** 2.6) ** .6 if abs(t) < 1 else 0
        k = max(k, .04)
        s = 1 if up else -1
        rings.append([(t * L / 2, math.cos(a) * w / 2 * k, s * (math.sin(a) * h * (.45 + .55 * k) + (abs(t) ** 4) * h * .25)) for a in [math.pi * j / 8 for j in range(9)]])
    p.loft(rings, tone, PLANK, mat='Ink', closed=False, lines=(0, 2, 4, 6, 8), ring_lines=(1, 2, 3, 4, 5, 6, 7), flip=not up)
    s = 1 if up else -1
    for a, b in zip(rings, rings[1:]):
        p.beam(a[4], b[4], .22, .22, mul(tone, .6))


def boathouse(p, w, d, h, rng, ruin, lean=0.0):
    """Tall, thin, tarred, and roofed with somebody's boat."""
    wall_t = [(.62, .42, .30), (.36, .50, .48), (.66, .56, .38), (.44, .34, .36)][rng.randrange(4)] if not ruin else mul([(.20, .32, .32), (.16, .26, .28), (.24, .32, .26)][rng.randrange(3)], 1)
    with p.push(rot(lean, 'Y')):
        p.box((0, d / 2, 0), (w, d, h), wall_t, PLANK, taper=1.06)
        for s in (-1, 1):
            p.box((s * w / 2, 0, 0), (.3, .3, h), TARRED, PLANK)
        for f in range(int(h / 2.7)):
            z = .5 + f * 2.7
            p.box((0, d / 2, z + 2.15), (w * 1.05, d * 1.05, .16), TARRED, PLANK)
            n = max(1, int(w / 1.9))
            for i in range(n):
                x = -w / 2 + w * (i + .5) / n
                lit = (.9 if rng.random() < .55 else 0) if not ruin else (.55 if rng.random() < .22 else 0)
                if FAR[0]:
                    with p.push(at(x, -.02, z + 1.15)):
                        p.disc(.5, -.06, 8, lit if lit else .05, 'Glow' if lit else 'Ink')
                    continue
                with p.push(at(x, -.02, z + 1.15)):             # round windows, off ships
                    p.disc(.44, -.06, 14, lit if lit else .05, 'Glow' if lit else 'Ink'); p.ring(.42, .58, -.16, 0, 14, COPPERC if not ruin else (.20, .42, .36))
                    p.box((0, -.1, -.44), (.05, .04, .88), DARK)
        if ruin:
            p.box((0, d / 2, 0), (w * 1.07, d * 1.05, 1.1), (.08, .20, .15))
            for i in range(5):
                x = rng.uniform(-w / 2, w / 2)
                p.beam((x, -.16, rng.uniform(2, h * .7)), (x + .1, -.18, .6), .12, .03, (.10, .30, .20), mat='Cloth')
        with p.push(at(0, d / 2, h - .2)):
            boat_hull(p, w * 1.5, d * 1.15, 2.4, HULLC if rng.random() < .5 else TILE if not ruin else TARRED)


COPPERC = (.62, .34, .18)


def bell_frame(p, h, ruin, rng):
    for s in (-1, 1):
        p.beam((s * 1.1, 0, 0), (s * .7, 0, h), .22, .22, TARRED, PLANK)
    p.beam((-1.0, 0, h), (1.0, 0, h), .26, .26, TARRED, PLANK)
    with p.push(at(0, 0, h - 1.35) @ rot(14 if ruin else 0, 'Y')):
        p.cyl(.52, .38, .35, 14, COPPERC if not ruin else (.24, .44, .38), caps=False); 
        with p.push(at(0, 0, .35)):
            p.cyl(.38, .20, .55, 14, COPPERC if not ruin else (.24, .44, .38))
        p.box((0, 0, -.16), (.14, .14, .3), IRON)


def lighthouse(p, ruin, lit):
    p.cyl(4.2, 2.5, 24, 16, (.74, .66, .56) if not ruin else (.34, .44, .42), STONE, smooth=False)
    for k in range(4):
        with p.push(at(0, 0, 3 + 5.5 * k)):
            p.cyl(4.2 - .07 * (3 + 5.5 * k) + .1, 4.2 - .07 * (5.5 + 5.5 * k) + .1, 2.4, 16, TILE if not ruin else (.24, .24, .22), smooth=False, caps=False)
    with p.push(at(0, 0, 24)):
        p.cyl(3.5, 3.5, .4, 16, TARRED); 
        with p.push(at(0, 0, .4)):
            p.cyl(1.7, 1.7, 2.6, 12, .95 if lit else .3, mat='Glow')
            for i in range(8):
                a = math.tau * i / 8
                p.box((math.cos(a) * 1.8, math.sin(a) * 1.8, 0), (.14, .14, 2.6), IRON); p.box((math.cos(a) * 3.3, math.sin(a) * 3.3, 0), (.08, .08, 1.0), IRON)
            with p.push(at(0, 0, 2.6)):
                dome(p, 2.2, COPPERC if not ruin else (.24, .44, .38), 12, 4)


def drowned():
    B = -3.2
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset()
        rng = random.Random(90)
        p = Part('Drowned', .012, 91)
        st = (.30, .38, .38) if ruin else (.66, .54, .44)
        side = (.16, .24, .25) if ruin else (.48, .38, .32)
        br = .03 if ruin else 0
        sea = 'Water' if ruin else 'SunWater'
        # ---- the jetty
        slab(p, -3.2, 3.2, 27, 46, 0, TIMBER if ruin else (.52, .38, .26), board=True, deep=.3)
        for z in range(28, 47, 3):
            for s in (-1, 1):
                p.cyl
                with p.push(put(s * 3.0, -4, z)):
                    p.cyl(.20, .18, 5.0 + rng.uniform(-.2, .3), 8, TARRED, PLANK, smooth=False)
            solid(-3.5, -3.2, 0, 2.3, z - 1.5, z + 1.5); solid(3.2, 3.5, 0, 2.3, z - 1.5, z + 1.5)
        solid(-3.5, 3.5, 0, 2.3, 46, 46.4)
        # ---- the near quay
        slab(p, -13, 13, 12, 27, 0, st, 1.3, br, 6, side)
        for s in (-1, 1):
            solid(*sorted((s * 13, s * 14)), 0, 8, 12, 27.5); solid(*sorted((s * 3.2, s * 13)), 0, 2.3, 27, 27.5)
            for i, z in enumerate((24.2, 18.6, 13.6)):
                with p.push(put(s * 13, 0, z, -90 * s)):
                    boathouse(p, 4.8, 5, rng.uniform(8, 13), rng, ruin, rng.uniform(-5, 5) if ruin else 0)
        for x, z, t in ((-9.5, 25, 10), (10.3, 21.5, 80)):
            with p.push(put(x, 0, z, t)):
                bell_frame(p, 3.4, ruin, rng)
            solid(x - .8, x + .8, 0, 3, z - .5, z + .5)
        # ---- the basin: a street once, then a harbour, then a hole with the sea in it
        slab(p, -13, 13, -16, 12, B, mul(st, .7), 1.5, br, 3, side)
        for s in (-1, 1):
            wall(p, *sorted((s * 12, s * 13)), B, 0, -16, 12, side); solid(*sorted((s * 12.2, s * 14)), 0, 8, -16, 12)
            gb(p, *sorted((s * 11.8, s * 13.2)), -.02, .22, -16, 12, st)
            for i, z in enumerate((8.5, 2.5, -4, -10.5)):
                with p.push(put(s * 14.2, -1, z, -90 * s)):
                    boathouse(p, 5.2, 5.5, rng.uniform(9, 16), rng, ruin, rng.uniform(-7, 7) if ruin else 0)
        stair(p, -11.8, -7.6, B, 0, 4.4, 12, mul(st, .9)); ramp(-11.8, -7.6, B, 0, 4.4, 12)
        gb(p, -7.6, -7.2, B, .9, 4.4, 12, side, STONE); solid(-7.6, -7.2, B, .9, 4.4, 12)
        solid(-7.2, 12, -.1, 1.1, 11.75, 12.05)
        for x in range(-6, 13, 3):
            p.box(g(x, 0, 11.9), (.26, .26, 1.0), TARRED)
        p.beam(g(-7.2, .75, 11.9), g(12, .75, 11.9), .07, .07, TARRED)
        # what lies on the floor of it
        if ruin:
            with p.push(put(6.4, B + .2, 5.4, 24) @ rot(-16, 'X')):
                boat_hull(p, 8.5, 2.7, 1.5, TARRED, up=True)
            colpoly([(2.8, 6.4), (3.6, 4.2), (9.9, 4.4), (9.6, 7.0)], B, B + 1.3)
            for i in range(34):
                x, z = rng.uniform(-11, 11), rng.uniform(-14, 4)
                for k in range(3):
                    with p.push(put(x + rng.uniform(-.3, .3), B, z + rng.uniform(-.3, .3))):
                        h = rng.uniform(.5, 1.7)
                        q = rng.uniform(-.25, .25)
                        p.poly([(-.06, 0, 0), (.06, 0, 0), (q + .05, .1, h), (q - .02, .1, h)], (.10, rng.uniform(.26, .42), .24), mat='Cloth')
            with p.push(put(-4.2, B, -6.5, 30) @ rot(70, 'X')):
                p.ring(1.5, 1.8, -.2, .2, 20, (.24, .44, .38), joints=4)
        else:
            for x, z, t in ((8.5, 7.5, 80), (-9.5, -9, 100)):
                with p.push(put(x, B + .9, z, t)):
                    boat_hull(p, 5, 1.8, 1.0, HULLC, up=False)
                solid(x - 1.2, x + 1.2, B, B + 1.0, z - 2.2, z + 2.2)
        # ---- the far quay
        slab(p, -13, 13, -38, -16, 0, st, 1.3, br, 6, side)
        if not ruin:
            wall(p, -12, 12, 0, 2.6, -16.6, -16.1, (.52, .38, .26), PLANK)
            for x in range(-11, 12, 2):
                p.box(g(x, 0, -16.1), (.24, .24, 3.0), TARRED)
        else:
            for x in (-11, -9, 7, 9, 11):
                p.box(g(x, 0, -16.3), (.24, .24, rng.uniform(.8, 2.6)), TARRED)
        for s in (-1, 1):
            solid(*sorted((s * 13, s * 14)), 0, 8, -38, -16)
            for i, z in enumerate((-19.5, -25.5, -32)):
                with p.push(put(s * 13, 0, z, -90 * s)):
                    boathouse(p, 5.4, 5, rng.uniform(9, 14), rng, ruin, rng.uniform(-4, 4) if ruin else 0)
        # her laboratory: a shed of glass and copper
        lab = COPPERC if not ruin else (.24, .44, .38)
        for x in (-11.2, -8.4, -5.6):
            for z in (-29.6, -23.2):
                gb(p, x - .1, x + .1, 0, 3.6, z - .1, z + .1, lab)
        for z in (-29.6, -23.2):
            gb(p, -11.3, -5.5, 3.5, 3.75, z - .15, z + .15, lab)
        for i in range(7):
            a, b2 = math.pi * i / 7, math.pi * (i + 1) / 7
            for z in (-29.6, -26.4, -23.2):
                p.beam(g(-8.4 - math.cos(a) * 2.8, 3.7 + math.sin(a) * 1.8, z), g(-8.4 - math.cos(b2) * 2.8, 3.7 + math.sin(b2) * 1.8, z), .14, .14, lab)
        gb(p, -11.2, -10.3, 0, .95, -29, -24, TIMBER, PLANK); solid(-11.3, -10.2, 0, 1, -29.2, -23.8)
        for i in range(6):
            with p.push(put(-10.75, .95, -28.6 + .8 * i)):
                p.cyl(.16, .10, .32, 8, .8 if i % 2 else .3, mat='Glow'); p.cyl(.05, .05, .45, 6, lab)
        # ---- the pan where the warden stands
        cx, cz, r = 0, -54, 17
        round_floor(p, cx, cz, r, 0, st, lab, broken=br, deep=7, side=side, glow=None if not ruin else .8)
        ring_wall(cx, cz, r - .4, 0, 9, [(0, 8), (180, 8)])
        for i in range(18):
            if i in (0, 9):
                continue
            x, z, t = about(cx, cz, r + .5, 20 * i)
            with p.push(put(x, 0, z, t)):
                if i % 3 == 1:
                    bell_frame(p, 6.4, ruin, rng)
                else:
                    p.cyl(.45, .36, rng.uniform(3.0, 6.5) if ruin else 4.5, 9, TARRED, PLANK, smooth=False)
        for i in range(36):                                     # rope from post to post
            if i in (0, 17, 18, 35):
                continue
            a, c = about(cx, cz, r + .5, 10 * i), about(cx, cz, r + .5, 10 * i + 10)
            p.beam(g(a[0], 2.0 - .35 * (i % 2), a[1]), g(c[0], 1.65 + .35 * (i % 2), c[1]), .11, .11, (.46, .40, .28))
        if ruin:                                                # ribs of the ship that did not stop in time
            for i in range(7):
                with p.push(put(-21 + 1.2 * i, -3, -60 + 3.0 * i, 62)):
                    for s in (-1, 1):
                        pts = [(s * 1.0, 0), (s * 3.6, 3), (s * 4.3, 7), (s * 3.6, 10.5 - i * .5)]
                        for a, c in zip(pts, pts[1:]):
                            p.beam((a[0], 0, a[1]), (c[0], 0, c[1]), .42, .42, TARRED, PLANK)
        portal(p, 0, 0, -71.6, 0, 3.4, 3.8, 1.2, side, 1.6, 2.0, None, lab)
        slab(p, -3, 3, -79, -70.5, 0, st, 1.2, 0, 6, side); wall(p, -4, -3, 0, 6, -79, -72.2, side); wall(p, 3, 4, 0, 6, -79, -72.2, side); wall(p, -4, 4, 0, 6, -80, -79, side)
        with p.push(put(0, -1, -85)):
            lighthouse(p, ruin, not ruin)
        # ---- everything else the sea has, or has not yet
        p.poly([g(-150, -4.6, 120), g(150, -4.6, 120), g(150, -4.6, -190), g(-150, -4.6, -190)], .5, mat=sea) if False else None
        FAR[0] = True
        for i in range(40):
            a = 360 * i / 40 + rng.uniform(-3, 3)
            rr = rng.uniform(40, 88)
            x, z = math.sin(math.radians(a)) * rr, -18 - math.cos(math.radians(a)) * rr * 1.2
            if abs(x) < 25:
                x += 27 if x >= 0 else -27
            with p.push(put(x, -4, z, -90 if x > 0 else 90)):
                boathouse(p, rng.uniform(6, 9), 8, rng.uniform(9, 24), rng, ruin, rng.uniform(-13, 13) if ruin else 0)
        FAR[0] = False
        with p.push(put(38, -5, 26)):
            lighthouse(p, True, False)
        p.build()
        export('environments/drowned_' + era)
    # ---- the sea, and the water in the basin
    for nm, mat in (('sea_past', 'SunWater'), ('sea_present', 'Water')):
        reset()
        p = Part('Sea', 0, 1)
        y, n = -.55, 24
        for i in range(n):
            for k in range(n):
                x0, x1, z0, z1 = -156 + 13 * i, -143 + 13 * i, -184 + 13 * k, -171 + 13 * k
                if x0 >= -13 and x1 <= 13 and z0 >= -93 and z1 <= 50:
                    continue
                p.poly([g(x0, y, z1), g(x1, y, z1), g(x1, y, z0), g(x0, y, z0)], .5, mat=mat)
        for z0, z1 in ((27, 50),):
            p.poly([g(-13, y, z1), g(13, y, z1), g(13, y, z0), g(-13, y, z0)], .5, mat=mat)
        p.build(); export('environments/' + nm)
        reset()
        p = Part('Basin', 0, 1)
        for i in range(6):
            for k in range(7):
                p.poly([g(-12 + 4 * i, -.5, -12 + 4 * k), g(-8 + 4 * i, -.5, -12 + 4 * k), g(-8 + 4 * i, -.5, -16 + 4 * k), g(-12 + 4 * i, -.5, -16 + 4 * k)], .5, mat=mat)
        p.build(); export('environments/' + nm.replace('sea', 'basin'))


# =================================================================== the hour to come
VIOL, VIOD, VIOP = (.20, .14, .32), (.10, .07, .17), (.42, .30, .58)


def monolith(p, r, h, n, rng, top=.3, glow=True, tone=VIOL, turn=0):
    """A thing nobody built: straight up, cut off at a slant, with light in its edges."""
    a0 = math.radians(turn)
    pt = lambda i, k: (math.cos(a0 + math.tau * i / n) * r * k, math.sin(a0 + math.tau * i / n) * r * k)
    lo = [(*pt(i, 1), 0) for i in range(n)]
    hi = [(*pt(i, top), h * (1 - .16 * (math.cos(math.tau * i / n) + 1) / 2)) for i in range(n)]
    p.hexa(lo, hi, tone)
    if glow:
        for i in range(0, n, 2):
            p.beam(tuple(v * 1.005 for v in lo[i][:2]) + (0,), tuple(v * 1.01 for v in hi[i][:2]) + (hi[i][2],), .10 + r * .012, .10 + r * .012, .8, mat='Glow')


def tri_arch(p, w, h, t, tone, glow=True):
    for s in (-1, 1):
        p.hexa([(s * (w / 2 + t), -t / 2, 0), (s * w / 2, -t / 2, 0), (s * w / 2, t / 2, 0), (s * (w / 2 + t), t / 2, 0)][::s], [(s * t * .5, -t / 2, h + t), (0, -t / 2, h), (0, t / 2, h), (s * t * .5, t / 2, h + t)][::s], tone)
        if glow:
            p.beam((s * (w / 2 - .02), -t / 2 - .02, 0), (0, -t / 2 - .02, h), .06, .05, .9, mat='Glow')


def glass_slab(p, pts, y, deep, tone, plan=False):
    """A floor of one piece: an outline in (x, z), a lit edge, and a point underneath."""
    o = [(x, -z) for x, z in pts]
    if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(o, o[1:] + o[:1])) < 0:
        o.reverse()
    cx, cy = sum(a for a, _ in o) / len(o), sum(b for _, b in o) / len(o)
    p.hexa([(cx + (a - cx) * .25, cy + (b - cy) * .25, y - deep) for a, b in o], [(a, b, y - .3) for a, b in o], mul(tone, .7), bottom=True)
    p.hexa([(a, b, y - .3) for a, b in o], [(a, b, y) for a, b in o], tone)
    for a, b in zip(o, o[1:] + o[:1]):
        p.beam((*a, y - .05), (*b, y - .05), .07, .10, .85, mat='Glow')
    colpoly(pts, y - .6, y)


def lines_on(p, x0, x1, z0, z1, y, step, tone):
    x = x0
    while x <= x1 + .01:
        gb(p, x - .02, x + .02, y, y + .012, z0, z1, tone); x += step
    z = z0
    while z <= z1 + .01:
        gb(p, x0, x1, y, y + .012, z - .02, z + .02, tone); z += step


def coat(p, col, rng):
    """One of his, on a stand."""
    p.cyl(.22, .20, .05, 10, IRON); p.cyl(.03, .03, 1.5, 6, IRON)
    rings = [ell_(z, rx, ry) for z, rx, ry in ((.28, .34, .30), (.7, .26, .22), (1.02, .17, .14), (1.34, .21, .145), (1.48, .13, .10), (1.55, .08, .08))]
    p.loft(rings, col, mat='Cloth', lines=(0, 5, 10), ring_lines=('start',), cap1=True)
    with p.push(at(0, -.02, 1.52)):
        dome(p, .14, col, 10, 4, mat='Cloth')
    p.box((0, -.145, 1.20), (.05, .01, .24), GOLD, mat='Cloth')


def ell_(z, rx, ry, n=14):
    return [(math.cos(math.tau * i / n) * rx, math.sin(math.tau * i / n) * ry, z) for i in range(n)]


def morrow():
    for era in ('past', 'present'):
        plan = era == 'past'
        reset()
        rng = random.Random(100)
        p = Part('Morrow', .0 if plan else .006, 101)
        t1, t2 = (VIOL, VIOD)
        slabs = [[(-6, 46), (6, 46), (7.5, 38), (5, 30), (-5, 30), (-7.5, 38)], [(-2, 30.1), (2, 30.1), (2, 17), (-2, 17)]]
        for s in slabs:
            glass_slab(p, s, 0, 5, t1)
        hub = [(math.sin(math.tau * i / 8 + math.pi / 8) * 10.4, 8 - math.cos(math.tau * i / 8 + math.pi / 8) * 10.4) for i in range(8)]
        glass_slab(p, hub, 0, 9, t1)
        glass_slab(p, [(-8, -15.6), (8, -15.6), (8, -42), (-8, -42)], 0, 8, t1)
        r = 17
        glass_slab(p, [(math.sin(math.tau * i / 12) * r, -59 - math.cos(math.tau * i / 12) * r) for i in range(12)], 0, 14, t1)
        glass_slab(p, [(-3, -76), (3, -76), (3, -84), (-3, -84)], 0, 5, t1); glass_slab(p, [(-2, -75), (2, -75), (2, -76.5), (-2, -76.5)], 0, 1, t1)
        for a in ((-6, 6, 31, 45, 0), (-7, 7, 1, 15, 0), (-8, 8, -42, -16, 0), (-12, 12, -71, -47, 0)):
            lines_on(p, a[0], a[1], a[2], a[3], .004, 2.0, VIOP)
        # edges one cannot walk off
        for s in (-1, 1):
            colwall(s * 6, 46, s * 7.5, 38, 0, 3); colwall(s * 7.5, 38, s * 5, 30, 0, 3); colwall(s * 5, 30, s * 2, 30, 0, 3); colwall(s * 2, 30, s * 2, 17.5, 0, 3)
            solid(*sorted((s * 8, s * 8.5)), 0, 6, -42, -15.6); colwall(s * 3, -76, s * 3, -84, 0, 4)
        colwall(-6, 46, 6, 46, 0, 3); colwall(-3, -84, 3, -84, 0, 4)
        for i in range(8):
            a, b = hub[i], hub[(i + 1) % 8]
            if i in (3, 7):           # south, where he comes in, and north, where the bridge is
                for k in (-1, 1):
                    e = a if (a[0] * k > 0) else b
                    colwall(k * 2, e[1], e[0], e[1], 0, 3)
                continue
            colwall(*a, *b, 0, 3)
        ring_wall(0, -59, r - .3, 0, 8, [(0, 8), (180, 8)])
        # arches, and the towers of a city with nobody in it
        for z in (44, 33, 24):
            with p.push(put(0, 0, z)):
                tri_arch(p, 4.6 if z != 24 else 4.2, 6.5, .5, t2)
        for i in range(8):
            a = math.tau * i / 8
            with p.push(put(math.sin(a) * 9.6, 0, 8 - math.cos(a) * 9.6)):
                if i % 4:
                    monolith(p, .5, 4.2 + (i % 3), 4, rng, .35, True, t2, 45)
            if i % 4:
                solid(math.sin(a) * 9.6 - .4, math.sin(a) * 9.6 + .4, 0, 5, 8 - math.cos(a) * 9.6 - .4, 8 - math.cos(a) * 9.6 + .4)
        # ---- the archive of coats
        for s in (-1, 1):
            for i, z in enumerate((-22, -28, -34, -40)):
                with p.push(put(s * 7.9, 0, z, 90 * s)):
                    p.extrude([(-2.7, 0), (2.7, 0), (2.7, 5.2 + i % 2), (0, 7.2), (-2.7, 5.2 + i % 2)], -.25, .15, t2)
                    p.extrude([(-.05, .2), (.05, .2), (.05, 6.4), (-.05, 6.4)], .16, .2, .8, mat='Glow')
            for i in range(20):
                z = -21.6 - .98 * i
                with p.push(put(s * (6.5 + .3 * (i % 2)), 0, z, -90 * s + rng.uniform(-9, 9))):
                    coat(p, mul((.14, .22, .44), rng.uniform(.7, 1.25)) if not (s > 0 and i == 19) else (.86, .84, .80), rng)
            solid(*sorted((s * 6.0, s * 8)), 0, 3, -42, -21)
        # ---- the court of the last hour
        for i in range(12):
            x, z, t = about(0, -59, r + 2.2, 30 * i + 15)
            with p.push(put(x, -4, z, t)):
                monolith(p, 1.5, 17 + 7 * ((i * 5) % 4) / 3, 5, rng, .22, True, t2, 90)
        for a in (0, 180):
            with p.push(put(0, 0, -59 - 16.6 if a == 0 else -59 + 16.6)):
                tri_arch(p, 4.4, 8, .7, t2)
        for k, (R, tilt, h) in enumerate(((12, 78, 9), (19, 62, 14), (27, 84, 22))):     # rings that turn on nothing
            with p.push(put(0, h, -59) @ rot(tilt, 'X') @ rot(25 * k, 'Y')):
                p.ring(R, R + .35, -.12, .12, 72, VIOP, joints=6)
                p.ring(R - .12, R - .02, -.05, .05, 72, .8, mat='Glow')
        for i in range(60):
            a = rng.uniform(0, 360)
            rr = rng.uniform(30, 96)
            x, z = math.sin(math.radians(a)) * rr, -20 - math.cos(math.radians(a)) * rr * 1.2
            if abs(x) < 22:
                x += 24 if x >= 0 else -24
            with p.push(put(x, rng.uniform(-34, -12), z, rng.uniform(0, 90))):
                monolith(p, rng.uniform(2, 5.5), rng.uniform(24, 58), rng.choice((3, 4, 5, 6)), rng, rng.choice((.05, .3, .6)), True, t2 if i % 3 else t1)
            if i % 4 == 0:
                with p.push(put(x * .6 + (14 if x > 0 else -14), rng.uniform(4, 24), z * .8, rng.uniform(0, 90)) @ rot(rng.uniform(-30, 30), 'X')):
                    k = rng.uniform(1.5, 3.4)
                    p.hexa([(0, 0, -k * 1.5)] * 3, [(k, 0, 0), (-k * .6, k, 0), (-k * .6, -k, 0)], t1); p.hexa([(k, 0, 0), (-k * .6, k, 0), (-k * .6, -k, 0)], [(0, 0, k * .8)] * 3, t1)
        p.build()
        export('environments/morrow_' + era)


# =================================================================== the fractured core
def core():
    R = 14
    for era in ('past', 'present'):
        then = era == 'past'
        reset()
        rng = random.Random(110)
        p = Part('Core', .010, 111)
        gold, pale = GOLD, (.84, .78, .66)
        dark = (.20, .20, .24) if not then else (.74, .68, .58)
        tones = [(.34, .36, .44), (.40, .20, .14), (.78, .74, .66), (.26, .42, .42), VIOL] if not then else [pale] * 5
        # one floor from every place he has been, in the order he was there
        glass = lambda pts, y, t, d=3.5: (p.hexa([(x * .3, -zc * .7 - z * .3, y - d) for x, z, zc in pts], [(x, -z, y - .12) for x, z, zc in pts], mul(t, .7), STONE, bottom=True))
        def isle(x0, x1, z0, z1, y, t, size=1.2, deep=3.0):
            zc, xc = (z0 + z1) / 2, (x0 + x1) / 2
            o = [(x0, -z1), (x1, -z1), (x1, -z0), (x0, -z0)]
            p.hexa([(xc + (a - xc) * .35, -zc + (b + zc) * .35, y - deep) for a, b in o], [(a, b, y - .1) for a, b in o], mul(t, .65), STONE, bottom=True)
            with p.push(at(0, 0, y)):
                paving(p, x0, x1, -z1, -z0, size, broken=0, tone=t, under=False)
            solid(x0, x1, y - .8, y, z0, z1)
        isle(-4, 4, 38, 47, 0, tones[0])
        for i, (x, z, y) in enumerate(((0, 34.2, .2), (1.6, 30.0, .7), (-.6, 26.0, .9))):
            isle(x - 1.6, x + 1.6, z - 1.3, z + 1.3, y, tones[i + 1], .9, 2.2)
        isle(-6, 6, -3, 23.2, .6, tones[0] if not then else pale, 1.3, 5)
        for s in (-1, 1):
            colwall(s * 4, 47, s * 4, 38, 0, 3); colwall(s * 6, 23.2, s * 6, -3, .6, 4)
            for i, z in enumerate((19, 13.5, 8, 2.5)):          # the hall of memories: doors standing with no walls
                with p.push(put(s * 5.6, .6, z, -90 * s)):
                    k = tones[(i + (s > 0)) % 5]
                    arch_frame(p, 2.4, 2.6, 1.2, .35, -.3, .3, .55 if not then else .8, 7)
                    p.poly([(a, .1, b) for a, b in arch(2.4, 2.6, 1.2, 7)], mul(k, .5) if not then else .9, mat='Ink' if not then else 'Glow')
        colwall(-4, 47, 4, 47, 0, 3)
        for s in (-1, 1):                                       # where he walks
            colwall(s * 6, -3, s * 6, -20.5, .6, 4)
        isle(-6, 6, -20.5, -3, .6, tones[4] if not then else pale, 1.5, 6)
        round_floor(p, 0, -34, R, .6, tones[2] if not then else pale, gold, glow=.95, deep=3, side=dark)
        ring_wall(0, -34, R - .3, .6, 5, [(180, 23)])
        for i in range(12):                                     # a dial to stand on
            x, z, t = about(0, -34, R - 1.0, 30 * i)
            if i != 6:
                with p.push(put(x, .6, z, t)):
                    p.box((0, 0, 0), (.5, .5, 1.1 if i % 3 else 2.2), dark, taper=.75); p.box((0, 0, 1.1 if i % 3 else 2.2), (.34, .34, .1), gold)
        # the Anchor: rings within rings, and the minute held in the middle
        for k, (rr, tilt, yaw) in enumerate(((9, 90, 0), (12.5, 64, 30), (17, 102, -40), (24, 78, 65), (34, 86, 10), (48, 70, -25))):
            with p.push(put(0, max(12, rr + 4.5), -34 - k * 2) @ rot(yaw) @ rot(tilt - 90, 'X')):
                parts = [(0, math.tau)] if then or k < 1 else [(a, a + rng.uniform(.5, 1.3)) for a in [math.tau * q / 4 + rng.uniform(0, .6) for q in range(4)]]
                for a, b in parts:
                    p.ring(rr, rr + .5 + k * .12, -.25, .25, max(8, int(64 * (b - a) / math.tau)), gold, a0=a, a1=b, joints=4)
        with p.push(put(0, 12, -34)):
            dome(p, 3.0, (.95, .9, .8), 20, 6, mat='Glow')
            with p.push(rot(180, 'X')):
                dome(p, 3.0, (.95, .9, .8), 20, 6, mat='Glow')
        # everything else, in pieces
        for i in range(70):
            a = rng.uniform(0, 360)
            rr = rng.uniform(17, 70)
            x, z = math.sin(math.radians(a)) * rr, -8 - math.cos(math.radians(a)) * rr * 1.1
            if abs(x) < 13:
                x += 15 if x >= 0 else -15
            with p.push(put(x, rng.uniform(-16, 26), z, rng.uniform(0, 360)) @ rot(rng.uniform(-50, 50), 'X') @ rot(rng.uniform(-40, 40), 'Y')):
                kind, k = i % 7, rng.uniform(.5, 1.1)
                if kind == 0:
                    bone_house(p, 6 * k, 5 * k, 9 * k, rng, not then, 0)
                elif kind == 1:
                    boathouse(p, 5 * k, 5 * k, 9 * k, rng, not then)
                elif kind == 2:
                    monolith(p, 2.2 * k, 13 * k, 5, rng, .3, True, VIOL if not then else pale)
                elif kind == 3:
                    p.gear(3.6 * k, 16, .7, gold if then else RUST, 5)
                elif kind == 4:
                    book_tower(p, rng, 5, 3.4 * k)
                elif kind == 5:
                    p.box((0, 0, 0), (6 * k, 5 * k, 1.0), tones[i % 5], STONE); rock(p, (0, 0, -1.2), 2.4 * k, .3)
                else:
                    furnace(p, True, rng)
        p.build()
        export('environments/core_' + era)


# =================================================================== the things in them
def props():
    def done(name, *ps):
        for q in ps:
            q.build()
        export('props/' + name)
    # a clock that still goes
    reset(); p = Part('ClockPost', .006, 1)
    p.cyl(.34, .28, .25, 8, .3, smooth=False); p.cyl(.10, .08, 2.0, 8, IRON, smooth=False)
    with p.push(at(0, 0, 2.25)):
        p.ring(.30, .40, -.16, .16, 20, BRASS)
        for s in (-1, 1):
            p.disc(.31, s * .13, 20, .9)
        for a, L, w in ((-60, .25, .03), (20, .18, .045)):
            with p.push(rot(a, 'Y')):
                p.box((0, -.15, -.04), (w, .02, L), IRON)
        p.cyl(.05, .0, .7, 6, BRASS)
    done('clock_post', p); 
    # the watch somebody kept a moment in
    reset(); p = Part('Memory', 0, 2)
    p.ring(.10, .135, -.03, .03, 18, GOLD, mat='Hull'); p.disc(.105, -.012, 18, 1.0); p.disc(.105, .012, 18, 1.0)
    with p.push(at(0, 0, .15)):
        p.ring(.018, .032, -.01, .01, 10, GOLD, mat='Hull')
    for a, L in ((-40, .08), (70, .055)):
        with p.push(rot(a, 'Y')):
            p.box((0, -.02, 0), (.012, .008, L), IRON, mat='Cloth')
    done('memory', p)
    # ---- foundry: the ladle, full and fallen; the iron that cooled; the hammer
    def ladle(q, hot):
        q.cyl(.95, 1.30, 1.9, 16, IRONC if hot else RUST)
        for z in (.3, 1.3):
            with q.push(at(0, 0, z)):
                q.cyl(1.08 + z * .17, 1.1 + z * .17, .16, 16, RUST)
        with q.push(at(0, 0, 1.86) @ rot(90, 'X')):
            q.ring(1.10, 1.36, -.1, .1, 20, IRONC)
            if hot:
                q.disc(1.12, -.02, 20, 1.0)
        for s in (-1, 1):
            q.beam((s * 1.34, 0, 1.0), (s * 1.34, 0, 3.0), .16, .22, IRONC)
        q.beam((-1.4, 0, 3.0), (1.4, 0, 3.0), .2, .26, IRONC)
    reset(); p = Part('Ladle', .01, 3); ladle(p, True); chain(p, (0, 0, 3.0), (0, 0, 8.6)); done('ladle', p)
    reset(); p = Part('LadleFallen', .01, 3)
    with p.push(at(0, 0, .95) @ rot(84, 'X') @ rot(20)):
        ladle(p, False)
    done('ladle_fallen', p); 
    reset(); p = Part('Gush', 0, 4)
    p.box((0, 0, 0), (2.6, 10.4, .12), 1.0, mat='Molten')
    p.beam((-3.6, -4.9, 2.9), (-1.1, -4.6, .1), .5, .18, 1.0, mat='Molten')
    done('iron_running', p)
    reset(); p = Part('IronBridge', .02, 5); rng = random.Random(4)
    n = 14
    for i in range(n):                                          # poured once, and never cleaned up
        y0, y1 = -5.35 + 10.7 * i / n, -5.35 + 10.7 * (i + 1) / n
        w0 = 1.45 + .12 * math.sin(i * 1.7)
        p.box((0, (y0 + y1) / 2, -.42), (w0 * 2, y1 - y0 + .01, .42 - .01 * (i % 3)), mul((.27, .25, .27), rng.uniform(.85, 1.12)))
        for s in (-1, 1):
            h = rng.uniform(.4, 1.9)
            p.hexa([(s * w0 + .04, (y0 + y1) / 2, -.4 - h)] * 4, [(s * w0 - .22, y0 + .1, -.3), (s * w0 + .06, y0 + .1, -.3), (s * w0 + .06, y1 - .1, -.3), (s * w0 - .22, y1 - .1, -.3)], RUST)
    col_box((0, 0, -.5), (2.9, 10.9, .5))
    done('iron_bridge', p)
    reset(); p = Part('HammerHead', .006, 6)
    p.box((0, 0, 0), (2.5, 1.7, .7), IRONC); p.box((0, 0, .7), (2.0, 1.3, .9), RUST, taper=.8); p.cyl(.01, .01, .01, 5, IRON)
    with p.push(at(0, 0, 1.6)):
        p.cyl(.28, .28, 3.2, 12, (.5, .5, .54))
    for s in (-1, 1):
        p.box((s * 1.2, 0, .1), (.14, 1.0, .5), GOLD)
    done('hammer_head', p)
    # a wheel on a post, for sluices and turntables and runners
    for nm, c in (('hand_wheel', GOLD), ('hand_wheel_rust', RUST)):
        reset(); p = Part('Wheel', .004, 7)
        p.cyl(.26, .20, .9, 8, IRONC, smooth=False)
        with p.push(at(0, -.16, 1.12)):
            p.ring(.34, .42, -.04, .04, 22, c)
            for i in range(3):
                with p.push(rot(60 * i, 'Y')):
                    p.box((0, 0, -.36), (.05, .05, .72), c)
            p.ring(.0, .08, -.07, .07, 10, c)
        p.box((0, 0, .9), (.24, .3, .34), IRONC)
        done(nm, p)
    # ---- forgotten: seed drawer, lectern
    reset(); p = Part('Lectern', .004, 8)
    p.cyl(.30, .24, .15, 8, BONED, smooth=False); p.cyl(.09, .07, 1.0, 8, BONE, smooth=False)
    with p.push(at(0, 0, 1.05) @ rot(24, 'X')):
        p.box((0, 0, 0), (.70, .5, .06), (.38, .24, .14)); p.box((-.16, 0, .06), (.30, .42, .05), BONE); p.box((.16, 0, .06), (.30, .42, .05), BONE)
        for s in (-.16, .16):
            for k in range(5):
                p.box((s, .13 - .065 * k, .111), (.22, .012, .002), INKY, mat='Cloth')
    done('lectern', p)
    reset(); p = Part('Sapling', .0, 9)
    p.beam((0, 0, 0), (.04, 0, .5), .05, .05, (.6, .56, .5))
    for i in range(7):
        with p.push(at(.04, 0, .22 + .05 * i) @ rot(137 * i) @ rot(40, 'Y')):
            p.poly([(0, -.05, 0), (.2, -.06, 0), (.2, .06, 0), (0, .05, 0)], (.92, .88, .80), mat='Cloth')
    done('sapling', p)
    # ---- drowned: the diving bell on its cart, then and now
    for era in ('past', 'present'):
        ruin = era == 'present'
        reset(); p = Part('DivingBell', .006, 10)
        c = COPPERC if not ruin else (.24, .44, .38)
        p.box((0, 0, .14), (1.7, 1.5, .16), TARRED, PLANK)
        for x in (-.6, .6):
            for y in (-.78, .78):
                with p.push(at(x, y, .2)):
                    p.ring(.06, .2, -.05, .05, 12, IRON)
        with p.push(at(0, 0, .3)):
            p.cyl(.74, .62, .95, 14, c)
            with p.push(at(0, 0, .95)):
                p.cyl(.70, .70, .10, 14, mul(c, .8)); p.ring(.0, .0, 0, 0, 3, c) if False else None
            for a in (0, 90, 180, 270):
                with p.push(rot(a) @ at(0, -.68, .5)):
                    p.disc(.17, -.03, 12, .85 if not ruin else .12); p.ring(.16, .23, -.07, .03, 12, GOLD if not ruin else c)
        if ruin:
            for i in range(9):
                a = math.tau * i / 9
                p.beam((math.cos(a) * .72, math.sin(a) * .72, 1.2), (math.cos(a) * .80, math.sin(a) * .80, .5), .09, .02, (.10, .32, .22), mat='Cloth')
            col_box((0, 0, 0), (1.7, 1.5, 1.35))
        done('diving_bell_' + era, p)
    # ---- the hour to come: the bridge that turns, the wall that was only drawn
    reset(); p = Part('GlassBridge', 0, 11)
    p.box((0, 0, -.34), (14.9, 2.6, .34), VIOL); 
    for s in (-1, 1):
        p.box((0, s * 1.3, -.1), (14.9, .07, .11), .9, mat='Glow')
    p.hexa([(-.5, -.5, -5), (.5, -.5, -5), (.5, .5, -5), (-.5, .5, -5)], [(-1.6, -1.2, -.34), (1.6, -1.2, -.34), (1.6, 1.2, -.34), (-1.6, 1.2, -.34)], VIOD)
    done('glass_bridge', p)
    reset(); p = Part('DrawnWall', 0, 12)
    p.box((0, 0, 0), (16, .5, 5.4), VIOD); p.box((0, 0, 5.4), (16.2, .6, .16), .8, mat='Glow')
    for i in range(9):
        p.box((-7.2 + 1.8 * i, -.27, .2), (.05, .05, 5.0), VIOP)
    col_box((0, 0, 0), (16, .5, 6)); done('drawn_wall', p)
    reset(); p = Part('Hatch', .004, 16)
    p.box((0, 0, 0), (1.5, 1.3, .04), .03); 
    for s in (-1, 1):
        p.box((s * .78, 0, 0), (.12, 1.44, .10), OAK, PLANK); p.box((0, s * .68, 0), (1.5, .12, .10), OAK, PLANK)
    with p.push(at(0, .66, .1) @ rot(-64, 'X')):
        p.box((0, -.62, 0), (1.4, 1.2, .07), OAK, PLANK); p.box((0, -1.0, .07), (.3, .05, .05), IRON)
    for i in range(3):
        p.box((0, .3 - .25 * i, .041 - .01 * i), (.7, .06, .015), (.9, .5, .2), mat='Cloth')
    done('hatch', p)
    # ---- the core: cradle, anvil, boots
    reset(); p = Part('Cradle', .006, 13)
    p.cyl(.9, .75, .35, 8, .3, smooth=False); p.cyl(.28, .2, .9, 8, BRASS, smooth=False)
    with p.push(at(0, 0, 1.45)):
        p.ring(.30, .40, -.08, .08, 24, GOLD); p.ring(.52, .60, -.05, .05, 24, GOLD, a0=-.6, a1=math.pi + .6)
    done('cradle', p)
    reset(); p = Part('Anvil', .006, 14)
    p.box((0, 0, 0), (.9, .6, .3), .2, taper=.8); p.box((0, 0, .3), (.4, .34, .4), IRONC); p.box((0, 0, .7), (1.1, .46, .24), IRONC, taper=1.06)
    with p.push(at(-.15, .0, .96) @ rot(90, 'X') @ rot(20, 'Y')):
        p.box((0, 0, -.3), (.05, .05, .8), OAK); p.box((0, 0, .45), (.30, .15, .16), IRONC)
    done('anvil', p)
    reset(); p = Part('Boots', 0, 15)
    for s in (-1, 1):
        with p.push(at(s * .085, .02 * s, 0) @ rot(-8 * s)):
            p.box((0, -.03, 0), (.085, .20, .055), (.30, .12, .09), mat='Cloth', taper=.9); p.cyl(.01, .01, .01, 4, IRON)
            with p.push(at(0, .035, .05)):
                p.cyl(.045, .052, .13, 9, (.34, .14, .10), mat='Cloth')
            for k in range(3):
                p.box((0, -.02, .07 + .035 * k), (.06, .05, .008), BONE, mat='Cloth')
    done('boots', p)


for n in WANT:
    globals()[n]()
