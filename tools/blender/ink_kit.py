"""Modelling kit for PARADOX. Run inside Blender.

Every polygon is stored with the information the ink shader draws from:
  UVMap  position on the face in metres
  Ink    x = distance to the nearest drawn edge, y = pattern + 0.9 * random
  Wash   flat colour
Blender axes: +Y is away from the player (Godot -Z), Z is up.
"""
import bpy, math, os, random
from mathutils import Matrix, Vector, noise

PLAIN, STONE, SHINGLE, PLANK = 0, 1, 2, 3
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))


def grey(v, warm=0.0):
    return (v * (1 + warm), v, v * (1 - warm))


def rot(deg, axis='Z'):
    return Matrix.Rotation(math.radians(deg), 4, axis)


def at(x=0, y=0, z=0):
    return Matrix.Translation((x, y, z))


class Part:
    """One exported object, built from polygons."""
    ROUND = False           # living things set this: boxes lose their corners and every skin is smoothed

    @staticmethod
    def _between(rows, closed):
        """Twice as many rows, along a curve that passes through the ones given."""
        m, out = len(rows), []
        P = [[Vector(p) for p in r] for r in rows]
        idx = (lambda i: i % m) if closed else (lambda i: max(0, min(m - 1, i)))
        for i in range(m if closed else m - 1):
            a, b, c, d = P[idx(i - 1)], P[i], P[idx(i + 1)], P[idx(i + 2)]
            out.append(b)
            row = []
            for A, B, C, D in zip(a, b, c, d):
                L = max((C - B).length, 1e-6)
                l0, l1 = max((B - A).length, 1e-6), max((D - C).length, 1e-6)
                v = (C - B) / L
                t0 = ((B - A) / l0 * L + v * l0) / (l0 + L) if l0 > 1e-5 else v
                t1 = (v * l1 + (D - C) / l1 * L) / (l1 + L) if l1 > 1e-5 else v
                row.append((B + C) / 2 + (t0 - t1) * L / 8)
            out.append(row)
        if not closed:
            out.append(P[-1])
        return out

    def _pebble(self, b, t, h, tone, pat, mat):
        """A box that has been handled for a hundred years."""
        w, d = b[1][0] - b[0][0], b[2][1] - b[1][1]
        k = .36 * min(w, d)
        v = min(k, h * .3)
        def outline(W, D, z, inset):
            x, y, r = W / 2 - inset, D / 2 - inset, max(k - inset, k * .3)
            return [(sx * (x - r) + math.cos(a) * r, sy * (y - r) + math.sin(a) * r, z) for q, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))) for a in (math.pi / 2 * q + math.pi / 4 * i for i in range(3))]
        W1, D1 = t[1][0] - t[0][0], t[2][1] - t[1][1]
        if min(W1, D1) < k * 1.2:
            return False
        f = lambda u: (w + (W1 - w) * u, d + (D1 - d) * u)
        self.loft([outline(*f(0), 0, v * .55), outline(*f(v / h), v, 0), outline(*f(1 - v / h), h - v, 0), outline(*f(1), h, v * .55)], tone, pat, mat, cap0=True, cap1=True, ring_lines=(2,) if min(w, d) > .05 else (), fine=False)
        return True

    def __init__(self, name, wobble=0.0, seed=1):
        self.name, self.wobble = name, wobble
        self.rng = random.Random(seed)
        self.stack = [Matrix()]
        self.tris = {}          # material -> list of (points, normals, uvs, inks, colour, weights)
        self.seed = None        # fixed wash for a whole part instead of one per face
        self.weight = None      # function(point) -> {bone: weight}
        self.pivot = Vector()

    # transforms -----------------------------------------------------------
    def push(self, m):
        self.stack.append(self.stack[-1] @ m)
        return self

    def pop(self):
        self.stack.pop()

    def __enter__(self):
        return self

    def __exit__(self, *a):
        self.pop()

    def _pt(self, p):
        w = self.stack[-1] @ Vector(p)
        if self.wobble:
            w += noise.noise_vector(w * 0.37 + Vector((3.1, 7.7, 1.3))) * self.wobble
        return w

    # faces ----------------------------------------------------------------
    def poly(self, pts, tone=.4, pat=PLAIN, sharp=None, normals=None, mat='Ink', uvs=None):
        """A convex polygon. `sharp` says which edges get a pen line."""
        P = [self._pt(p) for p in pts]
        n = len(P)
        nrm = Vector()
        for i in range(n):
            nrm += P[i].cross(P[(i + 1) % n])
        if nrm.length < 1e-9:
            return
        nrm.normalize()
        rotm = self.stack[-1].to_3x3()
        N = [(rotm @ Vector(q)).normalized() for q in normals] if normals else [nrm] * n
        if uvs is None:
            if abs(nrm.z) > .8:
                uvs = [(p.x, p.y) for p in P]
            else:
                t = Vector((-nrm.y, nrm.x, 0)).normalized()
                b = nrm.cross(t)
                uvs = [(p.dot(t), p.dot(b)) for p in P]
        sharp = sharp or [True] * n
        c = sum(P, Vector()) / n
        cn = sum(N, Vector()).normalized()
        cu = (sum(u[0] for u in uvs) / n, sum(u[1] for u in uvs) / n)
        code = pat + .9 * (self.rng.random() if self.seed is None else self.seed)
        col = tone if isinstance(tone, tuple) else grey(tone)
        out = self.tris.setdefault(mat, [])
        # Every corner knows its distance to the nearest drawn edge, so a line that runs
        # past an unlined neighbour is not clipped at the triangle boundary.
        drawn = [(P[i], P[(i + 1) % n]) for i in range(n) if sharp[i] and (P[(i + 1) % n] - P[i]).length > 1e-7]

        def dist(q):
            best = .6
            for a, b in drawn:
                e = b - a
                best = min(best, (q - (a + e * max(0, min(1, (q - a).dot(e) / e.dot(e))))).length)
            return best
        W = self.weight

        def tri(p, q, k):
            out.append(((p[0], q[0], c), (p[1], q[1], cn), (p[2], q[2], cu), [(v * fine, code) for v in k], col,
                        [W(v) for v in (p[0], q[0], c)] if W else None))
        dc = dist(c)
        # Small faces get a proportionally finer pen.
        fine = max(1.0, (.060 if mat == 'Ink' else .016) / max(dc, 1e-4)) if drawn else 1.0
        for i in range(n):
            j = (i + 1) % n
            if (P[j] - P[i]).length < 1e-7:
                continue
            A, B_ = (P[i], N[i], uvs[i]), (P[j], N[j], uvs[j])
            if sharp[i]:
                e = P[j] - P[i]
                tri(A, B_, (0, 0, (c - P[i]).cross(e).length / e.length))
                continue
            da, db = dist(P[i]), dist(P[j])
            mid = (P[i] + P[j]) / 2
            dm = dist(mid)
            if dm > (da + db) / 2 + 1e-4:
                M = (mid, (N[i] + N[j]).normalized(), tuple((u + v) / 2 for u, v in zip(uvs[i], uvs[j])))
                tri(A, M, (da, dm, dc))
                tri(M, B_, (dm, db, dc))
            else:
                tri(A, B_, (da, db, dc))

    def hexa(self, b, t, tone=.4, pat=PLAIN, mat='Ink', bottom=False, top_tone=None):
        """Solid between two matching counter-clockwise outlines."""
        n = len(b)
        for i in range(n):
            j = (i + 1) % n
            self.poly([b[i], b[j], t[j], t[i]], tone, pat, mat=mat)
        self.poly(t, top_tone or tone, PLAIN if pat == STONE else pat, mat=mat)
        if bottom:
            self.poly(list(reversed(b)), tone, PLAIN, mat=mat)

    def box(self, c, s, tone=.4, pat=PLAIN, taper=1.0, mat='Ink', bottom=True, r=None):
        """Box standing on c (centre of its base), size s."""
        x, y, z = s[0] / 2, s[1] / 2, s[2]
        with self.push(at(*c) @ (r or Matrix())):
            b = [(-x, -y, 0), (x, -y, 0), (x, y, 0), (-x, y, 0)]
            t = [(p[0] * taper, p[1] * taper, z) for p in b]
            if Part.ROUND and mat != 'Glow' and min(s[0], s[1]) >= .016 and z >= .02 and self._pebble(b, t, z, tone, pat, mat):
                return
            self.hexa(b, t, tone, pat, mat, bottom)

    def beam(self, a, b, w, d=None, tone=.2, pat=PLAIN, mat='Ink', up=(0, 0, 1)):
        a, b = Vector(a), Vector(b)
        z = (b - a)
        L = z.length
        z.normalize()
        u = Vector(up)
        if abs(z.dot(u)) > .97:
            u = Vector((0, 1, 0))
        x = u.cross(z).normalized()
        y = z.cross(x)
        m = Matrix((x, y, z)).transposed().to_4x4()
        m.translation = a
        with self.push(m):
            self.box((0, 0, 0), (w, d or w, L), tone, pat, mat=mat)

    def extrude(self, outline, y0, y1, tone=.4, pat=PLAIN, mat='Ink', side_tone=None, smooth=False):
        """Convex outline in XZ (counter-clockwise seen from -Y), pushed from y0 to y1."""
        n = len(outline)
        f = [(x, y0, z) for x, z in outline]
        k = [(x, y1, z) for x, z in outline]
        self.poly(f, tone, pat, mat=mat)
        self.poly(list(reversed(k)), tone, pat, mat=mat)
        for i in range(n):
            j = (i + 1) % n
            self.poly([f[j], f[i], k[i], k[j]], side_tone or tone, PLAIN, mat=mat,
                      sharp=[True, not smooth, True, not smooth])

    def cyl(self, r0, r1, h, n=12, tone=.4, pat=PLAIN, smooth=True, mat='Ink', caps=True, top=True):
        if Part.ROUND:
            n, smooth = max(n, 20 if max(r0, r1) > .05 else 12), True
        a = [(math.cos(i * math.tau / n), math.sin(i * math.tau / n)) for i in range(n)]
        sl = (r0 - r1) / max(h, 1e-5)
        for i in range(n):
            p, q = a[i], a[(i + 1) % n]
            ns = None
            if smooth:
                ns = [(p[0], p[1], sl), (q[0], q[1], sl), (q[0], q[1], sl), (p[0], p[1], sl)]
            pts = [(p[0] * r0, p[1] * r0, 0), (q[0] * r0, q[1] * r0, 0), (q[0] * r1, q[1] * r1, h), (p[0] * r1, p[1] * r1, h)]
            if r1 < 1e-4:
                self.poly(pts[:3], tone, pat, [True, not smooth, not smooth], ns and ns[:3], mat)
            else:
                self.poly(pts, tone, pat, [True, not smooth, True, not smooth], ns, mat)
        if caps:
            if r1 > 1e-4:
                self.poly([(x * r1, y * r1, h) for x, y in a], tone, mat=mat)
            self.poly([(x * r0, y * r0, 0) for x, y in reversed(a)], tone, mat=mat)

    def ring(self, r_in, r_out, y0, y1, n=32, tone=.3, a0=0.0, a1=math.tau, mat='Ink', joints=0):
        """Flat ring standing in the XZ plane, facing -Y."""
        for i in range(n):
            s, e = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
            cs, sn, ce, se = math.cos(s), math.sin(s), math.cos(e), math.sin(e)
            full = abs(a1 - a0 - math.tau) < 1e-3
            j0 = bool(joints and i % joints == 0) or (not full and i == 0)
            j1 = bool(joints and (i + 1) % joints == 0) or (not full and i == n - 1)
            I0, O0, I1, O1 = (cs * r_in, sn * r_in), (cs * r_out, sn * r_out), (ce * r_in, se * r_in), (ce * r_out, se * r_out)
            v = lambda q, y: (q[0], y, q[1])
            self.poly([v(I0, y0), v(O0, y0), v(O1, y0), v(I1, y0)], tone, sharp=[j0, True, j1, True], mat=mat)
            self.poly([v(I1, y1), v(O1, y1), v(O0, y1), v(I0, y1)], tone, sharp=[j1, True, j0, True], mat=mat)
            self.poly([v(O0, y0), v(O0, y1), v(O1, y1), v(O1, y0)], tone, sharp=[j0, True, j1, True], mat=mat)
            self.poly([v(I0, y1), v(I0, y0), v(I1, y0), v(I1, y1)], tone, sharp=[j0, True, j1, True], mat=mat)
            if not full and i == 0:
                self.poly([v(I0, y0), v(I0, y1), v(O0, y1), v(O0, y0)], tone, mat=mat)
            if not full and i == n - 1:
                self.poly([v(O1, y0), v(O1, y1), v(I1, y1), v(I1, y0)], tone, mat=mat)

    def disc(self, r, y, n=32, tone=1.0, mat='Glow', r_hole=0.0):
        if r_hole:
            for i in range(n):
                s, e = math.tau * i / n, math.tau * (i + 1) / n
                self.poly([(math.cos(s) * r_hole, y, math.sin(s) * r_hole), (math.cos(s) * r, y, math.sin(s) * r),
                           (math.cos(e) * r, y, math.sin(e) * r), (math.cos(e) * r_hole, y, math.sin(e) * r_hole)],
                          tone, sharp=[False] * 4, mat=mat)
        else:
            self.poly([(math.cos(math.tau * i / n) * r, y, math.sin(math.tau * i / n) * r) for i in range(n)],
                      tone, sharp=[False] * n, mat=mat)

    def gear(self, R, teeth=14, thick=.4, tone=(.30, .25, .19), spokes=5, hub=.22, rim=.22, missing=()):
        """Gear in the XZ plane, centred on the current origin."""
        t2 = thick / 2
        root = R * .86
        self.ring(R * (1 - rim), root, -t2, t2, n=max(20, teeth), tone=tone)
        self.ring(R * (.93 - rim), R * (1 - rim), -t2 * .6, t2 * .6, n=24, tone=tuple(c * .7 for c in tone))
        for i in range(teeth):
            if i in missing:
                continue
            a = math.tau * i / teeth
            w = math.pi * R / teeth * .98
            with self.push(rot(-math.degrees(a), 'Y')):
                o = [(root * .97, -w / 2), (R * 1.03, -w * .31), (R * 1.03, w * .31), (root * .97, w / 2)]
                self.extrude(o, -t2, t2, tone)
        for i in range(spokes):
            with self.push(rot(360 * i / spokes + 9, 'Y')):
                self.extrude([(R * hub * .8, -R * .07), (R * (.95 - rim), -R * .045), (R * (.95 - rim), R * .045), (R * hub * .8, R * .07)],
                             -t2 * .7, t2 * .7, tone)
        self.ring(R * hub * .4, R * hub, -t2 * 1.25, t2 * 1.25, n=16, tone=tuple(c * 1.15 for c in tone))

    def loft(self, rings, tone=.3, pat=PLAIN, mat='Hull', closed=True, cap0=False, cap1=False, lines=(), ring_lines=(), flip=False, fine=True):
        """Smooth skin through rings of equal point count; `lines` are seam columns drawn in ink."""
        if Part.ROUND and fine:
            if len(rings[0]) <= 18 and closed:
                rings = [list(r) for r in zip(*self._between([list(c) for c in zip(*rings)], True))]
                lines = [j * 2 for j in lines]
            if len(rings) > 2:
                ring_lines = [i * 2 if isinstance(i, int) else i for i in ring_lines]
                rings = self._between(rings, False)
        m, n = len(rings), len(rings[0])
        R = [[Vector(p) for p in r] for r in rings]
        cols = n if closed else n - 1
        nm = [[Vector() for _ in range(n)] for _ in range(m)]
        for i in range(m - 1):
            for j in range(cols):
                k = (j + 1) % n
                f = (R[i][k] - R[i][j]).cross(R[i + 1][j] - R[i][j]) + (R[i + 1][k] - R[i][k]).cross(R[i + 1][k] - R[i + 1][j])
                for a, b in ((i, j), (i, k), (i + 1, j), (i + 1, k)):
                    nm[a][b] += f
        s = -1 if flip else 1
        for r in nm:
            for v in r:
                if v.length > 1e-9:
                    v.normalize()
                v *= s
        keep, self.seed = self.seed, self.rng.random()
        for i in range(m - 1):
            for j in range(cols):
                k = (j + 1) % n
                pts = [R[i][j], R[i][k], R[i + 1][k], R[i + 1][j]]
                ns = [nm[i][j], nm[i][k], nm[i + 1][k], nm[i + 1][j]]
                sh = [i in ring_lines or (i == 0 and 'start' in ring_lines), k in lines or (not closed and k == n - 1),
                      (i + 1) in ring_lines or (i == m - 2 and 'end' in ring_lines), j in lines or (not closed and j == 0)]
                if flip:
                    pts, ns, sh = pts[::-1], ns[::-1], [sh[2], sh[1], sh[0], sh[3]]
                self.poly(pts, tone, pat, sh, ns, mat)
        for yes, r, rev in ((cap0, R[0], True), (cap1, R[-1], False)):
            if yes:
                q = list(reversed(r)) if rev != flip else list(r)
                self.poly(q, tone, pat, [False] * n, None, mat)
        self.seed = keep

    # output ---------------------------------------------------------------
    def build(self, parent=None, origin=(0, 0, 0)):
        o3 = Vector(origin)
        verts, faces, nors, uvs, inks, cols, mats, wts = [], [], [], [], [], [], [], []
        names = list(self.tris)
        for mi, mat in enumerate(names):
            for P, N, U, K, C, W in self.tris[mat]:
                i = len(verts)
                verts += [p - o3 for p in P]
                faces.append((i, i + 1, i + 2))
                nors += N
                uvs += U
                inks += K
                cols += [C] * 3
                mats.append(mi)
                if W:
                    wts += W
        me = bpy.data.meshes.new(self.name)
        me.from_pydata(verts, [], faces)
        a = me.uv_layers.new(name='UVMap')
        b = me.uv_layers.new(name='Ink')
        c = me.color_attributes.new('Wash', 'FLOAT_COLOR', 'CORNER')
        for i in range(len(verts)):
            a.data[i].uv = uvs[i]
            b.data[i].uv = inks[i]
            c.data[i].color = (*cols[i], 1)
        me.color_attributes.active_color = c
        for mat in names:
            me.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
        me.polygons.foreach_set('material_index', mats)
        me.polygons.foreach_set('use_smooth', [True] * len(faces))
        me.normals_split_custom_set([tuple(n) for n in nors])
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        ob.location = o3
        if parent:
            ob.parent = parent
        if wts:
            groups = {}
            for i, w in enumerate(wts):
                tot = sum(w.values())
                for bone, v in w.items():
                    if v > 1e-4:
                        groups.setdefault(bone, ob.vertex_groups.new(name=bone) if bone not in ob.vertex_groups else ob.vertex_groups[bone]).add([i], v / tot, 'REPLACE')
        return ob


_cols = 0


def col_box(c, s, r=None):
    """Invisible collision box; c is the centre of its base."""
    global _cols
    _cols += 1
    p = Part('Col%d-convcolonly' % _cols)
    p.box(c, s, r=r)
    return p.build()


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 30


def export(rel, anim=False):
    path = os.path.join(ROOT, 'assets', rel + '.glb')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    src = os.path.join(ROOT, 'tools', 'blender', 'scenes')
    os.makedirs(src, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(src, os.path.basename(rel) + '.blend'), compress=True)
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_normals=True, export_tangents=False,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_yup=True,
                              export_animations=anim, export_animation_mode='ACTIONS' if anim else 'ACTIVE_ACTIONS',
                              export_apply=False)
    tris = sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH' and 'col' not in o.name)
    print('EXPORTED', rel, tris, 'triangles')
