# The round hall of the new hub: twelve sides, 112 across, 84 high, with a broken dome. One unit is one stud, the table is the origin.
#   blender -b --factory-startup -P tools/models/hub_round.py -- <out folder> [bake]
# Writes round_a to round_d.png. With bake also round.glb. Bays stand with their inner face on y = 0 and look at -Y; Pier, Rib and Web belong to compass 0; Floor is a quarter; Roots and Table stand where they are.
import bpy, math, os, random, sys
from mathutils import Vector, Matrix
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from stonework import *
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(5)
IN, FACE = 56, 2 * 56 * math.tan(PI / 12); SIDE = FACE / 2; TIER, TOP, EYE = 35, 61, 84 # first floor, foot of the dome, edge of the hole in it
DARK, BARK = lin("20242e"), [lin(h) for h in ("3a3029", "40352c", "332b26")]

PLAIN = set()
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
def belt(g, z, out_, h): # a band of long stones along the whole side
    for i in range(6): x = -SIDE + FACE * i / 6; g.block(x + .03, x + FACE / 6 - .03, -out_ + R(-.1, .1), 2, z, z + h, .07)

big = Arch(7.5, 18, 12, 2.6)
def lower(door):
    g = Wall(); big.stones(g, 0, 0, 7); big.jamb(g, 0, 0, 7, 0); g.rows(-SIDE, SIDE, .1, 0, TIER - 1.6, lambda z: big.reach(z, 2.2))
    for sd in (-1, 1): a, b = sorted((sd * 10.4, sd * SIDE)); g.block(a, b, -1, 2, -.5, 1.6); g.block(a, b, -.6, 2, 1.6, 2.3)
    g.hexa([(x, y, z) for y in (-1.8, 2) for x, z in ((-.7, big.top - .5), (.7, big.top - .5), (1.2, big.top + 3.6), (-1.2, big.top + 3.6))]); belt(g, TIER - 1.6, .9, .9); belt(g, TIER - .7, 1.7, .9)
    if not door: # the arch is walled up, with a tall slit for the light
        slit = lambda z: 1.3 if 9 < z < 20 else .7 if 20 <= z < 21.6 else 0
        g.rows(-7.6, 7.6, 3.4, 0, 28.5, slit, 3.4)
        for sd in (-1, 1): a, b = sorted((sd * 1.3, sd * 2)); g.block(a, b, 2.7, 6, 9, 20, .05)
        g.block(-2.4, 2.4, 2.3, 6, 8.1, 9, .06); g.block(-2, 2, 2.7, 6, 20, 21.4, .06)
    return g
def upper(): # two open arches with a walk behind them that nobody uses
    g = Wall(); a = Arch(4, 47.5, 6.2, 1.3)
    for m in (-6.3, 6.3): a.stones(g, m, 0, 3, 5); a.jamb(g, m, 0, 3, TIER + .2)
    hole = lambda m: lambda z: a.reach(z, 1.1)
    g.rows(-SIDE, 0, .1, TIER + .2, TOP - 1.6, hole(-6.3), 3.4, -6.3); g.rows(0, SIDE, .1, TIER + .2, TOP - 1.6, hole(6.3), 3.4, 6.3)
    for m in (-6.3, 6.3):
        for k in range(3): x = m - 2.6 + k * 2.6; g.block(x - .38, x + .38, .5, 1.3, TIER + .2, TIER + 3.6, .04)
        g.block(m - 4, m + 4, .1, 1.8, TIER + 3.6, TIER + 4.3, .06)
    belt(g, TOP - 1.6, .8, .8); belt(g, TOP - .8, 1.5, .8)
    return g
def pier(): # five round shafts bundled in the corner, straight up to the dome
    g = Pile(); r0 = IN / math.cos(PI / 12)
    def drum(x, y, r, z0, z1, n=8, top=None):
        top = top or r; i = len(g.v); g.v += [(x + q * math.cos(2 * PI * k / n + .2), y + q * math.sin(2 * PI * k / n + .2), z) for q, z in ((r, z0), (top, z1)) for k in range(n)]
        g.f += [(i + k, i + (k + 1) % n, i + n + (k + 1) % n, i + n + k) for k in range(n)] + [tuple(i + n + k for k in range(n)), tuple(i + n - 1 - k for k in range(n))]
    for x, y, r in ((0, -r0 + 1.9, 1.7), (-2.3, -r0 + .9, 1.05), (2.3, -r0 + .9, 1.05), (-3.9, -r0 + .1, .8), (3.9, -r0 + .1, .8)): # north is -Y turned round: see place()
        z = 2.6
        while z < TOP - 3.2: h = min(R(8, 14), TOP - 3.2 - z); h = h if TOP - 3.2 - z - h > 3 else TOP - 3.2 - z; drum(x + R(-.05, .05), y, r, z + .03, z + h - .03); z += h
        drum(x, y, r + .55, 1.5, 2.6, top=r + .1); drum(x, y, r + .35, TIER - 1.2, TIER - .2); drum(x, y, r + .05, TOP - 3.2, TOP - 1, top=r + .9)
    for z0, z1, w in ((-.5, 1.5, 5.6), (TOP - 1, TOP + .2, 5.4)): g.hexa([(x, -r0 + y, z) for z in (z0, z1) for x, y in ((-w, -1), (w, -1), (w * .62, 4.1), (-w * .62, 4.1))])
    return g
def dome(t): return (IN + 1.2) * math.cos(t * PI / 2 * .86) ** .8, TOP + (EYE - TOP) * math.sin(t * PI / 2) # t 0 at the foot, 1 at the hole: distance and height
def rib(end):
    g = Pile(); n = 13
    for i in range(round(n * end)):
        (r0, z0), (r1, z1) = dome(i / n), dome((i + 1) / n - .004); k = 1 / math.cos(PI / 12); d = Vector((r1 - r0, z1 - z0)).normalized(); u = Vector((-d.y, d.x)) # into the room
        for w, a, b in ((1.5, 0, 1.5), (.8, 1.4, 2.7)):
            P = [((r * k + u.x * q), z + u.y * q) for r, z in ((r0, z0), (r1, z1)) for q in (a, b)]; g.hexa([(x + R(-.05, .05), -p[0], p[1]) for p in P[:2] for x in (-w, w)][:2] + [(x, -P[1][0], P[1][1]) for x in (w, -w)] + [(x, -P[2][0], P[2][1]) for x in (-w, w)] + [(x, -P[3][0], P[3][1]) for x in (w, -w)])
    return g
def web(broken): # the shell between two ribs, course on course; the broken one ends in torn edges
    g = Pile(); n = 8; under = [(0, 1)]
    for i in range(n):
        kept = []
        (r0, z0), (r1, z1) = dome(i / n), dome((i + 1) / n); w0, w1 = r0 * math.tan(PI / 12), r1 * math.tan(PI / 12); m = max(2, round(w0 * 2 / 8)); cut = [0] + [(k + (.5 if i % 2 else 0) + R(-.12, .12)) / m for k in range(1, m)] + [1]
        for a, b in zip(cut, cut[1:]):
            c = (a + b) / 2 * 2 - 1
            if broken and (i > 1.6 + 3.4 * abs(c) ** 1.5 + random.choice((-1, 0, 0, 1.2)) or not any(min(b, q) - max(a, p) > (b - a) * .45 for p, q in under)): continue
            kept.append((a, b))
            o = R(-.15, .2); P = [(-w0 + 2 * w0 * a + .04, r0, z0), (-w0 + 2 * w0 * b - .04, r0, z0), (-w1 + 2 * w1 * b - .04, r1, z1 - .05), (-w1 + 2 * w1 * a + .04, r1, z1 - .05)]
            g.hexa([(x, -(r - o), z - o * .4) for x, r, z in P][::-1] + [(x, -(r + 1.6), z + 1) for x, r, z in P][::-1])
            i0 = len(g.v); e = .12; g.v += [(x + sx * e, -(r + .8), z + .5 + sz * e) for (x, r, z), sx, sz in zip(P, (-1, 1, 1, -1), (-1, -1, 1, 1))]; g.f.append((i0, i0 + 1, i0 + 2, i0 + 3))
        under = kept
    return g
def floor(): # a quarter of the flags, laid in rings, with gaps where the ground has come through
    g = Pile(); r = 11.5
    while r < IN + .5:
        d = R(4.4, 6); d = d if r + d < IN - 2 else IN + 1.5 - r; n = max(3, round(PI / 2 * r / R(5, 6.5))); s = [0] + [(k + R(-.18, .18)) / n for k in range(1, n)] + [1]
        for a, b in zip(s, s[1:]):
            if random.random() < .05 + .42 * (r / IN) ** 4: continue
            a, b = a * PI / 2, b * PI / 2; cut = R(0, .9) if random.random() < .35 else 0; z = R(-.1, .12); t = R(-.09, .09)
            q = [(r + .1, a + .1 / r), (r + d - .1, a + .1 / r), (r + d - .1 - cut, b - .1 / r), (r + .1 + cut * .4, b - .1 / r)]
            g.hexa([(p * math.cos(w), p * math.sin(w), -.9) for p, w in q] + [(p * math.cos(w), p * math.sin(w), z + t * (1 if k in (1, 2) else -1)) for k, (p, w) in enumerate(q)])
        r += d
    return g
def table(): # one great slab, cracked through, on a round foot; the piece at the front has slid down
    g = Pile()
    for z0, z1, o, r in ((-.5, 1, 0, 9.4), (1, 2.5, .5, 8.6)):
        for k in range(9):
            a, b = 2 * PI * (k + o) / 9 + .006, 2 * PI * (k + 1 + o) / 9 - .006; q = [(4, a), (r, a), (r, b), (4, b)]; g.hexa([(p * math.cos(w), p * math.sin(w), z) for z in (z0 + .01, z1 - .01) for p, w in q])
    for a0, a1, drop in ((-50, 88, 0), (90, 222, .12), (224, 262, 2), (264, 308, .05)):
        m = max(3, round((a1 - a0) / 12)); A = [math.radians(a0 + (a1 - a0) * k / m) for k in range(m + 1)]; rim = [R(13.1, 14.4) for _ in A]; i = len(g.v); mid = math.radians((a0 + a1) / 2)
        for z in (2.5, 4.05):
            for r_, edge in ((2.8, 0), (0, 1)):
                for k, w in enumerate(A): r = (rim[k] - (.5 if z < 3 else 0)) if edge else r_ + math.sin(k * 2.3) * .4; g.v.append((r * math.cos(w), r * math.sin(w), z - drop * max(0, r * math.cos(w - mid) - 5) / 9 * (1.25 if drop > 1 else 1)))
        k = m + 1; q = lambda s_, j: i + s_ * k + j # 0 lower inside, 1 lower outside, 2 upper inside, 3 upper outside
        for j in range(m): g.f += [(q(2, j), q(3, j), q(3, j + 1), q(2, j + 1)), (q(0, j), q(0, j + 1), q(1, j + 1), q(1, j)), (q(1, j), q(1, j + 1), q(3, j + 1), q(3, j)), (q(0, j), q(2, j), q(2, j + 1), q(0, j + 1))]
        g.f += [(q(0, 0), q(1, 0), q(3, 0), q(2, 0)), (q(0, m), q(2, m), q(3, m), q(1, m))]
    return g
def beams(): # boughs of the tree that broke through the roof, charred and crossed over the fire
    g = Wood()
    for a, l, r, e, s_ in ((10, 13, .62, 34, 1.6), (72, 10, .5, 50, -1.4), (135, 14, .66, 30, 1.2), (190, 9, .48, 56, -1.8), (248, 12, .58, 40, 1.5), (310, 11, .52, 46, -1.2)):
        c, s, h = math.cos(math.radians(a)), math.sin(math.radians(a)), math.radians(e); d = Vector((c * math.cos(h), s * math.cos(h), math.sin(h))); side = Vector((-s, c, 0)) * s_; p = Vector((-c * 2.6, -s * 2.6, 1)) - side * .5
        P = [p + d * l * i / 5 + side * (i / 5) ** 2 + Vector((R(-.25, .25), R(-.25, .25), R(-.2, .2))) for i in range(6)]; g.tube(P, r, r * .35, 6)
        g.tube([P[3], P[3] + d * 1.6 + side * .9, P[3] + d * 2.6 + side * 2.1], r * .45, .1, 5)
    return g
def doors(): # the closed oak doors at the end of a passage, arched at the top
    g = Pile(); n = 8; w = 16.6 / n
    for i in range(n):
        x0 = -8.3 + w * i; x1 = x0 + w; top = lambda x: next(z / 4 for z in range(128, 60, -1) if big.reach(z / 4, .8) >= min(8.2, abs(x))); o = R(-.07, .07)
        g.hexa([(x, y, 0) for x, y in ((x0 + .04, o), (x1 - .04, o), (x1 - .04, 1), (x0 + .04, 1))] + [(x, y, top(x)) for x, y in ((x0 + .04, o), (x1 - .04, o), (x1 - .04, 1), (x0 + .04, 1))])
    for z in (3, 9.5, 16):
        for sd in (-1, 1): a, b = sorted((sd * .3, sd * 7.4)); g.block(a, b, -.3, .2, z, z + .9, .03)
    for sd in (-1, 1):
        for k in range(8): a, b = PI * k / 4, PI * (k + 1) / 4; g.hexa([(sd * 1.3 + r * math.cos(u), y, 6.6 + r * math.sin(u)) for y in (-.6, -.35) for r, u in ((.55, a), (.8, a), (.8, b), (.55, b))])
    return g
def small_bell(): # the only one that still rings: a bronze bell on a crooked oak frame, hooks for three chimes
    g = Wood()
    for z0, z1, r in ((-.5, .7, 5.6), (.7, 1.5, 4.3)):
        for k in range(8): a, b = 2 * PI * k / 8 + .01, 2 * PI * (k + 1) / 8 - .01; g.hexa([(r_ * math.cos(u), r_ * math.sin(u) * .8, z) for z in (z0, z1 - .02) for r_, u in ((.2, a), (r + R(-.2, .2), a), (r, b), (.2, b))])
    V = Vector
    for sd in (-1, 1): g.tube([V((sd * 3.9, 0, 1)), V((sd * 3.6, .1, 5)), V((sd * 3.7, 0, 9)), V((sd * 3.3, 0, 12.4))], .62, .42, 6); g.tube([V((sd * 3.6, 0, 8.6)), V((sd * 2.6, 0, 10)), V((sd * 1.3, 0, 11.2))], .32, .26, 5)
    g.tube([V((-5.6, .1, 10.9)), V((-2, 0, 11.5)), V((2, 0, 11.3)), V((5.9, -.1, 12))], .5, .36, 6)
    for x, l in ((-4.9, 2.2), (4.9, 1.8), (5.5, 2.5)): g.tube([V((x, 0, 11.3)), V((x, 0, 9.9))], .05, .05, 4); g.tube([V((x, 0, 9.9)), V((x, 0, 9.9 - l))], .2, .24, 6)
    prof = ((.35, 10.9), (.5, 10.2), (1.15, 9.9), (1.45, 9.2), (1.6, 7.6), (1.95, 6.4), (2.5, 5.5), (2.5, 5.2), (2.1, 5.2), (1.5, 7), (1.2, 9)); n = 14; i = len(g.v)
    g.v += [(r * math.cos(2 * PI * k / n), r * math.sin(2 * PI * k / n), z) for r, z in prof for k in range(n)]; g.f += [(i + a * n + k, i + (a + 1) * n + k, i + (a + 1) * n + (k + 1) % n, i + a * n + (k + 1) % n) for a in range(len(prof) - 1) for k in range(n)]
    g.tube([V((0, 0, 9)), V((.1, 0, 5)), V((.1, 0, 4.4))], .14, .42, 6)
    return g
def walk(): # one length of a passage, along +Y
    g = Pile(); L = 14.5; prof = [(8.2, 0), (8.2, 2.6), (8.2, 5), (8.2, 7.6), (8.2, 10.2), (8.2, 12.6), (8.2, 15.2), (8.2, 18)] + [((12 * math.cos(big.end * i / 5) - big.off) + .7 * (1 - i / 5), 18 + 12.4 * math.sin(big.end * i / 5)) for i in range(1, 6)]
    for sd in (-1, 1):
        for i, ((x0, z0), (x1, z1)) in enumerate(zip(prof, prof[1:])):
            m = 4; cut = [0] + [L * (k + (.5 if i % 2 else 0) + R(-.15, .15)) / m for k in range(1, m)] + [L]; n = Vector((z1 - z0, x0 - x1)).normalized() * 1.6
            for a, b in zip(cut, cut[1:]):
                o = R(-.14, .1); e = .05; P = [(x0 + o, z0 + e), (x0 + n.x, z0 + n.y), (x1 + n.x, z1 + n.y), (x1 + o, z1 - e)]
                c = [(sd * x, y, z) for y in (a + e, b - e) for x, z in P]; g.hexa(c)
            g.v += [(sd * (x + n.x * .5), y, z + n.y * .5) for y in (0, L) for x, z in ((x0, z0), (x1, z1))]; k = len(g.v); g.f.append((k - 4, k - 3, k - 1, k - 2) if sd > 0 else (k - 2, k - 1, k - 3, k - 4))
    return g
def flags_(w, l, z=lambda y: 0, gap=.05): # worn slabs in rows along +Y
    g = Pile(); y = 0
    while y < l - .5:
        d = R(3.4, 4.8); d = d if l - y - d > 2 else l - y; n = round(w / R(4, 5)); cut = [-w / 2] + [-w / 2 + w * (k + R(-.2, .2)) / n for k in range(1, n)] + [w / 2]
        for a, b in zip(cut, cut[1:]):
            if random.random() >= gap: k = R(-.1, .08); g.block(a + .07, b - .07, y + .07, y + d - .07, z(y) - 2.2, z(y) + k, .06)
        y += d
    return g
def breach(): # the north wall of the throne room, torn open from top to bottom. Foot at z 0, the gap in the middle
    g = Pile(); z = 0; l, r = -7.5, 8.5
    while z < 52:
        h = R(1.9, 2.8); l -= R(-.2, 1.1) if z < 30 else R(.4, 2.4); r += R(-.3, .8) if z < 36 else R(.6, 3)
        for a, b in ((-32, l), (r, 32)):
            if b - a > 1.5: g.course(a, b, 0, 5.5, z, z + h, 4.4)
        z += h
    for sd, x0, n in ((-1, -8, 30), (1, 9, 20)): # what came down lies as a slope you could climb
        for k in range(n):
            d = R(0, 1) ** 1.3; x = x0 + sd * R(-2.5, 9) * (1 - d * .3); y = -d * 9 - .5; w = R(.9, 2); top = max(.5, (1 - d) * 6.5 * min(1, abs(x - x0 + sd * 3) / 7)); a = R(0, 3); c, s_ = math.cos(a), math.sin(a); tl = R(-.3, .3)
            g.hexa([(x + c * p * w - s_ * q * w * .75, y + s_ * p * w + c * q * w * .75, max(-.6, top - 1.7) + zz * 1.7 + p * tl * w) for zz in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return g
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
    for k in range(9):
        a = 2 * PI * k / 9 + R(-.2, .2); L = R(2, 3.2)
        for i in range(1, 7): u = i / 7; q = Vector((math.cos(a) * L * u, math.sin(a) * L * u, .3 + 2.3 * u - 2 * u * u)); [l.leaf(q, (math.cos(a) * .3, math.sin(a) * .3, 1), .95 * (1.1 - u * .8), a + sd * 1.1) for sd in (-1, 1)]
    return both(l)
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
def banner(): # hangs from a pole, torn at the foot, z 0 is the pole
    g = Pile(); n, m = 8, 9; W = 6.4; ends = [R(13, 22) for _ in range(n + 1)]; ends[3] = 9.5; i0 = len(g.v)
    for j in range(m + 1):
        for k in range(n + 1): u = j / m; g.v.append((-W / 2 + W * k / n + .25 * math.sin(u * 5 + k), .35 * math.sin(k * 1.5 + u * 2) * (.4 + u), -ends[k] * u))
    g.f += [(i0 + j * (n + 1) + k, i0 + j * (n + 1) + k + 1, i0 + (j + 1) * (n + 1) + k + 1, i0 + (j + 1) * (n + 1) + k) for j in range(m) for k in range(n) if (j, k) not in ((5, 5), (6, 5), (7, 1))]
    g.block(-4, 4, -.2, .2, -.1, .3, .02); return g
def loft(): # the walk behind the upper arches: floor, back wall with a walled-up arch, rafters, one of them fallen
    g = Pile(); g.block(-17, 17, 2.9, 9.4, TIER - .8, TIER, .05); z = TIER; a = Arch(4.5, TIER + 9, 7.5, 1.4); hole = lambda z: a.reach(z, 1.2)
    while z < 60.5:
        h = R(1.7, 2.3); w = hole(z + h / 2) if z < TIER + 17 else 0
        for x0, x1 in (((-17, -w), (w, 17)) if w and w > .3 else ((-17, 17),)): g.course(x0, x1, 7.6, 9.2, z, z + h, 3.2, .04)
        z += h
    a.stones(g, 0, 7, 9, 5); a.jamb(g, 0, 7, 9, TIER)
    for x in (-12, -4, 4.5, 12.5): g.hexa([(x + sx * .45, y, zz + dz) for dz in (0, 1) for sx, y, zz in ((-1, 2.8, 60), (1, 2.8, 60), (1, 9, 55), (-1, 9, 55))])
    g.hexa([(x + sx, y, z + dz) for dz in (0, .9) for sx, x, y, z in ((-.45, -9, 4, TIER), (.45, -9, 4, TIER), (.45, -1, 7.2, 55), (-.45, -1, 7.2, 55))])
    return g
def bush():
    l = Leaves()
    for cx, cy, cz, r in ((0, 0, 1.6, 1.9), (1.8, .5, 1.2, 1.4), (-1.6, .7, 1.3, 1.5), (.3, -1.4, 1, 1.3), (.4, .6, 3, 1.3)):
        for _ in range(int(34 * r)): n = Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(.25, 1))).normalized(); l.leaf(Vector((cx, cy, cz)) + n * r * R(.75, 1.05), n + Vector((0, 0, .5)), R(.7, 1.1), R(-1, 1))
    return l
def carpet(): # worn through at the edges, lying over the slabs
    g = Pile(); n = 26; L = 60; e = [(-3.6 + R(-.1, .5), 3.6 - R(-.1, .5)) for _ in range(n + 1)]
    for i in range(n):
        if i in (9, 17): continue
        i0 = len(g.v); g.v += [(e[i][0], L * i / n, .16), (0, L * i / n, .2), (e[i][1], L * i / n, .16), (e[i + 1][0], L * (i + 1) / n, .16), (0, L * (i + 1) / n, .2), (e[i + 1][1], L * (i + 1) / n, .16)]; g.f += [(i0, i0 + 1, i0 + 4, i0 + 3), (i0 + 1, i0 + 2, i0 + 5, i0 + 4)]
    return g
class Wood(Pile):
    def tube(s, P, r0, r1, n=7): # a limb through the points, thinner towards the end
        i0 = len(s.v); m = len(P)
        for i, p in enumerate(P):
            d = (P[min(i + 1, m - 1)] - P[max(i - 1, 0)]).normalized(); u = d.cross(Vector((.3, .2, 1)) if abs(d.z) < .8 else Vector((1, .2, 0))).normalized(); w = d.cross(u); r = r0 + (r1 - r0) * (i / (m - 1)) ** .8
            s.v += [tuple(p + (u * math.cos(2 * PI * k / n) + w * math.sin(2 * PI * k / n)) * r * R(.86, 1.14)) for k in range(n)]
        s.f += [(i0 + i * n + k, i0 + i * n + (k + 1) % n, i0 + (i + 1) * n + (k + 1) % n, i0 + (i + 1) * n + k) for i in range(m - 1) for k in range(n)] + [tuple(i0 + k for k in range(n))[::-1], tuple(i0 + (m - 1) * n + k for k in range(n))]
def polar(a, r, z): return Vector((math.sin(math.radians(a)) * r, math.cos(math.radians(a)) * r, z)) # compass, north is +Y here
crown = Leaves(); TRUNK = [polar(a, r, z) for a, r, z in ((318, 45, -.5), (318, 47.5, 6), (320, 49.6, 18), (317, 50.2, 31), (320, 50.4, 44), (318, 50, 56), (319, 48.5, 66), (317, 45, 76), (318, 40, 86), (314, 35, 94), (317, 30, 101))]
def trunk(z): # the point of the trunk at a height
    for p, q in zip(TRUNK, TRUNK[1:]):
        if q.z >= z: return p.lerp(q, max(0, (z - p.z) / (q.z - p.z)))
def roots(): # one tree in the north-west, from the floor up the wall and out through the broken dome
    g = Wood()
    def limb(p, d, l, r, deep):
        P = [p]
        for i in range(6): d = (d + Vector((R(-.28, .28), R(-.28, .28), R(-.12, .2)))).normalized(); P.append(P[-1] + d * l / 6)
        g.tube(P, r, r * .45, 7 if deep < 2 else 5)
        if deep < 3:
            for k in range(3 if deep else 5): q = P[random.randrange(3, 7)] if deep else P[random.randrange(4, 7)]; limb(q, (d + Vector((R(-1, 1), R(-1, 1), R(-.35, .5)))).normalized(), l * R(.5, .7), r * .42, deep + 1)
        else:
            for _ in range(16): crown.leaf(P[-1] + Vector((random.gauss(0, 1.3), random.gauss(0, 1.3), random.gauss(0, .8))), (R(-1, 1), R(-1, 1), R(.2, 1)), R(1.4, 2.4), R(-2, 2))
    g.tube(TRUNK, 3.3, 1, 9)
    for z, a, l, r in ((74, 20, 14, .9), (82, 250, 15, .95), (88, 120, 15, .85), (94, 330, 13, .8), (98, 60, 13, .75), (100.5, 200, 14, .8)): limb(trunk(z), (polar(a, 1, .55) + Vector((0, 0, R(0, .4)))).normalized(), l, r, 1)
    for a in (308, 329): g.tube([trunk(63), polar((a + 319) / 2, 51.5, 69), polar(a, 54.5, 70.5), polar(a + (a - 319) * .25, 58, 67)], 1.1, .4, 6) # two that hold on to the broken edge
    def crawl(a, r, head, l, r0): # along the floor
        P = [polar(a, r, .5)]; h = math.radians(head)
        for i in range(max(3, int(l / 2.6))): h += R(-.45, .45); P.append(P[-1] + Vector((math.sin(h) * 2.6, math.cos(h) * 2.6, 0))); P[-1].z = max(.05, r0 * .45 * (1 - i * 2.6 / l)) + R(0, .25)
        g.tube(P, r0, .12, 6)
        if r0 > .6:
            for k in range(2): q = P[random.randrange(1, len(P) - 1)]; crawl(math.degrees(math.atan2(q.x, q.y)), q.length, math.degrees(h) + random.choice((-1, 1)) * R(30, 70), l * R(.35, .55), r0 * .5)
    for a0, a1, r0, l, turn in ((322, 317, 2.5, 26, 2.5), (312, 331, 1.5, 17, 5), (334, 306, 1.6, 21, 4), (327, 341, 1.0, 11, 6), (305, 292, 1.1, 10, 5), (318, 324, 1.2, 24, 8), (309, 313, .8, 15, 9), (338, 320, .8, 13, 7)):
        top = R(36, 62); P = [trunk(top + 3)]; n = 18; wave = R(0, 6) # off the trunk and down the wall
        for i in range(n + 1): t = i / n; P.append(polar(319 + (a0 + (a1 - a0) * t - 319) * (1 - (1 - t) ** 5) + math.sin(t * 8 + wave) * turn * (1 - t * .5) * min(1, t * 4), 52.2 - r0 * .6 - 2.2 * math.sin(t * 5 + wave) ** 2 - 20 * max(0, t - .8) ** 1.3, top * (1 - t) ** 1.08 + .6))
        g.tube(P, r0 * .7, r0 * 1.15, 8); crawl(a1, P[-1].xy.length, a1 + 180 + R(-25, 25), l, r0)
        for k in range(3): q = P[random.randrange(8, n)]; s_ = random.choice((-1, 1)); B = [q + Vector((0, 0, 0))]; w = math.degrees(math.atan2(q.x, q.y)); [B.append(polar(w + s_ * 1.5 * (i + 1) + R(-.5, .5), 53.4, q.z - 1.9 * (i + 1) + R(-.7, .7))) for i in range(7)]; g.tube(B, r0 * .42, .1, 5)
    return g
def wood(c, n, k): random.seed(k + int(c.z / 3)); b = mix(random.choice(BARK), lin("4a4238"), R(0, .25)); return mix(b, random.choice(MOSS), .7) if n.z > .45 and random.random() < .75 else b
PLASTER = mix(STONE[0], lin("3c4250"), .3)
def wall(c, n, k): random.seed(k); b = mix(PLASTER, lin("33383f"), .22 + .16 * math.sin(c.x * .2 + c.z * .13) + R(0, .04)) if k in PLAIN else stone(c, n, k); b = mix(b, lin("3a4038"), max(0, 1 - c.z / 11) * .5); return mix(b, DARK, .55) if c.y > 2.6 else b
def vault(c, n, k): random.seed(k); return mix(STONE[0], lin("2f333d"), R(.42, .58))
def flag(c, n, k): random.seed(k); b = mix(lin(random.choice(("4b4843", "454340", "524e47"))), lin("1c1b19"), R(.4, .7)); return mix(b, lin("2b301d"), R(.4, .8)) if random.random() < .36 else b
def lofty(c, n, k): random.seed(k); return mix(lin("3a2f26"), lin("221c18"), R(0, .5)) if c.z > 55 and c.y < 7.4 or abs(c.x) < 10 and 3 < c.y < 7.3 and c.z > TIER + 1 else mix(stone(c, n, k), lin("2c3138"), .35)
def torn_cloth(c, n, k): return lin("2a2420") if c.z > -.35 else mix(lin("5c2226"), lin("1d1516"), min(.8, .15 - c.z / 26 + .12 * math.sin(c.x * 2)))
def soft(c, n, k): random.seed(k); return mix(lin(random.choice(("2f4219", "384a1c", "28391a", "474b22"))), lin("10180b"), max(0, .8 - c.z / 2))
def slab(c, n, k): b = mix(lin("5a564e"), lin("25231f"), .35 + .1 * math.sin(c.x * .5 + c.y * .4)); return mix(b, lin("1b1a18"), .45) if c.z < 2.5 else b
def oak(c, n, k): random.seed(k); return mix(lin("2c2c30"), lin("3a3836"), R(0, .4)) if c.y < -.1 and c.z > 2 else mix(lin(random.choice(("4a3626", "3f2f22", "54402e"))), lin("201a15"), max(.15, .6 - c.z / 14))
def bell(c, n, k):
    if c.z < 1.55: return mix(stone(c, n, k), lin("33383f"), .3)
    r = math.hypot(c.x, c.y)
    if r < 2.7 and 4 < c.z < 10.3 or abs(c.x) > 4.6 and c.z < 9.95: return mix(lin("8a6a34"), lin("3c4a38"), min(1, max(0, (7.5 - c.z) / 5)) * .55 + (.15 if n.z > .3 else 0))
    random.seed(k); return mix(lin("4a3828"), lin("2a211a"), R(.1, .5))
def burnt(c, n, k): random.seed(k); return mix(lin("3a3028"), lin("120f0e"), min(1, max(0, 1.3 - c.z / 12)) * .9 + R(0, .1))
def cloth(c, n, k): random.seed(k); return mix(lin("6e1f22"), lin("3a1a1a"), R(0, .6))
def ivy(bay): # from the ledge down, thick at the top
    l = Leaves(); bpy.context.view_layer.update()
    for x, z, n in ((-12.5, TIER + 1, 46), (-10.5, TIER, 24), (11.8, TIER - 1, 30), (13.6, 12, 20), (-13.4, 10, 20), (4, TIER - .5, 10)):
        for k in range(n):
            q = Vector((x + math.sin(k * .35 + x) * .9, z - k * .62 if z > 14 else z - k * .5))
            for _ in range(3 if k < n * .6 else 2):
                p = (q.x + random.gauss(0, .9), q.y + R(-.4, .4)); hit, loc, nor, _f = bay.ray_cast((p[0], -9, p[1]), (0, 1, 0))
                if hit and loc.y < 2.5: l.leaf(loc + nor * .1, nor + Vector((R(-.4, .4), -.3, R(-.1, .5))), R(1.1, 1.7), R(-.5, .5))
    return l
def S(n, p, t=wall):
    global PLAIN
    PLAIN = getattr(p, "plain", set()); return build(n, p.v, p.f, t)
door, blind = S("Door", lower(True)), S("Blind", lower(False)); gallery, pillar, ribs, ribcut = S("Gallery", upper()), S("Pier", pier()), S("Rib", rib(1), vault), S("RibCut", rib(.42), vault)
shell, torn = S("Web", web(False), vault), S("WebTorn", web(True), vault); flags, stone_table, root = S("Floor", floor(), flag), S("Table", table(), slab), S("Roots", roots(), wood); l = ivy(blind); leaves = build("Ivy", l.v, l.f, green)
more = [build("Crown", crown.v, crown.f, green), S("Beams", beams(), burnt), S("Doors", doors(), oak), S("SmallBell", small_bell(), bell), S("Walk", walk()), S("WalkFloor", flags_(16.6, 14.5), flag), S("Steps", flags_(16.6, 29, lambda y: 1.25 * min(4, int(y / 6.2))), flag), S("Breach", breach()), S("Slabs", flags_(34, 76, gap=.1), flag), S("Tuft", meadow(55, 1.4, 1.8, 3.6, 1.2, .07), soft), S("Sward", meadow(105, 2.7, .9, 2.3, .8, .08), soft), S("Rubble", rubble()), S("Banner", banner(), torn_cloth), S("Loft", loft(), lofty), S("Carpet", carpet(), cloth)]; l = bush(); more.append(build("Bush", l.v, l.f, green)); l = fern(); more.append(build("Fern", l.v, l.f, green))
gear = [door, blind, gallery, pillar, ribs, ribcut, shell, torn, flags, stone_table, root, leaves] + more
for o in gear: bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False) if o.name not in ("Door", "Blind", "Gallery", "Walk", "SmallBell", "Crown", "Ivy", "Bush", "Tuft", "Sward", "Fern", "Banner", "Carpet") else None; bpy.ops.object.mode_set(mode="OBJECT")
for o in gear:
    if o.name in ("Tuft", "Sward", "Fern"): o.data.normals_split_custom_set([(0, 0, 1)] * len(o.data.loops))
print("MID", ", ".join("%s = { %g, %g, %g }" % (o.name, *[round((min(v.co[i] for v in o.data.vertices) + max(v.co[i] for v in o.data.vertices)) / 2, 3) for i in range(3)]) for o in gear)) # the table MID in Hub.luau
print("ROUND", {o.name: (sum(len(p.vertices) - 2 for p in o.data.polygons), [round(v, 1) for v in o.dimensions]) for o in gear})
for o in gear: # damp and dirt in big soft stains, only on stone
    if o.name in ("Door", "Blind", "Gallery", "Pier", "Rib", "RibCut", "Web", "WebTorn", "Floor", "Table", "Walk", "WalkFloor", "Steps", "Slabs", "Breach", "Loft", "Rubble"):
        nt = o.data.materials[0].node_tree; N_ = nt.nodes.new; co, no, ra, mx = N_("ShaderNodeTexCoord"), N_("ShaderNodeTexNoise"), N_("ShaderNodeValToRGB"), N_("ShaderNodeMixRGB"); b = nt.nodes["Principled BSDF"].inputs["Base Color"]; no.inputs["Scale"].default_value, no.inputs["Detail"].default_value = .11, 5; ra.color_ramp.elements[0].position, ra.color_ramp.elements[1].position = .44, .66; ra.color_ramp.elements[1].color = (.72, .72, .72, 1)
        src = b.links[0].from_socket; L_ = nt.links.new; L_(co.outputs["Object"], no.inputs["Vector"]); L_(no.outputs[0], ra.inputs[0]); L_(ra.outputs[0], mx.inputs[0]); L_(src, mx.inputs[1]); mx.inputs[2].default_value = (*lin("1f2820"), 1); L_(mx.outputs[0], b)
        if o.name == "Floor": # soot round the fire, earth along the wall. Steps are distance from the table / 60
            ln, dv, rr, mu = N_("ShaderNodeVectorMath"), N_("ShaderNodeMath"), N_("ShaderNodeValToRGB"), N_("ShaderNodeMixRGB"); ln.operation, dv.operation, mu.blend_type = "LENGTH", "DIVIDE", "MULTIPLY"; dv.inputs[1].default_value, mu.inputs[0].default_value = 60, 1; e = rr.color_ramp.elements; e[0].position, e[1].position = .2, .96; e[0].color, e[1].color = (.2, .19, .18, 1), (.36, .3, .22, 1)
            for at, c in ((.34, (.5, .47, .43, 1)), (.5, (.72, .7, .66, 1)), (.78, (.66, .62, .55, 1))): e.new(at).color = c
            L_(co.outputs["Object"], ln.inputs[0]); L_(ln.outputs["Value"], dv.inputs[0]); L_(dv.outputs[0], rr.inputs[0]); L_(mx.outputs[0], mu.inputs[1]); L_(rr.outputs[0], mu.inputs[2]); L_(mu.outputs[0], b)
if "bake" in args: bake(gear, os.path.join(out, "round.glb"), .6)

# pictures: the whole hall put together, at night, from the eyes of a player
def place(o, a, bay=False):
    c = o.copy(); bpy.context.scene.collection.objects.link(c); t = Matrix.Rotation(-math.radians(a), 4, "Z"); c.matrix_world = t @ (Matrix.Translation((0, IN, 0)) if bay else Matrix.Rotation(PI, 4, "Z")); return c
DOORS, OPEN = (0, 90, 150, 180, 240, 270), (300, 330, 0)
for a in range(0, 360, 30):
    place(door if a in DOORS else blind, a, True); place(gallery, a, True); place(pillar, a + 15); place(ribcut if a in (300, 330) else ribs, a + 15); place(torn if a in OPEN else shell, a)
    if a in (30, 120, 210, 300, 330): place(leaves, a, True)
for k in range(4): c = flags.copy(); c.rotation_euler.z = k * PI / 2; bpy.context.scene.collection.objects.link(c)
N = lambda n: bpy.data.objects[n]; N("SmallBell").matrix_world = Matrix.Translation(polar(255, 40, 0)) @ Matrix.Rotation(math.radians(-255), 4, "Z"); N("Doors").location.y = 200; N("Steps").location.y = N("Walk").location.y = 63; N("Breach").location = (0, 168, 5); N("Slabs").location = (0, 92, 5); N("Carpet").location = (0, 92, 5); c = N("Walk").copy(); c.location.y = 77.5; bpy.context.scene.collection.objects.link(c)
for a in range(0, 360, 30): place(N("Loft"), a, True)
for n, a, r, z in (("Rubble", 300, 51, 0), ("Rubble", 52, 51, 0), ("Banner", 345, 52, 33), ("Banner", 15, 52, 33), ("Sward", 335, 50, 0), ("Sward", 25, 50, 0), ("Fern", 310, 46, 0), ("Fern", 40, 48, 0), ("Sward", 322, 30, 0)): c = N(n).copy(); c.location = polar(a, r, z); c.rotation_euler.z = -math.radians(a); bpy.context.scene.collection.objects.link(c)
for a, r in ((8, 53), (-8, 53), (345, 46), (322, 40), (300, 46), (52, 53), (20, 12.5), (200, 12.5), (110, 52)): c = N("Tuft").copy(); c.location = polar(a, r, -.1); c.rotation_euler.z = a; bpy.context.scene.collection.objects.link(c)
for x, y in ((-13, 176), (14, 177), (-9, 184), (11, 160)): c = N("Bush").copy(); c.location = (x, y, 5); c.scale = (2, 2, 2); bpy.context.scene.collection.objects.link(c)
for a in range(0, 360, 30): # behind the walls it is dark
    c = (31, 64) if a not in DOORS else (49, 27); d = solid("dark", ((0, 9, c[0]), (36, .5, c[1]), "12151d")); bpy.ops.object.transform_apply(); place(d, a, True); d.hide_render = True
for o in (door, blind, gallery, pillar, ribs, ribcut, shell, torn, flags, leaves, N("WalkFloor"), N("Tuft"), N("Bush"), N("Sward"), N("Fern"), N("Rubble"), N("Banner"), N("Loft")): o.hide_render = True
solid("earth", ((0, 0, -1.1), (130, 130, 1.6), "2b3024")); [solid("man", (Vector(p) + Vector((3, -32, 0)), d, h)) for p, d, h in (((0, 0, 3), (2, 1, 2), "26305c"), ((0, 0, 4.6), (1.2, 1.2, 1.2), "c9b8a4"), ((-1.5, 0, 3), (1, 1, 2), "8d8a92"), ((1.5, 0, 3), (1, 1, 2), "8d8a92"), ((0, 0, 1), (2, 1, 2), "1c2342"))]
lamp("SUN", (-52, 46, 92), 9, (.66, .78, 1), .03, (0, 0, 4)); lamp("POINT", (0, 0, 6.5), 9000, (1, .5, .2), .7)
for a, r in ((40, 47), (62, 47), (302, 40), (200, 50)): p = polar(a, r, 5); lamp("POINT", p, 2200, (1, .55, .24), .4)
lamp("POINT", (0, 176, 30), 260000, (.78, .88, 1), 6)
sc = bpy.context.scene; sc.render.engine = "CYCLES"; w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.12, .17, .3, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .5
sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = .7; sc.cycles.samples = 32; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1100, 620
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 20
for n, loc, at in (("a", (20, -46, 8), (-2, 10, 21)), ("b", (30, -20, 7), (-40, 34, 24)), ("c", (-6, -20, 6), (-20, 30, 70)), ("d", (-38, 10, 7), (44, -6, 22))):
    cam.location = loc; cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = os.path.join(out, "round_" + n + ".png"); bpy.ops.render.render(write_still=True)
