"""Clips for human shapes: casting for Elias, moving about, and the Watchman's fight.
Times follow COMBAT_DESIGN.md: startup, active, recovery."""
from body_kit import *

AR, B, BR, C = 'Sword_Regular_A_Rec', 'Sword_Regular_B', 'Sword_Regular_B_Rec', 'Sword_Regular_C'
H, G = 'Sword_Attack', 'Sword_Block'
OPEN, FIST = (14, 14), (20, 78)


def guard(rig, t=0, L=2.4):
    P, off = rig.source(G, 34)
    b = S(TAU * t / L)
    for n in ('chest', 'neck', 'head', 'armL', 'armR', 'foreL', 'foreR', 'handL', 'handR', 'blade'):
        P[n] = R(b * 1.3, 0, 0) @ P[n]
    return P, off + Vector((0, 0, -.02 - .006 * b))


def side_gait(t, way):
    """Stepping sideways: +1 to his left."""
    ph, d = TAU * t, {}
    for n, o in (('L', 0), ('R', math.pi)):
        a = ph + o
        lift = max(0, math.cos(a))
        d['thigh' + n] = (-8 - 16 * lift, -way * 15 * S(a), 0)
        d['shin' + n] = (14 + 32 * lift, 0, 0)
        d['foot' + n] = (-6 - 14 * lift, way * 9 * S(a), 0)
    d['hips'] = (4, way * 2 * S(ph), 0)
    return d, (0, 0, -.05 + .012 * math.cos(2 * ph))


def steps(rig, upper, names=('ready_f', 'ready_b', 'ready_l', 'ready_r'), curl=OPEN):
    for name, L, fn in zip(names, (.86, .9, .74, .74), (lambda t: gait(t, 21, 40, 8, 5, 0, 0, .012, 0, .05), lambda t: gait(1 - t, 17, 34, 8, 1, 0, 0, .012, 0, .05),
                                                        lambda t: side_gait(t, 1), lambda t: side_gait(t, -1))):
        rig.clip(name, L, lambda t, fn=fn, L=L: over(bare(rig.angles(*fn(t / L))), upper(t, L)), True, 2, curl)


def through(*keys):
    """Blends through (seconds, pose) pairs, quickly into each."""
    def pose(t):
        a = keys[0]
        for b in keys[1:]:
            if t <= b[0]:
                k = (t - a[0]) / (b[0] - a[0])
                return mix(a[1], b[1], smooth(k) if len(b) < 3 else min(1, k) ** b[2])
            a = b
        return keys[-1][1]
    return pose


def casting(rig):
    c = rig.clip

    def ready(t=0, L=2.4):
        """Hands low and open, as if resting on something that is not there."""
        b = S(TAU * t / L)
        up = rig.angles({'spine': (4, 0, 0), 'chest': (5 + b, 0, -8), 'head': (-5, 0, 8), 'armL': (-34 + 2 * b, -20, 0), 'foreL': (-48 - 3 * b, 0, 0), 'handL': (-16, 0, -16),
                         'armR': (-10 - 2 * b, 26, 0), 'foreR': (-58 + 3 * b, 0, 0), 'handR': (-18, 0, 16)})
        low = rig.source(G, 34)
        return over(low, bare(up))
    R0 = ready()
    c('ready', 2.4, ready, True, 4, OPEN)
    steps(rig, ready)

    def lunge(up, drop=.10, fwd=.10):
        """Front foot planted, weight behind the hand."""
        low = rig.angles({'hips': (8, 0, 0), 'thighL': (-46, -5, 0), 'shinL': (44, 0, 0), 'footL': (-6, 0, 0), 'thighR': (20, 6, 0), 'shinR': (18, 0, 0), 'footR': (-28, 0, 0)}, (0, -fwd, -drop))
        return over(bare(low), up)
    wind = lunge(bare(rig.angles({'spine': (-2, 0, 14), 'chest': (-4, 0, 26), 'head': (2, 0, -34), 'armL': (26, -34, 0), 'foreL': (-112, 0, 0), 'handL': (-20, 0, 0), 'armR': (-52, 10, 0), 'foreR': (-40, 0, 0), 'handR': (30, 0, 0)})), .05, -.02)
    thrust = lunge(bare(rig.angles({'spine': (8, 0, -12), 'chest': (10, 0, -24), 'head': (-10, 0, 30), 'armL': (-96, -4, 0), 'foreL': (-4, 0, 0), 'handL': (-62, 0, 0), 'armR': (34, 26, 0), 'foreR': (-34, 0, 0), 'handR': (10, 0, 0)})), .13, .16)
    past = lunge(bare(rig.angles({'spine': (9, 0, -14), 'chest': (11, 0, -27), 'head': (-10, 0, 33), 'armL': (-84, -14, 0), 'foreL': (-20, 0, 0), 'handL': (-40, 0, 0), 'armR': (38, 30, 0), 'foreR': (-36, 0, 0), 'handR': (10, 0, 0)})), .13, .16)
    one = through((0, R0), (.085, wind), (.135, thrust, .6), (.24, past), (.42, past), (.75, R0))
    c('cast1', .75, one, False, 1, OPEN)
    M0, MW, MT, MP = R0, mirror(wind), mirror(thrust), mirror(past)
    c('cast2', .75, through((0, M0), (.08, MW), (.125, MT, .6), (.23, MP), (.42, MP), (.75, R0)), False, 1, OPEN)
    gather = lunge(bare(rig.angles({'spine': (16, 0, 0), 'chest': (20, 0, 0), 'head': (-14, 0, 0), 'armL': (-44, 30, 0), 'foreL': (-112, 0, 0), 'handL': (-10, 0, 0), 'armR': (-44, -30, 0), 'foreR': (-112, 0, 0), 'handR': (-10, 0, 0)})), .17, -.04)
    burst = lunge(bare(rig.angles({'spine': (-4, 0, 0), 'chest': (-9, 0, 0), 'head': (0, 0, 0), 'armL': (-88, -30, 0), 'foreL': (-6, 0, 0), 'handL': (-58, 0, 0), 'armR': (-88, 30, 0), 'foreR': (-6, 0, 0), 'handR': (-58, 0, 0)})), .12, .18)
    wide = lunge(bare(rig.angles({'spine': (-5, 0, 0), 'chest': (-11, 0, 0), 'head': (2, 0, 0), 'armL': (-76, -58, 0), 'foreL': (-14, 0, 0), 'handL': (-46, 0, 0), 'armR': (-76, 58, 0), 'foreR': (-14, 0, 0), 'handR': (-46, 0, 0)})), .11, .18)
    c('cast3', 1.0, through((0, R0), (.12, gather), (.185, burst, .6), (.34, wide), (.55, wide), (1.0, R0)), False, 1, OPEN)
    sweep = rig.track([(0, H, 2), (.24, H, 9.3), (.34, H, 11), (.46, H, 15), (.70, H, 19)])
    c('heavy', 1.15, lambda t: sweep(t) if t < .7 else mix(sweep(.7), R0, smooth((t - .7) / .45)), False, 1, OPEN)
    c('counter', .9, through((0, R0), (.07, burst, .6), (.16, burst), (.30, gather), (.38, wide, .6), (.56, wide), (.9, R0)), False, 1, OPEN)
    raised = bare(rig.angles({'hips': (-4, 0, 0), 'spine': (-8, 0, 0), 'chest': (-12, 0, 0), 'head': (-22, 0, 0), 'armL': (-158, -26, 0), 'foreL': (-16, 0, 0), 'handL': (30, 0, 0), 'armR': (-158, 26, 0), 'foreR': (-16, 0, 0), 'handR': (30, 0, 0),
                              'thighL': (-10, -8, 0), 'shinL': (10, 0, 0), 'thighR': (6, 8, 0), 'shinR': (6, 0, 0)}, (0, 0, .0)))
    c('finisher', 1.5, through((0, R0), (.26, gather), (.52, raised), (.66, raised), (.76, rig.source(H, 15), .7), (1.02, rig.source(H, 19)), (1.5, R0)), False, 1, OPEN)
    c('hit', .38, rig.track([(0, 'Hit_Chest', 1), (.06, 'Hit_Chest', 3), (.38, 'Hit_Chest', 10)]), False, 1, OPEN)
    c('hit_b', .42, rig.track([(0, 'Hit_Head', 0), (.07, 'Hit_Head', 4), (.42, 'Hit_Head', 13)]), False, 1, OPEN)
    c('knockdown', .8, rig.track([(0, 'Hit_Knockback', 1), (.8, 'Hit_Knockback', 25)]), False, 1, OPEN)
    c('rise', 1.25, rig.track([(0, 'LayToIdle', 0), (1.25, 'LayToIdle', 46)]), False, 1, OPEN)

    def dash(way):
        """A skipped second: leaning into it, coat and sleeves left behind."""
        d = {'hips': (16 * way, 0, 0), 'spine': (12 * way, 0, 0), 'chest': (10 * way, 0, 0), 'head': (-20 * way, 0, 0)}
        for n, s in (('L', 1), ('R', -1)):
            d['thigh' + n] = ((-58 if s > 0 else 22) * way, -s * 5, 0); d['shin' + n] = (52 if s > 0 else 46, 0, 0)
            d['arm' + n] = (46 * way, -s * 30, 0); d['fore' + n] = (-26, 0, 0)
        return bare(rig.angles(d, (0, 0, -.12)))
    for name, way in (('blink', 1), ('blink_b', -1)):
        D = dash(way)
        c(name, .46, through((0, D), (.18, D), (.46, R0)), False, 1, OPEN)


def movement(rig):
    c, k = rig.clip, rig.track
    flat = (0, 0)
    c('jump', .34, k([(0, 'NinjaJump_Start', 1), (.10, 'NinjaJump_Start', 4), (.34, 'NinjaJump_Start', 14)], 0), False, 1, flat)
    c('air', 1.6, k([(0, 'Jump_Loop', 0), (1.6, 'Jump_Loop', 75)], 0), True, 3, flat)
    c('land', .5, k([(0, 'Jump_Land', 1), (.12, 'Jump_Land', 5), (.5, 'Jump_Land', 20)], 0), False, 1, flat)
    c('cast', .95, k([(0, 'Spell_Simple_Enter', 2), (.22, 'Spell_Simple_Enter', 16), (.32, 'Spell_Simple_Shoot', 4), (.55, 'Spell_Simple_Shoot', 14), (.95, 'Spell_Simple_Exit', 13)], 0), False, 1, flat)
    c('wake', 4.2, k([(0, 'LayToIdle', 0), (1.0, 'LayToIdle', 2), (2.6, 'LayToIdle', 20), (4.2, 'LayToIdle', 46)]), False, 2, flat)

    def lean(t, way):
        # Both hands on something heavy: +1 pushes, -1 walks back with it.
        b = S(2 * TAU * t)
        d, off = gait(t if way > 0 else 1 - t, 17, 36, 8, 0, 0, 0, .012, 0, .03)
        d['spine'] = (15 * way + 4, 0, 0); d['chest'] = (9 * way + b, 0, 0); d['head'] = (-12 * way, 0, 0)
        for n, s in (('L', 1), ('R', -1)):
            d['arm' + n] = (-84 - 10 * way, -s * 2, 0); d['fore' + n] = (-20 + 8 * way, 0, 0); d['hand' + n] = (-30, 0, 0)
        return bare(rig.angles(d, (off[0], off[1], off[2] - .05)))
    c('push', 1.15, lambda t: lean(t / 1.15, 1), True, 3, flat)
    c('drag', 1.25, lambda t: lean(t / 1.25, -1), True, 3, flat)
    c('brace', .5, lambda t: lean(0, .4), True, 6, flat)

    def hang(t, pull=0.0):
        b = S(TAU * t / 1.6) * 2.5 * (1 - pull)
        d = {'hips': (4 + b, 0, 0), 'spine': (-4, 0, 0), 'chest': (-5, 0, 0), 'head': (-22, 0, 0)}
        for n, s in (('L', 1), ('R', -1)):
            d['arm' + n] = (-176 + 118 * pull, -s * 7, 0); d['fore' + n] = (-8 - 78 * pull, 0, 0); d['hand' + n] = (-34, 0, 0)
            d['thigh' + n] = ((-22 if s > 0 else -4) - 44 * pull * (s > 0) + b * .6, -s * 3, 0); d['shin' + n] = ((34 if s > 0 else 16) + 46 * pull * (s > 0), 0, 0); d['foot' + n] = (18, 0, 0)
        return bare(rig.angles(d))
    c('hang', 1.6, hang, True, 4, (62, 62))
    knee, stand = rig.source('ClimbUp_1m', 9, 0), bare(rig.angles({}))
    c('climb', 1.05, lambda t: hang(0, smooth(t / .42)) if t < .42 else mix(hang(0, 1), knee, smooth((t - .42) / .26)) if t < .68 else mix(knee, stand, smooth((t - .68) / .37)), False, 1, (30, 30))


def watchman(rig):
    c, k = rig.clip, rig.track

    def limp(t):
        """The right leg is a stiff brace: it swings out from the hip and he drops onto it, once a second."""
        d, off = gait(t, 20, 40, 7, 6, 0, 0, .012, 0, .035)
        ph = TAU * t
        x, y, z = d['thighR']
        d['thighR'] = (x * .8, 9 * max(0, -math.cos(ph)), 0); d['shinR'] = (5, 0, 0); d['footR'] = (-x * .5, 0, 0)
        dip = max(0, S(ph + 2.4)) ** 2
        d['hips'] = (4, -7 * dip, -6 * S(ph)); d['spine'] = (3, 5 * dip, 4 * S(ph)); d['head'] = (-4 + 5 * dip, 5 * dip, 0)
        return d, off + Vector((0, 0, -.045 * dip)) if isinstance(off, Vector) else Vector(off) + Vector((-.02 * dip, 0, -.045 * dip))
    shoulder = {'armR': (-6, 16, 0), 'foreR': (-124, 0, 0), 'handR': (-28, 0, 0), 'armL': (10, -12, 0), 'foreL': (-26, 0, 0)}

    def post(t):
        b = S(TAU * t / 3.2)
        return bare(rig.angles(dict(shoulder, chest=(1 + b, 0, 0), head=(0, 3 * S(TAU * t / 3.2 + 1), 9 * S(TAU * t / 3.2)), thighR=(0, 6, 0), thighL=(-4, -4, 0), shinL=(6, 0, 0))))

    def patrol(t):
        d, off = limp(t / 1.0)
        return bare(rig.angles({**d, **shoulder, 'armL': (14 * S(TAU * t) + 4, -10, 0)}, off))
    c('post', 3.2, post, True, 4)
    c('patrol', 1.0, patrol, True, 2)
    c('stalk', .8, lambda t: over(bare(rig.angles(*limp(t / .8))), guard(rig, t, .8)), True, 2)
    c('ready', 2.0, lambda t: guard(rig, t, 2.0), True, 4)
    steps(rig, lambda t, L: guard(rig, t, L), ('_', 'ready_b', 'ready_l', 'ready_r'), FIST)
    bpy.data.actions.remove(bpy.data.actions['_'])
    g0 = guard(rig)
    end = lambda f, t0, L: (lambda t: f(t) if t < t0 else mix(f(t0), g0, smooth((t - t0) / (L - t0))))
    c('swing1', 1.7, end(k([(0, H, 1), (.34, H, 6), (.58, H, 9.3), (.70, H, 11), (.80, H, 14.8), (1.1, H, 19)]), 1.1, 1.7))
    c('swing2', 1.5, k([(0, H, 19), (.24, B, 3), (.44, B, 6), (.52, B, 7), (.60, B, 9), (.76, B, 13), (.78, BR, 2), (1.5, BR, 30)]))
    brow = bare(rig.angles({'chest': (-5, 0, 0), 'head': (-4, 0, 0), 'armR': (-62, 62, 0), 'foreR': (-118, 0, 0), 'handR': (0, 0, 0), 'armL': (4, -6, 0), 'foreL': (-6, 0, 0)}))
    c('salute', 2.7, through((0, post(0)), (.45, brow), (1.05, brow), (1.5, rig.source(H, 9.0)), (1.68, rig.source(H, 9.6)), (1.74, rig.source(H, 11.5), 1), (1.80, rig.source(H, 13.2), 1), (1.86, rig.source(H, 15), 1), (2.1, rig.source(H, 19)), (2.7, g0)))
    lean = over(g0, bare(rig.angles({'spine': (-12, 0, 0), 'chest': (-16, 0, 0), 'head': (-20, 0, 0), 'armL': (-20, -50, 0), 'foreL': (-60, 0, 0), 'armR': (-20, 50, 0), 'foreR': (-60, 0, 0)})))
    glare = over(g0, bare(rig.angles({'spine': (18, 0, 0), 'chest': (22, 0, 0), 'head': (8, 0, 0), 'armL': (40, -34, 0), 'foreL': (-30, 0, 0), 'armR': (40, 34, 0), 'foreR': (-30, 0, 0)})))
    c('flash', 1.7, through((0, g0), (.45, lean), (.80, lean), (.90, glare, .6), (1.25, glare), (1.7, g0)))
    blow = over(g0, bare(rig.angles({'chest': (-6, 0, 10), 'head': (-10, 0, 0), 'armL': (-92, 22, 0), 'foreL': (-112, 0, 0), 'handL': (-20, 0, 0), 'armR': (6, 12, 0), 'foreR': (-20, 0, 0)})))
    c('whistle', 1.9, through((0, g0), (.4, blow), (1.5, blow), (1.9, g0)), False, 1, (60, 78))
    hold = over(g0, bare(rig.angles({'chest': (8, 0, -14), 'head': (4, 0, 14), 'armL': (-84, 4, 0), 'foreL': (-10, 0, 0), 'handL': (10, 0, 0), 'armR': (-2, 14, 0), 'foreR': (-64, 0, 0)})))
    c('arrest', .5, through((0, g0), (.5, hold)), False, 1, (50, 78))
    c('hit', .38, k([(0, 'Hit_Chest', 1), (.06, 'Hit_Chest', 3), (.38, 'Hit_Chest', 10)]))
    c('hit_b', .42, k([(0, 'Hit_Head', 0), (.07, 'Hit_Head', 4), (.42, 'Hit_Head', 13)]))

    def slump(t):
        b = S(TAU * t / 1.2)
        low = rig.source('Fixing_Kneeling', 60, 0)
        return over(low, bare(rig.angles({'hips': (10, 0, 0), 'spine': (16, 2 * b, 0), 'chest': (20, 3 * b, 0), 'head': (26 + 4 * b, 8 * b, 0), 'armL': (-34, -10, 0), 'foreL': (-10 + 4 * b, 0, 0), 'armR': (-34, 10, 0), 'foreR': (-10 - 4 * b, 0, 0)})))
    c('open', 1.2, slump, True, 3)
    c('death', 1.7, k([(0, 'Death01', 20), (.55, 'Death01', 36), (1.7, 'Death01', 60)]))
