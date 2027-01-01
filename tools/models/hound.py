# The Bellhound, in pieces that fit the joints of Shared.Beast. Run:
#   blender -b --factory-startup -P tools/models/hound.py -- <out folder> <name> [scarred]
# Every piece is written round its own joint, in Roblox directions: x right, y up, -z ahead. <name>.json says where its middle is.
import bpy, sys, math, os, json, random
from mathutils import Matrix, Vector
args = sys.argv[sys.argv.index("--") + 1:]
out, name, old = args[0], args[1], len(args) > 2
os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(7)
COL = {"fur": (.030, .027, .042), "under": (.014, .013, .020), "mane": (.125, .108, .150), "claw": (.36, .32, .27), "eye": (1, .33, .06), "iron": (.055, .052, .056), "brass": (.27, .155, .045), "gum": (.13, .02, .03), "scar": (.23, .12, .12)}
MATS = {}
for k, c in COL.items():
    m = bpy.data.materials.new(k); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = .45 if k in ("iron", "brass") else .85
    b.inputs["Metallic"].default_value = .8 if k in ("iron", "brass") else 0
    if k == "eye": b.inputs["Emission Color"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = 6
    MATS[k] = m
P = {}  # (bone, colour) -> [verts, faces]
def add(bone, col, vs, fs):
    v, f = P.setdefault((bone, col), [[], []]); n = len(v)
    v += [Vector(x) for x in vs]; f += [[i + n for i in q] for q in fs]
def loft(bone, col, st, axis="z", n=8, sq=.8, rough=.018):
    """A limb or a body as a chain of sections. st: (x, y, z, half width, up/back, down/front)."""
    vs, fs = [], []
    for x, y, z, w, u, d in st:
        for i in range(n):
            a = (i + .5) / n * math.tau; c, s = math.cos(a), math.sin(a)
            p, q = w * math.copysign(abs(c) ** sq, c), (u if s > 0 else d) * math.copysign(abs(s) ** sq, s)
            r = [random.uniform(-rough, rough) for _ in range(3)]
            vs.append((x + p + r[0], y + q + r[1], z + r[2]) if axis == "z" else (x + p + r[0], y + r[1], z + q + r[2]))
    for k in range(len(st) - 1):
        for i in range(n):
            j = (i + 1) % n; fs.append([k * n + i, k * n + j, k * n + n + j, k * n + n + i])
    fs += [list(range(n)), [len(vs) - 1 - i for i in range(n)]]
    add(bone, col, vs, fs)
def spike(bone, col, a, b, w, t, bend=(0, 0, 0), up=(0, 1, 0)):
    """A tuft, an ear, a claw: broad at the root, one bend, a point."""
    a, b, bend = Vector(a), Vector(b), Vector(bend); d = (b - a).normalized(); up = Vector(up)
    s = d.cross(up); s = s.normalized() if s.length > .01 else Vector((1, 0, 0)); u = s.cross(d).normalized()
    vs = []
    for p, k in ((a, .8), (a.lerp(b, .38) + bend, 1)):
        vs += [p + s * w * k, p + u * t * k, p - s * w * k, p - u * t * k]
    vs.append(b)
    add(bone, col, vs, [[3, 2, 1, 0]] + [[i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i] for i in range(4)] + [[4 + i, 4 + (i + 1) % 4, 8] for i in range(4)])
def lathe(bone, col, at, prof, n=10, tilt=0):
    R = Matrix.Rotation(math.radians(tilt), 4, "X"); vs = []
    for r, y in prof: vs += [Vector(at) + R @ Vector((r * math.cos(i / n * math.tau), y, r * math.sin(i / n * math.tau))) for i in range(n)]
    fs = [[k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i] for k in range(len(prof) - 1) for i in range(n)]
    add(bone, col, vs, fs + [list(range(n)), list(range(len(vs) - n, len(vs)))])

# body
loft("UpperTorso", "fur", [(0, .05, .7, .42, .42, .42), (0, .05, .15, .62, .62, .68), (0, .06, -.5, .8, .82, 1.02), (0, .05, -1.1, .76, .82, 1.08), (0, .08, -1.6, .54, .62, .78), (0, .12, -1.95, .24, .3, .3)])
loft("LowerTorso", "fur", [(0, .02, -.45, .46, .46, .44), (0, .04, .1, .47, .46, .34), (0, .06, .7, .58, .52, .38), (0, .06, 1.25, .54, .48, .46), (0, .1, 1.7, .28, .26, .34)])
loft("Neck", "fur", [(0, -.05, .5, .5, .5, .62), (0, 0, -.2, .5, .5, .62), (0, .03, -.85, .4, .42, .48), (0, .08, -1.5, .32, .32, .34)])
# head: broad brow, long muzzle, hanging lip
loft("Head", "fur", [(0, 0, .3, .28, .28, .28), (0, .04, -.1, .47, .42, .36), (0, .06, -.48, .5, .4, .32), (0, .02, -.8, .35, .26, .22), (0, -.02, -1.02, .255, .17, .17), (0, -.03, -1.5, .22, .15, .17), (0, -.03, -1.86, .15, .09, .13)], rough=.01)
loft("Head", "under", [(0, .0, -1.74, .1, .07, .07), (0, -.01, -1.89, .11, .065, .07), (0, -.03, -1.95, .06, .035, .04)], n=6, rough=0)
for s in (-1, 1):
    spike("Head", "fur", (s * .3, .28, -.02), (s * .56, 1.05, .42), .2, .07, (s * .02, .06, -.05), (0, 0, 1))
    spike("Head", "under", (s * .3, .34, -.07), (s * .51, .9, .29), .11, .05, (s * .02, .06, -.05), (0, 0, 1))
    spike("Head", "fur", (s * .13, .2, -.98), (s * .47, .4, -.28), .085, .07, (0, .02, 0))            # brow, angry
    spike("Head", "mane", (s * .42, -.12, -.35), (s * .74, -.38, .45), .2, .1, (s * .07, 0, 0))     # cheek
    spike("Head", "eye", (s * .3, .15, -.86), (s * .47, .25, -.5), .05, .055, (s * .035, 0, 0))
    for z, l in ((-1.74, .32), (-1.5, .14), (-1.3, .17)): spike("Head", "claw", (s * .145, -.13, z), (s * .16, -.13 - l, z + .03), .04, .045, up=(0, 0, 1))
    for z, l in ((-1.03, .27), (-.8, .12), (-.6, .14)): spike("Jaw", "claw", (s * .115, .0, z), (s * .135, l, z + .03), .035, .04, up=(0, 0, 1))
loft("Jaw", "fur", [(0, -.05, .25, .27, .07, .17), (0, -.06, -.25, .24, .05, .16), (0, -.05, -.75, .17, .04, .12), (0, -.04, -1.13, .1, .035, .07)], rough=.008)
loft("Jaw", "gum", [(0, .0, .1, .17, .035, .03), (0, .005, -.5, .13, .04, .03), (0, .0, -.95, .07, .03, .03)], n=6, rough=0)
# mane: few, big, laid back over the shoulders
def crest(bone, z, r, h, L, angles, w, lift):
    for i, a in enumerate(angles):
        q = math.radians(a); k = .82 + .36 * ((i * 7) % 5) / 4; c, s = math.sin(q), math.cos(q)
        spike(bone, "mane", (c * r, s * h, z), (c * (r + lift * .8), s * h + max(s, .1) * lift * k, z + L * k), w, .13, (c * .14, s * .14, 0), (c, s, 0))
crest("Neck", -.95, .32, .36, 1.0, (-100, -62, -22, 22, 62, 100), .24, .42)
crest("Neck", -.3, .42, .44, 1.25, (-112, -78, -40, 0, 40, 78, 112), .29, .5)
crest("UpperTorso", -1.1, .62, .74, 1.5, (-96, -58, -20, 20, 58, 96), .36, .5)
crest("UpperTorso", -.45, .55, .74, 1.3, (-40, 0, 40), .32, .36)
for z, l in ((-.1, .8), (.5, .7), (1.05, .6)): spike("LowerTorso", "mane", (0, .42, z), (0, .74, z + l), .2, .14, (0, .07, 0))
for x, z in ((-.25, -1.2), (.25, -1.2), (0, -.75)): spike("UpperTorso", "under", (x, -.85, z), (x * 1.3, -1.42, z + .45), .22, .12, (0, -.03, 0), (0, 0, 1))
loft("Tail", "fur", [(0, 0, -.25, .2, .2, .2), (0, 0, .4, .17, .17, .17), (0, 0, 1.0, .16, .16, .16), (0, 0, 1.5, .18, .18, .18)], n=6)
loft("Tail2", "mane", [(0, 0, -.2, .15, .15, .15), (0, 0, .3, .3, .28, .3), (0, .02, .85, .25, .22, .26), (0, .06, 1.25, .1, .1, .1)], n=6)
for a in range(5): q = a / 5 * math.tau; spike("Tail2", "mane", (math.sin(q) * .16, math.cos(q) * .16, .45), (math.sin(q) * .36, math.cos(q) * .32, 1.35 + .2 * (a % 2)), .15, .09, up=(math.sin(q), math.cos(q), 0))
# legs
def paw(bone, s):
    loft(bone, "fur", [(0, .02, .17, .14, .14, .2), (0, 0, -.06, .23, .24, .23), (0, -.06, -.3, .27, .19, .17), (0, -.12, -.47, .2, .08, .11)], rough=.008)
    for x in (-.16, 0, .16): spike(bone, "claw", (x, -.12, -.4), (x * 1.15, -.225, -.7), .05, .055)
for L, s in (("Left", -1), ("Right", 1)):
    loft(L + "UpperArm", "fur", [(0, .45, .06, .16, .24, .24), (s * .03, .12, 0, .32, .46, .46), (s * .03, -.42, .02, .29, .4, .36), (0, -.95, .04, .2, .28, .22), (0, -1.36, 0, .17, .2, .18)], "y")
    loft(L + "LowerArm", "fur", [(0, .16, .02, .18, .24, .19), (0, -.3, 0, .18, .22, .2), (0, -.85, -.01, .13, .15, .15), (0, -1.24, -.02, .15, .17, .17)], "y", 6)
    spike(L + "LowerArm", "mane", (0, .05, .14), (0, -.5, .5), .11, .1, (0, 0, .05), (0, 0, 1))
    loft(L + "UpperLeg", "fur", [(0, .5, .05, .2, .34, .34), (s * .04, .12, 0, .34, .6, .58), (s * .03, -.45, -.03, .29, .48, .42), (0, -.95, -.02, .2, .3, .26), (0, -1.36, 0, .16, .2, .19)], "y")
    loft(L + "LowerLeg", "fur", [(0, .17, 0, .17, .22, .22), (0, -.28, .03, .18, .28, .2), (0, -.8, 0, .12, .17, .14), (0, -1.22, 0, .13, .17, .14)], "y", 6)
    spike(L + "LowerLeg", "mane", (0, -.75, .1), (0, -1.28, .48), .09, .08, up=(0, 0, 1))
    loft(L + "Shank", "under", [(0, .14, 0, .12, .16, .14), (0, -.4, 0, .1, .12, .11), (0, -.95, -.02, .12, .14, .14)], "y", 6)
    paw(L + "Hand", s); paw(L + "Foot", s)
# the collar it was given, and the bell that has cracked
n = 10; vs, fs = [], []
for i in range(n):
    a = i / n * math.tau
    for k, z in ((.0, -.13), (.1, -.1), (.1, .1), (.0, .13)): vs.append((math.cos(a) * (.53 + k), .0 + math.sin(a) * ((.53 if math.sin(a) > 0 else .66) + k), -.25 + z))
for i in range(n):
    for k in range(4): j = (i + 1) % n; fs.append([i * 4 + k, i * 4 + (k + 1) % 4, j * 4 + (k + 1) % 4, j * 4 + k])
add("Neck", "iron", vs, fs)
for a in (20, 65, 115, 160): q = math.radians(a); spike("Neck", "iron", (math.cos(q) * .6, math.sin(q) * .6, -.25), (math.cos(q) * .95, math.sin(q) * .92, -.25), .09, .09, up=(0, 0, 1))
HB = -26; hang = lambda x, y, z: tuple(Vector((0, -.74, -.25)) + Matrix.Rotation(math.radians(HB), 4, "X") @ Vector((x, y, z))) # straight down while the neck is raised
lathe("Neck", "iron", hang(0, 0, 0), [(.07, .14), (.13, .03), (.06, -.08)], 6, HB)
lathe("Neck", "brass", hang(0, -.06, 0), [(.07, 0), (.2, -.05), (.27, -.2), (.29, -.42), (.36, -.58), (.43, -.64), (.43, -.71), (.34, -.71)], 12, HB)
lathe("Neck", "iron", hang(0, -.72, 0), [(.03, .1), (.1, 0), (.1, -.1), (.04, -.17)], 6, HB)
for p, q, w in ((hang(.08, -.2, -.25), hang(.01, -.47, -.29), .03), (hang(.02, -.44, -.28), hang(.13, -.79, -.41), .045)): spike("Neck", "under", p, q, w, .035, up=(0, 0, 1))
if old: # Tocsin: older, cut, and a horn of broken bell-iron still in her shoulder
    for a, b in (((.66, .55, -.9), (.86, .0, -.2)), ((.7, .35, -1.25), (.84, -.35, -.7)), ((-.72, .3, -.8), (-.8, -.5, -.3))): spike("UpperTorso", "scar", a, b, .09, .07, up=(1, 0, 0))
    spike("Head", "scar", (.2, .34, -1.1), (.5, .1, -.3), .05, .05, (0, .05, 0))
    for a, b in (((.35, .6, -.6), (1.0, 1.95, .1)), ((-.2, .7, -.2), (-.55, 1.7, .55)), ((.1, .75, .1), (.3, 1.6, .9))): spike("UpperTorso", "iron", a, b, .13, .08, (.05, 0, 0), (0, 0, 1))

to = lambda v: (v.x, -v.z, v.y)
obs, info = {}, {}
for (bone, col), (v, f) in P.items():
    me = bpy.data.meshes.new(bone + "__" + col); me.from_pydata([to(x) for x in v], [], f); me.validate()
    import bmesh
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    me.materials.append(MATS[col]); ob = bpy.data.objects.new(me.name, me); bpy.context.collection.objects.link(ob); obs[(bone, col)] = ob
    lo = [min(x[i] for x in v) for i in range(3)]; hi = [max(x[i] for x in v) for i in range(3)]
    info[me.name] = {"c": [round((a + b) / 2, 4) for a, b in zip(lo, hi)], "s": [round(b - a, 4) for a, b in zip(lo, hi)]}
tris = sum(len(o.data.polygons) for o in obs.values())
bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), export_format="GLB", export_yup=True)
json.dump(info, open(os.path.join(out, name + ".json"), "w"))

# picture: the standing pose, four times
J = {"UpperTorso": ("", (0, 2.9, 0), 0), "LowerTorso": ("UpperTorso", (0, 0, .3), 0), "Neck": ("UpperTorso", (0, .42, -1.3), 24), "Head": ("Neck", (0, .1, -1.3), -26), "Jaw": ("Head", (0, -.24, -.6), -14), "Tail": ("LowerTorso", (0, .35, 1.6), 38), "Tail2": ("Tail", (0, 0, 1.35), -12)}
for L, s in (("Left", -1), ("Right", 1)):
    f, h = (9, -4) if s > 0 else (-12, 6)
    J.update({L + "UpperArm": ("UpperTorso", (s * .64, -.3, -1.05), -8 + f), L + "LowerArm": (L + "UpperArm", (0, -1.25, 0), 8), L + "Hand": (L + "LowerArm", (0, -1.22, 0), -f), L + "UpperLeg": ("LowerTorso", (s * .48, -.15, 1.15), 32 + h), L + "LowerLeg": (L + "UpperLeg", (0, -1.25, 0), -78), L + "Shank": (L + "LowerLeg", (0, -1.12, 0), 50), L + "Foot": (L + "Shank", (0, -.85, 0), -4 - h)})
def world(b):
    p, at, r = J[b]; m = Matrix.Translation(at) @ Matrix.Rotation(math.radians(r), 4, "X"); return world(p) @ m if p else m
C = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
for i, yaw in enumerate((150, 90, 30, 180)):
    for (bone, col), o in obs.items():
        q = o.copy(); bpy.context.collection.objects.link(q)
        q.matrix_world = Matrix.Translation(((i % 2) * 9.5, 0, -(i // 2) * 6.6)) @ Matrix.Rotation(math.radians(yaw + (0 if i != 1 else 0)), 4, "Z") @ C @ world(bone) @ C.inverted()
for o in obs.values(): o.hide_render = True
sc = bpy.context.scene
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 19; cam.location = (4.75, -40, 6); look = bpy.data.objects.new("Look", None); look.location = (4.75, 0, -.9); sc.collection.objects.link(look)
c = cam.constraints.new("TRACK_TO"); c.target = look
for loc, e, co in (((-4, -18, 16), 6000, (1, .88, .7)), ((18, -8, 10), 5000, (.6, .62, 1)), ((5, 14, 12), 6000, (.7, .6, 1))):
    l = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA")); l.data.energy, l.data.color, l.data.size = e, co, 8; l.location = loc; sc.collection.objects.link(l); t = l.constraints.new("TRACK_TO"); t.target = look
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.3, .3, .36, 1)
sc.render.engine = "CYCLES"; sc.cycles.samples = 16; sc.cycles.use_denoising = False
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 1400, 980
sc.render.filepath = os.path.join(out, name + ".png"); bpy.ops.render.render(write_still=True)
print("MODEL", name, "pieces", len(obs), "triangles", tris)
