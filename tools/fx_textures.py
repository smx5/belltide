# Our own effect pictures. Run with Blender's python: python tools/fx_textures.py <out folder>
# streak: a soft line for sword ribbons. contact: the hard flash where steel meets. dust: 4x4 frames of a puff that thins out.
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
a = np.clip(1 - np.abs(v), 0, 1) ** 1.6 * (.55 + .45 * line); png("streak", rgba(np.ones((64, 256)), np.repeat(a[:, None], 256, 1)))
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
def over(a): return a[..., :3] * a[..., 3:] + .13 * (1 - a[..., 3:])
def load(f): return f
m = over(sheet[::2, ::2]); k = np.full((512, 1024, 3), .13); k[:, :512] = m; k[40:296, 640:896] = over(rgba(np.ones((n, n)), a)); s = np.repeat((np.clip(1 - np.abs(v), 0, 1) ** 1.6 * (.55 + .45 * line))[:, None], 256, 1); k[360:424, 640:896] = over(rgba(np.ones((64, 256)), s))
png("preview", np.dstack([k, np.ones((512, 1024))]))
