# Our own effect pictures. Run with Blender's python: python tools/fx_textures.py <out folder>
# streak: a soft line for sword ribbons. contact: the hard flash where steel meets. dust: 4x4 frames of a puff that thins out. crack: the ground split by a weight. veil: the edge of the night, mist that stands up and tears at the top, repeats sideways.
# A Beam runs down the picture, from its top edge to its bottom edge: streak and veil are turned for that.
import numpy as np, zlib, struct, sys, os
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
def png(name, a):
    a = (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8); h, w = a.shape[:2]
    raw = b"".join(b"\0" + a[y].tobytes() for y in range(h)); c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(os.path.join(out, name + ".png"), "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + c(b"IDAT", zlib.compress(raw, 9)) + c(b"IEND", b""))
rng = np.random.default_rng(5)
def noise(n, cells):
    g = rng.random((cells + 1, cells + 1)); t = np.linspace(0, cells, n, endpoint=False); i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f)
    a = g[i][:, i] * (1 - f)[None, :] + g[i][:, i + 1] * f[None, :]; b = g[i + 1][:, i] * (1 - f)[None, :] + g[i + 1][:, i + 1] * f[None, :]
    return a * (1 - f)[:, None] + b * f[:, None]
def fbm(n, c=4, o=4): s = sum(noise(n, c * 2 ** k) * .5 ** k for k in range(o)); return s / sum(.5 ** k for k in range(o))
rgba = lambda l, a: np.dstack([l, l, l, a])
# streak: thin scratches along it, soft at both sides
v = np.linspace(-1, 1, 64); line = np.interp(np.arange(64), np.arange(0, 64, 4), rng.random(16))
a = np.clip(1 - np.abs(v), 0, 1) ** 1.6 * (.55 + .45 * line); png("streak", np.rot90(rgba(np.ones((64, 256)), np.repeat(a[:, None], 256, 1))))
# contact: a hot middle and uneven hard rays
n = 256; y, x = np.mgrid[-1:1:n * 1j, -1:1:n * 1j]; r = np.hypot(x, y) + 1e-6; th = np.arctan2(y, x); a = np.clip(1.25 - r / .17, 0, 1)
for ang, L, w in ((.2, .98, .05), (3.3, .9, .045), (1.45, .62, .04), (4.9, .55, .04), (.85, .42, .03), (2.35, .5, .03), (4.05, .36, .03), (5.7, .46, .03)):
    d = np.cos(th - ang) * r; p = np.abs(np.sin(th - ang) * r); a = np.maximum(a, np.clip((1 - d / L) * (d > 0), 0, 1) ** .6 * np.clip(1.5 - p / (w * np.clip(1 - d / L, .02, 1)), 0, 1))
png("contact", rgba(np.ones((n, n)), a))
# dust: lumps lit from above, eaten away from the edges
c = 256; sheet = np.zeros((1024, 1024, 4)); y, x = np.mgrid[-1:1:c * 1j, -1:1:c * 1j]; base, fine = fbm(c, 3, 4), fbm(c, 7, 4)
for k in range(16):
    t = k / 15; R = .42 + .42 * t ** .5; rr = np.hypot(x * .95, y + .05) / R; h = np.exp(-1.1 * rr ** 2) * 1.05 + (base - .5) * 1.7
    d = np.clip((h - .25 - .62 * t ** 1.3 * (.5 + fine)) * 1.7, 0, 1) ** 1.2; gy, gx = np.gradient(h + fine * .16); l = np.clip(.74 + gy * 9 + gx * 3, .5, 1)
    edge = np.clip((.98 - np.maximum(abs(x), abs(y))) * 12, 0, 1); i, j = divmod(k, 4); sheet[i * c:i * c + c, j * c:j * c + c] = rgba(l, d * edge * (1 - .35 * t))
png("dust", sheet)
# what it looks like on a dark ground, to judge it by eye
# crack: ground broken into plates, small in the middle, each tipped its own way, gone toward the edge
def crack(n=512, seed=11):
    r = np.random.default_rng(seed); Y, X = np.mgrid[-1:1:n * 1j, -1:1:n * 1j]; wob = fbm(n, 6, 3) - .5; wob2 = fbm(n, 6, 3) - .5
    px, py = X + wob * .12, Y + wob2 * .12; pts = [(0, 0)]
    for ring, (rad, m) in enumerate(((.13, 5), (.3, 8), (.52, 11), (.78, 14), (1.1, 18))):
        for i in range(m): q = (i + r.uniform(-.3, .3) + ring * .5) / m * 6.283; s = rad * r.uniform(.85, 1.15); pts.append((s * np.cos(q), s * np.sin(q)))
    d = np.stack([np.hypot(px - x, py - y) for x, y in pts]); o = np.sort(d, 0); cell = d.argmin(0); gap = o[1] - o[0]
    R = np.hypot(X, Y); reach = np.array([r.uniform(.45, .95) for _ in pts])[cell]; near = np.clip((reach - R) / .22, 0, 1)
    line = np.clip((.05 * np.clip(1.05 - R, 0, 1) * (.6 + wob * 1.6 + .4) - gap) / .012 + 1, 0, 1) * near
    tip = np.array([r.uniform(0, 6.283) for _ in pts])[cell]; cx = np.array(pts)[cell]; slope = ((X - cx[..., 0]) * np.cos(tip) + (Y - cx[..., 1]) * np.sin(tip)) * 3
    lit = np.clip(.3 + slope * .5, .08, .62); plate = near * np.clip(1 - R / .7, 0, 1) * .5
    a = np.maximum(line * .96, plate); g = lit * (1 - line) + .05 * line
    return np.dstack([g, g * .96, g * .92, a])
png("crack", crack())
def veil(w=1024, h=512, seed=23):
    r = np.random.default_rng(seed)
    def wave(cx, cy, squeeze=1): # repeats sideways
        g = r.random((cy + 1, cx)); u = np.linspace(0, cx, w, endpoint=False); q = np.linspace(0, cy, h, endpoint=False); i, j = u.astype(int), q.astype(int); f, e = u - i, q - j; f, e = f * f * (3 - 2 * f), (e * e * (3 - 2 * e))[:, None]
        row = lambda k: g[k][:, i] * (1 - f) + g[k][:, (i + 1) % cx] * f
        return row(j) * (1 - e) + row(j + 1) * e
    up = np.linspace(1, 0, h)[:, None]
    tongue = .5 * wave(9, 2) + .3 * wave(23, 3) + .2 * wave(61, 4); mist = .55 * wave(7, 5) + .3 * wave(17, 9) + .15 * wave(41, 20)
    top = .25 + .75 * tongue
    body = np.clip((top - up) / .42, 0, 1) ** 1.3
    a = body * (.35 + .65 * mist) * (.55 + .45 * (1 - up)) ; a *= np.clip(up / .05, 0, 1)
    rim = np.exp(-((up - top + .12) / .05) ** 2) * .35 * mist
    return np.dstack([np.clip(.62 + .5 * mist + rim, 0, 1)] * 3 + [np.clip(a * 1.25 + rim, 0, 1)])
png("veil", np.rot90(veil()))

def over(a): return a[..., :3] * a[..., 3:] + .13 * (1 - a[..., 3:])
def load(f): return f
m = over(sheet[::2, ::2]); k = np.full((512, 1024, 3), .13); k[:, :512] = m; k[40:296, 640:896] = over(rgba(np.ones((n, n)), a)); s = np.repeat((np.clip(1 - np.abs(v), 0, 1) ** 1.6 * (.55 + .45 * line))[:, None], 256, 1); k[360:424, 640:896] = over(rgba(np.ones((64, 256)), s))
png("preview", np.dstack([k, np.ones((512, 1024))]))
