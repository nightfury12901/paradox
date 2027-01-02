"""Writes the first version of the scenes. After that, edit them in Godot; rerunning this overwrites them."""
import math, random, os
class Scene:
    def __init__(s): s.ext, s.sub, s.nodes, s.n = {}, [], [], 0
    def res(s, path, kind='PackedScene'):
        if path not in s.ext: s.ext[path] = (str(len(s.ext) + 1), kind)
        return 'ExtResource("%s")' % s.ext[path][0]
    def subres(s, kind, **kv):
        s.n += 1; i = 's%d' % s.n
        s.sub.append('[sub_resource type="%s" id="%s"]\n%s' % (kind, i, ''.join('%s = %s\n' % x for x in kv.items())))
        return 'SubResource("%s")' % i
    def node(s, name, parent='.', kind=None, inst=None, paths=(), **kv):
        h = '[node name="%s"' % name
        if kind: h += ' type="%s"' % kind
        if parent is not None: h += ' parent="%s"' % parent
        if paths: h += ' node_paths=PackedStringArray(%s)' % ', '.join('"%s"' % p for p in paths)
        if inst: h += ' instance=%s' % s.res(inst)
        s.nodes.append(h + ']\n' + ''.join('%s = %s\n' % (k.replace('__', '/'), v) for k, v in kv.items()))
        return name if parent in (None, '.') else parent + '/' + name
    def save(s, path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        out = '[gd_scene format=3]\n\n' + ''.join('[ext_resource type="%s" path="%s" id="%s"]\n' % (k, p, i) for p, (i, k) in s.ext.items())
        open(path, 'w', newline='\n').write(out + '\n' + '\n'.join(s.sub) + '\n' + '\n'.join(s.nodes))
def T(x=0, y=0, z=0, ry=0, rx=0, rz=0, s=1.0):
    a, b, c = (math.radians(v) for v in (rx, ry, rz))
    ca, sa, cb, sb, cc, sc = math.cos(a), math.sin(a), math.cos(b), math.sin(b), math.cos(c), math.sin(c)
    X = [[1, 0, 0], [0, ca, -sa], [0, sa, ca]]; Y = [[cb, 0, sb], [0, 1, 0], [-sb, 0, cb]]; Z = [[cc, -sc, 0], [sc, cc, 0], [0, 0, 1]]
    m = lambda p, q: [[sum(p[i][k] * q[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
    R = m(m(Y, X), Z)
    return 'Transform3D(%s)' % ', '.join('%.5g' % v for v in [R[i][j] * s for i in range(3) for j in range(3)] + [x, y, z])
E_, P_ = 'res://assets/environments/%s.glb', 'res://assets/props/%s.glb'
SC = lambda s, p: s.res('res://scripts/' + p + '.gd', 'Script')
PAST, PRESENT = 1, 2

from helps import HELP
def puzzle_node(s, name, res):
    marks = ', '.join('NodePath("../%s")' % p for _, p in HELP.get(res, []))
    s.node(name, '.', 'Node', paths=('marks',), script=SC(s, 'puzzles/puzzle'), definition=s.res('res://resources/puzzles/%s.tres' % res, 'Resource'), marks='[%s]' % marks)
# ---------------------------------------------------------------- the square
q = Scene()
q.node('ClockworkSquare', None, 'Node3D', paths=('puzzle', 'mechanism', 'clock', 'exit', 'gate', 'shop_door', 'shop_window'), script=SC(q, 'core/square'), id='&"square"', title='"THE CLOCKWORK SQUARE"',
       puzzle='NodePath("Puzzle")', mechanism='NodePath("Bridge/Mechanism")', clock='NodePath("ClockHands")', exit='NodePath("TowerDoorway")', gate='NodePath("GatePresent/Gate")', shop_door='NodePath("ShopPresent/GoIn")', shop_window='NodePath("ShopPresent/Window")')
q.node('Spawns', '.', 'Node3D')
q.node('start', 'Spawns', 'Marker3D', transform=T(1.5, .05, 21))
q.node('view', 'Spawns', 'Marker3D', transform=T(3, .05, 12))
q.node('tower', 'Spawns', 'Marker3D', transform=T(0, .1, -17.5, 180))
q.node('shop', 'Spawns', 'Marker3D', transform=T(18.2, .05, 20.05, 90))
TO = SC(q, 'timeline/temporal_object')
def era(name, flags, parent='.', needs=None, unless=None, tr=None):
    kv = dict(script=TO, exists_in=flags)
    if tr: kv['transform'] = tr
    if needs: kv['needs_fact'] = '&"%s"' % needs
    if unless: kv['unless_fact'] = '&"%s"' % unless
    return q.node(name, parent, 'Node3D', **kv)
def light(name, parent, tr, col, e, r, shadow=False):
    q.node(name, parent, 'OmniLight3D', transform=tr, light_color='Color(%s, 1)' % col, light_energy=e, omni_range=r, omni_attenuation=1.4, shadow_enabled='true' if shadow else 'false')
ball = q.subres('SphereShape3D', radius=.5)
def use(name, parent, tr, **kv):
    n = q.node(name, parent, 'Area3D', transform=tr, script=SC(q, 'interaction/interactable'), **{k: (v if k in ('acts_at', 'uses_up_item', 'echo_can_use', 'enabled') else ('&"%s"' if k in ('needs_item', 'needs_fact', 'unless_fact', 'gives_item', 'sets_fact', 'animation') else '"%s"') % v) for k, v in kv.items()})
    q.node('Shape', n, 'CollisionShape3D', shape=ball)
def person(name, parent, glb, rig, tr, lines, again=(), clip='post', talk='talk', other=(), other_after='', light_only=False, turns=True, reach=1.0, head=1.68, **kv):
    h = q.node(name, parent, 'Node3D', paths=('talk',), transform=tr, script=SC(q, 'core/person'), clip='&"%s"' % clip, talking='&"%s"' % talk, talk='NodePath("Talk")', light_only='true' if light_only else 'false', turns='true' if turns else 'false')
    q.node('Body', h, 'Node3D', transform=T(0, 0, 0, 180)); q.node('Model', h + '/Body', inst=glb)
    q.node('Face', h, 'Marker3D', transform=T(0, head, 0))
    arr = lambda ls: 'PackedStringArray(%s)' % ', '.join('"%s"' % l for l in ls)
    kw = {k: '&"%s"' % v if k in ('needs_fact', 'unless_fact', 'sets_fact') else '"%s"' % v for k, v in kv.items()}
    kw.setdefault('prompt', '"TALK"')
    t = q.node('Talk', h, 'Area3D', paths=('face',), transform=T(0, 1.0, -reach), script=SC(q, 'interaction/talk'), lines=arr(lines), again=arr(again), other_lines=arr(other), other_after='&"%s"' % other_after, face='NodePath("../Face")', animation='&"idle"', acts_at=.05, **kw)
    q.node('Shape', t, 'CollisionShape3D', shape=ball)
    if light_only:
        light('Shine', h, T(0, 1.3, -.3), '1, 0.74, 0.4', 1.0, 4)
    else:
        b = q.node('Stop', h, 'StaticBody3D'); q.node('Shape', b, 'CollisionShape3D', transform=T(0, .9, 0), shape=q.subres('CapsuleShape3D', radius=.28, height=1.8))
def pair(name, mod, tr, lit=None):
    for nm, f in (('past', PAST), ('present', PRESENT)):
        n = era(name + nm.capitalize(), f, tr=tr)
        q.node('Model', n, inst=mod % nm)
        if lit: light('Light', n, T(*lit[0]), lit[1], lit[2] * (1 if nm == 'past' else .8), lit[3])
pair('Ground', E_ % 'ground_%s', T())
pair('City', E_ % 'city_%s', T())
pair('Tower', E_ % 'tower_%s', T(0, 0, -27))
pair('Door', P_ % 'tower_door_%s', T(0, 1.0, -20.3))
pair('Piers', P_ % 'bridge_piers_%s', T())
HX = [('a', -27.5, -6.5, 90), ('b', -27.5, 5.5, 90), ('c', -28, 17, 90), ('a', -27.5, 28.5, 90), ('c', 28, 4, -90), ('b', 27.5, 15.5, -90), ('a', 27.5, 27, -90), ('b', -15, 40.5, 180), ('c', -3, 41, 180), ('a', 9, 40.5, 180), ('b', 20, 41, 180)]
for i, (k, x, z, r) in enumerate(HX):
    if z < 0: continue
    pair('House%d' % i, E_ % ('house_' + k + '_%s'), T(x, 0, z, r))
WARM = '1, 0.62, 0.28'
for i, (x, z, r) in enumerate([(-7.5, 3.2, 0), (11.4, 2.6, 180), (-9, 16.5, 20), (11.5, 18, 160)]):
    n = era('Lamp%dPast' % i, PAST, tr=T(x, 0, z, r)); q.node('Model', n, inst=P_ % 'lamp_past'); light('Light', n, T(1.15, 3.5, 0), WARM, 3.2, 8.5)
    n = era('Lamp%dPresent' % i, PRESENT, tr=T(x, 0, z, r))
    h = q.node('Hanging', n, 'Node3D', paths=('head', 'light', 'use'), script=SC(q, 'combat/hanging_lamp'), head='NodePath("Head")', light='NodePath("Head/Light")', use='NodePath("LetFall")', blow=q.res('res://resources/moves/lamp_fall.tres', 'Resource'))
    q.node('Post', h, inst=P_ % 'lamp_post'); q.node('Head', h, 'Node3D', transform=T(1.55, 3.185, 0, 0, 0, -7)); q.node('Model', h + '/Head', inst=P_ % 'lamp_head')
    light('Light', h + '/Head', T(0, .35, 0), WARM, 2.56, 8.5)
    use('LetFall', h, T(0, 1.2, 0), prompt='LET THE LAMP FALL', enabled='false', animation='cast', acts_at=.3)
for i, (x, z, r) in enumerate([(-15.5, 9.5, 20), (16.5, 11, 130), (15, 29, 60)]):
    pair('Tree%d' % i, P_ % 'tree_%s', T(x, 0, z, r))
pair('Bench', P_ % 'bench_%s', T(-10.5, 0, 6.2, 62))
for i, (x, z, r) in enumerate([(-22.6, 11.2, 90), (-22.6, 23, 90), (22.6, 9.7, -90), (22.6, 21.2, -90), (-9, 35, 180), (3.2, 35, 180), (14.6, 35, 180)]):
    q.node('Wall%d' % i, inst=P_ % 'wall', transform=T(x, 0, z, r))
q.node('Crates0', inst=P_ % 'crates', transform=T(14.2, 0, 3.4, 30))
q.node('Crates1', inst=P_ % 'crates', transform=T(-18.2, 0, 20, 100))
q.node('Crates2', inst=P_ % 'crates', transform=T(17.8, 0, 24, -75))
SPIN, ADR, GEAR = SC(q, 'core/spin'), SC(q, 'core/adrift'), P_ % 'gear_%s'
# machinery: turning in the past, straining in the present
for i, (sz, x, y, z, ry, v) in enumerate([('large', -1.25, 14.9, -20.55, 0, 16), ('medium', 1.55, 16.0, -20.55, 0, -26), ('medium', 1.5, 13.6, -20.5, 0, 26), ('giant', -11.5, 1.5, -21.5, 12, 5), ('giant', 12.5, 4.5, -25.5, -16, -5), ('giant', 20.5, -4, -13, -35, 4)]):
    for nm, f in (('Past', PAST), ('Present', PRESENT)):
        n = era('Gear%d%s' % (i, nm), f, tr=T(x, y, z, ry))
        g = q.node('Turning', n, 'Node3D', script=SPIN, degrees_per_second=v, stall='true' if nm == 'Present' else 'false')
        q.node('Model', g, inst=GEAR % sz)
light('GearGlow', era('ChamberPast', PAST), T(0, 14.6, -19.2), '1, 0.66, 0.3', 5, 7)
# clock hands
hands = q.node('ClockHands', '.', 'Node3D', paths=('hour_hand', 'minute_hand'), transform=T(0, 23, -20.62), script=SC(q, 'core/clock_hands'), hour_hand='NodePath("Hands/HourHand")', minute_hand='NodePath("Hands/MinuteHand")')
q.node('Hands', hands, inst=P_ % 'clock_hands')
light('DialLight', '.', T(0, 23, -17.5), '1, 0.66, 0.26', 7, 15)
light('DoorLight', '.', T(0, 3.4, -17.6), '1, 0.6, 0.3', 2.2, 8)
# what the Fracture left in the air
f = era('Fragments', PRESENT, tr=T(0, 0, -27))
for nm, x, y, z, rx, rz in (('SpireLow', .8, 44.5, 0, 4, -7), ('SpireMid', 3.6, 54.5, 1.5, -8, -19), ('SpireTop', 8.2, 63.5, 2, 6, -33), ('Corner', 9.8, 38.5, 7.5, 14, -24)):
    h = q.node(nm, f, 'Node3D', transform=T(x, y, z, 0, rx, rz), script=ADR, height=.5, turn=1.6)
    q.node('Model', h, inst='res://scenes/objects/%s.tscn' % nm.lower())
    frag = Scene(); frag.node(nm, None, 'Node3D', script=SC(frag, 'core/only_child'), keep='"%s"' % nm); frag.node('Parts', '.', inst=E_ % 'tower_fragments'); frag.save('scenes/objects/%s.tscn' % nm.lower())
rng = random.Random(12)
for i in range(15):
    a = rng.uniform(0, math.tau); r = rng.uniform(8.5, 15)
    h = q.node('Chunk%d' % i, f, 'Node3D', transform=T(math.cos(a) * r, rng.uniform(9, 52), math.sin(a) * r * .8 + 3, rng.uniform(0, 360), rng.uniform(-40, 40), rng.uniform(-40, 40), rng.uniform(.35, 1.0)), script=ADR, height=rng.uniform(.2, .7), turn=3.0)
    q.node('Model', h, inst=P_ % ('chunk_%d' % (i % 3)))
d = era('Ruin', PRESENT)
for i, (x, y, z, ry, rx, rz, s) in enumerate([(-14.5, 1.1, 14.5, 35, -68, 0, 1), ]):
    q.node('FallenGear', d, inst=P_ % 'gear_fallen', transform=T(x, y, z, ry, rx, rz, s))
for i, (x, z, r, s) in enumerate([(-20, 4.5, 20, 1.1), (19.5, 17, 70, 1.2), (-12.5, 27, 200, .9), (7, 30, 10, 1.1), (12.5, -19, 0, 1.2), (-12.6, -16, 90, .9), (20.3, 30.5, 40, 1.3)]):
    q.node('Rubble%d' % i, d, inst=P_ % 'rubble', transform=T(x, 0, z, r, s=s))
for i, (x, y, z, s) in enumerate([(-9, 5.5, -7, .8), (8, 3.5, -8, .7), (-13, 9, 2, .6), (14, 8, 5, .65), (5.5, 6.5, -13, .5)]):
    h = q.node('Near%d' % i, d, 'Node3D', transform=T(x, y, z, i * 77, 12, -9, s), script=ADR, height=.3, turn=4.0)
    q.node('Model', h, inst=P_ % ('chunk_%d' % (i % 3)))

# ------------------------------------------------------- the broken bridge
b = q.node('Bridge', '.', 'Node3D')
bp = era('BridgePast', PAST, b)
q.node('NearLeaf', bp, 'Node3D', transform=T(0, 0, -1.85)); q.node('Model', bp + '/NearLeaf', inst=P_ % 'bridge_leaf')
q.node('FarTurn', bp, 'Node3D', transform=T(0, 0, -12.15, 180)); q.node('FarLeaf', bp + '/FarTurn', 'Node3D'); q.node('Model', bp + '/FarTurn/FarLeaf', inst=P_ % 'bridge_leaf')
br = era('BridgeWreck', PRESENT, b, unless='bridge_lowered')
h = q.node('Wreck', br, 'Node3D', script=ADR, children_only='true', height=.18, turn=5.0); q.node('Model', h, inst=P_ % 'bridge_wreck')
ba = era('BridgeAged', PRESENT, b, needs='bridge_lowered')
q.node('Near', ba, inst=P_ % 'bridge_leaf_aged', transform=T(0, 0, -1.85)); q.node('Far', ba, inst=P_ % 'bridge_leaf_aged', transform=T(0, 0, -12.15, 180))
W = T(6.3, 0, 3.4)
wp = era('WinchPast', PAST, b, tr=W); q.node('Model', wp, inst=P_ % 'winch_past')
q.node('FittedGear', wp, inst=P_ % 'carried_gear', transform=T(.42, 1.18, .95))
wn = era('WinchPresent', PRESENT, b, tr=W); q.node('Model', wn, inst=P_ % 'winch_present')
wg = era('RustedGear', PRESENT, b, unless='gear_taken')
lg = q.node('Gear', wg, 'Node3D', paths=('recorder', 'take', 'examine'), transform=T(6.72, 1.18, 4.35), script=SC(q, 'puzzles/loose_gear'), recorder='NodePath("Recorder")', take='NodePath("TakeGear")', examine='NodePath("../../WinchPresent/LookWinch")')
q.node('Model', lg, inst=P_ % 'carried_gear')
q.node('Recorder', lg, 'Node3D', script=SC(q, 'temporal/temporal_recorder'))
wg2 = era('GearAgain', PRESENT, b, needs='gear_fitted', tr=T(6.72, 1.18, 4.35)); q.node('Model', wg2, inst=P_ % 'carried_gear')
q.node('Mechanism', b, 'Node3D', paths=('near_leaf', 'far_leaf', 'winch_gear'), script=SC(q, 'puzzles/bridge_mechanism'), near_leaf='NodePath("../BridgePast/NearLeaf")', far_leaf='NodePath("../BridgePast/FarTurn/FarLeaf")', winch_gear='NodePath("../WinchPast/FittedGear")')
use('PullGear', wg, T(6.72, 1.18, 4.55), prompt='TAKE THE GEAR', says="SEIZED FAST. IF I PULL HARDER... NO. NO, NO, NO.", sets_fact='gear_lost', unless_fact='gear_lost')
use('TakeGear', lg, T(0, 0, .2), prompt='TAKE THE GEAR', says="GOT YOU. YOU NEVER FELL.", gives_item='winch_gear', sets_fact='gear_taken', unless_fact='gear_taken')
use('LookWinch', wn, T(.42, 1.2, .9), prompt='EXAMINE THE WINCH', needs_fact='gear_taken', unless_fact='gear_fitted', says="RUSTED SOLID. THERE IS NOTHING LEFT FOR IT TO LIFT.", refusal="A BARE AXLE, AND THE DUST STILL FALLING FROM IT.")
use('FitGear', wp, T(.42, 1.2, 1.0), prompt='FIT THE GEAR', needs_item='winch_gear', uses_up_item='true', sets_fact='gear_fitted', unless_fact='gear_fitted', refusal="A BARE AXLE. ONE GEAR IS MISSING, AND THE WINCH CANNOT TURN.", says="IT FITS. OF COURSE IT FITS. THIS IS WHERE I FOUND IT.")
use('PullLever', wp, T(1.35, 1.2, .5), prompt='PULL THE LEVER', needs_fact='gear_fitted', sets_fact='lever_pulled', unless_fact='lever_pulled', refusal="THE LEVER SWINGS LOOSE. NOTHING IS DRIVING IT.", animation='pull', acts_at=1.0, echo_can_use='true')
bn = q.node('Notes', '.', 'Node3D', transform=T(-10.5, 0, 6.2, 62))
nb = era('NotePast', PAST, bn); use('Read', nb, T(0, 1.1, .3), prompt='READ THE NOTE', says="'BRIDGE WINCH STILL SHORT ONE GEAR. NOBODY CAN TELL ME WHERE IT WENT.'")
nn = era('NotePresent', PRESENT, bn); use('Read', nn, T(0, 1.1, .3), prompt='READ THE NOTE', says="THE INK HAS GONE. ONLY ONE LINE IS LEFT. '...GEAR APPEARED OVERNIGHT...'", needs_fact='gear_fitted', refusal="THE INK HAS GONE. ONLY ONE WORD IS LEFT. '...GEAR...'")
dr = era('DoorUse', PAST, tr=T(0, 1.9, -19.8)); use('Try', dr, T(), prompt='TRY THE DOOR', says="BARRED FROM INSIDE. IN MY OWN TIME, THIS DOOR WAS IN PIECES.", animation='interact')
# ---- the Clockmaker's shop front, on the east side
SHOP = T(20.2, 0, 21.2, -90)
n = era('ShopPast', PAST, tr=SHOP); q.node('Model', n, inst=P_ % 'shop_past'); q.node('Pane', n, inst=P_ % 'shop_pane'); light('Light', n, T(1.2, 1.9, 1.3), WARM, 2.2, 6)
use('TryDoor', n, T(-1.15, 1.2, .2), prompt='TRY THE DOOR', says="'BACK AT NOON', SAYS THE CARD. IT HAS BEEN NOON FOR A WHILE.")
n = era('ShopPresent', PRESENT, tr=SHOP); q.node('Model', n, inst=P_ % 'shop_present'); q.node('Window', n, 'Marker3D', transform=T(1.2, 2.4, .3))
use('GoIn', n, T(-1.15, 1.2, .2), prompt='GO IN', needs_fact='ambush_won', refusal="LOCKED, AND NO LIGHT INSIDE. 'A. QUILL, CLOCKS MENDED.'")
n = era('ShopLit', PRESENT, needs='ambush_won', tr=SHOP); q.node('Pane', n, inst=P_ % 'shop_pane'); light('Light', n, T(1.2, 1.9, 1.3), WARM, 2.6, 7)
for nm, res in (('LostGear', 'lost_gear'), ('Puzzle', 'broken_bridge'), ('TwoOfYou', 'two_of_you'), ('TheAmbush', 'ambush'), ('LitWindow', 'lit_window')):
    puzzle_node(q, nm, res)
# ------------------------------------------------------------- two of you
plate_box = q.subres('BoxShape3D', size='Vector3(1.3, 1.2, 1.3)')
for nm, sx in (('PlateWest', -1), ('PlateEast', 1)):
    pl = q.node(nm, '.', 'Area3D', paths=('top', 'lamp'), transform=T(sx * 9.2, 0, -17.2), script=SC(q, 'puzzles/pressure_plate'), top='NodePath("Model/Top")', lamp='NodePath("Lamp/Lamp")')
    q.node('Model', pl, inst=P_ % 'pressure_plate')
    q.node('Shape', pl, 'CollisionShape3D', transform=T(0, .7, 0), shape=plate_box)
    q.node('Lamp', pl, inst=P_ % 'gate_lamp', transform=T(-sx * 9.2 + sx * 3.7, 4.0, -1.62))
    q.node('Channel', pl, inst=P_ % 'floor_channel', transform=T(-sx * .95, 0, 0, 0 if sx > 0 else 180))
gt = era('GatePresent', PRESENT, tr=T(0, 1.0, -20.08))
gg = q.node('Gate', gt, 'Node3D', paths=('plates', 'temporal'), script=SC(q, 'puzzles/twin_gate'), plates='[NodePath("../../PlateWest"), NodePath("../../PlateEast")]', temporal='NodePath("..")')
q.node('Model', gg, inst=P_ % 'tower_gate')
# ---- the ambush at the lamps
for i, (x, z) in enumerate([(-3.5, 13.5), (6.2, 13.2), (1.6, 5.4)]): q.node('Drain%d' % i, inst=P_ % 'drain', transform=T(x, 0, z, i * 40))
am = era('Ambush', PRESENT, tr=T(1.5, 0, 10.5))
ab = q.node('Director', am, 'Node3D', paths=('temporal', 'lamps', 'posts', 'drains', 'checkpoint'), script=SC(q, 'combat/ambush'), temporal='NodePath("..")',
       lamps='[%s]' % ', '.join('NodePath("../../Lamp%dPresent/Hanging")' % i for i in (0, 2, 1, 3)), posts='[NodePath("../Post0"), NodePath("../Post1"), NodePath("../Post2")]',
       drains='[NodePath("../../Drain0"), NodePath("../../Drain1"), NodePath("../../Drain2")]', checkpoint='NodePath("../Return")')
for i, (x, z, r) in enumerate([(-9.1, 4.1, -66), (8.1, -5.7, 125), (8.7, 5.9, 56)]): q.node('Post%d' % i, am, 'Marker3D', transform=T(x, 0, z, r))
q.node('Return', am, 'Marker3D', transform=T(-1.5, .05, -9.0, 180))
q.node('TowerDoorway', '.', 'Area3D', transform=T(0, 2, -20.85), collision_layer=0, collision_mask=4)
q.node('Shape', 'TowerDoorway', 'CollisionShape3D', shape=q.subres('BoxShape3D', size='Vector3(3.4, 3, 0.9)'))
q.save('scenes/environments/clockwork_square.tscn')

# ------------------------------------------------------- moves, in milliseconds
def resource(path, cls, script, ext=(), **kv):
    """A .tres file. ext: (name, path) of other resources used as ExtResource("name")."""
    out = ['[gd_resource type="Resource" script_class="%s" format=3]' % cls, '', '[ext_resource type="Script" path="res://scripts/%s.gd" id="s"]' % script]
    out += ['[ext_resource type="Resource" path="res://%s" id="%s"]' % (p_, n_) for n_, p_ in ext] + ['', '[resource]', 'script = ExtResource("s")']
    out += ['%s = %s' % (k, v) for k, v in kv.items()]
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, 'w', encoding='utf8', newline='\n').write('\n'.join(out) + '\n')
KIND = {k: i for i, k in enumerate('MELEE DARTS SWEEP DROP FLASH CALL SLASH RING VOLLEY RAIN STEP BROOD'.split())}
def move(name, clip, kind, times, damage=0, poise=0, next=None, **kv):
    a, b_, c_ = (t / 1000 for t in times)
    if next: kv['next'] = 'ExtResource("n")'
    resource('resources/moves/%s.tres' % name, 'MoveDefinition', 'combat/move_definition', [('n', 'resources/moves/%s.tres' % next)] if next else [],
             id='&"%s"' % name, clip='&"%s"' % clip, kind=KIND[kind], startup=a, active=b_, recovery=c_, damage=float(damage), poise=float(poise), **kv)
CH = dict(channels='true')
move('second_1', 'cast1', 'DARTS', (130, 90, 200), 7, 4, next='second_2', reach=16.0, step=.25, **CH)
move('second_2', 'cast2', 'DARTS', (120, 90, 210), 7, 4, next='second_3', reach=16.0, step=.25, **CH)
move('second_3', 'cast3', 'DARTS', (180, 120, 340), 14, 10, count=3, reach=16.0, step=.3, hit_stop=.04, **CH)
move('cut_1', 'cast1', 'SLASH', (120, 100, 170), 9, 7, next='cut_2', reach=3.2, arc=130.0, step=.7, hit_stop=.065, way=-1.0, **CH)
move('cut_2', 'cast2', 'SLASH', (110, 100, 170), 9, 7, next='cut_3', reach=3.2, arc=130.0, step=.7, hit_stop=.065, way=1.0, **CH)
move('cut_3', 'cast1', 'SLASH', (130, 100, 190), 12, 10, next='cut_4', reach=4.0, arc=60.0, step=.8, hit_stop=.075, way=0.0, **CH)
move('cut_4', 'cast3', 'SLASH', (210, 120, 330), 20, 18, reach=3.8, arc=110.0, step=1.0, hit_stop=.11, way=2.0, **CH)
move('hour_stroke', 'heavy', 'SWEEP', (340, 120, 420), 24, 24, reach=4.6, arc=220.0, step=.5, hit_stop=.11, armoured='true', **CH)
move('returned_blow', 'counter', 'DARTS', (70, 90, 380), 20, 48, count=0, hit_stop=.16, armoured='true', **CH)
move('midnight', 'finisher', 'DROP', (740, 120, 560), 130, 0, hit_stop=.16, armoured='true')
move('truncheon_2', 'swing2', 'MELEE', (520, 110, 870), 10, 0, glint=.34, reach=2.1, arc=130.0, step=2.2)
move('truncheon_1', 'swing1', 'MELEE', (700, 110, 490), 10, 0, next='truncheon_2', glint=.34, reach=2.1, arc=80.0, step=2.4)
move('salute', 'salute', 'MELEE', (1740, 120, 840), 10, 0, glint=.34, reach=2.2, arc=80.0, step=2.4)
move('lantern', 'flash', 'FLASH', (850, 200, 650), 0, 0, reach=9.0, arc=100.0)
move('nip', 'nip', 'MELEE', (620, 200, 480), 0, 0, glint=.34, reach=1.0, step=1.7)
move('lamp_fall', 'nip', 'SWEEP', (100, 100, 100), 55, 60, hit_stop=.1)
move('whistle', 'whistle', 'CALL', (1000, 300, 600), 0, 0, reach=26.0)
M_ = lambda n: 'resources/moves/%s.tres' % n
for nm, title, about, pw, col, fact in (('minute', 'THE MINUTE HAND', 'TIME COMES BACK TO YOU WITH EVERY BLOW', 0, '1, 0.72, 0.3', 'escapement_taken'), ('ember', 'THE EMBER HAND', 'IT BURNS. FIVE TOUCHES, AND IT BURSTS', 1, '1, 0.42, 0.14', 'hand_ember'),
        ('ink', 'THE INK HAND', 'WHAT IT WRITES HAPPENS TWICE', 2, '0.80, 0.18, 0.26', 'hand_ink'), ('tide', 'THE TIDE HAND', 'IT SLOWS THEM, AND THEN IT STOPS THEM', 3, '0.42, 0.86, 1', 'hand_tide'), ('storm', 'THE STORM HAND', 'IT LEAPS FROM ONE TO THE NEXT', 4, '0.78, 0.60, 1', 'hand_storm')):
    res_path = 'res://assets/weapons/%s.glb' % ('escapement' if nm == 'minute' else 'hand_' + nm)
    resource('resources/hands/%s.tres' % nm, 'HandDefinition', 'combat/hand_definition', id='&"%s"' % nm, title='"%s"' % title, about='"%s"' % about, power=pw, colour='Color(%s, 1)' % col, fact='&"%s"' % fact, model='ExtResource("model")')
    f_ = open('resources/hands/%s.tres' % nm, encoding='utf8').read().replace('\n[resource]', '[ext_resource type="PackedScene" path="%s" id="model"]\n\n[resource]' % res_path); open('resources/hands/%s.tres' % nm, 'w', encoding='utf8', newline='\n').write(f_)
resource('resources/enemies/watchman.tres', 'EnemyDefinition', 'enemies/enemy_definition', [(k, M_(v)) for k, v in dict(combo='truncheon_1', greeting='salute', special='lantern', call='whistle').items()],
         id='&"watchman"', title='"THE BROKEN WATCHMAN"', health=220.0, poise=110.0, rest_min=.8, rest_max=1.6, hurry=4.0, **{k: 'ExtResource("%s")' % k for k in ('combo', 'greeting', 'special', 'call')})

# ------------------------------------------------- helpers for other places
def puzzle(name, title, steps, hints, done, after='', done_hint=''):
    resource('resources/puzzles/%s.tres' % name, 'PuzzleDefinition', 'puzzles/puzzle_definition', id='&"%s"' % name, title='"%s"' % title, after_fact='&"%s"' % after,
             steps='Array[StringName]([%s])' % ', '.join('&"%s"' % v for v in steps), hints='PackedStringArray(%s)' % ', '.join('"%s"' % v for v in hints), completion_fact='&"%s"' % done, done_hint='"%s"' % done_hint)
def puzzles(*names):
    for nm in names: puzzle_node(q, 'Puzzle_' + nm, nm)
def wall_text(name, parent, tr, text, size, colour):
    q.node(name, parent, 'Label3D', transform=tr, text='"%s"' % text, font=q.res('res://assets/fonts/paradox_scratch.ttf', 'FontFile'), font_size=size, pixel_size=.005, outline_size=5, modulate='Color(%s, 1)' % colour, outline_modulate='Color(%s, 1)' % colour, shaded='false')
WEAPON = 'res://assets/weapons/escapement.glb'

# --------------------------------------------------- the awakening chamber
q = Scene()
q.node('AwakeningChamber', None, 'Node3D', paths=('cradle', 'door', 'door_use'), script=SC(q, 'core/chamber'), id='&"chamber"', title='"THE AWAKENING CHAMBER"', fall_limit=-6.0,
       cradle='NodePath("Core/TakeCore")', door='NodePath("Hinge")', door_use='NodePath("DoorPresent/OpenDoor")')
TO = SC(q, 'timeline/temporal_object'); ball = q.subres('SphereShape3D', radius=.5)
q.node('Spawns', '.', 'Node3D'); q.node('start', 'Spawns', 'Marker3D', transform=T(-1.4, .03, -.9, -60))
pair('Room', E_ % 'chamber_%s', T())
light('Window', '.', T(2.7, 2.3, -2.2), '0.62, 0.74, 1', 1.3, 6.5)
light('Lamp', era('LampPast', PAST), T(.2, 2.6, -.4), '1, 0.70, 0.36', .55, 7.5)
light('Ember', era('LampPresent', PRESENT), T(-2.6, 2.4, 1.6), '1, 0.55, 0.28', 1.5, 7.0)
q.node('Hinge', '.', 'Node3D', transform=T(2.84, 0, 3.62)); q.node('Model', 'Hinge', inst=P_ % 'chamber_door', transform=T(-.64, 0, 0))
c = era('Core', PRESENT, unless='core_taken', tr=T(2.6, 1.18, -.9))
h = q.node('Floating', c, 'Node3D', script=SC(q, 'core/adrift'), height=.025, turn=2.0); q.node('Model', h, inst=P_ % 'core')
light('Glow', c, T(0, .1, .3), '1, 0.74, 0.36', 1.6, 3.2)
use('TakeCore', c, T(0, 0, .1), prompt='REACH FOR IT', says="YOU KNOW ME. THAT MAKES ONE OF US.", sets_fact='core_taken', unless_fact='core_taken')
dn = era('DoorPresent', PRESENT); use('OpenDoor', dn, T(2.2, 1.1, 3.35), prompt='OPEN THE DOOR', needs_fact='chamber_unlocked', refusal="RUSTED SHUT. IT HAS BEEN LOCKED A VERY LONG TIME. NOT ALWAYS.", sets_fact='chamber_left')
dp = era('DoorPast', PAST)
use('TurnKey', dp, T(2.2, 1.1, 3.35), prompt='TURN THE KEY', says="UNLOCKED. LET US SEE WHETHER IT REMEMBERS.", sets_fact='chamber_unlocked', unless_fact='chamber_unlocked')
dq = era('DoorPastOpen', PAST, needs='chamber_unlocked'); use('Listen', dq, T(2.2, 1.1, 3.35), prompt='OPEN THE DOOR', says="THERE IS SOMEONE WALKING ON THE OTHER SIDE. THEY WALK THE WAY I DO.")
n = era('LooksPresent', PRESENT)
wall_text('Message', n, T(-.72, 2.35, -3.40), 'NOT THE\\nCENTRE', 78, '0.30, 0.62, 0.42')
use('Marks', n, T(-3.1, 1.3, -2.1), prompt='COUNT THE MARKS', says="FORTY. MY HAND KNOWS HOW LONG EACH ONE TAKES.")
use('Clock', n, T(.6, 1.3, -2.55), prompt='LOOK AT THE CLOCK', says="ELEVEN FIFTY-TWO. IT DOES NOT FEEL LIKE ELEVEN FIFTY-TWO.")
n = era('LooksPast', PAST)
use('Desk', n, T(.35, 1.0, -2.5), prompt='READ THE DESK', says="TWO PEOPLE HAVE WRITTEN ON THIS PAGE. ONE OF THEM HAS MY HAND.")
use('Cot', n, T(-3.1, .7, -2.0), prompt='LOOK AT THE COT', says="A BOOK UNDER THE PILLOW. THE SAME PAGE TURNED DOWN TWICE.")
use('Sun', era('SunBoth', 3), T(4.1, .98, 1.6), prompt='LOOK AT THE DRAWING', says="A SUN, IN CHALK. WHOEVER DREW IT CAME UP TO MY BELT.")
puzzle('first_hour', 'THE SAME ROOM', ['core_taken', 'chamber_unlocked', 'chamber_left'], ['LOOK AROUND', 'THE DOOR WAS NOT ALWAYS RUSTED SHUT', 'GO OUT'], 'first_hour_solved')
puzzles('first_hour')
q.save('scenes/environments/awakening_chamber.tscn')

# ------------------------------------------------------------ the pendulum
d = Scene()
d.node('Pendulum', None, 'Node3D', paths=('step', 'rods'), script=SC(d, 'puzzles/pendulum'), step='NodePath("Step")', rods='NodePath("Rods")')
d.node('Rods', '.', 'Node3D'); d.node('Model', 'Rods', inst=P_ % 'pendulum_rods')
d.node('Step', '.', 'AnimatableBody3D', collision_layer=1, collision_mask=0, transform=T(0, -12.85, 0)); d.node('Model', 'Step', inst=P_ % 'pendulum_step')
d.node('Shape', 'Step', 'CollisionShape3D', transform=T(0, -.1, 0), shape=d.subres('BoxShape3D', size='Vector3(2.1, 0.2, 1.9)'))
d.save('scenes/objects/pendulum.tscn')

# ------------------------------------------------------- inside the tower
F1, F2, F3, F4 = 4.5, 9.0, 13.5, 18.0
q = Scene()
q.node('TowerInterior', None, 'Node3D', paths=('exit', 'pendulum', 'wheel', 'dial_light', 'weight'), script=SC(q, 'core/tower'), id='&"tower"', title='"THE CLOCK TOWER"', fall_limit=-9.0, ambient=2.2,
       exit='NodePath("Exit")', pendulum='NodePath("Pendulum")', wheel='NodePath("Drive/Wheel")', dial_light='NodePath("DialLight")', weight='NodePath("WayDown/Ride")')
TO = SC(q, 'timeline/temporal_object'); ball = q.subres('SphereShape3D', radius=.5); SPIN = SC(q, 'core/spin')
q.node('Spawns', '.', 'Node3D')
q.node('door', 'Spawns', 'Marker3D', transform=T(0, .05, 9.3)); q.node('floor1', 'Spawns', 'Marker3D', transform=T(6.8, F1 + .05, -3, 90))
q.node('floor2', 'Spawns', 'Marker3D', transform=T(-7, F2 + .05, -5.2, -90)); q.node('floor3', 'Spawns', 'Marker3D', transform=T(4, F3 + .05, -5, -90)); q.node('floor4', 'Spawns', 'Marker3D', transform=T(0, F4 + .05, 2, 180))
pair('Walls', E_ % 'tower_in_%s', T())
pd = era('DoorPast', PAST); q.node('Model', pd, inst=P_ % 'tower_door_past', transform=T(0, 0, 11.35, 180))
q.node('Stop', pd, 'StaticBody3D', transform=T(0, 2, 11.4)); q.node('Shape', pd + '/Stop', 'CollisionShape3D', shape=q.subres('BoxShape3D', size='Vector3(4, 4, 0.4)'))
use('TryDoor', pd, T(0, 1.3, 10.6), prompt='TRY THE DOOR', says="BARRED. I REMEMBER THE OTHER SIDE OF THIS.")
q.node('Exit', '.', 'Area3D', transform=T(0, 1.8, 11.5), collision_layer=0, collision_mask=4); q.node('Shape', 'Exit', 'CollisionShape3D', shape=q.subres('BoxShape3D', size='Vector3(3.8, 3.4, 1.0)'))
WARM, COLD = '1, 0.62, 0.28', '0.62, 0.72, 1'
for i, (x, y, z) in enumerate([(5.6, 3.1, 6.6), (-5.6, 3.1, 6.6), (6.9, 7.3, -2.5), (-7.4, 7.3, 4.6), (5.6, 11.8, 3.6), (-5.6, 11.8, 3.2), (5.6, 16.3, -3.4)]):
    for nm, f in (('Past', PAST), ('Present', PRESENT)):
        if nm == 'Present' and i in (4, 5): continue
        n = era('Lamp%d%s' % (i, nm), f, tr=T(x, y, z)); q.node('Model', n, inst=P_ % 'corona', transform=T(s=.55))
        light('Light', n, T(0, -.1, 0), WARM, 3.2 if nm == 'Past' else 2.8, 10.0)
light('SkyLight', era('SkyIn', PRESENT), T(-6.5, 14, -6), COLD, 2.4, 11)
light('SkyLight3', era('SkyIn3', PRESENT), T(-3.5, 16.2, -3.6), COLD, 2.6, 12)
q.node('DialLight', '.', 'OmniLight3D', transform=T(0, 21, 7.6), light_color='Color(1, 0.72, 0.34, 1)', light_energy=2.5, omni_range=12.0, omni_attenuation=1.2)
for i, (sz, x, y, z, ry, v) in enumerate([('large', -7.3, 2.6, -7.3, 45, 14), ('medium', 7.5, 7.3, -7.5, -45, -24), ('large', 7.3, 11.4, -7.3, -45, 12), ('large', 7.3, 16.0, 7.3, -135, 12)]):
    for nm, f in (('Past', PAST), ('Present', PRESENT)):
        g = q.node('Turning', era('Gear%d%s' % (i, nm), f, tr=T(x, y, z, ry)), 'Node3D', script=SPIN, degrees_per_second=v, stall='true' if nm == 'Present' else 'false')
        q.node('Model', g, inst=P_ % 'gear_%s' % sz)
# ---- the Escapement, standing in the floor, and the Watchman on the stair
n = era('Fallen', PRESENT, unless='escapement_taken', tr=T(0, 0, 5.6))
q.node('Hand', n, inst=WEAPON, transform=T(0, .62, 0, 20, 7, 170, 1.25)); light('Glow', n, T(0, 1.2, .5), '1, 0.8, 0.45', 1.5, 3.5)
use('Take', n, T(0, 1.1, 0), prompt='TAKE HOLD OF IT', says="A CLOCK'S HAND, FROM SOMEWHERE ABOVE. IT DOES NOT WANT HOLDING. IT FOLLOWS.", sets_fact='escapement_taken', unless_fact='escapement_taken')
q.node('Wound', era('WoundPresent', PRESENT, tr=T(0, 0, 5.6)), inst=P_ % 'wound')
MAN = 'res://scenes/enemies/watchman.tscn'
n = era('Watch', PAST)
q.node('OnTheStair', n, inst=MAN, transform=T(6.9, .05, 4.6, 110), fact='&"watchman_1_fallen"', greets='true')
q.node('OnHisRound', n, inst=MAN, transform=T(5.6, F2 + .05, 4.4, 0), fact='&"watchman_2_fallen"', beat_points='PackedVector3Array(0, 0, 0, 0, 0, -8.4, -1.4, 0, -9.6, -1.4, 0, 0)')
gs = era('StairGate', PAST, tr=T(9.73, 0, 3.78)); g = q.node('Lift', gs, 'Node3D', script=SC(q, 'core/riser'), fact='&"watchman_1_fallen"'); q.node('Model', g, inst=P_ % 'grille')
# ---- the pendulum and its brake
q.node('Pendulum', '.', inst='res://scenes/objects/pendulum.tscn', transform=T(0, 17, 0), needs_fact='&"pendulum_started"')
def console(name, x, y, z, ry, flags=3):
    for nm, f in (('Past', PAST), ('Present', PRESENT)):
        if flags & f: 
            n = era(name + nm, f, tr=T(x, y, z, ry)); q.node('Model', n, inst=P_ % ('console_' + nm.lower())); q.node('Lever', n, inst=P_ % 'lever', transform=T(0, .84, 0, 0, 0, -24))
console('Brake', 6.4, F1, -4.4, 90)
use('Release', 'BrakePast', T(0, 1.0, .5), prompt='RELEASE THE BRAKE', says="IT HAS A RHYTHM. SO HAS THIS THING ON MY CHEST.", sets_fact='pendulum_started', unless_fact='pendulum_started', animation='pull', acts_at=1.0)
use('Stuck', 'BrakePresent', T(0, 1.0, .5), prompt='RELEASE THE BRAKE', says="ONE LUMP OF RUST. IT LAST MOVED WHEN SOMEBODY CARED.", unless_fact='pendulum_started')
# ---- the lift
q.node('LiftWorks', '.', 'Node3D', paths=('cage', 'wreck', 'lever'), script=SC(q, 'puzzles/lift'), cage='NodePath("Past/Cage")', wreck='NodePath("Present/Wreck")', lever='NodePath("../WinchPast/Pull")')
n = era('Past', PAST, 'LiftWorks')
q.node('Cage', n, 'AnimatableBody3D', transform=T(0, F2, -8), collision_layer=1, collision_mask=0); q.node('Model', n + '/Cage', inst=P_ % 'lift'); q.node('Cable', n + '/Cage', inst=P_ % 'cable', transform=T(0, 2.9, 0))
q.node('LandingGate', n, inst=P_ % 'grille', transform=T(0, F3, -6.35, 0, 0, 0))
n = era('Present', PRESENT, 'LiftWorks')
q.node('Wreck', n, 'Node3D', transform=T(0, F2, -8)); q.node('Model', n + '/Wreck', inst=P_ % 'lift_wreck'); q.node('Cable', n + '/Wreck', inst=P_ % 'cable', transform=T(.2, .1, .1, 0, 0, 2))
console('Winch', 3.0, F2, -4.6, 180)
use('Pull', 'WinchPast', T(0, 1.0, .5), prompt='PULL THE LIFT LEVER', animation='pull', acts_at=1.0)
use('Stuck', 'WinchPresent', T(0, 1.0, .5), prompt='PULL THE LIFT LEVER', says="RUSTED WHERE IT STOOD, AND SO IS THE LIFT. IN THE PAST THEY BOTH STILL MOVE.")
# ---- the drive of the great clock
dv = q.node('Drive', '.', 'Node3D', transform=T(0, F4, 6.6, 180)); q.node('Model', dv, inst=P_ % 'drive')
q.node('Wheel', dv, 'Node3D', transform=T(0, 1.35, 1.0)); q.node('Model', dv + '/Wheel', inst=P_ % 'winding_wheel')
use('Wind', dv, T(0, 1.2, 1.3), prompt='WIND THE CLOCK', sets_fact='clock_restored', unless_fact='clock_restored', animation='pull', acts_at=1.0)
for i, (sz, x, y, z, v) in enumerate([('large', -4.6, 20.6, 8.9, 14), ('medium', -2.0, 19.3, 8.9, -24), ('large', 4.9, 20.2, 8.9, -14)]):
    for nm in ('Past', 'Present'):
        g = q.node('Turning', era('Movement%d%s' % (i, nm), PAST if nm == 'Past' else PRESENT, tr=T(x, y, z, 180)), 'Node3D', script=SPIN, degrees_per_second=v, **({} if nm == 'Past' else dict(needs_fact='&"clock_restored"')))
        q.node('Model', g, inst=P_ % 'gear_%s' % sz)
n = era('WayDown', PRESENT, needs='clock_restored', tr=T(-5.2, F4, 1.5)); q.node('Cable', n, inst=P_ % 'cable', transform=T(0, .5, 0)); q.node('Model', n, inst=P_ % 'console_present', transform=T(s=.8))
use('Ride', n, T(0, 1.1, .3), prompt='RIDE THE WEIGHT DOWN', says="IT GOES DOWN AS THE CLOCK GOES ROUND. ONE OF US WAS ALWAYS GOING TO.")
puzzle('way_down', 'THE WAY DOWN', ['ambush_won'], ['RIDE THE WEIGHT DOWN TO THE SQUARE'], 'way_down_done', after='clock_done')
puzzle('ambush', 'THE AMBUSH AT THE LAMPS', ['ambush_won'], ['THE CLOCK HAS BEEN HEARD. CROSS THE SQUARE'], 'ambush_done', after='clock_done')
puzzle('watchman_stair', 'THE STAIR', ['escapement_taken', 'watchman_1_fallen'], ['SOMETHING IS STANDING IN THE FLOOR', 'THERE WAS A STAIR HERE ONCE'], 'stair_solved')
puzzle('frozen_pendulum', 'THE FROZEN PENDULUM', ['pendulum_started', 'pendulum_crossed'], ['GO UP. FIND WHAT HOLDS THE PENDULUM', 'HOLD THE PENDULUM STILL, AND CROSS'], 'pendulum_solved', after='stair_solved')
puzzle('suspended_lift', 'THE SUSPENDED LIFT', ['lift_mid', 'lift_solved'], ['THE LIFT HANGS TOO LOW. WHO LEFT IT THERE?', 'HALFWAY. NOW CLIMB IT, IN THE PRESENT'], 'lift_done', after='pendulum_solved')
puzzle('wind_clock', 'THE GREAT CLOCK', ['clock_restored'], ['WIND THE CLOCK'], 'clock_done', after='lift_done')
puzzles('watchman_stair', 'frozen_pendulum', 'suspended_lift', 'wind_clock', 'way_down')
q.save('scenes/environments/tower_interior.tscn')

# --------------------------------------------- the clockmaker's workshop
LOFT = 4.1
q = Scene()
q.node('Workshop', None, 'Node3D', paths=('cupboard', 'drawing', 'door'), script=SC(q, 'core/workshop'), id='&"workshop"', title='"THE CLOCKMAKER\'S WORKSHOP"', fall_limit=-6.0, ambient=2.3,
       cupboard='NodePath("Cupboard")', drawing='NodePath("LoftPresent/Read")', door='NodePath("WayOut/GoOut")')
TO = SC(q, 'timeline/temporal_object'); ball = q.subres('SphereShape3D', radius=.5)
q.node('Spawns', '.', 'Node3D'); q.node('door', 'Spawns', 'Marker3D', transform=T(-.7, .03, 3.6, 12)); q.node('loft', 'Spawns', 'Marker3D', transform=T(-3.4, LOFT + .03, 2, 90))
pair('Room', E_ % 'workshop_%s', T())
n = era('LightPast', PAST)
for i, (x, y, z, e) in enumerate([(1.9, 3.5, 2.2, 2.6), (-.8, 3.6, -1.6, 2.4), (4.4, 3.5, -1.8, 2.2)]):
    q.node('Lamp%d' % i, n, inst=P_ % 'corona', transform=T(x, y, z, s=.5)); light('Light%d' % i, n, T(x, y - .1, z), WARM, e, 7.5)
n = era('LightPresent', PRESENT)
for i, z in enumerate((-2.6, .2, 3.4)): light('Sky%d' % i, n, T(4.7, 3.4, z), COLD, 1.7, 7.0)
q.node('Lamp', n, inst=P_ % 'corona', transform=T(-4.4, LOFT + 1.15, 0, s=.34)); light('LoftLamp', n, T(-3.9, LOFT + 1.2, .2), WARM, 6.5, 8.5)
light('Spill', n, T(-1.0, 3.3, .2), WARM, 2.0, 6.0)
# ---- the cupboard
q.node('Cupboard', '.', 'Node3D', paths=('then', 'then_shape', 'now'), script=SC(q, 'puzzles/moved_thing'), id='&"cupboard"', then='NodePath("Past/Body")', then_shape='NodePath("Past/Body/Shape")', now='NodePath("Present/Aged")')
n = era('Past', PAST, 'Cupboard'); b = q.node('Body', n, 'AnimatableBody3D', transform=T(5.25, 0, 2.3), collision_layer=1, collision_mask=0); q.node('Model', b, inst=P_ % 'cupboard_past')
q.node('Shape', b, 'CollisionShape3D', transform=T(0, 1.025, 0), shape=q.subres('BoxShape3D', size='Vector3(1.4, 2.05, 0.9)'))
for nm, x, z in (('East', .8, 0), ('West', -.8, 0), ('South', 0, .55), ('North', 0, -.55)):
    use('Hold' + nm, b, T(x, 1.0, z), prompt='TAKE HOLD', animation='brace', acts_at=.1)
n = era('Present', PRESENT, 'Cupboard'); b = q.node('Aged', n, 'Node3D', transform=T(5.25, 0, 2.3)); q.node('Model', b, inst=P_ % 'cupboard_present')
use('Heavy', b, T(0, 1.0, 0), prompt='MOVE THE CUPBOARD', unless_fact='cupboard_moved', says="THE FLOOR HAS GROWN ROUND ITS FEET. IT WILL NOT MOVE NOW. IT MIGHT HAVE, ONCE.")
# ---- things to look at, and the drawing
n = era('LooksPast', PAST)
use('StairGate', n, T(2.0, 1.2, -3.9), prompt='TRY THE GATE', says="LOCKED, AND SHUTTERS ALL ALONG THE LOFT. HE NEVER DID LIKE BEING WATCHED WHILE HE THOUGHT.")
use('Bench', n, T(1.0, 1.0, 1.9), prompt='LOOK AT THE BENCH', says="SIX CLOCKS IN PIECES, AND SIX NAMES ON SIX CARDS. ONE CARD SAYS 'ELIAS, AGAIN'.")
n = era('LooksPresent', PRESENT)
use('NoStair', n, T(1.0, 1.2, -3.5), prompt='LOOK AT THE STAIR', says="THREE STEPS LEFT, AND ALL OF THEM AT THE TOP.")
use('Bench', n, T(1.0, 1.0, 1.9), prompt='LOOK AT THE BENCH', says="A NAME CUT INTO THE EDGE, WITH CARE, BY SOMEONE WHO SHOULD HAVE BEEN WORKING. 'E.V.'")
n = era('LoftPresent', PRESENT)
use('Read', n, T(-4.1, LOFT + 1.0, 0), prompt='READ THE DRAWING', says="THE BRIDGE WINCH, DRAWN AGAIN AND AGAIN. EVERY SHEET IS SHORT THE SAME GEAR. HE KNEW. HE KNEW SOMEBODY TOOK IT.", sets_fact='drawing_read', unless_fact='drawing_read')
use('GoOut', era('WayOut', PRESENT), T(-.7, 1.1, 4.3), prompt='GO OUT')
use('Listen', era('WayOutPast', PAST), T(-.7, 1.1, 4.3), prompt='GO OUT', says="THE HANDLE IS WARM. SOMEONE HAS ONLY JUST LET GO OF IT. NOT THIS WAY.")
puzzle('lit_window', 'THE LIT WINDOW', ['workshop_entered'], ['A WINDOW HAS COME ON, EAST OF THE SQUARE. GO AND SEE'], 'window_done', after='ambush_done')
puzzle('cupboard', 'THE CUPBOARD', ['cupboard_moved', 'drawing_read'], ['THE LOFT IS TOO HIGH. SOMETHING TALL STANDS IN THIS ROOM', 'COME BACK TO THE PRESENT, AND CLIMB'], 'cupboard_done', after='workshop_entered')
# ---- Quill, or the light he left on, and the way down he tells of
person('Quill', era('QuillNow', PRESENT, needs='drawing_read'), 'res://assets/characters/quill.glb', 'Quill', T(1.1, 0, .55, 180), [
    'QUILL|HOLD THE LAMP, WOULD YOU.',
    'ELIAS|SOMEBODY TOOK A GEAR FROM YOUR WINCH.',
    'QUILL|THE MAN WHO TOOK THE GEAR WAS SORRY.',
    'ELIAS|YOU KNEW HIM?',
    'QUILL|IT\'S NEVER THE BIG WHEEL, BOY. IT\'S THE ONE YOU THOUGHT YOU\'D BORROW.',
    'QUILL|YOU\'VE HIS HANDS.',
    'ELIAS|WHOSE?',
    'QUILL|THE FOUNDRY IS UNDER THE SHOP. SOMETHING DOWN THERE KEEPS THE OLD HOURS.',
    'QUILL|GOOD HOUR. HOLD THE LAMP, WOULD YOU.'], again=['QUILL|HOLD THE LAMP, WOULD YOU.', 'QUILL|KEEP IT WELL, BOY.'],
    clip='work', light_only=True, sets_fact='quill_met')
n = era('HatchNow', PRESENT, tr=T(4.6, 0, -3.1)); q.node('Model', n, inst=P_ % 'hatch')
h_ = q.node('GoDown', n, 'Area3D', transform=T(0, .8, .5), script=SC(q, 'interaction/door'), to='&"foundry"', prompt='"GO DOWN TO THE FOUNDRY"', needs_fact='&"quill_met"', refusal='"A HATCH, AND A LONG WARM DARK. I WOULD WANT TO KNOW WHAT IS DOWN THERE."')
q.node('Shape', h_, 'CollisionShape3D', shape=ball)
puzzle('quill', 'HOLD THE LAMP', ['quill_met'], ['SOMEBODY IS AT THE BENCH DOWNSTAIRS'], 'quill_done', after='cupboard_done')
puzzle('to_foundry', 'UNDER THE SHOP', ['foundry_entered'], ['THERE IS A HATCH IN THE FLOOR'], 'to_foundry_done', after='quill_done')
puzzles('cupboard', 'quill', 'to_foundry')
q.save('scenes/environments/workshop.tscn')

# ------------------------------------------------------------------ the mite
resource('resources/enemies/mite.tres', 'EnemyDefinition', 'enemies/enemy_definition', [('combo', M_('nip'))], id='&"mite"', title='"CLOCKWORK MITE"', health=12.0, poise=999.0, sight=30.0, leash=99.0,
         hurry=6.4, rest_min=1.0, rest_max=2.2, crowd='&"mites"', at_once=2, beat=0.0, combo='ExtResource("combo")')
w = Scene()
w.node('Mite', None, 'CharacterBody3D', paths=('fighter', 'hurtbox', 'model', 'weapon_tip', 'body', 'key', 'legs'), floor_max_angle=.9, floor_snap_length=.25, script=SC(w, 'enemies/mite'),
       definition=w.res('res://resources/enemies/mite.tres', 'Resource'), fighter='NodePath("Fighter")', hurtbox='NodePath("Hurtbox")', model='NodePath("Model")', weapon_tip='NodePath("Model/Body/Key")',
       body='NodePath("Model/Body")', key='NodePath("Model/Body/Key")', legs='[%s]' % ', '.join('NodePath("Model/Body/Leg%d")' % i for i in range(6)))
w.node('Fighter', '.', 'Node', script=SC(w, 'combat/fighter'))
w.node('Hurtbox', '.', 'Node3D', paths=('fighter',), script=SC(w, 'combat/hurtbox'), fighter='NodePath("../Fighter")', radius=.27, height=.6)
w.node('Shape', '.', 'CollisionShape3D', transform=T(0, .2, 0), shape=w.subres('SphereShape3D', radius=.2))
w.node('Model', '.', 'Node3D', transform=T(0, 0, 0, 180, s=1.15))
w.node('Body', 'Model', 'Node3D', transform=T(0, .235, 0)); w.node('Shell', 'Model/Body', inst='res://assets/enemies/mite_body.glb')
w.node('Key', 'Model/Body', 'Node3D', transform=T(0, .12, -.02)); w.node('Shape', 'Model/Body/Key', inst='res://assets/enemies/mite_key.glb')
for i in range(6):
    w.node('Leg%d' % i, 'Model/Body', 'Node3D', transform=T(.085 if i < 3 else -.085, -.02, .09 - .085 * (i % 3))); w.node('Shape', 'Model/Body/Leg%d' % i, inst='res://assets/enemies/mite_leg.glb')
w.save('scenes/enemies/mite.tscn')

# ---------------------------------------------------------------- player
p = Scene()
p.node('Player', None, 'CharacterBody3D', paths=('model',), collision_layer=4, collision_mask=65, floor_max_angle=.9, floor_snap_length=.35, script=SC(p, 'player/player'), model='NodePath("Model")')
p.node('Shape', '.', 'CollisionShape3D', transform=T(0, .92, 0), shape=p.subres('CapsuleShape3D', radius=.3, height=1.84))
p.node('Model', '.', 'Node3D', transform=T(0, 0, 0, 180))
p.node('Elias', 'Model', inst='res://assets/characters/elias.glb')
p.node('Hand', 'Model', 'BoneAttachment3D', use_external_skeleton='true', external_skeleton='NodePath("../Elias/Elias/Skeleton3D")', bone_name='"handR"')
p.node('CarriedGear', 'Model/Hand', inst=P_ % 'carried_gear', transform=T(0, .2, 0, 0, 90, 0, .55))
BONE = dict(use_external_skeleton='true', external_skeleton='NodePath("../Elias/Elias/Skeleton3D")')
p.node('CoreLight', 'Model', 'OmniLight3D', transform=T(0, 1.35, -.55), light_color='Color(1, 0.74, 0.36, 1)', light_energy=.7, omni_range=2.6)
p.node('Escapement', '.', 'Node3D', paths=('bearer',), script=SC(p, 'combat/clock_hand'), bearer='NodePath("..")')
p.node('Hand', 'Escapement', inst='res://assets/weapons/escapement.glb')
p.node('Fighter', '.', 'Node', script=SC(p, 'combat/fighter'), on_combat_clock='false')
p.node('Spells', '.', 'Node', paths=('hand', 'fighter'), script=SC(p, 'player/spellcasting'), hand='NodePath("../Escapement")', fighter='NodePath("../Fighter")',
       **{k: p.res('res://resources/moves/%s.tres' % v, 'Resource') for k, v in dict(cut='cut_1', light='second_1', heavy='hour_stroke', counter='returned_blow', finisher='midnight').items()})
p.node('EchoRecorder', '.', 'Node', script=SC(p, 'temporal/echo_recorder'), echo_scene=p.res('res://scenes/player/temporal_echo.tscn'))
p.node('Sensor', '.', 'Area3D', transform=T(0, 1, 0), collision_layer=0, collision_mask=2)
p.node('Shape', 'Sensor', 'CollisionShape3D', shape=p.subres('SphereShape3D', radius=2.2))
p.save('scenes/player/player.tscn')
e = Scene()
e.node('TemporalEcho', None, 'AnimatableBody3D', collision_layer=8, collision_mask=0, sync_to_physics='false', script=SC(e, 'temporal/temporal_echo'))
e.node('Shape', '.', 'CollisionShape3D', transform=T(0, .92, 0), shape=e.subres('CapsuleShape3D', radius=.3, height=1.84))
e.node('Model', '.', 'Node3D', transform=T(0, 0, 0, 180)); e.node('Elias', 'Model', inst='res://assets/characters/elias.glb')
e.node('Light', '.', 'OmniLight3D', transform=T(0, 1.2, 0), light_color='Color(1, 0.66, 0.26, 1)', light_energy=1.1, omni_range=3.2)
e.save('scenes/player/temporal_echo.tscn')

# --------------------------------------------------------------- the watchman
w = Scene()
w.node('Watchman', None, 'CharacterBody3D', paths=('fighter', 'hurtbox', 'recorder', 'model', 'light', 'weapon_tip'), floor_max_angle=.9, floor_snap_length=.35, script=SC(w, 'enemies/watchman'),
       definition=w.res('res://resources/enemies/watchman.tres', 'Resource'), fighter='NodePath("Fighter")', hurtbox='NodePath("Hurtbox")', recorder='NodePath("Recorder")', model='NodePath("Model")',
       light='NodePath("Model/Head/Lantern")', weapon_tip='NodePath("Model/Hand/Tip")')
w.node('Fighter', '.', 'Node', script=SC(w, 'combat/fighter'))
w.node('Hurtbox', '.', 'Node3D', paths=('fighter',), script=SC(w, 'combat/hurtbox'), fighter='NodePath("../Fighter")')
w.node('Recorder', '.', 'Node3D', script=SC(w, 'temporal/temporal_recorder'), buffer_seconds=3.0, rewind_speed=3.5, reach=12.0, replays='false')
w.node('Shape', '.', 'CollisionShape3D', transform=T(0, .95, 0), shape=w.subres('CapsuleShape3D', radius=.34, height=1.9))
w.node('Model', '.', 'Node3D', transform=T(0, 0, 0, 180))
w.node('Body', 'Model', inst='res://assets/enemies/watchman.glb')
w.node('Hand', 'Model', 'BoneAttachment3D', bone_name='"blade"', use_external_skeleton='true', external_skeleton='NodePath("../Body/Watchman/Skeleton3D")')
w.node('Truncheon', 'Model/Hand', inst='res://assets/weapons/truncheon.glb')
w.node('Tip', 'Model/Hand', 'Node3D', transform=T(0, .62, 0))
w.node('Head', 'Model', 'BoneAttachment3D', bone_name='"head"', use_external_skeleton='true', external_skeleton='NodePath("../Body/Watchman/Skeleton3D")')
w.node('Lantern', 'Model/Head', 'OmniLight3D', transform=T(0, .15, .05), light_color='Color(1, 0.72, 0.34, 1)', light_energy=1.6, omni_range=5.0)
w.save('scenes/enemies/watchman.tscn')

# ------------------------------------------------------------------ hud
u = Scene()
FONT = u.res('res://assets/fonts/paradox_scratch.ttf', 'FontFile')
full = dict(anchors_preset=15, anchor_right=1.0, anchor_bottom=1.0, mouse_filter=2)
flat = u.subres('StyleBoxFlat', bg_color='Color(0.05, 0.045, 0.05, 0.9)', border_width_left=2, border_width_top=1, border_width_right=1, border_width_bottom=2, border_color='Color(0.93, 0.9, 0.84, 0.5)', content_margin_left=34.0, content_margin_right=34.0, content_margin_top=12.0, content_margin_bottom=12.0)
hot = u.subres('StyleBoxFlat', bg_color='Color(0.93, 0.9, 0.84, 1)', content_margin_left=34.0, content_margin_right=34.0, content_margin_top=12.0, content_margin_bottom=12.0)
none = u.subres('StyleBoxEmpty')
dark, bone = 'Color(0.05, 0.04, 0.05, 1)', 'Color(0.93, 0.9, 0.84, 1)'
theme = u.subres('Theme', default_font=FONT, default_font_size=26, Button__colors__font_color=bone, Button__colors__font_hover_color=dark, Button__colors__font_focus_color=dark, Button__colors__font_pressed_color=dark, Button__colors__font_hover_pressed_color=dark, Button__font_sizes__font_size=26, Button__styles__normal=flat, Button__styles__hover=hot, Button__styles__pressed=hot, Button__styles__focus=hot, Label__colors__font_color=bone, Label__colors__font_outline_color='Color(0.03, 0.025, 0.03, 0.9)', Label__constants__outline_size=7)
u.node('HUD', None, 'CanvasLayer', layer=5, script=SC(u, 'ui/hud'))
u.node('Marks', '.', 'Control', **full, script=SC(u, 'ui/fight_marks'))
u.node('Dial', '.', 'Control', **full, script=SC(u, 'ui/core_dial'))
u.node('Hands', '.', 'Control', **full, script=SC(u, 'ui/hands_strip'))
u.node('Hint', '.', 'Label', anchors_preset=1, anchor_left=1.0, anchor_right=1.0, offset_left=-760.0, offset_top=34.0, offset_right=-40.0, offset_bottom=64.0, theme=theme, theme_override_font_sizes__font_size=24, horizontal_alignment=2)
u.node('Controls', '.', 'Label', anchors_preset=7, anchor_left=.5, anchor_top=1.0, anchor_right=.5, anchor_bottom=1.0, offset_left=-600.0, offset_top=-58.0, offset_right=600.0, offset_bottom=-28.0, theme=theme, theme_override_font_sizes__font_size=22, text='"W A S D  WALK     SHIFT  RUN     SPACE  JUMP     E  USE     Q  CHRONOS CORE"', horizontal_alignment=1)
u.node('Prompt', '.', 'Control', **full, script=SC(u, 'ui/prompt'))
u.node('Words', '.', 'Control', anchors_preset=12, anchor_top=1.0, anchor_right=1.0, anchor_bottom=1.0, offset_top=-262.0, offset_bottom=-187.0, mouse_filter=2, script=SC(u, 'ui/word_strip'))
u.node('Veil', '.', 'ColorRect', **full, color='Color(0.02, 0.016, 0.02, 1)')
def centred(par, name, y, size, text):
    u.node(name, par, 'Label', anchors_preset=8, anchor_left=.5, anchor_top=.5, anchor_right=.5, anchor_bottom=.5, offset_left=-800.0, offset_top=y, offset_right=800.0, offset_bottom=y + size * 1.3, theme=theme, theme_override_font_sizes__font_size=size, text='"%s"' % text, horizontal_alignment=1)
u.node('Title', '.', 'Control', **full)
centred('Title', 'Name', -110.0, 104, 'PARADOX'); centred('Title', 'Chapter', 42.0, 25, 'THE CLOCKWORK BEGINNING')
def page(nm, head, sub, buttons):
    u.node(nm, '.', 'Control', **dict(full, mouse_filter=0)); u.node('Shade', nm, 'ColorRect', **full, color='Color(0.02, 0.016, 0.02, 0.72)')
    centred(nm, 'Head', -210.0, 62, head); centred(nm, 'Sub', -112.0, 21, sub)
    u.node('Box', nm, 'VBoxContainer', anchors_preset=8, anchor_left=.5, anchor_top=.5, anchor_right=.5, anchor_bottom=.5, offset_left=-250.0, offset_top=-40.0, offset_right=250.0, offset_bottom=200.0, theme=theme, theme_override_constants__separation=14)
    for k, t in buttons: u.node(k, nm + '/Box', 'Button', text='"%s"' % t)
page('Pause', 'PAUSED', 'TIME, FOR ONCE, IS WAITING', [('Resume', 'RESUME'), ('Restart', 'BACK TO THE LAST CLOCK'), ('Difficulty', 'FIGHTS: BALANCED'), ('Music', 'MUSIC: 7'), ('Effects', 'SOUND: 9'), ('Title', 'TITLE PAGE'), ('Quit', 'QUIT')])
page('End', 'PARADOX', 'SOMEBODY TOOK THE GEAR. THIS IS AS FAR AS THE PAGE IS DRAWN.', [('Again', 'TITLE PAGE'), ('Quit', 'QUIT')])
page('Menu', 'PARADOX', 'THE CLOCKWORK BEGINNING', [('Continue', 'CONTINUE'), ('New', 'NEW GAME'), ('Load', 'CHOOSE A PAGE'), ('Quit', 'QUIT')])
page('Slots', 'THREE PAGES', 'WHERE WERE YOU?', [('Slot1', '1'), ('Slot2', '2'), ('Slot3', '3'), ('Back', 'BACK')])
u.save('scenes/ui/hud.tscn')

# ----------------------------------------------------------------- main
m = Scene()
MAT = lambda n: m.res('res://shaders/materials/%s.tres' % n, 'Material')
m.node('Main', None, 'Node3D', paths=('player', 'camera', 'hud', 'page'), page='NodePath("Paper/Page")', script=SC(m, 'core/world'), player='NodePath("Player")', camera='NodePath("CameraRig")', hud='NodePath("HUD")')
env = m.subres('Environment', background_mode=2, sky=m.subres('Sky', sky_material=MAT('sky'), radiance_size=0), ambient_light_source=2, ambient_light_color='Color(0.86, 0.84, 0.9, 1)', ambient_light_energy=.55, tonemap_mode=0, glow_enabled='true', glow_intensity=.55, glow_strength=1.05, glow_bloom=.02, glow_blend_mode=1, glow_hdr_threshold=.92)
ember = m.subres('QuadMesh', material=m.subres('ShaderMaterial', shader=m.res('res://shaders/ember.gdshader', 'Shader'), shader_parameter__own_colour='Color(1, 0.42, 0.12, 1)'), size='Vector2(0.05, 0.05)')
m.node('Atmosphere', '.', 'Node3D', paths=('sun', 'environment', 'embers'), script=SC(m, 'core/atmosphere'), sun='NodePath("Sun")', environment='NodePath("Environment")', embers='NodePath("Embers")')
L = [-.50, .68, .53]
ry = math.degrees(math.atan2(L[0], L[2])); rx = -math.degrees(math.asin(L[1] / math.sqrt(sum(v * v for v in L))))
m.node('Sun', 'Atmosphere', 'DirectionalLight3D', transform=T(0, 20, 0, ry, rx), light_energy=1.5, shadow_enabled='true', shadow_bias=.06, shadow_normal_bias=1.5, directional_shadow_mode=1, directional_shadow_max_distance=60.0)
m.node('Environment', 'Atmosphere', 'WorldEnvironment', environment=env)
m.node('Embers', 'Atmosphere', 'CPUParticles3D', top_level='true', cast_shadow=0, amount=70, lifetime=7.0, preprocess=7.0, local_coords='false', mesh=ember, emission_shape=3, emission_box_extents='Vector3(12, 5, 10)', direction='Vector3(0.6, 1, 0.1)', spread=40.0, gravity='Vector3(0.05, 0.06, 0)', initial_velocity_min=.1, initial_velocity_max=.5, scale_amount_min=.4, scale_amount_max=1.3)
m.node('CameraRig', '.', 'Node3D', paths=('target',), script=SC(m, 'camera/camera_rig'), target='NodePath("../Player")')
m.node('Camera', 'CameraRig', 'Camera3D', current='true', fov=62.0, near=.08, far=420.0)
m.node('Player', '.', inst='res://scenes/player/player.tscn', paths=('camera',), transform=T(1.5, .05, 21), camera='NodePath("../CameraRig")')
m.node('Paper', '.', 'CanvasLayer', layer=1); m.node('Page', 'Paper', 'ColorRect', **full, material=MAT('paper'))
m.node('HUD', '.', inst='res://scenes/ui/hud.tscn')
m.save('scenes/main/main.tscn')

# ------------------------------------------------------ help for the stuck, written into every puzzle
def write_help():
    for name, steps in HELP.items():
        f = 'resources/puzzles/%s.tres' % name
        if not os.path.exists(f): continue
        t = [l for l in open(f, encoding='utf8').read().rstrip().split('\n') if not l.startswith('help = ')]
        t.append('help = PackedStringArray(%s)' % ', '.join('"%s"' % h for h, _ in steps))
        open(f, 'w', encoding='utf8', newline='\n').write('\n'.join(t) + '\n')
if __name__ == '__main__': write_help()
