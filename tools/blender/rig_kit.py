"""One skeleton for everybody of human shape, and two ways to move it: by angles, or from the CC0 motion file.
Characters face -Y; their left is +X. Clips are in seconds and baked at 60 frames a second."""
import gzip, json, math, os
from ink_kit import *
from mathutils import Quaternion

FPS = 60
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
        'curl' + n: ((s * .276, -.036, .855), (s * .266, -.042, .81), 'hand' + n),
        'curl2' + n: ((s * .264, -.042, .81), (s * .246, -.044, .775), 'curl' + n),
        'thigh' + n: ((s * .09, 0, .96), (s * .10, -.01, .52), 'hips'),
        'shin' + n: ((s * .10, -.01, .52), (s * .10, .02, .10), 'thigh' + n),
        'foot' + n: ((s * .10, .02, .10), (s * .11, -.14, .02), 'shin' + n),
        'tail' + n: ((s * .09, .13, .98), (s * .12, .17, .68), 'hips'),
        'tail2' + n: ((s * .12, .17, .68), (s * .13, .19, .40), 'tail' + n),
        'side' + n: ((s * .17, -.02, .98), (s * .22, -.04, .68), 'hips'),
        'side2' + n: ((s * .22, -.04, .68), (s * .24, -.05, .42), 'side' + n),
        'scarf' + n: ((s * .05, .13, 1.53), (s * .09, .24, 1.28), 'chest'),
    })
BONES['blade'] = ((-.262, -.036, .845), (-.262, -.136, .845), 'handR')     # points along whatever the right hand grips
CLOTH = [b + n for n in 'LR' for b in ('tail', 'tail2', 'side', 'side2', 'scarf')]
S, TAU = math.sin, math.tau


def R(x=0, y=0, z=0):
    return Matrix.Rotation(math.radians(z), 3, 'Z') @ Matrix.Rotation(math.radians(y), 3, 'Y') @ Matrix.Rotation(math.radians(x), 3, 'X')


def frame(a, b):
    a = Vector(a).normalized()
    b = Vector(b)
    b = (b - a * a.dot(b)).normalized()
    return Matrix((a, b, a.cross(b))).transposed()


def arc(a, b):
    return Vector(a).rotation_difference(Vector(b)).to_matrix()


class Rig:
    def __init__(self, name):
        bpy.context.scene.render.fps = FPS
        self.data = bpy.data.armatures.new('Rig')
        self.ob = bpy.data.objects.new(name, self.data)
        bpy.context.scene.collection.objects.link(self.ob)
        bpy.context.view_layer.objects.active = self.ob
        bpy.ops.object.mode_set(mode='EDIT')
        for n, (h, t, par) in BONES.items():
            b = self.data.edit_bones.new(n)
            b.head, b.tail = h, t
            if par:
                b.parent = self.data.edit_bones[par]
        bpy.ops.object.mode_set(mode='OBJECT')
        self.rest = {b.name: b.matrix_local.to_3x3() for b in self.data.bones}
        for b in self.ob.pose.bones:
            b.rotation_mode = 'QUATERNION'
        m = json.load(gzip.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'motion_cc0.json.gz'), 'rt'))
        self.clips, self.src_hips = m['clips'], Vector(m['rest_hips'])
        # our hanging arms are first turned to where the source's arms rest, then its motion is added
        self.align = {}
        for n in self.rest:
            if n in m['rest_dir']:
                h, t, _ = BONES[n]
                self.align[n] = arc(Vector(t) - Vector(h), m['rest_dir'][n])
        self.grip = {n: frame((0, -1, 0), Vector(BONES['hand' + n][1]) - Vector(BONES['hand' + n][0])) for n in 'LR'}

    def bind(self, body):
        mod = body.modifiers.new('Rig', 'ARMATURE')
        mod.object = self.ob

    # -- poses: {bone: 3x3 turn away from rest, in the body's space}, hip offset
    def angles(self, rots, off=(0, 0, 0)):
        """Angles are given relative to the parent; returns whole-body turns."""
        out = {}
        for n, (h, t, par) in BONES.items():
            own = R(*rots.get(n, (0, 0, 0)))
            out[n] = (out[par] @ own) if par else own
        return out, Vector(off)

    def source(self, clip, f, sway=1.0):
        fr = self.clips[clip]
        f = max(0, min(len(fr) - 1, f))
        i = min(int(f), len(fr) - 1)
        j, k = min(i + 1, len(fr) - 1), f - i
        A, B = fr[i], fr[j]

        def mixq(n):
            a, b = Quaternion(A['q'][n]), Quaternion(B['q'][n])
            return a.slerp(b if a.dot(b) >= 0 else -b, k).to_matrix()
        out = {'root': Matrix.Identity(3)}
        for n in A['q']:
            out[n] = mixq(n) @ self.align.get(n, Matrix.Identity(3))
        for n in 'LR':
            u, v = Vector(A['h'][n]), Vector(B['h'][n])
            g = u.lerp(v, k) if len(u) == 3 else None
            va = [x + (y - x) * k for x, y in zip(A['h'][n], B['h'][n])]
            out['hand' + n] = frame(va[:3], va[3:]) @ self.grip[n].inverted()
        out['blade'] = out['handR'].copy()
        p = Vector(A['p']).lerp(Vector(B['p']), k) - self.src_hips
        return out, Vector((p.x * sway, p.y * sway, p.z * .98))

    def fill(self, pose, curl=(20, 78)):
        """Gives every bone a turn: what a pose leaves out follows its parent, and hands close."""
        for n, (h, t, par) in BONES.items():
            if n in pose or n in CLOTH:
                continue
            if n.startswith('curl'):
                side = n[-1]
                a = curl[0] if side == 'L' else curl[1]
                pose[n] = pose[par] @ R(0, a if side == 'L' else -a, 0)
            else:
                pose[n] = pose[par].copy() if par else Matrix.Identity(3)
        return pose

    def _cloth_goal(self, pose):
        """Where the coat would hang: down, unless a leg pushes it, never far through the body."""
        goal = {}
        hips = pose['hips']
        fwd = hips @ Vector((0, -1, 0))
        yaw = Matrix.Rotation(math.atan2(fwd.x, -fwd.y), 3, 'Z')
        for n, s in (('L', 1), ('R', -1)):
            leg = yaw.inverted() @ (pose['thigh' + n] @ Vector((0, 0, -1)))
            swing = math.degrees(math.atan2(-leg.y, max(.15, -leg.z)))        # forward is positive
            splay = math.degrees(math.atan2(leg.x * s, max(.15, -leg.z)))
            goal['side' + n] = (-max(0, swing) * .80 + 2, -s * max(0, splay) * .8)
            goal['side2' + n] = (-max(0, swing) * .45 + 2, -s * max(0, splay) * .6)
            goal['tail' + n] = (max(0, -swing) * .85, -s * max(0, splay) * .5)
            goal['tail2' + n] = (max(0, -swing) * 1.0 + 2, -s * max(0, splay) * .5)
            goal['scarf' + n] = (4, 0)
        return goal, yaw

    def clip(self, name, length, pose, loop=False, step=1, curl=(20, 78), cloth=True):
        """pose(t seconds) -> (whole-body turns, hip offset)."""
        frames = max(2, round(length * FPS))
        act = bpy.data.actions.new(name)
        self.ob.animation_data_create()
        self.ob.animation_data.action = act
        keys = []
        state, speed, last_hip, last_yaw = {}, {}, None, None
        run = list(range(0, frames + 1))
        for lap in ((0, 1) if loop and cloth else (1,)):
            for f in run:
                P, off = pose(f / FPS)
                P = self.fill(dict(P), curl)
                if cloth:
                    goal, yaw = self._cloth_goal(P)
                    hip = off.copy()
                    y = math.atan2(yaw[1][0], yaw[0][0])
                    push = (yaw.inverted() @ (hip - last_hip)) * FPS if last_hip is not None and f else Vector()
                    spin = ((y - last_yaw + math.pi) % TAU - math.pi) * FPS if last_yaw is not None and f else 0
                    last_hip, last_yaw = hip, y
                    for b, g in goal.items():
                        far = 1.5 if '2' in b or 'scarf' in b else 1.0
                        sx = 1 if b.endswith('L') else -1
                        # moving forward leaves the coat behind; turning swings it out
                        want = Vector((g[0] + max(-30, min(50, -push.y * 9 * far)) + push.z * 8 * far, g[1] - sx * min(40, abs(spin) * 3.2) * far - max(-25, min(25, push.x * 9 * far))))
                        if b not in state:
                            state[b], speed[b] = want.copy(), Vector((0, 0))
                        speed[b] += ((want - state[b]) * 260 / far - speed[b] * 21) / FPS
                        state[b] += speed[b] / FPS
                        turn = yaw @ R(state[b][0], state[b][1], 0)
                        par = P['chest'] if 'scarf' in b else P['hips']
                        q = (par.inverted() @ turn).to_quaternion()
                        if q.w < 0:
                            q.negate()
                        limit = math.radians(75 if 'scarf' in b else 68)
                        if q.angle > limit:
                            q = Quaternion(q.axis, limit)
                        P[b] = par @ q.to_matrix()
                else:
                    for b in CLOTH:
                        P.setdefault(b, P[BONES[b][2]].copy())
                if lap and (f % step == 0 or f == frames):
                    keys.append((f, P, off))
        if loop and cloth:
            keys[-1] = (frames, keys[0][1], keys[0][2])
        prev = {}
        for f, P, off in keys:
            for b in self.ob.pose.bones:
                par = BONES[b.name][2]
                rel = (P[par].inverted() @ P[b.name]) if par else P[b.name]
                m = self.rest[b.name]
                q = (m.inverted() @ rel @ m).to_quaternion()
                if b.name in prev and prev[b.name].dot(q) < 0:
                    q.negate()
                prev[b.name] = q.copy()
                b.rotation_quaternion = q
                b.keyframe_insert('rotation_quaternion', frame=f, group=b.name)
            h = self.ob.pose.bones['hips']
            h.location = self.rest['hips'].inverted() @ Vector(off)
            h.keyframe_insert('location', frame=f, group='hips')
        act.use_fake_user = True

    def track(self, marks, sway=1.0):
        """marks: [(seconds, clip, source frame)]. Within a clip time is bent to fit; between clips poses are blended."""
        def pose(t):
            a = marks[0]
            for b in marks[1:]:
                if t <= b[0]:
                    break
                a = b
            else:
                return self.source(a[1], a[2], sway)
            k = (t - a[0]) / max(1e-5, b[0] - a[0])
            if a[1] == b[1]:
                return self.source(a[1], a[2] + (b[2] - a[2]) * max(0, min(1, k)), sway)
            return mix(self.source(a[1], a[2], sway), self.source(b[1], b[2], sway), smooth(k))
        return pose


def smooth(k):
    k = max(0., min(1., k))
    return k * k * (3 - 2 * k)


def mix(a, b, k):
    P = {}
    for n in a[0]:
        if n in b[0]:
            P[n] = a[0][n].to_quaternion().slerp(b[0][n].to_quaternion(), k).to_matrix()
    return P, a[1].lerp(b[1], k)


def over(low, up, names=('spine', 'chest', 'neck', 'head', 'armL', 'armR', 'foreL', 'foreR', 'handL', 'handR', 'blade')):
    """Legs and hips of one pose, the rest of another."""
    P = dict(low[0])
    for n in names:
        if n in up[0]:
            P[n] = up[0][n]
    for n in ('curlL', 'curlR', 'curl2L', 'curl2R', *CLOTH, 'core', 'core_ring', 'core_hand'):
        P.pop(n, None)
    return P, low[1]


FLIP = Matrix.Diagonal((-1, 1, 1))
SWAP = lambda n: n[:-1] + {'L': 'R', 'R': 'L'}[n[-1]] if n[-1] in 'LR' else n


def mirror(pose):
    """The same pose done with the other hand."""
    return {SWAP(n): FLIP @ m @ FLIP for n, m in pose[0].items()}, Vector((-pose[1].x, pose[1].y, pose[1].z))


def bare(pose):
    """Leaves the coat and the fingers to the rules."""
    return {n: v for n, v in pose[0].items() if n not in CLOTH and 'curl' not in n}, pose[1]
