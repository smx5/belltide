# The throne room of the new hub: a long nave with side aisles, whole at the door and torn open at the far end. One unit is one stud.
#   blender -b --factory-startup -P tools/models/hub_throne.py -- <out folder> [bake]
# The door is at y = 0, the torn wall at y = 76, the floor at z = 0. Wall pieces stand with their face on y = 0 and look at -Y.
import bpy, math, os, random, sys
from mathutils import Vector, Matrix
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
from stonework import *
args = sys.argv[sys.argv.index("--") + 1:]; out = args[0]; os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True); random.seed(11)
BAY, NAVE, SIDE = 17, 22, 46 # one bay, half the nave, half the whole room
H = BAY / 2; V = Vector
def turned(g, w, deep): # the other face of the same wall
    i = len(g.v); g.v += [(-x, deep - y, z) for x, y, z in w.v]; g.f += [tuple(i + k for k in q) for q in w.f]; g.plain |= {i + k for k in w.plain}
def torn_rows(g, x0, x1, y, z0, z1, edge, w=4): # courses that end in a torn edge; edge(z) gives the part of the wall still standing
    z = z0
    while z < z1:
        h = R(1.9, 2.8); a, b = edge(z); a, b = max(x0, a + R(-.9, .9)) if a > x0 else x0, min(x1, b + R(-.9, .9)) if b < x1 else x1
        if b - a > 1.2: g.course(a, b, y, y + 3.8, z, z + h, w)
        z += h
def arcade(whole):
    g = Wall(); a = Arch(6, 17, 9.5, 1.8); a.stones(g, 0, 0, 4, 6)
    back = Wall()
    if whole:
        g.rows(-H, H, .1, 17, 34, lambda z: a.reach(z + 1.1, 1), lo=1.8, hi=2.4); w = Arch(3.3, 47, 5.2, 1.1); w.stones(g, 0, 0, 4, 4)
        for sd in (-1, 1): p, q = sorted((sd * 3.3, sd * 4.4)); g.block(p, q, -.3, 4, 39, 47)
        g.rows(-H, H, .1, 36, 62, lambda z: w.reach(z + 1, .6) if z > 38.9 else 0, lo=1.9, hi=2.6); g.block(-4.6, 4.6, -.7, 4, 38.2, 39)
        back.rows(-H, H, .1, 17, 40, lambda z: a.reach(z + 1.2, 1), 6, 0, 2, 2.6)
    else:
        g.rows(-H, H, .1, 17, 34, lambda z: a.reach(z + 1.1, 1), lo=1.8, hi=2.4); back.rows(-H, H, .1, 17, 34, lambda z: a.reach(z + 1.2, 1), 6, 0, 2, 2.6)
        torn_rows(g, -H, H, .1, 36, 58, lambda z: (-H, H - (z - 36) * .85 + 1.5 * math.sin(z)), 3.6)
    turned(g, back, 4)
    for z, o, h in ((34, .7, .9), (34.9, 1.3, 1.1)):
        for i in range(4): x = -H + BAY * i / 4; g.block(x + .03, x + BAY / 4 - .03, -o, 4, z, z + h, .07)
    return g
def column(): # bundled shafts; three of them run on up the wall to carry the vault
    g = Pile()
    for x, y, r in ((0, 2, 2.1), (-1.9, 2, .9), (1.9, 2, .9), (0, 4, .9)):
        z = 2.4
        while z < 15.2: h = min(R(4, 7), 15.2 - z); h = 15.2 - z if 15.2 - z - h < 2 else h; g.lathe(((r, z + .03), (r, z + h - .03)), 9, at=(x + R(-.05, .05), y)); z += h
        g.lathe(((r + .5, 1.3), (r + .1, 2.4)), 9, at=(x, y)); g.lathe(((r + .05, 15.2), (r + .75, 17)), 9, at=(x, y))
    g.block(-3.2, 3.2, -1.4, 5.4, -.5, 1.3, .08); g.block(-3, 3, -.9, 4.9, 16.8, 17.8, .06)
    for x, y, r in ((0, -.3, .95), (-1.35, .2, .6), (1.35, .2, .6)):
        z = 17.8
        while z < 46: h = min(R(8, 12), 46 - z); h = 46 - z if 46 - z - h < 3 else h; g.lathe(((r, z + .03), (r, z + h - .03)), 7, at=(x, y)); z += h
    g.hexa([(x, y, z) for z, k in ((46, .7), (48.2, 1.2)) for x, y in ((-1.9 * k, -1.2 * k), (1.9 * k, -1.2 * k), (1.9 * k, 2), (-1.9 * k, 2))]); return g
RISE = 24; RAD = (NAVE ** 2 + RISE ** 2) / (2 * NAVE); CROWN = math.acos((RAD - NAVE) / RAD)
def over(t): return RAD * math.cos(t * CROWN) - (RAD - NAVE), 48 + RAD * math.sin(t * CROWN) # t 0 at the wall, 1 at the crown: distance from the middle, height
def vault_bay(torn): # one bay of the stone ceiling, both halves. Along y from 0 to BAY
    g = Pile(); n = 9
    for sd in (-1, 1):
        for i in range(n):
            (x0, z0), (x1, z1) = over(i / n), over((i + 1) / n); m = 4; cut = [0] + [BAY * (k + (.5 if i % 2 else 0) + R(-.15, .15)) / m for k in range(1, m)] + [BAY]; d = V((x1 - x0, z1 - z0)).normalized(); u = V((d.y, -d.x)) * -1
            for a, b in zip(cut, cut[1:]):
                if torn and (a + b) / 2 > BAY * (1.05 - .85 * (i / n) ** .7 + R(-.12, .12)): continue
                o = R(-.2, .2); P = [(x0, z0), (x1, z1)]; inn = [(x + u.x * o, z + u.y * o) for x, z in P]; ex = [(x - u.x * 1.6, z - u.y * 1.6) for x, z in P]; e = .05
                g.hexa([(sd * x, y, z) for x, z in (inn[0], inn[1], ex[1], ex[0]) for y in (a + e,)] + [(sd * x, y, z) for x, z in (inn[0], inn[1], ex[1], ex[0]) for y in (b - e,)])
    return g
def rib(end): # the arch between two bays, half of it
    g = Pile(); n = 11
    for i in range(round(n * end)):
        (x0, z0), (x1, z1) = over(i / n), over((i + 1) / n - .004); d = V((x1 - x0, z1 - z0)).normalized(); u = V((d.y, -d.x)) * -1
        for w, a, b in ((1.3, 0, 1.3), (.65, 1.2, 2.2)): g.hexa([(x + u.x * q, y, z + u.y * q) for y in (-w, w) for (x, z), q in (((x0, z0), a), ((x1, z1), a), ((x1, z1), b), ((x0, z0), b))])
    return g
def aisle(whole): # the outer wall with blind arches, or what is left of it
    g = Wall(); a = Arch(4.6, 13, 7.2, 1.3)
    if whole:
        a.stones(g, 0, 0, 3, 5); a.jamb(g, 0, 0, 3, 1.4); g.rows(-H, H, .1, 0, 31, lambda z: a.reach(z + 1, .8), lo=1.8, hi=2.5); g.rows(-4.7, 4.7, 2.4, 1, 20, w=3.4); g.block(-5.6, 5.6, -.5, 3, -.3, 1.4)
        for i in range(4): x = -H + BAY * i / 4; g.block(x + .03, x + BAY / 4 - .03, -.8, 2, 31, 32.4, .07)
    else:
        torn_rows(g, -H, H, .1, 0, 25, lambda z: (-H + max(0, z - 7) * .75 + 1.4 * math.sin(z * .9), H - max(0, z - 13) * .5), 3.6)
        for k in range(26):
            d = R(0, 1) ** 1.2; x = R(-8, 3) * (1 - d * .2); w = R(.6, 1.5) * (1 - d * .3); top = max(.2, (1 - d) * 5.5 * (1 - abs(x + 4) / 10)); an = R(0, 3); c, s_ = math.cos(an), math.sin(an); tx, ty = R(-.3, .3), R(-.3, .3)
            g.hexa([(x + c * p * w - s_ * q * w * .7, 1 - d * 11 + s_ * p * w + c * q * w * .7, max(-.3, top - w) + zz * w * 1.1 + p * tx * w + q * ty * w) for zz in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    for sd in (-1, 1): x = sd * H; z1 = 31 if whole else (9 if sd < 0 else 18); a_, b_ = sorted((x, x - sd * 1.5)); g.block(a_, b_, -1.3, 2, 1.6, z1, .05); g.block(a_ - .2, b_ + .2, -1.7, 2, -.4, 1.6, .05)
    return g
def aisle_roof(): # rafters and boards over the aisle, x from the nave wall (0) out to 21, one bay along y. Some have fallen
    g = Pile()
    for k in range(4): y = 2 + k * 4.4; g.hexa([(x, y + s_ * .45, z + dz) for dz in (0, 1.1) for x, z, s_ in ((0, 34.5, -1), (21, 30.5, -1), (21, 30.5, 1), (0, 34.5, 1))])
    for k in range(11):
        x0 = k * 1.9 + .05; gone = random.random() < .2; y0, y1 = (0, BAY) if not gone else (0, R(5, 12)); z = lambda x: 35.7 - x * 4 / 21; g.hexa([(x, y, z(x) + dz + R(-.06, .06)) for dz in (0, .35) for x, y in ((x0, y0), (x0 + 1.8, y0), (x0 + 1.8, y1), (x0, y1))])
    return g
def door_wall(): # the wall you come in by, seen when you look back
    g = Wall(); big = Arch(7.5, 18, 12, 2.6); big.stones(g, 0, 0, 5, 7); big.jamb(g, 0, 0, 5, 0); g.rows(-NAVE - 2, NAVE + 2, .1, 0, 74, lambda z: big.reach(z + 1.3, 1.6), 5, 0, 2.4, 3)
    for sd in (-1, 1): a, b = sorted((sd * (NAVE + 2), sd * SIDE)); g.rows(a, b, .1, 0, 34, w=5, lo=2.6, hi=3.8)
    for i in range(6): x = -NAVE + 2 * NAVE * i / 6; g.block(x + .03, x + NAVE / 3 - .03, -1.1, 2, 34.4, 36, .07)
    corner(g, (62, 32)); return g
def corner(g, heights): # closes the gap between an end wall and the first bay
    for sd in (-1, 1):
        for x0, x1, top in zip((NAVE - .2, SIDE - 5), (NAVE + 4.2, SIDE + 1.5), heights):
            z = -.4
            while z < top: h = R(2.4, 3.4); a, b = sorted((sd * x0, sd * x1)); g.block(a, b, -4.3, .2, z, z + h - .04, .1); z += h
def end_wall(): # the far wall, torn open from the floor to the sky, what came down lies on both sides of the gap
    g = Pile(); z, l, r = -.5, -11, 12
    while z < 62:
        h = R(2.2, 3.2); l -= R(-.5, 1) if z < 26 else R(.1, 1.5); r += R(-.5, .9) if z < 34 else R(.2, 1.9); o = 46 if z < 30 else 24
        for a, b in ((-o, l), (r, o)):
            bite = random.choice((-4.2, -2, 0, 0, 1.2, 2.6)) if z > 6 else 0 # one row in two is torn back or hangs over
            a, b = (a, b + bite) if b == l else (a - bite, b)
            if b - a > 1.5: g.course(a, b, 0, 5, z, z + h, random.choice((3.4, 5.2, 6.6)))
            if z > 12 and random.random() < .55: # a loose block left lying on the edge
                x, w, t = (b - 1.5 if b == l else a + 1.5), R(1.2, 2), R(.1, .3) * random.choice((-1, 1)); g.hexa([(x + p * w - t * q * 1.4, 2.4 + y, z + h + 1 + t * p * w + q * .95) for q in (-1, 1) for p, y in ((-1, -1.7), (1, -1.4), (1, 1.6), (-1, 1.3))])
        z += h
    corner(g, (38, 24))
    for sd, x0, n in ((-1, -11, 34), (1, 12, 26)):
        for k in range(n):
            d = R(0, 1) ** 1.2; x = x0 + sd * R(-1.5, 10) * (1 - d * .2); y = 2 - d * 13; w = R(.8, 2) * (1 - d * .35); top = max(.3, (1 - d) * 8 * min(1, abs(x - x0 + sd * 2) / 7)); a = R(0, 3); c, s_ = math.cos(a), math.sin(a); tx, ty = R(-.3, .3), R(-.3, .3)
            g.hexa([(x + c * p * w - s_ * q * w * .7, y + s_ * p * w + c * q * w * .7, max(-.4, top - w * 1.1) + zz * w * 1.1 + p * tx * w + q * ty * w) for zz in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return g
def ground(w, l): # cracked flags on packed earth, more earth than stone along the sides
    g = Pile(); n, m = 16, 4; g.v += [(-w / 2 + w * i / n, l * j / m, -.11 + .05 * math.sin(i * 1.7 + j)) for i in range(n + 1) for j in range(m + 1)]; g.f += [(a, a + m + 1, a + m + 2, a + 1) for i in range(n) for j in range(m) for a in (i * (m + 1) + j,)]; g.plain = set(range(len(g.v))); y = 0
    while y < l - .5:
        d = R(3.2, 4.6); d = d if l - y - d > 2 else l - y; k = round(w / R(4.2, 5)); cut = [-w / 2] + [-w / 2 + w * (i + R(-.24, .24)) / k for i in range(1, k)] + [w / 2]
        for a, b in zip(cut, cut[1:]):
            if random.random() < .06 + .5 * (abs(a + b) / w) ** 4: continue
            e = lambda: .05 + R(0, .16); g.flag((a + e(), y + e()), (b - e(), y + e()), (b - e(), y + d - e()), (a + e(), y + d - e()), R(-.1, -.03) if random.random() < .14 else R(-.05, .05), .03 if random.random() < .2 else .01)
        y += d
    return g
def steps(): # four broad broken steps up to the gap, along +Y
    g = Pile()
    for i in range(4):
        x = -13.5
        while x < 13: w = R(4, 7); b = min(13.5, x + w); g.block(x + .05, b - .05, 1 + i * 4.4 + R(-.35, .35), 24, i - .9, i + 1 + R(-.06, .05), .1) if random.random() > .07 or i == 3 else None; x = b
    return g
def throne(): # a seat for somebody three times our size, split from the crown down. It looks at -Y
    g = Pile()
    for i, r in enumerate((11, 9.2, 7.6)):
        for k in range(7): a, b = PI + PI * k / 7 + .01, PI + PI * (k + 1) / 7 - .01; g.hexa([(q * math.cos(u), 1 + q * math.sin(u) * .9, z) for z in (i * 1.1 - .4, i * 1.1 + 1.08) for q, u in ((.5, a), (r + R(-.2, .2), a), (r, b), (.5, b))])
        g.block(-r, r, .8, 6.5, i * 1.1 - .4, i * 1.1 + 1.08)
    b = 3.3
    for sd in (-1, 1):
        lean = -.9 if sd < 0 else .25; w = lambda x, z: sd * x + lean * (z / 20) ** 2 * (1 if sd < 0 else 1) * 3.2
        for y0, y1, z0, z1, x0, x1 in ((-3, 3.4, 0, 4, .12, 4.6), (-3.6, 3.4, 0, 6.6, 3.6, 5.4), (-4, -2.6, 6.6, 7.8, 3.4, 5.6), (-3.6, 3, 6.6, 7.5, 3.6, 5.4)): g.block(*sorted((sd * x0, sd * x1)), y0, y1, b + z0, b + z1, .08)
        z = 4
        while z < 19 - (4 if sd < 0 else 0): # the back, course by course, each half going its own way
            h = R(2.2, 3.2); x1 = 5.2 if z < 13 else 5.2 - (z - 13) * .55; g.hexa([(w(x, zz), y, b + zz) for zz in (z, z + h - .05) for x, y in ((.15 + R(0, .25), 2.6), (x1, 2.6), (x1, 5.2), (.15, 5.2))]); z += h
        for z0, z1, k0, k1 in ((4, 14, .8, .8), (14, 17.5, 1.1, 1), (17.5, 22 if sd > 0 else 19.5, .9, .15)): g.hexa([(w(5.2, zz) + x * k, 3.9 + y * k, b + zz) for zz, k in ((z0, k0), (z1, k1)) for x, y in ((-1, -1.5), (1, -1.5), (1, 1.5), (-1, 1.5))])
    for x, y, a, w_ in ((-7.6, -7.5, .4, 1.5), (-5, -9.6, 1.3, 1), (-9.8, -4, 2.2, 1.2)): c, s_ = math.cos(a), math.sin(a); g.hexa([(x + c * p * w_ - s_ * q * w_ * 1.5, y + s_ * p * w_ + c * q * w_ * 1.5, max(0, 1.4 - math.hypot(x, y) * .12) + zz * w_ + p * .2) for zz in (0, 1) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    return g
def grip(): # roots that hold the throne
    g = Wood()
    for P, r in (((( -10, 12, -.6), (-7, 8.4, 7), (-5, 6.4, 15), (-2.4, 4.6, 19.5), (-.8, 2.2, 16), (-1.6, 1.9, 10), (-2, -1.6, 8.3), (-2.8, -4.5, 5), (-3.4, -7, 1.6), (-6.5, -14, -.3)), 1.7), (((3, 11, -.6), (6.6, 7, 7), (7.6, 2.6, 11.6), (6.4, -1.4, 11.4), (6.6, -5, 7), (7.4, -8, 1.8), (12, -13, -.3)), 1.3), (((-5, 6.4, 15), (-7.4, 3, 12), (-7, -2, 8.5), (-8, -6, 2.4), (-14, -9, -.3)), .95), (((-2.4, 4.6, 19.5), (1.4, 6.2, 21), (5, 6.4, 16), (8, 7.6, 6), (11, 10, -.5)), 1), (((-.8, 2.2, 16), (1.8, 2, 11.6), (2.6, .6, 8.2), (3.1, -4.6, 7), (3.3, -5, 3), (2.6, -12, -.2)), .7), (((-6.5, -14, .2), (-10, -17, .2), (-12, -22, -.2)), .6), (((7.4, -8, 1.8), (5, -13, .2), (6, -19, -.2)), .6)): g.tube(bend(P), r, r * .3, 7)
    return g
leaves = Leaves()
def tree(): # leans in through the gap from the right, bare below and dark above
    g = Wood()
    def limb(p, d, l, r, deep):
        P = [p]
        for i in range(5): d = (d + V((R(-.3, .3), R(-.3, .3), R(-.16, .2)))).normalized(); P.append(P[-1] + d * l / 5)
        g.tube(P, r, r * .4, 6 if deep < 2 else 4)
        if deep < 3:
            for _ in range(3): q = P[random.randrange(2, 6)]; limb(q, (d + V((R(-1, 1), R(-1, 1), R(-.4, .4)))).normalized(), l * R(.5, .7), r * .42, deep + 1)
        else:
            for _ in range(13): leaves.kite(P[-1] + V((random.gauss(0, 1.5), random.gauss(0, 1.5), random.gauss(0, .8))), (R(-.6, .6), R(-.6, .6), 1), R(.9, 1.6), R(0, 6.3), .42)
    T = [V(p) for p in ((19, 9, -1), (18, 6, 7), (15.5, 2, 15), (14.5, -3, 23), (10, -8, 30), (4, -13, 35))]; g.tube(bend(T, 2), 2.3, .7, 8)
    for p, d, l, r in ((T[3], (.3, -.5, .8), 16, .9), (T[4], (-.9, .1, .4), 17, .8), (T[5], (-.6, -.8, .1), 14, .6), (T[5], (-.9, .2, .1), 14, .6), (T[3], (-.5, .6, .5), 14, .8)): limb(p, V(d).normalized(), l, r, 1)
    for a in range(5): u = a * 1.25; g.tube([V((19, 9, 1.5)), V((19 + math.cos(u) * 3, 8 + math.sin(u) * 3, .6)), V((19 + math.cos(u) * 8, 7 + math.sin(u) * 8, .1)), V((19 + math.cos(u + .4) * 13, 6 + math.sin(u + .4) * 12, -.2))], 1, .15, 6)
    return g
def bench():
    g = Pile(); g.block(-3.6, 3.6, -1, 1, 1.9, 2.6, .1); [g.block(sd * 2.5 - .5, sd * 2.5 + .5, -.8, .8, -.2, 1.9, .08) for sd in (-1, 1)]; return g
def fallen_column(): # five drums of a column that came down, lying along x: worn round edges, one split open, chips beside them
    g = Pile(); x = -9
    for k in range(5):
        h = R(3, 4.4); q = Pile(); q.lathe(((1.75, 0), (2.1, .3), (2.1, h * .5 - .07), (1.98, h * .5), (2.1, h * .5 + .07), (2.1, h - .3), (1.75, h)), 12, fold=(lambda z, u: 1 - .22 * max(0, math.cos(u - 1) - .55) * (z > h * .4)) if k == 2 else lambda z, u: 1); a, sink = R(-.12, .12), .25; i = len(g.v); oy, c, s_ = R(-.7, .7), math.cos(a), math.sin(a)
        g.v += [(x + c * z - s_ * py, oy + s_ * z + c * py, px + 2.1 - sink) for px, py, z in q.v]; g.f += [tuple(i + j for j in f) for f in q.f]; x += h + R(.15, 1.1)
    for _ in range(9): u, w, r = R(-9, 9), random.choice((-1, 1)) * R(2.4, 4), R(.3, .8); g.block(u - r, u + r, w - r * .7, w + r * .7, -.15, r * .9, .2)
    return g
def drum(c, n, k): # pale where it broke and on top, moss where the rain lies
    random.seed(k); b = mix(mix(lin("a3a49d"), lin("7b7f7d"), R(0, .8)), lin("b4b2a6"), min(.7, abs(n.x) * .9))
    return mix(b, lin("4f5f2c"), .75) if n.z > .45 and math.sin(c.x * .9) + math.sin(c.x * 2.3 + c.y * 2) > -.2 else b
def carpet(): # worn through, running from the door to the steps
    g = Pile(); n = 26; L = 64; e = [(-5 + R(-.1, .9) * (1 + i / n), 5 - R(-.1, .9) * (1 + i / n)) for i in range(n + 1)]
    for i in range(n):
        if i in (11, 18, 19): continue
        for a, b in ((0, .5), (.5, 1)):
            if (i, a) in ((6, .5), (14, 0), (22, .5)): continue
            k = len(g.v); g.v += [(e[j][0] + (e[j][1] - e[j][0]) * u, L * j / n, .14 + .05 * math.sin(j * 2 + u * 3)) for j in (i, i + 1) for u in (a, b)]; g.f.append((k, k + 1, k + 3, k + 2))
    return g
def red(c, n, k): return mix(lin("5a1819"), lin("241012"), min(.8, max(0, .25 + .3 * math.sin(c.y * .4 + c.x) + abs(c.x) * .05)))
def rafters(c, n, k): random.seed(k); return mix(lin("382d24"), lin("181412"), R(.1, .6))
def old(c, n, k): random.seed(k); return mix(mix(lin("6a6d70"), lin("42474a"), R(0, .7)), lin("2c3230"), max(0, .5 - c.z / 16))
whole, ruin = S("Arcade", arcade(True)), S("ArcadeTorn", arcade(False))
gear = [whole, ruin, S("Column", column()), S("Vault", vault_bay(False), vault), S("VaultTorn", vault_bay(True), vault), S("VaultRib", rib(1), vault), S("RibStub", rib(.36), vault), S("Aisle", aisle(True)), S("AisleTorn", aisle(False)), S("AisleRoof", aisle_roof(), rafters), S("DoorWall", door_wall()), S("EndWall", end_wall()), S("NaveFloor", ground(92, 19), flag), S("BrokenSteps", steps(), flag), S("Throne", throne(), old), S("Grip", grip(), wood), S("Tree", tree(), wood), S("Bench", bench()), S("FallenColumn", fallen_column(), drum), S("LongCarpet", carpet(), red)]
gear.append(S("TreeLeaves", leaves, leafy))
for o in gear:
    if o.name in ("Aisle", "DoorWall"): cull(o, lambda c, n: n.y > .7)
    if o.name in ("Vault", "VaultTorn"): cull(o, lambda c, n: n.z > .3)
WALLS, FLAGS = ("Arcade", "ArcadeTorn", "Column", "Vault", "VaultTorn", "VaultRib", "RibStub", "Aisle", "AisleTorn", "DoorWall", "EndWall", "Throne"), ("NaveFloor", "BrokenSteps", "Bench", "FallenColumn")
finish(gear, ("Arcade", "ArcadeTorn", "Aisle", "DoorWall", "NaveFloor", "LongCarpet", "TreeLeaves", "Vault", "VaultTorn"))
for o in gear: stain(o, WALLS, FLAGS, ("Arcade", "Column", "Aisle", "AisleTorn", "DoorWall", "EndWall", "Throne"))
if "bake" in args: bake(gear, os.path.join(out, "throne.glb"), .6)

# pictures: the room put together
def put(n, x, y, z=0, turn=0, k=1): c = bpy.data.objects[n].copy(); c.location, c.rotation_euler.z = (x, y, z), math.radians(turn); c.scale = (k, k, k); bpy.context.scene.collection.objects.link(c); return c
for i in range(4):
    y = 4 + BAY * i + H
    for sd in (-1, 1):
        t = 90 if sd < 0 else -90; put("ArcadeTorn" if i == 3 or i == 2 and sd > 0 else "Arcade", sd * NAVE, y, 0, t); put("AisleTorn" if (i, sd) in ((3, -1), (2, 1)) else "Aisle", sd * SIDE, y, 0, t)
        c = put("RibStub" if i > 2 else "VaultRib", 0, y - H, 0, 0 if sd > 0 else 180); c = put("Column", sd * NAVE, y - H, 0, t)
        if i < 3: c = put("AisleRoof", sd * (NAVE + 4), y - sd * H, 0, 0 if sd > 0 else 180)
    if i < 2: put("Vault", 0, y - H)
    if i == 2: put("VaultTorn", 0, y - H)
for sd in (-1, 1): put("Column", sd * NAVE, 72, 0, 90 if sd < 0 else -90)
for i in range(4): put("NaveFloor", 0, 19 * i + (19 if i % 2 else 0), 0, 180 if i % 2 else 0)
put("DoorWall", 0, 0, 0, 180); put("EndWall", 0, 76); put("BrokenSteps", 0, 64); put("LongCarpet", 0, 1); put("Throne", -15.5, 50, 0, 62, .85); put("Grip", -15.5, 50, 0, 62, .85); put("Tree", 0, 74); put("TreeLeaves", 0, 74); put("Bench", -15, 20, 0, 80, .8); put("Bench", 13, 24, 0, 96, .8); put("FallenColumn", 15, 40, 0, 62)
for o in gear: o.hide_render = True
solid("out", ((0, 130, 1), (200, 100, 6), "39422c")); solid("man", ((2, 14, 2.5), (2, 1, 5), "26305c"))
lamp("SUN", (20, 160, 90), 4, (.78, .88, 1), .06, (0, 60, 0)); lamp("POINT", (0, 96, 26), 240000, (.8, .9, 1), 8); lamp("POINT", (-34, 30, 22), 5000, (.7, .82, 1), 3); lamp("POINT", (14, 12, 3), 1500, (1, .55, .24), .4)
sc = bpy.context.scene; sc.render.engine = "CYCLES"; w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.3, .38, .46, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .5
sc.view_settings.view_transform = "Standard"; sc.view_settings.exposure = .7; sc.cycles.samples = 32; sc.cycles.use_denoising = True; sc.render.resolution_x, sc.render.resolution_y = 1100, 620
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 20
for n, loc, at in (("a", (4, 3, 7), (-2, 60, 20)), ("b", (8, 30, 6), (-16, 50, 10)), ("c", (-4, 62, 9), (4, 0, 30)), ("d", (0, 40, 6), (42, 26, 18))):
    cam.location = loc; cam.rotation_euler = (V(at) - V(loc)).to_track_quat("-Z", "Y").to_euler(); sc.render.filepath = os.path.join(out, "throne_" + n + ".png"); bpy.ops.render.render(write_still=True)
