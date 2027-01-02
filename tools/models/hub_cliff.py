# The north cliff of the new hub: the gold tree where a run starts, the ring the team stands in, what is left of the outer wall. One unit is one stud.
#   blender -b --factory-startup -P tools/models/hub_cliff.py -- <out folder> [bake]
# The tree stands at 0,0 on ground at z = 0. The ruin lies towards -Y, the sea towards +Y.
import bpy, math, os, random, sys
from mathutils import Vector
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from stonework import *
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(23); V = Vector
crown = (Leaves(), Leaves())
def cloud(p, r, n): # leaves laid over a flat dome, so a branch ends in a heap and not in a spray
    for _ in range(n):
        a, u = R(0, 2 * PI), R(0, 1) ** .6; d = V((math.cos(a) * u, math.sin(a) * u, math.sqrt(1 - u * u) * .5 - .1)); q = p + d * r
        crown[0 if q.x < 0 else 1].kite(q, d + V((R(-.45, .45), R(-.45, .45), .5)), R(1.5, 2.3), R(0, 6.3), .46)
def tree(): # several trunks grown into one, wide and old
    g = Wood()
    for i in range(7): # the strands that make the trunk, each with its own root
        a = i * 2 * PI / 7 + R(-.2, .2); out_ = R(16, 27); P = []
        for z, r, tw in ((-.8, out_, -.35), (.3, out_ * .62, -.2), (1.6, out_ * .36, -.1), (6, 4.6, .1), (13, 3.1, .45), (20, 2.7, .85), (27, 4.2, 1.2)): P.append((math.cos(a + tw) * r, math.sin(a + tw) * r, z))
        g.tube(bend(P[::-1], 2), 2.3, .5, 7)
        b = a - .1; g.tube(bend([(math.cos(b) * out_ * .36, math.sin(b) * out_ * .36, 1.3), (math.cos(b + .3) * out_ * .6, math.sin(b + .3) * out_ * .6, .4), (math.cos(b + .42) * out_ * .9, math.sin(b + .42) * out_ * .9, -.5)], 2), 1, .2, 5)
    def limb(p, d, l, r, deep):
        P = [p]
        for i in range(5): d = (d + V((R(-.3, .3), R(-.3, .3), R(-.12, .2)))).normalized(); P.append(P[-1] + d * l / 5)
        g.tube(P, r, r * .45, 6 if deep < 2 else 4)
        if deep < 2:
            for k in range(3): q = P[2 + k + (k > 1)] if 2 + k < 5 else P[5]; limb(q, (d + V((R(-1, 1), R(-1, 1), R(-.1, .5)))).normalized(), l * R(.5, .65), r * .5, deep + 1)
        else: cloud(P[-1], R(7, 9.5), 52)
        if deep == 1: cloud(P[-1] + V((0, 0, 1)), R(7, 9), 46)
    for i in range(7):
        a = i * 2 * PI / 7 + 1.15; limb(V((math.cos(a) * 3.4, math.sin(a) * 3.4, 25)), V((math.cos(a), math.sin(a), R(.2, .6))).normalized(), R(26, 33), 1.8, 0)
    limb(V((0, 0, 26)), V((.1, -.1, 1)), 18, 1.6, 0); return g
def fallen(): # leaves on the ground, thick at the trunk
    g = Leaves()
    for _ in range(760): a, r = R(0, 6.3), 5 + 33 * R(0, 1) ** .8 + 2 * math.sin(len(g.v)); g.kite((math.cos(a) * r, math.sin(a) * r, .12 + R(0, .1)), (R(-.25, .25), R(-.25, .25), 1), R(.6, 1.15), R(0, 6.3), .48)
    return g
def ring(): # worn slabs in two broken rings round the tree, sunk in the grass
    g = Pile()
    for r0, r1, n in ((28, 32.4, 34), (33, 37, 40)):
        for i in range(n):
            a, b = 2 * PI * i / n, 2 * PI * (i + 1) / n; m = (a + b) / 2
            if random.random() < .3 or math.sin(m) > .55: continue
            P = [(r * math.cos(t), r * math.sin(t)) for r, t in ((r0 + R(0, .3), a + .012), (r1 - R(0, .4), a + .012), (r1 - R(0, .4), b - .012), (r0 + R(0, .3), b - .012))]; z = R(-.08, .1); t = (R(-.1, .1), R(-.1, .1))
            g.hexa([(x, y, zz + z + (k - 1.5) * t[0] * .5) for zz in (-.9, .28) for k, (x, y) in enumerate(P)])
    return g
def marker(): # a low worn stone beside which one of the team stands, a bowl cut in its top
    g = Pile(); g.block(-1.5, 1.5, -1.1, 1.1, -.6, .7, .12); g.hexa([(x * k + R(-.06, .06), y * k * .75 + R(-.06, .06), z) for z, k in ((.7, 1.15), (3.4, .9)) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]); g.lathe(((.9, 3.4), (1.25, 3.9), (1, 4), (.55, 3.6)), 8); return g
def parapet(): # 18 long, a wall at the edge that has mostly gone over it
    g = Pile(); z = -1.5
    top = [R(1.5, 7.5) for _ in range(7)]
    while z < 7:
        h = R(1.5, 2.1); x = -9 + R(-.6, .6)
        while x < 9:
            w = R(2.6, 4.2); c = min(top[max(0, min(6, int((q + 9) / 18 * 7)))] for q in (x + .1, x + w / 2, x + w - .1))
            if z < c: g.block(x + .05, x + w - .05, -1.4 + R(-.12, .12), 1.4 + R(-.12, .12), z, z + h - .05, .12)
            x += w
        z += h
    for _ in range(7): x, y, w, a = R(-9, 9), R(-5, -2), R(.5, 1.1), R(0, 3); c, s_ = math.cos(a), math.sin(a); g.hexa([(x + c * p * w - s_ * q * w * .7, y + s_ * p * w + c * q * w * .7, -.3 + zz * w * 1.2 + p * .15) for zz in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return g
def buttress(): # stands against the outside of the nave, 46 high, steps back twice
    g = Pile(); z = -3
    while z < 46:
        h = R(2.2, 3.2); d = 11 if z < 16 else (8 if z < 32 else 5); w = 4.5 if z < 32 else 3.8
        for a, b in ((-w, R(-.8, .8)), (None, w)): a = last if a is None else a; last = b; g.block(a + .04, b - .04, 0, d + R(-.12, .12), z, z + h - .05, .14)
        z += h
    for z0, d in ((16, 11), (32, 8)): g.hexa([(x, y, z) for x, y, z in ((-4.8, d - 3.4, z0), (4.8, d - 3.4, z0), (4.8, d + .5, z0), (-4.8, d + .5, z0), (-4.8, d - 3.4, z0 + 3.4), (4.8, d - 3.4, z0 + 3.4), (4.8, d - 3, z0 + 3.2), (-4.8, d - 3, z0 + 3.2))])
    return g
def crag(): # rock that breaks out of the grass at the edge
    g = Pile()
    for x, y, w, h, a in ((0, 0, 5, 7, .2), (-5, 1.5, 3.6, 4.4, .9), (5.5, -.6, 3.8, 5, -.5), (2, -4, 2.8, 2.6, .4), (-3, -3.6, 2.2, 1.8, 1.4)):
        c, s_ = math.cos(a), math.sin(a); n = 6; lo = [(R(.85, 1.15) * w * math.cos(t), R(.6, .85) * w * math.sin(t)) for t in [2 * PI * i / n for i in range(n)]]; dx, dy = R(-.25, .25) * h, R(0, .35) * h; i = len(g.v)
        for z, k, m in ((-3, 1.1, 0), (h * .55, .92, .5), (h, .5, 1)): g.v += [(x + c * (p * k + dx * m) - s_ * (q * k + dy * m), y + s_ * (p * k + dx * m) + c * (q * k + dy * m), z + (R(-.7, .7) if m else 0)) for p, q in lo]
        g.f += [(i + n * l + k, i + n * l + (k + 1) % n, i + n * l + n + (k + 1) % n, i + n * l + n + k) for l in (0, 1) for k in range(n)]; g.f.append(tuple(i + 2 * n + k for k in range(n)))
    return g
def gold(c, n, k): random.seed(k); return mix(mix(lin(random.choice(("d99a35", "c98226", "e0ad4e", "b86f22"))), lin("7a3f16"), R(0, .35)), lin("53300f"), max(0, min(.55, (34 - c.z) / 18)))
def litter(c, n, k): random.seed(k); return mix(lin(random.choice(("c98226", "b86f22", "8f5a1e", "d99a35"))), lin("4a2c12"), R(0, .5))
def bark(c, n, k): random.seed(k + int(c.z / 4)); b = mix(lin(random.choice(("6b5a48", "5a4b3d", "77664f"))), lin("3a3028"), R(0, .35)); return mix(b, lin("3f4a26"), .6) if n.z > .5 and c.z < 9 and random.random() < .7 else b
def rock(c, n, k): random.seed(k + int(c.x * 2)); b = mix(lin("5d6468"), lin("3b4247"), R(.1, .7)); return mix(b, lin("3c4826"), .7) if n.z > .6 else b
t = tree()
gear = [S("GoldTree", t, bark), S("GoldLeavesW", crown[0], gold), S("GoldLeavesE", crown[1], gold), S("GoldFall", fallen(), litter), S("TreeRing", ring(), flag), S("Marker", marker()), S("Parapet", parapet()), S("Buttress", buttress()), S("Crag", crag(), rock)]
finish(gear, ("GoldLeavesW", "GoldLeavesE", "GoldFall"))
for o in gear: stain(o, ("Parapet", "Buttress", "Marker"), ("TreeRing",), ("Parapet", "Buttress", "Marker"))
if "bake" in args: bake(gear, os.path.join(out, "cliff.glb"), .6)

def put(n, x, y, z=0, turn=0, k=1): c = bpy.data.objects[n].copy(); c.location, c.rotation_euler.z = (x, y, z), math.radians(turn); c.scale = (k, k, k); bpy.context.scene.collection.objects.link(c); return c
for n in ("GoldTree", "GoldLeavesW", "GoldLeavesE", "GoldFall", "TreeRing"): put(n, 0, 0)
for i in range(4): a = math.radians(-90 + (i - 1.5) * 26); put("Marker", 30 * math.cos(a), 30 * math.sin(a), 0, math.degrees(a) + 90)
for x, y, a in ((-50, 52, 12), (-20, 57, -4), (38, 55, -10), (62, 20, -80), (-62, 10, 84)): put("Parapet", x, y, 0, a)
for x, y, a in ((14, 56, 0), (-36, 55, 40), (60, 44, 120), (-62, 36, 70), (58, -14, 200)): put("Crag", x, y, 0, a)
for x in (-46, -26, 27, 46): put("Buttress", x, -73)
for o in gear: o.hide_render = True
solid("ground", ((0, 0, -1), (150, 128, 2), "39451f")); solid("sea", ((0, 900, -60), (4000, 1700, 1), "9aa8b0")); solid("man", ((3, -34, 2.5), (2, 1, 5), "26305c")); solid("nave", ((0, -84, 24), (96, 18, 48), "42474c"))
lamp("SUN", (-60, 90, 80), 2.6, (.95, .95, 1), .2, (0, 0, 0))
sc = bpy.context.scene; sc.render.engine = "CYCLES"; w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.5, .58, .64, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .7
sc.view_settings.view_transform = "Standard"; sc.cycles.samples = 32; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1100, 620
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 20; cam.data.clip_end = 5000
for n, loc, at in (("a", (6, -62, 7), (0, 0, 24)), ("b", (-18, -38, 6), (6, 4, 14)), ("c", (26, 44, 7), (0, -70, 26))):
    cam.location = loc; cam.rotation_euler = (V(at) - V(loc)).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = os.path.join(out, "cliff_" + n + ".png"); bpy.ops.render.render(write_still=True)
