-- Belltide art kit. Everything is plain Roblox parts: one flat material, one palette, chunky shapes.
-- Kit.build() refills ReplicatedStorage.Assets. Props stand on y = 0 and face +Z. Weapons point up +Y from the grip.
local RS = game:GetService("ReplicatedStorage")
local rgb, V3, CF, A = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local R = math.rad
local FLAT, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local Kit = {}

local P = {
	stone = rgb(134, 138, 152), stoneD = rgb(98, 102, 118), stoneL = rgb(170, 172, 184), dark = rgb(40, 40, 52), moss = rgb(98, 134, 88),
	wood = rgb(126, 88, 60), woodD = rgb(84, 58, 44), gold = rgb(236, 188, 96), bronze = rgb(112, 122, 92), steel = rgb(178, 184, 200), steelD = rgb(104, 108, 126),
	black = rgb(26, 26, 34), red = rgb(176, 48, 54), blue = rgb(62, 84, 132), violet = rgb(108, 78, 176), sea = rgb(96, 206, 200), cloth = rgb(222, 210, 184), glow = rgb(255, 206, 120),
}
Kit.P = P

local function B(m, size, cf, color, o)
	local p = Instance.new(o and o.wedge and "WedgePart" or o and o.corner and "CornerWedgePart" or "Part")
	if o and o.cyl then -- size given as (diameter, height, diameter)
		p.Shape = Enum.PartType.Cylinder
		size = V3(size.Y, size.X, size.Z)
		cf = cf * A(0, 0, R(90))
	elseif o and o.ball then
		p.Shape = Enum.PartType.Ball
	end
	p.Name = o and o.name or "P"
	p.Size, p.CFrame, p.Color = size, cf, color
	p.Material = if o and o.neon then NEON else FLAT
	p.Transparency = o and o.tr or 0
	p.Anchored, p.CanTouch = true, false
	p.CanCollide = not (o and o.ghost)
	p.CanQuery = p.CanCollide
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if o and o.noshadow then
		p.CastShadow = false
	end
	p.Parent = m
	return p
end
-- four-sided pyramid from corner wedges: roofs, pines, spires
local function pyramid(m, w, h, cf, color, o)
	for i = 0, 3 do
		local q = o and table.clone(o) or {}
		q.corner = true
		B(m, V3(w / 2, h, w / 2), cf * A(0, R(90 * i), 0) * CF(-w / 4, h / 2, w / 4), color, q)
	end
end
Kit.pyramid = pyramid
local function model(name)
	local m = Instance.new("Model")
	m.Name = name
	return m
end
local function mix(a, b, t)
	return a:Lerp(b, t)
end

------------------------------------------------------------------- weapons
local W = {}
local function blade(m, w, len, y0, col, edge, thick)
	thick = thick or 0.16
	B(m, V3(w, len, thick), CF(0, y0 + len / 2, 0), col)
	B(m, V3(w * 0.36, len * 0.92, thick + 0.06), CF(0, y0 + len * 0.46, 0), edge)
	-- pointed tip from two wedges
	for s = -1, 1, 2 do
		B(m, V3(thick, w * 0.9, w / 2), CF(s * w / 4, y0 + len + w * 0.45, 0) * A(0, R(-90 * s), 0), col, { wedge = true })
	end
end
function W.Sword(m) -- sheet 01: broad curved blade, brass guard, teal gem
	B(m, V3(0.28, 1.15, 0.28), CF(0, 0, 0), rgb(40, 44, 60))
	for i = -1, 1 do
		B(m, V3(0.34, 0.12, 0.34), CF(0, i * 0.32, 0), rgb(168, 144, 98))
	end
	B(m, V3(0.46, 0.36, 0.46), CF(0, -0.7, 0) * A(0, R(45), 0), rgb(168, 144, 98))
	B(m, V3(1.5, 0.3, 0.46), CF(0, 0.68, 0) * A(0, 0, R(8)), rgb(168, 144, 98))
	B(m, V3(0.3, 0.55, 0.4), CF(0.72, 0.9, 0) * A(0, 0, R(-20)), rgb(168, 144, 98))
	B(m, V3(0.44, 0.44, 0.56), CF(0, 0.7, 0) * A(0, 0, R(45)), rgb(64, 232, 206), { neon = true })
	local cf = CF(0, 0.8, 0)
	for i = 1, 5 do
		cf *= A(0, 0, R(-5)) * CF(0, 0.36, 0)
		B(m, V3(0.56 + i * 0.05, 0.8, 0.18), cf, rgb(206, 210, 220))
		B(m, V3(0.17, 0.8, 0.12), cf * CF(-0.34 - i * 0.025, 0, 0), rgb(240, 240, 236))
		cf *= CF(0, 0.34, 0)
	end
	B(m, V3(0.18, 0.95, 0.82), cf * CF(0, 0.42, 0) * A(0, R(90), 0), rgb(206, 210, 220), { wedge = true })
	return 4.7
end
function W.Scimitar(m)
	B(m, V3(0.26, 1, 0.26), CF(0, 0, 0), P.black)
	B(m, V3(1.1, 0.22, 0.4), CF(0, 0.6, 0) * A(0, 0, R(-14)), P.gold)
	local cf = CF(0, 0.7, 0)
	for i = 1, 5 do
		cf *= A(0, 0, R(-9)) * CF(0, 0.38, 0)
		B(m, V3(0.62 + (if i > 2 then 0.12 else 0), 0.84, 0.15), cf, if i % 2 == 0 then rgb(196, 200, 214) else rgb(212, 216, 228))
		B(m, V3(0.16, 0.84, 0.18), cf * CF(-0.3, 0, 0), rgb(222, 58, 92))
		cf *= CF(0, 0.36, 0)
	end
	B(m, V3(0.15, 0.7, 0.72), cf * CF(0, 0.3, 0) * A(0, R(90), 0), rgb(212, 216, 228), { wedge = true })
	return 4.5
end
function W.Greatsword(m)
	B(m, V3(0.32, 1.9, 0.32), CF(0, -0.1, 0), P.woodD)
	B(m, V3(0.6, 0.5, 0.6), CF(0, -1.2, 0) * A(0, R(45), 0), P.steelD)
	B(m, V3(2.3, 0.42, 0.55), CF(0, 1, 0), P.steelD)
	for s = -1, 1, 2 do
		B(m, V3(0.42, 0.7, 0.55), CF(s * 1.1, 1.25, 0), P.steelD)
	end
	blade(m, 1.25, 4.3, 1.2, rgb(132, 138, 158), rgb(84, 88, 108), 0.26)
	B(m, V3(0.44, 0.44, 0.62), CF(0, 1.02, 0) * A(0, 0, R(45)), P.violet, { neon = true })
	return 6.4
end
function W.Maul(m)
	B(m, V3(0.32, 4.6, 0.32), CF(0, 1, 0), P.wood)
	B(m, V3(0.44, 0.3, 0.44), CF(0, -1.3, 0), P.gold)
	B(m, V3(2.5, 1.4, 1.4), CF(0, 3.7, 0), P.steelD)
	for s = -1, 1, 2 do
		B(m, V3(0.34, 1.7, 1.7), CF(s * 1.2, 3.7, 0), P.gold)
		B(m, V3(0.3, 1.2, 1.2), CF(s * 1.5, 3.7, 0), P.stoneD)
	end
	B(m, V3(0.7, 0.7, 1.5), CF(0, 3.7, 0) * A(0, 0, R(45)), rgb(255, 150, 70), { neon = true })
	return 4.4
end
function W.Spear(m)
	B(m, V3(0.24, 7, 0.24), CF(0, 0.4, 0), rgb(66, 78, 86))
	B(m, V3(1.7, 0.26, 0.3), CF(0, 3.9, 0), P.sea)
	for i = -1, 1 do
		local h = if i == 0 then 1.5 else 1
		B(m, V3(0.24, h, 0.24), CF(i * 0.72, 3.9 + h / 2, 0), P.sea)
		for s = -1, 1, 2 do
			B(m, V3(0.2, 0.55, 0.22), CF(i * 0.72 + s * 0.11, 3.9 + h + 0.27, 0) * A(0, R(-90 * s), 0), rgb(206, 250, 244), { wedge = true })
		end
	end
	B(m, V3(0.34, 0.5, 0.34), CF(0, 3.6, 0), P.gold)
	return 5.6
end
function W.Staff(m) -- sheet 03: ring head with a hanging bell and an orb
	local brass, teal, aqua = rgb(190, 158, 100), rgb(32, 84, 88), rgb(90, 255, 232)
	B(m, V3(0.3, 5.6, 0.3), CF(0, 0.2, 0), teal)
	for _, y in { -2.4, -1.1, 1.1, 2.6 } do
		B(m, V3(0.44, 0.24, 0.44), CF(0, y, 0), brass)
	end
	B(m, V3(0.36, 0.7, 0.36), CF(0, -3, 0) * A(0, R(45), 0), brass)
	for i = 0, 7 do
		B(m, V3(0.24, 0.82, 0.3), CF(0, 3.95, 0) * A(0, 0, R(i * 45)) * CF(0.92, 0, 0), brass)
	end
	for i = 0, 2 do
		B(m, V3(0.26, 0.5, 0.26), CF(0, 3.95, 0) * A(0, 0, R(i * 90 - 90)) * CF(0, 1.25, 0) * A(0, R(45), 0), brass)
	end
	B(m, V3(0.5, 0.36, 0.5), CF(0, 3.95, 0), brass, { cyl = true })
	B(m, V3(0.78, 0.34, 0.78), CF(0, 3.65, 0), brass, { cyl = true })
	B(m, V3(0.7, 0.7, 0.7), CF(0, 5, 0), aqua, { neon = true, ball = true })
	return 5.1
end
function W.Bow(m) -- sheet 04: recurved green limbs, brass bands, lime gems
	local green, brass, lime = rgb(66, 92, 50), rgb(178, 150, 100), rgb(110, 220, 40)
	B(m, V3(0.34, 1.1, 0.4), CF(0, 0, 0), rgb(74, 58, 48))
	for s = -1, 1, 2 do
		B(m, V3(0.42, 0.16, 0.48), CF(0, 0.5 * s, 0), rgb(226, 218, 202))
		local cf = CF(0, 0.5 * s, 0)
		for i, turn in { 16, 14, 10, -34 } do
			cf *= A(R(turn * s), 0, 0) * CF(0, (if i == 4 then 0.3 else 0.42) * s, 0)
			B(m, V3(0.32 - i * 0.03, if i == 4 then 0.7 else 0.92, 0.42 - i * 0.05), cf, if i == 4 then brass else green)
			cf *= CF(0, (if i == 4 then 0.25 else 0.42) * s, 0)
		end
		B(m, V3(0.38, 0.3, 0.3), CF(0, 0.95 * s, 0.05) * A(R(45), 0, 0), lime, { neon = true })
		B(m, V3(0.04, 3, 0.04), CF(0, 1.46 * s, 1.42), rgb(240, 240, 230), { ghost = true })
	end
	return 2.9
end

function W.BellMaul(m) -- sheet 07: an upturned bell on an iron haft
	local brass, dark = rgb(158, 130, 82), rgb(44, 46, 58)
	B(m, V3(0.36, 6.4, 0.36), CF(0, 1.4, 0), dark)
	for _, y in { -1.6, 0.6, 2.8 } do
		B(m, V3(0.5, 0.3, 0.5), CF(0, y, 0), rgb(222, 212, 192))
	end
	B(m, V3(1.5, 0.5, 1.5), CF(0, 4, 0), brass, { cyl = true })
	B(m, V3(2, 1.1, 2), CF(0, 4.7, 0), brass, { cyl = true })
	B(m, V3(2.4, 0.4, 2.4), CF(0, 5.4, 0), rgb(196, 162, 100), { cyl = true })
	B(m, V3(1.8, 0.12, 1.8), CF(0, 5.6, 0), rgb(255, 150, 40), { cyl = true, neon = true })
	for i = 0, 3 do
		B(m, V3(0.4, 0.5, 0.16), CF(0, 4.7, 0) * A(0, R(i * 90), 0) * CF(0, 0, -1), rgb(255, 150, 40), { neon = true })
	end
	for i = 0, 4 do -- broken chain
		B(m, V3(0.24, 0.42, 0.12), CF(0.75, 3.6 - i * 0.36, 0) * A(0, R(i * 90), 0), dark)
	end
	return 5.8
end
function W.StormLance(m) -- sheet 07: leaf blade with a yellow heart
	local dark, brass = rgb(38, 38, 48), rgb(178, 150, 100)
	B(m, V3(0.26, 8.6, 0.26), CF(0, 0.4, 0), dark)
	for _, y in { -3.6, -1, 1.4, 4.2 } do
		B(m, V3(0.4, 0.24, 0.4), CF(0, y, 0), brass)
	end
	for s = -1, 1, 2 do
		B(m, V3(0.18, 2.4, 0.5), CF(s * 0.25, 6.2, 0) * A(0, R(-90 * s), 0), rgb(120, 122, 138), { wedge = true })
		B(m, V3(0.18, 0.8, 0.5), CF(s * 0.25, 4.6, 0) * A(0, R(-90 * s), 0) * A(math.pi, math.pi, 0), rgb(120, 122, 138), { wedge = true })
		B(m, V3(0.16, 0.9, 0.5), CF(s * 0.5, 4.5, 0) * A(0, 0, R(-35 * s)), rgb(222, 212, 192))
	end
	B(m, V3(0.4, 0.4, 0.3), CF(0, 5.1, 0) * A(0, 0, R(45)), rgb(255, 226, 40), { neon = true })
	B(m, V3(0.3, 0.6, 0.3), CF(0, -4.1, 0) * A(0, R(45), 0), brass)
	return 7.4
end

function W.Cleaver(m) -- rusty, chipped, too big for the hand
	local rust, edge = rgb(122, 98, 90), rgb(176, 160, 150)
	B(m, V3(0.26, 1.2, 0.26), CF(0, 0, 0), rgb(78, 60, 50))
	B(m, V3(0.34, 0.16, 0.34), CF(0, 0.6, 0), rgb(176, 142, 88))
	B(m, V3(0.9, 1.3, 0.16), CF(0.16, 1.36, 0), rust)
	B(m, V3(0.9, 0.5, 0.16), CF(0.16, 2.36, 0) * A(0, 0, R(9)), rust)
	B(m, V3(0.2, 1.1, 0.12), CF(0.66, 1.3, 0), edge)
	B(m, V3(0.2, 0.4, 0.12), CF(0.66, 2.3, 0), edge)
	return 2.6
end

function Kit.weapon(name)
	local m = model(name)
	local tip = W[name](m)
	local h = Instance.new("Part")
	h.Name, h.Size, h.CFrame, h.Transparency = name, V3(0.3, 0.9, 0.3), CF(), 1
	h.Anchored, h.CanCollide, h.CanQuery, h.CanTouch, h.CastShadow = true, false, false, false, false
	h:SetAttribute("Tip", tip)
	for _, p in m:GetChildren() do
		p.CanCollide, p.CanQuery, p.Massless = false, false, true
		p.Parent = h
	end
	m:Destroy()
	return h
end

------------------------------------------------------------------- props
local T = {}
local BRIGHT = P
local P = setmetatable({
	stone = rgb(96, 98, 114), stoneD = rgb(70, 72, 88), stoneL = rgb(120, 121, 136), moss = rgb(72, 88, 52), blue = rgb(46, 50, 72),
	wood = rgb(88, 64, 48), woodD = rgb(58, 42, 36), glow = rgb(255, 168, 84), gold = rgb(176, 138, 78),
}, { __index = BRIGHT })
-- stacked square skirts, each tier a cross of two slabs over a darker, narrower one
local function pine(m, tone, h)
	B(m, V3(2.4, h * 0.42, 2.4), CF(0, h * 0.21, 0), P.woodD)
	local n = 6
	for i = 0, n - 1 do
		local w = h * (0.5 - i * 0.078)
		local y = h * (0.24 + i * 0.128)
		local c = mix(tone, rgb(104, 122, 74), i * 0.055)
		local turn = A(0, R(i * 14), 0)
		B(m, V3(w * 0.66, h * 0.075, w * 0.66), CF(0, y - h * 0.055, 0) * turn, mix(tone, P.black, 0.35), { ghost = true })
		B(m, V3(w, h * 0.085, w * 0.68), CF(0, y, 0) * turn, c, { ghost = true })
		B(m, V3(w * 0.68, h * 0.085, w), CF(0, y + 0.02, 0) * turn, c, { ghost = true })
		B(m, V3(w * 0.72, h * 0.05, w * 0.72), CF(0, y + h * 0.06, 0) * turn, mix(c, rgb(120, 136, 84), 0.16), { ghost = true })
	end
	B(m, V3(h * 0.085, h * 0.11, h * 0.085), CF(0, h * 0.985, 0), mix(tone, rgb(120, 136, 84), 0.4), { ghost = true })
end
function T.PineA(m) pine(m, rgb(38, 58, 44), 30) end
function T.PineB(m) pine(m, rgb(46, 66, 46), 36) end
function T.PineC(m) pine(m, rgb(32, 50, 42), 25) end
local function leafy(m, cols, h, seed)
	local r = Random.new(seed)
	B(m, V3(2.4, h * 0.5, 2.4), CF(0, h * 0.25, 0) * A(0, R(20), R(3)), P.wood)
	B(m, V3(1.4, h * 0.3, 1.4), CF(h * 0.1, h * 0.5, 0) * A(0, 0, R(-38)), P.wood, { ghost = true })
	B(m, V3(1.3, h * 0.26, 1.3), CF(-h * 0.09, h * 0.48, h * 0.04) * A(R(16), 0, R(36)), P.wood, { ghost = true })
	for i, d in { { 0, 0.78, 0, 0.42 }, { 0.24, 0.64, 0.06, 0.32 }, { -0.23, 0.62, 0.08, 0.34 }, { 0.04, 0.62, -0.24, 0.32 }, { -0.03, 0.6, 0.25, 0.3 }, { 0.1, 0.94, 0.03, 0.26 } } do
		local s = h * d[4]
		B(m, V3(s, s * 0.72, s), CF(d[1] * h, d[2] * h, d[3] * h) * A(R(r:NextNumber(-9, 9)), R(r:NextNumber(0, 90)), R(r:NextNumber(-9, 9))), cols[(i - 1) % #cols + 1], { ghost = true })
	end
end
function T.GoldA(m) leafy(m, { rgb(226, 156, 48), rgb(204, 126, 38), rgb(240, 178, 66) }, 24, 1) end
function T.GoldB(m) leafy(m, { rgb(210, 120, 40), rgb(184, 94, 36), rgb(230, 150, 52) }, 28, 2) end
function T.GreatTree(m) -- the landmark everyone can see from anywhere
	for i = 0, 5 do
		local a = R(i * 60)
		B(m, V3(7, 26, 7), CF(math.cos(a) * 9, 7, math.sin(a) * 9) * A(0, -a, 0) * A(0, 0, R(32)), rgb(214, 170, 98))
	end
	B(m, V3(15, 74, 15), CF(0, 37, 0), rgb(226, 184, 108))
	B(m, V3(13, 60, 13), CF(0, 40, 0) * A(0, R(45), 0), rgb(238, 198, 122))
	local r = Random.new(5)
	for i = 0, 6 do
		local a = R(i * 51.4)
		B(m, V3(5, 44, 5), CF(math.cos(a) * 16, 82, math.sin(a) * 16) * A(0, -a, 0) * A(0, 0, R(-48)), rgb(226, 184, 108), { ghost = true })
		local s = r:NextNumber(30, 40)
		B(m, V3(s, s * 0.55, s), CF(math.cos(a) * 34, 98 + (i % 2) * 7, math.sin(a) * 34) * A(R(r:NextNumber(-6, 6)), R(r:NextNumber(0, 90)), 0), if i % 2 == 0 then rgb(255, 204, 96) else rgb(255, 184, 74), { ghost = true })
	end
	for i, d in { { 0, 116, 0, 46 }, { 12, 134, 6, 30 }, { -13, 130, -8, 32 }, { 3, 146, -3, 22 } } do
		B(m, V3(d[4], d[4] * 0.55, d[4]), CF(d[1], d[2], d[3]) * A(0, R(i * 27), R(4)), if i % 2 == 0 then rgb(255, 222, 138) else rgb(255, 210, 110), { ghost = true, neon = i == 4 })
	end
end
function T.DeadTree(m)
	local c = rgb(82, 70, 78)
	B(m, V3(2, 11, 2), CF(0, 5.5, 0) * A(0, 0, R(5)), c)
	B(m, V3(1.5, 9, 1.5), CF(-1.6, 14, 0.4) * A(R(6), 0, R(18)), c)
	for i, d in { { 2.8, 13, 0, -52, 9 }, { -5, 18, 0, 50, 8 }, { 0.4, 16, 2.6, 0, 7 }, { -3.4, 21, 0, -18, 7 }, { 5.6, 17.4, 0, -14, 5 } } do
		B(m, V3(0.9, d[5], 0.9), CF(d[1], d[2], d[3]) * A(if i == 3 then R(46) else 0, 0, R(d[4])), mix(c, P.black, 0.12 * (i % 3)), { ghost = true })
	end
end
local function rock(m, seed, moss)
	local r = Random.new(seed)
	for i, d in { { 0, 2.6, 0, 7 }, { 3.4, 1.8, 1.4, 5 }, { -3, 1.6, -1.2, 5.4 }, { 0.8, 4.6, -0.6, 4.4 } } do
		B(m, V3(d[4], d[4] * 0.8, d[4] * 0.9), CF(d[1], d[2], d[3]) * A(R(r:NextNumber(-20, 20)), R(r:NextNumber(0, 90)), R(r:NextNumber(-20, 20))), mix(P.stoneD, P.stone, r:NextNumber(0, 0.9)))
	end
	if moss then
		B(m, V3(4, 0.7, 3.6), CF(0.8, 6.5, -0.6) * A(R(8), R(24), R(-6)), P.moss, { ghost = true })
	end
end
function T.RockA(m) rock(m, 1, true) end
function T.RockB(m) rock(m, 2) end
function T.RockC(m) rock(m, 6, true) end

local function bricks(m, w, h, cf, r, n)
	for i = 1, n do
		local x, y = r:NextNumber(-w / 2 + 1.6, w / 2 - 1.6), math.floor(r:NextNumber(1, h - 1) / 1.6) * 1.6 + 0.8
		B(m, V3(2.6, 1.2, 0.3), cf * CF(x, y, 0), if i % 3 == 0 then P.stoneL else P.stoneD, { ghost = true, noshadow = true })
	end
end
function T.Wall(m)
	local r = Random.new(3)
	B(m, V3(20, 15, 4), CF(0, 7.5, 0), P.stone)
	B(m, V3(21, 2, 5), CF(0, 1, 0), P.stoneD)
	B(m, V3(21, 1.2, 5.4), CF(0, 15.2, 0), P.stoneD)
	for i = -2, 2 do
		B(m, V3(2.4, 2.6, 4.6), CF(i * 4.4, 17, 0), P.stone)
	end
	bricks(m, 20, 14, CF(0, 0, 2.05), r, 8) bricks(m, 20, 14, CF(0, 0, -2.05), r, 8)
end
function T.WallBroken(m)
	local r = Random.new(9)
	B(m, V3(8, 14, 4), CF(-6, 7, 0), P.stone)
	B(m, V3(7, 8, 4), CF(1, 4, 0), P.stone)
	B(m, V3(6, 4, 4), CF(7, 2, 0), P.stone)
	B(m, V3(4, 3, 7), CF(6.8, 9.5, 0) * CF(-7.5, 0, 0) * A(0, R(-90), 0), P.stone, { wedge = true })
	B(m, V3(21, 1.6, 5), CF(0, 0.8, 0), P.stoneD)
	bricks(m, 8, 13, CF(-6, 0, 2.05), r, 4)
	B(m, V3(2.4, 2, 2.2), CF(9, 1, 4) * A(0.3, 0.6, 0.2), P.stoneL)
	B(m, V3(5, 0.7, 4.4), CF(-6, 14.2, 0), P.moss, { ghost = true })
end
local function cone(m, d, h, cf, col)
	pyramid(m, d, h, cf, col)
	pyramid(m, d, h * 0.98, cf * A(0, R(45), 0), mix(col, P.black, 0.14))
end
function T.Watchtower(m)
	local r = Random.new(4)
	B(m, V3(24, 5, 24), CF(0, 2.5, 0), P.stoneD, { cyl = true })
	B(m, V3(20, 34, 20), CF(0, 21, 0), P.stone, { cyl = true })
	B(m, V3(24, 3, 24), CF(0, 39, 0), P.stoneD, { cyl = true })
	for i = 0, 9 do
		local a = R(i * 36)
		B(m, V3(3, 3.6, 2), CF(math.cos(a) * 11, 42, math.sin(a) * 11) * A(0, -a + R(90), 0), P.stone)
	end
	B(m, V3(13, 10, 13), CF(0, 45, 0), P.stoneL, { cyl = true })
	cone(m, 17, 17, CF(0, 50, 0), P.blue)
	B(m, V3(0.5, 8, 0.5), CF(0, 70, 0), P.woodD)
	B(m, V3(5, 3, 0.2), CF(2.7, 72, 0), P.red, { ghost = true })
	B(m, V3(6, 9, 1.4), CF(0, 8, 9.7), P.woodD)
	B(m, V3(7.6, 1.2, 2), CF(0, 13, 9.8), P.stoneL)
	for i, y in { 20, 29 } do
		for k = 0, 3 do
			local a = R(k * 90 + i * 45)
			B(m, V3(2, 4, 0.6), A(0, a, 0) * CF(0, y, 10), P.glow, { neon = true, ghost = true })
			B(m, V3(3, 0.8, 1), A(0, a, 0) * CF(0, y + 2.4, 10), P.stoneD, { ghost = true })
		end
	end
end
local function archway(m, w, h, d, cf, col, col2)
	for s = -1, 1, 2 do
		B(m, V3(3, h, d), cf * CF(s * w / 2, h / 2, 0), col)
		B(m, V3(4, 1.4, d + 1), cf * CF(s * w / 2, 0.7, 0), col2)
		B(m, V3(3.8, 1, d + 0.8), cf * CF(s * w / 2, h, 0), col2)
	end
	local n = 7
	for i = 0, n - 1 do
		local a = R(180 * (i + 0.5) / n)
		B(m, V3(3, w / 2 * 3.1416 / n * 1.26, d), cf * CF(math.cos(a) * w / 2, h + math.sin(a) * w / 2, 0) * A(0, 0, a), if i == 3 then col2 elseif i % 2 == 0 then col else mix(col, P.stoneL, 0.5))
	end
end
function T.Arch(m)
	archway(m, 13, 10, 4, CF(), P.stone, P.stoneD)
	B(m, V3(4, 0.6, 4.4), CF(4, 17.2, 0) * A(0, 0, R(-30)), P.moss, { ghost = true })
end
local function spireTower(m, x, z, w, h, roof)
	B(m, V3(w + 2, 4, w + 2), CF(x, 2, z), P.stoneD)
	B(m, V3(w, h, w), CF(x, h / 2, z), P.stone)
	for _, y in { h * 0.45, h * 0.75, h } do
		B(m, V3(w + 1.4, 1.4, w + 1.4), CF(x, y, z), P.stoneD)
	end
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		B(m, V3(2, 7, 2), CF(x + c[1] * (w / 2 - 0.4), h + 4, z + c[2] * (w / 2 - 0.4)), P.stoneL)
		pyramid(m, 2.6, 4, CF(x + c[1] * (w / 2 - 0.4), h + 7.5, z + c[2] * (w / 2 - 0.4)), roof)
	end
	pyramid(m, w - 1, w * 1.7, CF(x, h + 0.5, z), roof)
	B(m, V3(0.6, 5, 0.6), CF(x, h + w * 1.7 + 2, z), P.gold)
	B(m, V3(2.6, 0.6, 0.6), CF(x, h + w * 1.7 + 2.6, z), P.gold)
	B(m, V3(w * 0.36, h * 0.18, 0.8), CF(x, h * 0.87, z + w / 2), P.dark)
	B(m, V3(w * 0.3, h * 0.2, 0.8), CF(x, h * 0.6, z + w / 2), P.sea, { neon = true, ghost = true })
end
function T.Cathedral(m)
	local roof = P.blue
	B(m, V3(34, 34, 46), CF(0, 17, -10), P.stone)
	B(m, V3(37, 4, 49), CF(0, 2, -10), P.stoneD)
	for s = -1, 1, 2 do
		B(m, V3(46, 20, 18), CF(s * 9, 44, -10) * A(0, R(90 * -s), 0), roof, { wedge = true })
		spireTower(m, s * 23, 12, 15, 52, roof)
		for i = 0, 3 do
			B(m, V3(4, 24, 3), CF(s * 19, 12, -28 + i * 10), P.stoneD)
			B(m, V3(0.6, 12, 4), CF(s * 17.2, 20, -23 + i * 10), P.sea, { neon = true, ghost = true })
		end
	end
	-- front gable
	B(m, V3(32, 36, 3), CF(0, 18, 14), P.stoneL)
	for s = -1, 1, 2 do
		B(m, V3(3, 18, 16), CF(s * 8, 45, 14) * A(0, R(90 * -s), 0), P.stoneL, { wedge = true })
	end
	B(m, V3(15, 1, 15), CF(0, 30, 15.6) * A(R(90), 0, 0), P.stoneD, { cyl = true })
	B(m, V3(12.4, 1.2, 12.4), CF(0, 30, 15.8) * A(R(90), 0, 0), P.sea, { cyl = true, neon = true, ghost = true })
	for i = 0, 3 do
		B(m, V3(0.7, 13, 0.8), CF(0, 30, 16.4) * A(0, 0, R(45 * i)), P.stoneD, { ghost = true })
	end
	B(m, V3(3.4, 0.9, 3.4), CF(0, 30, 16.6) * A(R(90), 0, 0), P.gold, { cyl = true })
	archway(m, 11, 10, 3, CF(0, 0, 16.4), P.stoneL, P.gold)
	B(m, V3(9, 12, 0.6), CF(0, 6, 15.6), P.woodD)
	B(m, V3(0.5, 12, 0.8), CF(0, 6, 15.7), P.gold)
	for i = 0, 2 do
		B(m, V3(24 - i * 3, 1, 4), CF(0, 0.5 + i, 24 - i * 2.6), P.stoneD)
	end
end
function T.Crypt(m)
	B(m, V3(15, 1.6, 17), CF(0, 0.8, 0), P.stoneD)
	B(m, V3(12, 11, 14), CF(0, 6.5, 0), P.stone)
	for s = -1, 1, 2 do
		B(m, V3(16, 6, 7), CF(s * 3.5, 15, 0) * A(0, R(90 * -s), 0), P.stoneD, { wedge = true })
		B(m, V3(1.8, 11, 1.8), CF(s * 5.4, 6.5, 7.4), P.stoneL)
	end
	B(m, V3(5, 8, 0.6), CF(0, 5.4, 7), P.black)
	B(m, V3(0.5, 3.4, 0.5), CF(0, 19, 7.4), P.gold)
	B(m, V3(2.2, 0.5, 0.5), CF(0, 19.6, 7.4), P.gold)
	B(m, V3(1, 1, 0.8), CF(-1, 6.6, 7.1), rgb(140, 255, 220), { neon = true, ghost = true })
	B(m, V3(1, 1, 0.8), CF(1, 6.6, 7.1), rgb(140, 255, 220), { neon = true, ghost = true })
end
function T.GraveA(m)
	B(m, V3(3.4, 0.8, 1.8), CF(0, 0.4, 0), P.stoneD)
	B(m, V3(2.6, 3.2, 0.8), CF(0, 2.2, 0), P.stoneL)
	B(m, V3(2.6, 0.8, 2.6), CF(0, 3.8, 0) * A(R(90), 0, 0), P.stoneL, { cyl = true })
	B(m, V3(0.3, 1.5, 0.9), CF(0, 3, 0.05), P.stoneD, { ghost = true })
	B(m, V3(1, 0.3, 0.9), CF(0, 3.3, 0.05), P.stoneD, { ghost = true })
end
function T.GraveB(m)
	B(m, V3(3, 0.8, 1.8), CF(0, 0.4, 0), P.stoneD)
	B(m, V3(0.9, 5, 0.9), CF(0, 3.2, 0), P.stone)
	B(m, V3(3, 0.9, 0.9), CF(0, 4.2, 0), P.stone)
end
function T.Statue(m) -- a blocky knight resting on a sword, unmistakably Roblox
	B(m, V3(9, 3, 9), CF(0, 1.5, 0), P.stoneD)
	B(m, V3(7.4, 1.6, 7.4), CF(0, 3.8, 0), P.stone)
	local c, d = P.stoneL, P.stone
	for s = -1, 1, 2 do
		B(m, V3(2.2, 6, 2.2), CF(s * 1.2, 7.6, 0), d)
		B(m, V3(2, 5, 2), CF(s * 2.6, 14, 1.2) * A(R(-42), 0, R(s * 16)), c)
		B(m, V3(2.8, 1.5, 2.8), CF(s * 3.1, 16, 0), P.stoneD)
	end
	B(m, V3(4.6, 5.6, 2.4), CF(0, 13.2, 0), c)
	B(m, V3(5, 9, 0.8), CF(0, 11.6, -1.6) * A(R(-5), 0, 0), P.stoneD)
	B(m, V3(2.8, 2.8, 2.8), CF(0, 17.6, 0.2), c)
	B(m, V3(3.3, 3.2, 2.8), CF(0, 17.9, -0.5), P.stoneD)
	B(m, V3(3.3, 1, 3.4), CF(0, 19.4, -0.1), P.stoneD)
	B(m, V3(1.1, 8, 0.5), CF(0, 8.6, 3), P.stoneD)
	B(m, V3(3.6, 0.7, 0.8), CF(0, 12.6, 3), P.gold)
	B(m, V3(0.6, 2, 0.6), CF(0, 13.8, 3), P.stoneD)
end
function T.Bell(m)
	local b, l = P.bronze, rgb(150, 158, 116)
	for i, d in { { 26, 3, 1.5 }, { 23, 4, 4.8 }, { 20, 6, 9.6 }, { 17.6, 7, 16 }, { 15, 4, 21.4 }, { 10, 2.4, 24.4 } } do
		B(m, V3(d[1], d[2], d[1]), CF(0, d[3], 0), if i == 1 or i == 4 then l else b, { cyl = true })
	end
	B(m, V3(20.6, 1, 20.6), CF(0, 12.4, 0), P.gold, { cyl = true })
	B(m, V3(18, 0.8, 18), CF(0, 19.6, 0), P.gold, { cyl = true })
	for s = -1, 1, 2 do
		B(m, V3(1.8, 6, 2.4), CF(s * 2.6, 28, 0), l)
	end
	B(m, V3(7, 1.8, 2.4), CF(0, 31, 0), l)
end
function T.Shrine(m)
	B(m, V3(8, 1, 6), CF(0, 0.5, 0), P.stoneD)
	B(m, V3(6.6, 0.8, 4.8), CF(0, 1.3, 0), P.stone)
	for s = -1, 1, 2 do
		B(m, V3(1.2, 6.4, 1.2), CF(s * 2.4, 4.8, 0), P.stoneL)
		B(m, V3(5.4, 2.2, 3.4), CF(s * 1.7, 9.2, 0) * A(0, R(90 * -s), 0), P.blue, { wedge = true })
		for k = 0, 1 do
			B(m, V3(0.4, 0.7 + k * 0.4, 0.4), CF(s * (1 + k * 0.7), 2 + k * 0.2, 1.9), P.cloth, { ghost = true })
			B(m, V3(0.22, 0.3, 0.22), CF(s * (1 + k * 0.7), 2.55 + k * 0.5, 1.9), P.glow, { neon = true, ghost = true })
		end
	end
	B(m, V3(6.4, 0.8, 1.6), CF(0, 7.9, 0), P.stoneD)
	B(m, V3(0.3, 1.2, 0.3), CF(0, 7.1, 0), P.woodD)
	B(m, V3(1.5, 1.2, 1.5), CF(0, 6, 0), P.gold, { cyl = true })
	B(m, V3(2.1, 0.6, 2.1), CF(0, 5.2, 0), P.gold, { cyl = true })
	B(m, V3(0.6, 0.6, 0.6), CF(0, 4.8, 0), P.glow, { neon = true, ball = true })
end
function T.Coffer(m)
	B(m, V3(5, 2.2, 3.4), CF(0, 1.1, 0), P.wood)
	for s = -1, 1, 2 do
		B(m, V3(0.5, 2.3, 3.6), CF(s * 1.9, 1.15, 0), P.gold)
	end
	B(m, V3(5.2, 0.4, 3.6), CF(0, 0.2, 0), P.woodD)
	local lid = model("Lid")
	B(lid, V3(5.1, 1.1, 3.5), CF(0, 2.75, 0), mix(P.wood, P.woodD, 0.35))
	B(lid, V3(5, 0.5, 2.6), CF(0, 3.5, 0), P.wood)
	for s = -1, 1, 2 do
		B(lid, V3(0.5, 1.2, 3.7), CF(s * 1.9, 2.8, 0), P.gold)
	end
	B(lid, V3(0.9, 1, 0.4), CF(0, 2.3, 1.8), P.gold)
	lid.WorldPivot = CF(0, 2.2, -1.7)
	lid.Parent = m
end
function T.Coral(m)
	for i, c in { rgb(236, 122, 124), rgb(96, 196, 192), rgb(246, 170, 120) } do
		local ox, oz = math.cos(i * 2.1) * 3.4, math.sin(i * 2.1) * 3
		B(m, V3(1.5, 9 - i, 1.5), CF(ox, (9 - i) / 2, oz) * A(0, i, R(6 * i - 10)), c)
		for k = 0, 2 do
			local a = k * 2.1 + i
			B(m, V3(1, 4.4, 1), CF(ox + math.cos(a) * 1.7, 5 + k * 1.3, oz + math.sin(a) * 1.7) * A(0, -a, 0) * A(0, 0, R(-34)), mix(c, rgb(255, 255, 255), 0.12 * k), { ghost = true })
		end
	end
end
function T.Wreck(m)
	local w, d = P.wood, P.woodD
	for i = -4, 4 do -- ribs and planks, narrowing to the bow
		local k = if i > 1 then 1 - (i - 1) * 0.24 else 1
		for s = -1, 1, 2 do
			if not (s == 1 and (i == 0 or i == -1)) then -- torn open on one side
				B(m, V3(1, 9, 6.6), CF(s * 7 * k, 5, i * 6) * A(0, R(if i > 1 then -s * 14 else 0), R(-s * 14)), if (i + s) % 2 == 0 then w else mix(w, d, 0.5))
			end
			B(m, V3(1.4, 10.5, 1), CF(s * 7.2 * k, 5.4, i * 6 + 3) * A(0, 0, R(-s * 14)), d)
		end
		B(m, V3(13 * k, 0.8, 5.8), CF(0, if i < -1 then 7.6 else 2.4, i * 6), mix(w, P.cloth, 0.16))
	end
	B(m, V3(2, 13, 2), CF(0, 6, 27) * A(R(24), 0, 0), d)
	B(m, V3(1, 1, 14), CF(0, 13.4, 34) * A(R(-24), 0, 0), d)
	B(m, V3(16, 8, 1.4), CF(0, 8, -27), w)
	B(m, V3(6, 3, 1.8), CF(0, 9, -27), P.glow, { neon = true, ghost = true })
	B(m, V3(1.6, 36, 1.6), CF(0, 19, 3) * A(0, 0, R(5)), d)
	B(m, V3(20, 1, 1), CF(-1.6, 31, 3) * A(0, 0, R(5)), d)
	B(m, V3(17, 12, 0.4), CF(-1.1, 24.6, 3.3) * A(R(4), 0, R(5)), P.cloth, { ghost = true })
	B(m, V3(5, 5, 0.5), CF(-1.1, 25, 3.5) * A(R(4), 0, R(50)), P.red, { ghost = true })
end

local P = BRIGHT
function Kit.prop(name)
	local m = model(name)
	T[name](m)
	m.WorldPivot = CF()
	return m
end

function Kit.build()
	local As = RS:FindFirstChild("Assets")
	As.Weapons:ClearAllChildren()
	As.Props:ClearAllChildren()
	for n in W do
		Kit.weapon(n).Parent = As.Weapons
	end
	for n in T do
		Kit.prop(n).Parent = As.Props
	end
end

------------------------------------------------------------------- characters: stock R15 rigs wearing part-built armour
local function weld(p, to, cf)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
	local w = Instance.new("Weld")
	p.CFrame = to.CFrame * cf
	w.Part0, w.Part1, w.C0 = to, p, cf
	w.Parent = p
	p.Parent = to.Parent
end
local FIT -- set while dressing a player: avatars come in many sizes, so each piece follows its limb
local function on(m, limb, size, cf, color, o)
	if FIT then
		local k = m[limb].Size / FIT[limb]
		k = V3(math.clamp(k.X, 0.65, 1.7), math.clamp(k.Y, 0.65, 1.7), math.clamp(k.Z, 0.65, 1.7))
		local a = (k.X + k.Y + k.Z) / 3
		size = if cf.Rotation == CFrame.identity then size * k else size * a
		cf = CF(cf.Position * k) * cf.Rotation
	end
	local p = B(nil, size, CF(), color, o)
	p.Name = o and o.name or "Trim"
	if o and o.cyl then
		cf = cf * A(0, 0, R(90))
	end
	weld(p, m[limb], cf)
	return p
end

local Helm = {}
function Helm.great(m, o) -- bucket helm, glowing slit
	on(m, "Head", V3(1.42, 1.5, 1.42), CF(0, 0.08, 0), o.metal)
	on(m, "Head", V3(1.5, 0.26, 1.5), CF(0, 0.84, 0), o.trim)
	on(m, "Head", V3(1.5, 0.22, 1.5), CF(0, -0.62, 0), o.trim)
	on(m, "Head", V3(1.2, 0.2, 0.1), CF(0, 0.2, -0.7), P.black)
	on(m, "Head", V3(0.9, 0.1, 0.12), CF(0, 0.2, -0.71), o.eye, { neon = true })
	on(m, "Head", V3(0.2, 1.3, 0.14), CF(0, 0.05, -0.74), o.trim)
	if o.plume then
		for i = 0, 3 do
			on(m, "Head", V3(0.28, 0.75 - i * 0.08, 0.5), CF(0, 1.2 - i * 0.16, -0.25 + i * 0.4) * A(R(i * 14), 0, 0), o.plume)
		end
	end
end
function Helm.moon(m, o) -- crescent crest
	Helm.great(m, o)
	for i = 0, 6 do
		local a = R(-15 + i * 35)
		local k = 1 - math.abs(i - 3) * 0.22
		on(m, "Head", V3(0.42 * k + 0.1, 0.72, 0.16), CF(0, 1.55, 0.1) * A(0, 0, a) * CF(0.95, 0, 0), o.crest, { neon = o.glow })
	end
end
function Helm.mitre(m, o)
	on(m, "Head", V3(1.4, 1.3, 1.25), CF(0, 0.12, 0.12), o.cloth)
	on(m, "Head", V3(1.5, 0.35, 1.5), CF(0, 0.6, 0), o.trim)
	for s = -1, 1, 2 do
		on(m, "Head", V3(1.4, 2, 0.6), CF(0, 1.75, 0.32 * s) * A(0, if s > 0 then 0 else math.pi, 0), o.cloth, { wedge = true })
		on(m, "Head", V3(0.2, 1.1, 0.5), CF(0.66 * s, -0.1, -0.45), o.cloth)
	end
	on(m, "Head", V3(0.24, 1.3, 0.1), CF(0, 1.35, -0.64) * A(R(12), 0, 0), o.trim)
	on(m, "Head", V3(0.7, 0.22, 0.1), CF(0, 1.4, -0.65) * A(R(12), 0, 0), o.trim)
end
function Helm.crown(m, o)
	on(m, "Head", V3(1.36, 0.4, 1.36), CF(0, 0.56, 0), o.band)
	for i = 0, 7 do
		local a = R(i * 45)
		local tall = if i % 2 == 0 then 1.5 else 0.9
		on(m, "Head", V3(0.26, tall, 0.26), A(0, a, 0) * CF(0, 0.6 + tall / 2, -0.62) * A(R(-13), 0, 0), if i % 2 == 0 then o.spike else o.spike2, { neon = o.glow and i % 2 == 0 })
	end
end
function Helm.hood(m, o)
	on(m, "Head", V3(1.42, 1.35, 1.2), CF(0, 0.12, 0.16), o.cloth)
	on(m, "Head", V3(1.46, 0.3, 1.44), CF(0, 0.7, 0), o.cloth)
	for s = -1, 1, 2 do
		on(m, "Head", V3(0.2, 1.2, 0.5), CF(0.62 * s, 0.02, -0.48), o.cloth)
	end
end

local function armor(m, o)
	local T1 = "UpperTorso"
	on(m, T1, V3(2.12, 1.5, 1.24), CF(0, 0.1, 0), o.metal)
	on(m, T1, V3(1.1, 1, 0.3), CF(0, 0.2, -0.62), o.metal2 or o.metal)
	on(m, T1, V3(2.2, 0.2, 1.32), CF(0, 0.78, 0), o.trim)
	on(m, T1, V3(2.18, 0.18, 1.3), CF(0, -0.62, 0), o.trim)
	on(m, T1, V3(0.42, 0.42, 0.2), CF(0, 0.24, -0.78) * A(0, 0, R(45)), o.gem or o.trim, { neon = o.gem ~= nil })
	for _, s in { "Left", "Right" } do
		local k = if s == "Left" then -1 else 1
		local b = o.bulk or 1
		on(m, s .. "UpperArm", V3(1.36 * b, 0.62 * b, 1.4 * b), CF(0.12 * k, 0.42, 0) * A(0, 0, R(-12 * k)), o.metal)
		on(m, s .. "UpperArm", V3(1.42 * b, 0.18, 1.46 * b), CF(0.14 * k, 0.12, 0) * A(0, 0, R(-12 * k)), o.trim)
		if o.spikes then
			on(m, s .. "UpperArm", V3(0.3, 1, 0.5), CF(0.45 * k, 1.05, 0) * A(0, R(90 * k), 0), o.trim, { wedge = true })
		end
		on(m, s .. "LowerArm", V3(1.14, 0.7, 1.14), CF(0, -0.05, 0), o.metal)
		on(m, s .. "LowerArm", V3(1.2, 0.16, 1.2), CF(0, 0.32, 0), o.trim)
		on(m, s .. "LowerLeg", V3(1.12, 0.9, 1.12), CF(0, -0.15, 0), o.metal)
		on(m, s .. "LowerLeg", V3(0.72, 0.5, 0.24), CF(0, 0.52, -0.52), o.trim)
		on(m, s .. "UpperLeg", V3(1.1, 0.8, 1.16), CF(0.06 * k, 0.28, 0) * A(0, 0, R(6 * k)), o.metal2 or o.metal)
	end
end
local function belt(m, c, g)
	on(m, "LowerTorso", V3(2.12, 0.28, 1.16), CF(0, 0.06, 0), c)
	on(m, "LowerTorso", V3(0.4, 0.4, 0.14), CF(0, 0.06, -0.6), g or P.gold)
end
local function tabard(m, c, trim)
	on(m, "LowerTorso", V3(0.95, 1.8, 0.1), CF(0, -0.9, -0.66) * A(R(4), 0, 0), c)
	on(m, "LowerTorso", V3(0.95, 0.18, 0.13), CF(0, -1.7, -0.72) * A(R(4), 0, 0), trim)
	on(m, "LowerTorso", V3(1.2, 1.7, 0.1), CF(0, -0.85, 0.64) * A(R(-4), 0, 0), c)
end
local function cape(m, c, trim, len)
	local cf = CF(0, 0.75, 0.74) * A(R(9), 0, 0) * CF(0, -len / 2, 0)
	local p = on(m, "UpperTorso", V3(2.3, len, 0.14), cf, c)
	p.Name = "Cape"
	-- a hem that swings with the cape
	local h = B(nil, V3(2.34, 0.26, 0.18), CF(), trim)
	h.Name = "Trim"
	weld(h, p, CF(0, -len / 2 + 0.13, 0))
	h.Parent = m
	on(m, "UpperTorso", V3(2.5, 0.34, 0.4), CF(0, 0.78, 0.7), trim)
end
local function robe(m, c, trim)
	for i = 0, 7 do
		local a = i * math.pi / 4
		on(m, "LowerTorso", V3(1.05, 2.25, 0.14), A(0, a, 0) * CF(0, -1.02, -(0.62 + math.abs(math.sin(a)) * 0.5)) * A(R(8), 0, 0), if i % 4 == 0 then trim else c)
	end
	on(m, "UpperTorso", V3(2.15, 0.5, 1.2), CF(0, 0.62, 0), trim)
	on(m, "UpperTorso", V3(0.5, 1.8, 0.1), CF(0, -0.1, -0.56), trim)
	for _, s in { "Left", "Right" } do
		on(m, s .. "LowerArm", V3(1.36, 0.95, 1.36), CF(0, -0.15, 0), c)
		on(m, s .. "LowerArm", V3(1.42, 0.18, 1.42), CF(0, -0.58, 0), trim)
	end
end
local function rags(m, c)
	for i = 1, 8 do
		local a = i * math.pi / 4
		on(m, "LowerTorso", V3(0.62, 1 + 0.35 * (i % 2), 0.1), A(0, a, 0) * CF(0, -0.5, -(math.abs(math.sin(a)) * 0.45 + 0.56)) * A(R(7), 0, 0), mix(c, P.black, (i % 3) * 0.12))
	end
	on(m, "UpperTorso", V3(2.06, 0.35, 1.14), CF(0, 0.66, 0), c)
	on(m, "UpperTorso", V3(0.5, 2, 1.12), CF(0.1, -0.05, 0) * A(0, 0, R(38)), c)
end
local function eyes(m, c)
	for s = -1, 1, 2 do
		on(m, "Head", V3(0.22, 0.12, 0.1), CF(0.24 * s, 0.08, -0.57) * A(0, 0, R(-14 * s)), c, { neon = true, name = "Eye" })
	end
end

function Kit.rig(name, skin, body, legs, fn)
	local m = game.Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	m.Name = name
	for _, x in m:GetDescendants() do
		if x:IsA("LuaSourceContainer") or x:IsA("BodyColors") then
			x:Destroy()
		end
	end
	for _, x in m:GetChildren() do
		if x:IsA("MeshPart") then
			local n = x.Name
			x.Material = FLAT
			x.Color = if n == "Head" or n:find("Hand") then skin elseif n:find("Leg") or n:find("Foot") then legs else body
		end
	end
	m.Head.TextureID = ""
	fn(m)
	m.PrimaryPart = m.HumanoidRootPart
	m.Parent = RS.Assets.Rigs
	return m
end

function Kit.cast()
	local gold, steel, steelD = P.gold, P.steel, P.steelD
	RS.Assets.Rigs:ClearAllChildren()
	-- sheet 06: every foe is one clear shape you can name from across a field
	local navy, sea, bone, brass, grey = rgb(48, 54, 70), rgb(70, 116, 112), rgb(222, 212, 192), rgb(176, 142, 88), rgb(112, 114, 128)
	local bark, weed, amber = rgb(78, 60, 50), rgb(84, 132, 92), rgb(255, 160, 40)
	Kit.rig("Husk", rgb(150, 182, 164), rgb(92, 82, 76), rgb(66, 58, 60), function(m)
		eyes(m, rgb(190, 255, 225))
		-- torn hood and shawl
		on(m, "Head", V3(1.42, 1.3, 1.1), CF(0, 0.12, 0.2), sea)
		on(m, "Head", V3(1.48, 0.32, 1.46), CF(0, 0.7, 0), sea)
		on(m, "Head", V3(0.9, 0.7, 0.7), CF(0, 0.6, 0.96) * A(0, math.pi, 0), sea, { wedge = true })
		on(m, "UpperTorso", V3(2.4, 0.4, 1.4), CF(0, 0.72, 0), sea)
		for i, l in { 0.9, 0.5, 0.75 } do
			on(m, "UpperTorso", V3(0.7, l, 0.12), CF(-0.78 + (i - 1) * 0.78, 0.55 - l / 2, -0.66), mix(sea, navy, 0.2 * i))
			on(m, "UpperTorso", V3(0.76, l + 0.7, 0.12), CF(-0.78 + (i - 1) * 0.78, 0.2 - l / 2, 0.66), mix(sea, navy, 0.2 * i))
		end
		on(m, "LowerTorso", V3(2.12, 0.26, 1.16), CF(0, 0.1, 0), bone)
		on(m, "LowerTorso", V3(0.18, 0.9, 0.14), CF(0.4, -0.4, -0.62) * A(0, 0, R(8)), bone)
		for i = 0, 2 do
			on(m, "LowerTorso", V3(0.26, 1.1 - i * 0.2, 0.12), CF(-0.7 + i * 0.3, -0.5 + i * 0.08, -0.62) * A(0, 0, R(-8 + i * 7)), weed)
		end
		on(m, "RightUpperArm", V3(1.14, 0.3, 1.14), CF(0, -0.1, 0), bone)
		on(m, "LeftLowerArm", V3(1.14, 0.3, 1.14), CF(0, 0.1, 0), bone)
	end)
	Kit.rig("Archer", rgb(150, 160, 160), navy, rgb(50, 48, 58), function(m)
		eyes(m, amber)
		Helm.hood(m, { cloth = navy })
		on(m, "Head", V3(1.3, 0.5, 0.24), CF(0, -0.36, -0.58), bark)
		on(m, "UpperTorso", V3(2.3, 0.4, 1.34), CF(0, 0.74, 0), navy)
		on(m, "UpperTorso", V3(0.3, 2.1, 0.14), CF(0, 0, -0.6) * A(0, 0, R(-40)), brass)
		belt(m, bark, brass)
		-- the lantern on his back gives him away
		on(m, "UpperTorso", V3(0.24, 1.1, 0.24), CF(0.5, 1.1, 0.8), bark)
		on(m, "UpperTorso", V3(0.2, 0.2, 0.9), CF(0.5, 1.6, 1.1), bark)
		on(m, "UpperTorso", V3(1.04, 0.2, 1.04), CF(0.5, 1.2, 1.4), brass)
		on(m, "UpperTorso", V3(0.74, 0.9, 0.74), CF(0.5, 0.66, 1.4), amber, { neon = true })
		for i = 0, 3 do
			on(m, "UpperTorso", V3(0.16, 0.94, 0.16), CF(0.5, 0.66, 1.4) * A(0, R(45 + i * 90), 0) * CF(0, 0, 0.58), brass)
		end
		on(m, "UpperTorso", V3(1.04, 0.2, 1.04), CF(0.5, 0.14, 1.4), brass)
		on(m, "UpperTorso", V3(0.5, 1.5, 0.46), CF(-0.6, 0.1, 0.8) * A(0, 0, R(16)), bark)
		for i = -1, 1 do
			on(m, "UpperTorso", V3(0.1, 0.7, 0.24), CF(-0.84 + i * 0.16, 1.1, 0.8) * A(0, 0, R(16)), bone)
		end
		for i = -1, 1, 2 do
			on(m, "LowerTorso", V3(0.8, 1, 0.12), CF(0.52 * i, -0.46, -0.58) * A(R(6), 0, R(6 * i)), navy)
		end
		for _, l in { "LeftLowerArm", "RightLowerArm" } do
			on(m, l, V3(1.12, 0.6, 1.12), CF(0, 0, 0), bark)
		end
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = amber, 14, 1.4
		l.Parent = m.UpperTorso
	end)
	Kit.rig("Harpooner", rgb(150, 160, 160), navy, rgb(50, 48, 58), function(m)
		eyes(m, rgb(255, 214, 130))
		-- kettle helmet
		on(m, "Head", V3(2.3, 0.18, 2.3), CF(0, 0.42, 0), brass, { cyl = true })
		on(m, "Head", V3(1.64, 0.4, 1.64), CF(0, 0.64, 0), grey, { cyl = true })
		on(m, "Head", V3(1.24, 0.36, 1.24), CF(0, 0.96, 0), grey, { cyl = true })
		on(m, "Head", V3(0.24, 0.4, 0.24), CF(0, 1.26, 0), brass)
		on(m, "Head", V3(1.34, 0.6, 1.3), CF(0, -0.42, 0.1), navy)
		on(m, "UpperTorso", V3(2.14, 1.5, 1.24), CF(0, 0, 0), grey)
		on(m, "UpperTorso", V3(1.2, 1.56, 0.14), CF(0, -0.04, -0.64), sea)
		on(m, "LowerTorso", V3(1.2, 1.7, 0.12), CF(0, -0.76, -0.68) * A(R(4), 0, 0), sea)
		on(m, "LowerTorso", V3(1.2, 1.7, 0.12), CF(0, -0.76, 0.66) * A(R(-4), 0, 0), sea)
		for i = 0, 1 do -- two waves
			for k = -1, 1, 2 do
				on(m, "UpperTorso", V3(0.5, 0.14, 0.06), CF(0.22 * k, 0.1 - i * 0.34, -0.73) * A(0, 0, R(-26 * k)), bone)
			end
		end
		belt(m, bark, brass)
		for _, s in { "Left", "Right" } do
			local k = if s == "Left" then -1 else 1
			on(m, s .. "UpperArm", V3(1.36, 0.54, 1.36), CF(0.1 * k, 0.46, 0) * A(0, 0, R(-10 * k)), brass)
			on(m, s .. "LowerArm", V3(1.14, 0.7, 1.14), CF(0, 0, 0), grey)
			on(m, s .. "LowerLeg", V3(1.12, 0.8, 1.12), CF(0, 0, 0), grey)
		end
		-- square shield strapped to the left arm
		local sh = CF(-0.72, -0.1, -0.1) * A(0, R(90), 0)
		on(m, "LeftLowerArm", V3(2.1, 2.4, 0.2), sh, sea)
		for k = -1, 1, 2 do
			on(m, "LeftLowerArm", V3(0.2, 2.5, 0.28), sh * CF(1.02 * k, 0, 0), brass)
			on(m, "LeftLowerArm", V3(2.2, 0.2, 0.28), sh * CF(0, 1.2 * k, 0), brass)
			on(m, "LeftLowerArm", V3(0.7, 0.2, 0.26), sh * CF(0.3 * k, 0.2, 0) * A(0, 0, R(-26 * k)), bone)
			on(m, "LeftLowerArm", V3(0.7, 0.2, 0.26), sh * CF(0.3 * k, -0.32, 0) * A(0, 0, R(-26 * k)), bone)
		end
	end)
	local function knight(name, metal, metal2, trim, cloth, eye, plume, extra)
		Kit.rig(name, P.black, mix(metal, P.black, 0.45), mix(metal, P.black, 0.45), function(m)
			armor(m, { metal = metal, metal2 = metal2, trim = trim, bulk = extra and extra.bulk, spikes = extra and extra.spikes, gem = extra and extra.gem })
			belt(m, rgb(64, 46, 38), trim)
			tabard(m, cloth, trim)
			if extra and extra.moon then
				Helm.moon(m, { metal = metal, trim = trim, eye = eye, crest = extra.moon, glow = extra.glow })
			else
				Helm.great(m, { metal = metal, trim = trim, eye = eye, plume = plume })
			end
			if extra and extra.cape then
				cape(m, extra.cape, trim, extra.len or 3.6)
			end
		end)
	end
	knight("Knight", rgb(142, 150, 170), rgb(112, 118, 140), rgb(82, 88, 108), rgb(44, 112, 128), rgb(120, 240, 230), rgb(44, 112, 128))
	knight("Brute", rgb(92, 84, 88), rgb(74, 66, 72), rgb(210, 140, 70), rgb(150, 52, 44), rgb(255, 150, 70), rgb(150, 52, 44), { bulk = 1.18, spikes = true })
	Kit.rig("Sealkeeper", P.black, navy, navy, function(m)
		local gold2 = rgb(196, 156, 92)
		armor(m, { metal = navy, metal2 = sea, trim = gold2, bulk = 1.3 })
		Helm.great(m, { metal = gold2, trim = bone, eye = amber })
		for k = -1, 1, 2 do -- brow wings
			on(m, "Head", V3(0.2, 1, 0.6), CF(0.86 * k, 0.8, 0) * A(0, R(90 * k), R(-14 * k)), bone, { wedge = true })
		end
		belt(m, bark, gold2)
		for _, s in { "Left", "Right" } do
			local k = if s == "Left" then -1 else 1
			on(m, s .. "UpperArm", V3(1.9, 0.26, 1.9), CF(0.3 * k, 0.94, 0) * A(0, 0, R(-12 * k)), gold2)
			on(m, s .. "UpperArm", V3(0.6, 0.6, 0.16), CF(0.3 * k, 0.5, -1) * A(0, 0, R(45)), bone)
		end
		-- the seal, held on by a heavy chain
		for k = -1, 1, 2 do
			for i = 0, 4 do
				on(m, "UpperTorso", V3(if i % 2 == 0 then 0.36 else 0.2, 0.44, if i % 2 == 0 then 0.14 else 0.26), CF((1.05 - i * 0.2) * k, 0.72 - i * 0.26, -0.84) * A(0, 0, R(-38 * k)), gold2)
			end
			on(m, "LowerTorso", V3(0.14, 0.7, 0.1), CF(0.34 * k, -0.5, -0.86), gold2)
			on(m, "LowerTorso", V3(0.62, 1.5, 0.16), CF(0.92 * k, -0.66, -0.5) * A(R(6), 0, R(8 * k)), bone)
		end
		on(m, "LowerTorso", V3(1.3, 1.8, 0.14), CF(0, -0.8, -0.74) * A(R(4), 0, 0), sea)
		on(m, "LowerTorso", V3(0.14, 1.2, 0.1), CF(0, -0.7, -0.86), gold2)
		on(m, "LowerTorso", V3(0.8, 0.14, 0.1), CF(0, -0.84, -0.86), gold2)
		cape(m, sea, gold2, 3.8)
		on(m, "UpperTorso", V3(0.16, 1.7, 0.1), CF(0, -0.9, 1.1) * A(R(9), 0, 0), gold2)
	end)
	knight("VesperKnight", rgb(58, 52, 86), rgb(44, 38, 68), rgb(178, 150, 240), rgb(112, 78, 200), rgb(214, 180, 255), nil, { moon = rgb(206, 178, 255), glow = true, cape = rgb(98, 64, 184), len = 4.2, spikes = true, gem = rgb(196, 160, 255), bulk = 1.1 })
	Kit.rig("Cantor", rgb(170, 190, 184), rgb(62, 58, 68), rgb(50, 48, 58), function(m)
		eyes(m, amber)
		-- hat shaped like a bell
		on(m, "Head", V3(2.5, 0.22, 2.5), CF(0, 0.42, 0), brass, { cyl = true })
		on(m, "Head", V3(2, 0.5, 2), CF(0, 0.74, 0), bark, { cyl = true })
		on(m, "Head", V3(1.6, 0.5, 1.6), CF(0, 1.2, 0), bark, { cyl = true })
		on(m, "Head", V3(1, 0.34, 1), CF(0, 1.58, 0), brass, { cyl = true })
		on(m, "Head", V3(0.4, 0.4, 0.2), CF(0, 1.92, 0), brass)
		robe(m, bark, bone) belt(m, brass)
		on(m, "UpperTorso", V3(2.4, 0.34, 1.4), CF(0, 0.76, 0), bone)
		for k = -1, 1, 2 do
			on(m, "UpperTorso", V3(0.4, 1.4, 0.12), CF(0.5 * k, -0.2, -0.62), bone)
		end
	end)
	Kit.rig("PalePrior", rgb(224, 234, 228), rgb(248, 244, 232), rgb(200, 194, 178), function(m)
		local c, t = rgb(248, 244, 232), rgb(48, 164, 162)
		eyes(m, rgb(110, 255, 240)) Helm.mitre(m, { cloth = c, trim = gold }) robe(m, c, t) belt(m, gold) cape(m, t, gold, 4.2)
		for i = 0, 7 do -- halo
			on(m, "Head", V3(0.2, 0.95, 0.12), CF(0, 0.9, 0.9) * A(0, 0, R(i * 45)) * CF(1.35, 0, 0), rgb(140, 255, 240), { neon = true })
		end
		for _, s in { "Left", "Right" } do
			on(m, s .. "UpperArm", V3(1.4, 0.5, 1.4), CF(0, 0.5, 0), gold)
		end
	end)
	Kit.rig("Bellringer", P.black, rgb(48, 60, 70), rgb(40, 44, 56), function(m)
		local navy, sea, bone, brass, amber = rgb(40, 46, 60), rgb(70, 108, 108), rgb(222, 212, 192), rgb(158, 130, 82), rgb(255, 140, 30)
		-- the bell he wears
		on(m, "Head", V3(2.5, 0.36, 2.5), CF(0, -0.42, 0), rgb(188, 156, 98), { cyl = true })
		on(m, "Head", V3(2.16, 0.8, 2.16), CF(0, 0.1, 0), brass, { cyl = true })
		on(m, "Head", V3(1.84, 0.7, 1.84), CF(0, 0.8, 0), brass, { cyl = true })
		on(m, "Head", V3(1.96, 0.18, 1.96), CF(0, 0.5, 0), rgb(188, 156, 98), { cyl = true })
		on(m, "Head", V3(1.3, 0.4, 1.3), CF(0, 1.3, 0), brass, { cyl = true })
		for k = -1, 1, 2 do
			on(m, "Head", V3(0.22, 0.6, 0.3), CF(0.34 * k, 1.74, 0), rgb(188, 156, 98))
		end
		on(m, "Head", V3(0.9, 0.22, 0.3), CF(0, 2.08, 0), rgb(188, 156, 98))
		on(m, "Head", V3(1.2, 0.34, 0.2), CF(0, 0.02, -1), P.black)
		on(m, "Head", V3(1.04, 0.15, 0.2), CF(0, 0.02, -1.03), amber, { neon = true, name = "Eye" })
		on(m, "Head", V3(0.1, 0.8, 0.1), CF(0.42, 0.86, -0.92) * A(0, 0, R(24)), P.black)
		on(m, "Head", V3(0.1, 0.5, 0.1), CF(0.3, 0.52, -1.04) * A(0, 0, R(-38)), P.black)
		local T = "UpperTorso"
		on(m, T, V3(2.7, 1.7, 1.7), CF(0, 0.04, 0), navy)
		on(m, T, V3(3, 0.44, 1.94), CF(0, 0.74, 0), sea)
		-- crossed chains and the little bell
		for k = -1, 1, 2 do
			for i = 0, 5 do
				on(m, T, V3(if i % 2 == 0 then 0.36 else 0.2, 0.42, if i % 2 == 0 then 0.14 else 0.26), CF((1.15 - i * 0.22) * k, 0.62 - i * 0.24, -0.96) * A(0, 0, R(-42 * k)), rgb(120, 108, 90))
			end
		end
		on(m, T, V3(0.5, 0.36, 0.5), CF(0, -0.86, -1.02), brass, { cyl = true })
		on(m, T, V3(0.72, 0.24, 0.72), CF(0, -1.14, -1.02), rgb(188, 156, 98), { cyl = true })
		on(m, T, V3(0.24, 0.24, 0.24), CF(0, -1.32, -1.02), amber, { neon = true, ball = true })
		-- barnacle shoulder
		on(m, "LeftUpperArm", V3(2.1, 1.1, 2.1), CF(-0.34, 0.5, 0) * A(0, 0, R(12)), sea)
		for i, b in { { -0.9, 1, -0.6, 0.8 }, { -0.3, 1.24, 0.1, 1 }, { -1.1, 0.8, 0.5, 0.7 }, { -0.2, 1.06, -0.85, 0.6 }, { -0.95, 0.5, -1, 0.56 }, { 0.2, 1.1, 0.75, 0.66 } } do
			on(m, "LeftUpperArm", V3(b[4], 0.6, b[4]), CF(b[1], b[2], b[3]) * A(b[3] * 0.6, 0, -b[1] * 0.5), if i % 2 == 0 then bone else mix(bone, sea, 0.3), { cyl = true })
			on(m, "LeftUpperArm", V3(b[4] * 0.45, 0.64, b[4] * 0.45), CF(b[1], b[2], b[3]) * A(b[3] * 0.6, 0, -b[1] * 0.5), navy, { cyl = true })
		end
		on(m, "RightUpperArm", V3(1.8, 0.8, 1.8), CF(0.24, 0.46, 0) * A(0, 0, R(-12)), sea)
		for _, s in { "Left", "Right" } do
			on(m, s .. "UpperArm", V3(1.4, 0.8, 1.4), CF(0, -0.2, 0), navy)
			on(m, s .. "LowerArm", V3(1.56, 1, 1.56), CF(0, 0, 0), navy)
			on(m, s .. "LowerArm", V3(1.64, 0.2, 1.64), CF(0, 0.3, 0), bone)
			on(m, s .. "LowerArm", V3(1.64, 0.2, 1.64), CF(0, -0.1, 0), bone)
			on(m, s .. "LowerLeg", V3(1.34, 1, 1.34), CF(0, -0.1, 0), navy)
			on(m, s .. "LowerLeg", V3(1.42, 0.24, 1.42), CF(0, 0.34, 0), brass)
		end
		on(m, "LowerTorso", V3(2.6, 0.4, 1.6), CF(0, 0.1, 0), rgb(70, 54, 46))
		-- heavy coat, uneven hem
		for i = 0, 7 do
			local a = i * math.pi / 4
			local len = 1.5 + (i * 3 % 4) * 0.22
			on(m, "LowerTorso", V3(1.14, len, 0.18), A(0, a + 0.4, 0) * CF(0, -len / 2 + 0.1, -(0.86 + math.abs(math.sin(a + 0.4)) * 0.46)) * A(R(9), 0, 0), if i % 2 == 0 then sea else mix(sea, navy, 0.45))
		end
		cape(m, mix(sea, navy, 0.3), brass, 3.6)
	end)
	Kit.rig("GaleWidow", rgb(226, 220, 210), rgb(34, 34, 44), rgb(34, 34, 44), function(m)
		local ink, storm, bone, brass, yel = rgb(34, 34, 44), rgb(88, 90, 106), rgb(226, 218, 204), rgb(170, 142, 94), rgb(255, 230, 40)
		-- mourning hat, mask and veil
		on(m, "Head", V3(3.9, 0.14, 3.9), CF(0, 0.62, 0), ink, { cyl = true })
		on(m, "Head", V3(4, 0.08, 4), CF(0, 0.52, 0), storm, { cyl = true })
		on(m, "Head", V3(1.6, 0.4, 1.6), CF(0, 0.86, 0), ink, { cyl = true })
		on(m, "Head", V3(1.66, 0.16, 1.66), CF(0, 0.8, 0), brass, { cyl = true })
		on(m, "Head", V3(1.1, 0.5, 1.1), CF(0, 1.24, 0), ink, { cyl = true })
		on(m, "Head", V3(0.6, 0.5, 0.6), CF(0, 1.66, 0), ink, { cyl = true })
		on(m, "Head", V3(1.36, 1.2, 0.9), CF(0, 0, 0.3), ink)
		on(m, "Head", V3(0.94, 1.1, 0.2), CF(0, -0.06, -0.6), bone)
		on(m, "Head", V3(0.5, 0.5, 0.2), CF(0, -0.68, -0.6) * A(0, 0, R(45)), bone)
		for k = -1, 1, 2 do
			on(m, "Head", V3(0.3, 0.13, 0.12), CF(0.24 * k, 0.06, -0.7) * A(0, 0, R(-18 * k)), yel, { neon = true, name = "Eye" })
			on(m, "Head", V3(0.24, 2.7, 0.08), CF(1.1 * k, -0.76, -1.26) * A(0, 0, R(3 * k)), bone)
		end
		for i = 0, 13 do
			local a = i / 14 * 2 * math.pi
			if math.cos(a) < 0.72 then
				local l = 1.1 + (i % 3) * 0.3
				on(m, "Head", V3(0.66, l, 0.05), A(0, a, 0) * CF(0, 0.5 - l / 2, -1.78), storm, { tr = 0.35, noshadow = true })
			end
		end
		local T = "UpperTorso"
		on(m, T, V3(2.02, 1.56, 1.1), CF(0, 0, 0), ink)
		on(m, T, V3(0.62, 1.5, 0.12), CF(0, 0, -0.58), bone)
		on(m, T, V3(2.2, 0.36, 1.3), CF(0, 0.76, 0), storm)
		on(m, T, V3(0.34, 0.34, 0.14), CF(0, 0.5, -0.68) * A(0, 0, R(45)), yel, { neon = true })
		for _, s in { "Left", "Right" } do
			local k = if s == "Left" then -1 else 1
			on(m, s .. "UpperArm", V3(1.3, 0.9, 1.3), CF(0.06 * k, 0.3, 0) * A(0, 0, R(-8 * k)), storm)
			on(m, s .. "LowerArm", V3(1.12, 0.9, 1.12), CF(0, 0, 0), ink)
			on(m, s .. "LowerArm", V3(1.18, 0.16, 1.18), CF(0, 0.3, 0), bone)
			on(m, s .. "LowerArm", V3(1.18, 0.16, 1.18), CF(0, -0.02, 0), bone)
			on(m, s .. "LowerArm", V3(1.5, 0.3, 1.5), CF(0, -0.4, 0), ink)
			on(m, s .. "LowerLeg", V3(1.08, 1, 1.08), CF(0, 0, 0), ink)
			-- coat split into two wings
			on(m, "LowerTorso", V3(1, 2.5, 0.14), CF(0.7 * k, -1.06, -0.64) * A(R(9), 0, R(11 * k)), ink)
			on(m, "LowerTorso", V3(0.2, 2.5, 0.17), CF(0.24 * k, -1.06, -0.68) * A(R(9), 0, R(11 * k)), bone)
			on(m, "LowerTorso", V3(0.14, 2.6, 1.3), CF(1.24 * k, -1, 0.06) * A(0, 0, R(17 * k)), storm)
			on(m, T, V3(1.1, 3.4, 0.14), CF(0.85 * k, -1.2, 0.95) * A(R(-15), 0, R(13 * k)), ink)
			on(m, T, V3(0.14, 1.1, 1.1), CF(1.3 * k, -3.3, 1.52) * A(R(-15), 0, R(13 * k)) * A(math.pi, R(90 * k), 0), storm, { wedge = true })
			on(m, T, V3(0.2, 3.4, 0.17), CF(0.4 * k, -1.2, 0.97) * A(R(-15), 0, R(13 * k)), bone)
		end
		on(m, "LowerTorso", V3(2.1, 0.34, 1.16), CF(0, 0.1, 0), brass)
		on(m, "LowerTorso", V3(0.5, 0.46, 0.14), CF(0, 0.1, -0.62), storm)
	end)
	Kit.rig("Leviathan", rgb(110, 180, 206), rgb(52, 104, 140), rgb(40, 76, 108), function(m)
		eyes(m, rgb(190, 245, 255))
		armor(m, { metal = rgb(60, 124, 160), metal2 = rgb(46, 96, 130), trim = rgb(226, 220, 196), bulk = 1.22, spikes = true, gem = rgb(150, 235, 255) })
		belt(m, rgb(226, 220, 196)) tabard(m, rgb(30, 78, 118), rgb(226, 220, 196)) cape(m, rgb(28, 86, 128), rgb(226, 220, 196), 4.2)
		Helm.crown(m, { band = rgb(226, 220, 196), spike = rgb(130, 226, 255), spike2 = rgb(236, 122, 124), glow = true })
		on(m, "Head", V3(1, 0.9, 0.3), CF(0, -0.6, -0.55), rgb(226, 240, 240)) -- sea-foam beard
		on(m, "Head", V3(0.6, 0.7, 0.28), CF(0, -1.2, -0.58), rgb(226, 240, 240))
	end)
	Kit.rig("ThornRegent", rgb(244, 222, 216), rgb(120, 26, 52), rgb(56, 20, 34), function(m)
		eyes(m, rgb(255, 80, 120))
		armor(m, { metal = rgb(158, 36, 66), metal2 = rgb(120, 26, 52), trim = gold, gem = rgb(255, 90, 130) })
		belt(m, gold) tabard(m, rgb(196, 40, 76), gold) cape(m, rgb(196, 34, 72), gold, 4.2)
		Helm.crown(m, { band = rgb(48, 22, 30), spike = rgb(48, 22, 30), spike2 = rgb(236, 60, 100) })
		on(m, "Head", V3(1.32, 0.5, 1.26), CF(0, 0.42, 0.08), rgb(66, 18, 30))
		on(m, "Head", V3(1.32, 2, 0.4), CF(0, -0.3, 0.62), rgb(66, 18, 30))
		for i = 0, 4 do
			on(m, "UpperTorso", V3(0.45, 0.45, 0.45), CF(-0.8 + i * 0.4, 0.86, -0.42) * A(0.5, i, 0.3), if i % 2 == 0 then rgb(240, 70, 108) else rgb(255, 130, 156))
		end
	end)
end

------------------------------------------------------------------- oaths: armour worn over the player's own avatar, built from model sheets 01-04
-- the four oaths wear sculpted armour: ServerStorage.Armor holds one mesh per limb and colour
local TURN = A(0, math.pi, 0) -- the meshes were imported facing backwards
function Kit.wear(m, id)
	local ref, set = RS.Assets.Rigs.Husk, game:GetService("ServerStorage").Armor[id]
	local ink = set:GetAttribute("Ink")
	-- hats, hair and clothes would push through the armour
	for _, x in m:GetChildren() do
		if x:IsA("Accessory") then
			if id == "Bastion" or x.AccessoryType ~= Enum.AccessoryType.Face then
				x:Destroy()
			end
		elseif x:IsA("Clothing") or x:IsA("ShirtGraphic") or x:IsA("CharacterMesh") then
			x:Destroy()
		elseif x:IsA("BodyColors") then
			for _, k in { "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3", "TorsoColor3" } do
				x[k] = ink
			end
		elseif x:IsA("MeshPart") and x.Name ~= "Head" then
			local s = x:FindFirstChildWhichIsA("SurfaceAppearance")
			if s then
				s:Destroy()
			end
			x.TextureID, x.Color, x.Material = "", ink, FLAT
		end
	end
	local function fit(limb) -- avatars come in many sizes, so each piece follows its limb
		local k = m[limb].Size / ref[limb].Size
		return V3(math.clamp(k.X, 0.65, 1.7), math.clamp(k.Y, 0.65, 1.7), math.clamp(k.Z, 0.65, 1.7))
	end
	-- heads come with ears, horns and whiskers: size the hood by the skull, from chin to crown
	local hk, hs = fit("Head"), V3()
	local h, rh = m.Head, ref.Head
	local crown, chin, mid = h:FindFirstChild("HatAttachment"), h:FindFirstChild("NeckRigAttachment"), h:FindFirstChild("FaceCenterAttachment")
	if crown and chin and mid then
		local tall = rh.HatAttachment.Position.Y - rh.NeckRigAttachment.Position.Y
		local a = math.clamp((crown.Position.Y - chin.Position.Y) / tall, 0.75, 1.45)
		hk = V3(math.min(hk.X, a * 1.05), a, math.min(hk.Z, a * 1.1))
		hs = V3(0, crown.Position.Y - rh.HatAttachment.Position.Y * a, mid.Position.Z)
	end
	if id == "Bastion" then -- nothing of the head shows through a closed helm
		h.Transparency = 1
	end
	-- an unseen board carries the cape, so all of it swings from the shoulders as one
	local k, c0 = fit("UpperTorso"), set.Cape__a
	local at = c0:GetAttribute("Off") * k
	local board = B(nil, c0.Size * k, CF(), ink, { tr = 1 })
	board.Name, board.CastShadow = "Cape", false
	weld(board, m.UpperTorso, CF(at + V3(0, 0, 0.08)))
	for _, t in set:GetChildren() do
		local limb = t:GetAttribute("Limb")
		local cape = limb == "Cape"
		local to = if cape then board else m:FindFirstChild(limb)
		if to then
			local f = if cape then k elseif limb == "Head" then hk else fit(limb)
			local p = t:Clone()
			p.Name, p.Size = "Trim", t.Size * f
			weld(p, to, CF(t:GetAttribute("Off") * f + (if cape then -at elseif limb == "Head" then hs else V3())) * TURN)
		end
	end
end
-- the great foes wear sculpted sets too. Their bodies are stock, so everything fits as it was carved
Kit.GREAT = { "Leviathan", "ThornRegent", "VesperKnight", "PalePrior", "Bellringer", "Sealkeeper" }
function Kit.don(id)
	local m, set = RS.Assets.Rigs[id], game:GetService("ServerStorage").Armor[id]
	local ink = set:GetAttribute("Ink")
	for _, x in m:GetChildren() do
		if x:IsA("BasePart") and (x.Name == "Trim" or x.Name == "Cape" or x.Name == "Eye" or x.Name == "Look") then
			x:Destroy()
		elseif x:IsA("MeshPart") then
			x.Color = ink
		end
	end
	for _, d in m.Head:GetChildren() do
		if d:IsA("Decal") then
			d:Destroy()
		end
	end
	m.Head.Transparency = 1
	local lo, hi = V3(1, 1, 1) * 99, V3(1, 1, 1) * -99 -- an unseen board carries the cape
	for _, t in set:GetChildren() do
		if t:GetAttribute("Limb") == "Cape" then
			lo, hi = lo:Min(t:GetAttribute("Off") - t.Size / 2), hi:Max(t:GetAttribute("Off") + t.Size / 2)
		end
	end
	local at = (lo + hi) / 2
	local board = B(nil, hi - lo, CF(), ink, { tr = 1 })
	board.Name, board.CastShadow = "Cape", false
	weld(board, m.UpperTorso, CF(at))
	for _, t in set:GetChildren() do
		local limb = t:GetAttribute("Limb")
		local p = t:Clone()
		p.Name = "Trim"
		weld(p, if limb == "Cape" then board else m[limb], CF(t:GetAttribute("Off") - (if limb == "Cape" then at else V3())) * TURN)
	end
	return m
end
local function face(m)
	for _, d in m.Head:GetChildren() do
		if d:IsA("Decal") then
			d:Destroy()
		end
	end
	for x = -1, 1, 2 do -- two plain dark eyes
		local p = B(nil, V3(0.15, 0.27, 0.08), CF(), rgb(24, 22, 28))
		p.Name = "Look"
		local s = Instance.new("SpecialMesh")
		s.MeshType = Enum.MeshType.Sphere
		s.Parent = p
		weld(p, m.Head, CF(0.21 * x, 0.02, -0.575))
	end
end
function Kit.heroes()
	local f = RS.Assets:FindFirstChild("Heroes") or Instance.new("Folder")
	f.Name = "Heroes"
	f:ClearAllChildren()
	f.Parent = RS.Assets
	for _, id in { "Blade", "Bastion", "Oracle", "Ranger" } do
		local m = Kit.rig(id, rgb(234, 200, 166), rgb(60, 60, 70), rgb(52, 50, 58), function(r)
			Kit.wear(r, id)
			if id ~= "Bastion" then
				face(r)
			end
		end)
		-- a still pose for the menu, weapon in hand
		local name = ({ Blade = "Sword", Bastion = "Maul", Oracle = "Staff", Ranger = "Bow" })[id]
		local w = Kit.weapon(name)
		local bow = name == "Bow"
		local hand = m[if bow then "LeftHand" else "RightHand"].CFrame
		local cf = hand * (if bow then CF(-0.1, 0, -0.5) * A(0, 0, 0) elseif name == "Staff" then CF(0.35, 0.5, -0.5) else CF(0.15, 0, -0.4) * A(R(-24), R(150), 0) * A(0, 0, R(if name == "Maul" then 10 else 22)))
		for _, p in w:GetChildren() do
			p.CFrame = cf * w.CFrame:ToObjectSpace(p.CFrame)
		end
		w.CFrame = cf
		w.Name = "MenuWeapon"
		w.Parent = m
		m.Parent = f
	end
end

-- the people of the Hall: friendly faces, one strong silhouette each
function Kit.folk()
	local f = RS.Assets:FindFirstChild("Folk") or Instance.new("Folder")
	f.Name = "Folk"
	f:ClearAllChildren()
	f.Parent = RS.Assets
	local bark, iron, gold, bone, teal, navy = rgb(82, 58, 46), rgb(86, 90, 106), rgb(206, 164, 88), rgb(226, 216, 194), rgb(36, 104, 108), rgb(44, 50, 72)
	local function rig(name, skin, body, legs, fn)
		local m = Kit.rig(name, skin, body, legs, function(r)
			face(r)
			fn(r)
		end)
		m.Parent = f
		return m
	end
	-- the bell-keeper: long pale robe, bell crown, blindfold
	rig("Keeper", rgb(226, 190, 164), bone, bone, function(m)
		robe(m, rgb(232, 224, 204), teal)
		on(m, "Head", V3(1.44, 1.3, 1.06), CF(0, 0.14, 0.24), teal)
		on(m, "Head", V3(1.5, 0.3, 1.48), CF(0, 0.72, 0), teal)
		for x = -1, 1, 2 do
			on(m, "Head", V3(0.2, 1.9, 0.5), CF(0.66 * x, -0.3, -0.36), teal)
			on(m, "Head", V3(0.24, 0.2, 0.54), CF(0.66 * x, -1.2, -0.36), gold)
		end
		on(m, "Head", V3(1.3, 0.3, 1.28), CF(0, 0.16, -0.02), rgb(240, 234, 220))
		on(m, "Head", V3(1.54, 0.16, 1.52), CF(0, 0.52, 0), gold)
		on(m, "Head", V3(0.9, 0.5, 0.9), CF(0, 1.08, 0), gold, { cyl = true })
		on(m, "Head", V3(1.2, 0.16, 1.2), CF(0, 0.9, 0), gold, { cyl = true })
		on(m, "Head", V3(0.34, 0.34, 0.34), CF(0, 1.42, 0), rgb(120, 226, 214), { neon = true })
		on(m, "UpperTorso", V3(2.6, 0.5, 1.6), CF(0, 0.78, 0), teal)
		on(m, "UpperTorso", V3(0.5, 0.5, 0.2), CF(0, 0.6, -0.86) * A(0, 0, R(45)), gold)
		for x = -1, 1, 2 do
			on(m, "LowerTorso", V3(0.36, 1.9, 0.12), CF(0.34 * x, -0.95, -0.98) * A(R(10), 0, 0), teal)
		end
		cape(m, rgb(214, 204, 182), gold, 3.6)
	end)
	-- the peddler: a hat like a cartwheel and a pack taller than he is
	rig("Peddler", rgb(214, 160, 126), rgb(120, 84, 58), rgb(70, 60, 58), function(m)
		on(m, "Head", V3(3, 0.18, 3), CF(0, 0.52, 0) * A(R(-5), 0, R(4)), bark, { cyl = true })
		on(m, "Head", V3(1.6, 0.7, 1.6), CF(0, 0.92, 0) * A(R(-5), 0, R(4)), bark, { cyl = true })
		on(m, "Head", V3(1.68, 0.2, 1.68), CF(0, 0.7, 0) * A(R(-5), 0, R(4)), teal, { cyl = true })
		on(m, "Head", V3(0.1, 1, 0.3), CF(0.8, 1.15, 0.2) * A(0, 0, R(-24)), rgb(206, 84, 62))
		on(m, "Head", V3(1.1, 0.8, 0.4), CF(0, -0.5, -0.48), rgb(196, 188, 176))
		on(m, "Head", V3(0.7, 0.5, 0.34), CF(0, -0.98, -0.5), rgb(196, 188, 176))
		on(m, "Head", V3(0.9, 0.18, 0.2), CF(0, -0.18, -0.6), rgb(214, 206, 196))
		on(m, "UpperTorso", V3(2.3, 1.9, 1.2), CF(0, -0.02, 0), rgb(64, 96, 92))
		on(m, "UpperTorso", V3(0.66, 1.9, 0.1), CF(0, -0.02, -0.62), bone)
		on(m, "UpperTorso", V3(2.4, 0.4, 1.4), CF(0, 0.78, 0), rgb(206, 84, 62))
		on(m, "UpperTorso", V3(0.8, 0.9, 0.24), CF(0.4, 0.34, -0.72) * A(0, 0, R(12)), rgb(206, 84, 62))
		on(m, "UpperTorso", V3(2.5, 2.9, 1.3), CF(0, 0.5, 1.26), bark)
		on(m, "UpperTorso", V3(2.6, 0.3, 1.4), CF(0, 1.3, 1.26), rgb(60, 44, 40))
		on(m, "UpperTorso", V3(1.6, 1.1, 0.4), CF(0, 0, 2), rgb(112, 80, 58))
		on(m, "UpperTorso", V3(0.8, 3, 0.8), CF(0, 2.3, 1.26) * A(0, 0, R(90)), rgb(190, 162, 112), { cyl = true })
		on(m, "UpperTorso", V3(0.86, 0.24, 0.86), CF(0.9, 2.3, 1.26) * A(0, 0, R(90)), teal, { cyl = true })
		on(m, "UpperTorso", V3(0.86, 0.24, 0.86), CF(-0.9, 2.3, 1.26) * A(0, 0, R(90)), teal, { cyl = true })
		on(m, "UpperTorso", V3(0.2, 2.6, 0.2), CF(1.5, 1.6, 1.3), bark)
		on(m, "UpperTorso", V3(0.2, 0.2, 1.3), CF(1.5, 2.8, 0.76), bark)
		on(m, "UpperTorso", V3(0.62, 0.74, 0.62), CF(1.5, 2.2, 0.2), rgb(255, 170, 70), { neon = true })
		on(m, "UpperTorso", V3(0.8, 0.16, 0.8), CF(1.5, 2.64, 0.2), gold)
		on(m, "UpperTorso", V3(0.8, 0.16, 0.8), CF(1.5, 1.78, 0.2), gold)
		on(m, "UpperTorso", V3(0.6, 0.6, 0.6), CF(-1.5, 0.2, 1.3), gold, { cyl = true })
		on(m, "UpperTorso", V3(0.4, 0.9, 0.4), CF(-1.5, 0.9, 1.3), rgb(110, 200, 200), { cyl = true })
		belt(m, rgb(60, 44, 40), gold)
		on(m, "LowerTorso", V3(0.6, 0.7, 0.4), CF(0.8, -0.24, -0.5), bark)
	end)
	-- the smith: leather apron, bare arms, a braid you could moor a ship with
	rig("Smith", rgb(196, 138, 104), rgb(196, 138, 104), rgb(66, 58, 58), function(m)
		on(m, "UpperTorso", V3(2.1, 1.9, 1.1), CF(0, -0.02, 0), rgb(150, 140, 122))
		on(m, "UpperTorso", V3(1.6, 1.7, 0.16), CF(0, -0.1, -0.62), bark)
		on(m, "LowerTorso", V3(1.7, 2, 0.16), CF(0, -0.95, -0.66) * A(R(4), 0, 0), bark)
		on(m, "LowerTorso", V3(1.74, 0.16, 0.2), CF(0, -1.9, -0.74) * A(R(4), 0, 0), rgb(60, 44, 40))
		on(m, "UpperTorso", V3(0.26, 1.1, 1.3), CF(-0.62, 0.6, 0), bark)
		on(m, "UpperTorso", V3(0.26, 1.1, 1.3), CF(0.62, 0.6, 0), bark)
		belt(m, rgb(60, 44, 40), iron)
		for x = -1, 1, 2 do
			on(m, (if x < 0 then "Left" else "Right") .. "LowerArm", V3(1.26, 0.8, 1.26), CF(0, -0.1, 0), bark)
			on(m, (if x < 0 then "Left" else "Right") .. "LowerArm", V3(1.32, 0.16, 1.32), CF(0, 0.3, 0), iron)
			on(m, "LowerTorso", V3(0.2, 0.9, 0.2), CF(0.84 * x, -0.4, -0.46) * A(0, 0, R(8 * x)), iron)
		end
		on(m, "LeftUpperArm", V3(1.5, 0.6, 1.5), CF(-0.1, 0.44, 0) * A(0, 0, R(12)), iron)
		local red = rgb(178, 78, 46)
		on(m, "Head", V3(1.4, 0.44, 1.4), CF(0, 0.66, 0.02), red)
		on(m, "Head", V3(1.4, 1.1, 0.5), CF(0, 0.1, 0.52), red)
		on(m, "Head", V3(0.6, 0.6, 0.6), CF(0, 0.9, 0.6), red)
		for i = 0, 3 do
			on(m, "Head", V3(0.5 - i * 0.05, 0.5, 0.5 - i * 0.05), CF(0.5, -0.5 - i * 0.46, 0.6 - i * 0.36) * A(0, 0, R(45)), if i == 3 then iron else red)
		end
		on(m, "Head", V3(1.46, 0.2, 1.46), CF(0, 0.44, 0), rgb(60, 44, 40))
		for x = -1, 1, 2 do
			on(m, "Head", V3(0.5, 0.2, 0.5), CF(0.32 * x, 0.46, -0.76) * A(R(90), 0, 0), gold, { cyl = true })
			on(m, "Head", V3(0.34, 0.24, 0.34), CF(0.32 * x, 0.46, -0.78) * A(R(90), 0, 0), rgb(120, 220, 226), { cyl = true, neon = true })
		end
	end)
	-- the archivist: ink-stained violet, round lenses, a scroll case and one open book
	rig("Archivist", rgb(236, 204, 176), rgb(74, 58, 104), rgb(50, 42, 70), function(m)
		local ink, plum = rgb(74, 58, 104), rgb(48, 40, 72)
		robe(m, ink, plum)
		for x = -1, 1, 2 do
			on(m, "UpperTorso", V3(0.8, 0.9, 0.2), CF(0.62 * x, 1.1, -0.2) * A(0, R(-30 * x), R(-14 * x)), plum)
			on(m, "Head", V3(0.5, 0.1, 0.5), CF(0.29 * x, 0.1, -0.64) * A(R(90), 0, 0), gold, { cyl = true })
			on(m, "Head", V3(0.38, 0.12, 0.38), CF(0.29 * x, 0.1, -0.65) * A(R(90), 0, 0), rgb(200, 236, 240), { cyl = true })
			on(m, "Head", V3(0.16, 1.1, 0.5), CF(0.64 * x, 0, 0.1), rgb(222, 220, 226))
		end
		on(m, "UpperTorso", V3(1.9, 1, 0.3), CF(0, 1.1, 0.5), plum)
		on(m, "Head", V3(1.36, 1.2, 0.5), CF(0, 0.06, 0.5), rgb(222, 220, 226))
		on(m, "Head", V3(1.4, 0.4, 1.36), CF(0, 0.64, 0.04), rgb(222, 220, 226))
		on(m, "Head", V3(0.8, 0.8, 0.8), CF(0, 1.1, 0.4), rgb(222, 220, 226), { ball = true })
		on(m, "Head", V3(1.7, 0.1, 0.1), CF(0, 1.1, 0.4) * A(0, R(20), R(24)), gold)
		on(m, "UpperTorso", V3(0.6, 2.6, 0.6), CF(-0.2, 0.1, 0.86) * A(0, 0, R(32)), bark, { cyl = true })
		on(m, "UpperTorso", V3(0.66, 0.24, 0.66), CF(-0.88, 1.16, 0.86) * A(0, 0, R(32)), gold, { cyl = true })
		on(m, "LowerTorso", V3(2.2, 0.34, 1.24), CF(0, 0.1, 0), gold)
		-- the book rests along the left forearm
		on(m, "LeftHand", V3(1.5, 0.22, 1.1), CF(0.2, 0.1, -0.5) * A(R(70), 0, 0), rgb(120, 50, 46))
		on(m, "LeftHand", V3(1.36, 0.2, 0.98), CF(0.2, 0.2, -0.64) * A(R(70), 0, 0), bone)
	end)
	-- the drill master: old plate, ember tabard, moustache
	rig("Drill", rgb(206, 150, 118), iron, rgb(58, 54, 62), function(m)
		armor(m, { metal = rgb(128, 132, 146), metal2 = rgb(104, 108, 124), trim = gold, bulk = 1.1 })
		belt(m, bark, gold)
		tabard(m, rgb(186, 74, 44), gold)
		cape(m, rgb(150, 56, 40), gold, 2.8)
		on(m, "UpperTorso", V3(0.9, 1.3, 0.1), CF(0, 0, -0.8), rgb(186, 74, 44))
		local grey = rgb(186, 184, 186)
		on(m, "Head", V3(1.36, 0.34, 1.36), CF(0, 0.66, 0), grey)
		on(m, "Head", V3(1.38, 0.8, 0.4), CF(0, 0.2, 0.52), grey)
		for x = -1, 1, 2 do
			on(m, "Head", V3(0.6, 0.24, 0.24), CF(0.3 * x, -0.28, -0.62) * A(0, 0, R(-20 * x)), grey)
			on(m, "Head", V3(0.44, 0.12, 0.14), CF(0.3 * x, 0.36, -0.62) * A(0, 0, R(-10 * x)), grey)
		end
		on(m, "Head", V3(0.09, 0.7, 0.1), CF(-0.34, 0.1, -0.62) * A(0, 0, R(8)), rgb(166, 96, 76))
	end)
	-- a training dummy is a hidden rig inside the straw: it takes blows like any foe
	local d = Kit.rig("Dummy", bone, bone, bone, function(m)
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") then
				p.Transparency = 1
			end
		end
		local straw = game:GetService("ServerStorage").HallKit.Dummy.Dummy:Clone()
		local hip = m.LowerTorso.CFrame
		local feet = m.HumanoidRootPart.Position - V3(0, m.Humanoid.HipHeight + m.HumanoidRootPart.Size.Y / 2, 0)
		straw.Name = "Straw"
		weld(straw, m.LowerTorso, hip:ToObjectSpace(CF(feet) * A(0, math.pi, 0) * straw.CFrame))
	end)
	d.Parent = RS.Assets.Rigs
	return f
end

return Kit
