-- Edit-time builder of the new hub, see vault New Hub for what stands. Not used at runtime.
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
	{ "Library", -122, 63.6, 92, 66, 0, 32 },
	{ "Tobb", -122, 145.5, 62, 40, -2, 15 },
	{ "Dining hall", -218, 170.5, 100, 58, -2, 33 },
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
	{ V3(-45, 0, 27), V3(-76, 0, 41), 14, false, 16 }, -- Way to the library
	{ V3(-122, 0, 97), V3(-122, -2, 125), 10, false, 11 }, -- Library to Tobb
	{ V3(-153, -2, 155.5), V3(-168, -2, 155.5), 10, false, 9 }, -- Tobb to dining hall
	{ V3(-238, -2, 141.5), V3(-238, -4, 114), 12, false, 9 }, -- Dining hall to garden
	{ V3(-53, 0, -2), V3(-100, 3, -10), 14, false, 17 }, -- Way to the chapel
	{ V3(-200, 3, -5), V3(-231, 3, -5), 12, false, 0.1 }, -- Chapel to garden, upper
	{ V3(-225, 3, 1), V3(-225, -4, 10.5), 12, false, 0 }, -- Chapel to garden, steps
	{ V3(0, 0, 53), V3(0, -12, 92), 18, false, 15 }, -- Way to the lower hall
	{ V3(-76, 0, 86.6), V3(-52, -12, 104), 10, false, 11 }, -- Library to lower hall
	{ V3(0, -12, 158), V3(0, -12, 184), 18, false, 13 }, -- Way to the front yard
	{ V3(0, -12, 246), V3(0, -47, 376), 16, false, 0 }, -- Road to the shore
	{ V3(-158, 0, 98), V3(-158, -15, 140), 9, true, 10 }, -- Secret stair
	{ V3(-158, -15, 140), V3(-158, -28, 232), 9, true, 10 }, -- Secret passage
	{ V3(-87, -28, 262), V3(-7, -31, 318), 10, false, 0 }, -- Crypt to shore
	{ V3(65, -12, 228), V3(84, -14, 231), 6, false, 0 }, -- Broken ledge, upper
	{ V3(93, -17, 234), V3(93, -43, 279), 11, false, 0 }, -- Broken ledge, lower
	{ V3(90, -44, 285), V3(112, -44, 285), 12, false, 0 }, -- Ledge to sea cave
}

-- the round hall: twelve sides from RoundKit, made by tools/models/hub_round.py
local R, SKY, NIGHT = math.rad, Color3.fromRGB(190, 212, 230), Color3.fromRGB(12, 15, 18)
local DOORS, TORN = { [0] = true, [90] = true, [150] = true, [180] = true, [240] = true, [270] = true }, { [0] = true, [300] = true, [330] = true }
local OPEN = { [0] = true, [240] = true } -- the rooms behind these are built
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
	DoorWall = { 0, 0.33, 36.775 }, EndWall = { 0.002, -3.368, 29.89 }, NaveFloor = { 0, 9.5, -0.206 }, BrokenSteps = { 0.002, 12.515, 1.573 }, Throne = { -0.47, -2.197, 12.428 },
	Grip = { -0.919, -4.246, 10.159 }, Tree = { 5.788, -5.097, 25.545 }, Bench = { 0.008, -0.006, 1.189 }, FallenColumn = { 1.459, 0.094, 1.85 }, LongCarpet = { -0.041, 32, 0.14 },
	TreeLeaves = { 4.2, -8.994, 39.203 },
} do
	MID[name] = q
end
for name, q in { -- the library, tools/models/hub_library.py
	Case = { 0.009, 0.941, 6.993 }, CaseWorn = { 0.02, 0.957, 6.968 }, CaseHigh = { 0.037, 0.939, 20.79 }, Deck = { -0.002, -4.269, 14.348 }, Rail = { 0, -0.001, 17.048 },
	Post = { 0, -0.006, 16.047 }, Pilaster = { 0.001, 0.151, 16.203 }, Bare = { 0, 1.14, 7.2 }, Doorway = { 0, 0.936, 7.2 }, Window = { 0, 0.933, 24.4 }, Over = { 0, 0.52, 30.6 },
	Truss = { 0, -0.014, 35.128 }, Roof = { 0, 9, 40.071 }, RoofTorn = { 0, 9, 40.01 }, EastWall = { 0, 0.932, 23 }, WestWall = { 0, 0.98, 23 }, Boards = { 0, 16.5, -0.281 },
	Stair = { -0.148, 11.844, 9.354 }, Desk = { 0, 0.002, 2.406 }, Stacks = { 0.483, -0.441, 2.288 }, Spill = { -0.259, -2.452, 2.013 }, Ladder = { 0, 1.7, 6.5 },
	Groin = { 0, 0, 11.19 }, CellarRib = { 0, -0.001, 10.38 }, CellarPost = { 0, 0, 2.9 }, CellarWall = { 0, 1.145, 7.7 }, CellarDoor = { 0, 0.935, 7.7 }, Cart = { 0, -0.644, 5.795 }, Canopy = { 0, -0.325, 8.928 }, Rack = { 0.049, -0.851, 4.951 },
	Hangers = { 0.003, -0.503, -2.197 }, Dreams = { -0.017, -0.528, -3.592 }, Liquid = { -0.033, -0.526, -4.104 }, Wares = { 0.608, -2.298, 2.35 }, GreatArch = { -0.002, 0.009, 16.795 }, HallWall = { 0, 1.122, 16.5 }, HallDoor = { 0, 0.931, 16.5 }, HallWindow = { 0, 0.93, 16.5 }, HallBroken = { 0, 1.524, 16.505 },
	Hearth = { 0, -3.13, 15.985 }, Soot = { 0.002, 3.602, 7.8 }, Logs = { 0.096, 3.1, 2.811 }, HallEnd = { 0, 0.935, 16.5 }, Ceiling = { 0, 0.026, 32.544 }, CeilingTorn = { 0.001, 2.211, 32.545 }, HallFloor = { 0, 29.001, -1.063 }, LongTable = { 0.065, -0.012, 1.87 }, LongBench = { -0.002, -0.004, 1.05 }, WheelLamp = { 0, 0, -4.65 },
	Kettle = { 0.293, 0, 2.15 }, Casks = { -0.65, -3.057, 2.1 },
	Painting = { 0, 0.825, 4.3 }, Tides = { 0, 0, -5.813 }, Rug = { 0, 15, 0.088 }, Bend = { 0.277, 5.917, 14.452 },
} do
	MID[name] = q
end
for _, dye in { "Green", "Amber", "Violet", "Blue" } do
	MID["Liquid" .. dye] = MID.Liquid
end
for name, q in { -- the garden, tools/models/hub_garden.py
	PaleTree = { 7.431, 0.913, 9.86 }, PaleLeaves = { 8.207, 0.726, 12.505 }, PondRim = { -0.181, -0.162, -0.815 }, Pads = { -1.039, 0.366, 0.343 }, GraveRound = { 0.006, -2.677, 1.997 },
	GraveTall = { 0.011, 0.044, 3.057 }, GraveBroken = { 0.045, -2.492, 0.993 }, GraveTomb = { 0.077, 0.05, 1.366 }, GravePillar = { 0.011, 0.03, 4.426 }, Lantern = { 0, 0, 3.25 },
	GardenArch = { 0, 0, 7.831 }, GardenArchTorn = { 0, 0, 7.319 }, GardenWall = { 0.244, -0.2, 14.995 }, GardenDoor = { 0.006, 0.939, 16 }, GardenWallTornA = { 0.239, -0.2, 15 }, GardenWallTornB = { 0.245, -0.2, 15 }, GardenPath = { 1.467, 15.507, -0.131 },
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
	PaleTree = M.Wood, PaleLeaves = M.Fabric, Pads = M.Fabric,
	GoldTree = M.Wood, GoldLeavesW = M.Fabric, GoldLeavesE = M.Fabric, GoldFall = M.Fabric,
	Ivy = M.Fabric, Crown = M.Fabric, Sward = M.Fabric, Fern = M.Fabric, Weed = M.Fabric, Bush = M.Fabric, Banner = M.Fabric, Drape = M.Fabric,
	TreeLeaves = M.Fabric, LongCarpet = M.Fabric, Tree = M.Wood, Grip = M.Wood, AisleRoof = M.Wood,
	Roots = M.Wood, Creepers = M.Wood, Doors = M.Wood, Beams = M.Wood, Planks = M.Wood, Chair = M.Wood,
}
for _, name in { "Case", "CaseWorn", "CaseHigh", "Deck", "Rail", "Post", "Pilaster", "Truss", "Roof", "RoofTorn", "Boards", "Stair", "Desk", "Ladder" } do
	LOOK[name] = M.Wood
end
LOOK.Stacks, LOOK.Spill, LOOK.Rug = M.Fabric, M.Fabric, M.Fabric
for name, look in { Cart = M.Wood, Canopy = M.Fabric, Hangers = M.Wood, Dreams = M.SmoothPlastic, Logs = M.Wood, Wares = M.Wood, Casks = M.Wood, Ceiling = M.Wood, CeilingTorn = M.Wood, LongTable = M.Wood, LongBench = M.Wood, WheelLamp = M.Wood, Kettle = M.Metal, Rack = M.Wood } do
	LOOK[name] = look
end
local THIN = { PaleLeaves = true, Canopy = true, Rug = true, Painting = true, Case = true, CaseWorn = true, CaseHigh = true, Ivy = true, Crown = true, Banner = true, Drape = true, TreeLeaves = true, LongCarpet = true, Weed = true, GoldLeavesW = true, GoldLeavesE = true, GoldFall = true } -- one skin, seen from both sides
local SHADE = {} -- only what stands free throws a shadow, walls and plants would cost twice
for _, name in { "Table", "Beams", "Roots", "Pier", "Web", "WebTorn", "Banner", "Chair", "Figure", "FigureBroken", "SmallBell" } do
	SHADE[name] = true
end
for _, name in { "Arcade", "ArcadeTorn", "Column", "Vault", "VaultTorn", "EndWall", "Throne", "Grip", "Tree", "TreeLeaves", "FallenColumn", "Bench", "GoldTree", "GoldLeavesW", "GoldLeavesE", "Marker", "Parapet", "Buttress", "Crag" } do
	SHADE[name] = true
end
for _, name in { "Deck", "Rail", "Post", "Truss", "Roof", "RoofTorn", "WestWall", "Stair", "Desk", "Stacks", "Tides", "CellarPost", "CellarRib", "Cart", "GreatArch", "HallBroken", "HallWindow", "Ceiling", "CeilingTorn", "LongTable", "LongBench", "WheelLamp", "Hearth", "PaleTree", "PaleLeaves", "GardenArch", "GardenArchTorn", "GraveTall", "GravePillar", "GraveTomb" } do
	SHADE[name] = true
end
local function piece(name, cf, scale)
	local m
	for _, kit in { "RoundKit", "ThroneKit", "CliffKit", "LibraryKit", "HearthKit", "GardenKit" } do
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
local function candles(at, n) -- a few stumps of wax, three of them burn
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
	for _, q in HUB.folk do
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
		local long = if a == 240 then 14.5 else 29 -- the passage behind a door
		part(V3(40, 64 - foot, 1), bay * CF(0, foot + (64 - foot) / 2, -13.5), NIGHT, "Dark")
		for k = -1, 1, 2 do -- mortar, so no light comes through the joints
			part(V3(5.6, 35, 4), bay * CF(k * 13.2, 17.5, -3.6), MORTAR, "Mortar")
			if DOORS[a] then
				part(V3(1, 34, long + 6), bay * CF(k * 10.3, 17, -5 - long / 2), MORTAR, "Mortar")
				part(V3(11, 1, long), bay * CF(k * 5, 30.4, -7 - long / 2) * CFrame.Angles(0, 0, R(-k * 52)), MORTAR, "Mortar")
			end
		end
		if DOORS[a] then
			local deep = (bay * CF(0, 9, -13)).Position -- faint, so that it reads as a way to go
			light(deep.X, deep.Y, deep.Z, 17, 0.8, SKY)
			part(V3(6, 2, long), bay * CF(0, 31.2, -7 - long / 2), MORTAR, "Mortar")
			for k = -1, 1, 2 do
				unseen(V3(7.6, 36, long + 7), bay * CF(k * 11.9, 18, -3.5 - long / 2))
			end
			for k = 0, long / 14.5 - 1 do
				piece("Walk", bay * CF(0, 0, -7 - 14.5 * k))
				if a ~= 0 then
					piece("WalkFloor", bay * CF(0, 0, -7 - 14.5 * k))
				end
			end
			if OPEN[a] then
				unseen(V3(17, 2, long + 3), bay * CF(0, -1, -5 - long / 2))
			elseif a ~= 0 then -- the room behind it is not built yet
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
	put("FallenColumn", 15, 40, 0, -20)
	unseen(V3(19, 4, 4), at(16.4, 39.5, 2, -20))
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
	light(7, 13, -121, 24, 0.9, SKY) -- on the fallen column
	light(0, 16, -170, 50, 2, Color3.fromRGB(190, 212, 230)) -- the day reaches the throne and the near side of the columns
	shaft(at(8, 84, 46).Position, at(-4, 26, 0).Position, 18, 34, 0.76)
	local sky = part(V3(1, 1, 1), CFrame.lookAt(at(10, 122, 58).Position, at(-5, 44, 0).Position), SKY, "Daylight")
	sky.Transparency, sky.CanCollide = 1, false
	local s = Instance.new("SpotLight")
	s.Range, s.Angle, s.Brightness, s.Color, s.Shadows, s.Face, s.Parent = 130, 58, 5, SKY, true, Enum.NormalId.Front, sky
end

-- a timbered hall of books with a gallery round it. x to the east, z to the south, from the middle of the room
local function shut(cf) -- a closed door, until the room behind it is built
	piece("Doors", cf, 0.5)
	unseen(V3(9, 15, 2), cf * CF(0, 7.5, 0))
	part(V3(18, 18, 1), cf * CF(0, 9, -1.2), NIGHT, "Dark")
end
local function narrow(cf, n, drop) -- a low passage from a small door, n lengths of 7.25 that lead away from it
	local long = n * 7.25
	for i = 0, n - 1 do
		local step = cf * CF(0, -drop * (i + 1) / n, -7.25 * i)
		piece("Walk", step, 0.5)
		piece("WalkFloor", step, 0.5)
		unseen(V3(9, 2, 7.25), step * CF(0, -1, -3.6))
	end
	for k = -1, 1, 2 do
		unseen(V3(4, 20, long), cf * CF(k * 6.1, 6, -long / 2))
		part(V3(1, 20, long), cf * CF(k * 5.4, 7, -long / 2), NIGHT, "Dark")
	end
	part(V3(12, 1, long), cf * CF(0, 16.5, -long / 2), NIGHT, "Dark")
end
-- Tobb's cellar: three bays by two, he lives under everybody's bottled dreams
local DREAMS = { { "Green", Color3.fromRGB(70, 140, 115) }, { "Amber", Color3.fromRGB(190, 130, 50) }, { "Violet", Color3.fromRGB(105, 80, 145) }, { "Blue", Color3.fromRGB(60, 110, 150) } }
local BOTTLES = { { 0, 0, 1.4, 0.62 }, { 2.4, 0.7, 2.6, 0.5 }, { -2, 1.3, 2, 0.55 }, { 0.9, -2.3, 3.4, 0.46 }, { -1.7, -1.6, 0.9, 0.5 }, { 3.1, -1.8, 1.7, 0.56 }, { -3.4, -0.4, 3.7, 0.44 } } -- LINE in hub_hearth.py
local function spark(at, color) -- the one bright thing in a dream, slowly drifting
	local p = part(V3(0.3, 0.3, 0.3), CF(at), color, "Spark")
	p.Transparency, p.CanCollide, p.CanQuery, p.CastShadow = 1, false, false, false
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.Rate = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.45)), 0.2
	e.Size, e.Lifetime, e.Speed, e.SpreadAngle = NumberSequence.new(0.22), NumberRange.new(4, 5), NumberRange.new(0.05, 0.1), Vector2.new(180, 180)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1) })
	e.LightInfluence, e.LightEmission, e.Brightness, e.ZOffset = 0, 1, 2, 0.6
	e.Parent = p
end
local function cellar()
	folder("Cellar")
	local function at(x, z, y, turn)
		return CF(-122 + x, -2 + (y or 0), 145.5 + z) * CFrame.Angles(0, R(turn or 0), 0)
	end
	for i = -1, 1 do
		local x = 20.66 * i
		piece("HallFloor", at(x, 29)).Size *= V3(1.035, 1, 0.69)
		for sd = -1, 1, 2 do
			piece("Groin", at(x, 10 * sd))
			piece(if i == 0 and sd < 0 then "CellarDoor" else "CellarWall", at(x, 20 * sd, 0, if sd < 0 then 0 else 180))
			if i ~= 0 or sd > 0 then
				part(V3(21, 20, 1), at(x, 23 * sd, 9), NIGHT, "Dark")
			end
		end
		piece("CellarRib", at(x, 0))
	end
	for i = -1.5, 1.5 do
		for z = -20, 20, 20 do
			piece("CellarPost", at(20.66 * i, z))
			unseen(V3(4.6, 16, 4.6), at(20.66 * i, z, 8))
		end
		if math.abs(i) < 1 then
			for sd = -1, 1, 2 do
				piece("CellarRib", at(20.66 * i, 10 * sd, 0, 90)).Size *= V3(0.97, 1, 1)
			end
		end
	end
	for sd = -1, 1, 2 do
		piece(if sd > 0 then "CellarDoor" else "CellarWall", at(-31, 10 * sd, 0, 90))
		piece("CellarWall", at(31, 10 * sd, 0, -90))
	end
	part(V3(66, 1, 44), at(0, 0, 17), NIGHT, "Dark")
	part(V3(1, 20, 44), at(34, 0, 9), NIGHT, "Dark")
	part(V3(1, 20, 21), at(-34, -10, 9), NIGHT, "Dark")
	unseen(V3(62, 2, 40), at(0, 0, -1))
	part(V3(62, 1, 40), at(0, 0, -1.4), Color3.fromRGB(20, 17, 14), "Under")
	unseen(V3(62, 18, 2), at(0, 21, 9))
	unseen(V3(2, 18, 40), at(32, 0, 9))
	for k = -1, 1, 2 do
		unseen(V3(27, 18, 2), at(17.5 * k, -21, 9))
	end
	unseen(V3(2, 18, 26), at(-32, -7, 9))
	unseen(V3(2, 18, 6), at(-32, 17, 9))
	piece("Cart", at(8, 9, 0, 180))
	piece("Canopy", at(8, 9, 0, 180))
	unseen(V3(19, 9, 7.6), at(8, 9.4, 4.5))
	for _, q in { { -2.4, 19.4, 180 }, { 9, 19.4, 180 }, { 20.6, 19.4, 180 }, { 30.4, 8, -90 } } do
		piece("Rack", at(q[1], q[2], 0, q[3]))
		unseen(V3(9.6, 10, 2), at(q[1], q[2], 5, q[3]) * CF(0, 0, 0.8))
	end
	for _, q in { { 22, -18.6, 0 }, { -21, 18, 180 }, { 27, -3, -80 } } do
		piece("Wares", at(q[1], q[2], 0, q[3]))
		unseen(V3(11, 4, 4.6), at(q[1], q[2], 2, q[3]) * CF(0.6, 0, 2.3))
	end
	piece("Casks", at(-24, -18, 0, 10))
	unseen(V3(6.6, 4, 5.6), at(-24, -15, 2))
	piece("Rug", at(-13, -4, -0.03, 90))
	for i, q in { { -20, -10, 10, 1 }, { -21, 11, 70, 0.9 }, { 0, -11, 130, 1 }, { -3, 9, 200, 0.85 }, { 20, -9, 260, 1 }, { 21, 10, 310, 0.9 }, { -11, -10, 40, 0.75 }, { 10.5, -11, 90, 0.7 }, { -20.6, 0.5, 20, 0.7 } } do
		local cf = at(q[1], q[2], if q[4] < 0.8 then 13.9 else 14.9, q[3])
		piece("Hangers", cf, q[4])
		local glass = piece("Dreams", cf, q[4])
		glass.TextureID, glass.Color, glass.Transparency, glass.CastShadow = "", Color3.fromRGB(120, 146, 142), 0.74, false
		if q[4] > 0.8 then -- some are empty by now
			local name, color = table.unpack(DREAMS[i % #DREAMS + 1])
			piece("Liquid" .. name, cf, q[4]).Transparency = 0.25
			for k, b in BOTTLES do
				if k % 2 == 1 then
					spark((cf * CF(V3(b[1], -b[3] - 0.5 - b[4] * 2.5, -b[2]) * q[4])).Position, color)
				end
			end
			local p = (cf * CF(0, -6, 0)).Position
			light(p.X, p.Y - 2, p.Z, 19, 1, color:Lerp(Color3.new(1, 1, 1), 0.2))
			light(p.X, p.Y + 4.5, p.Z, 10, 0.8, color)
		end
	end
	local lamp = at(8, 5.4, 5).Position
	light(lamp.X, lamp.Y, lamp.Z, 20, 1.2, Color3.fromRGB(255, 182, 108))
	candles(at(3.4, 5.4, 3.65).Position, 3)
	candles(at(-25, 15, 0).Position, 4)
	narrow(CF(-122, 0, 97.4) * CFrame.Angles(0, math.pi, 0), 4, 2)
end
-- the dining hall: a table for a house that was once full, and the one fire that never goes out
local function dining()
	folder("Dining hall")
	local function at(x, z, y, turn)
		return CF(-218 + x, -2 + (y or 0), 170.5 + z) * CFrame.Angles(0, R(turn or 0), 0)
	end
	local function ray(x, z, y, range, bright, color)
		local p = at(x, z, y).Position
		light(p.X, p.Y, p.Z, range, bright, color)
	end
	local amber = Color3.fromRGB(255, 168, 92)
	for i = 0, 4 do
		local x = -40 + 20 * i
		piece(if i == 1 then "HallDoor" else "HallWall", at(x, -29))
		piece(if i == 1 then "HallBroken" elseif i % 2 == 0 then "HallWindow" else "HallWall", at(x, 29, 0, 180))
		piece(if i == 1 then "CeilingTorn" else "Ceiling", at(x, 0, 0, if i == 1 then 0 else 180))
		piece("HallFloor", at(x, 29))
		if i < 4 then
			piece("GreatArch", at(x + 10, 0, 0, 90))
			for sd = -1, 1, 2 do
				unseen(V3(4.6, 12, 5.2), at(x + 10, 27 * sd, 6))
			end
		end
		if i ~= 1 then
			part(V3(20, 36, 1), at(x, -32.5, 17), NIGHT, "Dark")
			part(V3(20.4, 1, 60), at(x, 0, 34.6), NIGHT, "Dark")
		end
		if i ~= 1 and i % 2 == 0 then
			ray(x, 24, 18, 26, 0.8, SKY)
			shaft(at(x + 4, 33, 23).Position, at(x - 3, 6, 0).Position, 7, 14, 0.86)
		elseif i == 3 then
			part(V3(20, 36, 1), at(x, 32.5, 17), NIGHT, "Dark")
		end
	end
	for _, name in { "Hearth", "Soot", "Logs" } do
		piece(name, at(-50, 0, 0, 90))
	end
	for sd = -1, 1, 2 do
		unseen(V3(7, 16, 4.6), at(-46.8, 15.2 * sd, 8))
	end
	piece("HallEnd", at(50, 0, 0, -90))
	part(V3(1, 36, 60), at(-57.8, 0, 17), NIGHT, "Dark")
	part(V3(1, 36, 39), at(53, 10.5, 17), NIGHT, "Dark")
	unseen(V3(102, 2, 60), at(0, 0, -1))
	part(V3(100, 1, 58), at(0, 0, -1.5), Color3.fromRGB(20, 18, 15), "Under")
	unseen(V3(2, 34, 60), at(-50.6, 0, 17))
	unseen(V3(6, 16, 28), at(-53, 0, 8))
	unseen(V3(2, 34, 40), at(51, 9.5, 17))
	unseen(V3(2, 34, 10), at(51, -24.5, 17))
	unseen(V3(100, 40, 2), at(0, 30, 19))
	unseen(V3(26, 34, 2), at(-37.5, -30, 17))
	unseen(V3(66, 34, 2), at(17.5, -30, 17))
	narrow(CF(-238, -2, 139.6), 3, 2)
	for _, q in { { -12, 0, 0 }, { 18, 1, -3 } } do
		piece("LongTable", at(q[1], q[2], 0, q[3]))
		unseen(V3(26, 3.8, 6.2), at(q[1], q[2], 1.9, q[3]))
	end
	for _, q in { { -18, 4.8, 2 }, { -5, 4.7, 0 }, { 13, 5.6, -4 }, { -17, -4.8, 0 }, { 24, -3.4, -6 } } do
		piece("LongBench", at(q[1], q[2], 0, q[3]))
		unseen(V3(12, 2.1, 1.7), at(q[1], q[2], 1.05, q[3]))
	end
	for _, q in { { -28, 0.4, 90, 1 }, { 30, 7, 200, 0.9 }, { 4.5, -6.4, 24, 0.85 } } do
		piece("Chair", at(q[1], q[2], 0, q[3]), q[4])
		unseen(V3(4, 7, 3.6), at(q[1], q[2], 3.5, q[3]))
	end
	for _, q in { { -19, 0.6, 20 }, { -7, -0.7, 130 }, { 12, 1, 60 }, { 24, 0.2, 200 } } do
		piece("Tableware", at(q[1], q[2], 3.78, q[3]))
	end
	for _, q in { { -14, 0.2, 3.78, 4 }, { 17, 0.6, 3.78, 3 }, { -44.6, 11.4, 0, 5 }, { -44.6, -11.6, 0, 4 }, { 46, 8, 0, 4 } } do
		candles(at(q[1], q[2], q[3]).Position, q[4])
	end
	for _, x in { 0, 31 } do
		piece("WheelLamp", at(x, 0, 32))
		for k = 0, 5 do
			local a = k * math.pi / 3
			local p = at(x + math.cos(a) * 5.6, math.sin(a) * 5.6, 23.3).Position
			disc(p.X, p.Y, p.Z, 0.24, 0.6 + k % 3 * 0.2, Color3.fromRGB(206, 194, 164), "Candle").CanCollide = false
			if k % 2 == 0 then
				fire(p + V3(0, 0.8, 0), 0.4, 10, 0.2).PointLight.Enabled = false
			end
		end
		ray(x, 0, 20, 34, 0.8, amber)
	end
	ray(38, -16, 9, 32, 0.7, amber)
	ray(20, -24, 14, 30, 0.5, SKY)
	for _, q in { { -5.4, 3.4 }, { -2.8, 4.8 }, { 0, 5.4 }, { 2.9, 4.6 }, { 5.5, 3.6 } } do -- one wide, low fire
		fire(at(-53.2, q[1], 1.6).Position, q[2], 24, 1).PointLight.Enabled = q[1] == 0
	end
	ray(-42, 0, 5, 42, 1.7, amber)
	piece("Kettle", at(-35, 16.5))
	unseen(V3(5, 4.3, 5), at(-35, 16.5, 2.1))
	piece("Casks", at(-30, -27.6, 0, 0))
	piece("Casks", at(33, 27.6, 0, 180), 1.1)
	unseen(V3(7, 4.4, 6), at(33, 24.6, 2.2))
	unseen(V3(6.6, 4, 5.6), at(-30.6, -24.6, 2))
	piece("Rack", at(40, -28.8))
	unseen(V3(9.6, 10, 2), at(40, -28, 5))
	piece("Rug", at(-46, 0, 0, 90)).Size *= V3(1.2, 1, 0.55)
	for _, q in { { 0, -28.4, 24, 0 }, { 40, -28.4, 30, 0 } } do
		piece("Banner", at(q[1], q[2], q[3], q[4]))
	end
	-- where the wall came down
	for _, q in { { -21, 25, 180, 1.3 }, { -14, 27, 150, 1 }, { -27, 27.4, 200, 1.1 } } do
		piece("Rubble", at(q[1], q[2], 0, q[3]), q[4])
		unseen(V3(10, 5, 6), at(q[1], q[2], 1, q[3]))
	end
	piece("Ivy", at(-38, 28.8, 0, 180))
	local rng = Random.new(8)
	for _ = 1, 24 do
		local wild = { "Bush", "Weed", "Fern", "Sward" }
		piece(wild[rng:NextInteger(1, 4)], at(rng:NextNumber(-31, -9), rng:NextNumber(17, 34), 0, rng:NextNumber(0, 360)), rng:NextNumber(0.7, 1.4))
	end
	ray(-20, 22, 16, 40, 1, SKY)
	shaft(at(-16, 40, 34).Position, at(-22, 8, 0).Position, 14, 26, 0.82)
	mist(at(-10, 4, 3).Position, V3(70, 5, 44), 5)
	narrow(CF(-152.6, -2, 155.5) * CFrame.Angles(0, math.pi / 2, 0), 2, 0)
end
local function grave(name, cf)
	piece(name, cf)
	local tomb = name == "GraveTomb"
	unseen(if tomb then V3(5.4, 4, 9.6) else V3(3.4, 6, 1.6), cf * CF(0, if tomb then 1.8 else 3, 0))
end
-- the garden: still water, one pale tree looking into it, and those nobody comes to visit
local function garden()
	folder("Garden")
	local function at(x, z, y, turn)
		return CF(-245 + x, -4 + (y or 0), 62 + z) * CFrame.Angles(0, R(turn or 0), 0)
	end
	for i = 0, 4 do
		piece(if i == 2 then "GardenDoor" else "GardenWall", at(53 - 23 * i, 52, 0, 180))
		piece(if i == 1 then "GardenWallTornA" elseif i == 3 then "GardenWallTornB" else "GardenWall", at(46, 40.5 - 23 * i, 0, -90))
	end
	piece("GardenWallTornB", at(34.5, -52))
	piece("GardenWallTornA", at(11.5, -52))
	for _, q in { { 41, -28, 70 }, { 33, -47, 200 } } do -- what fell from the top
		piece("Rubble", at(q[1], q[2], 0, q[3]))
		unseen(V3(9, 4, 6), at(q[1], q[2], 0.5, q[3]))
	end
	piece("Ivy", at(46, -5.5, 0, -90))
	piece("Ivy", at(-16, 52, 0, 180))
	part(V3(24, 34, 1), at(30, 55.6, 16), NIGHT, "Dark")
	for k = -1, 1, 2 do
		unseen(V3(if k > 0 then 36 else 50, 60, 4), at(if k > 0 then 29.4 else -22.4, 54, 30))
	end
	unseen(V3(10, 2, 8), at(7, 53, -1))
	unseen(V3(94, 60, 2), at(0, -53, 30))
	unseen(V3(2, 60, 106), at(47, 0, 30))
	unseen(V3(2, 60, 106), at(-47, 0, 30))
	for _, q in { { -46, 36, 82 }, { -47, 10, 94 }, { -45, -24, 86 }, { -32, -51, 8 }, { -10, -52, -4 }, { -46, 23, 90 }, { -47, -3, 88 }, { -46, -37, 95 }, { -46, 47, 85 }, { -21, -52, 2 }, { -43, -51, -6 } } do
		piece("Parapet", at(q[1], q[2], 0, q[3]))
	end
	for _, q in { { -46, -44, 30, 1.1 }, { -48, -8, 120, 0.9 }, { -45, 50, 200, 0.8 } } do
		piece("Crag", at(q[1], q[2], 0, q[3]), q[4])
	end
	-- the pond
	disc(-252, -6.6, 58, 16.5, 0.6, Color3.fromRGB(18, 24, 22), "Under")
	local water = disc(-252, -4.5, 58, 15.3, 0.1, Color3.fromRGB(13, 20, 20), "Water")
	water.Transparency, water.Reflectance, water.CanCollide, water.CastShadow = 0.15, 0.07, false, false
	piece("PondRim", at(-7, -4))
	piece("Pads", at(-7, -4, -0.42))
	for _, name in { "PaleTree", "PaleLeaves" } do
		piece(name, at(-29, -5, 0, 4), 1.25)
	end
	unseen(V3(5, 14, 5), at(-30.5, -5, 7))
	piece("GardenPath", at(7, 50, 0.1))
	for _, q in { { "GardenArch", -16, 22 }, { "GardenArchTorn", 16, 22 } } do
		piece(q[1], at(q[2], q[3]))
		for k = -1, 1 do
			unseen(V3(2.8, 8, 2.8), at(q[2] + 12.8 * k, q[3], 4))
		end
	end
	for _, q in {
		{ "GraveRound", 25, 8, 8 }, { "GraveTall", 34, 6, -6 }, { "GraveBroken", 22, -5, 3 }, { "GravePillar", 36, -8, -12 }, { "GraveRound", 27, -16, 10 },
		{ "GraveTomb", 37, -22, -4 }, { "GraveTall", 20, -28, 15 }, { "GraveRound", 31, -32, -9 }, { "GraveBroken", 24, -42, 6 }, { "GraveTall", 38, -40, -14 },
		{ "GraveTomb", -36, 18, 14 }, { "GraveRound", -40, 31, -10 }, { "GraveTall", -30, 33, 7 }, { "GraveRound", -36, -30, 18 }, { "GravePillar", -24, -38, 5 }, { "GraveTall", 36, 30, -5 }, { "GraveRound", 27, 36, 12 },
	} do
		grave(q[1], at(q[2], q[3], 0, q[4]))
	end
	for _, q in { { 12, 9 }, { 14, -15 }, { -23, 14 }, { -16, -24 }, { 31, -1 }, { 19, 40 }, { -34, 27 } } do
		piece("Lantern", at(q[1], q[2], 0, q[1] * 9))
		unseen(V3(2, 7, 2), at(q[1], q[2], 3.4))
		fire(at(q[1], q[2], 3.7).Position, 0.75, 20, 0.9)
	end
	local rng = Random.new(53)
	local function grow(x, z, k)
		local wild = { "Bush", "Weed", "Weed", "Fern", "Sward" }
		piece(wild[rng:NextInteger(1, #wild)], at(x + rng:NextNumber(-2, 2), z + rng:NextNumber(-1.5, 1.5), 0, rng:NextNumber(0, 360)), rng:NextNumber(0.8, 1.4) * (k or 1))
	end
	for i = -42, 42, 7 do
		grow(42, i)
		grow(-42, i)
		grow(i, -48)
		if math.abs(i - 7) > 7 then
			grow(i, 47)
		end
	end
	for _, q in { { -24, -18 }, { 10, 4 }, { -5, 15 }, { 4, -19 }, { -33, 4 }, { 17, 24 }, { -4, 24 }, { 29, -25 }, { 24, 14 } } do
		grow(q[1], q[2], 0.8)
	end
	mist(at(-4, -2, 1.5).Position, V3(80, 2, 80), 7)
end
local function library()
	folder("Library")
	local function at(x, z, y, turn)
		return CF(-122.1 + x, y or 0, 63.6 + z) * CFrame.Angles(0, R(turn or 0), 0)
	end
	local function put(name, x, z, y, turn, scale)
		return piece(name, at(x, z, y, turn), scale)
	end
	local function dark(size, cf)
		part(size, cf, NIGHT, "Dark")
	end
	local function rail(x, z, turn, k) -- k stretches it a little to fit
		local m = put("Rail", x, z, 0, turn)
		m.Size *= V3(k, 1, 1)
	end
	for i = 0, 4 do
		local x = -36 + 18 * i
		for sd = -1, 1, 2 do -- north, south
			local turn = if sd < 0 then 0 else 180
			local low = if i == 1 and sd < 0 then "Bare" elseif i == 2 and sd > 0 then "Doorway" elseif (i - sd) % 3 == 0 then "CaseWorn" else "Case"
			put(low, x, 33 * sd, 0, turn)
			put("Deck", x, 33 * sd, 0, turn)
			put("Boards", x, 0, 0, turn)
			if low ~= "Doorway" then
				dark(V3(18, 18, 1), at(x, 36 * sd, 9))
			end
			if (i + (if sd < 0 then 1 else 0)) % 2 == 1 then
				put("Window", x, 33 * sd, 0, turn)
				local glass = part(V3(7, 13, 0.4), at(x, 34.9 * sd, 23.5), Color3.fromRGB(82, 92, 94), "Glass")
				glass.Material = M.Neon
				light((at(x, 30 * sd)).X, 23, (at(x, 30 * sd)).Z, 20, 0.7, Color3.fromRGB(140, 176, 210))
			else
				put("CaseHigh", x, 33 * sd, 0, turn)
				put("Over", x, 33 * sd, 0, turn)
				dark(V3(18, 18, 1), at(x, 36 * sd, 25))
			end
			for k = -4.5, 4.5, 9 do
				if not (i == 0 and k < 0 or i == 4 and k > 0 and sd > 0) then
					rail(x + k, 25 * sd, 0, 1)
				end
			end
			if i < 4 then
				put("Post", x + 9, 25 * sd)
				put("Pilaster", x + 9, 33 * sd, 0, turn)
				unseen(V3(2, 15, 2), at(x + 9, 25 * sd, 7.5))
			end
			if i ~= 1 or sd > 0 then
				dark(V3(18.4, 0.5, 40), at(x, 17.4 * sd, 41.2) * CFrame.Angles(R(22.4 * sd), 0, 0))
			end
		end
		put(if i == 1 then "RoofTorn" else "Roof", x - 9, 0, 0, -90)
		if i < 4 then
			put("Truss", x + 9, 0, 0, 90)
		end
	end
	put("EastWall", 45, 0, 0, -90)
	put("WestWall", -45, 0, 0, 90)
	for z = -18, 18, 18 do
		put("Deck", -45, z, -0.06, 90)
	end
	for k = 0, 5 do
		rail(-37, -20.8 + 8.33 * k, 90, 0.926)
	end
	put("Stair", 41, -12, 0, 180)
	local landing = put("Deck", 45, 19.4, -0.06, -90)
	landing.Size *= V3(0.83, 1, 1)
	rail(37, 15.5, 90, 0.7)
	rail(37, 21.8, 90, 0.7)
	-- what you bump into
	unseen(V3(94, 2, 68), at(0, 0, -1))
	part(V3(92, 1, 67), at(0, 0, -1.2), Color3.fromRGB(20, 17, 14), "Under")
	unseen(V3(94, 48, 4), at(0, -35, 24))
	for k = -1, 1, 2 do
		unseen(V3(43, 48, 4), at(25.5 * k, 35, 24))
		unseen(V3(0.8, 4.6, if k < 0 then 82 else 73), at(if k < 0 then 4 else 0, 25 * k, 17.2, 90))
		unseen(V3(92, 1.2, 8.2), at(0, 29 * k, 14.4))
	end
	unseen(V3(8, 34, 4), at(0, 35, 30))
	unseen(V3(4, 48, 70), at(-47, 0, 24))
	unseen(V3(4, 48, 33.4), at(47.4, 1.3, 24))
	unseen(V3(4, 48, 6), at(47.4, 30.2, 24))
	unseen(V3(4, 48, 4), at(47.4, -32.4, 24))
	unseen(V3(4, 34, 10), at(47.4, 23, 30))
	unseen(V3(8.2, 1.2, 52), at(-41, 0, 14.4))
	unseen(V3(0.8, 4.6, 50), at(-37, 0, 17.2))
	unseen(V3(8.2, 1.2, 14), at(41, 19, 14.4))
	unseen(V3(0.8, 4.6, 13), at(37, 18.6, 17.2))
	local up = CFrame.Angles(-math.atan2(15, 24), 0, 0)
	unseen(V3(7, 1, 28.6), at(41, 0, 7.1) * up)
	unseen(V3(0.6, 5, 28.6), at(37.5, 0, 9.6) * up)
	-- what the keepers left
	piece("CaseWorn", at(-18, -31.4) * CFrame.Angles(R(27), 0, 0))
	unseen(V3(17, 13, 5), at(-18, -28.6, 6) * CFrame.Angles(R(27), 0, 0))
	put("Spill", -18, -24)
	unseen(V3(11, 2, 6), at(-18, -23, 0.2))
	put("Spill", 20, 29.5, 0, 180, 0.7)
	for _, q in { { 2, -10, 6 }, { 4, 10, -4 } } do
		put("Desk", q[1], q[2], 0, q[3])
		unseen(V3(14, 3.4, 4.8), at(q[1], q[2], 1.7, q[3]))
	end
	for _, q in { { -2, -6, 190 }, { 6, -14, 12 }, { 1, 14, -8 } } do
		put("Chair", q[1], q[2], 0, q[3], 0.8)
		unseen(V3(3.4, 6, 3.2), at(q[1], q[2], 3, q[3]))
	end
	put("Rug", 11, 0, 0, 90)
	for _, q in { { 14, -14, 0, 1 }, { -10, 17, 90, 0.8 }, { -31, 21, 40, 1.1 }, { 33, -27, 200, 0.9 }, { -30, -12, 10, 0.7 } } do
		put("Stacks", q[1], q[2], 0, q[3], q[4])
		unseen(V3(5, 4, 3) * q[4], at(q[1], q[2], 2 * q[4], q[3]))
	end
	put("Stacks", -41, -14, 15, 60, 0.7)
	put("Ladder", 20, -29)
	put("Painting", 30, 30.2, 0, 180)
	put("Painting", 23.5, 29.6, 0, 165, 0.7)
	put("Tides", 0, 0, 40, 0, 1.7)
	shut(at(47.6, 23, 0, -90))
	put("Ivy", -18, -33)
	local rng = Random.new(12)
	for _ = 1, 15 do -- where the rain comes in
		local wild = { "Bush", "Weed", "Fern", "Sward" }
		put(wild[rng:NextInteger(1, 4)], rng:NextNumber(-30, -10), rng:NextNumber(-31, -18), 0, rng:NextNumber(0, 360), rng:NextNumber(0.7, 1.2))
	end
	-- light: cold from the round window and the hole, warm where somebody read last
	for _, q in { { -1.4, -9.4, 3.4, 4 }, { 7.6, 10.4, 3.4, 5 }, { 30, 26.4, 0, 4 }, { -33, 24, 0, 3 }, { 36, -20, 0, 3 }, { -40, 21, 15, 3 } } do
		candles(at(q[1], q[2], q[3]).Position, q[4])
	end
	local amber = Color3.fromRGB(255, 182, 108)
	for _, q in { { 3, -8, 8, 30, 1.1 }, { 4, 9, 8, 30, 1.1 }, { 28, 24, 6, 18, 0.7 } } do
		local p = at(q[1], q[2], q[3]).Position
		light(p.X, p.Y, p.Z, q[4], q[5], amber)
	end
	for _, q in { { -18, -14, 26, 46, 0.8 }, { -14, 2, 30, 22, 1.2 }, { -31, 22, 8, 26, 0.6 }, { 32, -24, 10, 30, 0.7 }, { 8, -27, 9, 26, 0.6 }, { 30, 0, 27, 34, 0.6 }, { -28, 26, 21, 26, 0.6 } } do
		local p = at(q[1], q[2], q[3]).Position
		light(p.X, p.Y, p.Z, q[4], q[5], SKY)
	end
	shaft(at(-20, -24, 46).Position, at(-15, -18, 0).Position, 10, 22, 0.8)
	shaft(at(-50, 0, 30).Position, at(2, 2, 2).Position, 16, 30, 0.84)
	local moon = part(V3(1, 1, 1), CFrame.lookAt(at(-84, -4, 52).Position, at(2, 1, 2).Position), SKY, "Moon")
	moon.Transparency, moon.CanCollide = 1, false
	local s = Instance.new("SpotLight")
	s.Range, s.Angle, s.Brightness, s.Color, s.Shadows, s.Face, s.Parent = 130, 44, 5, SKY, true, Enum.NormalId.Front, moon
	mist(at(0, 0, 4).Position, V3(76, 6, 50), 6)
	-- the passage from the round hall turns here
	local turn = CFrame.Angles(0, R(-240), 0) * CF(0, 0, -77.5)
	piece("Bend", turn)
	local heart = turn * CF(14, 0, 0) * CFrame.Angles(0, R(-15), 0)
	unseen(V3(24, 2, 16), heart * CF(-14, -1, 0))
	unseen(V3(4, 36, 13), heart * CF(-24.4, 18, 0))
	unseen(V3(4, 36, 4), heart * CF(-3.7, 18, 0))
	dark(V3(1, 36, 15), heart * CF(-25, 18, 0))
	dark(V3(26, 1, 16), heart * CF(-14, 34, 0))
	candles((heart * CF(-20.6, 0, 0)).Position, 4)
	local p = (heart * CF(-16, 9, 0)).Position
	light(p.X, p.Y, p.Z, 22, 0.8, amber)
end

local n = math.noise
local function rise(x, z) -- how much the cliff swells above its floor: flat under the tree, on the way to it and at the edge
	local out = math.sqrt((x - HUB.tree.X) ^ 2 + (z - HUB.tree.Z) ^ 2) - 36
	if z > HUB.tree.Z then
		out = math.min(out, math.abs(x) - 9)
	end
	local edge = math.min(78 - math.abs(x), 78 - math.abs(z + 262))
	return math.clamp(out / 12, 0, 1) * math.clamp(edge / 16, 0, 1) * (0.5 + 3.2 * n(x / 19, z / 19, 9))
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
		piece(name, CF(x, 9 + rise(x, z), z) * CFrame.Angles(0, R(turn), 0), scale)
	end
	for _, q in { -- those who did not come back from the dream
		{ "GraveTall", -15, -208, 12, -4 }, { "GraveBroken", 16, -213, -10, 0 }, { "GravePillar", -22, -222, 20, 5 }, { "GraveRound", 24, -226, -16, -6 }, { "GraveRound", -34, -212, 30, 7 },
		{ "GraveTall", 37, -215, -22, 4 }, { "GraveTomb", -42, -236, 65, 0 }, { "GraveBroken", 41, -240, -40, 0 }, { "GravePillar", 48, -262, -70, -7 }, { "GraveTall", -49, -264, 80, 6 },
	} do
		grave(q[1], CF(q[2], 9 + rise(q[2], q[3]), q[3]) * CFrame.Angles(0, R(q[4]), R(q[5])))
	end
	for _, q in { { -33, -200, 50, 0.5 }, { 34, -202, 160, 0.45 }, { -54, -246, 10, 0.7 }, { 55, -226, 230, 0.6 }, { 52, -286, 90, 0.65 }, { -50, -290, 300, 0.55 } } do -- the rock comes through
		stand("Crag", q[1], q[2], q[3], q[4])
		unseen(V3(7, 5, 6) * q[4], CF(q[1], 9 + rise(q[1], q[2]), q[2]) * CFrame.Angles(0, R(q[3]), 0))
	end
	for _, q in { { -50, -313, 12 }, { 42, -317, -10 }, { 64, -284, -84 }, { -65, -272, 86 }, { 66, -232, -94 }, { -64, -226, 96 } } do
		stand("Parapet", q[1], q[2], q[3])
	end
	for _, q in { { -34, -319, 40, 1.2 }, { 62, -306, 120, 1.3 }, { -64, -298, 70, 1.1 }, { 65, -256, 200, 1 }, { -65, -248, 250, 0.9 } } do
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
		if math.abs(x) > 24 then -- open behind the tree, so you see the sea
			grow(x + rng:NextNumber(-2, 2), rng:NextNumber(-316, -308))
		end
	end
	for z = -304, -196, 6 do
		for k = -1, 1, 2 do
			grow(k * rng:NextNumber(54, 64), z + rng:NextNumber(-2, 2))
		end
	end
	mist(V3(0, 4, -350), V3(260, 20, 40), 14)
end

------------------------------------------------------------------- the island
local function road(z)
	return -12 - (z - 246) * 0.27
end
local function glade(x, z) -- below 0 where the ground is trodden: under the gold tree and on the way to it, in the garden on the path, round the pond and in patches
	if z > 0 then
		local pond = math.sqrt((x + 252) ^ 2 + (z - 58) ^ 2) - 23
		local way = if z > 76 then math.abs(x + 236) - 7 else 1
		return math.min(pond, way, 1 - 9 * n(x / 13, z / 13, 21))
	end
	local out = math.sqrt((x - HUB.tree.X) ^ 2 + (z - HUB.tree.Z) ^ 2) - 40
	if z > HUB.tree.Z then
		out = math.min(out, math.abs(x) - 9)
	end
	return math.min(out, 1 - 9 * n(x / 11, z / 11, 21))
end
local function height(x, z) -- also whether a floor of ours lies there
	local sum, all, pad, floor = 0, 0, nil, false
	for _, r in ROOMS do
		local dx, dz = math.abs(x - r[2]) - r[4] / 2, math.abs(z - r[3]) - r[5] / 2
		local d, over = math.max(dx, dz), HIDDEN[r[1]]
		if d < 3 and over ~= true then
			pad, floor = r[6] - 4, r[1] ~= "North cliff"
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
		h = 7 + rise(x, z)
	end
	for _, p in WAYS do
		local a, b = p[1], p[2]
		local flat = V3(b.X - a.X, 0, b.Z - a.Z)
		local t = math.clamp(V3(x - a.X, 0, z - a.Z):Dot(flat) / flat:Dot(flat), 0, 1)
		if not p[4] and shelf >= 0 and (V3(x, 0, z) - V3(a.X, 0, a.Z) - flat * t).Magnitude < p[3] / 2 + 7 then
			h, floor = math.min(h, a.Y + (b.Y - a.Y) * t - 4), floor or p[5] > 5
		end
	end
	if math.abs(x + 245) < 52 and math.abs(z - 62) < 52 then -- open ground too, hollow under the pond
		h, floor = if (x + 252) ^ 2 + (z - 58) ^ 2 < 15 ^ 2 then -10 else -6 + 0.5 * n(x / 16, z / 16, 9), false
	end
	local a = math.atan2(z, x)
	local reach = (math.abs(x) / 330) ^ 2.6 + (math.abs(z) / (if z < 0 then 334 else 392)) ^ 2.6
	local r = math.sqrt(x * x + z * z)
	local out = r - r / math.max(reach, 1e-4) ^ (1 / 2.6) - 12 * n(math.cos(a) * 2.2, math.sin(a) * 2.2, 7)
	if out > 0 then
		h = math.min(h, h - out * 2.6 - 6 * n(x / 14, z / 14, 5))
	end
	return h, floor
end
local function bare(x, z) -- naked earth on the cliff: in patches, more of it towards the edge
	local edge = math.min(78 - math.abs(x), 78 - math.abs(z + 262))
	return edge > 0 and glade(x, z) > 0 and n(x / 15, z / 15, 40) > 0.3 - 0.35 * math.clamp(1 - edge / 34, 0, 1)
end
local function land()
	local T = workspace.Terrain
	local Y0, NY = -80, 27
	for _, area in { { -5, 4, -5, -3 }, { -5, -2, -1, 3 } } do -- the cliff and the west, the rest is not built yet
		for at = 0, (area[2] - area[1] + 1) * (area[4] - area[3] + 1) - 1 do
			local bx, bz = area[1] + at // (area[4] - area[3] + 1), area[3] + at % (area[4] - area[3] + 1)
			local X0, Z0 = bx * 80, bz * 80
			local mats, occ = {}, {}
			for i = 1, 20 do
				mats[i], occ[i] = {}, {}
				local cols, stone = {}, {}
				for k = 1, 20 do
					cols[k], stone[k] = height(X0 + i * 4 - 2, Z0 + k * 4 - 2)
				end
				for j = 1, NY do
					mats[i][j], occ[i][j] = {}, {}
					local y = Y0 + j * 4 - 2
					for k = 1, 20 do
						local x, z = X0 + i * 4 - 2, Z0 + k * 4 - 2
						local f = math.clamp((cols[k] - y) / 4 + 0.5, 0, 1)
						local sea = y > -68 and y < -56
						mats[i][j][k] = if f > 0 then (if not stone[k] and cols[k] > (if Z0 < -160 then 5 else -30) and cols[k] - y < 6 then (if glade(x, z) < 0 then M.LeafyGrass elseif bare(x, z) then M.Mud else M.Grass) else M.Slate) elseif sea then M.Water else M.Air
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
	round()
	throneRoom()
	library()
	cellar()
	dining()
	garden()
	north()
	root.Parent = script.Parent
	if what ~= "noland" then
		land()
	end
	return #root:GetDescendants()
end
return G
