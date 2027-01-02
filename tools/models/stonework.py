# Shared tools for everything we build out of stone in Blender. One unit is one stud.
import bmesh, bpy, math, random, sys
import numpy as np
from mathutils import Vector
PI = math.pi; R = random.uniform
def lin(h): return [((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 3294 for c in bytes.fromhex(h)]
def mix(a, b, k): return [x + (y - x) * k for x, y in zip(a, b)]
def paint():
    m = bpy.data.materials.new("m"); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
    a = n.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"; n.links.new(a.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .95; b.inputs["Specular IOR Level"].default_value = .08
    return m
def build(name, vs, fs, tint, bevel=0): # tint(centre, normal, number of the loose piece) gives the colour of a face
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs); o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(paint())
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    if bevel: b = o.modifiers.new("b", "BEVEL"); b.width, b.segments, b.limit_method, b.angle_limit = bevel, 1, "ANGLE", .6; bpy.ops.object.modifier_apply(modifier="b")
    root = list(range(len(me.vertices)))
    def find(i):
        while root[i] != i: root[i] = root[root[i]]; i = root[i]
        return i
    for e in me.edges: root[find(e.vertices[0])] = find(e.vertices[1])
    col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    for p in me.polygons:
        c = tint(p.center, p.normal, find(p.vertices[0]))
        for l in p.loop_indices: col.data[l].color = (*c, 1)
    return o
class Pile:
    def __init__(s): s.v, s.f = [], []
    def hexa(s, c): # 8 corners: four below, four above, both the same way round
        a, b, d, up = (Vector(c[i]) for i in (0, 1, 3, 4))
        if (b - a).cross(d - a).dot(up - a) < 0: c = c[3::-1] + c[:3:-1]
        n = len(s.v); s.v += [tuple(p) for p in c]; s.f += [tuple(n + i for i in q) for q in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7))]
    def block(s, x0, x1, y0, y1, z0, z1, j=.1, lean=0):
        j = min(j, (z1 - z0) * .2); s.hexa([(x + R(-j, j) * .6, y + R(-j, j), z + R(-j, j) * .5) for z in (z0, z1) for x, y in ((x0, y0 + (lean if z == z1 else 0)), (x1, y0 + (lean if z == z1 else 0)), (x1, y1), (x0, y1))])
    def course(s, x0, x1, y0, y1, z0, z1, w=2.7, skip=0): # one row of stones with uneven joints
        n = max(1, round((x1 - x0) / w)); cut = [x0] + [x0 + (x1 - x0) * (i + R(-.18, .18)) / n for i in range(1, n)] + [x1]
        for a, b in zip(cut, cut[1:]):
            if random.random() >= skip: o = R(-.14, .14); s.block(a + .04, b - .04, y0 + o, y1 + o, z0 + .03, z1 - .03)
    def lathe(s, prof, n, sx=1, sy=1, fold=lambda z, u: 1, at=(0, 0)): # rings of (radius, height) round an upright axis, closed at both ends
        i = len(s.v); s.v += [(at[0] + r * sx * fold(z, 2 * PI * k / n) * math.cos(2 * PI * k / n), at[1] + r * sy * fold(z, 2 * PI * k / n) * math.sin(2 * PI * k / n), z) for r, z in prof for k in range(n)]; m = len(prof)
        s.f += [(i + a * n + k, i + a * n + (k + 1) % n, i + (a + 1) * n + (k + 1) % n, i + (a + 1) * n + k) for a in range(m - 1) for k in range(n)] + [tuple(i + k for k in range(n))[::-1], tuple(i + (m - 1) * n + k for k in range(n))]
    def tile(s, P, z, tx=0, ty=0, deep=.4): # a flat stone with worn edges through the points P, seen from above
        cx, cy, n, i = sum(p[0] for p in P) / len(P), sum(p[1] for p in P) / len(P), len(P), len(s.v)
        for k, h in ((1 - .09, 0), (1, -.1), (1, -deep)): s.v += [(cx + (x - cx) * k, cy + (y - cy) * k, z + h + (x - cx) * tx + (y - cy) * ty) for x, y in P]
        s.f += [tuple(range(i, i + n))] + [(i + a * n + k, i + a * n + n + k, i + a * n + n + (k + 1) % n, i + a * n + (k + 1) % n) for a in (0, 1) for k in range(n)]
    def flag(g, A, B, C, D, low, t): # one worn slab, now and then cracked or with a corner gone
            if random.random() < .3: # cracked through, one half has settled
                L = lambda p, q, k, o=0: (p[0] + (q[0] - p[0]) * k + o, p[1] + (q[1] - p[1]) * k + o); k0, k1 = R(.3, .7), R(.3, .7); M, N_ = L(A, B, k0), L(D, C, k1); Q = L(M, N_, .5, R(-.35, .35)); gap = lambda p, q: L(p, q, .035)
                g.tile([A, gap(M, A), gap(Q, A), gap(N_, D), D], low + R(-.03, .03), R(-t, t), R(-t, t)); g.tile([gap(M, B), B, C, gap(N_, C), gap(Q, C)], low - R(0, .1), R(-.03, .03), R(-.03, .03))
            elif random.random() < .25: k = R(.15, .3); g.tile([A, B, (C[0] + (B[0] - C[0]) * k, C[1] + (B[1] - C[1]) * k), (C[0] + (D[0] - C[0]) * k, C[1] + (D[1] - C[1]) * k), D], low, R(-t, t), R(-t, t)) # a corner broken off
            else: g.tile([A, B, C, D], low, R(-t, t), R(-t, t))
def cull(o, hidden): # takes away the faces nobody can ever see
    me = o.data; b = bmesh.new(); b.from_mesh(me); bmesh.ops.delete(b, geom=[p for p in b.faces if hidden(p.calc_center_median(), p.normal)], context="FACES"); b.to_mesh(me); b.free()
STONE = [lin(h) for h in ("5d6272", "6b6f7d", "545a6b", "70707a", "626a78")]; MOSS, LEAF, IRON = [lin(h) for h in ("4f5a34", "59643a")], [lin(h) for h in ("3f5a2c", "4c6a33", "5d7a3a", "34492a", "6b6a34")], lin("26252b")
def stone(c, n, k):
    random.seed(k); base = mix(random.choice(STONE), lin("3c4250"), R(0, .35)); wet = max(0, 1 - c.z / 4) * .35
    base = mix(base, lin("363a40"), wet)
    return mix(base, random.choice(MOSS), .75) if n.z > .6 and random.random() < .6 else base


def green(c, n, k): random.seed(k); return mix(random.choice(LEAF), lin("22301c"), R(0, .4))
class Leaves:
    def __init__(s): s.v, s.f = [], []
    def leaf(s, p, n, size, turn, wide=1):
        n = Vector(n).normalized(); down = Vector((0, 0, -1)); d = (down - n * down.dot(n)); d = d.normalized() if d.length > .1 else Vector((R(-1, 1), R(-1, 1), 0)).normalized()
        w = n.cross(d); d, w = d * math.cos(turn) + w * math.sin(turn), w * math.cos(turn) - d * math.sin(turn); i = len(s.v); q = Vector(p)
        for a, b, c in ((-.1, 0, .05), (.25, .62, .1), (.62, .34, .26), (1.15, 0, .2), (.62, -.34, .26), (.25, -.62, .1), (.35, 0, .3)): s.v.append(tuple(q + d * a * size + w * b * wide * size + n * c * size))
        s.f.extend((i + 6, i + a, i + b) for a, b in ((0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 0)))
    def kite(s, p, n, size, turn, wide=.5): # a leaf for bushes: four triangles
        n = Vector(n).normalized(); d = n.cross(Vector((math.cos(turn), math.sin(turn), .01))).normalized(); w = n.cross(d); i = len(s.v); q = Vector(p)
        for a, b, c in ((0, 0, 0), (.42, wide, .02), (1.1, 0, -.12), (.42, -wide, .02), (.4, 0, .16)): s.v.append(tuple(q + d * a * size + w * b * size + n * c * size))
        s.f.extend((i + 4, i + a, i + b) for a, b in ((1, 0), (2, 1), (3, 2), (0, 3)))
DARK, BARK = lin("20242e"), [lin(h) for h in ("3a3029", "40352c", "332b26")]
PLAIN = set() # loose pieces of the object being built that get the plain colour of their kind
def S(n, p, t=None): PLAIN.clear(); PLAIN.update(getattr(p, "plain", ())); return build(n, p.v, p.f, t or wall)
def calm(x, z): return math.sin(x * .31 + 2.1) + math.sin(z * .23 + .6) + math.sin((x - z) * .17) > -.55 # where the plaster still holds and no stone shows
class Wall(Pile):
    def __init__(s): super().__init__(); s.plain = set()
    def face(s, x0, x1, y, z0, z1, deep=2.2, j=.07): # a stone in a wall: only what can be seen from inside, with worn edges
        if calm((x0 + x1) / 2, (z0 + z1) / 2): n = len(s.v); s.v += [(x0, y - .16, z0), (x1, y - .16, z0), (x1, y - .16, z1), (x0, y - .16, z1), (x0, y + 1, z0), (x1, y + 1, z0), (x1, y + 1, z1), (x0, y + 1, z1)]; s.f += [(n, n + 1, n + 2, n + 3), (n, n + 3, n + 7, n + 4), (n + 1, n + 5, n + 6, n + 2), (n + 3, n + 2, n + 6, n + 7), (n, n + 4, n + 5, n + 1)]; s.plain |= set(range(n, n + 8)); return
        j = lambda: R(-.07, .07); y += R(-.22, .12); e = .16; n = len(s.v); x0 += .05; x1 -= .05; z0 += .05; z1 -= .05
        s.v += [(x + j() * .5, y + deep, z) for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1))] + [(x, y + e, z) for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1))] + [(x + j(), y + j(), z + j()) for x, z in ((x0 + e, z0 + e), (x1 - e, z0 + e), (x1 - e, z1 - e), (x0 + e, z1 - e))]
        s.f += [tuple(n + i for i in (8, 9, 10, 11))] + [(n + a + k, n + a + (k + 1) % 4, n + b + (k + 1) % 4, n + b + k) for a, b in ((0, 4), (4, 8)) for k in range(4)]
    def rows(s, x0, x1, y, z0, z1, hole=lambda z: 0, w=4, mid=0, lo=2, hi=3): # courses from x0 to x1 round a hole as wide as hole(z) on both sides of mid
        z = z0
        while z < z1 - .3:
            h = R(lo, hi); h = z1 - z if z1 - z - h < 1 else h; q = max(hole(z), hole(z + h)) if hole(z) and hole(z + h) else max(hole(z + .05), 0)
            for a, b in ([(x0, mid - q), (mid + q, x1)] if q else [(x0, x1)]):
                if b - a < .5: continue
                n = max(1, round((b - a) / w)); cut = [a] + [a + (b - a) * (i + R(-.2, .2)) / n for i in range(1, n)] + [b]
                for c, d in zip(cut, cut[1:]): s.face(c, d, y, z, z + h)
            back = max(hole(z + h) - 1.2, 0) if hole(z + h) else 0
            for a, b in ([(x0, mid - back), (mid + back, x1)] if back else [(x0, x1)]): i = len(s.v); s.v += [(a, y + .4, z), (b, y + .4, z), (b, y + .4, z + h), (a, y + .4, z + h)]; s.f.append((i, i + 1, i + 2, i + 3)); s.plain |= set(range(i, i + 4)) # no light through the joints
            z += h
class Arch: # pointed, half wide, springing at z
    def __init__(s, half, z, rad, ring): s.half, s.z, s.rad, s.ring, s.off = half, z, rad, ring, rad - half; s.end = math.acos(s.off / rad); s.top = z + math.sqrt(rad ** 2 - s.off ** 2)
    def reach(s, z, more=0):
        r = s.rad + more; h = z - s.z
        return s.half + more if h <= 0 else (max(0, math.sqrt(r * r - h * h) - s.off) if h < r else 0)
    def stones(s, g, mid, y0, y1, n=8, steps=((0, .55, 0), (.55, 1, -.8))): # wedge by wedge; each ring stands further out than the one below
        for sd in (-1, 1):
            for i in range(n):
                a0, a1 = s.end * i / n, s.end * (i + 1) / n - .01
                for k0, k1, d in steps:
                    P = [((r * math.cos(a) - s.off) * sd + mid, s.z + r * math.sin(a)) for r, a in ((s.rad + s.ring * k0, a0), (s.rad + s.ring * k1 + R(-.08, .1), a0), (s.rad + s.ring * k1, a1), (s.rad + s.ring * k0, a1))]
                    c = [(x + R(-.05, .05), y + R(-.06, .06), z + R(-.05, .05)) for y in (y0 + d, y1) for x, z in P]; g.hexa(c if sd < 0 else c[:4][::-1] + c[4:][::-1])
    def jamb(s, g, mid, y0, y1, z0): # the sides it stands on, and the stone under its foot
        for sd in (-1, 1):
            z = z0
            while z < s.z - .2:
                h = R(1.9, 2.7); h = s.z - z if s.z - z - h < .9 else h
                for k0, k1, d in ((0, .55, 0), (.55, 1, -.8)): a, b = sorted((mid + sd * (s.half + s.ring * k0), mid + sd * (s.half + s.ring * k1))); g.block(a + .02, b - .02, y0 + d, y1, z + .03, z + h - .03, .06)
                z += h
            a, b = sorted((mid + sd * (s.half - .35), mid + sd * (s.half + s.ring + .3))); g.block(a, b, y0 - 1.15, y1, s.z - .7, s.z + .3, .05)
def blade(g, p, a, h, lean, w, n=2): # one blade of grass that bends over under its own weight
    o, s_ = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0)) * w; i = len(g.v)
    for k in range(n): u = k / n; q = p + o * lean * u ** 1.8 + Vector((0, 0, h * (u - .3 * u ** 3))); g.v += [tuple(q - s_ * (1 - u * .6)), tuple(q + s_ * (1 - u * .6))]
    g.v.append(tuple(p + o * lean + Vector((0, 0, h * .68)))); g.f += [(i + 2 * k, i + 2 * k + 1, i + 2 * k + 3, i + 2 * k + 2) for k in range(n - 1)] + [(i + 2 * n - 2, i + 2 * n - 1, i + 2 * n)]
def meadow(n, wide, h0, h1, lean, w):
    g = Pile()
    for _ in range(n): a, r = R(0, 2 * PI), R(0, 1) ** .6 * wide; blade(g, Vector((math.cos(a) * r, math.sin(a) * r * .7, 0)), R(0, 2 * PI), R(h0, h1) * (1.15 - .5 * r / wide), R(.3, 1) * lean, R(.7, 1.2) * w)
    return both(g)
def both(g): # a second skin for the back of every blade, so both sides can have a normal that points up
    n = len(g.v); g.v += g.v[:]; g.f += [tuple(n + i for i in q)[::-1] for q in g.f]; return g
def fern():
    l = Leaves()
    for k in range(8):
        a = 2 * PI * k / 8 + R(-.25, .25); L = R(2, 3.4)
        for i in range(1, 6): u = i / 6; q = Vector((math.cos(a) * L * u, math.sin(a) * L * u, .3 + 2.5 * u - 2.1 * u * u)); [l.kite(q, (math.cos(a) * .3, math.sin(a) * .3, 1), 1.25 * (1.1 - u * .75), a + (0 if sd > 0 else PI) + sd * .5, .3) for sd in (-1, 1)]
    return both(l)
def bush(): # broad leaves in a few round heaps
    l = Leaves()
    for cx, cy, cz, r in ((0, 0, 1.5, 1.9), (1.9, .4, 1.1, 1.4), (-1.7, .6, 1.2, 1.5), (.4, .5, 2.9, 1.2)):
        for _ in range(int(24 * r)): n = Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(.3, 1))).normalized(); l.kite(Vector((cx, cy, cz)) + n * r * R(.7, 1.05), n + Vector((0, 0, .7)), R(.9, 1.5), R(0, 6.3), .42)
    return l
def weed(): # tall stalks with leaves, some of them in pale flower
    l = Leaves(); l.plain = set()
    for k in range(7):
        x, y, h = R(-1.9, 1.9), R(-.9, .9), R(2.8, 5.6); a = R(0, 6.3); lean = R(.2, .9); at = lambda u: Vector((x + math.cos(a) * lean * u * u, y + math.sin(a) * lean * u * u, h * u))
        for s_ in ((.05, 0), (0, .05)): i = len(l.v); w = Vector((*s_, 0)); l.v += [tuple(p) for p in (at(0) - w, at(0) + w, at(1) + w * .4, at(1) - w * .4)]; l.f.append((i, i + 1, i + 2, i + 3))
        for j in range(7): u = .12 + j * .1; b = j * 2.4 + k; l.kite(at(u), (math.cos(b) * .5, math.sin(b) * .5, 1), 1.35 * (1.15 - u), b + PI / 2, .34)
        if k % 2 == 0:
            i = len(l.v)
            for j in range(9): u = .78 + j * .03; b = j * 2.4; l.kite(at(u), (math.cos(b), math.sin(b), .5), .42 * (1.5 - u), b + PI / 2, .6)
            l.plain |= set(range(i, len(l.v)))
    return l
def planks(): # broken furniture and boards, trodden into the dirt
    g = Pile()
    for x, y, a, l, w, z in ((-.6, .2, .25, 3.1, .42, 0), (.4, -.5, .55, 2.6, .4, .22), (.9, 1.3, -.1, 2.1, .36, 0), (3.4, .6, 1.2, .9, .4, 0), (-3.6, -1.3, 2.3, .8, .34, 0), (-1.2, -2.1, .05, 1.5, .24, 0)):
        c, s_ = math.cos(a), math.sin(a); P = [(-l, -w), (0, -w), (l + R(-.1, .5), -w * .8), (l - R(.15, .5), 0), (l + R(-.2, .3), w), (0, w), (-l - R(-.1, .5), w * .7), (-l + R(.1, .35), 0)]; i = len(g.v); tl = R(-.05, .05)
        g.v += [(x + c * p - s_ * q, y + s_ * p + c * q, z + h + p * tl) for h in (-.1, .2) for p, q in P]; n = len(P); g.f += [tuple(range(i + n, i + 2 * n))] + [(i + k, i + (k + 1) % n, i + n + (k + 1) % n, i + n + k) for k in range(n)]
    return g
def shards(): # bits of tile and small stones
    g = Pile()
    for k in range(15):
        a, r, w = R(0, 6.3), R(0, 1) ** .6 * 4.6, R(.2, .85); x, y, n = math.cos(a) * r, math.sin(a) * r, random.choice((3, 4, 5)); o = R(0, 6)
        g.tile([(x + math.cos(o + 2 * PI * j / n) * w * R(.7, 1.1), y + math.sin(o + 2 * PI * j / n) * w * R(.7, 1.1)) for j in range(n)], R(.08, .22) if k < 12 else w * .7, R(-.16, .16), R(-.16, .16), .5)
    return g
def rubble(): # whole blocks that fell off the wall, highest at the back (+Y)
    g = Pile(); lie = []
    def rock(x, y, z, w, h):
        a = R(0, 3); c, s_ = math.cos(a), math.sin(a); tx, ty = R(-.16, .16), R(-.16, .16)
        g.hexa([(x + c * p * w - s_ * q * w * .7, y + s_ * p * w + c * q * w * .7, z + zz * h + p * tx * w + q * ty * w) for zz in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    for _ in range(300):
        w = R(.7, 1.7); x, y = R(-5.5, 5.5), R(-6, .8)
        if len(lie) < 11 and y > -6 + abs(x) * .7 and all(math.hypot(x - a, y - b) > (w + c) * .95 for a, b, c in lie): lie.append((x, y, w)); rock(x, y, -.15, w, w * R(.9, 1.3))
    for x, y, w, z in ((-1.2, -.2, 1.5, 1.5), (1.6, -.4, 1.2, 1.4), (.2, .3, 1.1, 2.9)): rock(x, y, z, w, w * 1.1)
    return g
def flags_(w, l, z=lambda y: 0, gap=.05): # worn slabs in rows along +Y
    g = Pile(); y = 0
    while y < l - .5:
        d = R(3.4, 4.8); d = d if l - y - d > 2 else l - y; n = round(w / R(4, 5)); cut = [-w / 2] + [-w / 2 + w * (k + R(-.2, .2)) / n for k in range(1, n)] + [w / 2]
        for a, b in zip(cut, cut[1:]):
            if random.random() >= gap: k = R(-.1, .08); g.block(a + .07, b - .07, y + .07, y + d - .07, z(y) - 2.2, z(y) + k, .06)
        y += d
    return g
class Wood(Pile):
    def tube(s, P, r0, r1, n=7): # a limb through the points, thinner towards the end
        i0 = len(s.v); m = len(P)
        for i, p in enumerate(P):
            d = (P[min(i + 1, m - 1)] - P[max(i - 1, 0)]).normalized(); u = d.cross(Vector((.3, .2, 1)) if abs(d.z) < .8 else Vector((1, .2, 0))).normalized(); w = d.cross(u); r = r0 + (r1 - r0) * (i / (m - 1)) ** .8
            s.v += [tuple(p + (u * math.cos(2 * PI * k / n) + w * math.sin(2 * PI * k / n)) * r * R(.86, 1.14)) for k in range(n)]
        s.f += [(i0 + i * n + k, i0 + i * n + (k + 1) % n, i0 + (i + 1) * n + (k + 1) % n, i0 + (i + 1) * n + k) for i in range(m - 1) for k in range(n)] + [tuple(i0 + k for k in range(n))[::-1], tuple(i0 + (m - 1) * n + k for k in range(n))]
def wood(c, n, k): random.seed(k + int(c.z / 3)); b = mix(random.choice(BARK), lin("4a4238"), R(0, .25)); return mix(b, random.choice(MOSS), .7) if n.z > .45 and random.random() < .75 else b
PLASTER = mix(STONE[0], lin("3c4250"), .3)
def wall(c, n, k): random.seed(k); b = mix(PLASTER, lin("33383f"), .22 + .16 * math.sin(c.x * .2 + c.z * .13) + R(0, .04)) if k in PLAIN else stone(c, n, k); b = mix(b, lin("3a4038"), max(0, 1 - c.z / 11) * .5); return mix(b, DARK, .55) if c.y > 2.6 else b
def vault(c, n, k): random.seed(k); return mix(STONE[0], lin("2f333d"), R(.42, .58))
def flag(c, n, k):
    if k in PLAIN: return mix(lin("29251c"), lin("262d19"), .5 + .5 * math.sin(c.x * .35 + 1) * math.sin(c.y * .3)) # trodden earth and moss under the stones
    random.seed(k); b = mix(lin(random.choice(("4b4843", "454340", "524e47"))), lin("1c1b19"), R(.4, .7)); return mix(b, lin("2b301d"), R(.4, .8)) if random.random() < .36 else b
def leafy(c, n, k): random.seed(k); return mix(lin("b9b184"), lin("85805a"), R(0, .6)) if k in PLAIN else mix(random.choice(LEAF[:4]), lin("10170d"), min(.88, R(.4, .68) + max(0, .3 - c.z / 5)))
def debris(c, n, k): random.seed(k); return mix(lin(random.choice(("3a2c22", "322822", "403429"))), lin("171311"), R(.25, .65))
def soft(c, n, k): random.seed(k); return mix(lin(random.choice(("2f4219", "384a1c", "28391a", "474b22"))), lin("10180b"), max(0, .8 - c.z / 2))
def finish(gear, keep): # normals, then the lines MID (for Hub.luau) and ROUND (triangles and size). keep: pieces whose faces already look the right way
    for o in gear:
        if o.name not in keep + ("Bush", "Weed", "Sward", "Fern"): bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
        if o.name in ("Weed", "Sward", "Fern", "Crown"): o.data.normals_split_custom_set([(0, 0, 1)] * len(o.data.loops))
        if o.name == "Bush": o.data.normals_split_custom_set([((o.data.vertices[l.vertex_index].co - Vector((0, 0, .8))).normalized() * .7 + Vector((0, 0, 1))).normalized() for l in o.data.loops])
    print("MID", ", ".join("%s = { %g, %g, %g }" % (o.name, *[round((min(v.co[i] for v in o.data.vertices) + max(v.co[i] for v in o.data.vertices)) / 2, 3) for i in range(3)]) for o in gear), flush=True)
    print("ROUND", {o.name: (sum(len(p.vertices) - 2 for p in o.data.polygons), [round(v, 1) for v in o.dimensions]) for o in gear}, flush=True)
def stain(o, walls, flags, mossy): # damp and dirt in big soft stains, water down the walls, moss at their foot
    if o.name in walls + flags:
        nt = o.data.materials[0].node_tree; N_ = nt.nodes.new; co, no, ra, mx = N_("ShaderNodeTexCoord"), N_("ShaderNodeTexNoise"), N_("ShaderNodeValToRGB"), N_("ShaderNodeMixRGB"); b = nt.nodes["Principled BSDF"].inputs["Base Color"]; no.inputs["Scale"].default_value, no.inputs["Detail"].default_value = .11, 5; ra.color_ramp.elements[0].position, ra.color_ramp.elements[1].position = .44, .66; ra.color_ramp.elements[1].color = (.72, .72, .72, 1)
        src = b.links[0].from_socket; L_ = nt.links.new; L_(co.outputs["Object"], no.inputs["Vector"]); L_(no.outputs[0], ra.inputs[0]); L_(ra.outputs[0], mx.inputs[0]); L_(src, mx.inputs[1]); mx.inputs[2].default_value = (*lin("1f2820"), 1); last = mx.outputs[0]
        def over(fac, col): # lays a colour over what is there, as strong as fac
            nonlocal last
            q = N_("ShaderNodeMixRGB"); q.inputs[2].default_value = (*lin(col), 1); L_(fac, q.inputs[0]); L_(last, q.inputs[1]); last = q.outputs[0]
        def patch(scale, lo, hi, top): # soft patches; scale is how fine they are along x, y and z
            mp, nz, rp = N_("ShaderNodeMapping"), N_("ShaderNodeTexNoise"), N_("ShaderNodeValToRGB"); mp.inputs["Scale"].default_value = scale; nz.inputs["Scale"].default_value, nz.inputs["Detail"].default_value = 1, 4; e = rp.color_ramp.elements; e[0].position, e[1].position = lo, hi; e[1].color = (top, top, top, 1); L_(co.outputs["Object"], mp.inputs[0]); L_(mp.outputs[0], nz.inputs["Vector"]); L_(nz.outputs[0], rp.inputs[0]); return rp.outputs[0]
        if o.name in walls: over(patch((.5, .5, .03), .55, .72, .6), "15191b") # water has run down here
        if o.name in mossy: # moss climbs about eight studs
            sp, mr, ml = N_("ShaderNodeSeparateXYZ"), N_("ShaderNodeMapRange"), N_("ShaderNodeMath"); ml.operation = "MULTIPLY"; L_(co.outputs["Object"], sp.inputs[0]); L_(sp.outputs[2], mr.inputs[0]); mr.inputs[1].default_value, mr.inputs[2].default_value, mr.inputs[3].default_value, mr.inputs[4].default_value = 1, 9, 1, 0; L_(mr.outputs[0], ml.inputs[0]); L_(patch((.35, .35, .3), .4, .55, .9), ml.inputs[1]); over(ml.outputs[0], "343f20")
        if o.name in flags and o.name != "Table": over(patch((.13, .13, .13), .5, .62, .7), "2f3a1e"); over(patch((.4, .4, .4), .55, .7, .5), "1d1a15")
        L_(last, b)
        if o.name == "Floor": # soot round the fire, earth along the wall. Steps are distance from the table / 60
            ln, dv, rr, mu = N_("ShaderNodeVectorMath"), N_("ShaderNodeMath"), N_("ShaderNodeValToRGB"), N_("ShaderNodeMixRGB"); ln.operation, dv.operation, mu.blend_type = "LENGTH", "DIVIDE", "MULTIPLY"; dv.inputs[1].default_value, mu.inputs[0].default_value = 60, 1; e = rr.color_ramp.elements; e[0].position, e[1].position = .2, .96; e[0].color, e[1].color = (.2, .19, .18, 1), (.36, .3, .22, 1)
            for at, c in ((.34, (.5, .47, .43, 1)), (.5, (.72, .7, .66, 1)), (.78, (.66, .62, .55, 1))): e.new(at).color = c
            L_(co.outputs["Object"], ln.inputs[0]); L_(ln.outputs["Value"], dv.inputs[0]); L_(dv.outputs[0], rr.inputs[0]); L_(last, mu.inputs[1]); L_(rr.outputs[0], mu.inputs[2]); L_(mu.outputs[0], b)
def bake(gear, path, deep=.4): # colour and shade into one picture each, then all of them into one GLB. deep is how light the darkest corner stays. only=A,B on the command line bakes just those
    only = next((a[5:].split(",") for a in sys.argv if a.startswith("only=")), None); gear = [o for o in gear if not only or o.name in only]
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.render.bake.margin = 4
    for o in gear:
        for q in gear: q.hide_render = q is not o
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.002); bpy.ops.object.mode_set(mode="OBJECT"); pix = []
        for kind in ("AO", "DIFFUSE"):
            px = 1024 if max(o.dimensions) > 16 else 512; im = bpy.data.images.new(o.name + kind, px, px); im.colorspace_settings.name = "Non-Color" if kind == "AO" else "sRGB"
            nt = o.material_slots[0].material.node_tree; nd = nt.nodes.new("ShaderNodeTexImage"); nd.image = im; nt.nodes.active = nd
            bpy.ops.object.bake(type=kind, **({"pass_filter": {"COLOR"}} if kind == "DIFFUSE" else {})); pix.append(np.array(im.pixels[:]).reshape(-1, 4))
        col = pix[1].copy(); col[:, :3] *= deep + (1.05 - deep) * np.clip(pix[0][:, :1], 0, 1); im.pixels = np.clip(col, 0, 1).ravel().tolist(); im.pack()
        m = bpy.data.materials.new(o.name); m.use_nodes = True; nd = m.node_tree.nodes.new("ShaderNodeTexImage"); nd.image = im; p = m.node_tree.nodes["Principled BSDF"]; p.inputs["Roughness"].default_value = .95; m.node_tree.links.new(nd.outputs[0], p.inputs["Base Color"]); o.data.materials[0] = m
    for q in gear: q.hide_render = False
    bpy.ops.object.select_all(action="DESELECT")
    for o in gear: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, use_selection=True, export_vertex_color="NONE", export_image_format="JPEG", export_image_quality=92)
def bend(P, n=3): # a soft line through the points
    P = [Vector(p) for p in P]; Q = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]; o = []
    for a, b, c, d in zip(Q, Q[1:], Q[2:], Q[3:]):
        for k in range(n): u = k / n; o.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3) + Vector((R(-.14, .14), R(-.14, .14), R(-.1, .1))))
    return o + [P[-1]]
def solid(n, v, m=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=v[0]); o = bpy.context.object; o.scale = v[1]; mt = bpy.data.materials.new(n); mt.use_nodes = True; mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lin(v[2]), 1); mt.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; o.data.materials.append(mt); return o
def lamp(kind, loc, e, col, size, at=(0, 0, 8)):
    l = bpy.data.objects.new("L", bpy.data.lights.new("L", kind)); l.data.energy, l.data.color = e, col; l.location = loc; bpy.context.scene.collection.objects.link(l)
    if kind == "SUN": l.data.angle = size
    else: l.data.shadow_soft_size = size
    l.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
def oak(c, n, k): random.seed(k); return mix(mix(lin("4a3424"), lin("2a1e16"), R(0, .6)), lin("5a5040"), R(0, .25))
DYE = {} # point number: colour of the flat shape it belongs to
def flats(g, shapes, lift): # shapes of one colour laid over each other, the last one in front
    DYE.clear()
    for col, pts in shapes: n = len(g.v); DYE.update({n + i: col for i in range(len(pts))}); g.v += [lift(x, y, n) for x, y in pts]; g.f.append(tuple(range(n, n + len(pts))))
def dyed(wear):
    def paint(c, n, k): random.seed(k); return mix(lin(DYE[k]), lin("2a2320"), wear + R(0, .08)) if k in DYE else mix(lin("7a5c2c"), lin("35291a"), R(.2, .6))
    return paint
def put(n, x, y, z=0, turn=0, k=1): c = bpy.data.objects[n].copy(); c.location, c.rotation_euler.z = (x, y, z), math.radians(turn); c.scale = (k, k, k); bpy.context.scene.collection.objects.link(c); return c
def shoot(gear, path, man, lamps, views, sky=.35): # pictures of a room that was put together with put()
    for o in gear: o.hide_render = True
    solid("man", man)
    for e, loc, col, size in lamps: lamp("POINT", loc, e, col, size)
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; b = w.node_tree.nodes["Background"]; b.inputs[0].default_value = (.3, .38, .46, 1); b.inputs[1].default_value = sky
    sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = .8; sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1000, 560
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 18
    for n, loc, at in views: cam.location = loc; cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = path + n + ".png"; bpy.ops.render.render(write_still=True)
