-- Edit-time builder of the new hub, see vault New Hub. Built: the round hall and what it shows to the north. Not used at runtime.
-- All places are in studs from the round table: x east, z south, y up from its floor.
local G = {}
G.origin = require(game:GetService("ReplicatedStorage").Shared.Data).Hub.origin
local V3, CF, M = Vector3.new, CFrame.new, Enum.Material
local flame = require(script.Parent.HallGen).flame
local MORTAR = Color3.fromRGB(44, 48, 54)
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
	return part(V3(w, h, d), CF(x, y + h / 2, z), color, name)
end
local function disc(x, y, z, r, h, color, name)
	return part(V3(h, r * 2, r * 2), CF(x, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2), color, name, Enum.PartType.Cylinder)
end
local function light(x, y, z, range, bright, color)
	local p = box(x, y, z, 0.4, 0.4, 0.4, MORTAR, "Light")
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

local ROOMS = { -- name, x, z, width, depth, floor, height
	{ "Throne room", 0, -130, 100, 76, 5, 32 },
	{ "North cliff", 0, -262, 170, 110, 9, 4 },
	{ "Training yard", 150, -152, 130, 104, -7, 15 },
	{ "Armoury", 244, -152, 56, 72, -7, 16 },
	{ "Dressing room", 150, -55, 84, 46, -3, 14 },
	{ "East corridor", 143, 5, 182, 24, 0, 17 },
	{ "Quiet room", 200, 58, 86, 50, -3, 20 },
	{ "Library", -120, 75, 92, 66, 0, 32 },
	{ "Tobb", -120, 143, 62, 40, -2, 12 },
	{ "Dining hall", -218, 168, 100, 58, -2, 20 },
	{ "Garden", -245, 62, 92, 104, -4, 9 },
	{ "Chapel", -150, -20, 100, 58, 3, 30 },
	{ "Lower hall", 0, 125, 104, 66, -12, 15 },
	{ "Front yard", 0, 215, 130, 62, -12, 12 },
	{ "Tower", 98, 98, 44, 44, 0, 61.5 },
	{ "Crypt", -135, 255, 96, 46, -28, 13 },
	{ "Sea cave", 160, 285, 96, 46, -44, 16 },
}
local HIDDEN = { ["Lower hall"] = -3, Crypt = true, ["Sea cave"] = true } -- below the ground: the height of the land over them, or no say in it

local WAYS = { -- from, to, width, goes through rock, height
	{ V3(0, 0, -53), V3(0, 5, -92), 16, false, 19 }, -- Way to the throne room
	{ V3(0, 5, -168), V3(0, 9, -207), 18, false, 4 }, -- Way to the cliff
	{ V3(50, 5, -145), V3(84, 5, -145), 12, false, 14 }, -- Way to the balcony
	{ V3(150, -7, -100), V3(150, -3, -78), 12, false, 11 }, -- Way to the dressing room
	{ V3(150, -3, -32), V3(150, 0, -7), 12, false, 12 }, -- Dressing room to corridor
	{ V3(207, 0, 17), V3(207, -3, 33), 12, false, 12 }, -- Way to the quiet room
	{ V3(28, 0, 48), V3(76, 0, 92), 11, false, 3 }, -- Way to the tower
	{ V3(-45, 0, 27), V3(-75, 0, 54), 14, false, 16 }, -- Way to the library
	{ V3(-120, 0, 108), V3(-120, -2, 123), 10, false, 11 }, -- Library to Tobb
	{ V3(-151, -2, 150), V3(-168, -2, 150), 10, false, 9 }, -- Tobb to dining hall
	{ V3(-235, -2, 139), V3(-235, -4, 114), 12, false, 4 }, -- Dining hall to garden
	{ V3(-53, 0, -2), V3(-100, 3, -10), 14, false, 17 }, -- Way to the chapel
	{ V3(-200, 3, -5), V3(-231, 3, -5), 12, false, 0.1 }, -- Chapel to garden, upper
	{ V3(-225, 3, 1), V3(-225, -4, 10.5), 12, false, 0 }, -- Chapel to garden, steps
	{ V3(0, 0, 53), V3(0, -12, 92), 18, false, 15 }, -- Way to the lower hall
	{ V3(-74, 0, 100), V3(-52, -12, 104), 10, false, 11 }, -- Library to lower hall
	{ V3(0, -12, 158), V3(0, -12, 184), 18, false, 13 }, -- Way to the front yard
	{ V3(0, -12, 246), V3(0, -47, 376), 16, false, 0 }, -- Road to the shore
	{ V3(-158, 0, 108), V3(-158, -15, 140), 9, true, 10 }, -- Secret stair
	{ V3(-158, -15, 140), V3(-158, -28, 232), 9, true, 10 }, -- Secret passage
	{ V3(-87, -28, 262), V3(-7, -31, 318), 10, false, 0 }, -- Crypt to shore
	{ V3(65, -12, 228), V3(84, -14, 231), 6, false, 0 }, -- Broken ledge, upper
	{ V3(93, -17, 234), V3(93, -43, 279), 11, false, 0 }, -- Broken ledge, lower
	{ V3(90, -44, 285), V3(112, -44, 285), 12, false, 0 }, -- Ledge to sea cave
}

-- the round hall: twelve sides from RoundKit, made by tools/models/hub_round.py
local R, SKY, NIGHT = math.rad, Color3.fromRGB(190, 212, 230), Color3.fromRGB(12, 15, 18)
local DOORS, TORN = { [0] = true, [90] = true, [150] = true, [180] = true, [240] = true, [270] = true }, { [0] = true, [300] = true, [330] = true }
local LOFT = { [0] = 1.1, [30] = 0.5, [60] = 0.8, [90] = 0.5, [240] = 0.7, [270] = 0.5, [300] = 1, [330] = 1.2 } -- light behind the upper arches
local MID = { -- middle of each piece in Blender, which says where its origin is
	Door = { -0.004, 2.617, 17.353 }, Blind = { 0.003, 2.621, 17.344 }, Gallery = { 0, 0.732, 48.106 }, Pier = { 0, -56.534, 30.35 }, Rib = { 0.003, -38.496, 72.386 },
	RibCut = { -0.008, -55.118, 67.36 }, Web = { 0, -37.855, 72.975 }, WebTorn = { 0, -52.761, 69.593 }, Floor = { 28.75, 28.703, -0.357 }, Table = { -0.124, 0.004, 1.78 },
	Roots = { -29.117, 29.777, 54.174 }, Ivy = { 0.027, -0.95, 16.985 }, Crown = { -26.158, 30.171, 101.214 }, Beams = { 0.495, 0.052, 4.592 }, Doors = { 0, 0.2, 14.875 },
	SmallBell = { 0.143, -0.01, 5.976 }, Walk = { 0, 7.25, 15.452 }, WalkFloor = { 0.001, 7.251, -1.075 }, Steps = { 0, 14.497, 0.803 }, Breach = { 0, -2.731, 25.52 },
	Slabs = { 0.001, 37.998, -1.062 }, Tuft = { 0.04, -0.302, 1.299 }, Carpet = { -0.008, 30, 0.18 }, Sward = { -0.114, 0.149, 0.815 },
	Fern = { -0.066, -0.206, 0.881 }, Rubble = { -0.651, -2.8, 1.948 }, Banner = { 0.002, -0.002, -9.706 }, Loft = { -0.004, 6.118, 47.996 }, Bush = { -0.01, -0.287, 1.707 },
}
local LOOK = { Ivy = M.Fabric, Crown = M.Fabric, Tuft = M.Fabric, Sward = M.Fabric, Fern = M.Fabric, Banner = M.Fabric, Bush = M.Fabric, Carpet = M.Fabric, Roots = M.Wood, Doors = M.Wood, Beams = M.Wood }
local BOTH = { Tuft = true, Sward = true, Fern = true } -- the model already has both sides of each blade
local function piece(name, cf, scale)
	local m = script.Parent.RoundKit:FindFirstChild(name):Clone()
	local q = MID[name]
	m.Anchored, m.CanCollide, m.CanTouch, m.Material = true, false, false, LOOK[name] or M.Concrete
	m.CastShadow = not BOTH[name]
	m.DoubleSided = LOOK[name] == M.Fabric and not BOTH[name]
	m.CFrame = CF(G.origin) * cf * CFrame.Angles(0, math.pi, 0) * CF(V3(-q[1], q[3], q[2]) * (scale or 1))
	m.Size *= scale or 1
	m.Parent = bin
	return m
end
local function unseen(size, cf)
	local p = part(size, cf, MORTAR, "Solid")
	p.Transparency, p.CastShadow = 1, false
end
local function polar(a, r, y)
	return V3(math.sin(R(a)) * r, y, -math.cos(R(a)) * r)
end
local function fire(at, size, range, bright)
	local p = light(at.X, at.Y + size * 0.6, at.Z, range, bright, Color3.fromRGB(255, 168, 92))
	flame(p, G.origin + at, size)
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
local PATH = { V3(13, 0, 40), V3(19, 0, 6), V3(14, 0, -18), V3(0, 0, -56) } -- from where players appear to the way out
local function free(p, a, r)
	for i = 1, #PATH - 1 do
		local from, way = PATH[i], PATH[i + 1] - PATH[i]
		if (from + way * math.clamp((p - from):Dot(way) / way:Dot(way), 0, 1) - p).Magnitude < 5.5 then
			return false
		end
	end
	for door in DOORS do
		if r > 28 and math.abs((a - door + 180) % 360 - 180) < 11 then
			return false
		end
	end
	return r > 15 and (p - polar(255, 40, 0)).Magnitude > 8
end
local function growth() -- thick along the wall and where the light falls in, a little in the cracks
	local rng = Random.new(5)
	local function grow(a, r, kinds)
		local p = polar(a, r, -0.1)
		if free(p, a % 360, r) then
			piece(kinds[rng:NextInteger(1, #kinds)], CF(p) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), rng:NextNumber(0.75, 1.3))
		end
	end
	for a = 0, 355, 5 do
		grow(a + rng:NextNumber(-2, 2), rng:NextNumber(50, 53.5), { "Tuft", "Sward", "Sward", "Fern" })
	end
	for _ = 1, 44 do
		grow(rng:NextNumber(284, 346), rng:NextNumber(17, 48), { "Sward", "Sward", "Tuft", "Fern" })
	end
	for _ = 1, 26 do
		grow(rng:NextNumber(0, 360), rng:NextNumber(20, 47), { "Sward", "Tuft" })
	end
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
		piece("Loft", bay)
		if LOFT[a] then
			local at = (bay * CF(0, 46, -5.5)).Position
			light(at.X, at.Y, at.Z, 20, LOFT[a], if a == 60 or a == 240 or a == 90 then Color3.fromRGB(255, 176, 104) else SKY)
			piece("Fern", bay * CF(if a % 60 == 0 then 6 else -6, 35, -5))
		end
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
				piece("Doors", bay * CF(0, 0, -34))
				part(V3(18, 34, 1), bay * CF(0, 17, -36), NIGHT, "Dark")
				basket((bay * CF(5, 0, -17)).Position)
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
	growth()
	for _, q in { { 30, 51 }, { 120, 51 }, { 210, 50 }, { 298, 51 } } do
		piece("Rubble", CF(polar(q[1], q[2], 0)) * CFrame.Angles(0, R(-q[1]), 0))
		unseen(V3(9, 4, 4), CF(polar(q[1], q[2] + 1, 1)) * CFrame.Angles(0, R(-q[1]), 0))
	end
	for _, q in { 15, 75, 105, 225, 285, 345 } do
		piece("Banner", CF(polar(q, 52.4, 33.5)) * CFrame.Angles(0, R(-q), 0))
	end
	part(V3(4, 27, 27), CF(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2), MORTAR, "Solid", Enum.PartType.Cylinder).Transparency = 1
	unseen(V3(13, 14, 7), CF(polar(317, 50, 7)) * CFrame.Angles(0, R(-317), 0))
	fire(V3(0, 2.6, 0), 9, 56, 2.4)
	for _, q in { { 40, 46, 6 }, { 43, 49, 4 }, { 78, 47, 5 }, { 64, 50, 7 }, { 303, 41, 5 }, { 296, 47, 4 }, { 206, 49, 6 }, { 135, 50, 5 }, { 30, 11, 3 }, { 245, 10.6, 4 } } do
		candles(polar(q[1], q[2], if q[2] < 12 then 4 else 0), q[3])
	end
	piece("SmallBell", CF(polar(255, 40, 0)) * CFrame.Angles(0, R(-255), 0))
	unseen(V3(11, 4, 9), CF(polar(255, 40, 2)) * CFrame.Angles(0, R(-255), 0))
	local amber = Color3.fromRGB(255, 190, 120)
	light(polar(255, 32, 0).X, 9, polar(255, 32, 0).Z, 30, 1.2, amber)
	light(polar(58, 37, 0).X, 9, polar(58, 37, 0).Z, 34, 1.1, amber)
	candles(polar(249, 35, 0), 6)
	candles(polar(262, 36, 0), 4)
	basket(V3(-12.5, 0, -49))
	basket(V3(12.5, 0, -49))
	mist(V3(0, 5, 0), V3(90, 8, 90), 9)
	mist(V3(0, 50, 0), V3(80, 20, 80), 5)
	light(0, 46, 0, 90, 0.28, SKY)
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
	for k = -1, 1, 2 do -- as far as you can walk until the cliff is built
		unseen(V3(26, 60, 4), CF(22 * k, 30, -169))
		unseen(V3(2, 60, 76), CF(30 * k, 34, -208))
	end
	unseen(V3(62, 60, 2), CF(0, 34, -244))
	light(0, 24, -184, 110, 3, SKY)
	light(0, 14, -98, 44, 1.2, SKY)
	shaft(V3(6, 44, -176), V3(-2, 4, -100), 14, 26, 0.74)
	mist(V3(0, 9, -140), V3(40, 8, 60), 6)
	local tree = workspace.Hall.Props.GoldB:Clone()
	tree:ScaleTo(tree:GetScale() * 1.5)
	tree:PivotTo(CF(G.origin) * CF(0, 9, -262))
	tree.Parent = bin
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
	for _, p in WAYS do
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
	for _, p in WAYS do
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
	root = Instance.new("Folder")
	root.Name = "HubRooms"
	root:SetAttribute("Arrive", CF(G.origin + V3(0, -8, 236)))
	round()
	north()
	root.Parent = script.Parent
	if what ~= "noland" then
		land()
	end
	return #root:GetDescendants()
end
return G
