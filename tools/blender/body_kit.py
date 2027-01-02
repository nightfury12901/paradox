"""Parts of the body that every dressed human shape shares: weights, legs and boots, sleeves and hands, the walk."""
from rig_kit import *
Part.ROUND = True


def ell(z, rx, ry, cx=0, cy=0, n=18, a0=-math.pi / 2, a1=None, pw=1.0):
    out = []
    span = (a1 - a0) if a1 else math.tau
    m = n if a1 is None else n - 1
    for i in range(n):
        a = a0 + span * i / m
        c, s = math.cos(a), math.sin(a)
        out.append((cx + math.copysign(abs(c) ** pw, c) * rx, cy + math.copysign(abs(s) ** pw, s) * ry, z))
    return out


def lerp(a, b, t):
    return max(0., min(1., (t - a) / (b - a)))


def w_torso(q):
    z = q.z
    if z < 1.08:
        return {'hips': 1}
    if z < 1.20:
        t = lerp(1.08, 1.20, z)
        return {'hips': 1 - t, 'spine': t}
    if z < 1.36:
        t = lerp(1.20, 1.36, z)
        return {'spine': 1 - t, 'chest': t}
    return {'chest': 1}


def w_skirt(q):
    d = lerp(1.0, .80, q.z)
    lo = lerp(.78, .58, q.z)
    a = math.atan2(q.x, q.y)            # 0 at the back, +-pi at the front
    back = max(0, math.cos(a)) ** 1.3
    L = .5 + .5 * max(-1, min(1, q.x / .10))
    side = 1 - back
    w = {'hips': (1 - d) + .02}
    for n, s in (('L', L), ('R', 1 - L)):
        w['tail' + n] = d * back * s * (1 - lo)
        w['tail2' + n] = d * back * s * lo
        w['side' + n] = d * side * s * (1 - lo)
        w['side2' + n] = d * side * s * lo
    return w


only = lambda b: (lambda q: {b: 1})


def legs(p, TROUSER, BOOT, LEATHER):
    # ---- legs and boots
    for s, nn in ((1, 'L'), (-1, 'R')):
        def wl(q, nn=nn):
            if q.z > .58:
                return {'thigh' + nn: 1}
            if q.z > .46:
                t = lerp(.58, .46, q.z)
                return {'thigh' + nn: 1 - t, 'shin' + nn: t}
            return {'shin' + nn: 1}
        p.weight = wl
        x = s * .092
        p.loft([ell(.34, .060, .064, x, .010, 10), ell(.44, .057, .060, x, .004, 10), ell(.52, .066, .072, x, -.014, 10), ell(.62, .070, .074, x, -.004, 10), ell(.78, .092, .094, x * 1.02, -.004, 10), ell(.98, .094, .098, x * .95, 0, 10)], TROUSER, lines=(0,))
        p.loft([ell(.09, .047, .056, x * 1.05, .018, 10), ell(.22, .054, .06, x * 1.04, .018, 10), ell(.36, .068, .072, x * 1.02, .008, 10), ell(.405, .074, .079, x * 1.02, .004, 10)], BOOT, ring_lines=('end',), lines=(5,))
        for z in (.15, .24, .33):
            with p.push(at(x * 1.04, .012, z)):
                p.cyl(.064 + z * .03, .064 + z * .03, .018, 10, LEATHER, mat='Ink', caps=False)
        p.weight = lambda q, nn=nn: {'foot' + nn: 1}
        sole = [(-.038, .075), (.038, .075), (.048, -.06), (.040, -.15), (0, -.185), (-.040, -.15), (-.048, -.06)]
        with p.push(at(x * 1.06, 0, 0) @ rot(s * 6)):
            o = lambda k, z, f=0: [(a * k, b * k + f, z) for a, b in sole][::-1]
            o = lambda k, z, f=0: [(a * k, b * k + f, z) for a, b in (sole[1], sole[0], sole[6], sole[5], sole[4], sole[3], sole[2])]
            p.loft([o(1.06, 0), o(1.06, .028)], (.05, .045, .045), ring_lines=('end',), cap0=True)
            p.loft([o(1.0, .028), o(.98, .06), [(a * .95, b * (.9 if b < 0 else 1) + .004, .095 if b < -.1 else .13) for a, b, _ in o(1, 0)]], BOOT, cap1=True, ring_lines=(1,))


def arms(p, COAT, COAT2, LEATHER):
    # ---- arms
    for s, nn in ((1, 'L'), (-1, 'R')):
        def wa(q, nn=nn):
            if q.z > 1.26:
                k = lerp(1.50, 1.40, q.z)
                return {'chest': 1 - k + .001, 'arm' + nn: k}
            if q.z > 1.14:
                t = lerp(1.26, 1.14, q.z)
                return {'arm' + nn: 1 - t, 'fore' + nn: t}
            return {'fore' + nn: 1}
        p.weight = wa
        pts = [(.272, -.032, .93, .056), (.262, -.018, 1.03, .052), (.250, .0, 1.12, .060), (.240, .008, 1.20, .052), (.218, .005, 1.32, .068), (.194, 0, 1.43, .080), (.15, 0, 1.505, .052)]
        p.loft([ell(z, r, r * 1.08, s * x, y, 10) for x, y, z, r in pts], COAT, mat='Cloth', lines=(5,), ring_lines=('start',))
        with p.push(at(s * .269, -.029, .935)):        # turned-back cuff
            p.cyl(.066, .061, .075, 10, COAT2, mat='Ink', caps=True)
        p.weight = only('hand' + nn)
        hx, hy = s * .274, -.036
        p.loft([ell(.845, .020, .040, hx, hy - .010, 8), ell(.885, .025, .043, hx, hy - .006, 8), ell(.94, .024, .032, hx, hy, 8)], LEATHER, cap0=True, lines=(0, 4))
        for f in range(4):
            y = hy - .042 + f * .021
            L = (.060, .076, .080, .066)[f]
            p.weight = only('curl' + nn)
            p.beam((hx, y, .855), (hx - s * .012, y - .006, .855 - L * .6), .017, .019, LEATHER)
            p.weight = only('curl2' + nn)
            p.beam((hx - s * .012, y - .006, .857 - L * .6), (hx - s * .030, y - .008, .855 - L * 1.05), .015, .017, LEATHER)
        p.weight = only('hand' + nn)
        p.beam((hx - s * .004, hy - .042, .905), (hx - s * .022, hy - .075, .855), .019, .02, LEATHER)


ARM_REST = {'armL': (4, -7, 0), 'armR': (4, 7, 0), 'foreL': (-16, 0, 0), 'foreR': (-16, 0, 0)}


def add(d, k, v):
    a = d.get(k, (0, 0, 0))
    d[k] = tuple(i + j for i, j in zip(a, v))


def gait(t, A, knee, lift, lean, armA, elbow, bob, flare, drop):
    d = {}
    ph = TAU * t
    for n, o, s in (('L', 0, 1), ('R', math.pi, -1)):
        a = ph + o
        th = -A * S(a)                       # forward when sin > 0
        swing = max(0, math.cos(a))          # leg travelling forward
        late = max(0, -math.cos(a))
        kn = 6 + knee * swing ** 1.4 * (1 - .35 * max(0, S(a))) + 9 * late * max(0, S(a) + .3)
        d['thigh' + n] = (th - lift * swing, -s * 1.5, 0)
        d['shin' + n] = (kn, 0, 0)
        d['foot' + n] = (-(th - lift * swing) * .55 - kn * .45 + (20 * max(0, -S(a)) * (1 if swing > 0 else .7)), 0, 0)
        d['arm' + n] = (armA * S(a) + 4, -s * 8, 0)
        d['fore' + n] = (-elbow - max(0, -S(a)) * elbow * .5, 0, 0)
        d['hand' + n] = (-6, 0, 0)
        d['side' + n] = (min(0, th * .62) + (4 if th > 0 else 0), -s * (flare * .35 + 2 * S(2 * ph)), 0)
        d['side2' + n] = (max(-2, -th * .35) + flare * .3, 0, 0)
        d['tail' + n] = (flare + 5 * S(2 * ph + .6) + max(0, th) * .35, 0, 0)
        d['tail2' + n] = (flare * .45 + 9 * S(2 * ph - .6), 0, 3 * S(ph))
        d['scarf' + n] = (flare * 1.3 + 10 * S(2 * ph - .9 + s * .5), 0, 9 * S(ph + s))
    d['hips'] = (lean * .35, 2.2 * S(ph), -7 * S(ph))
    d['spine'] = (lean * .4, -1.5 * S(ph), 6 * S(ph))
    d['chest'] = (lean * .4, -1 * S(ph), 7 * S(ph))
    d['neck'] = (-lean * .4, 0, -3 * S(ph))
    d['head'] = (-lean * .5, 0, -3 * S(ph))
    return d, (0, 0, -drop + bob * math.cos(2 * ph))


