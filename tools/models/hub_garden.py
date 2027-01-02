# The garden of the new hub: a round pond, one bent pale tree, graves and a broken arcade. One unit is one stud.
#   blender -b --factory-startup -P tools/models/hub_garden.py -- <out folder> [bake] [only=A,B]
# 92 x 104 with open sky. Ground at z = 0. The way in lies towards -Y. Graves look at -Y.
import bpy, math, os, random, sys
from mathutils import Vector
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from stonework import *
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(47); V = Vector
small, ring, blind = Arch(4, 6.2, 5.6, 1.2), Arch(5, 8, 5.02, 1.5), Arch(5, 11, 7, 1.3)

leaves = Leaves()
def strand(p, l): # one trailing twig of the tree, its leaves hanging
    a, n = R(0, 6.3), max(3, int(l / 1.15))
    for i in range(n): b = a + i * 2.4; leaves.leaf(V(p) + V((math.sin(i * .5 + a) * .25, math.cos(i * .4 + a) * .25, -i * 1.15)), (math.cos(b), math.sin(b), .35), R(1.15, 1.6) * (1.1 - .45 * i / n), R(-.3, .3), .5)
def pale_tree(): # the trunk leans far over the water, as if it looked for something in it
    g = Wood(); P = bend([(0, 0, -.8), (-1.6, .2, 5), (-.6, .5, 10.5), (4, .8, 15.2), (10.5, .6, 18), (17, 0, 18.8), (22, -.6, 17.6)], 3); g.tube(P, 2.3, .55, 8)
    for i in range(6):
        a = i * 1.05 + .3; l = R(5, 9); g.tube(bend([(-.9 + math.cos(a) * .6, math.sin(a) * .6, 3.6), (math.cos(a) * 2.3, math.sin(a) * 2.3, .9), (math.cos(a + .25) * l, math.sin(a + .25) * l, -.6)], 2), 1.1, .25, 5)
    for i, (k, a, l) in enumerate(((6, 2.6, 9), (7, -2, 8), (9, 1.4, 10), (10, -1.3, 10), (12, .9, 9), (13, -1.1, 9), (15, 1.2, 7), (16, -.9, 7), (8, 3.4, 7))):
        p = P[min(k, len(P) - 1)]; d = V((math.cos(a), math.sin(a), .55)); Q = bend([p, p + d * l * .45, p + V((d.x, d.y, .28)) * l * .8, p + V((d.x, d.y, .08)) * l], 2); g.tube(Q, .75, .15, 5)
        for j, q in enumerate(Q[2:]):
            for _ in range(3): strand(q + V((R(-1.4, 1.4), R(-1.4, 1.4), R(-.3, .4))), R(3.5, 8.5) + j * .4)
        for _ in range(26): n = V((R(-1, 1), R(-1, 1), R(.1, 1))).normalized(); leaves.kite(Q[-3] + V((n.x * 3.4, n.y * 3.4, n.z * 1.5)), n + V((0, 0, .5)), R(1.1, 1.7), R(0, 6.3), .24)
    for q in P[9:]:
        for _ in range(2): strand(q + V((R(-.8, .8), R(-1, 1), -.3)), R(3, 6.5))
        for _ in range(12): n = V((R(-1, 1), R(-1, 1), R(.2, 1))).normalized(); leaves.kite(q + V((n.x * 3, n.y * 3, n.z * 2)), n + V((0, 0, .5)), R(1.1, 1.7), R(0, 6.3), .24)
    return g
def pond_rim(): # worn stones round the water, a few have slid in
    g = Pile(); n = 30
    for i in range(n):
        if i in (4, 13, 14, 23): continue
        a, b = 2 * PI * i / n + .012, 2 * PI * (i + 1) / n - .012; r0, r1, z, t = 15 + R(-.2, .25), 17.6 + R(-.3, .5), R(-.12, .22), R(-.16, .16); P = [(r * math.cos(q), r * math.sin(q)) for r, q in ((r0, a), (r1, a), (r1, b), (r0, b))]
        g.hexa([(x + R(-.06, .06), y + R(-.06, .06), zz + z + (t if k in (0, 3) else -t) * (zz > 0)) for zz in (-2.4, .55) for k, (x, y) in enumerate(P)])
    for x, y, w, a in ((13.2, 4.6, 1.3, .6), (-12.6, 5, 1.1, 2), (2.2, -13.3, 1.2, 1.3)): c, s_ = math.cos(a) * w, math.sin(a) * w; g.hexa([(x + c * p - s_ * q * .7, y + s_ * p + c * q * .7, z + p * .25) for z in (-2, -.35) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return g
def pads(): # leaves that lie on the water
    g = Leaves(); g.plain = set()
    for cx, cy, m in ((-7.5, 6, 7), (8, -7.5, 6), (-9.5, -5, 4), (6.5, 9, 3)):
        for _ in range(m):
            x, y, r, a = cx + R(-3, 3), cy + R(-2.6, 2.6), R(.7, 1.35), R(0, 6.3); i = len(g.v); g.v += [(x, y, .07)] + [(x + math.cos(a + k * .72) * r, y + math.sin(a + k * .72) * r, .05 + R(0, .09)) for k in range(9)]; g.f += [(i, i + k, i + k + 1) for k in range(1, 9)]
        i = len(g.v)
        for k in range(9): b = k * 2.1; g.kite((cx + math.cos(b) * .1, cy + math.sin(b) * .1, .16), (math.cos(b) * (1.2 if k < 5 else .5), math.sin(b) * (1.2 if k < 5 else .5), 1), .62, b + PI / 2, .34)
        g.plain |= set(range(i, len(g.v)))
    return g
def slab(g, prof, y0, y1, j=.05): # an upright stone with the outline prof (x, z), its front edge worn
    n, i = len(prof), len(g.v); cx, cz = sum(p[0] for p in prof) / n, sum(p[1] for p in prof) / n; P = [(x + R(-j, j), z + R(-j, j)) for x, z in prof]
    for y, k in ((y0, .9), (y0 + .16, 1), (y1, 1)): g.v += [(cx + (x - cx) * k, y, cz + (z - cz) * k) for x, z in P]
    g.f += [tuple(range(i, i + n)), tuple(i + 2 * n + k for k in reversed(range(n)))] + [(i + a * n + k, i + a * n + n + k, i + a * n + n + (k + 1) % n, i + a * n + (k + 1) % n) for a in (0, 1) for k in range(n)]
def foot(g, w, d): g.block(-w, w, -d, d, -1, .5, .1); g.block(-w * .82, w * .82, -d * .75, d * .75, .5, .95, .06)
def dome(w, z, n=6): return [(w * math.cos(PI * k / n), z + w * .85 * math.sin(PI * k / n)) for k in range(n + 1)]
def grave_round(): # round head, a sunken field where the name was
    g = Pile(); foot(g, 2, 1); slab(g, [(-1.5, .9), (1.5, .9)] + dome(1.6, 3.6), -.45, .45); slab(g, [(-1, 1.5), (1, 1.5), (1, 3.4), (.6, 3.9), (-.6, 3.9), (-1, 3.4)], -.62, -.3, .03); g.block(-1.5, 1.5, -6.4, -1.3, -.6, .22, .1, 0); return g
def grave_tall(): # narrow, pointed, with shoulders
    g = Pile(); foot(g, 1.9, 1.1); slab(g, [(-1.2, .9), (1.2, .9), (1.3, 4.3), (1.75, 4.6), (1.75, 5.3), (.95, 5.8), (0, 7.1), (-.95, 5.8), (-1.75, 5.3), (-1.75, 4.6), (-1.3, 4.3)], -.5, .5); slab(g, [(0, 4.3), (.62, 5), (0, 5.8), (-.62, 5)], -.72, -.4, .02); [slab(g, [(-.75, z), (.75, z), (.75, z + .2), (-.75, z + .2)], -.6, -.4, .02) for z in (2, 2.6, 3.2)]; return g
def grave_broken(): # snapped, the head lies in the grass before it
    g = Pile(); foot(g, 2, 1); slab(g, [(-1.5, .9), (1.5, .9), (1.55, 3), (.6, 2.5), (-.2, 2.9), (-1.5, 2.1)], -.45, .45); n = len(g.v); slab(g, [(-1.5, .2), (-.2, .9), (.6, .5), (1.5, .9)] + dome(1.55, 1.7), -.45, .45); t = 1.42
    for i in range(n, len(g.v)): x, y, z = g.v[i]; g.v[i] = (x * .94 - z * .34 + 1, -3.1 - z * math.sin(t) * .94 - x * .34 + y * math.cos(t), .5 - y * .95 + z * .05)
    return g
def grave_tomb(): # a chest of stone, its lid cracked and pushed aside
    g = Pile(); g.block(-2.7, 2.7, -4.6, 4.6, -1, .5, .08)
    for sd in (-1, 1):
        for y in (-4, -1.35, 1.35, 4): g.block(*sorted((sd * 1.6, sd * 2.25)), y - .32, y + .32, .5, 3, .04)
        g.block(*sorted((sd * 1.5, sd * 1.95)), -4, 4, .5, 3, .04)
    for y in (-4, 4): g.block(-1.7, 1.7, y - .25, y + .25, .5, 3, .04)
    g.hexa([(x + (.35 if y < 0 else .1), y, z) for z in (3.05, 3.75) for x, y in ((-2.55, -4.7), (2.55, -4.7), (2.55, .8), (-2.55, -.2))]); g.hexa([(x - .15, y, z + (y - .2) * -.09) for z in (3.05, 3.75) for x, y in ((-2.55, .05), (2.55, 1.05), (2.55, 4.8), (-2.55, 4.8))]); return g
def grave_pillar(): # somebody who mattered: a leaning shaft with a draped urn
    g = Pile(); g.block(-1.7, 1.7, -1.7, 1.7, -1, .8, .1); g.block(-1.3, 1.3, -1.3, 1.3, .8, 1.9, .06); g.lathe(((1.05, 1.9), (.95, 2.2), (.78, 6.6), (1.05, 6.9), (1.1, 7.2)), 8); g.lathe(((.5, 7.2), (.4, 7.5), (.95, 8.3), (1, 8.8), (.55, 9.3), (.66, 9.5), (.2, 9.9)), 8, fold=lambda z, u: 1 + .1 * math.sin(4 * u) * (z > 8)); return g
def lantern(): # open on four sides, the flame stands at 3.9
    g = Pile(); g.lathe(((1.3, -.6), (1.3, .35), (.8, .7), (.55, 1), (.5, 2.7), (.95, 3.1), (1.35, 3.3), (1.35, 3.6)), 6)
    for a in range(4): x, y = (math.cos(PI / 4 + a * PI / 2) * 1.05, math.sin(PI / 4 + a * PI / 2) * 1.05); g.block(x - .2, x + .2, y - .2, y + .2, 3.6, 5.1, .03)
    g.lathe(((1.3, 5.1), (1.95, 5.15), (1.85, 5.45), (.9, 6.05), (.35, 6.4), (.42, 6.7), (.1, 7.1)), 6); return g
def arcade(torn): # two round arches on a column, they carry nothing any more
    g = Pile(); tops = [15.4 + 1.5 * math.sin(i * .9 + .4) + R(-.5, .5) for i in range(9)]
    for m in (-6.4, 6.4):
        if torn and m > 0: # what still hangs over from the column
            for i in range(3): a0, a1 = PI - ring.end * i / 7, PI - ring.end * (i + 1) / 7 + .01; g.hexa([(m + r * math.cos(a), y, 8 + r * math.sin(a)) for y in (-1.3, 1.3) for r, a in ((5.02, a0), (6.5, a0), (6.5, a1), (5.02, a1))])
        else: ring.stones(g, m, -1.3, 1.3, 7, ((0, .5, 0), (.5, 1, -.3)))
    def post(x, k=1): g.lathe(((1.9, -1), (1.9, .7), (1.45, 1.1), (1.15, 1.4), (1.08, 6.6), (1.3, 6.8), (1.85, 7.7), (1.9, 8.1)), 8, at=(x, 0))
    post(0); post(-12.8); z = 8
    if torn: g.lathe(((1.9, -1), (1.9, .7), (1.45, 1.1), (1.15, 1.4), (1.1, 2.9), (.5, 3.7)), 8, at=(12.8, 0))
    else: post(12.8)
    while z < 17.5:
        h = R(1.5, 2.1); q = max(ring.reach(z + .05, 1.55), 0)
        for a, b in (((-14, -6.4 - q), (-6.4 + q, 6.4 - q), (6.4 + q, 14)) if q else ((-14, 14),)):
            x = a
            while x < b - .4:
                w = min(R(2.2, 3.8), b - x); w = b - x if b - x - w < .8 else w; c = min(tops[max(0, min(8, int((p + 14) / 28 * 9)))] for p in (x + .1, x + w - .1))
                if z + h * .5 < c and not (z > 12.4 and abs(abs(x + w / 2) - 6.4) < 4.6) and not (torn and x + w > 3.2 - (z - 8) * .35): g.block(x + .03, x + w - .03, -1.15 + R(-.1, .1), 1.15 + R(-.1, .1), z + .03, z + h - .03, .07)
                x += w
        z += h
    return g
def garden_wall(door=False): # 23 long, 32 high: the back of the castle, with a walled-up window and a pier at one end
    g = Wall(); hole = small if door else blind; g.rows(-11.5, 11.5, .1, 0 if door else -2, 32, lambda z: hole.reach(z, 1)); g.block(-11.5, 11.5, -.9, 1, 22.4, 23.4, .05)
    if door: small.stones(g, 0, 0, 3, 5); small.jamb(g, 0, 0, 3, 0); return g
    blind.stones(g, 0, 0, 2.6, 6); blind.jamb(g, 0, 0, 2.6, 3); g.block(-7, 7, -1, 2.6, 1.8, 3, .08); g.block(-6.4, 6.4, 2.7, 3.1, 2, blind.top + 1, 0)
    z = 3
    while z < blind.top: h = R(1.7, 2.4); q = blind.reach(z, .2); q and g.course(-q, q, 1.7, 2.6, z, z + h, 2.8); z += h
    for z0, z1, d in ((-2, 9, 3.4), (9, 19, 2.5), (19, 27, 1.5)):
        z = z0
        while z < z1 - .2: h = min(R(2, 2.8), z1 - z); g.block(8.9, 11.9, -d, .6, z + .03, z + h - .03, .08); z += h
        g.hexa([(x, y, z1 + q) for q, e in ((0, d), (1.2, d - 1)) for x, y in ((8.8, -e - .1), (12, -e - .1), (12, .6), (8.8, .6))])
    return g
def worn_wall(top): # the same wall with its top fallen in, down to top(x)
    g = garden_wall(); owner = list(range(len(g.v)))
    def find(i):
        while owner[i] != i: owner[i] = owner[owner[i]]; i = owner[i]
        return i
    for f in g.f:
        for i in f[1:]: owner[find(i)] = find(f[0])
    stones = {}
    for i, p in enumerate(g.v): stones.setdefault(find(i), []).append(p)
    gone = {k for k, P in stones.items() if sum(p[2] for p in P) / len(P) > top(sum(p[0] for p in P) / len(P))}
    g.f = [f for f in g.f if find(f[0]) not in gone]; used = sorted({i for f in g.f for i in f}); new = {i: j for j, i in enumerate(used)}
    g.v = [g.v[i] for i in used]; g.plain = {new[i] for i in g.plain if i in new}; g.f = [tuple(new[i] for i in f) for f in g.f]
    for k, P in stones.items(): # a back for each loose stone, so no light comes through the joints
        if k not in gone and max(p[2] for p in P) > 23.5 and len(P) > 4: x, z = [p[0] for p in P], [p[2] for p in P]; i = len(g.v); g.v += [(a, .5, c) for a, c in ((min(x) - .05, min(z) - .05), (max(x) + .05, min(z) - .05), (max(x) + .05, max(z)), (min(x) - .05, max(z)))]; g.f.append((i, i + 1, i + 2, i + 3)); g.plain |= set(range(i, i + 4))
    return g
def path(): # slabs sunk in the grass, 30 along +Y, in a soft bend
    g = Pile(); y = 0
    while y < 30:
        l = R(2.4, 3.6); m = 3 * math.sin(y / 30 * PI); cut = [-3.1, R(-.8, .8), 3.1]
        for a, b in zip(cut, cut[1:]):
            if random.random() > .16: q = lambda: R(-.3, .3); g.tile([(m + a + q() + .1, y + .12), (m + b - .12 + q(), y + .12 + q() * .5), (m + b - .12 + q(), y + l - .12), (m + a + q() + .1, y + l - .12 + q() * .5)], .22 + R(-.1, .08), R(-.05, .05), R(-.05, .05), .7)
        y += l
    return g
def silver(c, n, k): random.seed(k); return mix(mix(lin(random.choice(("d5d8c8", "c2c9b9", "e2e2d4", "b3bfae"))), lin("93a298"), R(0, .35)), lin("66766f"), max(0, min(.3, (11 - c.z) / 24)))
def ashen(c, n, k): random.seed(k + int(c.z / 3)); b = mix(lin(random.choice(("a8a294", "969184", "b5b0a2"))), lin("5d5a54"), R(.05, .4)); return mix(b, lin("47522f"), .6) if n.z > .5 and c.z < 5 else b
def water_leaf(c, n, k): random.seed(k); return mix(lin("d8d2c4"), lin("b49a9c"), R(0, .5)) if k in PLAIN else mix(lin(random.choice(("3d5232", "4a5c36", "34482f"))), lin("1c2a20"), R(0, .5))
def old(c, n, k): random.seed(k); b = mix(lin(random.choice(("7b7e7a", "6d7170", "858680"))), lin("3f4546"), R(.15, .55)); return mix(b, lin("4c5a30"), .65) if n.z > .5 and random.random() < .55 else b

GRAVES = ("GraveRound", "GraveTall", "GraveBroken", "GraveTomb", "GravePillar")
t = pale_tree()
gear = [S("PaleTree", t, ashen), S("PaleLeaves", leaves, silver), S("PondRim", pond_rim(), old), S("Pads", pads(), water_leaf), *[S(n, f(), old) for n, f in zip(GRAVES, (grave_round, grave_tall, grave_broken, grave_tomb, grave_pillar))],
    S("Lantern", lantern(), old), S("GardenArch", arcade(False)), S("GardenArchTorn", arcade(True)), S("GardenWall", garden_wall()), S("GardenDoor", garden_wall(True)), S("GardenWallTornA", worn_wall(lambda x: 33 - 9 * math.exp(-((x + 3) / 4.5) ** 2) - 2.5 * (x > 5))), S("GardenWallTornB", worn_wall(lambda x: 24.5 + 3 * math.sin(x * .5) * (x > -4) + 8 * (x < -7.5))), S("GardenPath", path(), flag)]
finish(gear, ("PaleLeaves", "Pads", "GardenWall", "GardenDoor", "GardenWallTornA", "GardenWallTornB"))
for o in gear: stain(o, ("GardenWall", "GardenDoor", "GardenWallTornA", "GardenWallTornB", "GardenArch", "GardenArchTorn") + GRAVES + ("Lantern",), ("GardenPath", "PondRim"), ("GardenWall", "GardenDoor", "GardenWallTornA", "GardenWallTornB", "GardenArch", "GardenArchTorn") + GRAVES)
if "bake" in args: bake(gear, os.path.join(out, "garden.glb"), .6)

put("PaleTree", -25, 4); put("PaleLeaves", -25, 4); put("PondRim", -7, 4); put("Pads", -7, 4); put("GardenPath", 7, -50, .1); put("GardenArch", -16, -22); put("GardenArchTorn", 16, -22)
for i in range(4): put("GardenDoor" if i == 1 else "GardenWallTornB", 30 - 23 * i, -52, 0, 180); put("GardenWall" if i % 2 else "GardenWallTornA", 46, 40.5 - 23 * i, -1, -90)
for i, (x, y, a) in enumerate(((24, -8, 8), (33, -6, -6), (22, 4, 3), (35, 8, -12), (26, 16, 10), (36, 22, -4), (20, 27, 15), (-34, -18, 12), (-38, -6, -8), (-30, 26, 20))): put(GRAVES[(0, 1, 2, 4, 0, 3, 1, 3, 0, 1)[i]], x, y, 0, a)
for x, y in ((11, -8), (14, 16), (-24, -12), (-17, 23)): put("Lantern", x, y)
solid("ground", ((0, 0, -1), (110, 120, 2), "333d1f")); solid("water", ((-7, 4, .02), (26, 26, .1), "10191c")); solid("sea", ((0, 900, -60), (4000, 1600, 1), "9aa8b0"))
shoot(gear, os.path.join(out, "garden_"), ((4, -16, 2.5), (2, 1, 5), "26305c"), ((90000, (-60, 60, 70), (.8, .88, 1), 12), (700, (11, -8, 4.6), (1, .7, .4), .2), (700, (14, 16, 4.6), (1, .7, .4), .2), (700, (-24, -12, 4.6), (1, .7, .4), .2)),
    (("a", (8, -46, 6), (-6, 4, 9)), ("b", (16, -10, 6), (-18, 8, 10)), ("c", (38, 32, 7), (-10, -20, 8)), ("d", (12, 6, 5), (36, 8, 3))), .8)
