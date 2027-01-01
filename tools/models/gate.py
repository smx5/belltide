# The gate before the Hall: weathered arch with broken walls, ivy, fire baskets and a worn path. One unit is one stud, front is -Y, the middle of the path is the origin.
#   blender -b --factory-startup -P tools/models/gate.py -- <out folder> [bake]
# Writes gate_a, gate_b and gate_c.png. With bake also gate.glb: Gate, Ivy, Basket (stands at its own origin), Path.
import bpy, math, os, random, sys
import numpy as np
from mathutils import Vector, Euler
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(11); PI = math.pi; R = random.uniform
def lin(h): return [((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 3294 for c in bytes.fromhex(h)]
def mix(a, b, k): return [x + (y - x) * k for x, y in zip(a, b)]
def paint():
    m = bpy.data.materials.new("m"); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
    a = n.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"; n.links.new(a.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .95; b.inputs["Specular IOR Level"].default_value = .08
    return m
def build(name, vs, fs, tint, bevel=0):
    """tint(centre, normal, part) gives the colour of a face; part is the number of the loose piece it belongs to."""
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
        n = len(s.v); s.v += [tuple(p) for p in c]; s.f += [tuple(n + i for i in q) for q in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7))]
    def block(s, x0, x1, y0, y1, z0, z1, j=.1, lean=0):
        j = min(j, (z1 - z0) * .2); s.hexa([(x + R(-j, j) * .6, y + R(-j, j), z + R(-j, j) * .5) for z in (z0, z1) for x, y in ((x0, y0 + (lean if z == z1 else 0)), (x1, y0 + (lean if z == z1 else 0)), (x1, y1), (x0, y1))])
    def course(s, x0, x1, y0, y1, z0, z1, w=2.7, skip=0): # one row of stones with uneven joints
        n = max(1, round((x1 - x0) / w)); cut = [x0] + [x0 + (x1 - x0) * (i + R(-.18, .18)) / n for i in range(1, n)] + [x1]
        for a, b in zip(cut, cut[1:]):
            if random.random() >= skip: o = R(-.14, .14); s.block(a + .04, b - .04, y0 + o, y1 + o, z0 + .03, z1 - .03)
STONE = [lin(h) for h in ("5d6272", "6b6f7d", "545a6b", "70707a", "626a78")]; MOSS, LEAF, IRON = [lin(h) for h in ("4f5a34", "59643a")], [lin(h) for h in ("3f5a2c", "4c6a33", "5d7a3a", "34492a", "6b6a34")], lin("26252b")
def stone(c, n, k):
    random.seed(k); base = mix(random.choice(STONE), lin("3c4250"), R(0, .35)); wet = max(0, 1 - c.z / 4) * .35
    base = mix(base, lin("363a40"), wet)
    return mix(base, random.choice(MOSS), .75) if n.z > .6 and random.random() < .6 else base

HALF, SPRING, RAD, RING = 6.6, 11.5, 9.2, 2.1
g = Pile(); off = RAD - HALF; top_a = math.acos(-off / RAD)
def outer(z): # how far out the ring of the arch reaches at this height
    h = z - SPRING; r = RAD + RING
    return HALF + RING if h <= 0 else (math.sqrt(r * r - h * h) - off if h < r and r * r - h * h > off * off else 0)
for s in (-1, 1):
    X = lambda a, b: (min(a * s, b * s), max(a * s, b * s))
    g.block(*X(HALF - .6, HALF + 6.3), -3.9, 3.9, -.8, .9, .1); g.block(*X(HALF - .25, HALF + 5.9), -3.4, 3.4, .9, 1.9, .1)
    z = 1.9
    for i, h in enumerate((2.1, 1.7, 2.2, 1.8, 1.8)):
        d = R(-.08, .08); g.course(*X(HALF + d, HALF + 5.4), -2.9, 2.9, z, z + h, 2.8 if i % 2 else 3.6); z += h
    g.block(*X(HALF - .55, HALF + 5.7), -3.3, 3.3, SPRING - .05, SPRING + .95, .07) # the stone the arch rests on
    bx = X(HALF + 2.2, HALF + 5.0) # buttress, sloping back in two steps
    g.block(*bx, -5.6, -2.6, -.8, 3.2, .1); g.block(*bx, -5.5, -2.6, 3.2, 4.8, .08, 1.3); g.block(bx[0] + .15, bx[1] - .15, -4.3, -2.6, 4.8, 8.0, .1); g.block(bx[0] + .15, bx[1] - .15, -4.2, -2.6, 8.0, 9.9, .08, 1.4)
    n = 7 # the ring of the arch, wedge by wedge, with a thinner ring standing out in front
    for i in range(n):
        a0, a1 = PI - (PI - top_a) * i / n, PI - (PI - top_a) * (i + 1) / n - .012
        for r0, r1, y0, y1 in ((RAD, RAD + RING * .55, -2.5, 2.5), (RAD + RING * .58, RAD + RING + R(-.1, .2), -3.0, 2.9)):
            P = [(-s * (-(off + r * math.cos(a))), SPRING + .9 + r * math.sin(a)) for r, a in ((r0, a0), (r1, a0), (r1, a1), (r0, a1))]
            j = lambda: R(-.06, .06); c = [(x * -1 + j(), y + j(), z + j()) for y in (y0, y1) for x, z in P]
            g.hexa(c if s < 0 else c[:4][::-1] + c[4:][::-1])
    z, tops, b = SPRING + .95, (24.4 if s < 0 else 20.4), HALF + 5.1 # the wall above: one shoulder stands, the other has fallen
    while z < tops:
        h = R(1.6, 2.1); a = max(0, outer(z + h * .4) - .5); b -= R(.5, 1.5) if z > (18 if s < 0 else 14.5) else 0
        if b - a > .8: g.course(*X(a, b), -2.2, 2.2, z, z + h, 2.5)
        z += h
    ends = (13.2, 24) [s > 0]; z = -.6 # the side walls, each row shorter than the one below
    x1 = ends
    while z < 9 and x1 > HALF + 6.5:
        h = R(1.5, 2.0); g.course(*X(HALF + 5.2, x1), -1.5, 1.5, z, z + h, 2.9); z += h; x1 -= R(.5, 4.2) if s > 0 else R(.2, 1.6)
    for _ in range(7): # what fell down
        x, y, w = s * R(HALF + 5, HALF + 13 if s > 0 else HALF + 7), -R(2.6, 6), R(.6, 1.3); g.block(x - w, x + w * R(.6, 1), y - w * .8, y + w * .7, -.5, R(.3, 1.2), .25)
keyz = SPRING + .9 + math.sqrt(RAD ** 2 - off ** 2); g.hexa([(x, y, z) for y in (-3.4, 3.1) for x, z in ((-.5, keyz - .7), (.5, keyz - .7), (.95, keyz + 2.6), (-.95, keyz + 2.6))])
gate = build("Gate", g.v, g.f, stone, .13)

# ivy: stems climb the stone, leaves sit on them like tiles and hang from every ledge
bpy.context.view_layer.update(); L = Pile(); lv, lf = [], []
def leaf(p, n, size, turn):
    n = Vector(n).normalized(); down = Vector((0, 0, -1)); d = (down - n * down.dot(n)); d = d.normalized() if d.length > .1 else Vector((R(-1, 1), R(-1, 1), 0)).normalized()
    w = n.cross(d); d, w = d * math.cos(turn) + w * math.sin(turn), w * math.cos(turn) - d * math.sin(turn); i = len(lv); q = Vector(p)
    for a, b, c in ((-.1, 0, .05), (.25, .62, .1), (.62, .34, .26), (1.15, 0, .2), (.62, -.34, .26), (.25, -.62, .1), (.35, 0, .3)): lv.append(tuple(q + d * a * size + w * b * size + n * c * size))
    lf.extend((i + 6, i + a, i + b) for a, b in ((0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 0)))
def climb(x, y, z, goal, steps, spread, dens, side):
    """A strand from a point on the front or back towards goal (x, z). It feels for the stone at every step."""
    p = Vector((x, z))
    for i in range(steps):
        t = i / steps; p += (Vector(goal) - p) / (steps - i) + Vector((R(-.35, .35), R(-.2, .2)))
        for _ in range(max(1, round(dens * (1 - .6 * t)))):
            q = p + Vector((random.gauss(0, spread * (1 - .55 * t)), random.gauss(0, spread * .6)))
            hit, loc, nor, _f = gate.ray_cast((q.x, side * 12, q.y), (0, -side, 0))
            if hit: leaf(loc + nor * R(.02, .18), nor + Vector((R(-.4, .4), side * .3, R(-.1, .5))), R(.85, 1.35), R(-.5, .5))
def hang(x, y, z, l, n=(0, -1, 0)):
    for k in range(int(l / .5)): leaf((x + math.sin(k * .5 + x) * .16, y - .1, z - k * .5), Vector(n) + Vector((R(-.7, .7), 0, .3)), R(1.0, 1.3) * (1 - .5 * k * .5 / l), R(-.5, .5))
for side in (-1, 1):
    for x, goal, n, sp, d in ((-10, (-8.5, 24), 36, .95, 5), (-7.4, (-2.5, 23.5), 38, .4, 3), (12, (19, 4.5), 22, .7, 4)): climb(x, 0, .2, goal, n, sp, d, side)
    for x, z, l in ((-4.6, 19.0, 5), (-3.9, 19.9, 3.2), (-5.4, 17.8, 3.6)): hang(x, side * 2.7, z, l, (0, side, 0))
ivy = build("Ivy", lv, lf, lambda c, n, k: (random.seed(k), mix(random.choice(LEAF), lin("22301c"), R(0, .4)))[1])

# fire basket: a tapering stone post with an iron basket on it. Flames come from the game
b = Pile()
for w, z0, z1 in ((1.5, -.5, .6), (1.15, .6, 1.3)): b.block(-w, w, -w, w, z0, z1, .06)
j = lambda w, z: [(-w, -w, z), (w, -w, z), (w, w, z), (-w, w, z)]
b.hexa(j(.95, 1.3) + j(.72, 4.3)); b.hexa(j(1.1, 4.3) + j(1.1, 4.85)); stones = len(b.v)
def bar(p, q, t): # a square iron bar
    p, q = Vector(p), Vector(q); d = (q - p).normalized(); u = d.cross((0, 0, 1) if abs(d.z) < .9 else (1, 0, 0)).normalized() * t; w = d.cross(u); b.hexa([e + a for e in (p, q) for a in (u + w, u - w, -u - w, w - u)])
for k in range(8):
    a, a2 = k * PI / 4, (k + 1) * PI / 4; c = lambda r, z, a=a: (r * math.cos(a), r * math.sin(a), z)
    bar(c(.5, 4.8), c(1.15, 5.7), .09); bar(c(1.15, 5.65), c(1.3, 6.75), .09)
    for r, z in ((1.15, 5.7), (1.26, 6.45)): bar(c(r, z), (r * math.cos(a2), r * math.sin(a2), z), .11)
for k in range(5): a = k * 1.26; bar((.7 * math.cos(a), .7 * math.sin(a), 5.2), (-.5 * math.cos(a + .5), -.5 * math.sin(a + .5), 6.1), .2)
basket = build("Basket", b.v, b.f, lambda c, n, k: stone(c, n, k) if c.z < 4.86 else (lin("2c1c14") if Vector((c.x, c.y)).length < .8 and c.z > 5 else IRON), .05)

# path: uneven flags that share their joints, sunken and gone towards the edges
f = Pile(); rows, cols = 15, 4
grid = [[(-6 + 12 * c / cols + (R(-.7, .7) if 0 < c < cols else R(-1.2, .9)), -26 + 52 * r / rows + R(-.75, .75)) for c in range(cols + 1)] for r in range(rows + 1)]
for r in range(rows):
    for c in range(cols):
        if c in (0, cols - 1) and random.random() < .22: continue
        q = [Vector(grid[a][e]) for a, e in ((r, c), (r, c + 1), (r + 1, c + 1), (r + 1, c))]; m = sum(q, Vector((0, 0))) / 4; z = R(.02, .2); t = (R(-.06, .06), R(-.06, .06))
        f.hexa([(*(m + (p - m) * .93), -.6) for p in q] + [(*(m + (p - m) * .9), z + (p - m).x * t[0] * .4 + (p - m).y * t[1] * .4) for p in q])
path = build("Path", f.v, f.f, lambda c, n, k: (random.seed(k), mix(random.choice(STONE), lin("3a3c40"), R(.1, .5)))[1], .1)
gear = [gate, ivy, basket, path]
print("GATE", {o.name: (sum(len(p.vertices) - 2 for p in o.data.polygons), [round(v, 1) for v in o.dimensions]) for o in gear})
sc = bpy.context.scene; sc.render.engine = "CYCLES"
if "bake" in args:
    sc.cycles.samples = 48; sc.render.bake.margin = 4
    for o in gear:
        for q in gear: q.hide_render = q is not o
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.002); bpy.ops.object.mode_set(mode="OBJECT"); pix = []
        for kind in ("AO", "DIFFUSE"):
            im = bpy.data.images.new(o.name + kind, 1024, 1024); im.colorspace_settings.name = "Non-Color" if kind == "AO" else "sRGB"
            nt = o.material_slots[0].material.node_tree; nd = nt.nodes.new("ShaderNodeTexImage"); nd.image = im; nt.nodes.active = nd
            bpy.ops.object.bake(type=kind, **({"pass_filter": {"COLOR"}} if kind == "DIFFUSE" else {})); pix.append(np.array(im.pixels[:]).reshape(-1, 4))
        px = pix[1].copy(); px[:, :3] *= .4 + .65 * np.clip(pix[0][:, :1], 0, 1); im.pixels = np.clip(px, 0, 1).ravel().tolist(); im.pack()
        m = bpy.data.materials.new(o.name); m.use_nodes = True; nd = m.node_tree.nodes.new("ShaderNodeTexImage"); nd.image = im; p = m.node_tree.nodes["Principled BSDF"]; p.inputs["Roughness"].default_value = .95; m.node_tree.links.new(nd.outputs[0], p.inputs["Base Color"]); o.data.materials[0] = m
    for q in gear: q.hide_render = False
    bpy.ops.object.select_all(action="DESELECT")
    for o in gear: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, "gate.glb"), export_format="GLB", export_yup=True, use_selection=True, export_vertex_color="NONE")

# picture: from the eyes of a player at night, and from the side. A plain body stands in the gate for the size
def solid(n, v, m=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=v[0]); o = bpy.context.object; o.scale = v[1]; mt = bpy.data.materials.new(n); mt.use_nodes = True; mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lin(v[2]), 1); mt.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; o.data.materials.append(mt); return o
solid("grass", ((0, 0, -.5), (300, 300, 1), "3b3f26"))
for v in (((0, -3, 3), (2, 1, 2), "26305c"), ((0, -3, 4.6), (1.2, 1.2, 1.2), "26305c"), ((-1.5, -3, 3), (1, 1, 2), "c9c2b4"), ((1.5, -3, 3), (1, 1, 2), "c9c2b4"), ((-.5, -3, 1), (1, 1, 2), "1c2342"), ((.5, -3, 1), (1, 1, 2), "1c2342")): solid("man", v)
basket.location = (-9.6, -11, 0); other = basket.copy(); sc.collection.objects.link(other); other.location.x = 9.6
def lamp(kind, loc, e, col, size, at=(0, 0, 8)):
    l = bpy.data.objects.new("L", bpy.data.lights.new("L", kind)); l.data.energy, l.data.color = e, col; l.location = loc; sc.collection.objects.link(l)
    if kind == "SUN": l.data.angle = size
    else: l.data.shadow_soft_size = size
    l.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
lamp("SUN", (-20, -30, 40), 1.7, (.62, .72, 1), .05)
for x in (-9.6, 9.6): lamp("POINT", (x, -11, 7.6), 2600, (1, .52, .2), .6)
lamp("POINT", (0, 16, 8), 3000, (1, .6, .3), 2)
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.16, .15, .3, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .55
sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = .5; sc.cycles.samples = 40; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1100, 760
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 26
for n, loc, at in (("a", (1.5, -37, 7.5), (0, 0, 11)), ("b", (-25, -24, 9), (1, 0, 9)), ("c", (4, 20, 6), (-4, 0, 13))):
    cam.location = loc; cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = os.path.join(out, "gate_" + n + ".png"); bpy.ops.render.render(write_still=True)
