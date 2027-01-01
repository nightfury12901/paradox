"""Builds, rigs and animates Elias Veyne. blender -b -P tools/blender/elias.py
He faces -Y here; his left is +X."""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ink_kit import *
from mathutils import Quaternion

COAT, COAT2, LINING = (.17, .165, .18), (.215, .205, .215), (.20, .075, .06)
LEATHER, BRASS, SKIN = (.20, .135, .085), (.50, .36, .17), (.55, .47, .41)
HAIR, BOOT, TROUSER, SCARF = (.085, .075, .08), (.10, .08, .07), (.13, .125, .14), (.42, .13, .09)

reset()
BONES = {  # name: (head, tail, parent)
    'root': ((0, 0, 0), (0, 0, .2), None),
    'hips': ((0, 0, .98), (0, 0, 1.10), 'root'),
    'spine': ((0, 0, 1.10), (0, 0, 1.30), 'hips'),
    'chest': ((0, 0, 1.30), (0, 0, 1.53), 'spine'),
    'neck': ((0, 0, 1.53), (0, -.01, 1.62), 'chest'),
    'head': ((0, -.01, 1.62), (0, -.01, 1.86), 'neck'),
    'core': ((0, .17, 1.34), (0, .30, 1.34), 'chest'),
    'core_ring': ((0, .20, 1.34), (0, .30, 1.34), 'core'),
    'core_hand': ((0, .22, 1.34), (0, .30, 1.34), 'core'),
}
for s, n in ((1, 'L'), (-1, 'R')):
    BONES.update({
        'arm' + n: ((s * .17, 0, 1.47), (s * .24, .01, 1.20), 'chest'),
        'fore' + n: ((s * .24, .01, 1.20), (s * .27, -.03, .94), 'arm' + n),
        'hand' + n: ((s * .27, -.03, .94), (s * .275, -.05, .80), 'fore' + n),
        'thigh' + n: ((s * .09, 0, .96), (s * .10, -.01, .52), 'hips'),
        'shin' + n: ((s * .10, -.01, .52), (s * .10, .02, .10), 'thigh' + n),
        'foot' + n: ((s * .10, .02, .10), (s * .11, -.14, .02), 'shin' + n),
        'tail' + n: ((s * .09, .13, .98), (s * .12, .17, .68), 'hips'),
        'tail2' + n: ((s * .12, .17, .68), (s * .13, .19, .40), 'tail' + n),
        'side' + n: ((s * .17, -.02, .98), (s * .22, -.04, .68), 'hips'),
        'side2' + n: ((s * .22, -.04, .68), (s * .24, -.05, .42), 'side' + n),
        'scarf' + n: ((s * .05, .13, 1.53), (s * .09, .24, 1.28), 'chest'),
    })

arm_data = bpy.data.armatures.new('Rig')
rig = bpy.data.objects.new('Elias', arm_data)
bpy.context.scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='EDIT')
for n, (h, t, par) in BONES.items():
    b = arm_data.edit_bones.new(n)
    b.head, b.tail = h, t
    if par:
        b.parent = arm_data.edit_bones[par]
bpy.ops.object.mode_set(mode='OBJECT')

p = Part('Body', 0, 3)
rng = random.Random(4)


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

# ---- coat body, drawn with a front seam and a back seam
p.weight = w_torso
p.loft([ell(.98, .165, .125), ell(1.08, .145, .112), ell(1.20, .155, .118), ell(1.34, .185, .13), ell(1.44, .195, .122),
        ell(1.505, .15, .095), ell(1.545, .085, .075)], COAT, mat='Cloth', lines=(0, 9), cap1=True)
# belt
p.loft([ell(1.045, .158, .124), ell(1.085, .156, .122)], LEATHER, ring_lines=('start', 'end'))
with p.push(at(0, -.126, 1.065)):
    p.ring(.02, .036, -.012, .004, 4, BRASS)
# buttons
for z in (1.14, 1.21, 1.28, 1.35):
    for x in (-.045, .045):
        with p.push(at(x, -.117 - (z - 1.14) * .05, z)):
            p.disc(.011, 0, 6, BRASS, 'Ink')
# ---- skirt: open at the front, ragged hem, red lining
p.weight = w_skirt
n = 26
g = .20
rings = []
for z, rx, ry, cy in ((.34, .30, .28, .025), (.56, .262, .238, .015), (.72, .232, .20, .01), (.88, .20, .158, .005), (1.02, .164, .124, 0)):
    gg = g * (1 + (1.02 - z) * 1.1)
    r = ell(z, rx, ry, 0, cy, n, -math.pi / 2 + gg, 1.5 * math.pi - gg)
    if z < .6:      # folds and tatters
        k = 1 if z < .5 else .5
        r = [(x * (1 + .05 * k * math.sin(i * 2.1)), y * (1 + .05 * k * math.sin(i * 2.1)), zz + (k > .9) * rng.choice([0, .0, .03, -.05, .07, -.02])) for i, (x, y, zz) in enumerate(r)]
    rings.append(r)
p.loft(rings, COAT, mat='Cloth', closed=False, lines=(5, 13, 20), ring_lines=('start',))
inner = [[(x * .955, y * .955, z + .004) for x, y, z in r] for r in rings]
p.loft(inner, LINING, mat='Cloth', closed=False, flip=True, ring_lines=('start',))
# ---- short mantle over the shoulders
p.weight = lambda q: {'chest': 1.0, 'armL': .55 * lerp(.13, .26, q.x), 'armR': .55 * lerp(.13, .26, -q.x)}
r0 = ell(1.315, .262, .172, 0, .012, 24)
r0 = [(x, y, z + (abs(x) * .05) + rng.choice([0, .012, -.02, .025])) for x, y, z in r0]
p.loft([r0, ell(1.40, .248, .158, 0, .01, 24), ell(1.475, .205, .128, 0, .005, 24), ell(1.53, .125, .098, 0, 0, 24), ell(1.56, .085, .08, 0, 0, 24)], COAT2, mat='Cloth', ring_lines=('start',), lines=(0, 12, 6, 18))
# ---- raised collar, open at the front
p.weight = only('chest')
c0, c1 = ell(1.535, .092, .086, 0, .004, 16, -math.pi / 2 + .45, 1.5 * math.pi - .45), ell(1.645, .118, .112, 0, .016, 16, -math.pi / 2 + .62, 1.5 * math.pi - .62)
p.loft([c0, c1], COAT2, mat='Cloth', closed=False, ring_lines=('start', 'end'))
p.loft([[(x * .93, y * .93, z) for x, y, z in c0], [(x * .93, y * .93, z) for x, y, z in c1]], LINING, mat='Cloth', closed=False, flip=True, ring_lines=('end',))
# ---- scarf
p.loft([ell(1.535, .078, .074, 0, -.008, 14), ell(1.565, .092, .09, 0, -.012, 14), ell(1.605, .088, .088, 0, -.014, 14), ell(1.635, .07, .07, 0, -.012, 14)], SCARF, mat='Cloth', lines=(3, 8, 11), ring_lines=(2,))
for s, nn, L in ((1, 'L', .40), (-1, 'R', .30)):
    p.weight = lambda q, nn=nn: {'chest': 1 - lerp(1.52, 1.42, q.z), 'scarf' + nn: lerp(1.52, 1.42, q.z) + .001}
    for a, fl in ((0, False), (.008, True)):
        R = []
        for t in (1, .66, .33, 0):
            cx, cy, z = s * (.07 + t * .15), .10 + .085 * min(1, t * 1.6) + a, 1.56 - t * L
            w = .035 + .018 * t
            R.append([(cx + w, cy, z + (.03 if t == 1 else 0)), (cx, cy + .012, z), (cx - w, cy, z - (.03 if t == 1 else 0))])
        p.loft(R, SCARF, mat='Cloth', closed=False, ring_lines=('start',), flip=fl)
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
    p.loft([ell(.34, .056, .058, x, .005, 10), ell(.46, .062, .066, x, 0, 10), ell(.54, .064, .068, x, -.01, 10), ell(.70, .078, .082, x, 0, 10), ell(.98, .088, .092, x * .95, 0, 10)], TROUSER, lines=(0,))
    p.loft([ell(.09, .047, .056, x * 1.05, .018, 10), ell(.22, .054, .06, x * 1.04, .018, 10), ell(.36, .068, .072, x * 1.02, .008, 10), ell(.405, .074, .079, x * 1.02, .004, 10)], BOOT, ring_lines=('end',), lines=(5,))
    for z in (.15, .24, .33):
        with p.push(at(x * 1.04, .012, z)):
            p.cyl(.064 + z * .03, .064 + z * .03, .018, 10, LEATHER, mat='Ink', caps=False)
    p.weight = lambda q, nn=nn: {'foot' + nn: 1}
    sole = [(-.038, .075), (.038, .075), (.048, -.06), (.040, -.15), (0, -.185), (-.040, -.15), (-.048, -.06)]
    with p.push(at(x * 1.06, 0, 0) @ rot(s * 6)):
        o = lambda k, z, f=0: [(a * k, b * k + f, z) for a, b in sole][::-1]
        o = lambda k, z, f=0: [(a * k, b * k + f, z) for a, b in (sole[1], sole[0], sole[6], sole[5], sole[4], sole[3], sole[2])]
        p.loft([o(1.06, 0), o(1.06, .028)], DARKEST if False else (.05, .045, .045), ring_lines=('end',), cap0=True)
        p.loft([o(1.0, .028), o(.98, .06), [(a * .95, b * (.9 if b < 0 else 1) + .004, .095 if b < -.1 else .13) for a, b, _ in o(1, 0)]], BOOT, cap1=True, ring_lines=(1,))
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
    pts = [(.272, -.032, .93, .056), (.262, -.018, 1.03, .052), (.248, .0, 1.14, .050), (.238, .008, 1.22, .053), (.215, .005, 1.33, .060), (.185, 0, 1.43, .066), (.15, 0, 1.49, .05)]
    p.loft([ell(z, r, r * 1.08, s * x, y, 10) for x, y, z, r in pts], COAT, mat='Cloth', lines=(5,), ring_lines=('start',))
    with p.push(at(s * .269, -.029, .935)):        # turned-back cuff
        p.cyl(.066, .061, .075, 10, COAT2, mat='Ink', caps=True)
    p.weight = only('hand' + nn)
    hx, hy = s * .274, -.036
    p.loft([ell(.845, .020, .040, hx, hy - .010, 8), ell(.885, .025, .043, hx, hy - .006, 8), ell(.94, .024, .032, hx, hy, 8)], LEATHER, cap0=True, lines=(0, 4))
    for f in range(4):
        y = hy - .042 + f * .021
        L = (.060, .076, .080, .066)[f]
        p.beam((hx, y, .855), (hx - s * .012, y - .006, .855 - L * .6), .017, .019, LEATHER)
        p.beam((hx - s * .012, y - .006, .857 - L * .6), (hx - s * .030, y - .008, .855 - L * 1.05), .015, .017, LEATHER)
    p.beam((hx - s * .004, hy - .042, .905), (hx - s * .022, hy - .075, .855), .019, .02, LEATHER)
# ---- straps and pouches
p.weight = w_torso
for s in (1, -1):
    for a, b in (((s * .115, -.100, 1.50), (s * .105, -.131, 1.34)), ((s * .105, -.131, 1.34), (s * .10, -.118, 1.09))):
        p.beam(a, b, .032, .012, LEATHER, up=(0, 1, 0))
p.weight = lambda q: {'hips': .7, 'sideL': .3} if q.x > 0 else {'hips': .7, 'sideR': .3}
with p.push(at(.172, -.02, .93) @ rot(80)):
    p.box((0, 0, 0), (.13, .062, .12), LEATHER)
    p.box((0, -.006, .065), (.136, .064, .062), (.25, .17, .105))
    p.box((0, -.04, .065), (.022, .01, .03), BRASS)
with p.push(at(-.168, -.045, .955) @ rot(-68)):
    for i in range(3):
        p.box((-.05 + i * .05, 0, 0), (.040, .05, .088), LEATHER)
    p.beam((.03, -.035, .11), (.03, -.035, -.06), .016, .012, BRASS)        # a spanner
# ---- head
p.weight = only('head')
H = [(1.625, .034, .046, -.020), (1.650, .050, .066, -.020), (1.685, .064, .080, -.014), (1.725, .071, .086, -.008), (1.765, .073, .089, -.004), (1.805, .068, .085, 0), (1.838, .050, .064, .004), (1.852, .02, .03, .006)]
p.loft([ell(z, rx, ry, 0, cy, 16, pw=.92) for z, rx, ry, cy in H], SKIN, cap1=True)
p.weight = only('head')
p.poly([(-.011, -.094, 1.703), (.011, -.094, 1.703), (0, -.094, 1.755)], SKIN, mat='Ink') if False else None
nose = [(-.0125, -.091, 1.700), (.0125, -.091, 1.700), (0, -.117, 1.704), (0, -.093, 1.752)]
p.poly([nose[0], nose[2], nose[3]], tuple(c * .97 for c in SKIN), sharp=[False, True, False])
p.poly([nose[2], nose[1], nose[3]], tuple(c * .88 for c in SKIN), sharp=[False] * 3)
p.poly([nose[1], nose[2], nose[0]], tuple(c * .5 for c in SKIN), sharp=[False] * 3)
for s in (1, -1):
    q = [(s * .012, -.0955, 1.744), (s * .044, -.0830, 1.746), (s * .040, -.0850, 1.736), (s * .017, -.0960, 1.735)]
    e = [(s * .020, -.0965, 1.7435), (s * .034, -.0905, 1.7445), (s * .032, -.0915, 1.737), (s * .022, -.0965, 1.7365)]
    b = [(s * .010, -.0975, 1.759), (s * .050, -.0815, 1.768), (s * .048, -.0825, 1.760), (s * .012, -.0980, 1.752)]
    for quad, tone, mat in ((q, .05, 'Ink'), (e, (.85, .62, .28), 'Ink'), (b, HAIR, 'Ink')):
        quad = quad if s < 0 else quad[::-1]
        quad = [(x, y - (.0012 if tone == (.85, .62, .28) else 0), z) for x, y, z in quad]
        p.poly(quad, tone, sharp=[False] * 4, mat=mat)
    with p.push(at(s * .073, .004, 1.733)):
        p.box((0, 0, -.022), (.014, .032, .046), SKIN)
p.beam((-.018, -.0885, 1.672), (.016, -.0890, 1.673), .0035, .004, (.10, .06, .05), up=(0, 1, 0))      # mouth
# hair: a cap with swept blades over it
cap = [(1.735, .078, .070, .030), (1.775, .083, .090, .010), (1.815, .080, .094, .004), (1.850, .062, .074, .006), (1.874, .03, .036, .010)]
R = []
for z, rx, ry, cy in cap:
    R.append(ell(z, rx, ry, 0, cy, 16))
for i in (0, 1, 2, 14, 15):        # lift the hairline off the face
    x, y, z = R[0][i]
    R[0][i] = (x * .9, max(y, -.060) if i not in (0,) else -.060, 1.792)
    x, y, z = R[1][i]
    R[1][i] = (x, y, 1.802)
for i in range(4, 13):              # down to the nape behind
    x, y, z = R[0][i]
    R[0][i] = (x * .93, y * .96 + .012, 1.735 - .062 * math.sin((i - 4) / 8 * math.pi))
p.loft(R, HAIR, cap1=True)
for i in range(46):
    top = i >= 30
    a = rng.uniform(-.15, math.pi + .15) if not top else rng.uniform(-math.pi, math.pi)
    z = rng.uniform(1.70, 1.84) if not top else 1.848
    r = .080 if z < 1.82 else .050
    b = Vector((math.cos(a) * r, math.sin(a) * r * 1.12 + .008, z))
    L = rng.uniform(.045, .085)
    d = Vector((math.cos(a) * .42 + .10, math.sin(a) * .42 + (.45 if top else .05), -.9 if not top else rng.uniform(-.05, .3))).normalized()
    t = d.cross(Vector((math.cos(a), math.sin(a), .2))).normalized() * rng.uniform(.014, .024)
    o = Vector((math.cos(a), math.sin(a), .5)).normalized() * .012
    white = i in (31, 32)
    tone = (.62, .60, .58) if white else HAIR
    tip, mid = b + d * L + o * .4, b + d * L * .5 + o * 1.2
    p.poly([b - t, mid, tip], tone, mat='Cloth', sharp=[False, False, True])
    p.poly([mid, b + t, tip], tuple(c * 1.4 for c in tone), mat='Cloth', sharp=[False, True, False])
for i in range(7):                  # a fringe falling to one side
    x = -.055 + i * .018
    b = Vector((x, -.072 - .018 * math.cos(x * 20), 1.822))
    tip = b + Vector((.022, -.014, -.040 - .016 * (i % 3)))
    p.poly([b + Vector((-.013, 0, .004)), tip, b + Vector((.015, .002, .004))], HAIR if i != 1 else (.62, .60, .58), mat='Cloth', sharp=[True, True, False])
# the loupe he forgot he was wearing
with p.push(at(-.050, -.084, 1.828) @ rot(-20) @ rot(-22, 'X')):
    p.ring(.016, .025, -.026, .006, 12, BRASS)
    p.disc(.017, -.018, 12, .16, 'Ink')
# ---- the Chronos Core, carried on his back
p.weight = only('core')
with p.push(at(0, .165, 1.34) @ rot(180)):
    p.box((0, .0, -.10), (.17, .05, .22), LEATHER)
    p.ring(.118, .142, -.050, -.015, 24, BRASS, joints=2)
    p.ring(.0, .105, -.028, -.018, 20, (.07, .06, .06))
    for i in range(12):
        with p.push(rot(30 * i, 'Y')):
            p.box((0, -.032, .092), (.007 if i % 3 else .012, .006, .018), BRASS)
    for i in range(4):
        with p.push(rot(45 + 90 * i, 'Y')):
            p.box((0, -.033, .137), (.03, .045, .024), BRASS)
    p.weight = only('core_ring')
    p.gear(.088, 12, .012, tuple(c * .8 for c in BRASS), 3, hub=.3) if False else None
    with p.push(at(0, -.040, 0)):
        p.ring(.060, .072, -.006, .006, 20, BRASS)
        for i in range(10):
            with p.push(rot(36 * i, 'Y')):
                p.box((0, 0, .070), (.012, .010, .012), BRASS)
    p.weight = only('core_hand')
    with p.push(at(0, -.052, 0)):
        p.extrude([(-.005, .02), (.005, .02), (0, .094)], -.003, .003, (.75, .6, .35))
        p.extrude([(-.004, -.045), (.004, -.045), (.004, -.02), (-.004, -.02)], -.003, .003, (.75, .6, .35))
    p.weight = only('core')
    for z0, r0_, z1, r1_ in ((-.034, .0, 0, .026), (0, .026, .034, .0)):
        for i in range(6):
            a, b = math.tau * i / 6, math.tau * (i + 1) / 6
            P = lambda r, t, z: (math.cos(t) * r, -.058 + math.sin(t) * r * .7, z)
            f = [P(r0_, a, z0), P(r0_, b, z0), P(r1_, b, z1), P(r1_, a, z1)]
            f = f[1:] if r0_ == 0 else f[:3]
            p.poly(f, 1.0, sharp=[False] * 3, mat='Core')

body = p.build(parent=rig)
mod = body.modifiers.new('Rig', 'ARMATURE')
mod.object = rig

# ------------------------------------------------------------------ motion
REST = {b.name: b.matrix_local.to_3x3() for b in arm_data.bones}
for b in rig.pose.bones:
    b.rotation_mode = 'QUATERNION'
S = math.sin
TAU = math.tau


def R(x=0, y=0, z=0):
    return (Matrix.Rotation(math.radians(z), 3, 'Z') @ Matrix.Rotation(math.radians(y), 3, 'Y') @ Matrix.Rotation(math.radians(x), 3, 'X'))


def clip(name, frames, pose, step=2):
    """pose(t) -> ({bone: (x, y, z) degrees about body axes}, hip offset). Negative x swings a limb forward."""
    act = bpy.data.actions.new(name)
    rig.animation_data_create()
    rig.animation_data.action = act
    prev = {}
    for f in list(range(0, frames, step)) + [frames]:
        rots, off = pose(f / frames)
        for b in rig.pose.bones:
            m = REST[b.name]
            q = (m.inverted() @ R(*rots.get(b.name, (0, 0, 0))) @ m).to_quaternion()
            if b.name in prev and prev[b.name].dot(q) < 0:
                q.negate()
            prev[b.name] = q.copy()
            b.rotation_quaternion = q
            b.keyframe_insert('rotation_quaternion', frame=f, group=b.name)
        h = rig.pose.bones['hips']
        h.location = REST['hips'].inverted() @ Vector(off)
        h.keyframe_insert('location', frame=f, group='hips')
    act.use_fake_user = True


ARM_REST = {'armL': (4, -7, 0), 'armR': (4, 7, 0), 'foreL': (-16, 0, 0), 'foreR': (-16, 0, 0)}


def add(d, k, v):
    a = d.get(k, (0, 0, 0))
    d[k] = tuple(i + j for i, j in zip(a, v))


def idle(t):
    b = S(TAU * t)
    d = dict(ARM_REST)
    add(d, 'chest', (b * 1.1 + 2, 0, 0))
    add(d, 'neck', (-b * .8, 0, 0))
    add(d, 'head', (2 + b * .6, 0, S(TAU * t + 1) * 4))
    add(d, 'armL', (0, -b * .9, 0))
    add(d, 'armR', (0, b * .9, 0))
    d['hips'] = (0, S(TAU * t) * .8, 3)
    d['thighL'] = (-3, -3, 0); d['shinL'] = (5, 0, 0); d['footL'] = (-2, 0, 6)
    d['thighR'] = (2, 4, 0); d['shinR'] = (3, 0, 0); d['footR'] = (-4, 0, -6)
    for n, s in (('L', 1), ('R', -1)):
        d['tail' + n] = (S(TAU * t + .8) * 1.6, 0, 0)
        d['tail2' + n] = (S(TAU * t + .2) * 2.4, 0, 0)
        d['scarf' + n] = (3 + S(TAU * 2 * t + s) * 4, 0, S(TAU * t + s) * 5)
    return d, (0, 0, -.008 - .004 * b)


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


def shift(t):
    k = lerp(0, .22, t) * (1 - lerp(.72, 1, t))
    k = k * k * (3 - 2 * k)
    hit = math.exp(-((t - .30) / .09) ** 2)
    d = {kk: v for kk, v in ARM_REST.items()}
    for n, s in (('L', 1), ('R', -1)):
        add(d, 'arm' + n, (-26 * k, -s * (48 * k + 10 * hit), 0))
        add(d, 'fore' + n, (-38 * k, -s * 12 * k, 0))
        add(d, 'hand' + n, (22 * k, 0, 0))
        d['tail' + n] = (34 * hit + 12 * k, 0, 0)
        d['tail2' + n] = (26 * hit, 0, 0)
        d['side' + n] = (0, -s * 24 * hit, 0)
        d['scarf' + n] = (66 * hit + 14 * k, 0, 0)
        d['thigh' + n] = (-9 * k, -s * 3 * k, 0); d['shin' + n] = (16 * k, 0, 0); d['foot' + n] = (-7 * k, 0, 0)
    d['chest'] = (-10 * k, 0, 0); d['head'] = (-9 * k, 0, 0); d['spine'] = (-4 * k, 0, 0)
    turn = lerp(.08, .8, t)
    turn = turn * turn * (3 - 2 * turn)
    d['core_ring'] = (0, 360 * turn, 0) if False else (0, 0, 0)
    return d, (0, 0, -.018 * k)


def interact(t):
    k = lerp(0, .3, t) * (1 - lerp(.7, 1, t))
    k = k * k * (3 - 2 * k)
    d = dict(ARM_REST)
    add(d, 'armR', (-66 * k, -4 * k, 0)); add(d, 'foreR', (-16 * k, 0, 0)); add(d, 'handR', (-12 * k, 0, 0))
    add(d, 'armL', (-30 * k, 4 * k, 0)); add(d, 'foreL', (-44 * k, 0, 0))
    d['spine'] = (9 * k, 0, 0); d['chest'] = (9 * k, 0, 8 * k); d['head'] = (10 * k, 0, -5 * k)
    for n in 'LR':
        d['thigh' + n] = (-9 * k, 0, 0); d['shin' + n] = (15 * k, 0, 0); d['foot' + n] = (-6 * k, 0, 0)
        d['tail' + n] = (-6 * k, 0, 0)
    return d, (0, 0, -.02 * k)


def pull(t):
    k = lerp(0, .2, t) * (1 - lerp(.82, 1, t))
    h = lerp(.28, .66, t)
    h = h * h * (3 - 2 * h)
    d = dict(ARM_REST)
    for n, s in (('L', 1), ('R', -1)):
        add(d, 'arm' + n, ((-72 + 34 * h) * k, s * 9 * k, 0)); add(d, 'fore' + n, ((-12 - 30 * h) * k, 0, 0))
        d['tail' + n] = (8 * h * k, 0, 0)
    d['thighL'] = (-22 * k, 0, 0); d['shinL'] = (22 * k, 0, 0); d['thighR'] = (15 * k, 0, 0); d['shinR'] = (14 * k, 0, 0); d['footR'] = (-22 * k, 0, 0)
    d['spine'] = ((14 - 26 * h) * k, 0, 0); d['chest'] = ((8 - 12 * h) * k, 0, 0); d['head'] = (-4 * h * k, 0, 0)
    return d, (0, .05 * h * k, -.05 * k)


def fall(t):
    b = S(TAU * t)
    d = {}
    for n, s in (('L', 1), ('R', -1)):
        d['arm' + n] = (-20 + 9 * b * s, -s * 72, 0); d['fore' + n] = (-28, 0, 0)
        d['thigh' + n] = (-28 * (s > 0) + 10 * b * s, 0, 0); d['shin' + n] = (42, 0, 0)
        d['tail' + n] = (62 + 8 * b, 0, 0); d['tail2' + n] = (24 - 12 * b, 0, 0); d['side' + n] = (0, -s * 40, 0)
        d['scarf' + n] = (128 + 12 * b, 0, 0)
    d['spine'] = (8, 0, 0); d['head'] = (10, 0, 0)
    return d, (0, 0, 0)


clip('idle', 120, idle, 6)
clip('walk', 32, lambda t: gait(t, 25, 46, 7, 4, 19, 17, .014, 9, .030))
clip('run', 20, lambda t: gait(t, 40, 82, 20, 13, 40, 62, .030, 30, .055), 1)
clip('shift', 42, shift)
clip('interact', 36, interact)
clip('pull', 66, pull)
clip('fall', 20, fall)
rig.animation_data.action = None
export('characters/elias', anim=True)
