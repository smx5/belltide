# REJECTED by the owner (2027-01-01), not used in the game. The Drowned Husk after model sheet 06: plain Roblox body, with hood, cape, rope belt, tunic and weed modelled.
#   blender -b --factory-startup -P tools/models/husk.py -- <out folder>
# Writes husk.glb (without the body) and husk.png: front, side and back as on the sheet. Front is -Y, one unit is one stud.
import bpy, math, os, random, sys
import numpy as np
from mathutils import Vector
out = sys.argv[sys.argv.index("--") + 1]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(4); PI = math.pi
def lin(h): return tuple(((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 3294 for c in bytes.fromhex(h))
def mat(n, h, glow=0):
    m = bpy.data.materials.new(n); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*lin(h), 1); b.inputs["Roughness"].default_value = .9; b.inputs["Specular IOR Level"].default_value = .1
    if glow: b.inputs["Emission Color"].default_value = (*lin(h), 1); b.inputs["Emission Strength"].default_value = glow
    return m
TEAL, TUNIC, TROUSER, SKIN, ROPE, WEED, SHADE, EYE, IRON, EDGE = (mat(*a) for a in (("teal", "2c434b"), ("tunic", "2e2927"), ("trouser", "41332e"), ("skin", "d9cbb8"), ("rope", "a68a60"), ("weed", "59683a"), ("shade", "25211f"), ("eye", "f0b90c", 1.1), ("iron", "5d5855"), ("edge", "8f8a86")))
def mesh(n, vs, fs, m, thick=0, merge=True, lining=None):
    me = bpy.data.meshes.new(n); me.from_pydata(vs, [], fs); o = bpy.data.objects.new(n, me); bpy.context.collection.objects.link(o)
    me.materials.append(m)
    if lining: me.materials.append(lining)
    bpy.ops.object.select_all(action="DESELECT"); bpy.context.view_layer.objects.active = o; o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    if merge: bpy.ops.mesh.remove_doubles(threshold=.004)
    bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
    if thick: s = o.modifiers.new("t", "SOLIDIFY"); s.thickness, s.offset = thick, -1; s.material_offset = 1 if lining else 0; bpy.ops.object.modifier_apply(modifier="t")
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.01); bpy.ops.object.mode_set(mode="OBJECT")
    return o
def box(n, size, at, m, bev=.05):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at); o = bpy.context.object; o.name = n; o.scale = size; bpy.ops.object.transform_apply(scale=True)
    b = o.modifiers.new("b", "BEVEL"); b.width, b.segments = bev, 2; o.data.materials.append(m); return o
def ease(k, t): # k: rows of (t, a, b, ...)
    for p, q in zip(k, k[1:]):
        if t <= q[0]: f = (t - p[0]) / (q[0] - p[0]); return [x + (y - x) * f for x, y in zip(p[1:], q[1:])]
    return k[-1][1:]
def ring(a, rx, front, back, e): # a: 0 is the front, e: 1 round, lower is boxier
    s, c = math.sin(a), math.cos(a); sg = lambda v: math.copysign(abs(v) ** e, v)
    return rx * sg(s), (-front if c > 0 else back) * abs(c) ** e
def even(N, row, e):
    """Angles that split a row into N equally long pieces; equal angles would bunch up at the corners."""
    A = [2 * PI * i / 720 for i in range(721)]; P = [Vector(ring(a, *row[1:], e)) for a in A]; L = [0]
    for p, q in zip(P, P[1:]): L.append(L[-1] + (q - p).length)
    return [A[min(range(721), key=lambda i: abs(L[i] - L[-1] * j / N))] for j in range(N + 1)]
def cloth(n, rows, N, m, thick, e=.75, gap=None, hem=None, wob=.03, lining=None):
    """One sheet of cloth round the body. rows: (z, half width, front, back). gap(i) opens the front, hem(a) moves the last row."""
    vs, fs, w = [], [], N + 1; jog = [[(random.uniform(-wob, wob), random.uniform(-wob, wob), random.uniform(-wob, wob)) for _ in range(N)] for _ in rows]
    spread = None if gap else even(N, rows[-1], e)
    for i, (z, rx, f, b) in enumerate(rows):
        g = gap(i) if gap else 0
        for j in range(w):
            a = spread[j] if spread else g + (2 * PI - 2 * g) * j / N; x, y = ring(a, rx, f, b, e); d = jog[i][j % N] if not (g and j in (0, N)) else (0, 0, 0)
            dz = hem(a, j) if hem and i == len(rows) - 1 else d[2]
            vs.append((x + d[0], y + d[1], z + dz))
    for i in range(len(rows) - 1):
        for j in range(N): p = i * w + j; fs.append((p, p + 1, p + w + 1, p + w))
    return mesh(n, vs, fs, m, thick, lining=lining)
def cord(pts, r, m, n="cord", flat=1.0, up=(0, -1, 0)):
    """A rope or strand along points (x, y, z, size). flat: how thin it lies against the body."""
    vs, fs, K = [], [], 6; P = [Vector(p[:3]) for p in pts]
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); s = t.cross(Vector(up)).normalized(); u = s.cross(t)
        for k in range(K): a = k / K * 2 * PI; q = p + s * math.cos(a) * r * pts[i][3] + u * math.sin(a) * r * pts[i][3] * flat; vs.append(tuple(q))
    for i in range(len(P) - 1):
        for k in range(K): a, b = i * K + k, i * K + (k + 1) % K; fs.append((a, b, b + K, a + K))
    fs += [tuple(range(K))[::-1], tuple(range(len(vs) - K, len(vs)))]
    return mesh(n, vs, fs, m, merge=False)
def join(n, obs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]; bpy.ops.object.join(); obs[0].name = n; return obs[0]

# the plain body, for the picture only
body = [box("Head", (1.2, 1.15, 1.2), (0, 0, 4.62), SKIN, .16), box("Torso", (2, 1, 2), (0, 0, 3), TUNIC)]
for s in (-1, 1):
    body += [box("Arm", (1, 1, 1.1), (1.52 * s, 0, 3.42), SKIN), box("Cuff", (1.05, 1.05, .95), (1.55 * s, 0, 2.5), SHADE), box("Leg", (.98, 1, 2), (.5 * s, 0, 1), TROUSER)]
# the face: a dark brow under the hood, two clear eyes. In the game this is the face picture
body += [box("Brow", (1.14, .06, .5), (0, -.58, 4.93), SHADE, .02)]
for s in (-1, 1): body.append(mesh("Eye", [(x * s, -.625, z) for x, z in ((.15, 4.85), (.37, 4.86), (.4, 4.97), (.28, 4.96), (.15, 4.9))], [(0, 1, 2, 3, 4)], EYE))

# hood: one sheet from the folds on the collar up to the crown, open at the face, sinking backwards to a soft point
K = [(0, 4.0, 1.12, 1.0, .98), (.12, 4.16, 1.16, 1.08, 1.06), (.24, 4.36, 1.02, .98, .96), (.45, 4.74, 1.04, .94, 1.0), (.66, 5.16, .96, .94, 1.08), (.84, 5.5, .7, .84, 1.06), (.94, 5.7, .4, .5, .8), (1, 5.76, .02, .02, .04)]
T = [0, .08, .15, .21, .28, .45, .62, .76, .85, .94, 1]
open_ = [0, 0, 0, .34, .66, .68, .58, .34, 0, 0, 0]
hood = cloth("Hood", [ease(K, t) for t in T], 14, TEAL, .14, .85, gap=lambda i: open_[i], wob=.05, lining=SHADE)
for v in hood.data.vertices:
    k = max(0, v.co.z - 4.5); v.co.z -= .3 * k * max(0, v.co.y + .1); v.co.y += .2 * k * k
# cape: one fall from the neck over sloping shoulders, short over the arms, long on chest and back, sagging to a V in front
tear = [-.02, -.3, .06, -.16, .12, -.34, -.05, -.2, .1, -.28, .02, -.36, -.1, -.24, .08, -.18, -.02, -.36, .1, -.28, .04, -.15, .12, -.32, -.06, -.36, .05, -.22]
def torn(a, j): return .8 * tear[j % 28] - .5 * abs(math.cos(a)) ** 1.5
cape = cloth("Cape", [(4.3, .92, .92, .9), (4.4, 1.0, 1.02, 1.02), (4.34, 1.14, 1.06, 1.06), (4.26, 1.32, 1.02, 1.02), (4.16, 1.58, .96, .97), (4.1, 1.86, .9, .91), (4.03, 2.12, .9, .9), (3.74, 2.16, .92, .92)], 28, TEAL, .06, .46, hem=torn, wob=.03)
for v in cape.data.vertices:
    if v.co.y < -.3 and v.co.z > 3.7: v.co.z -= .42 * max(0, 1 - abs(v.co.x) / .85) * min(1, (v.co.z - 3.7) / .4)
# tunic below the belt, torn hem, slit in the middle
tunic = cloth("Tunic", [(2.3, 1.06, .56, .56), (1.9, 1.12, .64, .62), (1.45, 1.2, .72, .7), (1.05, 1.28, .78, .76)], 20, TUNIC, .07, .5, hem=lambda a, j: (-.16 if j % 2 else .1) + (.3 if j in (0, 20) else 0), wob=.02)
# belt with its knot and two ends
belt = cloth("b", [(2.38, 1.07, .57, .57), (2.37, 1.13, .63, .63), (2.13, 1.14, .64, .64), (2.12, 1.08, .58, .58)], 20, ROPE, .03, .5, wob=0)
loop = [(.25 * math.sin(k / 10 * 2 * PI), -.68, 2.27 + .23 * math.cos(k / 10 * 2 * PI), 1) for k in range(11)]
belt = join("Belt", [belt, cord(loop, .1, ROPE), cord([(-.28, -.66, 2.14, .9), (-.08, -.78, 2.2, 1.1), (.12, -.78, 2.32, 1.1), (.27, -.66, 2.42, .9)], .12, ROPE),
    cord([(-.04, -.68, 2.2, 1), (-.16, -.72, 1.85, 1), (-.2, -.78, 1.5, 1.15), (-.19, -.8, 1.38, .7)], .125, ROPE, flat=.7), cord([(.05, -.68, 2.2, 1), (.24, -.71, 1.92, 1), (.4, -.76, 1.62, 1.15), (.45, -.78, 1.5, .7)], .125, ROPE, flat=.7)])
def lie(x, z, s, over): # how far out the cloth is at this spot; s: -1 front, 1 back
    ys = [h[1].y * s for h in (o.ray_cast((x, 6 * s, z), (0, -s, 0)) for o in over) if h[0]]; return (max(ys) if ys else .5) * s
# weed: three flat strands on one shoulder, two at the back of the belt
def strand(x, z, l, side, s, over):
    P = []
    for k in range(9):
        a, b = x + .06 * math.sin(k + side * .3), z - l * k / 8; P.append((a, lie(a, max(b, 3.0) if over[0] is cape else b, s, over) + .04 * s, b, (.5, .9, 1.1, 1.15, 1, 1.1, 1, .8, .25)[k]))
    return cord(P, .12, WEED, flat=.5, up=(0, s, 0))
worn = [cape] + [o for o in body if o.name.startswith(("Arm", "Cuff"))]; low = [tunic, belt]
for o in worn[1:]: bpy.context.view_layer.update(); o.data.transform(o.matrix_world); o.matrix_world.identity()
weed = join("WeedShoulder", [strand(-1.2, 4.02, .95, 0, -1, worn), strand(-1.5, 4.02, 1.2, 1, -1, worn), strand(-1.24, 4.02, 1.05, 0, 1, worn), strand(-1.53, 4.02, .8, 1, 1, worn)])
weed2 = join("WeedBelt", [strand(-.3, 2.3, 1.1, 0, 1, low), strand(-.6, 2.28, .75, 1, 1, low)])
# rusty cleaver: one blade with bites out of its back, the sharp side is a lighter wedge; stands beside the figure
def slab(n, pts, half, m, edge=()):
    """An outline (x, z) given thickness; corners listed in edge come to a sharp side."""
    k = len(pts); th = [.01 if i in edge else half for i in range(k)]
    vs = [(x, -h, z) for (x, z), h in zip(pts, th)] + [(x, h, z) for (x, z), h in zip(pts, th)]
    return mesh(n, vs, [tuple(range(k)), tuple(range(2 * k - 1, k - 1, -1))] + [(i, i + k, (i + 1) % k + k, (i + 1) % k) for i in range(k)], m, merge=False)
blade = slab("Blade", [(.3, 1.5), (-.5, 1.5), (-.5, 1.95), (-.34, 2.02), (-.36, 2.2), (-.5, 2.28), (-.34, 2.42), (-.38, 2.62), (-.52, 2.68), (-.5, 3.0), (-.3, 3.12), (.42, 3.2), (.36, 2.3)], .09, IRON)
sharp = slab("Sharp", [(.3, 1.5), (.36, 2.3), (.42, 3.2), (.68, 3.24), (.56, 2.3), (.46, 1.56)], .09, EDGE, (3, 4, 5))
cleaver = join("Cleaver", [blade, sharp, box("g", (.5, .36, .26), (.1, 0, 1.38), TROUSER, .04), box("h", (.3, .28, .8), (.1, 0, .88), ROPE, .05)] + [box("w", (.34, .32, .07), (.1, 0, z), TROUSER, .02) for z in (.68, .9, 1.12)] + [box("p", (.38, .34, .24), (.1, 0, .42), TROUSER, .05)])
gear = [hood, cape, tunic, belt, weed, weed2, cleaver]
print("HUSK triangles", sum(len(p.vertices) - 2 for o in gear for p in o.data.polygons), "pieces", len(gear))
# one picture for each piece: its colours times the shade that falls into folds and under edges
sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.render.bake.margin = 6
cleaver.location.x = 30
for o in gear:
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.012); bpy.ops.object.mode_set(mode="OBJECT")
    for i, s in enumerate(o.material_slots): s.material = s.material.copy()
    pix = []
    for kind in ("AO", "DIFFUSE"):
        im = bpy.data.images.new(o.name + kind, 512, 512); im.colorspace_settings.name = "Non-Color" if kind == "AO" else "sRGB"
        for s in o.material_slots: nt = s.material.node_tree; nd = nt.nodes.new("ShaderNodeTexImage"); nd.image = im; nt.nodes.active = nd
        bpy.ops.object.bake(type=kind, **({"pass_filter": {"COLOR"}} if kind == "DIFFUSE" else {})); pix.append(np.array(im.pixels[:]).reshape(-1, 4))
    ao = np.clip(pix[0][:, :1], 0, 1); out_ = pix[1].copy(); out_[:, :3] *= .45 + .6 * ao; im.pixels = np.clip(out_, 0, 1).ravel().tolist(); im.pack()
    m = bpy.data.materials.new(o.name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = .9; b.inputs["Specular IOR Level"].default_value = .1
    nd = m.node_tree.nodes.new("ShaderNodeTexImage"); nd.image = im; m.node_tree.links.new(nd.outputs[0], b.inputs["Base Color"])
    o.data.materials.clear(); o.data.materials.append(m)
    for f in o.data.polygons: f.material_index = 0
cleaver.location.x = 0
bpy.ops.object.select_all(action="DESELECT")
for o in gear: o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(out, "husk.glb"), export_format="GLB", export_yup=True, use_selection=True)

# picture: the same figure three times, as on the sheet
sc = bpy.context.scene
for x, turn in ((6, -PI / 2), (12, PI)):
    hub = bpy.data.objects.new("hub", None); sc.collection.objects.link(hub)
    for o in body + gear[:-1]: c = o.copy(); sc.collection.objects.link(c); c.parent = hub
    hub.location.x, hub.rotation_euler.z = x, turn
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type, cam.data.ortho_scale = "ORTHO", 21; cam.location, cam.rotation_euler = (7.6, -30, 4.2), (PI / 2 - .04, 0, 0)
for loc, e, size in (((-6, -14, 14), 2600, 8), ((20, -12, 8), 1100, 8)):
    l = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA")); l.data.energy, l.data.size = e, size; l.location = loc; sc.collection.objects.link(l); l.rotation_euler = (Vector((6, 0, 2.5)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
cleaver.location = (16, 0, 1.2)
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.7, .7, .74, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .75
sc.view_settings.view_transform = "Standard"; sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = 1400, 520; sc.render.filepath = os.path.join(out, "husk.png"); bpy.ops.render.render(write_still=True)
