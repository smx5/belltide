-- Edit-time builder of the new hub, see vault New Hub. Built: the round hall and what it shows to the north. Not used at runtime.
-- All places are in studs from the round table: x east, z south, y up from its floor.
local G = {}
local HUB = require(game:GetService("ReplicatedStorage").Shared.Data).Hub
G.origin = HUB.origin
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
local FALLEN, FIGURE = { [30] = true, [210] = true, [330] = true }, { [60] = "Figure", [120] = "FigureBroken", [300] = "Figure" } -- what stands in the walled-up arches
local OVER = { [0] = "Drape", [30] = "Creepers", [60] = "Drape", [90] = "Creepers", [180] = "Drape", [240] = "Drape", [300] = "Creepers", [330] = "Creepers" } -- hangs over the rail above
local MID = { -- middle of each piece in Blender, which says where its origin is
	Door = { -0.004, 2.617, 17.353 }, Niche = { 0.003, 2.742, 17.344 }, Broken = { 0.008, 0.225, 17.351 }, Gallery = { 0.001, 0.721, 48.107 }, Pier = { 0, -56.534, 30.35 }, Rib = { 0.003, -38.496, 72.386 },
	RibCut = { -0.008, -55.118, 67.36 }, Web = { 0, -37.855, 72.975 }, WebTorn = { 0, -52.761, 69.593 }, Floor = { 28.75, 28.75, -0.251 }, Table = { 0.196, 0.006, 1.78 },
	Roots = { -24.699, 29.572, 53.249 }, Ivy = { -0.215, -0.9, 17.18 }, Crown = { -25.961, 28.322, 99.757 }, Beams = { 0.194, -0.122, 4.748 }, Doors = { 0, 0.2, 14.875 },
	SmallBell = { 0.143, -0.01, 5.976 }, Walk = { 0, 7.25, 15.452 }, WalkFloor = { 0.001, 7.251, -1.075 }, Steps = { 0, 14.497, 0.803 }, Sward = { 0.021, -0.17, 0.894 },
	Fern = { -0.384, -0.007, 0.937 }, Rubble = { -0.113, -2.539, 1.957 }, Banner = { 0.002, -0.002, -11.451 }, Loft = { 0, 8.043, 47.588 }, Bush = { 0.252, 0.226, 1.401 },
	Weed = { -0.67, 0.027, 2.578 }, Planks = { -0.163, -0.307, 0.105 }, Shards = { -0.673, 0.183, 0.022 }, Chair = { 0.003, -0.117, 4.64 }, Tableware = { 0.035, 0, 0.75 },
	Figure = { 0.017, -0.17, 8.694 }, FigureBroken = { 0.826, -0.877, 5.986 }, Drape = { 0.003, -0.689, -6.13 }, Creepers = { -0.287, 0.487, -8.103 },
}
for name, q in { -- the throne room, tools/models/hub_throne.py
	Arcade = { -0.002, 1.394, 39.476 }, ArcadeTorn = { -0.009, 1.376, 36.319 }, Column = { 0.05, 2.073, 23.831 }, Vault = { 0, 8.5, 60.781 }, VaultTorn = { 0, 8.5, 60.781 },
	VaultRib = { 10.899, 0, 59.923 }, RibStub = { 19.344, 0, 54.057 }, Aisle = { 0.008, 1.467, 16.006 }, AisleTorn = { -0.014, -3.382, 11.4 }, AisleRoof = { 10.5, 8.5, 33.294 },
	DoorWall = { 0, 0.33, 36.775 }, EndWall = { 0.001, -3.267, 28.344 }, NaveFloor = { 0, 9.5, -0.206 }, BrokenSteps = { 0.002, 12.515, 1.573 }, Throne = { -0.47, -2.197, 12.428 },
	Grip = { -0.919, -4.246, 10.159 }, Tree = { 5.788, -5.097, 25.545 }, Bench = { 0.008, -0.006, 1.189 }, FallenColumn = { 1.466, -0.023, 1.913 }, LongCarpet = { 0.015, 32, 0.14 },
	TreeLeaves = { 4.2, -8.994, 39.203 },
} do
	MID[name] = q
end
for name, q in { -- the cliff, tools/models/hub_cliff.py
	GoldTree = { -6.701, -6.359, 32.932 }, GoldLeavesW = { -31.331, -4.65, 47.951 }, GoldLeavesE = { 23.652, -8.856, 51.186 }, GoldFall = { 0.122, 0.6, 0.094 }, TreeRing = { -0.004, -7.729, -0.283 },
	Marker = { 0.009, 0, 1.679 }, Parapet = { 1.462, -1.923, 2.213 }, Buttress = { 0, 5.681, 22.582 }, Crag = { 0.637, -0.92, 2.118 },
} do
	MID[name] = q
end
local LOOK = {
	GoldTree = M.Wood, GoldLeavesW = M.Fabric, GoldLeavesE = M.Fabric, GoldFall = M.Fabric,
	Ivy = M.Fabric, Crown = M.Fabric, Sward = M.Fabric, Fern = M.Fabric, Weed = M.Fabric, Bush = M.Fabric, Banner = M.Fabric, Drape = M.Fabric,
	TreeLeaves = M.Fabric, LongCarpet = M.Fabric, Tree = M.Wood, Grip = M.Wood, AisleRoof = M.Wood,
	Roots = M.Wood, Creepers = M.Wood, Doors = M.Wood, Beams = M.Wood, Planks = M.Wood, Chair = M.Wood,
}
local THIN = { Ivy = true, Crown = true, Banner = true, Drape = true, TreeLeaves = true, LongCarpet = true, Weed = true, GoldLeavesW = true, GoldLeavesE = true, GoldFall = true } -- one skin, seen from both sides
local SHADE = {} -- only what stands free throws a shadow, walls and plants would cost twice
for _, name in { "Table", "Beams", "Roots", "Pier", "Web", "WebTorn", "Banner", "Chair", "Figure", "FigureBroken", "SmallBell" } do
	SHADE[name] = true
end
for _, name in { "Arcade", "ArcadeTorn", "Column", "Vault", "VaultTorn", "EndWall", "Throne", "Grip", "Tree", "TreeLeaves", "FallenColumn", "Bench", "GoldTree", "GoldLeavesW", "GoldLeavesE", "Marker", "Parapet", "Buttress", "Crag" } do
	SHADE[name] = true
end
local function piece(name, cf, scale)
	local m
	for _, kit in { "RoundKit", "ThroneKit", "CliffKit" } do
		m = m or script.Parent[kit]:FindFirstChild(name)
	end
	m = m:Clone()
	local q = MID[name]
	m.Anchored, m.CanCollide, m.CanTouch, m.Material = true, false, false, LOOK[name] or M.Concrete
	m.CastShadow, m.DoubleSided = SHADE[name] == true, THIN[name] == true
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
			local f = fire(at + V3(math.cos(a) * 0.32 * (i - 1), h, math.sin(a) * 0.32 * (i - 1)), 0.36, 13, 0.34)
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
local function basket(at, bright)
	local m = script.Parent.HallKit.FireBasket:Clone()
	m:PivotTo(CF(G.origin + at))
	m.Parent = bin
	fire(at + V3(0, 5.6, 0), 2.2, 24, bright)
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
	for _, q in HUB.heroes do
		if (q.pos - p).Magnitude < 5 then
			return false
		end
	end
	return r > 15 and (p - polar(255, 40, 0)).Magnitude > 8
end
local function growth() -- thick along the wall, at the columns and where the light falls in, nothing in the open
	local rng = Random.new(5)
	local function grow(a, r, kinds)
		local p = polar(a, r, -0.1)
		if free(p, a % 360, r) then
			piece(kinds[rng:NextInteger(1, #kinds)], CF(p) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), rng:NextNumber(0.95, 1.6))
		end
	end
	for a = 0, 356, 4 do
		grow(a + rng:NextNumber(-2, 2), rng:NextNumber(50, 53), { "Bush", "Bush", "Weed", "Weed", "Fern", "Sward" })
	end
	for a = 15, 345, 30 do
		for k = -1, 1, 2 do
			grow(a + k * rng:NextNumber(5, 7), rng:NextNumber(47, 50), { "Bush", "Weed", "Weed" })
		end
	end
	for _ = 1, 26 do
		grow(rng:NextNumber(286, 344), rng:NextNumber(35, 50), { "Bush", "Weed", "Fern", "Sward" })
	end
	for _, q in { { 168, 27 }, { 196, 35 }, { 118, 32 }, { 62, 25 }, { 262, 24 }, { 24, 34 }, { 228, 44 }, { 346, 30 }, { 142, 45 } } do
		piece("Planks", CF(polar(q[1], q[2], 0)) * CFrame.Angles(0, q[1], 0), rng:NextNumber(0.9, 1.25))
	end
	for i = 1, 20 do
		local a, r = i * 47 % 360, 18 + i * 13 % 31
		if free(polar(a, r, 0), a, r) then
			piece("Shards", CF(polar(a, r, 0)) * CFrame.Angles(0, i, 0), rng:NextNumber(0.8, 1.2))
		end
	end
end
local function round()
	folder("Round hall")
	local earth = disc(0, -2.1, 0, 78, 2, Color3.fromRGB(34, 34, 26), "Earth")
	earth.Material = M.Ground
	unseen(V3(112, 2, 112), CF(0, -1.05, 0))
	for i = 0, 3 do
		piece("Floor", CFrame.Angles(0, R(i * 90), 0))
	end
	for a = 0, 330, 30 do
		local side = CFrame.Angles(0, R(-a), 0)
		local bay, corner, across = side * CF(0, 0, -56), CFrame.Angles(0, R(180 - a - 15), 0), CFrame.Angles(0, R(180 - a), 0)
		piece(if DOORS[a] then "Door" elseif FALLEN[a] then "Broken" else "Niche", bay)
		piece("Gallery", bay)
		piece("Loft", bay)
		local back = (bay * CF(0, 45, -6)).Position
		light(back.X, back.Y, back.Z, 22, 0.9, Color3.fromRGB(132, 168, 204))
		if OVER[a] then
			piece(OVER[a], bay * CF(if a % 60 == 0 then 6.3 else -6.3, 39.4, 0))
		end
		if FIGURE[a] then
			piece(FIGURE[a], bay * CF(0, 0.4, -2.4))
		elseif FALLEN[a] then
			unseen(V3(11, 4, 8), bay * CF(0, 0, 2.5))
		end
		piece("Pier", corner)
		piece(if a == 300 or a == 330 then "RibCut" else "Rib", corner)
		piece(if TORN[a] then "WebTorn" else "Web", across)
		if a == 30 or a == 120 or a == 210 or a == 300 or a == 330 then
			piece("Ivy", bay)
		end
		local foot = if DOORS[a] then 36 else 0 -- behind the walls it is dark
		part(V3(40, 64 - foot, 1), bay * CF(0, foot + (64 - foot) / 2, -13.5), NIGHT, "Dark")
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
				basket((bay * CF(5, 0, -24)).Position, 0.32)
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
	for _, q in { 75, 195, 285, 345 } do
		piece("Banner", CF(polar(q, 52.4, 33.5)) * CFrame.Angles(0, R(-q), 0))
	end
	for _, q in { { 205, 17.4 }, { 246, 17.6 }, { 290, 17.2 } } do
		local cf = CF(polar(q[1], q[2], 0)) * CFrame.Angles(0, R(-q[1] + q[2] * 40 % 30 - 15), 0)
		piece("Chair", cf, 0.85)
		unseen(V3(4, 7, 3.6), cf * CF(0, 3.5, 0))
	end
	piece("Chair", CF(polar(163, 20, 1.65)) * CFrame.Angles(0, R(65), 0) * CFrame.Angles(-math.pi / 2, 0, 0), 0.85)
	unseen(V3(6, 3, 6), CF(polar(163, 20, 1.5)))
	piece("Tableware", CF(polar(178, 11.6, 4)))
	piece("Tableware", CF(polar(30, 11, 4)) * CFrame.Angles(0, 2, 0))
	part(V3(4, 27, 27), CF(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2), MORTAR, "Solid", Enum.PartType.Cylinder).Transparency = 1
	unseen(V3(13, 14, 7), CF(polar(317, 50, 7)) * CFrame.Angles(0, R(-317), 0))
	fire(V3(0, 2.6, 0), 9, 56, 2.4)
	for _, q in { { 46, 50, 4 }, { 74, 49.5, 5 }, { 106, 50, 3 }, { 284, 47, 4 }, { 343, 49, 3 }, { 17, 49.5, 4 }, { 194, 50, 5 }, { 226, 50, 4 }, { 134, 50, 3 }, { 42, 11, 3 }, { 245, 10.6, 4 } } do
		candles(polar(q[1], q[2], if q[2] < 12 then 4 else 0), q[3])
	end
	piece("SmallBell", CF(polar(255, 40, 0)) * CFrame.Angles(0, R(-255), 0))
	unseen(V3(11, 4, 9), CF(polar(255, 40, 2)) * CFrame.Angles(0, R(-255), 0))
	local amber = Color3.fromRGB(255, 190, 120)
	light(polar(255, 32, 0).X, 9, polar(255, 32, 0).Z, 28, 0.7, amber)
	light(polar(50, 36, 0).X, 11, polar(50, 36, 0).Z, 30, 0.16, Color3.fromRGB(226, 214, 196))
	candles(polar(249, 35, 0), 5)
	candles(polar(262, 36, 0), 3)
	basket(V3(-12.5, 0, -49), 0.9)
	basket(V3(12.5, 0, -49), 0.9)
	mist(V3(0, 5, 0), V3(90, 8, 90), 9)
	mist(V3(0, 50, 0), V3(80, 20, 80), 5)
	light(0, 46, 0, 90, 0.28, SKY)
	shaft(polar(322, 36, 74), V3(2, 0, 2), 16, 40, 0.8)
	shaft(polar(322, 30, 74), V3(10, 0, -6), 6, 14, 0.78)
	local moon = part(V3(1, 1, 1), CFrame.lookAt(polar(322, 34, 58), V3(3, 0, 3)), SKY, "Moon")
	moon.Transparency, moon.CanCollide = 1, false
	local s = Instance.new("SpotLight")
	s.Range, s.Angle, s.Brightness, s.Color, s.Shadows, s.Face, s.Parent = 120, 62, 4, SKY, true, Enum.NormalId.Front, moon
end

-- a long ruined nave. Places as in Blender: x east, y from the door to the cliff, z up from the floor
local function throneRoom()
	folder("Throne room")
	local function at(x, y, z, turn)
		return CF(x, 5 + (z or 0), -92 - y) * CFrame.Angles(0, R(turn or 0), 0)
	end
	local function put(name, x, y, z, turn, scale)
		return piece(name, at(x, y, z, turn), scale)
	end
	for i = 0, 4 do
		local y = 4 + 17 * i
		for sd = -1, 1, 2 do
			local turn = -90 * sd
			put("Column", 22 * sd, y, 0, turn)
			unseen(V3(6, 18, 6), at(24 * sd, y, 9))
			put(if i > 2 then "RibStub" else "VaultRib", 0, y, 0, if sd > 0 then 0 else 180)
			if i < 4 then
				put(if i == 3 or i == 2 and sd > 0 then "ArcadeTorn" else "Arcade", 22 * sd, y + 8.5, 0, turn)
				put(if i == 3 and sd < 0 or i == 2 and sd > 0 then "AisleTorn" else "Aisle", 46 * sd, y + 8.5, 0, turn)
			end
			if i < 3 then
				put("AisleRoof", 26 * sd, if sd > 0 then y else y + 17, 0, if sd > 0 then 0 else 180)
				part(V3(1, 32, 17), at(49.5 * sd, y + 8.5, 16), Color3.fromRGB(52, 60, 68), "Dark")
			end
		end
		if i < 2 then
			put("Vault", 0, y)
		end
	end
	put("VaultTorn", 0, 38)
	for sd = -1, 1, 2 do -- over the stone ceiling, so no light comes through the joints
		part(V3(22, 1, 34), at(18.6 * sd, 21, 60.5) * CFrame.Angles(0, 0, R(-62 * sd)), NIGHT, "Dark")
		part(V3(16, 1, 34), at(7 * sd, 21, 73.5) * CFrame.Angles(0, 0, R(-24 * sd)), NIGHT, "Dark")
		unseen(V3(4, 60, 84), at(47 * sd, 38, 30))
		unseen(V3(35, 60, 5), at(29.5 * sd, 78, 30))
		unseen(V3(10, 7, 11), at(17 * sd, 71, 2))
		unseen(V3(38, 60, 3), at(28 * sd, -1, 30))
	end
	for i = 0, 3 do
		put("NaveFloor", 0, if i % 2 == 0 then 19 * i else 19 * i + 19, 0, if i % 2 == 0 then 0 else 180)
		unseen(V3(27, 2, 30 - 4.4 * i), at(0, 65 + 4.4 * i + (30 - 4.4 * i) / 2, i))
	end
	unseen(V3(96, 2, 80), at(0, 38, -1))
	local earth = part(V3(100, 2, 84), at(0, 40, -1.3), Color3.fromRGB(34, 34, 26), "Earth")
	earth.Material = M.Ground
	put("DoorWall", 0, 0, 0, 180)
	put("EndWall", 0, 76)
	put("BrokenSteps", 0, 64)
	put("LongCarpet", 0, 1)
	put("Throne", -15.5, 50, 0, 62, 0.85)
	put("Grip", -15.5, 50, 0, 62, 0.85)
	unseen(V3(14, 18, 13), at(-16, 50.5, 9, 62))
	put("Tree", 0, 74)
	put("TreeLeaves", 0, 74)
	put("FallenColumn", 15, 40, 0, 62)
	unseen(V3(19, 4, 4), at(15.7, 41.3, 2, 62))
	for _, q in { { -14, 19, 80 }, { 13, 23, 96 }, { -31, 28, 20 } } do
		put("Bench", q[1], q[2], 0, q[3], 0.8)
		unseen(V3(6, 2, 2), at(q[1], q[2], 1, q[3]))
	end
	for _, q in { { -38, 66, 140 }, { 36, 48, -120 }, { 33, 66, -150 }, { -30, 8, 20 } } do
		put("Rubble", q[1], q[2], 0, q[3])
		unseen(V3(9, 4, 6), at(q[1], q[2], 0.5, q[3]))
	end
	put("Banner", -21, 21, 33.5, 90)
	put("Banner", 21, 38, 33.5, -90)
	for _, q in { { -12, 12 }, { 11, 47 }, { -32, 40 }, { 30, 26 } } do
		put("Planks", q[1], q[2], 0, q[1] * 9)
		put("Shards", q[1] * 0.7, q[2] + 7, 0, q[2] * 5)
	end
	local rng = Random.new(9)
	local function grow(x, y, kinds, k)
		put(kinds[rng:NextInteger(1, #kinds)], x, y, -0.1, rng:NextNumber(0, 360), rng:NextNumber(0.95, 1.5) * (k or 1))
	end
	local wild = { "Bush", "Bush", "Weed", "Weed", "Fern", "Sward" }
	for sd = -1, 1, 2 do
		for y = 3, 74, 5.5 do -- thicker the nearer the light
			grow(sd * rng:NextNumber(41, 44), y, wild)
			if rng:NextNumber() < 0.25 + y / 90 then
				grow(sd * rng:NextNumber(17, 21), y, wild)
			end
		end
		for _ = 1, 9 do
			grow(sd * rng:NextNumber(13, 24), rng:NextNumber(58, 74), wild, 1.15)
		end
		for y = 80, 92, 4 do
			grow(sd * rng:NextNumber(12, 16), y, wild, 1.3)
		end
	end
	for _ = 1, 5 do
		grow(rng:NextNumber(-24, -18), rng:NextNumber(40, 60), wild)
	end
	candles(at(-19, 5.5, 0).Position, 4)
	candles(at(19, 21, 1.3).Position, 3)
	candles(at(-8.4, 43.5, 0).Position, 5)
	candles(at(-34, 23, 0).Position, 3)
	mist(at(0, 40, 4).Position, V3(70, 8, 70), 10)
	light(0, 30, -192, 90, 1.9, SKY)
	light(0, 16, -170, 50, 2, Color3.fromRGB(190, 212, 230)) -- the day reaches the throne and the near side of the columns
	shaft(at(8, 84, 46).Position, at(-4, 26, 0).Position, 18, 34, 0.76)
	local sky = part(V3(1, 1, 1), CFrame.lookAt(at(10, 122, 58).Position, at(-5, 44, 0).Position), SKY, "Daylight")
	sky.Transparency, sky.CanCollide = 1, false
	local s = Instance.new("SpotLight")
	s.Range, s.Angle, s.Brightness, s.Color, s.Shadows, s.Face, s.Parent = 130, 58, 5, SKY, true, Enum.NormalId.Front, sky
end

-- the steps up from the round hall, and what stands on the cliff
local function north()
	folder("North")
	piece("Steps", CF(0, 0, -63))
	for i = 0, 4 do
		unseen(V3(17, 2, 6.2), CF(0, 1.25 * math.min(4, i) - 1, -66.1 - 6.2 * i))
	end
	for k = -1, 1, 2 do -- nobody walks off the cliff
		unseen(V3(2, 60, 150), CF(68 * k, 34, -244))
	end
	unseen(V3(136, 60, 2), CF(0, 34, -318))
	local tree = CF(HUB.tree)
	for _, name in { "GoldTree", "GoldLeavesW", "GoldLeavesE", "GoldFall", "TreeRing" } do
		piece(name, tree * CF(0, if name == "GoldFall" then 0.2 else 0, 0))
	end
	unseen(V3(9, 30, 9), tree * CF(0, 15, 0))
	for i = 0, 5 do
		unseen(V3(3, 4, 12), tree * CFrame.Angles(0, R(i * 60), 0) * CF(0, 0.4, 9))
	end
	for i = -1.5, 1.5 do -- a bowl of fire for each of the team
		local at = tree * CFrame.Angles(0, R(i * 26), 0) * CF(0, 0, 30)
		piece("Marker", at)
		unseen(V3(3, 6, 3), at * CF(0, 1, 0))
		fire(at.Position + V3(0, 3.8, 0), 1.1, 16, 0.7)
	end
	light(HUB.tree.X, HUB.tree.Y + 30, HUB.tree.Z + 14, 60, 1.1, Color3.fromRGB(255, 212, 146))
	local function stand(name, x, z, turn, scale)
		piece(name, CF(x, 9, z) * CFrame.Angles(0, R(turn), 0), scale)
	end
	for _, q in { { -50, -313, 12 }, { -18, -319, -4 }, { 36, -317, -10 }, { 64, -284, -84 }, { -65, -272, 86 }, { 66, -232, -94 }, { -64, -226, 96 } } do
		stand("Parapet", q[1], q[2], q[3])
	end
	for _, q in { { 10, -320, 0, 1 }, { -36, -319, 40, 1.2 }, { 62, -306, 120, 1.3 }, { -64, -298, 70, 1.1 }, { 65, -256, 200, 1 }, { -65, -248, 250, 0.9 } } do
		stand("Crag", q[1], q[2], q[3], q[4])
	end
	for _, x in { -46, -28, 29, 46 } do
		piece("Buttress", CF(x, 5, -172))
	end
	for k = -1, 1, 2 do -- the castle goes on to both sides of the ruin
		piece("Aisle", CF(59 * k, 7, -184) * CFrame.Angles(0, math.pi, 0))
		piece("AisleTorn", CF(76 * k, 7, -184) * CFrame.Angles(0, math.pi, 0))
		piece("Buttress", CF(67.5 * k, 3, -182))
		unseen(V3(36, 40, 6), CF(67 * k, 24, -181))
	end
	for _, q in { { -24, -186, 30 }, { 27, -188, 200 }, { 48, -196, 110 } } do
		stand("Rubble", q[1], q[2], q[3], 1.2)
	end
	local rng = Random.new(31)
	local function grow(x, z, k)
		if math.abs(x) > 9 or z < -200 then
			local wild = { "Bush", "Weed", "Weed", "Sward", "Sward", "Fern" }
			stand(wild[rng:NextInteger(1, #wild)], x, z, rng:NextNumber(0, 360), rng:NextNumber(0.9, 1.5) * (k or 1))
		end
	end
	for x = -62, 62, 5 do
		grow(x + rng:NextNumber(-2, 2), rng:NextNumber(-190, -184), 1.2)
		grow(x + rng:NextNumber(-2, 2), rng:NextNumber(-316, -308))
	end
	for z = -304, -196, 6 do
		for k = -1, 1, 2 do
			grow(k * rng:NextNumber(54, 64), z + rng:NextNumber(-2, 2))
		end
	end
	mist(V3(0, 4, -350), V3(260, 20, 40), 14)
end

------------------------------------------------------------------- the island
local n = math.noise
local function road(z)
	return -12 - (z - 246) * 0.27
end
local function glade(x, z) -- how far outside the open ground under the tree, or beside the way to it
	local out = math.sqrt((x - HUB.tree.X) ^ 2 + (z - HUB.tree.Z) ^ 2) - 40
	return if z > HUB.tree.Z then math.min(out, math.abs(x) - 9) else out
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
	local shelf = math.max(math.abs(x) - 78, math.abs(z + 262) - 78)
	if shelf < 0 then -- the cliff is open ground, flat enough to walk
		h = 7 + math.clamp((glade(x, z) - 4) / 16, 0, 1) * math.min(1, -shelf / 20) * n(x / 22, z / 22, 9) * 0.9
	end
	for _, p in WAYS do
		local a, b = p[1], p[2]
		local flat = V3(b.X - a.X, 0, b.Z - a.Z)
		local t = math.clamp(V3(x - a.X, 0, z - a.Z):Dot(flat) / flat:Dot(flat), 0, 1)
		if not p[4] and shelf >= 0 and (V3(x, 0, z) - V3(a.X, 0, a.Z) - flat * t).Magnitude < p[3] / 2 + 7 then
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
		for bz = -5, -3 do -- only the cliff: up to 5 once the outside is built, until then nobody sees it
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
						mats[i][j][k] = if f > 0 then (if Z0 < -160 and cols[k] > 5 and cols[k] - y < 6 then (if glade(X0 + i * 4 - 2, Z0 + k * 4 - 2) < 0 then M.LeafyGrass else M.Grass) else M.Slate) elseif sea then M.Water else M.Air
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
	throneRoom()
	north()
	root.Parent = script.Parent
	if what ~= "noland" then
		land()
	end
	return #root:GetDescendants()
end
return G
