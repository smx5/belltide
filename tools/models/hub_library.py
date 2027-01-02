# The library of the new hub: a long timbered hall with a gallery round it, a round window at the far end and a hole in the roof. One unit is one stud.
#   blender -b --factory-startup -P tools/models/hub_library.py -- <out folder> [bake] [only=A,B]
# 90 long in five bays of 18, 66 wide, gallery at 15, roof from 32 to 46. Wall pieces stand with their face on y = 0 and look at -Y.
import bpy, math, os, random, sys
from mathutils import Vector, Matrix
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from stonework import *
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(21)
BAY, HALF, DECK, EAVES, RIDGE = 18, 33, 15, 32, 46
H = BAY / 2; V = Vector

class Shelf(Pile): # boards are plain, every book is not
    def __init__(s): super().__init__(); s.plain = set()
    def board(s, *q, **k): n = len(s.v); s.block(*q, **k); s.plain |= set(range(n, len(s.v)))
    def beam(s, c): n = len(s.v); s.hexa(c); s.plain |= set(range(n, len(s.v)))
    def book(s, x, y, z, w, d, h, lean=0): # back towards -Y; nobody sees its foot or its far side
        n = len(s.v); s.v += [(x + p * w + q * lean, y + e * d, z + q * h) for q in (0, 1) for p, e in ((0, 0), (1, 0), (1, 1), (0, 1))]; s.f += [(n, n + 1, n + 5, n + 4), (n + 4, n + 5, n + 6, n + 7), (n + 3, n, n + 4, n + 7), (n + 1, n + 2, n + 6, n + 5)]
    def flat(s, x, y, z, w, d, h, turn): # a book lying down
        c, q = math.cos(turn), math.sin(turn); s.hexa([(x + c * a * w - q * b * d, y + q * a * w + c * b * d, z + e * h) for e in (0, 1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
def fill(g, x0, x1, z, room, gaps):
    x = x0
    while x < x1 - .4:
        if random.random() < gaps:
            if random.random() < .4 and x < x1 - 2:
                h = 0
                for _ in range(random.randint(1, 3)): t = R(.25, .45); g.flat(x + .95, .95, z + h, R(.7, .85), R(.55, .7), t, R(-.15, .15)); h += t
            x += R(1, 2.6); continue
        w, h = R(.34, .78), min(room, R(1.25, 1.95)); g.book(x, R(.2, .5), z, min(w, x1 - x), 1.5, h, R(.15, .5) if random.random() < .07 and x < x1 - 1.4 else 0); x += w + .02
def bookcase(rows, gaps, foot=0, broken=False): # carved oak, two halves side by side
    g = Shelf(); w, step = 8.2, 2.35; top = foot + 1.1 + rows * step
    g.board(-w, w, 2.1, 2.4, foot, top); g.board(-w - .15, w + .15, -.25, 2.4, foot, foot + 1); g.board(-w - .1, w + .1, -.15, 2.4, top, top + .5); g.board(-w - .5, w + .5, -.55, 2.4, top + .5, top + 1.1)
    for x in (-w, -.3, w - .6): g.board(x, x + .6, -.1, 2.2, foot + 1, top); g.board(x - .1, x + .7, -.25, .1, foot + 1, foot + 1.7); g.board(x - .1, x + .7, -.25, .1, top - .6, top)
    for i in range(rows):
        z = foot + 1 + i * step
        for sd, (x0, x1) in enumerate(((-w + .6, -.3), (.3, w - .6))):
            if broken and (i, sd) in ((2, 1), (3, 1)): g.beam([(x, y, z + dz + (x0 - x) * .22) for dz in (-.2, 0) for x, y in ((x0, 0), (x1 - .8, 0), (x1 - .8, 2.1), (x0, 2.1))]); continue
            g.board(x0, x1, .05, 2.1, z - .2, z, j=.02); fill(g, x0 + .05, x1, z, step - .35, gaps)
    return g
def shelf(c, n, k):
    random.seed(k)
    if k in PLAIN: return mix(lin("4d3523"), lin("241912"), R(.1, .5) + (.2 if n.z > .6 else 0))
    return mix(lin(random.choice(("5a2420", "4a1f22", "2f3d2c", "27343f", "6a5230", "503a24", "6d6250", "3a2a20", "74592c"))), lin("1a1510"), R(.38, .75))
def oak(c, n, k): random.seed(k); return mix(mix(lin("4a3424"), lin("2a1e16"), R(0, .6)), lin("5a5040"), R(0, .25))

def deck(): # the floor of the gallery, out to y = -8
    g = Pile()
    for i in range(5): g.block(-H + .03, H - .03, -8 + i * 1.64 + .03, -8 + (i + 1) * 1.64 - .03, 14.55, 15 + R(-.04, .03), .02)
    g.block(-H, H, -7.9, .2, 14.4, 14.56, 0)
    for x in (-7, -2.4, 2.4, 7): g.block(x - .3, x + .3, -7.8, .2, 13.9, 14.55, .03)
    g.block(-H, H, -8.5, -7.8, 13.6, 14.9, .04); g.block(-H, H, -8.75, -8.5, 14.3, 15.1, .03)
    return g
def rail(): # half a bay of balustrade along x
    g = Pile(); h = H / 2; g.block(-h, h, -.28, .28, 15.35, 15.75, .02); g.block(-h, h, -.38, .38, 18.3, 18.75, .02)
    for i in range(5):
        if i == 3: continue
        x = -h + H * (i + .5) / 5; g.lathe(((.17, 15.7), (.3, 16.3), (.14, 16.9), (.3, 17.5), (.16, 18.35)), 6, at=(x, 0))
    for x in (-h + .3, h - .3): g.block(x - .32, x + .32, -.34, .34, 15, 19.1, .02)
    return g
def post(): # stands at y = 0 under the edge of the gallery and runs on to the roof; its arms reach along x
    g = Wood(); g.block(-1, 1, -1, 1, -.3, 1.2, .04); g.block(-.8, .8, -.8, .8, 1.2, 1.8, .04); g.lathe(((.68, 1.8), (.78, 3), (.62, 9), (.6, 11.4), (.95, 12), (.95, 12.4)), 8); g.block(-.85, .85, -.85, .85, 12.4, 15, .03)
    g.lathe(((.55, 15), (.5, 28.6), (.75, 29), (.75, 29.5)), 8); g.block(-.7, .7, -.7, .7, 29.5, 32.4, .03)
    for sd in (-1, 1):
        for k in range(4): a0, a1 = PI / 2 * k / 4, PI / 2 * (k + 1) / 4; g.hexa([(sd * (.6 + 3.4 * (1 - math.cos(a)) + o * math.sin(a) * .5), y, 10.3 + 3.4 * math.sin(a) - o * math.cos(a) * .5) for y in (-.28, .28) for a, o in ((a0, -1), (a0, 1), (a1, 1), (a1, -1))])
    return g
def pilaster(): g = Pile(); g.block(-1, 1, -.45, 1, 0, 1.2, .03); g.block(-.8, .8, -.25, 1, 1.2, 12.8, .03); g.block(-1.1, 1.1, -.6, 1, 12.8, 13.9, .03); g.block(-.75, .75, -.3, 1, 15, 31, .03); g.block(-1.1, 1.1, -.7, 1, 31, 32.4, .03); return g
def bare(): g = Wall(); g.rows(-H, H, .1, 0, 14.4); return g
small = Arch(4, 6.2, 5.6, 1.2)
def doorway(): g = Wall(); small.stones(g, 0, 0, 3, 5); small.jamb(g, 0, 0, 3, 0); g.rows(-H, H, .1, 0, 14.4, lambda z: small.reach(z, 1)); return g
def window(): # a tall window over the gallery
    g = Wall(); a = Arch(2.9, 24.5, 4.6, 1); a.stones(g, 0, 0, 3, 4); a.jamb(g, 0, 0, 3, 18); g.rows(-H, H, .1, 15, EAVES, lambda z: a.reach(z, .8) if z > 18 else 0); g.rows(-H, H, .1, EAVES, EAVES + 1.8); g.block(-4.2, 4.2, -.5, 3, 17.4, 18.1)
    g.block(-.18, .18, 1.2, 1.6, 18, 28, .02)
    for z in (20.4, 22.8, 25.2): g.block(-2.9, 2.9, 1.3, 1.5, z, z + .16, .01)
    return g
def over(): g = Wall(); g.rows(-H, H, .1, 27.4, EAVES + 1.8); return g
def truss(): # spans x from wall to wall: hammer beams, curved braces, rafters
    g = Wood()
    def bar(a, b, w=.55, y=.5): d = (V(b) - V(a)).normalized(); n = V((-d.z, 0, d.x)) * w; g.hexa([tuple(V((p[0], s_, p[2])) + n * q) for s_ in (-y, y) for p, q in ((V(a), -1), (V(b), -1), (V(b), 1), (V(a), 1))])
    for sd in (-1, 1):
        bar((sd * 33.5, 0, 32.2), (0, 0, RIDGE), .7); bar((sd * 33.5, 0, 31.6), (sd * 22, 0, 31.6), .6); bar((sd * 22.6, 0, 31), (sd * 22.6, 0, 36.2), .55); bar((sd * 9, 0, 40), (sd * 9, 0, 42), .4)
        for A, B, C in (((33, 24), (26.5, 26), (23.5, 31)), ((22.3, 32), (20.5, 36.5), (10, 39.6))):
            P = [V((sd * ((1 - t) ** 2 * A[0] + 2 * t * (1 - t) * B[0] + t * t * C[0]), 0, (1 - t) ** 2 * A[1] + 2 * t * (1 - t) * B[1] + t * t * C[1])) for t in (0, .25, .5, .75, 1)]
            for p, q in zip(P, P[1:]): bar(p, q, .42, .36)
    bar((-14, 0, 40), (14, 0, 40), .55); g.block(-.6, .6, -.5, .5, 40, 46, .03); return g
def roof(torn): # boards between two trusses, 18 along y
    g = Pile(); n = 11
    for sd in (-1, 1):
        for k in range(n):
            t0, t1 = k / n - .006, (k + 1) / n + .006; spans = [(0, BAY)]
            if torn and sd < 0 and 1 < k < 9: d = 7.5 - abs(k - 5) * 1.3; spans = [(0, 9 - d + R(-1.4, 1)), (9 + d + R(-1, 1.4), BAY)]
            for a, b in spans:
                if b - a < .6: continue
                o = R(-.08, .08); g.hexa([(sd * 34 * (1 - t), y, EAVES + .9 + (RIDGE - EAVES) * t + o + e) for e in (0, .35) for t, y in ((t0, a), (t1, a), (t1, b), (t0, b))])
        for t in (.3, .66): x, z = sd * 34 * (1 - t), EAVES + .3 + (RIDGE - EAVES) * t; c = [(-.4, 0), (.4, 0)]; [g.hexa([(x + p, y, z + q) for q in (-.4, .5) for p, y in ((-.4, a), (.4, a), (.4, b), (-.4, b))]) for a, b in ([(0, 3.5), (15, 18)] if torn and sd < 0 else [(0, BAY)])]
    return g
def gable(g, z0, hole): # courses that follow the slope of the roof
    z = z0
    while z < RIDGE - 1:
        h = min(R(2, 3), RIDGE - z); w = HALF + 1 if z < EAVES else (HALF + 2) * (RIDGE - z) / (RIDGE - EAVES); g.rows(-w, w, .1, z, z + h, hole, lo=h, hi=h); z += h
def east(): # the way in from the round hall on the left, the way down on the right
    g = Wall(); big = Arch(7.5, 18, 12, 2.6); big.stones(g, -23, 0, 3); big.jamb(g, -23, 0, 3, 0); small.stones(g, 23, 0, 3, 5); small.jamb(g, 23, 0, 3, 0)
    g.rows(-HALF - 1, 0, .1, 0, EAVES, lambda z: big.reach(z, 2.2), mid=-23); g.rows(0, HALF + 1, .1, 0, EAVES, lambda z: small.reach(z, 1), mid=23); gable(g, EAVES, lambda z: 0); return g
EYE, ROSE = 27, 10.4
def west(): # one great round window, a third of its stone gone
    g = Wall(); g.rows(-HALF - 1, HALF + 1, .1, 0, 14.4); hole = lambda z: math.sqrt(max(0, (ROSE + 1.1) ** 2 - (z - EYE) ** 2)); gable(g, 14.4, hole); P = lambda r, a: (r * math.cos(a), EYE + r * math.sin(a))
    def ring(r0, r1, n, y0, y1, skip=()):
        for k in range(n):
            if k in skip: continue
            a, b = 2 * PI * k / n + .01, 2 * PI * (k + 1) / n - .01; g.hexa([(x, y, z) for y in (y0 + R(-.05, .05), y1) for x, z in (P(r0, a), P(r1, a), P(r1, b), P(r0, b))])
    ring(ROSE, ROSE + .9, 24, -.5, 3); ring(ROSE + .9, ROSE + 2, 24, -1, 2.5); ring(3, 3.7, 12, .8, 1.7, (0, 1)); ring(6.9, 7.4, 24, .9, 1.6, (0, 1, 2, 3, 4, 23, 11, 12))
    for k in range(12):
        if k in (0, 1, 2): continue
        a = 2 * PI * k / 12; d = V((-math.sin(a), 0, math.cos(a))) * .26; p, q = P(3.6, a), P(ROSE + .1, a); g.hexa([(x + d.x * s_, y, z + d.z * s_) for y in (.9, 1.6) for (x, z), s_ in ((p, -1), (q, -1), (q, 1), (p, 1))])
    return g
def boards(): # 18 along x, 33 along y from 0; worn, a few ends broken off over the dark
    g = Pile(); y = 0
    while y < 32.9:
        w = min(R(1.3, 1.8), 33 - y); cut = R(-6, 6)
        for a, b in ((-H, cut), (cut, H)):
            if random.random() < .07: b -= R(.5, 2.4)
            o = R(-.07, .04); g.hexa([(x, yy, z) for z in (-.6, o) for x, yy in ((a + .03, y + .03), (b - .03 + R(-.1, 0), y + .03), (b - .03, y + w - .03), (a + .03, y + w - .03))])
        y += w
    return g
def stair(): # up 15 on a run of 24 along +Y, 7 wide
    g = Pile(); n = 18
    for i in range(n): z = DECK * (i + 1) / n; y = 24 * i / n; g.block(-3.3, 3.3, y - .15, y + 24 / n + .05, z - .3, z, .03); g.block(-3.2, 3.2, y + .05, y + .2, z - DECK / n, z - .3, .02)
    for sd in (-1, 1):
        g.hexa([(sd * 3.4 + x, y, z + dz) for dz in (-1.3, .25) for x, y, z in ((-.22, 0, .8), (.22, 0, .8), (.22, 24, 15), (-.22, 24, 15))])
    for i in range(0, n, 2): z = DECK * (i + 1) / n; y = 24 * (i + .5) / n; g.lathe(((.16, z), (.28, z + .8), (.13, z + 1.6), (.16, z + 3.2)), 6, at=(-3.4, y))
    g.hexa([(-3.4 + x, y, z + dz) for dz in (3.1, 3.5) for x, y, z in ((-.32, -.2, .8), (.32, -.2, .8), (.32, 24, 15.6), (-.32, 24, 15.6))]); g.block(-3.9, -2.9, -.7, .3, 0, 4.9, .03); g.block(-3.9, -2.9, 23.6, 24.4, 13, 19.2, .03); return g
def desk(): # a long reading table with sloping stands, left in the middle of the work
    g = Shelf(); g.board(-7, 7, -2.4, 2.4, 3, 3.4, j=.03); g.board(-6.2, 6.2, -.3, .3, .5, 1)
    for x in (-5.6, 5.6): g.board(x - .45, x + .45, -1.9, 1.9, 0, .5); g.board(x - .35, x + .35, -1.3, 1.3, .5, 3)
    for x, sd in ((-3.6, 1), (3.2, -1)):
        g.beam([(x + a * 1.5, sd * (y - .5), z) for a_, a in ((0, 0),) for z, y in ((3.4, 0),) for _ in ()] or [(x + a * 1.5, sd * y, z + dz) for dz in (0, .22) for a, y, z in ((-1, -2, 3.4), (1, -2, 3.4), (1, -.2, 4.5), (-1, -.2, 4.5))])
        for h in (-1, 1): g.hexa([(x + h * a * 1.15, sd * y, z + dz + (.12 if a < .5 else 0)) for dz in (.24, .36) for a, y, z in ((.03, -1.9, 3.46), (1, -1.9, 3.46), (1, -.45, 4.35), (.03, -.45, 4.35))])
    for x, y, m in ((0, .6, 4), (5.6, .9, 3), (-6, -1.2, 2)):
        h = 3.4
        for _ in range(m): t = R(.25, .42); g.flat(x, y, h, R(.6, .8), R(.45, .6), t, R(-.6, .6)); h += t
    return g
def stacks(): # piles that were meant to be sorted
    g = Shelf()
    for x, y, m in ((0, 0, 11), (1.7, .5, 7), (-1.6, .6, 9), (.5, -1.6, 4), (-1.2, -1.3, 2), (2.6, -1.1, 3)):
        h = 0
        for _ in range(m): t = R(.3, .5); g.flat(x + R(-.14, .14), y + R(-.14, .14), h, R(.65, .95), R(.5, .7), t, R(-.5, .5)); h += t
    return g
def spill(): # a slide of books from a shelf, highest at the back (+Y)
    g = Shelf()
    for _ in range(70):
        d = R(0, 1) ** 1.3; x, y = R(-6.5, 6.5) * (.6 + d * .5), 2 - d * 9; top = max(.05, (1 - d) * 3 * (1 - abs(x) / 9)); a, tx, ty, w, l, t = R(0, 6), R(-.5, .5) * (1.2 - d), R(-.5, .5) * (1.2 - d), R(.65, .95), R(.45, .65), R(.25, .45); c, s_ = math.cos(a), math.sin(a)
        g.hexa([(x + c * p * w - s_ * q * l, y + s_ * p * w + c * q * l, top + e * t + p * tx * w + q * ty * l) for e in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return g
def ladder(): # leans back 3.4 over 13
    g = Pile()
    for x in (-1.1, 1.1): g.hexa([(x + p, q + y, z) for z, y in ((0, 0), (13, 3.4)) for p, q in ((-.16, -.2), (.16, -.2), (.16, .2), (-.16, .2))])
    for i in range(8): z = 1 + i * 1.55; g.block(-1.1, 1.1, z * 3.4 / 13 - .1, z * 3.4 / 13 + .1, z, z + .22, .01)
    return g
DYE = {} # point number: colour of the flat shape it belongs to
def flats(g, shapes, lift): # shapes of one colour laid over each other, the last one in front
    DYE.clear()
    for col, pts in shapes: n = len(g.v); DYE.update({n + i: col for i in range(len(pts))}); g.v += [lift(x, y, n) for x, y in pts]; g.f.append(tuple(range(n, n + len(pts))))
def dyed(wear):
    def paint(c, n, k): random.seed(k); return mix(lin(DYE[k]), lin("2a2320"), wear + R(0, .08)) if k in DYE else mix(lin("7a5c2c"), lin("35291a"), R(.2, .6))
    return paint
def painting(): # the gold tree over a dark sea, in a heavy frame. Leans back 1.6 over 8.6
    g = Pile(); lean = lambda z: z * .186
    for a, b, c, d in ((-3.5, 3.5, 0, .6), (-3.5, 3.5, 8, 8.6), (-3.5, -2.9, .6, 8), (2.9, 3.5, .6, 8)): g.hexa([(x, lean(z) + y, z) for y in (-.25, .3) for x, z in ((a, c), (b, c), (b, d), (a, d))])
    first = len(g.v)
    flats(g, [("59605a", [(-2.9, 2.6), (2.9, 2.6), (2.9, 8), (-2.9, 8)]), ("77735c", [(-2.9, 2.6), (2.9, 2.6), (2.9, 3.5), (.4, 4.1), (-2.9, 3.3)]), ("22343b", [(-2.9, .6), (2.9, .6), (2.9, 2.7), (-2.9, 2.7)]), ("191d1b", [(-2.9, .6), (2.9, .6), (2.9, 1.2), (.9, 2.1), (-.7, 2.2), (-2.9, 1.5)]),
        ("33271d", [(-.55, 1.9), (.5, 1.9), (.2, 2.9), (.28, 4.6), (-.3, 4.6), (-.18, 2.9)]), ("6e4f20", [(-2.2, 4.4), (-.9, 3.9), (1.2, 4), (2.3, 4.7), (1.9, 5.9), (-1.8, 5.8)]), ("93702e", [(-2, 5.1), (.3, 4.6), (1.9, 5.5), (1.1, 6.8), (-.9, 7), (-1.9, 6.2)]), ("b08a3e", [(-1.2, 6), (.2, 5.5), (.9, 6.2), (.3, 7), (-.7, 6.9)])], lambda x, z, n: (x, lean(z) + .1 - (n - first) * .004, z))
    return g
def tides(): # three rings with their moons round a small sun: what the keepers used to reckon the nights by. Hangs from 0, centre at -9
    g = Wood(); z0 = -9; g.tube([V((0, 0, 0)), V((.1, 0, -4)), V((0, 0, -9))], .09, .09, 5); g.lathe([(1.15 * math.sin(PI * k / 6) + .01, z0 - 1.15 * math.cos(PI * k / 6)) for k in range(7)], 10)
    for r, tx, ty, m in ((6.4, .32, .1, .9), (4.9, -.3, .42, 3), (3.3, .5, -.5, 5)):
        M_ = Matrix.Rotation(tx, 3, "X") @ Matrix.Rotation(ty, 3, "Y"); at = lambda a, q, h: tuple(M_ @ V((q * math.cos(a), q * math.sin(a), h)) + V((0, 0, z0))); n = 28
        for k in range(n): a, b = 2 * PI * k / n, 2 * PI * (k + 1) / n; g.hexa([at(u, q, h) for h in (-.2, .2) for u, q in ((a, r - .12), (a, r + .12), (b, r + .12), (b, r - .12))])
        o = V(at(m, r, 0)); i = len(g.v); q = .62 if r > 6 else .46; S_ = [(math.sin(PI * j / 5), -math.cos(PI * j / 5)) for j in range(6)]; g.v += [tuple(o + V((s_ * math.cos(2 * PI * k / 8), s_ * math.sin(2 * PI * k / 8), c)) * q) for s_, c in S_ for k in range(8)]; g.f += [(i + j * 8 + k, i + j * 8 + (k + 1) % 8, i + (j + 1) * 8 + (k + 1) % 8, i + (j + 1) * 8 + k) for j in range(5) for k in range(8)]
    return g
def brass(c, n, k): random.seed(k); return mix(lin("8a6c34"), lin("3a3426"), R(.15, .6))
def rug(): # 14 wide, 30 long along +Y: one wide border, one great diamond, a pale strip where everybody walked, one corner torn off
    g = Pile(); box = lambda x, y: [(-x, 15 - y), (x, 15 - y), (x, 15 + y), (-x, 15 + y)]; dia = lambda x, y: [(0, 15 - y), (x, 15), (0, 15 + y), (-x, 15)]; torn = [(-3.1, 30), (-3.6, 28.4), (-4.9, 28.7), (-5.3, 26.9), (-7, 26.2)]
    edge = [(-7, 0), (-3.2, .3), (-1, 0), (2.6, .25), (7, 0), (6.8, 9), (7, 17), (6.85, 24), (7, 30), (1, 29.8)]
    flats(g, [("4b2120", edge + torn), ("2f3d47", [(-6.4, .8), (6.4, .8), (6.4, 29.2), (-2.6, 29.2), (-3, 27.6), (-4.4, 27.9), (-4.9, 26.2), (-6.4, 25.5)]), ("846a3a", box(4.5, 12.4)), ("5c2826", box(4.1, 12)), ("846a3a", dia(3.7, 10.8)), ("2f3d47", dia(3.1, 9)), ("846a3a", dia(1.2, 3.5)),
        ("6a5148", [(.5, 3.1), (2.5, 3), (2.9, 8.5), (1.6, 7.5)]), ("6a5148", [(.4, 26.9), (2.2, 27), (2.7, 21), (1.3, 22.6)])], lambda x, y, n: (x, y, .06 + n * .0012))
    return g
TURN = 14
def round_corner(): # the passage from the round hall bends 30 degrees to the right. Starts at y = 0 like a length of Walk
    g = Pile(); big = Arch(7.5, 18, 12, 2.6); A = math.radians(30)
    prof = [(8.2, z) for z in (0, 2.6, 5, 7.6, 10.2, 12.6, 15.2, 18)] + [((12 * math.cos(big.end * i / 5) - big.off) + .7 * (1 - i / 5), 18 + 12.4 * math.sin(big.end * i / 5)) for i in range(1, 6)]
    at = lambda x, a, z: (TURN - (TURN - x) * math.cos(a), (TURN - x) * math.sin(a), z)
    for sd in (-1, 1):
        for i, ((x0, z0), (x1, z1)) in enumerate(zip(prof, prof[1:])):
            m = 4 if sd < 0 else 2; cut = [0] + [A * (k + (.5 if i % 2 else 0) + R(-.15, .15)) / m for k in range(1, m)] + [A]; n = Vector((z1 - z0, x0 - x1)).normalized() * 1.6
            for a, b in zip(cut, cut[1:]): o = R(-.14, .1); g.hexa([at(sd * x, t, z) for t in (a + .004, b - .004) for x, z in ((x0 + o, z0 + .05), (x0 + n.x, z0 + n.y), (x1 + n.x, z1 + n.y), (x1 + o, z1 - .05))])
    for k in range(3):
        for i in range(4): a, b, x0, x1 = A * k / 3, A * (k + 1) / 3, -8.3 + 4.15 * i, -8.3 + 4.15 * (i + 1); o = R(-.1, .05); g.hexa([at(x, t, z) for z in (-2, o) for x, t in ((x0 + .06, a + .004), (x1 - .06, a + .004), (x1 - .06, b - .004), (x0 + .06, b - .004))])
    return g

gear = [S("Case", bookcase(5, .07), shelf), S("CaseWorn", bookcase(5, .3, 0, True), shelf), S("CaseHigh", bookcase(4, .14, 15), shelf), S("Deck", deck(), oak), S("Rail", rail(), oak), S("Post", post(), oak), S("Pilaster", pilaster(), oak), S("Bare", bare()), S("Doorway", doorway()), S("Window", window()), S("Over", over()), S("Truss", truss(), oak), S("Roof", roof(False), oak), S("RoofTorn", roof(True), oak), S("EastWall", east()), S("WestWall", west()), S("Boards", boards(), oak), S("Stair", stair(), oak), S("Desk", desk(), shelf), S("Stacks", stacks(), shelf), S("Spill", spill(), shelf), S("Ladder", ladder(), oak), S("Painting", painting(), dyed(.16)), S("Tides", tides(), brass), S("Rug", rug(), dyed(.3)), S("Bend", round_corner())]
OPEN = ("Case", "CaseWorn", "CaseHigh", "Bare", "Doorway", "Window", "Over", "EastWall", "WestWall", "Rug", "Painting")
finish(gear, OPEN)
for o in gear: stain(o, ("Bare", "Doorway", "Window", "Over", "EastWall", "WestWall", "Bend"), (), ("Bare", "WestWall"))
if "bake" in args: bake(gear, os.path.join(out, "library.glb"), .6)

# pictures: the room put together, x from west to east, y to the north
def put(n, x, y, z=0, turn=0, k=1): c = bpy.data.objects[n].copy(); c.location, c.rotation_euler.z = (x, y, z), math.radians(turn); c.scale = (k, k, k); bpy.context.scene.collection.objects.link(c); return c
for i in range(5):
    x = -36 + 18 * i
    for sd in (1, -1):
        t = 0 if sd > 0 else 180; put("Bare" if (i, sd) == (1, 1) else "Doorway" if (i, sd) == (2, -1) else "CaseWorn" if (i + sd) % 3 == 0 else "Case", x, sd * 33, 0, t); put("Deck", x, sd * 33, 0, t)
        if (i + (sd > 0)) % 2: put("Window", x, sd * 33, 0, t)
        else: put("CaseHigh", x, sd * 33, 0, t); put("Over", x, sd * 33, 0, t)
        for k in (-4.5, 4.5):
            if not (i == 0 and k < 0 or i == 4 and k > 0 and sd < 0): put("Rail", x + k, sd * 25, 0, 0)
        if i < 4: put("Post", x + 9, sd * 25); put("Pilaster", x + 9, sd * 33, 0, t)
        put("Boards", x, 0, 0, t)
    put("RoofTorn" if i == 1 else "Roof", x - 9, 0, 0, -90)
    if i < 4: put("Truss", x + 9, 0, 0, 90)
put("EastWall", 45, 0, 0, -90); put("WestWall", -45, 0, 0, 90); put("Stair", 41, 12, 0, 180)
for k in (-18, 0, 18): put("Deck", -45, k, -.06, 90)
for k in range(6): put("Rail", -37, -20.8 + 8.33 * k, 0, 90)
c = put("CaseWorn", -18, 31.5); c.rotation_euler.x = math.radians(27)
put("Spill", -18, 24); put("Desk", 2, 9, 0, 6); put("Desk", 4, -10, 0, -4); put("Rug", -20, 0, 0, -90); put("Stacks", 14, 14); put("Stacks", -10, -17, 0, 90, .8); put("Ladder", 20, 29); put("Painting", 30, -30.5, 0, 180); put("Painting", 23.5, -30, 0, 165, .7); put("Tides", 0, 0, 40)
for o in gear: o.hide_render = True
solid("man", ((18, 1, 2.5), (1, 2, 5), "26305c"))
lamp("POINT", (-75, 0, 48), 500000, (.72, .85, 1), 3); lamp("POINT", (-18, 16, 62), 60000, (.75, .87, 1), 3); lamp("POINT", (2, 9, 7), 2600, (1, .6, .28), .5); lamp("POINT", (4, -10, 7), 2600, (1, .6, .28), .5); lamp("POINT", (28, -24, 6), 1800, (1, .55, .24), .5); lamp("POINT", (30, 20, 24), 3000, (1, .66, .36), 2)
sc = bpy.context.scene; sc.render.engine = "CYCLES"; w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.3, .38, .46, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .35
sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = .8; sc.cycles.samples = 24; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1000, 560
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 18
for n, loc, at in (("a", (38, 20, 7), (-30, -4, 17)), ("b", (-40, -20, 21), (30, 6, 10)), ("c", (10, -4, 6), (-16, 30, 10)), ("d", (6, 8, 7), (44, -14, 12))):
    cam.location = loc; cam.rotation_euler = (V(at) - V(loc)).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = os.path.join(out, "library_" + n + ".png"); bpy.ops.render.render(write_still=True)
