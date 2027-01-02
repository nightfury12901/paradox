"""The people and creatures of the regions: one skeleton, a costume each, nobody with a face.
blender -b -P tools/blender/figures.py -- quill | sentinel | archivist | keeper | diver | warden | enforcer | architect | hollow"""
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fight_clips import *
from fight_clips import S as Sn

BRASS, IRON, LEATHER, GOLDC = (.66, .47, .19), (.11, .11, .13), (.17, .11, .07), (.86, .62, .22)
P2 = math.pi / 2
mul = lambda c, k: tuple(v * k for v in c)


# ------------------------------------------------------------------ parts of costumes
def torso(p, col, k=1.0, lines=(0, 9), collar=True):
    p.weight = w_torso
    p.loft([ell(.98, .182 * k, .145 * k), ell(1.08, .166 * k, .132 * k), ell(1.20, .178 * k, .138 * k), ell(1.34, .208 * k, .148 * k), ell(1.44, .215 * k, .135 * k), ell(1.505, .165 * k, .105 * k), ell(1.56, .08, .075)], col, mat='Cloth', lines=lines, cap1=True)


def belt(p, col, z=1.06, k=1.0, h=.055):
    p.weight = w_torso
    p.loft([ell(z - h / 2, .184 * k, .150 * k), ell(z + h / 2, .180 * k, .147 * k)], col, ring_lines=('start', 'end'), mat='Cloth')


def skirt(p, col, lining, low=.30, wide=.315, gap=.16, folds=1.9, n=26, ragged=.05, lines=(6, 13, 20)):
    """Hangs from the belt. gap 0 closes it into a robe."""
    p.weight = w_skirt
    rings = []
    for t, cy in ((0, .02), (.33, .012), (.62, .01), (.84, .005), (1, 0)):
        z = low + (1.03 - low) * t
        rx = wide + (.182 - wide) * t ** .85
        ry = rx * .90
        gg = gap * (1 + (1.02 - z) * .8)
        r = ell(z, rx, ry, 0, cy, n, -P2 + gg, 1.5 * math.pi - gg) if gap else ell(z, rx, ry, 0, cy, n)
        k = .07 * (1 - t)
        rings.append([(x * (1 + k * math.sin(i * folds)), y * (1 + k * math.sin(i * folds)), zz + (ragged * max(0, math.sin(i * 2.7)) if t < .1 else 0)) for i, (x, y, zz) in enumerate(r)])
    p.loft(rings, col, mat='Cloth', closed=not gap, lines=lines, ring_lines=('start',))
    p.loft([[(x * .955, y * .955, z + .004) for x, y, z in r] for r in rings], lining, mat='Cloth', closed=not gap, flip=True, ring_lines=('start',))


def cape(p, low, wide, col, n=26, thick=.66, rise=.05, top=1.56):
    p.weight = lambda q: {'chest': 1.0, 'armL': .6 * lerp(.13, .27, q.x), 'armR': .6 * lerp(.13, .27, -q.x)}
    r0 = ell(low, wide, wide * thick, 0, .012, n)
    r0 = [(x * (1 + .04 * math.sin(i * 1.7)), y * (1 + .04 * math.sin(i * 1.7)), z + abs(x) * rise) for i, (x, y, z) in enumerate(r0)]
    p.loft([r0, ell(low + (1.53 - low) * .55, wide * .93, wide * .60, 0, .01, n), ell(1.50, .195, .130, 0, .003, n), ell(top, .09, .082, 0, 0, n)], col, mat='Cloth', ring_lines=('start',), lines=(0, n // 2))


def back_cloth(p, col, low=.35, wide=.26, lining=(.05, .05, .07)):
    """A cloak down the back only."""
    def w(q):
        d = lerp(1.35, .9, q.z)
        lo = lerp(.78, .5, q.z)
        L = .5 + .5 * max(-1, min(1, q.x / .12))
        return {'chest': 1 - d + .02, 'tailL': d * L * (1 - lo), 'tailR': d * (1 - L) * (1 - lo), 'tail2L': d * L * lo, 'tail2R': d * (1 - L) * lo}
    p.weight = w
    rings = []
    for t in (0, .25, .5, .75, 1):
        z = low + (1.50 - low) * t
        rx = wide + (.17 - wide) * t
        r = ell(z, rx * 1.25, .19 + .07 * (1 - t), 0, .02, 15, .12, math.pi - .12)
        rings.append([(x, y + .012 * math.sin(i * 2.1) * (1 - t) * 3, zz + (.05 * math.sin(i * 2.3) if t == 0 else 0)) for i, (x, y, zz) in enumerate(r)])
    p.loft(rings, col, mat='Cloth', closed=False, ring_lines=('start',), lines=(4, 10))
    p.loft([[(x * .97, y * .96, z) for x, y, z in r] for r in rings], lining, mat='Cloth', closed=False, flip=True)


def hood(p, col, inside=(.015, .015, .025), peak=.10, glow=None):
    """A cowl with nothing in it, or one light."""
    p.weight = only('head')
    def ring(z, r, d, face):
        return [(math.cos(a) * r, math.sin(a) * d + .02, z) for a in [(-P2 + face) + (math.tau - 2 * face) * i / 15 for i in range(16)]]
    rows = [ring(1.50, .150, .140, .30), ring(1.60, .135, .140, .52), ring(1.72, .132, .150, .58), ring(1.82, .112, .145, .42), ring(1.89, .060, .10, .2)]
    p.loft(rows, col, mat='Cloth', closed=False, ring_lines=('start',), lines=(7,))
    p.loft([[(x * .93, y * .93, z) for x, y, z in r] for r in rows], inside, mat='Cloth', closed=False, flip=True)
    p.loft([rows[-1], [(x * .3, .10 + peak, 1.90 + .01 * (i % 2)) for i, (x, y, z) in enumerate(rows[-1])]], col, mat='Cloth', closed=False)
    p.loft([ell(1.55, .08, .075, 0, .03, 12), ell(1.70, .10, .09, 0, .05, 12), ell(1.84, .07, .07, 0, .05, 12)], inside, mat='Cloth', cap1=True)
    if glow:
        for s in (-1, 1) if glow == 2 else (0,):
            with p.push(at(s * .038, -.065, 1.70)):
                p.disc(.014 if glow == 2 else .034, 0, 10, .95)


def mask(p, col=(.96, .92, .84), ink=(.05, .04, .06), z=1.70):
    """A plain oval, one line down it."""
    p.weight = only('head')
    r = [ell(z - .13, .030, .030, 0, -.055, 14), ell(z - .09, .062, .062, 0, -.05, 14), ell(z, .084, .086, 0, -.04, 14), ell(z + .08, .074, .078, 0, -.035, 14), ell(z + .13, .035, .04, 0, -.03, 14)]
    p.loft(r, col, mat='Cloth', cap0=True, cap1=True)
    p.box((0, -.128, z - .09), (.004, .004, .16), ink, mat='Cloth')
    for s in (-1, 1):
        p.box((s * .034, -.118, z + .012), (.036, .006, .006), ink, mat='Cloth')


def plates(p, cx, cz, r, col, rim, bone, side=1, n=3, y=0):
    """Lames on a shoulder."""
    p.weight = lambda q: {bone: .7, 'chest': .3}
    for i in range(n):
        with p.push(at(side * (cx + i * .018), y, cz - i * .055) @ rot(side * (14 + 16 * i), 'Y')):
            p.cyl(r * (1 - i * .10), r * .78 * (1 - i * .10), .07, 12, col, mat='Cloth', caps=True)
            p.cyl(r * 1.04 * (1 - i * .10), r * 1.02 * (1 - i * .10), .016, 12, rim, mat='Cloth', caps=False)


def start(name, seed):
    reset()
    return Rig(name), Part('Body', 0, seed)


def finish(rig, p, name, clips):
    b = p.build(parent=rig.ob)
    rig.bind(b)
    clips(rig)
    rig.ob.animation_data.action = None
    export('enemies/' + name if name not in ('quill', 'hollow', 'ferryman', 'seraphine') else 'characters/' + name, anim=True)


# ------------------------------------------------------------------ the fight every one of them shares
def foe(rig, still=None, light=False, two=False):
    c, k = rig.clip, rig.track
    A = lambda d, off=(0, 0, 0): bare(rig.angles(d, off))
    g0 = guard(rig)
    L = .72 if light else .95

    def post(t):
        b = Sn(TAU * t / 3.2)
        d = dict(still or {'armR': (-16, 10, 0), 'foreR': (-46, 0, 0), 'handR': (-18, 0, 0), 'armL': (8, -10, 0), 'foreL': (-24, 0, 0)})
        d.update(chest=(2 + b, 0, 0), head=(4, 0, 7 * Sn(TAU * t / 3.2)))
        return A(d)

    def walk(t, upper):
        return over(A(*gait(t, 21 if not light else 27, 42, 7, 6, 0, 0, .014, 0, .035)), upper)
    c('post', 3.2, post, True, 4)
    c('patrol', 1.1, lambda t: walk(t / 1.1, post(0)), True, 3)
    c('stalk', L, lambda t: walk(t / L, guard(rig, t, L)), True, 2)
    c('ready', 2.0, lambda t: guard(rig, t, 2.0), True, 4)
    steps(rig, lambda t, LL: guard(rig, t, LL), ('_', 'ready_b', 'ready_l', 'ready_r'), FIST)
    bpy.data.actions.remove(bpy.data.actions['_'])
    end = lambda f, t0, LL: (lambda t: f(t) if t < t0 else mix(f(t0), g0, smooth((t - t0) / (LL - t0))))
    c('swing1', 1.7, end(k([(0, H, 1), (.34, H, 6), (.58, H, 9.3), (.70, H, 11), (.80, H, 14.8), (1.1, H, 19)]), 1.1, 1.7))
    c('swing2', 1.5, k([(0, H, 19), (.24, B, 3), (.44, B, 6), (.52, B, 7), (.60, B, 9), (.76, B, 13), (.78, BR, 2), (1.5, BR, 30)]))
    lunge_low = A({'hips': (10, 0, 0), 'thighL': (-52, -5, 0), 'shinL': (50, 0, 0), 'footL': (-6, 0, 0), 'thighR': (24, 6, 0), 'shinR': (18, 0, 0), 'footR': (-28, 0, 0)}, (0, -.12, -.13))
    wide_low = A({'hips': (4, 0, 0), 'thighL': (-20, -14, 0), 'shinL': (30, 0, 0), 'thighR': (-20, 14, 0), 'shinR': (30, 0, 0)}, (0, 0, -.09))
    draw = over(wide_low, A({'spine': (-3, 0, -18), 'chest': (-4, 0, -34), 'head': (0, 0, 46), 'armR': (38, 24, 0), 'foreR': (-96, 0, 0), 'handR': (40, 0, 0), 'armL': (-70, 0, 0), 'foreL': (-20, 0, 0)}))
    stab = over(lunge_low, A({'spine': (9, 0, 14), 'chest': (10, 0, 26), 'head': (-10, 0, -34), 'armR': (-92, 6, 0), 'foreR': (-4, 0, 0), 'handR': (64, 0, 0), 'armL': (30, -26, 0), 'foreL': (-40, 0, 0)}))
    c('thrust', 1.35, through((0, g0), (.34, draw), (.58, draw), (.66, stab, .6), (.86, stab), (1.35, g0)))
    up = over(wide_low, A({'spine': (-10, 0, 0), 'chest': (-16, 0, 0), 'head': (-12, 0, 0), 'armR': (-168, 14, 0), 'foreR': (-34, 0, 0), 'handR': (-10, 0, 0), 'armL': (-160, -14, 0), 'foreL': (-46, 0, 0)}))
    down = over(lunge_low, A({'hips': (20, 0, 0), 'spine': (26, 0, 0), 'chest': (30, 0, 0), 'head': (-22, 0, 0), 'armR': (-62, 4, 0), 'foreR': (-6, 0, 0), 'handR': (30, 0, 0), 'armL': (-62, -2, 0), 'foreL': (-14, 0, 0)}))
    c('slam', 2.0, through((0, g0), (.50, up), (.88, up), (.96, down, .55), (1.40, down), (2.0, g0)))

    def spin(t):
        base = mix(g0, draw, smooth(t / .45)) if t < .45 else (draw if t < .6 else mix(stab, g0, smooth((t - 1.05) / .55)))
        turn = 360 * smooth((t - .55) / .42)
        M = Matrix.Rotation(math.radians(turn), 3, 'Z')
        return {n: M @ m for n, m in base[0].items()}, M @ base[1]
    c('spin', 1.6, spin)
    gather = over(wide_low, A({'spine': (12, 0, 0), 'chest': (14, 0, 0), 'head': (8, 0, 0), 'armL': (-38, 26, 0), 'foreL': (-112, 0, 0), 'armR': (-38, -26, 0), 'foreR': (-112, 0, 0)}))
    raised = over(wide_low, A({'spine': (-8, 0, 0), 'chest': (-14, 0, 0), 'head': (-18, 0, 0), 'armL': (-138, -44, 0), 'foreL': (-14, 0, 0), 'handL': (-20, 0, 0), 'armR': (-138, 44, 0), 'foreR': (-14, 0, 0), 'handR': (-20, 0, 0)}))
    c('cast', 1.9, through((0, g0), (.36, gather), (.72, raised), (1.25, raised), (1.9, g0)), False, 1, OPEN)
    fling = over(lunge_low, A({'spine': (8, 0, -14), 'chest': (10, 0, -28), 'head': (-8, 0, 36), 'armL': (-92, -10, 0), 'foreL': (-6, 0, 0), 'handL': (-50, 0, 0), 'armR': (22, 20, 0), 'foreR': (-40, 0, 0)}))
    back = over(wide_low, A({'spine': (-4, 0, 16), 'chest': (-6, 0, 30), 'head': (2, 0, -40), 'armL': (10, -62, 0), 'foreL': (-100, 0, 0), 'handL': (20, 0, 0), 'armR': (-40, 10, 0), 'foreR': (-50, 0, 0)}))
    c('throw', 1.2, through((0, g0), (.34, back), (.50, back), (.58, fling, .6), (.78, fling), (1.2, g0)), False, 1, (20, 78))
    c('step', .7, through((0, g0), (.26, gather), (.36, gather), (.7, g0)))
    c('roar', 2.3, through((0, g0), (.45, gather), (.80, raised, .6), (1.7, raised), (2.3, g0)), False, 1, OPEN)
    c('hit', .42, k([(0, 'Hit_Chest', 1), (.06, 'Hit_Chest', 3), (.42, 'Hit_Chest', 10)]))
    c('hit_b', .46, k([(0, 'Hit_Head', 0), (.07, 'Hit_Head', 4), (.46, 'Hit_Head', 13)]))
    kneel = rig.source('Fixing_Kneeling', 60, 0)
    c('open', 1.2, lambda t: over(kneel, A({'hips': (10, 0, 0), 'spine': (16, 2 * Sn(TAU * t / 1.2), 0), 'chest': (20, 3 * Sn(TAU * t / 1.2), 0), 'head': (26 + 4 * Sn(TAU * t / 1.2), 0, 0), 'armL': (-34, -10, 0), 'foreL': (-10, 0, 0), 'armR': (-34, 10, 0), 'foreR': (-10, 0, 0)})), True, 3)
    c('death', 1.7, k([(0, 'Death01', 20), (.55, 'Death01', 36), (1.7, 'Death01', 60)]))


# ------------------------------------------------------------------ A. Quill, clockmaker
def quill():
    rig, p = start('Quill', 41)
    shirt, apron, hide = (.52, .46, .36), (.30, .17, .09), (.22, .13, .08)
    torso(p, shirt, 1.06, lines=(0, 4, 13))
    p.weight = w_torso                                          # braces
    for s in (-1, 1):
        p.beam((s * .085, -.150, 1.06), (s * .085, -.125, 1.50), .028, .012, hide, mat='Cloth', up=(0, 1, 0))
        p.beam((s * .085, .150, 1.06), (s * .07, .120, 1.50), .028, .012, hide, mat='Cloth', up=(0, 1, 0))
    p.loft([[(x * 1.02, y * 1.02 - .012, z) for x, y, z in ell(zz, rx, ry, 0, 0, 9, -P2 - .95, -P2 + .95)] for zz, rx, ry in ((1.05, .190, .155), (1.20, .186, .150), (1.38, .170, .150))], apron, mat='Cloth', closed=False, ring_lines=('end',), lines=(0, 8))
    belt(p, hide, 1.05, 1.08, .06)
    legs(p, (.16, .15, .18), (.10, .07, .05), LEATHER)
    skirt(p, apron, hide, low=.07, wide=.30, gap=.0, ragged=.0, folds=1.1, lines=(0, 13))
    arms(p, shirt, mul(shirt, .7), (.46, .32, .22))
    for s, nn in ((1, 'L'), (-1, 'R')):                          # sleeves tied above the elbow
        p.weight = only('arm' + nn)
        with p.push(at(s * .225, .005, 1.28)):
            p.cyl(.071, .071, .025, 10, (.50, .14, .10), mat='Cloth', caps=False)
    p.weight = only('hips')
    for i, x in enumerate((-.12, -.05, .03, .10)):              # tools in the apron
        p.beam((x, -.198, .92), (x + .01, -.190, 1.06), .014, .012, (BRASS, IRON, (.5, .3, .15), BRASS)[i], mat='Cloth')
    # a bare-brass movement for a mask: plate, bridges, a balance that could turn; the loupe on its arm
    p.weight = only('head')
    p.loft([ell(1.55, .070, .075, 0, .0, 14), ell(1.64, .092, .100, 0, .01, 14), ell(1.74, .100, .110, 0, .015, 14), ell(1.83, .082, .092, 0, .02, 14), ell(1.875, .035, .04, 0, .02, 14)], (.30, .27, .26), mat='Cloth', cap1=True, lines=(3, 11))
    with p.push(at(0, -.098, 1.705)):
        p.ring(0, .088, -.014, .012, 20, BRASS, mat='Cloth')
        p.ring(.078, .094, -.022, .0, 20, GOLDC, mat='Cloth')
        with p.push(at(-.028, -.018, .030)):
            p.gear(.036, 12, .008, (.80, .60, .28), 4)
        with p.push(at(.030, -.020, -.020)):
            p.gear(.028, 10, .008, (.72, .36, .2), 3)
        with p.push(at(-.018, -.018, -.040)):
            p.gear(.022, 9, .008, GOLDC, 3)
        for x, z in ((.0, .06), (.055, .025), (-.06, -.02), (.02, -.065)):
            with p.push(at(x, -.018, z)):
                p.disc(.006, 0, 6, (.55, .10, .14), 'Cloth')
    with p.push(at(.036, -.128, 1.732)):                         # loupe
        p.ring(.020, .031, -.045, .004, 14, IRON, mat='Cloth'); p.disc(.021, -.040, 12, .9)
    p.beam((.036, -.13, 1.76), (.075, -.05, 1.83), .010, .010, IRON, mat='Cloth')
    with p.push(at(0, .0, 1.80)):                                # a cap with the brim turned up
        p.cyl(.112, .100, .035, 14, (.16, .20, .26), mat='Cloth', caps=False)
        with p.push(at(0, .01, .03)):
            p.cyl(.098, .055, .075, 14, (.19, .24, .31), mat='Cloth')
    for s in (-1, 1):                                           # white tufts behind
        p.beam((s * .095, .04, 1.66), (s * .125, .075, 1.58), .035, .04, (.82, .80, .74), mat='Cloth')

    def clips(rig):
        c = rig.clip
        A = lambda d, off=(0, 0, 0): bare(rig.angles(d, off))
        ease = A({'thighL': (-4, -5, 0), 'shinL': (8, 0, 0), 'thighR': (0, 5, 0)})

        def work(t):
            b, f = Sn(TAU * t / 3), Sn(TAU * t * 2 / 3)
            return over(ease, A({'hips': (3, 0, 0), 'spine': (14, 0, 0), 'chest': (16 + b, 0, 3 * b), 'head': (22 + 2 * f, 4, 0), 'armL': (-40, 6, 0), 'foreL': (-62 + 5 * f, 0, 0), 'handL': (-10, 0, 12 * f), 'armR': (-42 + 3 * f, -6, 0), 'foreR': (-62 - 6 * b, 0, 0), 'handR': (-10, 0, 14 * b)}))

        def talk(t):
            b, f = Sn(TAU * t / 4), Sn(TAU * t / 2)
            return over(ease, A({'spine': (3, 0, 4 * b), 'chest': (4 + b, 0, 5 * b), 'head': (4 + 3 * f, 5 * b, 6 * b), 'armL': (-26 + 6 * b, -14, 0), 'foreL': (-70 + 10 * f, 0, 0), 'handL': (-16, 0, -14), 'armR': (-12, 10, 0), 'foreR': (-54 - 6 * b, 0, 0), 'handR': (-10, 0, 0)}))
        tapd = over(ease, A({'spine': (12, 0, 0), 'chest': (12, 0, -6), 'head': (18, 0, 8), 'armR': (-44, -4, 0), 'foreR': (-44, 0, 0), 'handR': (30, 0, 0), 'armL': (-34, 4, 0), 'foreL': (-60, 0, 0)}))
        tapu = over(ease, A({'spine': (12, 0, 0), 'chest': (12, 0, -6), 'head': (18, 0, 8), 'armR': (-48, -4, 0), 'foreR': (-62, 0, 0), 'handR': (-16, 0, 0), 'armL': (-34, 4, 0), 'foreL': (-60, 0, 0)}))
        c('work', 3, work, True, 3, (40, 46)); c('talk', 4, talk, True, 4, (16, 30)); c('post', 4, talk, True, 4, (16, 30))
        c('tap', 1.4, through((0, talk(0)), (.3, tapu), (.42, tapd), (.54, tapu), (.66, tapd), (.9, tapd), (1.4, talk(0))), False, 1, (40, 40))
    finish(rig, p, 'quill', clips)


# ------------------------------------------------------------------ 1. the Clockwork Sentinel: a bell tower that got down
def sentinel():
    rig, p = start('Sentinel', 42)
    verd, dark, navy = (.20, .36, .33), (.10, .15, .17), (.12, .15, .27)
    torso(p, dark, 1.25)
    legs(p, dark, (.10, .09, .10), BRASS)
    for s, nn in ((1, 'L'), (-1, 'R')):                          # greaves like lamp posts
        p.weight = only('shin' + nn)
        with p.push(at(s * .10, .0, .10)):
            p.cyl(.100, .088, .38, 8, verd, mat='Cloth', smooth=False)
            with p.push(at(0, 0, .36)):
                p.cyl(.108, .108, .03, 8, BRASS, mat='Cloth')
        with p.push(at(s * .10, -.095, .50)):
            p.gear(.075, 10, .03, BRASS, 4)
        p.weight = only('thigh' + nn)
        with p.push(at(s * .10, -.005, .56)):
            p.cyl(.092, .125, .34, 8, mul(verd, .8), mat='Cloth', smooth=False)
    p.weight = w_torso                                          # a breastplate that is a clock
    p.loft([ell(1.02, .225, .185, 0, 0, 16), ell(1.18, .255, .205, 0, 0, 16), ell(1.36, .300, .230, 0, 0, 16), ell(1.50, .270, .200, 0, 0, 16), ell(1.56, .15, .13, 0, 0, 16)], verd, mat='Cloth', ring_lines=('start', 2, 'end'), lines=(0, 8), cap1=True)
    p.weight = only('chest')
    with p.push(at(0, -.235, 1.33) @ rot(-6, 'X')):
        p.disc(.150, -.012, 24, .95); p.ring(.145, .178, -.03, .02, 24, BRASS, mat='Cloth')
        for i in range(12):
            with p.push(rot(30 * i, 'Y')):
                p.box((0, -.016, .112), (.010, .006, .028), IRON, mat='Cloth')
        for a, LL, w in ((-48, .125, .014), (30, .085, .02)):
            with p.push(rot(a, 'Y')):
                p.box((0, -.022, -.02), (w, .006, LL), IRON, mat='Cloth')
    for s, nn in ((1, 'L'), (-1, 'R')):                          # gears on his shoulders
        p.weight = lambda q, nn=nn: {'arm' + nn: .55, 'chest': .45}
        with p.push(at(s * .300, 0, 1.50) @ rot(s * 24, 'Y') @ rot(90, 'X')):
            p.gear(.165, 14, .07, BRASS, 5)
        plates(p, .255, 1.47, .135, verd, BRASS, 'arm' + nn, s, 3)
    arms(p, dark, BRASS, IRON)
    for s, nn in ((1, 'L'), (-1, 'R')):
        p.weight = only('fore' + nn)
        with p.push(at(s * .266, -.018, .96)):
            p.cyl(.082, .070, .20, 8, verd, mat='Cloth', smooth=False)
    skirt(p, navy, (.05, .06, .10), low=.46, wide=.34, gap=.34, ragged=.0)
    belt(p, BRASS, 1.03, 1.28, .07)
    # his head is a bell, hung in a little gable
    p.weight = only('head')
    with p.push(at(0, 0, 1.58)):
        p.cyl(.135, .118, .05, 16, BRASS, mat='Cloth'); p.cyl(.118, .085, .15, 16, GOLDC, mat='Cloth', caps=False)
        with p.push(at(0, 0, .15)):
            p.cyl(.085, .030, .06, 16, GOLDC, mat='Cloth')
        p.ring(0, .02, -.01, .01, 8, IRON, mat='Cloth')
        for s in (-1, 1):
            p.box((s * .155, 0, -.02), (.035, .05, .30), verd, mat='Cloth')
            with p.push(at(s * .048, -.118, .085)):
                p.box((0, 0, 0), (.050, .012, .020), .95, mat='Glow')
        p.extrude([(-.20, .27), (.20, .27), (0, .46)], -.09, .09, mul(navy, 1.2), mat='Cloth')
        with p.push(at(0, 0, .45)):
            p.cyl(.012, .003, .16, 6, GOLDC, mat='Cloth')
    finish(rig, p, 'sentinel', lambda r: foe(r, two=True))
    # his pendulum
    reset()
    q = Part('Pendulum', 0, 8)
    q.box((0, 0, -.55), (.035, .03, 1.55), (.16, .15, .18), mat='Hull')
    with q.push(at(0, 0, 1.02)):
        q.ring(0, .20, -.045, .045, 28, BRASS, mat='Hull'); q.ring(.17, .225, -.06, .06, 28, GOLDC, mat='Hull')
        for i in range(12):
            with q.push(rot(30 * i, 'Y')):
                q.box((0, -.05, .10), (.014, .012, .055), IRON, mat='Hull')
    q.extrude([(-.05, 1.22), (.05, 1.22), (0, 1.46)], -.02, .02, (.46, .58, .80), mat='Hull')
    with q.push(at(0, 0, -.60)):
        q.cyl(.035, .01, .05, 8, BRASS, mat='Hull')
    q.build()
    export('weapons/pendulum_staff')


# ------------------------------------------------------------------ 2. the Forgotten City
PAPER, RED, PULP = (.84, .79, .68), (.56, .09, .11), (.66, .60, .50)


def slips(p, bones, z0, z1, r, n, rng, col=PAPER, length=.22):
    """Strips of paper pinned round something, each a little askew."""
    for i in range(n):
        a = rng.uniform(0, math.tau)
        z = rng.uniform(z0, z1)
        L = length * rng.uniform(.6, 1.2)
        with p.push(at(math.cos(a) * r, math.sin(a) * r * .85, z - L) @ rot(math.degrees(a) + 90) @ rot(rng.uniform(-9, 9), 'Y')):
            p.box((0, -.008, 0), (.055 * rng.uniform(.8, 1.4), .003, L), mul(col, rng.uniform(.85, 1.08)), mat='Cloth')
            for k in range(3):
                p.box((0, -.011, L * (.25 + .2 * k)), (.034, .001, .006), (.2, .16, .16), mat='Cloth')


def archivist():
    rig, p = start('Archivist', 43)
    rng = random.Random(5)
    torso(p, PULP, .96); legs(p, (.3, .27, .24), (.14, .11, .10), RED)
    skirt(p, PAPER, (.34, .29, .25), low=.10, wide=.33, gap=.0, folds=2.3, ragged=.09)
    p.weight = w_skirt; slips(p, None, .62, .92, .262, 15, rng)
    arms(p, PULP, PAPER, (.12, .09, .10))
    cape(p, 1.20, .30, PAPER); p.weight = only('chest'); slips(p, None, 1.30, 1.44, .272, 11, rng, length=.15)
    belt(p, RED, 1.05, 1.02, .085)
    p.weight = lambda q: {'sideL': lerp(1.0, .8, q.z), 'hips': 1 - lerp(1.0, .8, q.z) + .01}
    p.box((.11, -.185, .52), (.075, .006, .54), RED, mat='Cloth')
    hood(p, PULP, peak=.0)
    p.weight = only('head')                                      # a tall folded hat, like a closed book on end
    with p.push(at(0, .02, 1.80) @ rot(6, 'X')):
        for i, (w, h) in enumerate(((.20, .40), (.16, .46))):
            p.box((0, (i - .5) * .05, 0), (w, .034, h), (PAPER, RED)[i], mat='Cloth', taper=.72)
    with p.push(at(0, -.072, 1.70)):                             # where a face was: a blank label with a red seal
        p.box((0, 0, -.075), (.11, .004, .15), PAPER, mat='Cloth')
        with p.push(at(0, -.006, -.01)):
            p.ring(0, .026, -.004, .004, 12, RED, mat='Cloth')
    finish(rig, p, 'archivist', lambda r: foe(r, light=True))
    reset()                                                     # a pen as long as he is
    q = Part('Pen', 0, 9)
    q.beam((0, 0, -.62), (0, 0, .80), .026, .026, (.20, .12, .10), mat='Hull')
    with q.push(rot(90)):
        q.extrude([(-.018, .78), (.018, .78), (.040, .90), (0, 1.16), (-.040, .90)], -.007, .007, BRASS, mat='Hull')
        for i in range(8):
            for s in (-1, 1):
                q.extrude([(s * .012, -.55 + i * .06), (s * (.09 - i * .006), -.66 + i * .06), (s * .012, -.49 + i * .06)][::s], -.003, .003, PAPER, mat='Hull')
    q.build()
    export('weapons/long_pen')


def keeper():
    rig, p = start('Keeper', 44)
    rng = random.Random(9)
    torso(p, PAPER, 1.12); legs(p, (.3, .27, .24), (.14, .11, .10), RED)
    skirt(p, RED, (.20, .05, .06), low=.05, wide=.44, gap=.0, folds=1.9, ragged=.02)
    skirt(p, PAPER, (.34, .29, .25), low=.16, wide=.41, gap=.42, folds=2.1, ragged=.07)
    p.weight = w_skirt; slips(p, None, .55, .95, .30, 22, rng, length=.26)
    arms(p, PAPER, RED, (.12, .09, .10))
    for s, nn in ((1, 'L'), (-1, 'R')):                          # sleeves like open books
        p.weight = lambda q, nn=nn: {'fore' + nn: 1}
        p.loft([ell(.72, .105, .135, s * .29, -.02, 12), ell(.92, .085, .10, s * .272, -.02, 12), ell(1.12, .062, .066, s * .25, 0, 12)], PAPER, mat='Cloth', ring_lines=('start',), lines=(3, 9))
        p.loft([ell(.725, .098, .128, s * .29, -.02, 12), ell(1.10, .050, .055, s * .25, 0, 12)], RED, mat='Cloth', flip=True)
    cape(p, 1.10, .36, PAPER); cape(p, 1.26, .33, RED); cape(p, 1.38, .29, PAPER)
    belt(p, GOLDC, 1.05, 1.18, .05)
    p.weight = only('chest')                                     # behind him, a wheel of drawers: all the names he keeps
    with p.push(at(0, .24, 1.62)):
        p.ring(.36, .40, -.03, .03, 36, GOLDC, mat='Cloth'); p.ring(.60, .635, -.03, .03, 36, GOLDC, mat='Cloth')
        for i in range(18):
            with p.push(rot(20 * i, 'Y')):
                if i not in (4, 11, 15):
                    p.box((0, 0, .41), (.11, .10, .17), mul((.40, .24, .13), rng.uniform(.8, 1.2)), PLANK, mat='Cloth')
                    p.box((0, -.052, .46), (.060, .006, .045), PAPER, mat='Cloth')
                    with p.push(at(0, -.06, .545)):
                        p.ring(0, .010, -.008, .004, 6, GOLDC, mat='Cloth')
        for i in range(6):
            with p.push(rot(60 * i + 10, 'Y')):
                p.box((0, 0, 0), (.02, .03, .36), GOLDC, mat='Cloth')
    hood(p, PAPER, peak=.02, glow=1)
    p.weight = only('head')                                      # a candle crown, half of it out
    for i in range(7):
        a = math.radians(-60 + 20 * i) - P2
        x, y = math.cos(a) * .12, math.sin(a) * .12 + .04
        h = .07 + .03 * (i % 3)
        with p.push(at(x, y, 1.84)):
            p.cyl(.014, .012, h, 7, PAPER, mat='Cloth')
            if i % 2 == 0:
                with p.push(at(0, 0, h)):
                    p.cyl(.009, .001, .035, 6, .95, mat='Glow')
    finish(rig, p, 'keeper', lambda r: foe(r, still={'armR': (-20, 16, 0), 'foreR': (-60, 0, 0), 'handR': (-18, 0, 0), 'armL': (-34, 8, 0), 'foreL': (-74, 0, 0)}))
    reset()                                                     # a scythe cut from one great feather
    q = Part('Scythe', 0, 10)
    q.beam((0, 0, -.75), (0, 0, 1.02), .03, .03, (.20, .12, .10), mat='Hull')
    with q.push(rot(90)):
        pts = [(0, 1.02), (.26, 1.10), (.52, 1.05), (.76, .90), (.92, .70)]
        for i, (a, b) in enumerate(zip(pts, pts[1:])):
            wa, wb = .15 - i * .032, .15 - (i + 1) * .032
            q.extrude([(a[0], a[1] - wa), (b[0], b[1] - wb), b, a], -.007, .007, PAPER if i % 2 == 0 else mul(PAPER, .9), mat='Hull')
            q.extrude([(a[0], a[1] - wa - .016), (b[0], b[1] - wb - .016), (b[0], b[1] - wb), (a[0], a[1] - wa)], -.004, .004, RED, mat='Hull')
    with q.push(at(0, 0, 1.0)):
        q.ring(0, .05, -.03, .03, 12, GOLDC, mat='Hull')
    q.build()
    export('weapons/feather_scythe')


# ------------------------------------------------------------------ 3. the Drowned District
SEA, CANVAS, COPPER = (.07, .22, .24), (.38, .36, .26), (.62, .32, .16)


def helmet(p, col=COPPER, r=.155, z=1.70, ports=True):
    p.weight = only('head')
    with p.push(at(0, 0, z - r * 1.02)):
        p.cyl(r * 1.15, r * 1.08, .035, 16, mul(col, .8), mat='Cloth')
    rings = [ell(z + math.sin(a) * r, max(.01, math.cos(a) * r), max(.01, math.cos(a) * r), 0, 0, 16) for a in (-1.0, -.6, -.2, .2, .6, 1.0, 1.4)]
    p.loft(rings, col, mat='Cloth', cap1=True, ring_lines=(1, 4), lines=(0, 8))
    for a, s in ((-90, 1.0), (-15, .72), (195, .72)):
        with p.push(at(math.cos(math.radians(a)) * r * .93, math.sin(math.radians(a)) * r * .93, z + .01) @ rot(a + 90)):
            p.disc(.066 * s, -.016, 16, .95); p.ring(.062 * s, .084 * s, -.03, .02, 16, BRASS, mat='Cloth')
            for k in (-1, 0, 1):
                p.box((k * .035 * s, -.032, -.062 * s), (.007, .007, .124 * s), BRASS, mat='Cloth')
    with p.push(at(0, .05, z + r * .9)):
        p.cyl(.03, .025, .06, 8, BRASS, mat='Cloth')


def suit(p, k):
    torso(p, CANVAS, 1.16 * k, lines=(0, 4, 9, 13)); legs(p, CANVAS, (.12, .12, .13), BRASS)
    arms(p, CANVAS, mul(CANVAS, .7), (.10, .12, .13))
    for s, nn in ((1, 'L'), (-1, 'R')):
        for bone, x, y, z, r in (('thigh' + nn, s * .095, 0, .72, .100), ('thigh' + nn, s * .095, 0, .60, .090), ('arm' + nn, s * .222, .005, 1.30, .078), ('fore' + nn, s * .258, -.01, 1.06, .070)):
            p.weight = only(bone)
            with p.push(at(x, y, z)):
                p.cyl(r, r, .022, 10, mul(CANVAS, .62), mat='Cloth', caps=False)
        p.weight = only('foot' + nn)                             # lead boots
        p.box((s * .106, -.05, 0), (.135, .31, .10), (.20, .21, .24), mat='Cloth', taper=.86)
    p.weight = only('chest')                                     # corselet
    p.loft([ell(1.36, .25 * k, .19 * k, 0, 0, 16), ell(1.48, .225 * k, .175 * k, 0, 0, 16), ell(1.56, .145, .135, 0, 0, 16)], COPPER, mat='Cloth', ring_lines=('start', 'end'))
    for i in range(10):
        a = math.tau * i / 10
        with p.push(at(math.cos(a) * .238 * k, math.sin(a) * .183 * k, 1.42)):
            p.cyl(.014, .014, .018, 6, BRASS, mat='Cloth')
    belt(p, LEATHER, 1.05, 1.2 * k, .07)


def weed(p, rng, n, r, z0, z1, bone):
    p.weight = only(bone)
    for i in range(n):
        a = rng.uniform(0, math.tau)
        z = rng.uniform(z0, z1)
        L = rng.uniform(.12, .34)
        p.beam((math.cos(a) * r, math.sin(a) * r * .8, z), (math.cos(a) * r * 1.12, math.sin(a) * r * .9, z - L), .022, .006, (.10, rng.uniform(.26, .40), .20), mat='Cloth')


def diver():
    rig, p = start('Diver', 45)
    rng = random.Random(3)
    suit(p, 1.0); helmet(p)
    p.weight = only('chest')
    with p.push(at(0, .18, 1.14)):                               # air, for all the good it does
        p.cyl(.085, .085, .30, 10, mul(COPPER, .8), mat='Cloth')
    p.weight = lambda q: {'chest': lerp(1.2, 1.5, q.z) + .01, 'head': lerp(1.5, 1.75, q.z)}
    for a, b in (((.05, .24, 1.42), (.12, .22, 1.58)), ((.12, .22, 1.58), (.05, .10, 1.82))):
        p.beam(a, b, .03, .03, (.10, .10, .11), mat='Cloth')
    p.weight = only('chest')
    for s in (-1, 1):
        p.box((s * .09, -.205, 1.18), (.11, .05, .12), (.22, .23, .26), mat='Cloth')
    weed(p, rng, 10, .19, 1.0, 1.5, 'chest')
    finish(rig, p, 'diver', foe)
    reset()
    q = Part('Harpoon', 0, 11)
    q.beam((0, 0, -.70), (0, 0, .92), .032, .032, (.24, .20, .15), mat='Hull')
    with q.push(rot(90)):
        q.extrude([(-.020, .90), (.020, .90), (.010, 1.10), (0, 1.26), (-.010, 1.10)], -.012, .012, (.50, .56, .60), mat='Hull')
        for s in (-1, 1):
            q.extrude([(s * .012, 1.10), (s * .085, .94), (s * .012, 1.02)][::s], -.008, .008, (.50, .56, .60), mat='Hull')
    for z in (.1, .5, .8):
        with q.push(at(0, 0, z)):
            q.cyl(.026, .026, .05, 8, COPPER, mat='Hull')
    q.build()
    export('weapons/harpoon')


def warden():
    rig, p = start('Warden', 46)
    rng = random.Random(8)
    suit(p, 1.18); helmet(p, mul(COPPER, .9), .185, 1.72)
    skirt(p, SEA, (.03, .08, .10), low=.20, wide=.40, gap=.50, folds=2.7, ragged=.12)
    back_cloth(p, mul(SEA, 1.25), .12, .36)
    for s, nn in ((1, 'L'), (-1, 'R')):
        plates(p, .262, 1.48, .165, mul(COPPER, .85), BRASS, 'arm' + nn, s, 4)
    p.weight = only('chest')
    for i in range(26):                                         # barnacles, and a net that never came off
        a = rng.uniform(0, math.tau)
        z = rng.uniform(1.1, 1.52)
        with p.push(at(math.cos(a) * .262, math.sin(a) * .205, z) @ rot(math.degrees(a) - 90) @ rot(90, 'X')):
            r = rng.uniform(.014, .032)
            p.cyl(r, r * .5, r * 1.1, 6, (.74, .72, .64), mat='Cloth')
    for i in range(5):
        x = -.2 + .1 * i
        p.beam((x, -.225, 1.50), (x * .8 + .05, -.215, 1.08), .010, .008, (.46, .40, .28), mat='Cloth')
    p.weight = only('head')                                      # the lamp they followed down
    p.beam((0, .05, 1.88), (0, -.16, 2.06), .02, .02, IRON, mat='Cloth'); p.beam((0, -.16, 2.06), (0, -.24, 2.0), .016, .016, IRON, mat='Cloth')
    with p.push(at(0, -.24, 1.89)):
        p.cyl(.045, .05, .09, 8, .95, mat='Glow'); p.cyl(.055, .055, .014, 8, BRASS, mat='Cloth')
        with p.push(at(0, 0, .09)):
            p.cyl(.056, .015, .04, 8, BRASS, mat='Cloth')
    weed(p, rng, 26, .25, .95, 1.55, 'chest')
    finish(rig, p, 'warden', foe)
    reset()                                                     # an anchor
    q = Part('Anchor', 0, 12)
    iron = (.17, .22, .25)
    q.beam((0, 0, -.55), (0, 0, 1.20), .06, .05, iron, mat='Hull')
    q.beam((-.24, 0, .02), (.24, 0, .02), .05, .05, mul(iron, 1.3), mat='Hull')
    with q.push(at(0, 0, .80)):
        q.ring(.40, .47, -.04, .04, 20, iron, a0=math.pi * 1.06 - math.pi, a1=math.pi * .94, mat='Hull')
    with q.push(rot(0)):
        for s in (-1, 1):
            q.extrude([(s * .43, .76), (s * .56, .70), (s * .44, .96), (s * .33, .80)][::s], -.03, .03, mul(iron, 1.4), mat='Hull')
    with q.push(at(0, 0, -.62)):
        q.ring(.05, .08, -.02, .02, 14, COPPER, mat='Hull')
    q.build()
    export('weapons/anchor')


# ------------------------------------------------------------------ 4. the Hour That Has Not Been
GLASS, LINE, WHITE = (.07, .06, .12), (.80, .90, 1.0), (.90, .89, .92)


def enforcer():
    rig, p = start('Enforcer', 47)
    torso(p, GLASS, .94, lines=(0, 9)); legs(p, GLASS, (.05, .05, .08), (.20, .18, .30)); arms(p, GLASS, (.16, .14, .26), (.10, .09, .16))
    p.weight = only('chest')                                     # all of it straight lines
    p.extrude([(-.20, 1.44), (-.10, 1.16), (.10, 1.16), (.20, 1.44), (0, 1.52)], -.185, -.13, (.12, .10, .20), mat='Cloth')
    p.extrude([(-.012, 1.18), (.012, 1.18), (.012, 1.48), (-.012, 1.48)], -.192, -.18, .95, mat='Glow')
    for s, nn in ((1, 'L'), (-1, 'R')):
        p.weight = lambda q, nn=nn: {'arm' + nn: .6, 'chest': .4}
        with p.push(at(s * .235, 0, 1.49) @ rot(s * 22, 'Y')):
            p.box((0, 0, -.05), (.14, .18, .10), (.12, .10, .20), mat='Cloth', taper=.6)
            p.box((0, -.088, -.03), (.10, .01, .010), .95, mat='Glow')
        p.weight = only('thigh' + nn)
        p.box((s * .10, -.09, .58), (.10, .03, .26), (.12, .10, .20), mat='Cloth', taper=.8)
        p.weight = only('shin' + nn)
        p.box((s * .10, -.075, .14), (.10, .03, .30), (.12, .10, .20), mat='Cloth', taper=1.15); p.box((s * .10, -.093, .18), (.010, .008, .24), .95, mat='Glow')
    skirt(p, (.10, .09, .17), (.04, .04, .07), low=.42, wide=.26, gap=.55, folds=.0, ragged=0)
    belt(p, (.24, .22, .36), 1.05, .98, .04)
    p.weight = only('head')                                      # a prism for a head, with one bar of light across it
    with p.push(at(0, -.005, 1.57)):
        p.hexa([(-.075, -.05, 0), (0, -.095, 0), (.075, -.05, 0), (.075, .08, 0), (-.075, .08, 0)], [(-.10, -.06, .22), (0, -.13, .22), (.10, -.06, .22), (.10, .10, .22), (-.10, .10, .22)], (.11, .10, .18), mat='Cloth', bottom=True)
        p.hexa([(-.10, -.06, .22), (0, -.13, .22), (.10, -.06, .22), (.10, .10, .22), (-.10, .10, .22)], [(-.01, .02, .44), (0, .01, .44), (.01, .02, .44), (.01, .05, .44), (-.01, .05, .44)], (.15, .13, .24), mat='Cloth')
        for s in (-1, 1):
            p.poly([(0, -.122, .125), (s * .092, -.064, .135), (s * .092, -.064, .155), (0, -.126, .150)][::s], .95, mat='Glow')
    finish(rig, p, 'enforcer', lambda r: foe(r, light=True))
    reset()
    q = Part('Splinter', 0, 13)
    with q.push(rot(90)):
        q.extrude([(-.02, -.10), (.02, -.10), (.02, .14), (-.02, .14)], -.014, .014, (.20, .18, .30), mat='Hull')
        q.extrude([(-.035, .14), (.03, .14), (.055, .52), (0, 1.02), (-.018, .6)], -.008, .008, (.16, .14, .28), mat='Hull')
        q.extrude([(.03, .14), (.040, .14), (.066, .52), (0, 1.03), (.055, .52)], -.004, .004, .95, mat='Glow')
    q.build()
    export('weapons/splinter')


def coat_man(rig, p, coat, lining, glove, trouser, boot, edge, hooded, in_hood):
    """The cut of Elias's own coat."""
    torso(p, coat, 1.0); legs(p, trouser, boot, edge); arms(p, coat, edge, glove)
    skirt(p, coat, lining, low=.22, wide=.33, gap=.20, folds=1.7)
    cape(p, 1.30, .275, coat); belt(p, edge, 1.05, 1.02, .05)
    hood(p, hooded, in_hood)


def architect():
    rig, p = start('Architect', 48)
    coat_man(rig, p, WHITE, (.30, .28, .42), (.16, .14, .22), (.26, .25, .34), (.14, .13, .20), GOLDC, WHITE, (.02, .02, .04))
    p.weight = w_skirt
    for s in (-1, 1):                                            # gold down both edges of the coat
        p.beam((s * .07, -.262, .34), (s * .042, -.150, 1.0), .018, .010, GOLDC, mat='Cloth')
    back_cloth(p, WHITE, .10, .34, (.30, .28, .42))
    p.weight = only('chest')
    for i, a in enumerate(range(0, 360, 30)):                    # the Core, finished: a whole dial let into his chest
        with p.push(at(0, -.158, 1.34) @ rot(a, 'Y')):
            p.box((0, 0, .060), (.008, .012, .022), GOLDC, mat='Cloth')
    with p.push(at(0, -.150, 1.34)):
        p.disc(.050, -.012, 18, .95); p.ring(.048, .060, -.02, .01, 18, GOLDC, mat='Cloth')
    mask(p, (.97, .94, .88), (.30, .20, .50))
    for s, nn in ((1, 'L'), (-1, 'R')):
        plates(p, .215, 1.49, .10, WHITE, GOLDC, 'arm' + nn, s, 2)
    finish(rig, p, 'architect', lambda r: foe(r, light=True, still={'armR': (14, 8, 0), 'foreR': (-62, 0, 0), 'armL': (14, -8, 0), 'foreL': (-62, 0, 0)}))


def hollow():
    rig, p = start('Hollow', 49)
    d = (.045, .045, .07)
    coat_man(rig, p, d, (.01, .01, .02), (.02, .02, .03), (.03, .03, .05), (.02, .02, .03), (.10, .10, .15), d, (.0, .0, .005))
    p.weight = only('chest')                                     # an empty harness: where a Core was
    for a in (45, 135, 225, 315):
        with p.push(at(0, .16, 1.34) @ rot(a, 'Y')):
            p.box((0, 0, .05), (.02, .02, .10), (.16, .15, .22), mat='Cloth')
    with p.push(at(0, .165, 1.34)):
        p.ring(.060, .078, -.02, .02, 18, (.16, .15, .22), mat='Cloth')

    def clips(rig):
        A = lambda dd, off=(0, 0, 0): bare(rig.angles(dd, off))
        stand = lambda t: A({'chest': (4 + Sn(TAU * t / 6), 0, 0), 'head': (16, 0, 0), 'armL': (4, -6, 0), 'foreL': (-10, 0, 0), 'armR': (4, 6, 0), 'foreR': (-10, 0, 0)})
        reach = A({'chest': (8, 0, -8), 'head': (6, 0, 4), 'armR': (-78, 2, 0), 'foreR': (-14, 0, 0), 'handR': (-30, 0, 0), 'armL': (4, -6, 0), 'foreL': (-12, 0, 0)})
        rig.clip('post', 6, stand, True, 5, OPEN)
        rig.clip('walk', 1.5, lambda t: over(A(*gait(t / 1.5, 15, 28, 4, 3, 0, 0, .008, 0, .02)), stand(0)), True, 2, OPEN)
        rig.clip('reach', 2.0, through((0, stand(0)), (1.6, reach), (2.0, reach)), False, 2, OPEN)
    finish(rig, p, 'hollow', clips)


def ferryman():
    rig, p = start('Ferryman', 50)
    oil = (.26, .30, .22)
    torso(p, oil, 1.08); legs(p, (.12, .14, .14), (.08, .08, .08), COPPER); arms(p, oil, mul(oil, .7), (.10, .12, .13))
    skirt(p, oil, (.08, .10, .09), low=.14, wide=.36, gap=.0, folds=1.3, ragged=.03)
    cape(p, 1.14, .33, mul(oil, 1.15)); belt(p, LEATHER, 1.05, 1.12, .06)
    hood(p, oil, peak=.0)
    p.weight = only('head')                                      # a hat the rain runs off
    with p.push(at(0, .01, 1.80) @ rot(-5, 'X')):
        p.cyl(.30, .125, .05, 18, mul(oil, .8), mat='Cloth', caps=False); p.cyl(.125, .10, .11, 14, mul(oil, .9), mat='Cloth')
    for i in range(6):                                          # the bill for the last crossing, pinned to him
        p.weight = w_torso
        p.box((-.07 + .03 * i, -.172 - .01 * (i % 2), 1.20 - .02 * i), (.022, .004, .05), PAPER, mat='Cloth')
    finish(rig, p, 'ferryman', standing)


def seraphine():
    rig, p = start('Seraphine', 51)
    linen, blue = (.78, .76, .70), (.24, .36, .44)
    torso(p, linen, .86); legs(p, (.2, .2, .24), (.12, .1, .1), BRASS); arms(p, linen, mul(blue, 1.1), (.3, .24, .2))
    skirt(p, blue, (.12, .18, .22), low=.06, wide=.34, gap=.0, folds=2.1, ragged=.0)
    belt(p, LEATHER, 1.05, .9, .05); cape(p, 1.32, .235, blue)
    p.weight = only('head')
    p.loft([ell(1.55, .060, .065, 0, .0, 14), ell(1.64, .088, .100, 0, .015, 14), ell(1.74, .104, .118, 0, .025, 14), ell(1.83, .088, .100, 0, .03, 14), ell(1.885, .035, .04, 0, .03, 14)], (.20, .11, .07), mat='Cloth', cap1=True, lines=(3, 11))
    with p.push(at(0, .13, 1.80)):                               # hair put up with two pens
        p.cyl(.060, .035, .07, 10, (.20, .11, .07), mat='Cloth')
        p.beam((-.10, 0, .0), (.10, 0, .09), .010, .010, GOLDC, mat='Cloth'); p.beam((.10, 0, .0), (-.10, 0, .09), .010, .010, GOLDC, mat='Cloth')
    mask(p, (.93, .90, .84), (.24, .36, .44))
    finish(rig, p, 'seraphine', standing)


def standing(rig):
    A = lambda dd, off=(0, 0, 0): bare(rig.angles(dd, off))
    rest = lambda t: A({'chest': (2 + Sn(TAU * t / 5), 0, 0), 'head': (4, 0, 4 * Sn(TAU * t / 5)), 'armL': (-14, -5, 0), 'foreL': (-52, 0, 0), 'handL': (-8, 0, 20), 'armR': (-14, 5, 0), 'foreR': (-52, 0, 0), 'handR': (-8, 0, -20)})
    speak = lambda t: A({'chest': (3 + Sn(TAU * t / 4), 0, 4 * Sn(TAU * t / 4)), 'head': (3 + 3 * Sn(TAU * t / 2), 0, 5 * Sn(TAU * t / 4)), 'armL': (-24 + 6 * Sn(TAU * t / 4), -10, 0), 'foreL': (-66 + 9 * Sn(TAU * t / 2), 0, 0), 'handL': (-20, 0, -10), 'armR': (-14, 7, 0), 'foreR': (-54, 0, 0), 'handR': (-8, 0, 0)})
    rig.clip('post', 5, rest, True, 4, (16, 30)); rig.clip('talk', 4, speak, True, 4, (16, 30))


for n in sys.argv[sys.argv.index('--') + 1:]:
    globals()[n]()
