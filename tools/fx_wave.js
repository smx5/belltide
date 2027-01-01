// bun tools/fx_wave.js <out.png>: one stretch of breaking wave, repeating along its length. Lies on its side, as a Beam reads it: down the picture is along the wave, to the right is up
const fs = require("fs"), zlib = require("zlib");
const S = 512, img = Buffer.alloc((S * 4 + 1) * S);
const peaks = [[.08, .36, .05], [.3, .2, .04], [.5, .3, .055], [.68, .13, .035], [.86, .24, .045]]; // where, how high, how wide
const wrap = d => d - Math.round(d), mix = (a, b, k) => a.map((v, i) => v + (b[i] - v) * k), cl = v => Math.max(0, Math.min(1, v));
const peak = v => peaks.reduce((s, [p, h, w]) => s + h * Math.exp(-(Math.abs(wrap(v - p) / w) ** 1.5)), 0);
const wave = (v, l) => l.reduce((s, [f, a, p]) => s + a * Math.sin(2 * Math.PI * (f * v + p)), 0);
const top = v => .6 + peak(v) + wave(v, [[13, .012, .2], [29, .008, .6]]);
const streak = v => wave(v, [[11, .4, .1], [23, .35, .5], [41, .3, .8]]);
for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) {
	const h = x / S, v = y / S - .07 * h ** 3, under = top(v) - h, i = y * (S * 4 + 1) + 1 + x * 4;
	const line = streak(v + .01 * Math.sin(h * 9)), tone = Math.floor(cl(h * 1.05 + line * .22) * 5) / 4;
	let c = mix([10, 52, 66], [52, 142, 152], tone);
	if (line > .62 && h > .18 && h < .8) c = mix(c, [150, 206, 204], .5);
	if (under < .018 + .22 * peak(v) * cl((h - .62) * 5) * (1 + .5 * line)) c = [222, 240, 236];
	c.forEach((q, k) => img[i + k] = q);
	img[i + 3] = 255 * cl(under * S / 2) * cl(h * 14);
}
const T = Array.from({ length: 256 }, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0 });
const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), o = Buffer.alloc(b.length + 8); let c = 0xffffffff; for (const q of b) c = T[(c ^ q) & 255] ^ (c >>> 8); o.writeUInt32BE(d.length); b.copy(o, 4); o.writeUInt32BE((c ^ 0xffffffff) >>> 0, b.length + 4); return o };
const head = Buffer.alloc(13); head.writeUInt32BE(S); head.writeUInt32BE(S, 4); head[8] = 8; head[9] = 6;
fs.writeFileSync(process.argv[2], Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk("IHDR", head), chunk("IDAT", zlib.deflateSync(img)), chunk("IEND", Buffer.alloc(0))]));
