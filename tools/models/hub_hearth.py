# Two rooms of the new hub: Tobb's cellar full of bottled dreams, and the dining hall with its great hearth. One unit is one stud.
#   blender -b --factory-startup -P tools/models/hub_hearth.py -- <out folder> [bake] [only=A,B]
# Cellar 62 x 40 in bays of 20.67 x 20, vault from 5.5 to 15. Dining hall 100 x 58 in bays of 20, ceiling at 33. Wall pieces stand with their face on y = 0 and look at -Y.
import bpy, math, os, random, sys
from mathutils import Vector
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from stonework import *
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(33)
V = Vector; A, B, FOOT, RISE = 10.33, 10, 5.5, 9.5; TOP, BAY = 33, 20
MOUTH, HIGH = 13, 16 # half width and height of the hearth
small = Arch(4, 6.2, 5.6, 1.2)

def crown(t): return FOOT + RISE * math.sqrt(max(0, 1 - t * t))
def groin(): # one bay of crossing vaults
    g = Pile(); n = 10; cut = [math.sin(PI * (i / n - .5)) for i in range(n + 1)]
    for turn in (0, 1):
        for sd in (-1, 1):
            for a, b in zip(cut, cut[1:]):
                m = (abs(a) + abs(b)) / 2; rows = [0, 1] if m > .55 else [0, R(.4, .6), 1]
                for p, q in zip(rows, rows[1:]):
                    o = R(-.1, .1); P = lambda t, s, up: ((t * A, sd * (abs(t) + (1 - abs(t)) * s) * B) if not turn else (sd * (abs(t) + (1 - abs(t)) * s) * A, t * B)) + (crown(t) + up,)
                    e = .006; g.hexa([P(t, s, up) for up in (o, .9) for t, s in ((a + e, p + e), (b - e, p + e), (b - e, q - e), (a + e, q - e))])
    return g
def cellar_rib(): # crosses 20.67 along x, scale it a little for the other way
    g = Pile(); n = 11
    for i in range(n):
        a, b = PI * i / n + .006, PI * (i + 1) / n - .006; P = lambda t, k: ((A - k) * math.cos(t), FOOT + (RISE - k) * math.sin(t)); d = R(-.06, .06)
        g.hexa([(x, y, z) for y in (-1 + d, 1 + d) for x, z in (P(a, .8), P(a, -.3), P(b, -.3), P(b, .8))])
    return g
def cellar_post(): g = Pile(); g.lathe(((2.7, 0), (2.7, .8), (2.1, 1.3), (1.9, 1.4), (1.8, 4.1), (2.1, 4.3), (2.7, 5), (2.9, 5.1), (2.9, 5.8)), 8); return g
def cellar_wall(): g = Wall(); g.rows(-A, A, .1, 0, 15.4); return g
def cellar_door(): g = Wall(); small.stones(g, 0, 0, 3, 5); small.jamb(g, 0, 0, 3, 0); g.rows(-A, A, .1, 0, 15.4, lambda z: small.reach(z, 1)); return g

def wheel(g, x, y, r): # a cart wheel that faces -Y
    n = 14; P = lambda q, a: (x + q * math.cos(a), r + q * math.sin(a))
    for k in range(n): a, b = 2 * PI * k / n, 2 * PI * (k + 1) / n - .02; g.hexa([(p, e, z) for e in (y - .22, y + .22) for p, z in (P(r - .5, a), P(r, a), P(r, b), P(r - .5, b))])
    for k in range(7):
        a = 2 * PI * k / 7 + .2; d = (-math.sin(a) * .14, math.cos(a) * .14); p, q = P(.3, a), P(r - .4, a)
        g.hexa([(u[0] + d[0] * s_, e, u[1] + d[1] * s_) for e in (y - .12, y + .12) for u, s_ in ((p, -1), (q, -1), (q, 1), (p, 1))])
    g.block(x - .5, x + .5, y - .5, y + .4, r - .5, r + .5, .05)
def cart(): # the cart he came with, its side let down for a counter. Customers stand at -Y
    g = Pile()
    for k in range(5): g.block(-7.5, 7.5, -2.6 + k * 1.12, -1.56 + k * 1.12, 3.1, 3.45 + R(-.04, .04), .03)
    g.block(-7.8, 7.8, -4.3, -2.7, 3.35, 3.65, .03)
    for x in (-5, 0, 5): g.block(x - .2, x + .2, -4.1, -2.7, 2.9, 3.35, .02)
    for x in (-7.2, 7.2): g.block(x - .25, x + .25, 2.5, 3, 0, 11.4, .04); g.block(x - .25, x + .25, -2.9, -2.4, 0, 9.4, .04); g.hexa([(x + p, y, z + q) for p in (-.2, .2) for y, z, q in ((-2.6, 9, 0), (2.9, 11, 0), (2.9, 11, .4), (-2.6, 9, .4))])
    for y, z in ((2.75, 11.2), (-2.65, 9.2)): g.block(-7.5, 7.5, y - .18, y + .18, z, z + .4, .04)
    for z in (5.6, 7.9): g.block(-7, 7, 1.6, 2.9, z, z + .25, .02)
    for x in (-7, -2.3, 2.3, 7): g.block(x - .14, x + .14, 2.6, 2.9, 3.4, 11, .02)
    wheel(g, -9.1, .4, 2.9); wheel(g, 9.1, -.3, 2.9)
    return g
def canopy(): # striped cloth over the cart, sagging, with a ragged edge
    g = Pile(); n = 10; cols = ("5a3028", "8a7a58"); shapes = []
    for i in range(n): a, b = -8.4 + 16.8 * i / n, -8.4 + 16.8 * (i + 1) / n; shapes += [(cols[i % 2], [(a, 3.4), (b, 3.4), (b, 0), (a, 0)]), (cols[i % 2], [(a, 0), (b, 0), (b, -3.8), (a, -3.8)]), (cols[i % 2], [(a, -3.8), (b, -3.8), (b - .1, -5.4 + R(-.5, .5)), ((a + b) / 2, -5.9), (a + .1, -5.4 + R(-.5, .5))])]
    sag = lambda x, y: .5 * math.cos(x / 8.4 * 1.5) * (1 if abs(y) < 3 else .4)
    flats(g, shapes, lambda x, y, n: (x, max(y, -3.8) - (.25 if y < -4 else 0), 10.15 + min(0, y + 3.8) + (max(y, -3.8)) * .33 - sag(x, y)))
    return g
GLASS = ("2e5a52", "6a4a22", "4a3560", "24404e", "5a2c2c")
def bottle(g, x, y, z, r, h, n=6): g.lathe(((r * .9, z), (r, z + h * .12), (r, z + h * .55), (r * .35, z + h * .75), (r * .35, z + h), (r * .45, z + h)), n, at=(x, y))
def rack(): # shelves along the wall, 9 wide, full of other people's dreams
    g = Wall()
    def wood_(*q): n = len(g.v); g.block(*q, .03); g.plain |= set(range(n, len(g.v)))
    for x in (-4.5, -.1, 4.3): wood_(x, x + .3, -1.5, 0, 0, 9.6)
    wood_(-4.8, 4.9, -1.8, .1, 9.5, 9.9)
    for z in (.3, 2.6, 4.9, 7.2):
        wood_(-4.4, 4.4, -1.5, 0, z, z + .22); x = -4
        while x < 3.9:
            r = R(.24, .42)
            if random.random() < .82 and not -.5 < x + r < .6: bottle(g, x + r, R(-.95, -.5), z + .22, r, R(.9, 1.7))
            x += 2 * r + R(.08, .3)
    return g
def glassy(c, n, k): random.seed(k); return mix(lin("4a3626"), lin("281c13"), R(.1, .6)) if k in PLAIN else mix(lin(random.choice(GLASS)), lin("12161a"), R(.1, .5))
LINE = [(0, 0, 1.4, .62), (2.4, .7, 2.6, .5), (-2, 1.3, 2.0, .55), (.9, -2.3, 3.4, .46), (-1.7, -1.6, .9, .5), (3.1, -1.8, 1.7, .56), (-3.4, -.4, 3.7, .44)] # x, y, length of the cord, half width of each hanging bottle
def hangers(): # cords, necks and wax. Hangs from 0
    g = Pile(); g.block(-3.8, 3.8, -.16, .16, -.5, -.2, .03); g.block(-.16, .16, -2.8, 1.8, -.75, -.45, .03)
    for x, y, l, r in LINE: g.block(x - .05, x + .05, y - .05, y + .05, -l, -.4, 0); g.lathe(((r * .42, -l - .5), (r * .5, -l - .45), (r * .5, -l), (r * .2, -l + .15)), 6, at=(x, y))
    return g
def dreams(full=False): # the glass, or what shines in it: tall bottles and round flasks in turn, filled to about two thirds
    g = Pile()
    for i, (x, y, l, r) in enumerate(LINE):
        if full: shape = [(.66, 3.45)] + [(.74 - .01 * q, 3.35 - q * (1.45 - .3 * (i % 3)) / 3) for q in range(4)] + [(.1, 1.88 + .3 * (i % 3))] if i % 2 == 0 else ((.42, 2.75), (.7, 2.6), (.9, 2.35), (1, 2.05), (.95, 1.75), (.1, 1.72))
        else: shape = ((.78, 3.6), (.86, 3.45), (.8, 1.5), (.36, .8), (.34, 0)) if i % 2 == 0 else ((.5, 2.9), (1, 2.5), (1.15, 1.9), (.9, 1.3), (.34, .8), (.34, 0))
        g.lathe([(r * w, -l - .5 - r * d) for w, d in shape], 8, at=(x, y))
    return g
def liquid(col): # dark at the bottom of each bottle, lighter where the light falls in
    def paint(c, n, k): x, y, l, r = min(LINE, key=lambda q: (q[0] - c.x) ** 2 + (q[1] - c.y) ** 2); random.seed(k); return mix(mix(lin(col), lin("0c0e12"), .72), mix(lin(col), (1, 1, 1, 1), .12), max(0, min(1, (3.45 + (c.z + l + .5) / r) / 1.7)) + R(-.05, .05))
    return paint
LIQUIDS = dict(Green="468c73", Amber="be8232", Violet="695091", Blue="3c6e96")
def barrel(g, x, y, h, r): g.lathe(((r * .82, 0), (r * .97, h * .25), (r, h * .5), (r * .97, h * .75), (r * .82, h)), 10, at=(x, y)); [g.lathe(((r * k, h * z), (r * k, h * z + .22)), 10, at=(x, y)) for k, z in ((.99, .2), (.99, .72))]
def wares(): # crates, sacks and a barrel, pushed against a wall
    g = Pile()
    for x, y, z, w, h in ((-3.2, -1.8, 0, 1.6, 2.8), (-.2, -1.5, 0, 1.3, 2.2), (-2.4, -1.7, 2.8, 1.1, 1.8)):
        g.block(x - w, x + w, y - w * .85, y + w * .85, z, z + h, .05)
        for e in (-1, 1): g.block(x + e * w - .14, x + e * w + .14, y - w * .85 - .12, y - w * .85 + .1, z, z + h + .1, .02)
        for q in (.1, h - .4): g.block(x - w, x + w, y - w * .85 - .14, y - w * .85, z + q, z + q + .32, .02)
    barrel(g, 2.8, -1.7, 3.6, 1.4)
    for x, y, r in ((5, -1.2, 1.1), (.6, -3.6, .9), (4.4, -3.1, .8)): g.lathe(((r * .8, 0), (r * 1.05, r * .5), (r, r * 1.1), (r * .35, r * 1.75), (r * .5, r * 2.1)), 7, at=(x, y))
    return g
def crate(c, n, k): random.seed(k); return mix(mix(lin("54402c"), lin("2c2118"), R(0, .6)), lin("5d5644"), R(0, .3))

big = Arch(25, 6, 25.6, 2)
def great_arch(): # carries the ceiling across the hall, 58 along x
    g = Pile(); big.stones(g, 0, -1.5, 1.5, 12, ((0, .5, 0), (.5, 1, -.3)))
    for sd in (-1, 1):
        for z0, z1, w in ((0, 1.5, 4.6), (1.5, 3.7, 3.9), (3.7, 5.4, 3.9), (5.4, 6.1, 4.8)): a, b = sorted((sd * 29.5, sd * (29.3 - w))); d = .5 * (w - 3.9); g.block(a, b, -1.9 - d, 1.9 + d, z0 + .03, z1 - .03, .06)
    z = 8
    while z < TOP - .1:
        h = min(R(2, 2.9), TOP - z); x = big.reach(z, 1.9)
        for sd in (-1, 1):
            a, b = sorted((sd * x, sd * 29.5))
            if b - a > .5: g.course(a, b, -1.2, 1.2, z, z + h, 4)
        z += h
    return g
def hall_wall(): g = Wall(); g.rows(-BAY / 2, BAY / 2, .1, 0, TOP); return g
def hall_door(): g = Wall(); small.stones(g, 0, 0, 3, 5); small.jamb(g, 0, 0, 3, 0); g.rows(-BAY / 2, BAY / 2, .1, 0, TOP, lambda z: small.reach(z, 1)); return g
def hall_window(): # two tall lights under one arch
    g = Wall(); a = Arch(4.4, 19, 6, 1.2); a.stones(g, 0, 0, 3, 6); a.jamb(g, 0, 0, 3, 9); g.rows(-BAY / 2, BAY / 2, .1, 0, TOP, lambda z: a.reach(z, 1) if z > 8.9 else 0); g.block(-5.8, 5.8, -.7, 3, 8.2, 9, .05); g.block(-.4, .4, .7, 1.8, 9, 23.4, .04)
    for z in (12.4, 15.8, 19.2): g.block(-4.4, 4.4, 1.1, 1.35, z, z + .18, .01)
    return g
def hall_broken(): # the wall has come down here, and the outside comes in
    g = Wall(); z = 0
    while z < TOP - .1:
        h = min(R(1.9, 2.7), TOP - z); a = 9.9 - min(1, z / 24) * 3.4 + R(-1.2, .9) if z > 1 else 0; b = 9.9 - min(1, z / 24) * 5 + R(-1.3, .9) if z > 1 else 0
        if not a: g.rows(-BAY / 2, BAY / 2, .1, z, z + h, lo=h, hi=h)
        else:
            for x0, x1 in ((-BAY / 2, -a), (b, BAY / 2)):
                if x1 - x0 > .5: g.rows(x0, x1, .1, z, z + h, lo=h, hi=h, w=3); g.block(x0 if x0 < 0 else x1 - .1, x0 + .1 if x0 < 0 else x1, .4, 3, z, z + h, 0); g.block(x0, x1, .9, 3.1, z + .03, z + h - .03, .1)
        z += h
    return g
def hearth(): # the whole end of the hall: a fireplace a horse could stand in, and its chimney up to the ceiling
    g = Wall(); g.rows(-29, 29, .1, 0, TOP, lambda z: MOUTH + .2 if z < HIGH - .2 else 0)
    for sd in (-1, 1):
        for z0, z1, w, d in ((0, 1.6, 4.4, 6.4), (1.6, 5.4, 3.6, 5.6), (5.4, 9.2, 3.5, 5.6), (9.2, 13, 3.6, 5.6), (13, HIGH, 4.4, 6.6)): a, b = sorted((sd * MOUTH, sd * (MOUTH + w))); g.block(a, b, -d, 1, z0 + .03, z1 - .03, .05)
        a, b = sorted((sd * (MOUTH + .9), sd * (MOUTH + 2.6))); g.block(a, b, -6.1, -5.4, 2.4, 12.2, .04)
    cut = [-18, -11.6, -7.4, -2.6, 2.6, 7.4, 11.6, 18]
    for i, (a, b) in enumerate(zip(cut, cut[1:])): o = .7 if i == 3 else 0; g.block(a + .04, b - .04, -7 - o, 1, HIGH - o, HIGH + 3.4, .05)
    low = HIGH + 4.5; g.block(-19, 19, -7.9, 1, HIGH + 3.4, low, .06); z = low
    while z < TOP - .1:
        h = min(R(2, 2.8), TOP - z); h = TOP - z if TOP - z - h < 1 else h; k = lambda q: (q - low) / (TOP - low); w, d = (lambda q: 15.5 - 6.5 * k(q) ** .7), (lambda q: 6 - 2.6 * k(q) ** .7); n = 4 if int(z) % 2 else 3; cut = [-1] + [-1 + 2 * (i + R(-.15, .15)) / n for i in range(1, n)] + [1]
        for a, b in zip(cut, cut[1:]): o = R(-.08, .08); g.hexa([(x * w(q), y, q) for q in (z + .03, z + h - .03) for x, y in ((a + .003, -d(q) + o), (b - .003, -d(q) + o), (b - .003, 1), (a + .003, 1))])
        z += h
    g.block(-4.2, 4.2, -6.2, -5.2, 23, 28.5, .08) # a shield nobody can read any more
    g.block(-MOUTH, MOUTH, -8.6, 0, -1, .35, .08)
    return g
def soot(): # inside of the hearth, in courses, so the black has an edge to fade along
    g = Pile()
    for r in range(8):
        z0, z1 = r * 2, r * 2 + 2; n = 7 if r % 2 else 6; cut = [-MOUTH - .4 + (2 * MOUTH + .8) * i / n for i in range(n + 1)]
        for a, b in zip(cut, cut[1:]): g.block(a + .04, b - .04, 6.3 + R(-.1, .1), 7.2, z0 + .03, z1 - .03, .05)
        for sd in (-1, 1):
            for a, b in ((0, 3.3), (3.3, 6.4)): g.block(*sorted((sd * (MOUTH + R(-.06, .06)), sd * (MOUTH + 1))), a + .04, b - .04, z0 + .03, z1 - .03, .05)
    g.block(-MOUTH - .8, MOUTH + .8, 0, 7.2, HIGH - .2, HIGH + .6, .05); g.block(-MOUTH, MOUTH, 0, 6.6, -1, .3, .05)
    return g
def sooty(c, n, k): random.seed(k); far = min(1, math.hypot(c.x / 14, max(0, c.z - 3) / 19) * (1.25 if c.y < 3.2 else .95)); return mix(lin("0d0b0a"), mix(STONE[0], lin("2c2a2c"), .6), max(0, far - .5) * .7 + R(0, .05))
def log(g, a, b, r, n=8): # a round log from a to b, a little thinner at the far end
    a, b = V(a), V(b); d = (b - a).normalized(); u = d.cross(V((0, 0, 1))).normalized(); w = d.cross(u); k = len(g.v)
    for p, q in ((a, r), (a.lerp(b, .5), r * 1.06), (b, r * .86)): g.v += [tuple(p + (u * math.cos(t) + w * math.sin(t)) * q * (1 + .06 * math.sin(3 * i))) for i in range(n) for t in (i * 2 * math.pi / n,)]
    for s in (0, n): g.f += [(k + s + i, k + s + (i + 1) % n, k + s + n + (i + 1) % n, k + s + n + i) for i in range(n)]
    g.f += [tuple(k + i for i in reversed(range(n))), tuple(k + 2 * n + i for i in range(n))]
def logs(): # whole trunks on two iron dogs, in a bed of ash
    g = Pile(); g.lathe(((7.6, 0), (6.6, .3), (4, .7), (.1, .9)), 9, at=(0, 3.1))
    log(g, (-7.4, 1.6, 1.7), (7, 2, 1.8), 1.05); log(g, (-6.4, 4.3, 1.7), (7.6, 4, 1.7), 1.15); log(g, (-5.6, 3.2, 3.4), (5.4, 2.6, 3.6), .95); log(g, (-3.6, 5.4, 1.2), (3.4, .6, 5.1), .7)
    for x in (-4.6, 4.6): g.block(x - .25, x + .25, -.4, 5.8, .5, .95, .05); g.block(x - .3, x + .3, -.7, -.2, .1, 3.2, .05)
    return g
def charred(c, n, k): random.seed(k); return mix(lin("15110f"), lin("3a322c") if c.z > .8 else lin("56504a"), R(.1, .7))
def hall_end(): # the end towards Tobb, with a small door on the left
    g = Wall(); small.stones(g, -15, 0, 3, 5); small.jamb(g, -15, 0, 3, 0); g.rows(-29, 0, .1, 0, TOP, lambda z: small.reach(z, 1), mid=-15); g.rows(0, 29, .1, 0, TOP); return g
def ceiling(torn): # boards on beams between two arches, 20 along x, 58 along y
    g = Pile(); n = 20
    for i in range(n):
        y0, y1 = -29 + 58 * i / n, -29 + 58 * (i + 1) / n + .05; o = R(0, .12); spans = [(-10, 10)]
        if torn and y0 < -6: d = 9.2 - max(0, y0 + 15) * .9 + R(-1.3, .5); spans = [(-10, -d), (d, 10)]
        for a, b in spans:
            if b - a > .6: g.block(a, b, y0, y1, TOP + o, TOP + o + .4, .01)
    for y in (-24, -14.5, -5, 5, 14.5, 24):
        for a, b in ([(-10, -6.6 + R(-1, 1)), (7.4 + R(-1, 1), 10)] if torn and y < -10 else [(-10, 10)]): g.block(a, b, y - .6, y + .6, TOP - 1.4, TOP + .05, .05)
    return g
def long_table(): # 26 along x, for a house that was once full
    g = Pile()
    for k in range(4): g.block(-13 + R(0, .4), 13 - R(0, .4), -3.1 + k * 1.56, -1.58 + k * 1.56, 3.25, 3.75 + R(-.04, .03), .03)
    for x in (-10, 0, 10): g.block(x - .5, x + .5, -2.6, 2.6, 2.7, 3.25, .05); g.block(x - .6, x + .6, -2.8, 2.8, 0, .6, .05); [g.block(x - .4, x + .4, y - .5, y + .5, .6, 2.7, .05) for y in (-1.5, 1.5)]
    g.block(-10, 10, -.3, .3, 1.2, 1.8, .04)
    return g
def long_bench():
    g = Pile(); g.block(-6, 6, -.8, .8, 1.75, 2.1, .04)
    for x in (-4.6, 4.6): g.block(x - .3, x + .3, -.7, .7, 0, 1.75, .04)
    return g
def wheel_lamp(): # an old cart wheel on chains with stumps of wax. Hangs from 0, wheel at -9
    g = Pile(); n = 16; r = 6; P = lambda q, a: (q * math.cos(a), q * math.sin(a))
    for k in range(n): a, b = 2 * PI * k / n, 2 * PI * (k + 1) / n - .01; g.hexa([(x, y, z) for z in (-9.3, -8.7) for x, y in (P(r - .7, a), P(r, a), P(r, b), P(r - .7, b))])
    for k in range(4): a = PI * k / 4; d = P(.25, a + PI / 2); p, q = P(-r + .5, a), P(r - .5, a); g.hexa([(u[0] + d[0] * s_, u[1] + d[1] * s_, z) for z in (-9.2, -8.8) for u, s_ in ((p, -1), (q, -1), (q, 1), (p, 1))])
    for k in range(4): a = PI * k / 2 + .4; x, y = P(r - .35, a); g.hexa([(x * t + p, y * t + q, z) for z, t in ((-8.8, 1), (-2, .04)) for p, q in ((-.09, -.09), (.09, -.09), (.09, .09), (-.09, .09))])
    g.block(-.12, .12, -.12, .12, -2.2, 0, 0)
    return g
def kettle(): # the cook's pot on its legs
    g = Pile(); g.lathe(((.5, 1.3), (1.9, 1.7), (2.5, 2.8), (2.3, 4), (2.6, 4.3), (2.1, 4.3), (1.9, 3.7)), 11)
    for k in range(3): a = 2 * PI * k / 3; x, y = math.cos(a), math.sin(a); g.hexa([(x * r + p, y * r + q, z) for z, r in ((0, 2.9), (2.4, 2)) for p, q in ((-.18, -.18), (.18, -.18), (.18, .18), (-.18, .18))])
    return g
def iron(c, n, k): random.seed(k); return mix(lin("2c2d2f"), lin("4a3a2e"), R(0, .5))
def casks(): g = Pile(); [barrel(g, x, y, h, r) for x, y, h, r in ((-2.4, -1.8, 4, 1.6), (1, -2, 4.2, 1.7), (-.6, -4.6, 3, 1.3))]; return g

gear = [S("Groin", groin(), vault), S("CellarRib", cellar_rib(), vault), S("CellarPost", cellar_post()), S("CellarWall", cellar_wall()), S("CellarDoor", cellar_door()), S("Cart", cart(), oak), S("Canopy", canopy(), dyed(.2)), S("Rack", rack(), glassy), S("Hangers", hangers(), oak), S("Dreams", dreams(), glassy), *[S("Liquid" + n, dreams(True), liquid(c)) for n, c in LIQUIDS.items()], S("Wares", wares(), crate),
    S("GreatArch", great_arch()), S("HallWall", hall_wall()), S("HallDoor", hall_door()), S("HallWindow", hall_window()), S("HallBroken", hall_broken()), S("Hearth", hearth()), S("Soot", soot(), sooty), S("Logs", logs(), charred), S("HallEnd", hall_end()), S("Ceiling", ceiling(False), oak), S("CeilingTorn", ceiling(True), oak), S("HallFloor", flags_(20, 58), flag),
    S("LongTable", long_table(), oak), S("LongBench", long_bench(), oak), S("WheelLamp", wheel_lamp(), oak), S("Kettle", kettle(), iron), S("Casks", casks(), crate)]
WALLS = ("CellarWall", "CellarDoor", "HallWall", "HallDoor", "HallWindow", "HallBroken", "Hearth", "HallEnd")
finish(gear, WALLS + ("Canopy",))
for o in gear: stain(o, WALLS + ("GreatArch", "CellarPost"), ("HallFloor",), ("HallBroken", "HallWall", "CellarWall"))
if "bake" in args: bake(gear, os.path.join(out, "hearth.glb"), .6)

# pictures: dining hall round 0, cellar 120 to the east
for i in range(5):
    x = -40 + 20 * i; put("HallDoor" if i == 1 else "HallWall", x, 29); put("HallBroken" if i == 1 else "HallWindow" if i % 2 == 0 else "HallWall", x, -29, 0, 180); put("CeilingTorn" if i == 1 else "Ceiling", x, 0); put("HallFloor", x, -29)
    if i < 4: put("GreatArch", x + 10, 0, 0, 90)
[put(n, -50, 0, 0, 90) for n in ("Hearth", "Soot", "Logs")]; put("HallEnd", 50, 0, 0, -90); put("LongTable", -14, 0); put("LongTable", 16, 1, 0, 3); put("WheelLamp", 0, 0, TOP - 1); put("WheelLamp", 31, 0, TOP - 1); put("Kettle", -36, 10); put("Casks", 30, 28)
for x in (-20, -6, 10, 24): put("LongBench", x, 4.6); put("LongBench", x + 1, -4.6, 0, 4)
for i in range(3):
    for j in range(2): x, y = 120 + (i - 1) * 2 * A, (j - .5) * 20; put("Groin", x, y); put("CellarDoor" if (i, j) == (1, 1) else "CellarWall", x, 20 if j else -20, 0, 0 if j else 180); put("CellarRib", x, 0)
for i in range(4):
    for y in (-20, 0, 20): put("CellarPost", 120 + (i - 1.5) * 2 * A, y)
    for y in (-10, 10):
        if 0 < i < 3: put("CellarRib", 120 + (i - 1.5) * 2 * A, y, 0, 90)
for y in (-10, 10): put("CellarDoor" if y < 0 else "CellarWall", 89, y, 0, 90); put("CellarWall", 151, y, 0, -90)
put("Cart", 128, -8, 0, 0); put("Canopy", 128, -8); put("Rack", 124, -19.6, 0, 180); put("Rack", 136, -19.6, 0, 180); put("Wares", 146, 18); put("Casks", 97, -18, 0, 180)
for x, y in ((120, 6), (111, 12), (131, 13), (104, -4), (140, 3), (122, -3)): put("Hangers", x, y, 14.6); put("Dreams", x, y, 14.6)
solid("floor", ((120, 0, -.5), (62, 40, 1), "3a342c"))
shoot(gear, os.path.join(out, "hearth_"), ((20, 7, 2.5), (1, 2, 5), "26305c"), ((60000, (-25, -48, 40), (.72, .85, 1), 3), (9000, (-46, 0, 6), (1, .55, .24), 1), (3500, (0, 0, 24), (1, .66, .36), 1), (3500, (31, 0, 24), (1, .66, .36), 1), (1500, (128, -9, 8), (1, .7, .4), .4), (900, (111, 8, 8), (.4, .9, .8), .4), (900, (136, 9, 8), (.75, .5, 1), .4)),
    (("a", (44, 12, 8), (-30, -2, 12)), ("b", (-30, 16, 7), (20, -14, 14)), ("c", (118, 17, 6), (128, -14, 6)), ("d", (94, 6, 6), (146, -4, 7))), .25)
