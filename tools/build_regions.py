"""The regions after the workshop, and everyone who fights or speaks in them. Runs build_scenes.py first and uses its tools."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_scenes as B
from build_scenes import *
Scene, T = B.Scene, B.T

# ------------------------------------------------------------ how each region looks
def look(name, title, fog, whole, tint, glow, high, pen, mono, sun, ambient, ember):
    c = lambda v, a=1: 'Color(%s, %g)' % (', '.join('%g' % float(x) for x in v.split(',')), a)
    B.resource('resources/timelines/%s.tres' % name, 'TimelineProfile', 'timeline/timeline_profile', title='"%s"' % title, fog=c(fog, whole), tint=c(tint), glow=c(glow), high=c(high), pen=c(pen, mono), light_energy=sun, ambient_energy=ambient, ember=c(ember))
#    name               title          fog               whole tint              glow              top of sky        pen               one wash sun amb  ember
look('foundry_past', 'THE PAST', '.52, .30, .16', .6, '1.15, .95, .74', '1, .56, .18', '.30, .14, .08', '.20, .09, .05', 0, 1.3, .8, '1, .7, .3')
look('foundry_present', 'THE PRESENT', '.20, .07, .05', 0, '1.05, .78, .66', '1, .36, .10', '.07, .03, .05', '.10, .05, .07', 0, .9, .72, '1, .45, .12')
look('forgotten_past', 'THE PAST', '.60, .47, .58', .9, '1.0, .90, .92', '1, .74, .50', '.34, .36, .58', '.25, .12, .22', 0, 1.8, .9, '1, .8, .7')
look('forgotten_present', 'THE PRESENT', '.84, .81, .74', 1, '1.04, 1.0, .93', '.94, .36, .26', '.70, .74, .74', '.20, .07, .08', 0, 1.9, 1.05, '.62, .12, .12')
look('drowned_past', 'THE PAST', '.90, .58, .40', .9, '1.08, .94, .84', '1, .78, .40', '.30, .46, .58', '.18, .12, .20', 0, 2.0, .85, '1, .8, .5')
look('drowned_present', 'THE PRESENT', '.05, .26, .29', 0, '.72, 1.02, 1.0', '.40, 1, .80', '.02, .10, .15', '.02, .07, .10', 0, .85, .62, '.5, 1, .9')
look('morrow_past', 'THE PLAN', '.07, .18, .42', .3, '.9, .96, 1.1', '.84, .94, 1', '.04, .11, .30', '.80, .90, 1', .86, 1.2, 1.0, '.9, .95, 1')
look('morrow_present', 'THE HOUR TO COME', '.30, .17, .40', 0, '.96, .88, 1.12', '1, .52, .80', '.06, .04, .14', '.06, .03, .10', 0, 1.1, .62, '1, .6, .9')
look('core_past', 'THEN', '.93, .88, .76', 1, '1.1, 1.02, .9', '1, .8, .44', '.98, .94, .84', '.30, .22, .14', .25, 2.1, 1.15, '1, .8, .4')
look('core_present', 'THE FRACTURE', '.03, .03, .05', 0, '1.0, .94, .86', '1, .70, .26', '.01, .01, .02', '.05, .05, .08', 0, .9, .55, '1, .75, .3')


def looks_of(s, name):
    return 'Array[ExtResource("%s")]([%s, %s])' % (s.res('res://scripts/timeline/timeline_profile.gd', 'Script').split('"')[1], s.res('res://resources/timelines/%s_past.tres' % name, 'Resource'), s.res('res://resources/timelines/%s_present.tres' % name, 'Resource'))


# ------------------------------------------------------------ blows
mv = B.move
def chained(name, clip, kind, times, **kv):
    mv(name, clip, kind, times, **kv)
# the Sentinel
mv('sent_2', 'swing2', 'MELEE', (520, 120, 860), glint=.34, reach=3.7, arc=140.0, step=2.0)
mv('sent_1', 'swing1', 'MELEE', (720, 120, 560), next='sent_2', glint=.34, reach=3.7, arc=100.0, step=3.0, far=5.5, weight=3.0)
mv('sent_slam', 'slam', 'RING', (960, 120, 920), glint=.0, reach=13.0, far=11.0, weight=1.6, wait=5.0)
mv('sent_thrust', 'thrust', 'MELEE', (660, 110, 620), glint=.34, reach=4.6, arc=46.0, step=4.5, near=3.5, far=8.0, weight=2.0, wait=2.5)
mv('sent_spin', 'spin', 'MELEE', (600, 360, 660), glint=.30, reach=4.0, arc=360.0, step=2.4, far=5.5, weight=1.6, wait=5.0, phase=1)
mv('sent_brood', 'cast', 'BROOD', (760, 100, 1000), count=3, far=20.0, wait=20.0, weight=3.0, phase=1)
mv('sent_rain', 'cast', 'RAIN', (760, 100, 1000), count=5, far=20.0, wait=9.0, weight=2.0, phase=2)
mv('roar', 'roar', 'RING', (860, 100, 1300), reach=7.0, armoured='true', phase=99)
# paper
mv('page_throw', 'throw', 'VOLLEY', (580, 100, 560), count=3, reach=20.0, near=3.0, far=15.0, weight=3.0, wait=2.4)
mv('page_step', 'step', 'STEP', (330, 60, 300), reach=7.0, way=-1.0, far=3.4, weight=2.5, wait=5.5)
mv('page_jab', 'thrust', 'MELEE', (660, 110, 620), glint=.34, reach=2.9, arc=50.0, step=2.0, far=4.0, weight=1.5)
mv('keep_2', 'swing2', 'MELEE', (520, 120, 860), glint=.34, reach=3.6, arc=170.0, step=2.2)
mv('keep_1', 'swing1', 'MELEE', (720, 120, 560), next='keep_2', glint=.34, reach=3.6, arc=120.0, step=3.4, far=5.5, weight=2.5)
mv('keep_pages', 'throw', 'VOLLEY', (580, 100, 560), count=6, reach=24.0, near=3.0, far=20.0, weight=2.4, wait=3.5)
mv('keep_rain', 'cast', 'RAIN', (760, 100, 1000), count=6, far=20.0, wait=8.0, weight=1.8)
mv('keep_step', 'step', 'STEP', (330, 60, 200), next='keep_1', reach=2.8, near=4.0, far=20.0, weight=2.2, wait=6.0, phase=1)
mv('keep_ring', 'slam', 'RING', (960, 120, 920), count=2, reach=14.0, far=14.0, wait=8.0, weight=2.0, phase=2)
mv('keep_storm', 'cast', 'VOLLEY', (760, 100, 1000), count=11, reach=26.0, near=3.0, far=20.0, wait=10.0, weight=2.0, phase=2)
# water
mv('dive_thrust', 'thrust', 'MELEE', (660, 110, 620), glint=.34, reach=3.3, arc=46.0, step=4.0, far=5.5, weight=2.5)
mv('dive_2', 'swing2', 'MELEE', (520, 110, 870), glint=.34, reach=2.6, arc=130.0, step=1.8)
mv('dive_1', 'swing1', 'MELEE', (700, 110, 490), next='dive_2', glint=.34, reach=2.6, arc=90.0, step=2.2, far=3.8, weight=2.0)
mv('dive_slam', 'slam', 'RING', (960, 120, 920), reach=7.5, far=7.0, wait=9.0, weight=1.6)
mv('ward_2', 'swing2', 'MELEE', (520, 130, 900), glint=.34, reach=4.0, arc=170.0, step=2.0)
mv('ward_1', 'swing1', 'MELEE', (720, 130, 560), next='ward_2', glint=.34, reach=4.0, arc=120.0, step=3.0, far=6.0, weight=3.0)
mv('ward_slam', 'slam', 'RING', (960, 120, 920), count=2, reach=15.0, far=13.0, wait=6.0, weight=2.2)
mv('ward_thrust', 'thrust', 'MELEE', (660, 110, 720), glint=.34, reach=4.8, arc=50.0, step=5.5, near=3.5, far=9.0, wait=3.0, weight=2.0)
mv('ward_rain', 'cast', 'RAIN', (760, 100, 1000), count=7, far=22.0, wait=9.0, weight=2.0, phase=1)
mv('ward_spin', 'spin', 'MELEE', (600, 380, 700), glint=.30, reach=4.4, arc=360.0, step=3.0, far=6.0, wait=5.0, weight=2.0, phase=1)
mv('ward_shot', 'throw', 'VOLLEY', (580, 100, 560), count=4, reach=24.0, near=5.0, far=22.0, wait=3.5, weight=2.0, phase=2)
# the hour to come
mv('enf_3', 'thrust', 'MELEE', (440, 90, 520), speed=1.5, glint=.30, reach=3.0, arc=50.0, step=2.8)
mv('enf_2', 'swing2', 'MELEE', (400, 90, 460), speed=1.3, next='enf_3', glint=.30, reach=2.5, arc=140.0, step=1.8)
mv('enf_1', 'swing1', 'MELEE', (540, 90, 380), speed=1.3, next='enf_2', glint=.32, reach=2.5, arc=90.0, step=2.6, far=4.4, weight=2.5)
mv('enf_step', 'step', 'STEP', (330, 60, 260), next='enf_1', reach=1.9, near=2.8, far=14.0, weight=2.2, wait=5.0)
mv('arch_3', 'thrust', 'MELEE', (440, 90, 560), speed=1.5, glint=.30, reach=3.4, arc=50.0, step=3.2)
mv('arch_2', 'swing2', 'MELEE', (400, 90, 460), speed=1.3, next='arch_3', glint=.30, reach=3.2, arc=150.0, step=2.0)
mv('arch_1', 'swing1', 'MELEE', (540, 90, 380), speed=1.3, next='arch_2', glint=.32, reach=3.2, arc=100.0, step=3.4, far=6.0, weight=3.0)
mv('arch_step', 'step', 'STEP', (330, 60, 200), next='arch_1', reach=2.2, near=3.0, far=22.0, weight=2.0, wait=4.5)
mv('arch_darts', 'throw', 'VOLLEY', (580, 100, 460), count=5, reach=26.0, near=4.0, far=24.0, weight=2.2, wait=3.0)
mv('arch_away', 'step', 'STEP', (300, 60, 200), next='arch_darts', way=-1.0, reach=8.0, far=4.0, weight=1.0, wait=8.0)
mv('arch_ring', 'slam', 'RING', (960, 120, 820), count=2, reach=15.0, far=12.0, wait=7.0, weight=1.8, phase=1)
mv('arch_sweep', 'spin', 'MELEE', (600, 360, 600), glint=.30, reach=4.6, arc=360.0, step=3.0, far=6.5, wait=5.0, weight=2.0, phase=1)
mv('arch_rain', 'cast', 'RAIN', (760, 100, 900), count=8, far=24.0, wait=8.0, weight=2.0, phase=2)
mv('arch_fan', 'cast', 'VOLLEY', (760, 100, 900), count=12, reach=28.0, near=3.0, far=24.0, wait=9.0, weight=1.8, phase=2)


# ------------------------------------------------------------ enemies and bosses
def enemy_kind(name, title, moves, roar=None, **kv):
    ext = [('m%d' % i, B.M_(m)) for i, m in enumerate(moves)]
    resource('resources/enemies/%s.tres' % name, 'EnemyDefinition', 'enemies/enemy_definition', ext, id='&"%s"' % name, title='"%s"' % title, moves='Array[Resource]([%s])' % ', '.join('ExtResource("%s")' % e for e, _ in ext), **kv)
    f = 'resources/enemies/%s.tres' % name
    s = open(f, encoding='utf8').read().replace('Array[Resource]', 'Array[ExtResource("md")]').replace('\n[resource]', '[ext_resource type="Script" path="res://scripts/combat/move_definition.gd" id="md"]\n' + ('[ext_resource type="PackedScene" path="res://scenes/enemies/mite.tscn" id="brood"]\n' if name == 'sentinel' else '') + '\n[resource]', 1)
    if name == 'sentinel': s += 'brood = ExtResource("brood")\n'
    open(f, 'w', encoding='utf8', newline='\n').write(s)


def body(name, script, rig, size, weapon, tip, girth=0.0, lamp=None, hand_tr=None, extra=None, **kv):
    w = Scene()
    k = dict(definition=w.res('res://resources/enemies/%s.tres' % name, 'Resource'), fighter='NodePath("Fighter")', hurtbox='NodePath("Hurtbox")', recorder='NodePath("Recorder")', model='NodePath("Model")', weapon_tip='NodePath("Model/Hand/Tip")')
    paths = ['fighter', 'hurtbox', 'recorder', 'model', 'weapon_tip']
    if lamp: k['light'] = 'NodePath("Model/Chest/Lamp")'; paths.append('light')
    if 'roar' in kv: kv['roar'] = w.res('res://resources/moves/%s.tres' % kv['roar'], 'Resource')
    w.node(rig, None, 'CharacterBody3D', paths=tuple(paths), floor_max_angle=.9, floor_snap_length=.35, script=B.SC(w, script), **k, **kv)
    w.node('Fighter', '.', 'Node', script=B.SC(w, 'combat/fighter'))
    w.node('Hurtbox', '.', 'Node3D', paths=('fighter',), script=B.SC(w, 'combat/hurtbox'), fighter='NodePath("../Fighter")', radius=.42 * size, height=1.9 * size)
    w.node('Recorder', '.', 'Node3D', script=B.SC(w, 'temporal/temporal_recorder'), buffer_seconds=3.0, rewind_speed=3.5, reach=12.0, replays='false')
    w.node('Shape', '.', 'CollisionShape3D', transform=T(0, .95 * size, 0), shape=w.subres('CapsuleShape3D', radius=.34 * size, height=1.9 * size))
    w.node('Model', '.', 'Node3D', transform=T(0, 0, 0, 180, s=size))
    w.node('Body', 'Model', inst='res://assets/enemies/%s.glb' % name)
    sk = 'NodePath("../Body/%s/Skeleton3D")' % rig
    w.node('Hand', 'Model', 'BoneAttachment3D', bone_name='"blade"', use_external_skeleton='true', external_skeleton=sk)
    w.node('Weapon', 'Model/Hand', inst='res://assets/weapons/%s.glb' % weapon, **({'transform': hand_tr} if hand_tr else {}))
    w.node('Tip', 'Model/Hand', 'Node3D', transform=T(0, tip, 0))
    w.node('Chest', 'Model', 'BoneAttachment3D', bone_name='"chest"', use_external_skeleton='true', external_skeleton=sk)
    if lamp: w.node('Lamp', 'Model/Chest', 'OmniLight3D', transform=T(0, .1, .5), light_color='Color(%s, 1)' % lamp[0], light_energy=lamp[1], omni_range=lamp[2])
    if extra: extra(w)
    w.save('scenes/enemies/%s.tscn' % name)


enemy_kind('sentinel', 'THE CLOCKWORK SENTINEL', ['sent_1', 'sent_slam', 'sent_thrust', 'sent_spin', 'sent_brood', 'sent_rain'], health=1000.0, poise=260.0, small='false', steady='true', girth=.55, sight=40.0, leash=99.0, stalk=2.2, hurry=4.2, keep_distance=3.6, rest_min=.7, rest_max=1.5, open_seconds=4.5, colour='Color(1, 0.52, 0.16, 1)', crowd='&"boss"')
body('sentinel', 'enemies/boss', 'Sentinel', 1.7, 'pendulum_staff', 1.2, lamp=('1, 0.7, 0.32', 2.6, 7.0), roar='roar', turn_lines='PackedStringArray("IT IS STRIKING THE HALF HOUR.", "IT IS STRIKING TWELVE.")')
enemy_kind('archivist', 'THE ARCHIVIST', ['page_throw', 'page_step', 'page_jab'], health=150.0, poise=80.0, sight=18.0, sight_angle=170.0, leash=30.0, stalk=1.9, hurry=3.4, keep_distance=6.5, rest_min=.9, rest_max=1.8, colour='Color(0.86, 0.16, 0.2, 1)', crowd='&"pages"', at_once=1)
body('archivist', 'enemies/enemy', 'Archivist', 1.04, 'long_pen', 1.1)
enemy_kind('keeper', 'THE MEMORY KEEPER', ['keep_1', 'keep_pages', 'keep_rain', 'keep_step', 'keep_ring', 'keep_storm'], health=1150.0, poise=270.0, small='false', steady='true', girth=.5, sight=40.0, leash=99.0, stalk=2.0, hurry=4.0, keep_distance=4.2, rest_min=.7, rest_max=1.5, open_seconds=4.5, colour='Color(0.9, 0.14, 0.2, 1)', crowd='&"boss"')
body('keeper', 'enemies/boss', 'Keeper', 1.75, 'feather_scythe', 1.05, lamp=('1, 0.7, 0.5', 2.0, 7.0), roar='roar', turn_lines='PackedStringArray("SHE IS READING MY NAME. IT IS A LONG ENTRY.", "EVERY DRAWER HAS COME OPEN.")')
enemy_kind('diver', 'THE BRONZE DIVER', ['dive_thrust', 'dive_1', 'dive_slam'], health=300.0, poise=170.0, sight=14.0, stalk=1.6, hurry=3.0, keep_distance=2.8, rest_min=.9, rest_max=1.7, colour='Color(0.3, 0.95, 0.85, 1)')
body('diver', 'enemies/enemy', 'Diver', 1.10, 'harpoon', 1.15, lamp=('0.5, 1, 0.85', 1.2, 4.5))
enemy_kind('warden', 'THE DEEPWATER WARDEN', ['ward_1', 'ward_slam', 'ward_thrust', 'ward_rain', 'ward_spin', 'ward_shot'], health=1350.0, poise=300.0, small='false', steady='true', girth=.65, sight=40.0, leash=99.0, stalk=2.0, hurry=4.0, keep_distance=3.9, rest_min=.7, rest_max=1.5, open_seconds=4.5, colour='Color(0.3, 0.95, 0.85, 1)', crowd='&"boss"')
body('warden', 'enemies/boss', 'Warden', 1.85, 'anchor', .9, lamp=('0.5, 1, 0.8', 3.0, 9.0), roar='roar', turn_lines='PackedStringArray("THE WATER REMEMBERS HIM BETTER THAN I DO.", "HE IS STILL TRYING TO BRING THEM UP.")')
enemy_kind('enforcer', 'THE ENFORCER', ['enf_1', 'enf_step'], health=210.0, poise=120.0, sight=18.0, leash=30.0, stalk=2.6, hurry=5.0, keep_distance=3.0, rest_min=.7, rest_max=1.4, colour='Color(1, 0.5, 0.85, 1)')
body('enforcer', 'enemies/enemy', 'Enforcer', 1.06, 'splinter', .9)


def halo(w):        # the hands he gathered in his own cycle
    for i, h in enumerate(('ember', 'ink', 'storm', 'tide')):
        a = (-54, -18, 18, 54)[i]
        w.node('Halo%d' % i, 'Model/Chest', inst='res://assets/weapons/hand_%s.glb' % h, transform=T(0, .05, -.42, 0, 0, a, .78))


enemy_kind('architect', 'THE ARCHITECT', ['arch_1', 'arch_step', 'arch_away', 'arch_darts', 'arch_ring', 'arch_sweep', 'arch_rain', 'arch_fan'], health=1500.0, poise=280.0, small='false', steady='true', girth=.1, sight=40.0, leash=99.0, stalk=2.8, hurry=5.0, keep_distance=3.6, rest_min=.45, rest_max=1.1, open_seconds=4.0, colour='Color(0.95, 0.8, 1, 1)', crowd='&"boss"')
body('architect', 'enemies/boss', 'Architect', 1.12, 'escapement', 1.1, lamp=('1, 0.85, 0.6', 1.6, 6.0), extra=halo, roar='roar', turn_lines='PackedStringArray("YOU ALWAYS LEAD WITH THAT HAND. SO DID I.", "I HAVE DONE THIS THIRTY-TWO TIMES, ELIAS.")')


# ------------------------------------------------------------ helpers for places
mv('hammer_blow', 'slam', 'MELEE', (100, 100, 100), damage=14)


class Here:
    """One region scene and the things every region has."""

    def __init__(self, node, ident, title, looks, sky, script='core/region', fall=-11.0, ambient=1.0, music='', **kv):
        self.s = B.q = Scene()
        s = self.s
        paths = ('cradle', 'anvil', 'winch', 'other') if kv.pop('paths_', 0) else ()
        if paths: kv.update(cradle='NodePath("TheChoice/Loop")', anvil='NodePath("TheChoice/Break")', winch='NodePath("TheChoice/Return")', other='NodePath("TheChoice/Architect/Talk")')
        s.node(node, None, 'Node3D', paths=paths, script=B.SC(s, script), id='&"%s"' % ident, title='"%s"' % title, looks=looks_of(s, looks), sky=sky, fall_limit=fall, ambient=ambient, music='&"%s"' % music, **kv)
        B.TO, B.ball = B.SC(s, 'timeline/temporal_object'), s.subres('SphereShape3D', radius=.6)
        s.node('Spawns', '.', 'Node3D')

    def spawn(self, name, x, y, z, yaw=0):
        self.s.node(name, 'Spawns', 'Marker3D', transform=T(x, y, z, yaw))

    def door(self, name, parent, tr, to, spawn='start', **kv):
        s = self.s
        kw = {k: '&"%s"' % v if k in ('needs_fact', 'unless_fact', 'sets_fact') else '"%s"' % v for k, v in kv.items()}
        n = s.node(name, parent, 'Area3D', transform=tr, script=B.SC(s, 'interaction/door'), to='&"%s"' % to, spawn='&"%s"' % spawn, **kw)
        s.node('Shape', n, 'CollisionShape3D', shape=B.ball)

    def clock(self, name, tr):
        s = self.s
        h = s.node(name, '.', 'Node3D', transform=tr)
        s.node('Model', h, inst='res://assets/props/clock_post.glb')
        n = s.node('Set', h, 'Area3D', transform=T(0, 1.0, .5), script=B.SC(s, 'interaction/clock_post'), prompt='"SET YOURSELF BY THE CLOCK"', says='"IT IS RIGHT, AS FAR AS IT KNOWS. SO AM I."')
        s.node('Shape', n, 'CollisionShape3D', shape=B.ball)
        light('Light', h, T(0, 2.3, .5), '1, 0.78, 0.44', 1.4, 5)

    def person(self, *a, **kv):
        B.person(*a, **kv)

    def enemy(self, name, parent, kind, tr, fact, **kv):
        self.s.node(name, parent, inst='res://scenes/enemies/%s.tscn' % kind, transform=tr, fact='&"%s"' % fact, **kv)

    def arena(self, parent, boss, tr, fact, trigger, size, bars, back, opening, closing, gives, needs=''):
        """trigger and bars are Transforms in the arena's own place; bars stand only during the fight."""
        s = self.s
        a = s.node('Arena', parent, 'Node3D', paths=('boss', 'trigger', 'bars', 'back_at'), script=B.SC(s, 'combat/arena'), boss='NodePath("Boss")', trigger='NodePath("Trigger")', bars='[%s]' % ', '.join('NodePath("Bar%d")' % i for i in range(len(bars))), back_at='NodePath("Return")', opening='"%s"' % opening, closing='"%s"' % closing, gives='&"%s"' % gives, needs_fact='&"%s"' % needs)
        s.node('Boss', a, inst='res://scenes/enemies/%s.tscn' % boss, transform=tr, fact='&"%s"' % fact, dozes='true')
        s.node('Trigger', a, 'Area3D', transform=trigger, collision_layer=0, collision_mask=4); s.node('Shape', a + '/Trigger', 'CollisionShape3D', shape=s.subres('BoxShape3D', size='Vector3(%s)' % size))
        for i, (tr_, w) in enumerate(bars):
            b = s.node('Bar%d' % i, a, 'StaticBody3D', transform=tr_)
            s.node('Shape', b, 'CollisionShape3D', transform=T(0, 2.5, 0), shape=s.subres('BoxShape3D', size='Vector3(%g, 5, 0.4)' % w))
            for j in range(max(1, round(w / 2.4))):
                s.node('Model%d' % j, b, inst='res://assets/props/grille.glb', transform=T((j + .5) * w / max(1, round(w / 2.4)) - w / 2, 0, 0))
        s.node('Return', a, 'Marker3D', transform=back)

    def save(self, *names):
        B.puzzles(*names)
        self.s.save('scenes/environments/%s.tscn' % self.file)


def words(d):
    return '{%s}' % ', '.join('&"%s": "%s"' % kv for kv in d.items())
def spots(d):
    return '{%s}' % ', '.join('&"%s": Vector3(%g, %g, %g)' % (k, *v) for k, v in d.items())


from regions_data import build
build(globals())
