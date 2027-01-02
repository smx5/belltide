-- Edit-time builder of the new hub, see vault New Hub. The round hall and the view to the north are real, "measures" gives the other rooms as plain sizes. Not used at runtime.
-- All places are in studs from the round table: x east, z south, y up from its floor.
local G = {}
G.origin = Vector3.new(1600, 60, 5200)
local V3, CF, M = Vector3.new, CFrame.new, Enum.Material
local FLOOR, WALL, ROOF, THING = Color3.fromRGB(118, 118, 122), Color3.fromRGB(150, 150, 155), Color3.fromRGB(96, 96, 102), Color3.fromRGB(196, 194, 188)
local THICK, DEEP = 2, 9 -- of a wall, and how far it goes down below its floor
local root, bin

local function part(size, cf, color, name, shape)
	local p = Instance.new("Part")
	p.Anchored, p.TopSurface, p.BottomSurface, p.Material = true, 0, 0, M.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.CFrame, p.Color, p.Name = size, CF(G.origin) * cf, color, name
	p.Parent = bin
	return p
end
local function box(x, y, z, w, h, d, color, name) -- y is its foot
	return part(V3(w, h, d), CF(x, y + h / 2, z), color or THING, name or "Thing")
end
local function disc(x, y, z, r, h, color, name)
	return part(V3(h, r * 2, r * 2), CF(x, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2), color or THING, name or "Thing", Enum.PartType.Cylinder)
end
local function light(x, y, z, range, bright, color)
	local p = box(x, y, z, 0.4, 0.4, 0.4, THING, "Light")
	p.Transparency, p.CanCollide, p.CanQuery = 1, false, false
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Parent = range or 50, bright or 1.2, color or Color3.fromRGB(255, 214, 170), p
	return p
end
local function folder(name)
	bin = Instance.new("Folder")
	bin.Name = name
	bin.Parent = root
end

-- a wall from a to b, standing on y. holes: { along, width, from, to } measured from a and from the floor
local function wall(a, b, y, h, holes, ragged)
	local along = (b - a).Magnitude
	local cf = CFrame.lookAt(V3(a.X, y, a.Z), V3(b.X, y, b.Z))
	local function piece(s, e, lo, hi)
		if e - s > 0.05 and hi - lo > 0.05 then
			part(V3(THICK, hi - lo, e - s), cf * CF(0, (lo + hi) / 2, -(s + e) / 2), WALL, "Wall")
		end
	end
	table.sort(holes, function(p, q) return p[1] < q[1] end)
	local function run(s, e)
		if not ragged then
			piece(s, e, -DEEP, h)
			return
		end
		local n = math.max(1, math.round((e - s) / 9))
		for i = 1, n do
			piece(s + (e - s) * (i - 1) / n, s + (e - s) * i / n, -DEEP, h * (0.55 + 0.45 * math.abs(math.noise(a.X / 7 + i * 0.73, a.Z / 7, 2)) * 2))
		end
	end
	local s = 0
	for _, o in holes do
		run(s, o[1] - o[2] / 2)
		piece(o[1] - o[2] / 2, o[1] + o[2] / 2, -DEEP, o[3])
		if not ragged then
			piece(o[1] - o[2] / 2, o[1] + o[2] / 2, o[4], h)
		end
		s = o[1] + o[2] / 2
	end
	run(s, along)
end

-- r = { name, x, z, width, depth, y, height, roof = flat | gable | nil, ragged, skip = sides left out, doors = { { side, place on that axis, width, height, sill } } }
local function room(r)
	folder(r[1])
	local x, z, w, d, y, h = r[2], r[3], r[4], r[5], r[6], r[7]
	local x0, x1, z0, z1 = x - w / 2, x + w / 2, z - d / 2, z + d / 2
	box(x, y - 2, z, w, 2, d, FLOOR, "Floor")
	local holes = { n = {}, s = {}, w = {}, e = {} }
	for _, o in r.doors or {} do
		local side = o[1]
		table.insert(holes[side], { o[2] - (if side == "n" or side == "s" then x0 else z0), o[3], o[5] or 0, (o[5] or 0) + o[4] })
	end
	for side, ab in { n = { V3(x0, 0, z0), V3(x1, 0, z0) }, s = { V3(x0, 0, z1), V3(x1, 0, z1) }, w = { V3(x0, 0, z0), V3(x0, 0, z1) }, e = { V3(x1, 0, z0), V3(x1, 0, z1) } } do
		if not (r.skip and r.skip:find(side)) then
			wall(ab[1], ab[2], y, h, holes[side], r.ragged)
		end
	end
	if r.roof == "flat" then
		box(x, y + h, z, w + 2, 2, d + 2, ROOF, "Roof")
	elseif r.roof == "gable" then
		local long = w > d
		local half, len = (if long then d else w) / 2 + 2, (if long then w else d) + 4
		for k = -1, 1, 2 do
			local slope = half * math.sqrt(1.64)
			local turn = if long then CF(x, y + h, z) else CF(x, y + h, z) * CFrame.Angles(0, math.pi / 2, 0)
			part(V3(len, 1.5, slope), turn * CF(0, half * 0.4, k * half / 2) * CFrame.Angles(k * math.atan(0.8), 0, 0), ROOF, "Roof")
		end
		for e = -1, 1, 2 do -- the gable ends
			for i = 0, 7 do
				local span = half * 2 * (1 - (i + 1) / 8)
				if long then
					box(x + e * w / 2, y + h + i * half / 10, z, THICK, half / 10, span, WALL, "Gable")
				else
					box(x, y + h + i * half / 10, z + e * d / 2, span, half / 10, THICK, WALL, "Gable")
				end
			end
		end
	end
end

-- a way from a to b with steps where it climbs. o = { h = height of its walls, roof }
local ways = {}
local function way(name, a, b, w, o)
	o = o or {}
	folder(name)
	table.insert(ways, { a, b, w, o.carve, o.h or 0 })
	local flat = V3(b.X - a.X, 0, b.Z - a.Z)
	local len, rise = flat.Magnitude, b.Y - a.Y
	local cf = CFrame.lookAt(V3(a.X, 0, a.Z), V3(b.X, 0, b.Z))
	local n = math.max(1, math.ceil(math.abs(rise)))
	for i = 1, n do
		local top = a.Y + rise * (if n == 1 then 0 elseif rise > 0 then i / n else (i - 1) / n)
		part(V3(w, 4, len / n + 0.1), cf * CF(0, top - 2, -len * (i - 0.5) / n), FLOOR, "Step")
	end
	if not o.h then
		return
	end
	local lo, hi = math.min(a.Y, b.Y) - (o.deep or DEEP), math.max(a.Y, b.Y) + o.h
	for k = -1, 1, 2 do
		if o.roof then
			part(V3(THICK, hi - lo, len), cf * CF(k * (w / 2 + THICK / 2), (lo + hi) / 2, -len / 2), WALL, "Wall")
		else -- a low wall that follows the steps
			local m = math.max(1, math.round(len / 10))
			for i = 1, m do
				part(V3(THICK, o.h + 6, len / m), cf * CF(k * (w / 2 + THICK / 2), a.Y + rise * (i - 0.5) / m + o.h / 2 - 3, -len * (i - 0.5) / m), WALL, "Wall")
			end
		end
	end
	if o.roof then
		part(V3(w + THICK * 2, 1.5, math.sqrt(len * len + rise * rise)), CF(0, o.h + 0.75, 0) * CFrame.lookAt(a:Lerp(b, 0.5), b + (b - a)), ROOF, "Roof")
	end
end

local ROOMS = {
	{ "Throne room", 0, -130, 100, 76, 5, 32, ragged = true, doors = { { "s", 0, 16, 18 }, { "n", 0, 18, 18 }, { "e", -145, 12, 14 } } },
	{ "North cliff", 0, -262, 170, 110, 9, 4, skip = "n", ragged = true, doors = { { "s", 0, 18, 12 } } },
	{ "Training yard", 150, -152, 130, 104, -7, 15, doors = { { "w", -145, 12, 14, 12 }, { "s", 150, 12, 12 }, { "e", -152, 30, 13 } } },
	{ "Armoury", 244, -152, 56, 72, -7, 16, roof = "flat", doors = { { "w", -152, 30, 13 } } },
	{ "Dressing room", 150, -55, 84, 46, -3, 14, roof = "flat", doors = { { "n", 150, 12, 10 }, { "s", 150, 12, 10 } } },
	{ "East corridor", 143, 5, 182, 24, 0, 17, roof = "flat", skip = "w", doors = { { "n", 150, 12, 11 }, { "s", 207, 12, 11 }, { "s", 75, 8, 9, 3 }, { "s", 97, 8, 9, 3 }, { "s", 119, 8, 9, 3 }, { "s", 141, 8, 9, 3 }, { "s", 163, 8, 9, 3 }, { "e", 5, 12, 11, 3 } } },
	{ "Quiet room", 200, 58, 86, 50, -3, 20, roof = "flat", doors = { { "n", 207, 12, 11 }, { "e", 58, 20, 10, 4 } } },
	{ "Library", -120, 75, 92, 66, 0, 32, roof = "gable", doors = { { "e", 54, 14, 14 }, { "s", -120, 10, 10 }, { "e", 100, 10, 11 }, { "s", -158, 9, 9 }, { "w", 75, 14, 14, 15 } } },
	{ "Tobb", -120, 143, 62, 40, -2, 12, roof = "flat", doors = { { "n", -120, 10, 10 }, { "w", 150, 10, 9 } } },
	{ "Dining hall", -218, 168, 100, 58, -2, 20, roof = "gable", doors = { { "e", 150, 10, 9 }, { "n", -235, 12, 12 } } },
	{ "Garden", -245, 62, 92, 104, -4, 9, ragged = true, doors = { { "s", -235, 12, 9 }, { "n", -225, 12, 9 } } },
	{ "Chapel", -150, -20, 100, 58, 3, 30, roof = "gable", doors = { { "e", -10, 14, 16 }, { "w", -5, 8, 10 } } },
	{ "Lower hall", 0, 125, 104, 66, -12, 15, roof = "flat", doors = { { "n", 0, 18, 14 }, { "s", 0, 18, 13 }, { "w", 104, 10, 11 } } },
	{ "Front yard", 0, 215, 130, 62, -12, 12, ragged = true, doors = { { "n", 0, 18, 12 }, { "s", 0, 24, 12 }, { "e", 228, 7, 12 } } },
	{ "Tower", 98, 98, 44, 44, 0, 61.5, doors = { { "w", 92, 10, 11 } } },
	{ "Crypt", -135, 255, 96, 46, -28, 13, roof = "flat", doors = { { "n", -158, 9, 9 }, { "e", 262, 10, 9 } } },
	{ "Sea cave", 160, 285, 96, 46, -44, 16, roof = "flat", doors = { { "w", 285, 12, 11 } } },
}
local HIDDEN = { ["Lower hall"] = -3, Crypt = true, ["Sea cave"] = true } -- below the ground: the height of the land over them, or no say in it

local function ways_()
	local r = { h = 16, roof = true }
	way("Way to the throne room", V3(0, 0, -53), V3(0, 5, -92), 16, { h = 19, roof = true })
	way("Way to the cliff", V3(0, 5, -168), V3(0, 9, -207), 18, { h = 4 })
	way("Way to the balcony", V3(50, 5, -145), V3(84, 5, -145), 12, { h = 14, roof = true })
	way("Way to the dressing room", V3(150, -7, -100), V3(150, -3, -78), 12, { h = 11, roof = true })
	way("Dressing room to corridor", V3(150, -3, -32), V3(150, 0, -7), 12, { h = 12, roof = true })
	way("Way to the quiet room", V3(207, 0, 17), V3(207, -3, 33), 12, { h = 12, roof = true })
	way("Way to the tower", V3(28, 0, 48), V3(76, 0, 92), 11, { h = 3 })
	way("Way to the library", V3(-45, 0, 27), V3(-75, 0, 54), 14, r)
	way("Library to Tobb", V3(-120, 0, 108), V3(-120, -2, 123), 10, { h = 11, roof = true })
	way("Tobb to dining hall", V3(-151, -2, 150), V3(-168, -2, 150), 10, { h = 9, roof = true, deep = 2 }) -- the secret passage runs below
	way("Dining hall to garden", V3(-235, -2, 139), V3(-235, -4, 114), 12, { h = 4 })
	way("Way to the chapel", V3(-53, 0, -2), V3(-100, 3, -10), 14, { h = 17, roof = true })
	way("Chapel to garden, upper", V3(-200, 3, -5), V3(-231, 3, -5), 12, { h = 0.1 })
	way("Chapel to garden, steps", V3(-225, 3, 1), V3(-225, -4, 10.5), 12)
	way("Way to the lower hall", V3(0, 0, 53), V3(0, -12, 92), 18, { h = 15, roof = true })
	way("Library to lower hall", V3(-74, 0, 100), V3(-52, -12, 104), 10, { h = 11, roof = true })
	way("Way to the front yard", V3(0, -12, 158), V3(0, -12, 184), 18, { h = 13, roof = true })
	way("Road to the shore", V3(0, -12, 246), V3(0, -47, 376), 16)
	way("Secret stair", V3(-158, 0, 108), V3(-158, -15, 140), 9, { h = 10, roof = true, carve = true })
	way("Secret passage", V3(-158, -15, 140), V3(-158, -28, 232), 9, { h = 10, roof = true, carve = true })
	way("Crypt to shore", V3(-87, -28, 262), V3(-7, -31, 318), 10)
	way("Broken ledge, upper", V3(65, -12, 228), V3(84, -14, 231), 6)
	way("Broken ledge, lower", V3(93, -17, 234), V3(93, -43, 279), 11)
	way("Ledge to sea cave", V3(90, -44, 285), V3(112, -44, 285), 12)
end

-- the round hall: twelve sides from RoundKit, made by tools/models/hub_round.py
local R, SKY, NIGHT = math.rad, Color3.fromRGB(190, 212, 230), Color3.fromRGB(12, 15, 18)
local MORTAR = Color3.fromRGB(44, 48, 54)
local DOORS, TORN = { [0] = true, [90] = true, [150] = true, [180] = true, [240] = true, [270] = true }, { [0] = true, [300] = true, [330] = true }
local MID = { -- middle of each piece in Blender, which says where its origin is
	Door = { -0.004, 2.617, 17.353 }, Blind = { 0.003, 2.621, 17.344 }, Gallery = { 0, 0.732, 48.106 }, Pier = { 0, -56.534, 30.35 }, Rib = { 0.003, -38.496, 72.386 },
	RibCut = { -0.008, -55.118, 67.36 }, Web = { 0, -37.855, 72.975 }, WebTorn = { 0, -52.761, 69.593 }, Floor = { 28.75, 28.703, -0.357 }, Table = { -0.124, 0.004, 1.78 },
	Roots = { -29.117, 29.777, 54.174 }, Ivy = { 0.027, -0.95, 16.985 }, Crown = { -26.158, 30.171, 101.214 }, Beams = { 0.495, 0.052, 4.592 }, Walk = { 0, 7.25, 15.452 },
	WalkFloor = { 0.001, 7.251, -1.075 }, Steps = { 0, 14.497, 0.803 }, Breach = { 0, -2.731, 25.52 }, Slabs = { 0.001, 37.998, -1.062 }, Tuft = { -0.102, 0.195, 1.543 },
	Carpet = { -0.006, 30, 0.18 }, Bush = { -0.01, -0.287, 1.707 },
}
local LOOK = { Ivy = M.Fabric, Crown = M.Fabric, Tuft = M.Fabric, Bush = M.Fabric, Carpet = M.Fabric, Roots = M.Wood, Beams = M.Wood }
local function piece(name, cf, scale)
	local m = script.Parent.RoundKit:FindFirstChild(name):Clone()
	local q = MID[name]
	m.Anchored, m.CanCollide, m.CanTouch, m.Material = true, false, false, LOOK[name] or M.Concrete
	m.DoubleSided = LOOK[name] == M.Fabric
	m.CFrame = CF(G.origin) * cf * CFrame.Angles(0, math.pi, 0) * CF(V3(-q[1], q[3], q[2]) * (scale or 1))
	m.Size *= scale or 1
	m.Parent = bin
	return m
end
local function unseen(size, cf)
	local p = part(size, cf, WALL, "Solid")
	p.Transparency, p.CastShadow = 1, false
end
local function polar(a, r, y)
	return V3(math.sin(R(a)) * r, y, -math.cos(R(a)) * r)
end
local function fire(at, size, range, bright)
	local p = light(at.X, at.Y + size * 0.6, at.Z, range, bright, Color3.fromRGB(255, 168, 92))
	local f = Instance.new("Attachment")
	f.Name, f.Parent, f.WorldPosition = "Flame", p, G.origin + at
	f:SetAttribute("Size", size)
	f:SetAttribute("Tint", Color3.fromRGB(255, 168, 84))
	f:AddTag("Fire")
	return p
end
local function candles(at, n) -- a few stumps of wax, the tallest one burns
	for i = 1, n do
		local a, h = i * 2.4, 0.5 + (n - i) * 0.28
		disc(at.X + math.cos(a) * 0.32 * (i - 1), at.Y, at.Z + math.sin(a) * 0.32 * (i - 1), 0.2, h, Color3.fromRGB(206, 194, 164), "Candle").CanCollide = false
		if i < 4 then
			local f = fire(at + V3(math.cos(a) * 0.32 * (i - 1), h, math.sin(a) * 0.32 * (i - 1)), 0.5, 16, 0.5)
			f.PointLight.Enabled = i == 1
		end
	end
end
local function shaft(from, to, w0, w1, clear)
	local p = part(V3(0.2, 0.2, 0.2), CF(from), SKY, "Shaft")
	p.Transparency, p.CanCollide = 1, false
	local a, b, m = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
	a.Parent, b.Parent = p, p
	b.WorldPosition = G.origin + to
	m.Attachment0, m.Attachment1, m.FaceCamera, m.Width0, m.Width1 = a, b, true, w0, w1
	m.Texture, m.TextureMode, m.TextureSpeed = "rbxassetid://135507118763183", Enum.TextureMode.Stretch, 0
	m.Color, m.LightEmission, m.LightInfluence = ColorSequence.new(SKY), 0.6, 0
	m.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, clear), NumberSequenceKeypoint.new(0.7, clear + 0.06), NumberSequenceKeypoint.new(1, 1) })
	m.Parent = p
end
local function mist(at, size, rate)
	local p = part(size, CF(at), SKY, "Mist")
	p.Transparency, p.CanCollide, p.CanQuery, p.CastShadow = 1, false, false, false
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(Color3.fromRGB(150, 170, 168)), rate
	e.Size, e.Lifetime, e.Speed, e.SpreadAngle = NumberSequence.new(14, 24), NumberRange.new(9, 14), NumberRange.new(0.3, 1), Vector2.new(180, 20)
	e.Rotation, e.RotSpeed, e.Shape = NumberRange.new(0, 360), NumberRange.new(-5, 5), Enum.ParticleEmitterShape.Box
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.93), NumberSequenceKeypoint.new(0.7, 0.94), NumberSequenceKeypoint.new(1, 1) })
	e.LightInfluence, e.LightEmission = 0.6, 0.1
	e.Parent = p
end
local function basket(at)
	local m = script.Parent.HallKit.FireBasket:Clone()
	m:PivotTo(CF(G.origin + at))
	m.Parent = bin
	fire(at + V3(0, 5.6, 0), 2.6, 26, 1.3)
end
local function round()
	folder("Round hall")
	local earth = disc(0, -2.1, 0, 60, 2, Color3.fromRGB(44, 46, 32), "Earth")
	earth.Material = M.Ground
	unseen(V3(112, 2, 112), CF(0, -1.05, 0))
	for i = 0, 3 do
		piece("Floor", CFrame.Angles(0, R(i * 90), 0))
	end
	for a = 0, 330, 30 do
		local side = CFrame.Angles(0, R(-a), 0)
		local bay, corner, across = side * CF(0, 0, -56), CFrame.Angles(0, R(180 - a - 15), 0), CFrame.Angles(0, R(180 - a), 0)
		piece(if DOORS[a] then "Door" else "Blind", bay)
		piece("Gallery", bay)
		piece("Pier", corner)
		piece(if a == 300 or a == 330 then "RibCut" else "Rib", corner)
		piece(if TORN[a] then "WebTorn" else "Web", across)
		if a == 30 or a == 120 or a == 210 or a == 300 or a == 330 then
			piece("Ivy", bay)
		end
		local foot = if DOORS[a] then 36 else 0 -- behind the walls it is dark
		part(V3(38, 64 - foot, 1), bay * CF(0, foot + (64 - foot) / 2, -10), NIGHT, "Dark")
		for k = -1, 1, 2 do -- mortar, so no light comes through the joints
			part(V3(5.6, 35, 4), bay * CF(k * 13.2, 17.5, -3.6), MORTAR, "Mortar")
			if DOORS[a] then
				part(V3(1, 34, 36), bay * CF(k * 10.3, 17, -20), MORTAR, "Mortar")
				part(V3(11, 1, 30), bay * CF(k * 5, 30.4, -22) * CFrame.Angles(0, 0, R(-k * 52)), MORTAR, "Mortar")
			end
		end
		if DOORS[a] then
			part(V3(6, 2, 30), bay * CF(0, 31.2, -22), MORTAR, "Mortar")
			for k = -1, 1, 2 do
				unseen(V3(7.6, 36, 36), bay * CF(k * 11.9, 18, -18))
			end
			for k = 0, 1 do
				piece("Walk", bay * CF(0, 0, -7 - 14.5 * k))
				if a ~= 0 then
					piece("WalkFloor", bay * CF(0, 0, -7 - 14.5 * k))
				end
			end
			if a ~= 0 then -- the room behind it is not built yet
				part(V3(18, 34, 1), bay * CF(0, 17, -36), NIGHT, "Dark")
				unseen(V3(17, 2, 30), bay * CF(0, -1, -21))
			end
		else
			unseen(V3(30.2, 36, 6), bay * CF(0, 18, -3.2))
		end
		unseen(V3(6, 36, 5), corner * CF(0, 18, 55.5))
	end
	for _, name in { "Table", "Beams", "Roots", "Crown" } do
		piece(name, CF())
	end
	for _, q in { { 8, 53 }, { 352, 53 }, { 345, 45 }, { 322, 39 }, { 300, 46 }, { 290, 52 }, { 52, 53 }, { 20, 16 }, { 205, 17 }, { 100, 16 }, { 110, 52 }, { 128, 52 }, { 170, 50 }, { 218, 52 }, { 315, 30 }, { 335, 34 }, { 15, 25 }, { 62, 28 }, { 95, 36 }, { 142, 30 }, { 188, 22 }, { 232, 31 }, { 262, 24 }, { 280, 38 } } do
		piece("Tuft", CF(polar(q[1], q[2], -0.1)) * CFrame.Angles(0, q[1], 0), 0.8 + q[1] % 7 / 12)
	end
	part(V3(4, 27, 27), CF(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2), WALL, "Solid", Enum.PartType.Cylinder).Transparency = 1
	unseen(V3(13, 14, 7), CF(polar(317, 50, 7)) * CFrame.Angles(0, R(-317), 0))
	fire(V3(0, 2.6, 0), 9, 56, 2.4)
	for _, q in { { 40, 46, 6 }, { 43, 49, 4 }, { 78, 47, 5 }, { 64, 50, 7 }, { 303, 41, 5 }, { 296, 47, 4 }, { 206, 49, 6 }, { 135, 50, 5 }, { 30, 11, 3 }, { 245, 10.6, 4 } } do
		candles(polar(q[1], q[2], if q[2] < 12 then 4 else 0), q[3])
	end
	basket(V3(-12.5, 0, -49))
	basket(V3(12.5, 0, -49))
	mist(V3(0, 5, 0), V3(90, 8, 90), 9)
	mist(V3(0, 50, 0), V3(80, 20, 80), 5)
	light(0, 46, 0, 90, 0.4, SKY)
	shaft(polar(322, 36, 74), V3(2, 0, 2), 16, 40, 0.8)
	shaft(polar(322, 30, 74), V3(10, 0, -6), 6, 14, 0.78)
	local moon = part(V3(1, 1, 1), CFrame.lookAt(polar(322, 34, 58), V3(3, 0, 3)), SKY, "Moon")
	moon.Transparency, moon.CanCollide = 1, false
	local s = Instance.new("SpotLight")
	s.Range, s.Angle, s.Brightness, s.Color, s.Shadows, s.Face, s.Parent = 120, 62, 5, SKY, true, Enum.NormalId.Front, moon
end

-- what you see of the throne room and the cliff from the round hall
local function north()
	folder("North")
	piece("Steps", CF(0, 0, -63))
	piece("Slabs", CF(0, 5, -92))
	piece("Carpet", CF(0, 5, -92))
	piece("Breach", CF(0, 5, -168))
	for i = 0, 4 do
		unseen(V3(17, 2, 6.2), CF(0, 1.25 * math.min(4, i) - 1, -66.1 - 6.2 * i))
	end
	unseen(V3(70, 2, 84), CF(0, 4, -134))
	for k = -1, 1, 2 do
		part(V3(1, 50, 78), CF(32 * k, 29, -131), NIGHT, "Dark")
	end
	part(V3(65, 1, 60), CF(0, 54, -121), NIGHT, "Dark")
	for _, q in { { -13, -177, 1.7 }, { 14, -178, 1.9 }, { -9, -190, 1.3 }, { 12, -196, 1.5 }, { -17, -164, 1 }, { 18, -163, 1.1 } } do
		piece("Bush", CF(q[1], if q[2] > -168 then 5 else 7.5, q[2]) * CFrame.Angles(0, q[1], 0), q[3])
	end
	for i = 0, 17 do
		piece("Tuft", CF((i * 7.3) % 26 - 13, if i < 7 then 5 else 7.5, if i < 7 then -158 - i else -172 - i * 1.3) * CFrame.Angles(0, i, 0), 1.1 + i % 3 * 0.3)
	end
	light(0, 24, -184, 110, 3, SKY)
	light(0, 14, -98, 44, 1.2, SKY)
	shaft(V3(6, 44, -176), V3(-2, 4, -100), 14, 26, 0.74)
	mist(V3(0, 9, -140), V3(40, 8, 60), 6)
	local tree = workspace.Hall.Props.GoldB:Clone()
	tree:ScaleTo(tree:GetScale() * 1.5)
	tree:PivotTo(CF(G.origin) * CF(0, 9, -262))
	tree.Parent = bin
end

local function things()
	folder("Things")
	box(-26, 5, -156, 9, 14, 7, THING, "Throne")
	for k = -1, 1, 2 do
		for i = 0, 2 do
			box(34 * k, 5, -152 + i * 22, 5, if (i + k) % 2 == 0 then 24 else 12, 5)
		end
	end
	disc(0, 9, -290, 4, 30, THING, "Tree")
	part(V3(52, 30, 52), CF(0, 46, -290), THING, "Tree", Enum.PartType.Ball)
	disc(150, -7, -152, 22, 1, THING, "Ring")
	box(92, 4, -152, 14, 1, 30, FLOOR, "Balcony")
	for i = 1, 11 do
		box(92, -7, -137 + i * 2, 12, 12 - i, 2, FLOOR, "Step")
	end
	for i = 0, 3 do
		box(196, -7, -192 + i * 9, 2, 6, 2, THING, "Target")
		box(200, -7, -126 + i * 6, 2, 6, 2, THING, "Straw figure")
	end
	box(104, -7, -194, 6, 8, 6, THING, "Proving stone")
	for i = 0, 4 do
		box(266, -7, -180 + i * 14, 4, 8, 9, THING, "Rack")
	end
	box(112, -3, -55, 1, 10, 14, THING, "Mirror")
	for i = 0, 3 do
		box(80 + i * 42, 2, -6, 12, 9, 1, THING, "Story")
	end
	disc(200, -3, 60, 10, 2.5, THING, "Water table")
	-- library: shelves below, a gallery all round above
	for i = 0, 4 do
		box(-150 + i * 14, 0, 84, 3, 11, 22, THING, "Shelf")
	end
	box(-120, 14, 47, 92, 1, 10, FLOOR, "Gallery")
	box(-161, 14, 75, 10, 1, 66, FLOOR, "Gallery")
	box(-120, 14, 104, 92, 1, 8, FLOOR, "Gallery")
	for i = 1, 15 do
		box(-88 - i * 2, 0, 57, 2, i, 7, FLOOR, "Step")
	end
	box(-163.2, 0, 106, 1, 9, 6, THING, "Bookcase, pushed aside")
	box(-120, -2, 156, 26, 4, 4, THING, "Counter")
	box(-218, -2, 172, 60, 3, 9, THING, "Long table")
	box(-265, -2, 168, 5, 14, 18, THING, "Fireplace")
	for i = 0, 8 do
		box(-278 + (i % 3) * 13, -4, 26 + (i // 3) * 13, 4, 5, 1.5, THING, "Grave")
	end
	disc(-222, -4, 84, 15, 0.6, THING, "Pond")
	box(-188, 3, -32, 6, 5, 16, THING, "Altar")
	for i = 0, 4 do
		for k = 0, 1 do
			box(-172 + i * 12, 3, -36 + k * 32, 3, 3, 14, THING, "Bench")
		end
	end
	box(50, -10, 125, 1, 10, 44, THING, "Memory wall")
	for i = 0, 5 do
		box(-40 + i * 16, -12, 152, 4, 5, 4, THING, "Trophy")
	end
	for k = -1, 1, 2 do
		box(15 * k, -12, 246, 7, 24, 7, THING, "Gate")
	end
	box(0, 8, 246, 24, 5, 5, THING, "Gate")
	-- tower: a broken stair round the inside, two gaps to jump
	local y = 0
	for side = 0, 11 do
		local cf = CF(98, 0, 98) * CFrame.Angles(0, -math.pi / 2 * (side + 1), 0)
		for i = 0, 9 do
			y += 0.5
			if not ((side == 4 or side == 8) and i > 2 and i < 6) then
				part(V3(3.5, 1, 8), cf * CF(-15 + i * 3.4, y - 0.5, -17), FLOOR, "Step")
			end
		end
	end
	box(98, 59, 103, 42, 1, 32, FLOOR, "Top")
	box(0, -48, 400, 30, 1, 50, FLOOR, "Quay")
	box(27, -52, 405, 18, 10, 52, THING, "Ship")
	box(27, -42, 405, 2, 44, 2, THING, "Mast")
	for i = 0, 2 do
		box(-160 + i * 24, -28, 268, 7, 4, 12, THING, "Tomb")
	end
	disc(176, -44, 285, 15, 0.6, THING, "Pool")
	local LIGHTS = { { 0, 24, -130 }, { 0, 24, -270, 60 }, { 150, 8, -152, 60 }, { 244, 5, -152, 40 }, { 150, 7, -55, 40 }, { 226, 11, 5, 44, 2 }, { 200, 12, 58, 50, 1, Color3.fromRGB(150, 196, 220) }, { -120, 24, 75, 56 }, { -120, 7, 140, 34, 1.6 }, { -250, 8, 168, 46, 2 }, { -200, 12, 168, 40 }, { -245, 10, 62, 54, 0.8 }, { -150, 22, -20, 56 }, { 0, 0, 125, 52 }, { -34, 0, 125, 34 }, { 34, 0, 125, 34 }, { 0, 6, 222, 60 }, { 98, 20, 98, 44 }, { 98, 50, 98, 44 }, { -158, -20, 190, 22, 0.8 }, { -135, -19, 255, 46, 0.8 }, { 165, -34, 285, 50, 0.9, Color3.fromRGB(150, 196, 220) }, { -81, -6, 102, 22, 0.8 }, { 0, -4, 74, 30, 0.8 } }
	for _, l in LIGHTS do
		light(l[1], l[2], l[3], l[4], l[5], l[6])
	end
end

------------------------------------------------------------------- the island
local n = math.noise
local function road(z)
	return -12 - (z - 246) * 0.27
end
local function height(x, z)
	local sum, all, pad = 0, 0, nil
	for _, r in ROOMS do
		local dx, dz = math.abs(x - r[2]) - r[4] / 2, math.abs(z - r[3]) - r[5] / 2
		local d, over = math.max(dx, dz), HIDDEN[r[1]]
		if d < 3 and over ~= true then
			pad = r[6] - 4
		end
		if over ~= true then
			local w = 1 / (math.sqrt(math.max(dx, 0) ^ 2 + math.max(dz, 0) ^ 2) + 2) ^ 3
			sum, all = sum + w * ((over or r[6]) - 1.5), all + w
		end
	end
	if x * x + z * z < 59 ^ 2 then
		pad = -4
	end
	local w = 1 / (math.max(0, math.sqrt(x * x + z * z) - 56) + 2) ^ 3
	local h = (sum - 1.5 * w) / (all + w) + 1.6 * n(x / 30, z / 30, 3)
	if z > 246 then
		h = math.min(h, road(z) + 2 + math.max(0, math.abs(x) - 14) * 0.22)
	end
	h = pad or h
	for _, p in ways do
		local a, b = p[1], p[2]
		local flat = V3(b.X - a.X, 0, b.Z - a.Z)
		local t = math.clamp(V3(x - a.X, 0, z - a.Z):Dot(flat) / flat:Dot(flat), 0, 1)
		if not p[4] and (V3(x, 0, z) - V3(a.X, 0, a.Z) - flat * t).Magnitude < p[3] / 2 + 7 then
			h = math.min(h, a.Y + (b.Y - a.Y) * t - 4)
		end
	end
	local a = math.atan2(z, x)
	local reach = (math.abs(x) / 330) ^ 2.6 + (math.abs(z) / (if z < 0 then 334 else 392)) ^ 2.6
	local r = math.sqrt(x * x + z * z)
	local out = r - r / math.max(reach, 1e-4) ^ (1 / 2.6) - 12 * n(math.cos(a) * 2.2, math.sin(a) * 2.2, 7)
	if out > 0 then
		h = math.min(h, h - out * 2.6 - 6 * n(x / 14, z / 14, 5))
	end
	return h
end
local function land()
	local T = workspace.Terrain
	local Y0, NY = -80, 27
	for bx = -5, 4 do
		for bz = -5, 5 do
			local X0, Z0 = bx * 80, bz * 80
			local mats, occ = {}, {}
			for i = 1, 20 do
				mats[i], occ[i] = {}, {}
				local cols = {}
				for k = 1, 20 do
					cols[k] = height(X0 + i * 4 - 2, Z0 + k * 4 - 2)
				end
				for j = 1, NY do
					mats[i][j], occ[i][j] = {}, {}
					local y = Y0 + j * 4 - 2
					for k = 1, 20 do
						local f = math.clamp((cols[k] - y) / 4 + 0.5, 0, 1)
						local sea = y > -68 and y < -56
						mats[i][j][k] = if f > 0 then M.Slate elseif sea then M.Water else M.Air
						occ[i][j][k] = if f > 0 then f elseif sea then 1 else 0
					end
				end
			end
			local a = G.origin + V3(X0, Y0, Z0)
			T:WriteVoxels(Region3.new(a, a + V3(80, NY * 4, 80)), 4, mats, occ)
			task.wait()
		end
	end
	local function hollow(cf, size)
		T:FillBlock(CF(G.origin) * cf, size, M.Air)
	end
	for _, r in ROOMS do
		if HIDDEN[r[1]] == true then
			hollow(CF(r[2], r[6] + r[7] / 2, r[3]), V3(r[4] + 7, r[7] + 7, r[5] + 7))
		end
	end
	for _, p in ways do
		if p[4] then
			local a, b = p[1], p[2]
			hollow(CF(0, p[5] / 2, 0) * CFrame.lookAt(a:Lerp(b, 0.5), b), V3(p[3] + 8, p[5] + 8, (b - a).Magnitude + 2))
		end
	end
end

function G.build(what)
	for _, place in { workspace, script.Parent } do
		local was = place:FindFirstChild("HubRooms")
		if was then
			was:Destroy()
		end
	end
	table.clear(ways)
	root = Instance.new("Folder")
	root.Name = "HubRooms"
	root:SetAttribute("Arrive", CF(G.origin + V3(0, -8, 236)))
	round()
	if what == "measures" then -- the rooms that are not built yet, as plain sizes
		for _, r in ROOMS do
			room(r)
		end
		things()
		ways_()
	else
		north()
	end
	root.Parent = script.Parent
	if what ~= "noland" then
		land()
	end
	return #root:GetDescendants()
end
return G
