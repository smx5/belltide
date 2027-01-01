-- Everything standing on the island. Dresser.all() rebuilds Workspace.World at edit time;
-- Dresser.shift(id) is called by the server between runs to dress the part of the map a shift changes.
local RS = game:GetService("ReplicatedStorage")
local WG = require(game.ServerStorage.WorldGen:Clone())
local D = require(RS.Shared.Data)
local Realm = require(RS.Shared.Realm)
local P = RS.Assets.Props
local rgb, M = Color3.fromRGB, Enum.Material
local rng = Random.new(7)
local root
local Dr = {}

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances = { workspace.Terrain }
local function ground(x, z)
	local h = workspace:Raycast(Vector3.new(x, 510, z), Vector3.new(0, -640, 0), ray)
	if h then
		return h.Position, h.Normal, h.Material
	end
	return Vector3.new(x, -30, z), Vector3.yAxis, M.Air
end
Dr.ground = ground

local KIND = { Pine = { "PineA", "PineB", "PineC" }, GoldenTree = { "GoldA", "GoldB" }, Boulder = { "RockA", "RockB", "RockC" }, Grave = { "GraveA", "GraveB" } }
local UNIT = { Pine = 0.62, GoldenTree = 1.05, Boulder = 1, DeadTree = 1, Bell = 0.95, Cathedral = 0.8, Crypt = 1, Statue = 1.5, Watchtower = 0.62, Coral = 1.1, Wreck = 0.62, Arch = 1 }
local function put(folder, name, x, z, scale, yaw, o)
	o = o or {}
	local v = KIND[name]
	local m = P[if v then v[rng:NextInteger(1, #v)] else name]:Clone()
	local s = scale * (UNIT[name] or 1)
	if math.abs(s - 1) > 0.01 then
		m:ScaleTo(s)
	end
	local g = ground(x, z)
	m:PivotTo(CFrame.new(x, (o.y or g.Y) - (o.sink or 0.6), z) * CFrame.Angles(0, math.rad(yaw or 0), 0) * CFrame.Angles(math.rad(o.pitch or 0), 0, math.rad(if o.lie then 0 else o.roll or 0)))
	if o.collide == false then
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.CanCollide, p.CanQuery = false, false
			end
		end
	end
	m.Parent = folder
	return m
end
-- plain plastic turns into the material its colour suggests: stone, timber, gilt, cloth
local function stuff(size, color, mat, o)
	if mat ~= M.SmoothPlastic or o and ((o.Transparency or 0) > 0.05 or o.Name == "Fall") then
		return mat
	end
	local h, s, v = color:ToHSV()
	h *= 360
	local lo, hi = math.min(size.X, size.Y, size.Z), math.max(size.X, size.Y, size.Z)
	local broad = size.X + size.Y + size.Z - lo - hi > 2.2
	if s > 0.42 and h >= 28 and h <= 55 and v > 0.5 then
		return M.Metal
	elseif s > 0.5 and (h < 12 or h > 55) then
		return if lo < 0.8 then M.Fabric else mat
	elseif s > 0.24 and (h <= 45 or h > 350) and v < 0.62 then
		return if broad then M.WoodPlanks else M.Wood
	elseif s > 0.22 then
		return mat
	end
	return if v > 0.86 then M.Marble elseif v > 0.22 then M.Limestone else M.Basalt
end
local function part(folder, size, cf, color, mat, o)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, stuff(size, color, mat, o)
	p.Anchored, p.TopSurface, p.BottomSurface, p.CanTouch = true, 0, 0, false
	for k, v in o or {} do
		(p :: any)[k] = v
	end
	p.Parent = folder
	return p
end

-- hewn rock: a chiselled mesh that still collides as a plain block, so walking and climbing feel the same
local function crag(folder, size, cf, color)
	local big = math.max(size.X, size.Y) > 11
	local n = math.floor(math.abs(cf.X * 3.7 + cf.Z * 1.9 + cf.Y))
	local p = P[if big then ({ "CragC", "CragD", "CragA", "CragD", "CragC" })[n % 5 + 1] else (if n % 2 == 0 then "CragA" else "CragB")]:Clone()
	p.Size, p.CFrame, p.Color = Vector3.new(size.X * 1.14, size.Y * 1.03, size.Z * 1.12), if n % 3 == 0 then cf * CFrame.Angles(0, math.pi, 0) else cf, color
	p.Parent = folder
	return p
end
Dr.crag = crag

-- fire bowl with light and embers
local function brazier(f, x, z, color, small)
	local g = ground(x, z)
	local h = if small then 0.9 else 3.6
	if not small then
		part(f, Vector3.new(h, 0.7, 0.7), CFrame.new(g + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(44, 40, 40), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
	local bowl = part(f, Vector3.new(0.9, 2.6, 2.6), CFrame.new(g + Vector3.new(0, h, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(58, 48, 42), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	part(f, Vector3.new(0.2, 2, 2), CFrame.new(g + Vector3.new(0, h + 0.45, 0)) * CFrame.Angles(0, 0, math.pi / 2), color:Lerp(rgb(60, 30, 20), 0.4), M.CrackedLava, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	local at = Instance.new("Attachment")
	at.WorldCFrame = CFrame.new(g + Vector3.new(0, h + 0.6, 0))
	at.Parent = bowl
	at.WorldCFrame = CFrame.new(g + Vector3.new(0, h + 0.6, 0))
	at:SetAttribute("Size", 2.6) at:SetAttribute("Tint", color) at:AddTag("Fire") -- drawn by the client, see Fire
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, if small then 24 else 34, 2.4, false
	l.Parent = at
end

local function chest(f, x, z, yaw, tier)
	local m = put(f, "Coffer", x, z, 1, yaw, { sink = 0.15 })
	local c = part(m, Vector3.new(5, 4, 3.6), m:GetPivot() * CFrame.new(0, 2, 0), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false })
	m.PrimaryPart = c
	c.Name = "Chest"
	c:AddTag("Chest")
	c:AddTag("Interact")
	c:SetAttribute("Kind", "chest")
	c:SetAttribute("Label", "Open chest")
	c:SetAttribute("Tier", tier)
end
local function shrine(f, x, z, yaw)
	local m = put(f, "Shrine", x, z, 1.05, yaw, { sink = 0.3 })
	local s = part(m, Vector3.new(6, 6, 4), m:GetPivot() * CFrame.new(0, 5, 0), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanCollide = false, CanQuery = false })
	m.PrimaryPart = s
	s.Name = "Shrine"
	s:AddTag("Shrine")
	s:AddTag("Interact")
	s:SetAttribute("Kind", "shrine")
	s:SetAttribute("Label", "Ring the shrine bell")
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = rgb(255, 178, 96), 30, 1.3
	l.Parent = s
	local at = Instance.new("Attachment")
	at.Parent = s
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(rgb(255, 214, 140))
	pe.LightEmission, pe.Rate, pe.Lifetime = 1, 9, NumberRange.new(2, 3.6)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.32), NumberSequenceKeypoint.new(1, 0) })
	pe.Speed, pe.SpreadAngle = NumberRange.new(0.6, 2), Vector2.new(180, 180)
	pe.Shape, pe.ShapeInOut = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeInOut.Outward
	pe.Parent = s
end
local function crates(f, x, z, n)
	for i = 1, n do
		local px, pz = x + rng:NextNumber(-6, 6), z + rng:NextNumber(-6, 6)
		local g = ground(px, pz)
		local barrel = rng:NextNumber() < 0.5
		local s = rng:NextNumber(2.2, 3.2)
		local c = part(f, if barrel then Vector3.new(s * 1.2, s, s) else Vector3.one * s, CFrame.new(g + Vector3.new(0, s * (if barrel then 0.6 else 0.5) - 0.1, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), if barrel then math.pi / 2 else 0), rgb(116, 82, 54):Lerp(rgb(70, 52, 40), rng:NextNumber()), M.SmoothPlastic, if barrel then { Shape = Enum.PartType.Cylinder } else nil)
		c:AddTag("Smash")
	end
end
local function tent(f, x, z, yaw, col)
	local g = ground(x, z)
	local cf = CFrame.new(g) * CFrame.Angles(0, math.rad(yaw), 0)
	for s = -1, 1, 2 do
		part(f, Vector3.new(0.35, 13.5, 17), cf * CFrame.new(s * 4.1, 5, 0) * CFrame.Angles(0, 0, math.rad(38 * s)), col:Lerp(rgb(20, 16, 14), if s > 0 then 0.1 else 0.25), M.SmoothPlastic)
		part(f, Vector3.new(13, 0.6, 0.6), cf * CFrame.new(0, 5.4, 8.7 * s) * CFrame.Angles(0, 0, math.pi / 2), rgb(74, 54, 40), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
	part(f, Vector3.new(18.5, 0.6, 0.6), cf * CFrame.new(0, 10.3, 0) * CFrame.Angles(0, math.pi / 2, 0), rgb(74, 54, 40), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	part(f, Vector3.new(11, 0.3, 14), cf * CFrame.new(0, 0.1, 0), rgb(92, 70, 58), M.SmoothPlastic)
end
local function banner(f, x, z, yaw, col)
	local g = ground(x, z)
	local cf = CFrame.new(g) * CFrame.Angles(0, math.rad(yaw), 0)
	part(f, Vector3.new(17, 0.5, 0.5), cf * CFrame.new(0, 8, 0) * CFrame.Angles(0, 0, math.pi / 2), rgb(60, 44, 36), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	part(f, Vector3.new(4.4, 0.35, 0.35), cf * CFrame.new(1.6, 15.6, 0), rgb(60, 44, 36), M.SmoothPlastic)
	local b = part(f, Vector3.new(3.6, 9, 0.12), cf * CFrame.new(1.8, 11, 0), col, M.SmoothPlastic, { CanCollide = false })
	b:AddTag("Banner")
	part(f, Vector3.new(1.4, 1.4, 0.2), cf * CFrame.new(1.8, 12, 0) * CFrame.Angles(0, 0, math.pi / 4), rgb(232, 206, 146), M.SmoothPlastic, { CanCollide = false })
end
local function tree(f, name, x, z, s, yaw, o)
	local t = put(f, name, x, z, s, yaw, { sink = 1.4, collide = false, color = o and o.color })
	local g = ground(x, z)
	part(f, Vector3.new(14, 2.2 * s, 2.2 * s), CFrame.new(g + Vector3.new(0, 6, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(60, 50, 40), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Transparency = 1, CastShadow = false })
	return t
end
local function ring(n, r, from, to, fn)
	for i = 0, n - 1 do
		local a = math.rad(from + (to - from) * i / n)
		fn(math.cos(a) * r, math.sin(a) * r, -math.deg(a) + 90, i)
	end
end
local function folder(n)
	local f = Instance.new("Model")
	f.Name = n
	return f
end
local FIRE, SEA, GOLD = rgb(255, 150, 70), rgb(110, 236, 224), rgb(255, 168, 84)

local Site = {}
function Site.Belfry(f, x, z)
	put(f, "Bell", x, z - 72, 1.25, 0, { sink = 2 })
	ring(4, 66, 45, 405, function(a, b, y)
		put(f, "Statue", x + a, z + b, 0.72, y + 180)
	end)
	ring(8, 68, 22, 382, function(a, b)
		brazier(f, x + a, z + b, GOLD)
	end)
	put(f, "Arch", x + 76, z + 4, 1.5, 90) put(f, "Arch", x - 76, z - 4, 1.5, 90) put(f, "Arch", x + 4, z + 76, 1.5, 0)
	shrine(f, x + 16, z - 48, 160)
	crates(f, x - 54, z + 30, 5)
end
function Site.Cathedral(f, x, z)
	put(f, "Cathedral", x, z - 74, 1.9, 0, { sink = 3 })
	for i = 0, 3 do
		for s = -1, 1, 2 do
			put(f, "Arch", x + s * 34, z - 34 + i * 26, 1.35, 90)
		end
	end
	for s = -1, 1, 2 do
		put(f, "Statue", x + s * 24, z + 62, 0.85, 0)
		put(f, "Wall", x + s * 78, z - 30, 1.1, 90 * s)
		put(f, "WallBroken", x + s * 80, z + 8, 1.1, 90 * s)
		put(f, "Coral", x + s * 62, z + 36, 1.1, 40 * s)
		brazier(f, x + s * 16, z + 44, SEA) brazier(f, x + s * 16, z + 4, SEA) brazier(f, x + s * 16, z - 32, SEA)
	end
	chest(f, x, z - 48, 0, 2) chest(f, x + 56, z - 8, 90, 2) chest(f, x - 58, z + 2, -90, 1)
	shrine(f, x + 40, z + 70, 200)
	crates(f, x - 50, z + 50, 5)
end
function Site.Gravewatch(f, x, z)
	for i = 1, 44 do
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(44, 72)
		put(f, "Grave", x + math.cos(a) * r, z + math.sin(a) * r, rng:NextNumber(1, 1.7), rng:NextNumber(0, 360), { roll = rng:NextNumber(-10, 10), sink = 0.8 })
	end
	ring(5, 66, 10, 370, function(a, b, y) put(f, "Crypt", x + a, z + b, 0.85, y + 180) end)
	ring(6, 58, 40, 400, function(a, b) tree(f, "DeadTree", x + a, z + b, rng:NextNumber(0.8, 1.2), rng:NextNumber(0, 360)) end)
	put(f, "Statue", x, z - 62, 1.1, 0)
	ring(4, 48, 0, 360, function(a, b) brazier(f, x + a, z + b, rgb(150, 220, 160)) end)
	chest(f, x - 44, z + 30, 40, 1) chest(f, x + 50, z - 24, -70, 2) shrine(f, x + 30, z + 50, 210)
end
function Site.FortVesper(f, x, z)
	ring(18, 76, 0, 360, function(a, b, y, i)
		if i % 6 ~= 0 then
			put(f, if i % 5 == 2 then "WallBroken" else "Wall", x + a, z + b, 1.25, y, { sink = 1.5 })
		end
	end)
	ring(3, 78, 60, 420, function(a, b, y) put(f, "Watchtower", x + a, z + b, 1.25, y) end)
	ring(3, 76, 0, 360, function(a, b, y) put(f, "Arch", x + a, z + b, 1.6, y) end)
	ring(6, 56, 30, 390, function(a, b, y) brazier(f, x + a, z + b, FIRE) end)
	ring(5, 60, 12, 372, function(a, b, y) banner(f, x + a, z + b, y, rgb(92, 66, 160)) end)
	tent(f, x - 50, z + 22, 70, rgb(110, 84, 150)) tent(f, x + 46, z - 34, 130, rgb(110, 84, 150))
	chest(f, x - 58, z - 20, 90, 2) chest(f, x + 20, z + 60, 180, 2) chest(f, x + 54, z + 20, -90, 1) shrine(f, x - 26, z - 54, 20)
	crates(f, x + 50, z - 8, 6) crates(f, x - 40, z + 46, 6)
end
function Site.Wreckers(f, x, z)
	put(f, "Wreck", x + 34, z + 44, 2.6, 60, { roll = 14, sink = 9 })
	put(f, "Wreck", x - 52, z + 40, 1.7, -30, { roll = -20, sink = 8 })
	ring(5, 50, 170, 380, function(a, b) put(f, "Coral", x + a, z + b, rng:NextNumber(0.5, 1), rng:NextNumber(0, 360)) end)
	ring(5, 34, 0, 360, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	tent(f, x - 30, z - 34, 40, rgb(130, 110, 84)) tent(f, x + 20, z - 44, 100, rgb(130, 110, 84))
	crates(f, x, z - 20, 8) crates(f, x + 40, z, 7)
	chest(f, x + 10, z + 26, 180, 2) chest(f, x - 46, z + 4, 90, 1) shrine(f, x - 4, z - 58, 0)
end
function Site.Saltmarsh(f, x, z)
	ring(11, 62, 0, 360, function(a, b) tree(f, "DeadTree", x + a + rng:NextNumber(-12, 12), z + b + rng:NextNumber(-12, 12), rng:NextNumber(0.9, 1.6), rng:NextNumber(0, 360)) end)
	ring(4, 44, 30, 390, function(a, b, y) put(f, "Crypt", x + a, z + b, rng:NextNumber(0.6, 0.9), y, { sink = 5, roll = rng:NextNumber(-9, 9) }) end)
	ring(7, 40, 0, 360, function(a, b) put(f, "Coral", x + a, z + b, rng:NextNumber(0.4, 0.8), rng:NextNumber(0, 360)) end)
	ring(5, 30, 0, 360, function(a, b) brazier(f, x + a, z + b, SEA) end)
	chest(f, x + 24, z - 40, 200, 1) chest(f, x - 36, z + 26, 60, 2) shrine(f, x + 48, z - 50, 220)
end
function Site.GoldenGrove(f, x, z)
	put(f, "GreatTree", x + 8, z - 92, 1.15, 0, { sink = 3 })
	ring(13, 66, -40, 220, function(a, b) tree(f, "GoldenTree", x + a, z + b, rng:NextNumber(0.8, 1.25), rng:NextNumber(0, 360)) end)
	ring(3, 54, 90, 450, function(a, b, y) put(f, "Arch", x + a, z + b, 1.2, y) end)
	put(f, "Statue", x - 46, z - 30, 0.7, 120)
	ring(5, 46, 0, 360, function(a, b) brazier(f, x + a, z + b, GOLD) end)
	chest(f, x + 6, z - 44, 180, 2) chest(f, x - 48, z + 22, 90, 1) shrine(f, x + 40, z + 42, 230)
end
function Site.WarCamp(f, x, z)
	ring(7, 52, 0, 360, function(a, b, y) tent(f, x + a, z + b, y + 180, rgb(142, 48, 42):Lerp(rgb(150, 128, 98), rng:NextNumber(0, 0.7))) end)
	ring(7, 40, 26, 386, function(a, b, y) banner(f, x + a, z + b, y, rgb(140, 36, 40)) end)
	ring(3, 22, 0, 360, function(a, b) brazier(f, x + a, z + b, FIRE, true) end)
	crates(f, x + 26, z + 26, 7) crates(f, x - 28, z + 20, 7) crates(f, x, z - 34, 5)
	chest(f, x + 40, z - 24, 230, 1) chest(f, x - 40, z - 10, 100, 1) shrine(f, x + 10, z - 62, 0)
end
function Site.Watchtower(f, x, z)
	put(f, "Watchtower", x, z - 34, 2.1, 0, { sink = 3 })
	ring(7, 48, 20, 160, function(a, b, y) put(f, if a > 0 then "WallBroken" else "Wall", x + a, z + b, 0.95, y, { sink = 2 }) end)
	ring(4, 30, 20, 380, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	put(f, "Statue", x + 36, z + 10, 0.6, -90)
	chest(f, x - 30, z - 6, 90, 2) chest(f, x + 4, z + 6, 180, 2) shrine(f, x + 24, z + 34, 200) crates(f, x - 28, z + 24, 6)
end
function Site.Chapel(f, x, z)
	put(f, "Cathedral", x, z - 56, 0.95, 0, { sink = 2 })
	ring(5, 52, 20, 200, function(a, b, y) put(f, "Arch", x + a, z + b, 1.05, y) end)
	for i = 1, 14 do
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(42, 56)
		put(f, "Grave", x + math.cos(a) * r, z + math.sin(a) * r, rng:NextNumber(0.9, 1.4), rng:NextNumber(0, 360), { roll = rng:NextNumber(-8, 8) })
	end
	ring(6, 40, 0, 360, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	chest(f, x, z - 38, 180, 1) chest(f, x + 40, z + 8, -90, 1) shrine(f, x - 34, z + 34, 150)
end

------------------------------------------------------------------- building blocks. cf stands on the ground, -Z is the front
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local STONE, STONE2, DARK, ROOF, ROOF2, WOOD, PLASTER, CLOTH = rgb(116, 112, 107), rgb(92, 90, 89), rgb(48, 47, 52), rgb(58, 62, 72), rgb(88, 58, 48), rgb(80, 58, 46), rgb(128, 116, 104), rgb(104, 32, 40)
local function box(f, cf, x, y, z, col, o)
	return part(f, V3(x, y, z), cf * CF(0, y / 2, 0), col, M.SmoothPlastic, o)
end
local function pyramid(f, cf, w, h, col)
	for i = 0, 3 do
		local p = Instance.new("CornerWedgePart")
		p.Size, p.CFrame, p.Color, p.Material = V3(w / 2, h, w / 2), cf * ANG(0, math.pi / 2 * i, 0) * CF(-w / 4, h / 2, w / 4), col, M.SmoothPlastic
		p.Anchored, p.CanTouch = true, false
		p.Parent = f
	end
end
-- glass: about one pane in three has somebody behind it
local function pane(f, cf, x, y, z, lit)
	local on = lit or rng:NextNumber() < 0.36
	box(f, cf, x, y, z, if on then rgb(184, 104, 44) else rgb(30, 34, 44), { Material = if on then M.Neon else M.SmoothPlastic, CanCollide = false, CanQuery = false, CastShadow = false })
end
local BEAM = rgb(58, 44, 38)
local function gable(f, cf, w, d, h, col) -- ridge along X
	for s = 0, 1 do
		local p = Instance.new("WedgePart")
		p.Size, p.CFrame, p.Color, p.Material = V3(w, h, d / 2), cf * ANG(0, math.pi * s, 0) * CF(0, h / 2, -d / 4), col, M.SmoothPlastic
		p.Anchored, p.CanTouch = true, false
		p.Parent = f
		-- three heavy courses of shingle, each lapped over the one below and none of them quite straight
		local run, L = d / 2, math.sqrt(d * d / 4 + h * h)
		for k = 0, 2 do
			local t = (k + 0.42) / 3
			box(f, cf * ANG(0, math.pi * s, 0) * CF(rng:NextNumber(-0.25, 0.25), t * h + 0.1, -run + t * run) * ANG(-math.atan2(h, run), rng:NextNumber(-0.012, 0.012), 0), w + 2.4 - k * 0.5, 0.9 - k * 0.12, L / 3 + 1.4, col:Lerp(DARK, 0.1 + 0.16 * ((k + s) % 2) + rng:NextNumber(0, 0.1)), { CanQuery = false })
		end
		for q = -1, 1, 2 do -- barge boards
			box(f, cf * ANG(0, math.pi * s, 0) * CF(q * (w / 2 + 0.7), h * 0.5 - 0.2, -run / 2) * ANG(-math.atan2(h, run), 0, 0), 0.7, 1.3, L + 1.6, BEAM, { CanCollide = false, CanQuery = false })
		end
	end
	box(f, cf * CF(0, h + 0.2, 0) * ANG(0, 0, rng:NextNumber(-0.012, 0.012)), w + 3, 1, 1.5, BEAM, { CanQuery = false })
end
local function merlons(f, cf, len, z)
	local n = math.max(2, math.floor(len / 11))
	for i = 1, n do
		box(f, cf * CF((i - 0.5) / n * len - len / 2, 0, z), 5, 3.6, 1.8, STONE)
	end
end
local function wall(f, cf, len, h, t, col, plain)
	box(f, cf * CF(0, -12, 0), len, h + 12, t, col or STONE2)
	box(f, cf * CF(0, h - 1.4, 0), len, 1.4, t + 3, STONE)
	if not plain then
		merlons(f, cf * CF(0, h, 0), len, -t / 2 - 0.4)
	end
end
local function tower(f, cf, w, h, roof, col, lit, spire)
	box(f, cf * CF(0, -14, 0), w, h + 14, w, col or STONE2)
	box(f, cf * CF(0, h, 0), w + 5, 5, w + 5, STONE)
	box(f, cf * CF(0, h + 5, 0), w - 3, 8, w - 3, DARK)
	box(f, cf * CF(0, -2, 0), w + 3, 6, w + 3, STONE)
	box(f, cf * CF(0, h * 0.36, 0), w + 1.4, 1.3, w + 1.4, STONE)
	for i = 0, 3 do
		local c = cf * ANG(0, math.pi / 2 * i, 0)
		if lit then
			box(f, c * CF(0, h * 0.55, -w / 2 - 0.1), 2, 8, 0.5, lit, { Material = M.Neon, CanCollide = false })
		else
			pane(f, c * CF(0, h * 0.55, -w / 2 - 0.05), 1.8, 7.6, 0.5)
		end
		box(f, c * CF(0, h * 0.55 - 1.2, -w / 2 - 0.3), 4, 1.2, 1.2, STONE) box(f, c * CF(0, h * 0.55 + 7.8, -w / 2 - 0.3), 4, 1.4, 1.2, STONE)
		for q = -1, 1, 2 do
			box(f, c * CF(q * 1.5, h * 0.55, -w / 2 - 0.2), 0.8, 7.8, 0.9, STONE)
			box(f, c * CF(q * (w / 2 - 0.9), 0, -w / 2 - 0.35), 2.4, h, 1.2, (col or STONE2):Lerp(DARK, 0.25)) -- corner stones run the whole height
			box(f, c * CF(q * w * 0.27, h - 3.4, -w / 2 - 0.9), 1.6, 3.6, 2, STONE) -- corbels under the crown
		end
	end
	if spire then
		for i = 0, 3 do
			merlons(f, cf * ANG(0, math.pi / 2 * i, 0) * CF(0, h + 5, 0), w + 4, -w / 2 - 1.6)
		end
		box(f, cf * CF(0, h + 13, 0), w + 1, 1.6, w + 1, STONE)
		pyramid(f, cf * CF(0, h + 14.6, 0), w + 2, w * 2.5, roof or ROOF)
		box(f, cf * CF(0, h + 13 + w * 2.5, 0), 0.7, 9, 0.7, rgb(150, 118, 66))
	elseif roof == ROOF2 or w < 17 then -- humbler places keep their roofs
		pyramid(f, cf * CF(0, h + 12, 0), w + 7, w * 1.45, roof or ROOF)
	else -- a broken crown of battlements
		local top = cf * CF(0, h + 13, 0)
		box(f, top, w + 6, 3.4, w + 6, STONE)
		for i = 0, 3 do
			for q = -1, 1 do
				local tall = rng:NextNumber(3.5, 7)
				if rng:NextNumber() > 0.12 then
					box(f, top * ANG(0, math.pi / 2 * i, 0) * CF(q * (w + 1) / 2.4, 3.4, -(w + 6) / 2 + 1.4), w * 0.2, tall, 2.8, if q == 0 then STONE2 else STONE)
				end
			end
		end
	end
end
local function stairs(f, cf, w, rise, run, n) -- climbs towards -Z
	for i = 1, n do
		box(f, cf * CF(0, 0, -(i - 0.5) * run), w, rise * i, run, if i % 2 == 0 then STONE else STONE2)
	end
end
-- four walls, a doorway in the front (and back when asked), a floor and a roof
local function hall(f, cf, w, d, h, o)
	o = o or {}
	local col, t, dw, dh = o.col or STONE2, o.t or 2, o.door or 9, o.doorH or 11
	box(f, cf * CF(0, -6, 0), w + 2, 6.4, d + 2, o.floor or rgb(92, 86, 88))
	for s = -1, 1, 2 do
		box(f, cf * CF(s * (w / 2 - t / 2), 0, 0), t, h, d, col)
		if s == -1 or o.back then
			for k = -1, 1, 2 do
				box(f, cf * CF(k * (w + dw) / 4, 0, s * (d / 2 - t / 2)), (w - dw) / 2, h, t, col)
			end
			box(f, cf * CF(0, dh, s * (d / 2 - t / 2)), dw, h - dh, t, col)
		else
			box(f, cf * CF(0, 0, d / 2 - t / 2), w, h, t, col)
		end
	end
	if o.flat then
		box(f, cf * CF(0, h, 0), w + 4, 3, d + 4, STONE)
		for k = 0, 3 do
			local long = if k % 2 == 0 then w else d
			merlons(f, cf * CF(0, h + 3, 0) * ANG(0, math.pi / 2 * k, 0), long, -(if k % 2 == 0 then d else w) / 2 - 1)
		end
	elseif not o.open then
		if d > w then
			gable(f, cf * CF(0, h, 0) * ANG(0, math.pi / 2, 0), d + 3, w + 4, o.rise or w * 0.5, o.roof or ROOF)
		else
			gable(f, cf * CF(0, h, 0), w + 3, d + 4, o.rise or d * 0.5, o.roof or ROOF)
		end
	end
	if o.lit ~= false then
		for s = -1, 1, 2 do
			for k = -1, 1, 2 do
				local c = cf * CF(s * (w / 2 + 0.05), h * 0.45, k * d * 0.24)
				pane(f, c, 0.3, h * 0.26, 2.6)
				box(f, c * CF(s * 0.2, -0.6, 0), 0.7, 0.6, 3.8, BEAM, { CanCollide = false }) box(f, c * CF(s * 0.2, h * 0.26, 0), 0.7, 0.6, 3.8, BEAM, { CanCollide = false })
				box(f, c * CF(s * 0.2, 0, 0), 0.4, h * 0.26, 0.35, BEAM, { CanCollide = false })
				for q = -1, 1, 2 do -- shutters
					box(f, c * CF(s * 0.35, -0.2, q * 2.1) * ANG(0, s * q * 0.35, 0), 0.35, h * 0.26 + 0.4, 1.5, WOOD, { CanCollide = false })
				end
			end
		end
	end
	if not o.flat then -- a timber frame: posts, rails and braces standing proud of the wall, on a stone footing
		local soft = { CanCollide = false, CanQuery = false }
		for s = -1, 1, 2 do
			box(f, cf * CF(s * (w / 2 + 0.25), -1, 0), 1, 3.4, d + 1.4, STONE2) 
			for k = -1, 1, 2 do
				box(f, cf * CF(s * w / 2, -0.5, k * d / 2), 1.5, h + 0.8, 1.5, BEAM, soft)
				local len = (w - dw) / 2
				if k == -1 or o.back then
					box(f, cf * CF(s * (w + dw) / 4, h * 0.48, k * (d / 2 + 0.1)) * ANG(0, 0, s * 0.5) * CF(0, -h * 0.42, 0), 0.8, h * 0.84, 0.5, BEAM, soft)
					box(f, cf * CF(s * (dw / 2 + 0.5), 0, k * (d / 2 + 0.15)), 1.2, dh + 0.4, 1, BEAM, soft)
				else
					box(f, cf * CF(s * w * 0.2, 0, k * (d / 2 + 0.1)), 0.9, h, 0.6, BEAM, soft)
				end
			end
			box(f, cf * CF(s * (w / 2 + 0.15), h - 1, 0), 0.7, 1.1, d, BEAM, soft)
			box(f, cf * CF(0, h - 1, s * (d / 2 + 0.15)), w, 1.1, 0.7, BEAM, soft)
		end
		box(f, cf * CF(0, dh, -d / 2 - 0.3), dw + 3.4, 1.3, 1.6, BEAM, soft)
	end
end
local function lamp(f, cf, col, range)
	box(f, cf, 0.8, 9, 0.8, DARK)
	local b = box(f, cf * CF(0, 9, 0), 1.8, 2, 1.8, col:Lerp(rgb(150, 74, 24), 0.55), { Material = M.Neon, CanCollide = false })
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = col, range or 30, 1.1
	l.Parent = b
end
local function torch(f, cf, col) -- fire bowl at an exact place
	local b = box(f, cf * CF(0, 3, 0), 2.6, 0.9, 2.6, DARK)
	box(f, cf, 0.7, 3, 0.7, DARK)
	box(f, cf * CF(0, 3.9, 0), 1.9, 0.3, 1.9, col:Lerp(rgb(60, 30, 20), 0.4), { Material = M.CrackedLava, CanCollide = false })
	local at = Instance.new("Attachment")
	at.Parent = b
	at.WorldCFrame = CF((cf * CF(0, 4, 0)).Position)
	at:SetAttribute("Size", 2.4) at:SetAttribute("Tint", col) at:AddTag("Fire")
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = col, 40, 2
	l.Parent = b
end
local function at(m, cf) -- move something made on the ground to an exact place
	m:PivotTo(cf)
	return m
end
local function chestAt(f, cf, tier)
	local m = put(f, "Coffer", cf.X, cf.Z, 1, 0, {})
	m:PivotTo(cf)
	local c = part(m, V3(5, 4, 3.6), cf * CF(0, 2, 0), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false })
	m.PrimaryPart = c
	c.Name = "Chest"
	c:SetAttribute("Kind", "chest") c:SetAttribute("Label", "Open chest") c:SetAttribute("Tier", tier)
	c:AddTag("Chest") c:AddTag("Interact")
	return c
end
local function spotAt(f, cf, kind, label, info) -- an invisible thing to walk up to
	local p = part(f, V3(5, 6, 5), cf * CF(0, 3, 0), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanCollide = false, CanQuery = false })
	p.Name = kind
	p:SetAttribute("Kind", kind) p:SetAttribute("Label", label) p:SetAttribute("Info", info or "")
	p:AddTag("Interact")
	return p
end
local function stand(x, z, yaw) -- ground frame
	return CF((ground(x, z))) * ANG(0, math.rad(yaw or 0), 0)
end
Dr.stand = stand
local function merchantSpot(f, x, z, yaw)
	local p = part(f, V3(1, 1, 1), stand(x, z, yaw), rgb(0, 0, 0), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	p.Name = "MerchantSpot"
	p:AddTag("MerchantSpot")
end
local function standing(f, x, z, h, yaw)
	box(f, stand(x, z, yaw) * CF(0, -3, 0) * ANG(math.rad(rng:NextNumber(-5, 5)), 0, math.rad(rng:NextNumber(-5, 5))), rng:NextNumber(4, 6), h + 3, rng:NextNumber(2.4, 3.6), if rng:NextNumber() < 0.5 then STONE else STONE2)
end

------------------------------------------------------------------- the castle at the heart of the island
function Site.Keep(f, x, z)
	local o = CF(x, D.POI.Keep.h, z)
	-- curtain wall: eight sides, a gate to the west, south and east, a breach in the north-east
	for i = 0, 7 do
		local cf = o * ANG(0, math.rad(-45 * i), 0) * CF(0, 0, -170) -- 0 north, 2 east, 4 south, 6 west
		if i % 2 == 0 and i > 0 then
			for s = -1, 1, 2 do
				wall(f, cf * CF(s * 48, 0, 0), 46, 40, 12)
				tower(f, cf * CF(s * 21, 0, 0), 18, 52, ROOF)
			end
			box(f, cf * CF(0, 27, 0), 26, 14, 14, STONE2)
			merlons(f, cf * CF(0, 41, 0), 26, -7)
			for k = -2, 2 do
				box(f, cf * CF(k * 4.6, 21, -3), 0.8, 9, 0.8, DARK)
			end
			box(f, cf * CF(0, 24, -7.4), 9, 14, 0.4, CLOTH, { CanCollide = false })
		elseif i == 1 then
			wall(f, cf * CF(-44, 0, 0), 54, 40, 12) wall(f, cf * CF(50, 0, 0), 42, 22, 12, nil, true)
			box(f, cf * CF(8, -2, 6) * ANG(0.3, 0.6, 0.2), 14, 9, 12, STONE2) box(f, cf * CF(-6, -3, -8) * ANG(0.2, 1.4, 0.4), 10, 8, 12, STONE)
		else
			wall(f, cf, 142, 40, 12)
		end
		tower(f, o * ANG(0, math.rad(-45 * i - 22.5), 0) * CF(0, 0, -184), 28, 66 + (i * 5 % 4) * 9, ROOF, nil, nil, i % 2 == 1)
	end
	-- stairs up to the wall walk
	for _, i in { 3, 7, 5 } do
		local cf = o * ANG(0, math.rad(-45 * i), 0) * CF(-34, 0, -158) * ANG(0, -math.pi / 2, 0)
		stairs(f, cf, 9, 2, 3.4, 20)
	end
	chestAt(f, o * ANG(0, math.rad(-45 * 3), 0) * CF(56, 40, -170), 2)
	chestAt(f, o * ANG(0, math.rad(-45 * 5), 0) * CF(-56, 40, -170), 2)
	-- the mound and the great stair
	local k = o * CF(0, 0, -34)
	box(f, k * CF(0, -8, 0), 156, 24, 132, STONE2)
	box(f, k * CF(0, 14.6, 0), 160, 1.6, 136, STONE)
	stairs(f, k * CF(0, 0, 66 + 34), 54, 2, 4.25, 8)
	for s = -1, 1, 2 do
		box(f, k * CF(s * 30, 0, 83), 5, 19, 34, STONE)
		torch(f, k * CF(s * 30, 19, 97), FIRE)
		at(put(f, "Statue", x, z, 1.1, 0), k * CF(s * 44, 15.5, 56) * ANG(0, math.pi, 0))
	end
	-- the great hall
	local h = k * CF(0, 16.2, -6) * ANG(0, math.pi, 0)
	hall(f, h, 88, 96, 52, { t = 4, door = 22, doorH = 26, flat = true, back = false, floor = rgb(84, 80, 92), lit = false })
	box(f, h * CF(0, 0.45, -4), 14, 0.2, 80, CLOTH, { CanCollide = false })
	for s = -1, 1, 2 do
		for i = 0, 3 do
			box(f, h * CF(s * 25, 0, -30 + i * 20), 6, 52, 6, STONE)
			pane(f, h * CF(s * 42.2, 16, -30 + i * 20), 0.4, 24, 6, i % 2 == 0)
			box(f, h * CF(s * 45.4, 0, -20 + i * 20), 5, 44, 4, STONE) box(f, h * CF(s * 45.4, 44, -20 + i * 20), 3, 6, 3, STONE2) -- buttresses
			if i % 2 == 0 then
				torch(f, h * CF(s * 17, 0.4, -20 + i * 18), FIRE)
			end
			box(f, h * CF(s * 21.8, 24, -30 + i * 20), 0.3, 20, 5, CLOTH, { CanCollide = false })
		end
		tower(f, h * CF(s * 44, 0, -48), 22, 112, ROOF, nil, nil, true) tower(f, h * CF(s * 44, 0, 48), 22, 138 + s * 9, ROOF, nil, nil, true)
	end
	for i = 1, 3 do -- the dais and the empty throne
		box(f, h * CF(0, 0, 34 + i * 2.2), 40 - i * 6, i * 1.5, 18, STONE)
	end
	box(f, h * CF(0, 4.5, 41), 8, 15, 2.4, rgb(196, 156, 84)) box(f, h * CF(0, 4.5, 37.5), 8, 3.4, 6, rgb(120, 40, 46))
	chestAt(f, h * CF(-30, 0.4, 40) * ANG(0, 0, 0), 3) chestAt(f, h * CF(30, 0.4, 40), 3)
	-- the bell spire
	local s = h * CF(0, 55, 14)
	box(f, s, 46, 58, 46, STONE2)
	for i = 0, 3 do
		local c = s * ANG(0, math.pi / 2 * i, 0)
		box(f, c * CF(-23, 0, -23), 7, 118, 7, STONE) pyramid(f, c * CF(-23, 118, -23), 8, 24, ROOF)
		box(f, c * CF(0, 56, -23.4), 46, 2.4, 1.6, STONE)
		for q = -1, 1 do
			pane(f, c * CF(q * 11, 66, -23.2), 4, 30, 0.6, q == 0) box(f, c * CF(q * 11, 64, -23.6), 6.4, 1.6, 1.6, STONE) box(f, c * CF(q * 11, 96, -23.6), 6.4, 1.6, 1.6, STONE)
		end
	end
	box(f, s * CF(0, 58, 0), 46, 52, 46, STONE2)
	local foot = s
	s = s * CF(0, 52, 0) -- everything from the belfry up stands higher
	box(f, s * CF(0, 58, 0), 52, 5, 52, STONE)
	for i = 0, 3 do
		local c = s * ANG(0, math.pi / 2 * i, 0)
		box(f, c * CF(-19, 63, -19), 7, 26, 7, STONE)
		pane(f, foot * ANG(0, math.pi / 2 * i, 0) * CF(0, 18, -23.2), 8, 26, 0.6, true)
	end
	at(put(f, "Bell", x, z, 0.8, 0, { collide = false }), s * CF(0, 61, 0))
	box(f, s * CF(0, 89, 0), 50, 4, 50, STONE)
	pyramid(f, s * CF(0, 93, 0), 54, 138, ROOF)
	-- the outer ward
	hall(f, o * CF(112, 0, -40) * ANG(0, math.pi / 2, 0), 60, 36, 22, { roof = ROOF, door = 12, doorH = 15 }) -- chapel
	hall(f, o * CF(-114, 0, -40) * ANG(0, -math.pi / 2, 0), 60, 34, 20, { roof = ROOF2, door = 12, doorH = 14 }) -- armoury
	hall(f, o * CF(104, 0, 60) * ANG(0, math.rad(50), 0), 34, 24, 13, { col = PLASTER, roof = ROOF2 })
	hall(f, o * CF(-100, 0, 66) * ANG(0, math.rad(-50), 0), 38, 24, 13, { col = PLASTER, roof = ROOF2 })
	hall(f, o * CF(-52, 0, 116) * ANG(0, math.rad(180), 0), 30, 20, 12, { col = PLASTER, roof = ROOF2 })
	chestAt(f, o * CF(116, 0.6, -46) * ANG(0, math.pi / 2, 0), 2) chestAt(f, o * CF(-118, 0.6, -34) * ANG(0, -math.pi / 2, 0), 2) chestAt(f, o * CF(-54, 0.6, 118), 1)
	for i = 0, 3 do
		for q = -1, 1, 2 do
			if i % 2 == 0 then
				torch(f, o * CF(q * 18, 0, 84 + i * 20), FIRE)
			else
				at(put(f, "Statue", x, z, 0.7, 0), o * CF(q * 20, -0.5, 84 + i * 20) * ANG(0, q * math.pi / 2, 0))
			end
		end
	end
	shrine(f, x + 34, z + 140, 200) shrine(f, x - 100, z - 116, 30)
	crates(f, x + 70, z + 96, 8) crates(f, x - 84, z + 40, 7) crates(f, x - 60, z - 128, 6)
	tent(f, x + 62, z + 126, 130, rgb(140, 50, 50)) tent(f, x - 124, z + 6, 90, rgb(140, 50, 50))
	merchantSpot(f, x + 46, z + 128, 160)
	box(f, o * CF(60, 0, 40), 9, 3, 9, STONE) box(f, o * CF(60, 3, 40), 6, 0.3, 6, rgb(38, 62, 66))
end

------------------------------------------------------------------- the town
function Site.Harrow(f, x, z)
	local function house(px, pz, yaw, i)
		local w, d, h = rng:NextNumber(20, 28), rng:NextNumber(16, 21), rng:NextNumber(11, 17)
		local cf = stand(px, pz, yaw)
		local burnt = i % 6 == 4
		hall(f, cf, w, d, h, { col = if i % 3 == 0 then PLASTER elseif i % 3 == 1 then rgb(150, 130, 112) else STONE2, roof = if i % 2 == 0 then ROOF2 else rgb(84, 78, 88), door = 7, doorH = 9, open = burnt, lit = not burnt })
		if not burnt then
			box(f, cf * CF(w * 0.3, h, d * 0.2), 3, h * 0.9, 3, STONE2)
		end
		if i % 5 == 0 then
			chestAt(f, cf * CF(0, 0.5, d / 2 - 4), 1)
		elseif i % 5 == 2 then
			crates(f, px, pz, 3)
		end
	end
	local n = 0
	for r, count in { [54] = 8, [92] = 12 } do
		for i = 0, count - 1 do
			local a = math.rad(360 * i / count + r)
			local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
			n += 1
			house(px, pz, -math.deg(a) + 90, n) -- doors face the square
		end
	end
	local sq = stand(x, z)
	box(f, sq * CF(0, -5, 0), 46, 5.4, 46, rgb(122, 116, 116))
	box(f, sq * CF(0, 0, 0), 9, 3.6, 9, STONE) box(f, sq * CF(0, 3.5, 0), 6.4, 0.3, 6.4, rgb(38, 62, 66))
	for i = 0, 3 do
		lamp(f, sq * ANG(0, math.pi / 2 * i, 0) * CF(20, 0.4, 20), GOLD, 40)
	end
	for i = 0, 2 do -- market stalls
		local c = sq * CF(-15 + i * 13, 0.4, -17)
		box(f, c, 9, 3, 4, WOOD) box(f, c * CF(0, 8, 0) * ANG(0.16, 0, 0), 11, 0.4, 7, if i % 2 == 0 then CLOTH else rgb(70, 92, 130))
		for s = -1, 1, 2 do
			box(f, c * CF(s * 5, 0, -2.6), 0.5, 8, 0.5, WOOD)
		end
	end
	shrine(f, x - 16, z + 16, 140) merchantSpot(f, x + 14, z + 14, 210) crates(f, x + 28, z - 4, 6)
	put(f, "Cathedral", x + 8, z - 116, 0.62, 0, { sink = 1.5 })
end

------------------------------------------------------------------- forts, quarry, the old wall
function Site.Saltward(f, x, z)
	local o = stand(x, z)
	for i = 0, 3 do
		local cf = o * ANG(0, math.pi / 2 * i, 0) * CF(0, 0, -60)
		if i % 2 == 0 then
			for s = -1, 1, 2 do
				wall(f, cf * CF(s * 36, 0, 0), 46, 26, 9)
				box(f, cf * CF(s * 13, -8, 0), 8, 42, 12, STONE)
			end
			box(f, cf * CF(0, 22, 0), 20, 9, 10, STONE2)
		else
			wall(f, cf, 118, 26, 9)
		end
		tower(f, o * ANG(0, math.pi / 2 * i, 0) * CF(-60, 0, -60), 22, 40, ROOF2)
	end
	stairs(f, o * CF(51, 0, 30), 8, 2, 3, 13) stairs(f, o * CF(-51, 0, -10), 8, 2, 3, 13)
	hall(f, o * CF(0, 0, 10) * ANG(0, 0, 0), 38, 38, 34, { t = 3, door = 11, doorH = 13, flat = true, back = true })
	tower(f, o * CF(14, 36, 24), 16, 22, ROOF2)
	chestAt(f, o * CF(12, 0.5, 14) * ANG(0, math.pi / 2, 0), 2) chestAt(f, o * CF(-57, 26, 40) * ANG(0, -math.pi / 2, 0), 2)
	torch(f, o * CF(-10, 0.4, 8), FIRE) torch(f, o * CF(-26, 0, -40), FIRE) torch(f, o * CF(26, 0, -40), FIRE)
	tent(f, x - 34, z + 34, 40, rgb(150, 128, 98)) tent(f, x + 34, z - 22, 100, rgb(150, 128, 98))
	shrine(f, x + 22, z - 76, 0) crates(f, x - 30, z - 10, 8) banner(f, x - 16, z - 68, 0, CLOTH) banner(f, x + 16, z - 68, 0, CLOTH)
end
function Site.Quarry(f, x, z)
	ring(15, 72, 0, 360, function(a, b, y, i)
		if i % 5 ~= 0 then
			put(f, "Boulder", x + a, z + b, rng:NextNumber(1.6, 2.8), rng:NextNumber(0, 360), { sink = 5 })
		end
	end)
	for i = 0, 2 do -- cut blocks and cranes
		local c = stand(x + math.cos(i * 2.1) * 42, z + math.sin(i * 2.1) * 42, i * 80)
		box(f, c, 14, 9, 11, STONE) box(f, c * CF(3, 9, 0), 9, 7, 9, STONE2) box(f, c * CF(-13, 0, 4), 9, 6, 9, STONE2)
		local k = stand(x + math.cos(i * 2.1 + 1) * 48, z + math.sin(i * 2.1 + 1) * 48, i * 70)
		box(f, k, 2, 34, 2, WOOD) box(f, k * CF(0, 32, -9), 1.6, 1.6, 26, WOOD) box(f, k * CF(0, 14, -20), 0.3, 18, 0.3, DARK) box(f, k * CF(0, 9, -20), 5, 5, 5, STONE)
	end
	hall(f, stand(x - 30, z - 44, 150), 26, 18, 11, { col = WOOD, roof = rgb(84, 78, 88) })
	chest(f, x - 30, z - 44, 330, 2) chest(f, x + 44, z + 4, -90, 1) chest(f, x + 6, z + 50, 180, 2) shrine(f, x - 52, z + 14, 90)
	ring(4, 30, 20, 380, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	crates(f, x + 20, z - 40, 8)
end
function Site.HighMarch(f, x, z) -- a broken aqueduct striding over the hills
	local o = CF(x, 0, z) * ANG(0, math.rad(32), 0)
	for i = -4, 4 do
		local c = (o * CF(i * 34, 0, 0)).Position
		local g = ground(c.X, c.Z)
		local top = D.POI.HighMarch.h + 58
		if i ~= 2 then
			box(f, CF(g.X, g.Y - 8, g.Z) * o.Rotation, 11, math.max(20, top - g.Y + 8 - (if i == 3 then 26 else 0)), 13, STONE2)
		end
		if i < 4 and i ~= 1 and i ~= 2 then
			box(f, CF(0, top, 0) * o * CF((i + 0.5) * 34, 0, 0), 34, 7, 15, STONE)
			box(f, CF(0, top - 8, 0) * o * CF((i + 0.5) * 34, 0, 0), 25, 8, 9, STONE2)
		end
	end
	ring(6, 46, 20, 380, function(a, b, y) put(f, "WallBroken", x + a, z + b, 1, y, { sink = 2 }) end)
	ring(3, 30, 0, 360, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	tent(f, x + 26, z + 26, 40, rgb(110, 84, 150)) crates(f, x - 30, z + 10, 6)
	chest(f, x + 10, z - 34, 180, 2) chest(f, x - 40, z - 14, 90, 1) shrine(f, x + 44, z - 10, 250)
end

------------------------------------------------------------------- small places, one builder for each kind
local Kind = {}
function Kind.field(f, x, z)
	ring(11, 88, 0, 360, function(a, b, y) standing(f, x + a, z + b, rng:NextNumber(12, 24), y) end)
	local c = stand(x, z)
	part(f, V3(8.4, 44, 44), c * CF(0, -3.9, 0) * ANG(0, 0, math.pi / 2), rgb(88, 87, 98), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	part(f, V3(8.5, 30, 30), c * CF(0, -3.9, 0) * ANG(0, 0, math.pi / 2), rgb(70, 70, 84), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	ring(4, 74, 45, 405, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	shrine(f, x + 70, z + 30, -100)
end
function Kind.font(f, x, z)
	local yaw = rng:NextInteger(0, 3) * 90 + rng:NextNumber(-20, 20)
	local c = stand(x, z, yaw)
	hall(f, c, 30, 40, 17, { door = 12, doorH = 14, open = true, floor = rgb(92, 90, 102), lit = false })
	pyramid(f, c * CF(0, 17, 17), 12, 14, ROOF) box(f, c * CF(0, 8, 18), 11, 10, 4, STONE2)
	gable(f, c * CF(0, 17, 12), 32, 0.1 + 14, 9, ROOF)
	box(f, c * CF(0, 0.4, 9), 5, 3, 5, STONE)
	part(f, V3(1.6, 9, 9), c * CF(0, 4, 9) * ANG(0, 0, math.pi / 2), STONE, M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	local w = part(f, V3(0.3, 7.6, 7.6), c * CF(0, 4.8, 9) * ANG(0, 0, math.pi / 2), rgb(120, 226, 255), M.Neon, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = w.Color, 30, 2.4
	l.Parent = w
	local s = spotAt(f, c * CF(0, 1, 6), "font", "Drink from the font", "One more flask charge for this run")
	s:AddTag("Font")
	local g = (c * CF(-22, 0, -14)).Position
	shrine(f, g.X, g.Z, yaw)
	g = (c * CF(23, 0, -10)).Position
	merchantSpot(f, g.X, g.Z, yaw)
	ring(5, 29, 0, 360, function(a, b) put(f, "Grave", x + a, z + b, rng:NextNumber(0.9, 1.4), rng:NextNumber(0, 360), { roll = rng:NextNumber(-8, 8) }) end)
end
function Kind.camp(f, x, z)
	local col = ({ rgb(142, 48, 42), rgb(110, 84, 150), rgb(130, 110, 84) })[rng:NextInteger(1, 3)]
	local a0 = rng:NextNumber(0, 360)
	ring(3, 21, a0, a0 + 300, function(a, b, y) tent(f, x + a, z + b, y + 180, col) end)
	ring(16, 35, a0 + 20, a0 + 320, function(a, b, y) -- sharpened stakes
		box(f, stand(x + a, z + b, y) * CF(0, -2, 0) * ANG(0.35, 0, 0), 1.2, 9, 1.2, WOOD)
	end)
	brazier(f, x, z, FIRE, true) banner(f, x + 10, z - 8, a0, col) banner(f, x - 9, z + 10, a0, col)
	local r = math.rad(a0 + 310)
	chest(f, x + math.cos(r) * 17, z + math.sin(r) * 17, a0, 1) crates(f, x + math.cos(r + 1) * 14, z + math.sin(r + 1) * 14, 4)
end
function Kind.rise(f, x, z, id)
	local c = stand(x, z, rng:NextNumber(0, 360))
	for i = 0, 7 do
		local s = c * ANG(0, math.rad(45 * i), 0) * CF(0, 0, -16)
		if i == 0 then
			box(f, s * CF(0, 12, 0), 14.4, 78, 2.4, STONE2)
			local d = box(f, s, 14.4, 12, 1.4, rgb(120, 170, 255), { Material = M.Neon, Transparency = 0.35 })
			d.Name = "RiseDoor"
			d:SetAttribute("Rise", id)
			d:AddTag("RiseDoor")
		else
			box(f, s * CF(0, -8, 0), 14.4, 98, 2.4, if i % 2 == 0 then STONE else STONE2)
		end
		if i % 2 == 1 then
			box(f, s * CF(0, 66, -1.3), 3, 12, 0.4, rgb(120, 170, 255), { Material = M.Neon, CanCollide = false })
		end
	end
	part(f, V3(1.4, 34, 34), c * ANG(0, 0, math.pi / 2), rgb(90, 88, 104), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	part(f, V3(4, 42, 42), c * CF(0, 90, 0) * ANG(0, 0, math.pi / 2), STONE, M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	pyramid(f, c * CF(0, 92, 0), 44, 46, ROOF)
	chestAt(f, c * CF(0, 0.7, 8), 3) torch(f, c * CF(-9, 0.7, 6), rgb(120, 170, 255)) torch(f, c * CF(9, 0.7, 6), rgb(120, 170, 255))
	for i = 1, 3 do
		local a, r = i * 2.09 + rng:NextNumber(0, 0.7), rng:NextNumber(44, 78)
		local s = stand(x + math.cos(a) * r, z + math.sin(a) * r, rng:NextNumber(0, 360))
		box(f, s * CF(0, -1, 0), 3.4, 6, 3.4, DARK)
		local orb = part(f, V3(2.6, 2.6, 2.6), s * CF(0, 7, 0), rgb(120, 170, 255), M.Neon, { Shape = Enum.PartType.Ball, CanCollide = false })
		orb.Name = "Orb"
		local p = spotAt(f, s, "seal", "Break the seal", "Three seals hold the tower shut")
		p:SetAttribute("Rise", id)
		p:AddTag("Seal")
	end
end
function Kind.ruin(f, x, z)
	local yaw = rng:NextNumber(0, 360)
	local c = stand(x, z, yaw)
	box(f, c * CF(0, -5, 0), 44, 5.4, 34, rgb(84, 84, 98))
	for i = 0, 7 do
		local h = rng:NextNumber(5, 19)
		local p = c * CF(-17.5 + (i % 4) * 11.6, 0, if i < 4 then -12 else 12)
		box(f, p, 3.6, h, 3.6, STONE)
		if h > 14 then
			box(f, p * CF(0, h, 0), 5, 1.4, 5, STONE2)
		end
	end
	box(f, c * CF(8, 0, 4) * ANG(0, 0.7, 0), 16, 3, 3.6, STONE)
	for i = 1, 3 do
		local q = (c * ANG(0, i * 2, 0) * CF(0, 0, 30)).Position
		put(f, if i == 1 then "Arch" else "WallBroken", q.X, q.Z, 1, yaw + math.deg(i * 2), { sink = 1.5 })
	end
	chestAt(f, c * CF(-10, 0.4, 6), 1)
	local q = (c * CF(14, 0, -20)).Position
	brazier(f, q.X, q.Z, SEA)
	crates(f, q.X + 6, q.Z + 8, 3)
end

------------------------------------------------------------------- what a shift puts on the land
local ICE = rgb(176, 222, 250)
local function shard(f, x, z, h, col, neon)
	local c = stand(x, z, rng:NextNumber(0, 360)) * CF(0, -4, 0) * ANG(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.3, 0.3))
	box(f, c, h * 0.2, h * 0.75, h * 0.2, col, { Material = if neon then M.Neon else M.SmoothPlastic, Transparency = if neon then 0.15 else 0 })
	pyramid(f, c * CF(0, h * 0.75, 0), h * 0.2, h * 0.35, col)
end
function Site.Summit(f, x, z)
	local o = stand(x, z)
	hall(f, o * CF(0, 0, -44) * ANG(0, math.pi, 0), 54, 44, 30, { t = 3, door = 14, doorH = 18, roof = rgb(196, 214, 232), rise = 30 })
	tower(f, o * CF(-36, 0, -60), 20, 62, rgb(196, 214, 232), nil, ICE) tower(f, o * CF(36, 0, -60), 20, 50, rgb(196, 214, 232), nil, ICE)
	ring(12, 74, 0, 360, function(a, b) shard(f, x + a, z + b, rng:NextNumber(12, 30), ICE, rng:NextNumber() < 0.3) end)
	ring(5, 46, 20, 380, function(a, b) brazier(f, x + a, z + b, rgb(150, 214, 255)) end)
	chestAt(f, o * CF(-12, 0.5, -56), 3) chestAt(f, o * CF(12, 0.5, -56), 3) chest(f, x + 50, z + 10, -90, 2) shrine(f, x + 10, z + 66, 180)
end
function Site.Maw(f, x, z)
	local o = stand(x, z)
	ring(16, 150, 0, 360, function(a, b) shard(f, x + a, z + b, rng:NextNumber(16, 44), rgb(62, 50, 52)) end)
	ring(9, 90, 0, 360, function(a, b) shard(f, x + a, z + b, rng:NextNumber(8, 20), rgb(255, 116, 50), true) end)
	for i = 0, 3 do
		local c = o * ANG(0, math.pi / 2 * i, 0)
		box(f, c * CF(0, -2, -40), 26, 6, 26, rgb(70, 58, 60)) box(f, c * CF(0, 4, -40), 12, 24, 12, rgb(52, 44, 48))
		torch(f, c * CF(0, 28, -40), FIRE)
	end
	box(f, o * CF(0, -4, 0), 40, 6, 40, rgb(84, 66, 64))
	chest(f, x + 56, z + 60, 40, 3) chest(f, x - 62, z + 44, 90, 2) chest(f, x - 40, z - 84, 10, 3) shrine(f, x + 110, z - 20, 90) shrine(f, x - 104, z + 70, 90)
end
function Site.Rotheart(f, x, z)
	put(f, "GreatTree", x, z - 70, 0.9, 40, { sink = 6 })
	for _, p in f:GetDescendants() do
		if p:IsA("BasePart") then
			p.Color = p.Color:Lerp(rgb(150, 40, 60), 0.6)
			if p:IsA("PartOperation") then
				p.UsePartColor = true
			end
		end
	end
	ring(16, 88, 0, 360, function(a, b) tree(f, "DeadTree", x + a + rng:NextNumber(-14, 14), z + b + rng:NextNumber(-14, 14), rng:NextNumber(0.9, 1.7), rng:NextNumber(0, 360)) end)
	for i = 1, 26 do -- caps and boils
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(30, 112)
		local c, h = stand(x + math.cos(a) * r, z + math.sin(a) * r), rng:NextNumber(4, 17)
		box(f, c * CF(0, -2, 0), h * 0.22, h + 2, h * 0.22, rgb(214, 190, 180))
		part(f, V3(h * 0.3, h * 1.1, h * 1.1), c * CF(0, h, 0) * ANG(0, 0, math.pi / 2), rgb(184, 44, 66), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
	ring(6, 60, 0, 360, function(a, b) brazier(f, x + a, z + b, rgb(255, 80, 110)) end)
	chest(f, x + 40, z - 30, 200, 3) chest(f, x - 60, z + 20, 90, 3) chest(f, x + 10, z + 74, 180, 2) shrine(f, x + 84, z + 50, 220)
end
-- the second and third landmarks of each dream
function Site.Fleet(f, x, z)
	for i, w in { { -22, -18, 24, 1.5, 9 }, { 30, 14, 200, 1.35, -8 }, { -8, 40, 110, 1.1, 12 }, { 36, -38, 320, 1, -14 } } do
		put(f, "Wreck", x + w[1], z + w[2], w[4], w[3], { sink = 1.5, roll = w[5], pitch = i * 2 })
	end
	ring(11, 58, 0, 360, function(a, b) shard(f, x + a, z + b, rng:NextNumber(18, 46), ICE, rng:NextNumber() < 0.3) end)
	ring(9, 27, 10, 370, function(a, b) shard(f, x + a, z + b, rng:NextNumber(8, 20), ICE, rng:NextNumber() < 0.4) end)
	ring(4, 44, 45, 405, function(a, b) brazier(f, x + a, z + b, rgb(150, 214, 255)) end)
	chest(f, x, z, 30, 3) chest(f, x + 46, z - 16, 250, 2) chest(f, x - 42, z + 30, 60, 2) shrine(f, x + 10, z - 52, 0)
end
function Site.Ribs(f, x, z)
	local BONE = rgb(222, 214, 196)
	local o = stand(x, z, 20)
	for i = -5, 5 do
		box(f, o * CF(0, -1.5, i * 9), 6, 6, 7.4, BONE:Lerp(rgb(170, 160, 146), (i % 2) * 0.4)) -- the spine, half in the snow
		if math.abs(i) < 5 then
			local big = 1 - math.abs(i) * 0.11
			for k = -1, 1, 2 do
				local c = o * CF(3 * k, 1, i * 9) * ANG(0, 0, -1.15 * k)
				for q = 1, 5 do
					local len = 14 * big
					local t = (5.4 - q * 0.75) * big
					box(f, c, t, len * 1.08, t, BONE:Lerp(rgb(188, 178, 160), q % 2 * 0.3))
					c = c * CF(0, len, 0) * ANG(0, 0, 0.5 * k)
				end
			end
		end
	end
	local h = o * CF(0, 0, 58) * ANG(-0.14, 0, 0)
	box(f, h * CF(0, -2, 0), 26, 20, 24, BONE) box(f, h * CF(0, -3, 14), 18, 11, 12, BONE) box(f, h * CF(0, 14, -3), 22, 7, 20, BONE)
	for k = -1, 1, 2 do
		part(f, V3(7, 6, 1.6), h * CF(6.5 * k, 9, 11.8), rgb(30, 34, 46), M.SmoothPlastic)
		part(f, V3(2.4, 2.4, 0.8), h * CF(6.5 * k, 9, 12.8), rgb(150, 220, 255), M.Neon)
		for q = 0, 4 do
			box(f, h * CF(2 * k + q * 1.6 * k, -5.6, 19), 1.2, 4, 1.4, BONE)
		end
		local c = h * CF(12 * k, 15, -4) * ANG(0, 0, -0.9 * k)
		for q = 1, 4 do
			box(f, c, 6 - q * 1.1, 11, 6 - q * 1.1, rgb(110, 104, 104))
			c = c * CF(0, 10, 0) * ANG(0, 0, 0.42 * k)
		end
	end
	ring(4, 50, 60, 420, function(a, b) brazier(f, x + a, z + b, rgb(150, 214, 255)) end)
	chest(f, x, z, 20, 3) chest(f, x + 30, z + 34, 200, 2) chest(f, x - 34, z - 30, 90, 2)
end
function Site.Cinders(f, x, z)
	for i = 0, 6 do
		local a = i * 0.9 + 0.3
		local c = stand(x + math.cos(a) * 42, z + math.sin(a) * 42, -math.deg(a) - 90)
		hall(f, c, rng:NextNumber(20, 26), rng:NextNumber(18, 24), rng:NextNumber(12, 18), { col = rgb(70, 58, 58):Lerp(rgb(46, 40, 44), i % 2), roof = rgb(38, 32, 36), door = 8, open = i % 3 == 1, lit = true })
		if i % 2 == 0 then
			torch(f, c * CF(0, 0.5, 0), FIRE)
		else
			chestAt(f, c * CF(0, 0.5, 5), 2)
		end
	end
	tree(f, "DeadTree", x, z, 2.1, 0)
	ring(6, 19, 0, 360, function(a, b) shard(f, x + a, z + b, rng:NextNumber(7, 12), rgb(255, 116, 50), true) end)
	ring(5, 62, 10, 370, function(a, b) brazier(f, x + a, z + b, FIRE) end)
	chest(f, x + 10, z - 8, 200, 3) shrine(f, x - 12, z + 12, 150)
end
function Site.Forge(f, x, z)
	local o = stand(x, z, 35)
	local IRON, DARKI = rgb(74, 70, 78), rgb(50, 46, 54)
	for i = 0, 2 do -- the dais, with fire in the joints
		local r = 74 - i * 14
		part(f, V3(3, r, r), o * CF(0, i * 2.4 - 0.6, 0) * ANG(0, 0, math.pi / 2), rgb(76, 64, 64):Lerp(rgb(96, 82, 78), i / 2), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
		part(f, V3(0.6, r + 1.2, r + 1.2), o * CF(0, i * 2.4 - 0.4, 0) * ANG(0, 0, math.pi / 2), rgb(255, 116, 50), M.Neon, { Shape = Enum.PartType.Cylinder })
	end
	box(f, o * CF(0, 5, 0), 26, 5, 18, DARKI) box(f, o * CF(0, 10, 0), 15, 9, 11, IRON) box(f, o * CF(0, 19, 0), 40, 8, 16, IRON) box(f, o * CF(0, 27, 0), 40, 0.8, 15, rgb(255, 150, 70), { Material = M.Neon })
	pyramid(f, o * CF(27, 19, 0) * ANG(0, 0, -math.pi / 2) * CF(-4, -7, 0), 9, 16, IRON)
	local h = o * CF(-8, 27.6, -2) * ANG(0, 0.5, 0) -- the hammer nobody can lift
	box(f, h * CF(0, 0, 0), 16, 11, 10, DARKI) box(f, h * CF(-9, 0.6, 0), 3, 10, 9, rgb(120, 96, 66)) box(f, h * CF(0, 6, 0) * ANG(0.9, 0, 0), 3.4, 64, 3.4, rgb(86, 60, 46))
	for i = 0, 2 do
		local c = o * ANG(0, i * 2.094 + 0.6, 0) * CF(0, 0, -50)
		tower(f, c, 15, 46 + i * 9, DARKI, rgb(82, 70, 70), rgb(255, 140, 60))
		torch(f, c * CF(0, 60 + i * 9, 0), FIRE)
	end
	ring(7, 40, 0, 360, function(a, b) shard(f, x + a, z + b, rng:NextNumber(10, 22), rgb(58, 48, 52)) end)
	local g = o * CF(0, 4.4, 20)
	box(f, g * CF(0, 0.7, 0), 3.4, 1.4, 2.6, rgb(86, 60, 46)) box(f, g * CF(0, 1.9, 0), 1.8, 1.2, 1.4, IRON) box(f, g * CF(0, 2.9, 0), 4.2, 1, 1.9, IRON) box(f, g * CF(0, 3.45, 0), 3.6, 0.12, 1.5, rgb(255, 150, 70), { Material = M.Neon })
	spotAt(f, g * CF(0, 2.4, 0), "anvil", "Strike the anvil", "Your weapon comes out one rank finer. Once each")
	chest(f, x + 30, z + 34, 200, 3) chest(f, x - 36, z + 20, 90, 2)
end
local function cap(f, c, h, w, col, col2)
	box(f, c * CF(0, -3, 0), w * 0.2, h * 0.55 + 3, w * 0.2, rgb(224, 204, 190)) box(f, c * CF(w * 0.02, h * 0.5, 0) * ANG(0, 0.5, 0.05), w * 0.16, h * 0.5, w * 0.16, rgb(206, 182, 172))
	for q, t in { { 1, 0, 0.1 }, { 0.86, 0.1, 0.11 }, { 0.6, 0.2, 0.1 }, { 0.3, 0.28, 0.07 } } do
		part(f, V3(w * t[3], w * t[1], w * t[1]), c * CF(0, h + w * t[2], 0) * ANG(0, 0, math.pi / 2), col:Lerp(col2, (q - 1) / 3), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
	part(f, V3(w * 0.03, w * 0.8, w * 0.8), c * CF(0, h - w * 0.06, 0) * ANG(0, 0, math.pi / 2), rgb(255, 150, 140), M.Neon, { Shape = Enum.PartType.Cylinder, Transparency = 0.25 })
	for i = 1, 5 do
		local a = i * 1.3 + h
		part(f, V3(w * 0.05, w * 0.12, w * 0.12), c * CF(math.cos(a) * w * 0.37, h + w * 0.155, math.sin(a) * w * 0.37) * ANG(0, 0, math.pi / 2), rgb(255, 224, 206), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
end
function Site.Capwood(f, x, z)
	local n = 0
	for _, r in { { 5, 24, 0.2 }, { 9, 50, 0.6 } } do
		for i = 1, r[1] do
			n += 1
			local a = i / r[1] * 6.28 + r[3]
			local h = ({ 34, 52, 26, 64, 42 })[n % 5 + 1]
			cap(f, stand(x + math.cos(a) * r[2], z + math.sin(a) * r[2], n * 40), h, h * rng:NextNumber(0.62, 0.85), rgb(176, 40, 62):Lerp(rgb(232, 116, 84), (n % 3) / 3), rgb(244, 150, 120))
		end
	end
	for i = 0, 4 do -- a stair of small caps up to a ledge with the best chest on it
		cap(f, stand(x - 6 + i * 6, z - 6 + (i % 2) * 7), 4 + i * 4.4, 11, rgb(214, 88, 84), rgb(255, 170, 140))
	end
	chestAt(f, stand(x + 18, z - 6) * CF(0, 25.2, 0), 3)
	ring(5, 38, 0, 360, function(a, b) brazier(f, x + a, z + b, rgb(255, 90, 110)) end)
	chest(f, x - 34, z + 6, 90, 2) chest(f, x + 8, z + 38, 180, 2) shrine(f, x - 10, z - 38, 0)
end
function Site.Heart(f, x, z)
	local o = stand(x, z)
	local ROOT = rgb(92, 40, 54)
	local heart = part(f, V3(30, 30, 30), o * CF(0, 27, 0), rgb(224, 44, 66), M.Neon, { Shape = Enum.PartType.Ball, Transparency = 0.1 })
	heart.Name = "Heart"
	heart:AddTag("Pulse")
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = rgb(255, 70, 90), 60, 2.4
	l.Parent = heart
	for i = 0, 9 do -- roots that climb out of the ground and hold it
		local c = o * ANG(0, i * 0.628, 0) * CF(0, -3, -46) * ANG(0.25, 0, 0)
		local t = 7
		for q = 1, 6 do
			box(f, c, t, 13, t, ROOT:Lerp(rgb(140, 62, 74), (q % 2) * 0.4))
			c = c * CF(0, 12, 0) * ANG(0.33, if i % 2 == 0 then 0.12 else -0.12, 0)
			t *= 0.82
		end
	end
	for i = 0, 7 do
		cap(f, o * ANG(0, i * 0.785 + 0.3, 0) * CF(0, 0, -30), rng:NextNumber(5, 11), rng:NextNumber(6, 10), rgb(196, 48, 70), rgb(255, 150, 130))
	end
	ring(5, 54, 0, 360, function(a, b) brazier(f, x + a, z + b, rgb(255, 80, 110)) end)
	chest(f, x, z - 8, 0, 3) chest(f, x + 22, z + 20, 220, 2) chest(f, x - 24, z + 14, 130, 2)
end
function Site.Orrery(f, x, z)
	local o = stand(x, z)
	local PALE, TEAL = rgb(150, 164, 166), rgb(46, 96, 108)
	for i = 0, 3 do
		local r = 78 - i * 12
		part(f, V3(2.2, r, r), o * CF(0, i * 2 - 0.4, 0) * ANG(0, 0, math.pi / 2), PALE:Lerp(TEAL, (i % 2) * 0.5), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
	for i = 0, 9 do
		local c = o * ANG(0, i * 0.628, 0) * CF(0, 0, -33)
		local h = if i % 4 == 3 then 13 else 30
		box(f, c, 5, h, 5, PALE) box(f, c, 7, 3, 7, TEAL)
		if h > 20 then
			box(f, c * CF(0, h, 0), 7.4, 2.4, 7.4, TEAL)
			if i % 4 ~= 2 then
				box(f, o * ANG(0, (i + 0.5) * 0.628, 0) * CF(0, 32.4, -32), 21, 3, 5, PALE)
			end
		end
	end
	box(f, o * CF(0, 6, 0), 8, 20, 8, TEAL)
	local eye = o * CF(0, 52, 0)
	local sun = part(f, V3(13, 13, 13), eye, SEA, M.Neon, { Shape = Enum.PartType.Ball })
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = SEA, 60, 2.4
	l.Parent = sun
	for k, r in { { 30, 0.5, 0.2, GOLD }, { 23, -0.8, 1.1, PALE }, { 16, 1.2, 2.2, GOLD } } do
		local tilt = eye * ANG(r[2], r[3], 0)
		for i = 0, 23 do
			box(f, tilt * ANG(0, i * 0.2618, 0) * CF(0, -0.9, -r[1]), r[1] * 0.27, 1.8, 1.4, r[4])
		end
		part(f, V3(1, 1, 1) * (5.4 - k), tilt * ANG(0, k * 2.1, 0) * CF(0, 0, -r[1]), rgb(236, 246, 240), M.Neon, { Shape = Enum.PartType.Ball })
	end
	ring(6, 48, 0, 360, function(a, b) lamp(f, stand(x + a, z + b), SEA, 40) end)
	chest(f, x + 14, z + 10, 200, 3) chest(f, x - 14, z + 12, 160, 2) chest(f, x, z - 46, 0, 2) shrine(f, x + 46, z + 22, 240)
end
function Site.Gate(f, x, z)
	local o = stand(x, z, -90)
	local PALE, TEAL = rgb(126, 138, 142), rgb(42, 78, 88)
	for k = -1, 1, 2 do
		tower(f, o * CF(27 * k, 0, 0), 22, 78, TEAL, PALE, SEA)
		for i = 1, 3 do
			box(f, o * CF(27 * k, 0, 12 + i), 16 - i * 3, 46 - i * 9, 4, PALE:Lerp(TEAL, 0.3))
			put(f, "Statue", (o * CF(17 * k, 0, 16 + i * 14)).X, (o * CF(17 * k, 0, 16 + i * 14)).Z, 0.8, -90 + 90 * -k)
			lamp(f, stand((o * CF(10 * k, 0, 10 + i * 14)).X, (o * CF(10 * k, 0, 10 + i * 14)).Z), SEA, 34)
		end
	end
	box(f, o * CF(0, 60, 0), 34, 14, 14, PALE) box(f, o * CF(0, 74, 0), 40, 3, 18, TEAL)
	merlons(f, o * CF(0, 77, 0), 34, 7)
	part(f, V3(33, 58, 0.6), o * CF(0, 29, 0), SEA, M.Neon, { Transparency = 0.72, CanCollide = false, CanQuery = false })
	part(f, V3(14, 14, 3), o * CF(0, 68, 9) * ANG(0, 0, math.pi / 4), GOLD, M.SmoothPlastic)
	put(f, "Bell", o.X, o.Z, 1.4, -90, { y = o.Y + 40, sink = 0 })
	ring(6, 56, 100, 260, function(a, b, y) put(f, "WallBroken", x + a, z + b, 1.2, y, { sink = 2 }) end)
	chestAt(f, o * CF(0, 0.4, -14) * ANG(0, math.pi, 0), 3) chest(f, x + 40, z + 40, 200, 2) chest(f, x + 36, z - 42, 330, 2) shrine(f, x - 30, z + 34, 130)
end
function Site.Quarter(f, x, z)
	local PALE, TEAL = rgb(108, 114, 118), rgb(42, 70, 78)
	local n = 0
	for gx = -4, 4 do -- streets on a grid around a broken tower
		for gz = -4, 4 do
			local far = math.max(math.abs(gx), math.abs(gz))
			if far >= 2 and math.abs(gx) ~= 0 and gz ~= 0 and gx * gx + gz * gz < 21 then
				n += 1
				local c = stand(x + gx * 42, z + gz * 42, ({ 0, 90, 180, 270 })[n % 4 + 1])
				local h = rng:NextNumber(16, 44)
				hall(f, c, 30, 28, h, { col = if n % 2 == 0 then PALE else rgb(90, 96, 104), roof = TEAL, door = 9, open = n % 4 == 1, lit = n % 3 ~= 0 })
				if n % 6 == 0 then
					chestAt(f, c * CF(0, 0.5, 8), 2)
				end
			end
		end
	end
	local o = stand(x, z)
	hall(f, o * CF(0, 0, -30) * ANG(0, math.pi, 0), 46, 40, 40, { t = 3, door = 13, doorH = 17, col = PALE, flat = true })
	tower(f, o * CF(0, 40, -34), 26, 60, TEAL, PALE, SEA)
	ring(8, 34, 0, 360, function(a, b) put(f, "Coral", x + a, z + b + 20, rng:NextNumber(0.5, 1.2), rng:NextNumber(0, 360)) end)
	for i = 0, 7 do
		local a = math.pi / 4 * i
		lamp(f, stand(x + math.cos(a) * 62, z + math.sin(a) * 62), SEA, 44)
	end
	chestAt(f, o * CF(-10, 0.5, -42), 3) chestAt(f, o * CF(10, 0.5, -42), 3) shrine(f, x + 20, z + 46, 200) shrine(f, x - 150, z + 20, 90) merchantSpot(f, x - 20, z + 50, 200)
end

------------------------------------------------------------------- building it all
local function place(id, p, into)
	local f = folder(id)
	f:SetAttribute("Kind", p.kind)
	if Site[id] then
		Site[id](f, p.x, p.z)
	elseif Kind[p.kind] then
		Kind[p.kind](f, p.x, p.z, id)
	end
	f.Parent = into
end
function Dr.sites()
	for id, p in Realm.POI do
		place(id, p, root)
		task.wait()
	end
end

-- wind that throws you up a cliff: found by looking for steep ground with flat ground above it
local function updraft(f, g, dir, rise)
	local m = folder("Updraft")
	local p = part(m, V3(1, 13, 13), CF(g + V3(0, 0.1, 0)) * ANG(0, 0, math.pi / 2), rgb(120, 236, 220), M.Neon, { Shape = Enum.PartType.Cylinder, CanCollide = false, Transparency = 0.55 })
	p.Name = "Updraft"
	p:SetAttribute("Power", math.sqrt(2 * 196.2 * (rise + 20)))
	p:SetAttribute("Push", dir * 40)
	p:AddTag("Updraft")
	local a = Instance.new("Attachment")
	a.Parent = p
	a.WorldCFrame = CF(g)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightEmission = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(170, 255, 240)), 0.8
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 16, NumberRange.new(1.2, 2), NumberRange.new(26, 44), Vector2.new(7, 7)
	e.Size, e.Transparency = NumberSequence.new(3, 6), NumberSequence.new(0.75, 1)
	e.Parent = a
	for i = 0, 4 do
		put(m, "Boulder", g.X + math.cos(i * 1.257) * 9.5, g.Z + math.sin(i * 1.257) * 9.5, 0.34, i * 70, { sink = 1 })
	end
	m.Parent = f
end
function Dr.updrafts(f, cx, cz, r, want)
	local got = {}
	for i = 1, 9000 do
		if #got >= want then
			break
		end
		if i % 500 == 0 then
			task.wait()
		end
		local x, z = cx + rng:NextNumber(-r, r), cz + rng:NextNumber(-r, r)
		local h, _, d = WG.height(x, z)
		if h > 4 and d > 30 then
			local ok = true
			for _, q in got do
				ok = ok and (q - V3(x, 0, z)).Magnitude > 250
			end
			for _, p in Realm.active(Dr.live) do
				ok = ok and (p.x - x) ^ 2 + (p.z - z) ^ 2 > (p.r + 24) ^ 2
			end
			if ok then
				for k = 0, 7 do
					local a = k * 0.785
					local dx, dz = math.cos(a), math.sin(a)
					local h1, h2, h3 = WG.height(x + dx * 52, z + dz * 52), WG.height(x + dx * 72, z + dz * 72), WG.height(x - dx * 14, z - dz * 14)
					if h1 - h > 38 and h1 - h < 100 and math.abs(h2 - h1) < 9 and math.abs(h3 - h) < 6 then
						local g, nrm = ground(x, z)
						if nrm.Y > 0.88 then
							updraft(f, g, V3(dx, 0, dz), h1 - h)
							table.insert(got, V3(x, 0, z))
						end
						break
					end
				end
			end
		end
	end
	return #got
end

-- chunky stone stacked along every drop. Fills the square cx,cz +-r; keep(x, z) can refuse a spot
local STONE = { rgb(92, 91, 90), rgb(80, 80, 82), rgb(104, 101, 96), rgb(70, 71, 75) }
function Dr.cliffs(into, cx, cz, r, keep)
	local G = 15
	local n = math.ceil(r / G)
	local hs, ds = {}, {}
	for i = -n - 1, n + 1 do
		hs[i], ds[i] = {}, {}
		for k = -n - 1, n + 1 do
			local h, _, d, rd = WG.height(cx + i * G, cz + k * G)
			hs[i][k], ds[i][k] = h, if d < -40 or rd < 15 then -1 else 1
		end
		if i % 6 == 0 then
			task.wait()
		end
	end
	local f, made = folder("Cliffs"), 0
	for i = -n, n do
		for k = -n, n do
			local dx, dz = hs[i + 1][k] - hs[i - 1][k], hs[i][k + 1] - hs[i][k - 1]
			local lo = math.min(hs[i + 1][k], hs[i - 1][k], hs[i][k + 1], hs[i][k - 1], hs[i][k])
			local hi = math.max(hs[i + 1][k], hs[i - 1][k], hs[i][k + 1], hs[i][k - 1], hs[i][k])
			local g = math.sqrt(dx * dx + dz * dz)
			local x, z = cx + i * G, cz + k * G
			-- the one cell whose own ground is about half way up owns this bit of wall
			if g > (if hi > 200 then 40 else 19) and hi - lo > 19 and ds[i][k] > 0 and hi > 6 and (not keep or keep(x, z)) then
				local up = V3(dx / g, 0, dz / g)
				-- find the lip: walk uphill until the ground stops climbing
				local top
				local best, bx, bz = 0, x, z
				for s = -12, 12, 3 do
					local px, pz = x + up.X * s, z + up.Z * s
					local j = WG.height(px + up.X * 3, pz + up.Z * 3) - WG.height(px, pz)
					if j > best then
						best, bx, bz = j, px, pz
					end
				end
				top = WG.height(bx + up.X * 9, bz + up.Z * 9)
				local foot = WG.height(bx - up.X * 7, bz - up.Z * 7)
				local rise = top - foot
				local _, _, _, road, _, wet = WG.height(bx, bz)
				if road < 25 or wet then
					rise = 0
				end
				local kk = (bx // 11) * 4096 + bz // 11
				if rise > 13 and not ds[kk + 1e8] then
					ds[kk + 1e8] = true
					local yaw = math.atan2(-up.X, -up.Z) + rng:NextNumber(-0.22, 0.22)
					local bits = math.clamp(math.round(rise / 27), 1, 3)
					local y = math.max(foot, -14) - 5
					local full = top + rng:NextNumber(-3.5, 1.2) - y
					for b = 1, bits do
						local hgt = full / bits * (if b < bits then rng:NextNumber(0.86, 1.16) else 1)
						if b == bits then
							hgt = top + rng:NextNumber(-3.5, 1.2) - y
						end
						if hgt > 3 then
							local w, deep = rng:NextNumber(17, 27), rng:NextNumber(12, 18)
							local out = (bits - b) * 1.9 + rng:NextNumber(-1.2, 1.8) -- lower stones stand further out
							local c = CF(bx, y + hgt / 2, bz) * ANG(0, yaw, 0) * CF(rng:NextNumber(-2, 2), 0, deep / 2 - 3.4 - out) * ANG(rng:NextNumber(-0.05, 0.05), rng:NextNumber(-0.16, 0.16), rng:NextNumber(-0.05, 0.05))
							crag(f, V3(w, hgt, deep), c, STONE[rng:NextInteger(1, #STONE)])
							made += 1
						end
						y += hgt - 0.6
					end
					if rng:NextNumber() < 0.16 then -- fallen pieces at the foot
						local s = rng:NextNumber(4, 9)
						local px, pz = bx - up.X * rng:NextNumber(14, 22), bz - up.Z * rng:NextNumber(14, 22)
						local gy = WG.height(px, pz)
						if math.abs(gy - foot) < 5 and gy > 2 then
							crag(f, V3(s * 1.3, s, s), CF(px, gy + s * 0.2, pz) * ANG(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6), rng:NextNumber(-0.3, 0.3)), STONE[rng:NextInteger(1, #STONE)])
							made += 1
						end
					end
				end
			end
		end
		if made > 0 and i % 5 == 0 then
			f.Parent = into
			f = folder("Cliffs")
			task.wait()
		end
	end
	f.Parent = into
	return made
end

-- shallow water: flat sheets along the streams, falling sheets where they drop. Nothing here can be swum in
local WATER, FOAM = rgb(70, 104, 112), rgb(178, 204, 224)
local RIPPLE, TILE = "rbxassetid://100579032399029", 30
-- clear, still water: a thin tint you see the bed through, with faint lines of light drifting over it (Scenery moves them)
local function clear(p)
	p.Reflectance = 0
	for n = 1, 2 do
		local t = Instance.new("Texture")
		t.Name, t.Texture, t.Face = "Ripple", RIPPLE, Enum.NormalId.Top
		t.StudsPerTileU, t.StudsPerTileV = TILE * n, TILE * n
		t.Color3, t.Transparency = rgb(196, 220, 226), if n == 1 then 0.72 else 0.8
		-- every strip starts where its neighbour left off, so no seams show
		t.OffsetStudsU, t.OffsetStudsV = -(p.Position.X + p.Size.X / 2) % (TILE * n), -(p.Position.Z + p.Size.Z / 2) % (TILE * n)
		t:AddTag("Ripple")
		t.Parent = p
	end
end
local function sheet(f, size, cf, col, tr, mat)
	local p = part(f, size, cf, col, mat or M.Glass, { CanCollide = false, CanQuery = false, Transparency = tr, CastShadow = false })
	return p
end
local function spray(p, w)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightEmission = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(190, 206, 226)), 0.15
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 5, NumberRange.new(1.6, 2.6), NumberRange.new(2, 6), Vector2.new(50, 50)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, w * 0.4), NumberSequenceKeypoint.new(1, w * 1.2) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = p
end
function Dr.streaks(p)
	for n = 1, 2 do
		local t = Instance.new("Texture")
		t.Name, t.Texture, t.Face = "Streak", "rbxassetid://87713050378153", Enum.NormalId.Front
		t.StudsPerTileU, t.StudsPerTileV = 9 * n, 34 * n
		t.Color3, t.Transparency = rgb(226, 234, 236), if n == 1 then 0.35 else 0.15
		t.OffsetStudsU = (p.Position.X + p.Position.Z) % 9 + n * 3
		t:AddTag("Streak")
		t.Parent = p
	end
end
function Dr.water()
	local f, G = folder("Water"), 8
	local n = 1900 // G
	local lv, land = {}, {}
	for i = -n, n do
		lv[i], land[i] = {}, {}
		for k = -n, n do
			local _, _, _, _, _, w = WG.height(i * G, k * G)
			lv[i][k] = w or false
			land[i][k] = ground(i * G, k * G).Y
		end
		if i % 8 == 0 then
			task.wait()
		end
	end
	local function near(i, k) -- a cell counts as wet when it or a neighbour is
		local best = lv[i][k]
		if not best then
			for _, o in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local q = lv[i + o[1] ][k + o[2] ]
				if q and (not best or q < best) then
					best = q
				end
			end
		end
		-- never a slab of water hanging in the air past a ledge
		return if best and best - land[i][k] < 4 then best else false
	end
	local sheets, falls, mist = 0, 0, 0
	for i = -n + 1, n - 1 do
		local from, level = nil, nil
		for k = -n + 1, n do
			local w = if k < n then near(i, k) else false
			if from and w ~= level then
				local len = (k - from) * G
				local s = sheet(f, V3(G, 0.05, len), CF(i * G, level - 0.025, (from - 0.5) * G + len / 2), WATER, 0.74, M.SmoothPlastic)
				s.Name = "Shallow"
				clear(s)
				sheets += 1
				from = nil
			end
			if w and not from then
				from, level = k, w
			end
		end
		for k = -n + 1, n - 1 do
			local w = lv[i][k]
			if w then
				for _, o in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local q = lv[i + o[1] ][k + o[2] ]
					if q and q < w - 10 then -- the stream steps down towards o
						local drop = w - q
						local cf = CF((i + o[1] * 0.5) * G, q + drop / 2, (k + o[2] * 0.5) * G) * ANG(0, math.atan2(-o[1], -o[2]), 0)
						-- nearly solid and wide enough to close the corners of the staircase
						local main = sheet(f, V3(G + 5, drop + 0.6, 1), cf * CF(0, 0, -2.2), rgb(120, 140, 148), 0.55, M.SmoothPlastic)
						main.Name = "Fall"
						Dr.streaks(main)
						sheet(f, V3(G + 5.4, 0.8, 3.4), cf * CF(0, drop / 2 + 0.1, -1.2), rgb(168, 182, 198), 0.1, M.SmoothPlastic).Name = "Fall"
						-- the running water itself
						local up, down = Instance.new("Attachment"), Instance.new("Attachment")
						up.Position, down.Position = V3(0, drop / 2, -0.9), V3(0, -drop / 2, -1.6)
						up.Parent, down.Parent = main, main
						local run = Instance.new("Beam")
						run.Attachment0, run.Attachment1, run.FaceCamera, run.Segments = up, down, true, 1
						run.Texture, run.TextureMode = "rbxasset://textures/particles/smoke_main.dds", Enum.TextureMode.Wrap
						run.TextureLength, run.TextureSpeed = 90, 0.45 + rng:NextNumber() * 0.25
						run.Width0, run.Width1 = G + 7, G + 9
						run.Color, run.LightEmission, run.LightInfluence = ColorSequence.new(rgb(214, 224, 238)), 0.1, 1
						run.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 0) })
						run.Parent = main
						local foam = sheet(f, V3(G + 3, 0.5, 5), CF((i + o[1] * 0.5) * G, q + 0.1, (k + o[2] * 0.5) * G) * cf.Rotation * CF(0, 0, -4.5), FOAM, 0.35, M.SmoothPlastic)
						spray(foam, 9)
						falls += 1
					end
				end
			end
		end
	end
	-- the salt marsh: one enormous puddle
	local marsh = sheet(f, V3(570, 0.05, 490), CF(-1015, 2.55, 1105), rgb(62, 88, 84), 0.72, M.SmoothPlastic)
	marsh.Name = "Shallow"
	clear(marsh)
	-- mist lying in the ravines
	for t = 1, 9000 do
		if mist >= 46 then
			break
		end
		local i, k = rng:NextInteger(-n + 2, n - 2), rng:NextInteger(-n + 2, n - 2)
		if lv[i][k] then
			local ok = true
			for _, m in f:GetChildren() do
				if m.Name == "Mist" and (m.Position - V3(i * G, lv[i][k], k * G)).Magnitude < 130 then
					ok = false
					break
				end
			end
			if ok then
				local p = part(f, V3(70, 2, 70), CF(i * G, lv[i][k] + 5, k * G), FOAM, M.SmoothPlastic, { CanCollide = false, CanQuery = false, Transparency = 1, CastShadow = false })
				p.Name = "Mist"
				local e = Instance.new("ParticleEmitter")
				e.Texture, e.Color, e.LightEmission, e.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(150, 162, 196)), 0, 0.9
				e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 1.6, NumberRange.new(9, 14), NumberRange.new(0.5, 2), Vector2.new(80, 80)
				e.Size = NumberSequence.new(26, 46)
				e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.86), NumberSequenceKeypoint.new(0.7, 0.88), NumberSequenceKeypoint.new(1, 1) })
				e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-5, 5)
				e.Parent = p
				mist += 1
			end
		end
	end
	f.Parent = root
	return sheets, falls, mist
end

local function scatter(o) -- trees and rocks over a square, by what grows there
	local cells = {} -- spacing check on a coarse grid
	local function free(x, z, r)
		local cx, cz = x // 24, z // 24
		for i = -1, 1 do
			for k = -1, 1 do
				for _, p in cells[(cx + i) * 1000 + cz + k] or {} do
					if (p.X - x) ^ 2 + (p.Y - z) ^ 2 < r * r then
						return false
					end
				end
			end
		end
		return true
	end
	local function take(x, z)
		local k = (x // 24) * 1000 + z // 24
		cells[k] = cells[k] or {}
		table.insert(cells[k], Vector2.new(x, z))
	end
	local list = Realm.active(Dr.live)
	local trees, rocks, f = 0, 0, folder(o.name)
	for i = 1, o.tries do
		local x, z = o.x + rng:NextNumber(-o.r, o.r), o.z + rng:NextNumber(-o.r, o.r)
		local h, marsh, d, rd, w, wet = WG.height(x, z)
		local clear = not wet and h > 3 and d > 14 and rd > 16 and (not o.inside or w > 0.25)
		if clear then
			for _, p in list do
				if (p.x - x) ^ 2 + (p.z - z) ^ 2 < (p.r + 14) ^ 2 then
					clear = false
					break
				end
			end
		end
		if clear then
			local _, n = ground(x, z)
			local dens = math.noise(x / 230, z / 230, 4) + 0.35 * math.noise(x / 60, z / 60, 9)
			if n.Y > 0.84 and trees < o.trees and dens > o.thin and free(x, z, 22) then
				local gold = x > 960 and z > -420 and z < 420
				local name = if o.pick then o.pick(marsh) elseif marsh > 0.3 then "DeadTree" elseif gold then (if rng:NextNumber() < 0.75 then "GoldenTree" else "Pine") elseif rng:NextNumber() < 0.08 then "DeadTree" else "Pine"
				tree(f, name, x, z, (if name == "Pine" then rng:NextNumber(1.5, 2.9) elseif name == "GoldenTree" then rng:NextNumber(0.7, 1.3) else rng:NextNumber(0.7, 1.3)), rng:NextNumber(0, 360))
				trees += 1
				take(x, z)
			elseif rocks < o.rocks and rng:NextNumber() < 0.16 and free(x, z, 14) then
				if o.rock then
					o.rock(f, x, z)
				else
					local big = rng:NextNumber(3, 8) * (if rng:NextNumber() < 0.14 then 2.1 else 1)
					for q = 1, rng:NextInteger(1, 3) do
						local s = big / (1 + (q - 1) * 0.7)
						local a = rng:NextNumber(0, 6.28)
						local px, pz = x + math.cos(a) * big * 0.8 * math.min(q - 1, 1), z + math.sin(a) * big * 0.8 * math.min(q - 1, 1)
						local g = ground(px, pz)
						part(f, V3(s * rng:NextNumber(1.1, 1.7), s * rng:NextNumber(0.8, 1.3), s * rng:NextNumber(1, 1.4)), CF(px, g.Y + s * 0.15, pz) * ANG(rng:NextNumber(-0.22, 0.22), a, rng:NextNumber(-0.22, 0.22)), STONE[rng:NextInteger(1, #STONE)], M.SmoothPlastic)
					end
				end
				rocks += 1
				take(x, z)
			end
		end
		if i % 400 == 0 then
			f.Parent = o.into
			f = folder(o.name)
			task.wait()
		end
	end
	f.Parent = o.into
	return trees, rocks
end

-- take away any cliff block that ended up standing in a road
function Dr.clearRoads()
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { root.Stone }
	local n = 0
	for _, e in WG.roads do
		local dx, dz = e.bx - e.ax, e.bz - e.az
		for i = 0, e.len // 6 do
			local t = i * 6 / e.len
			local wob = math.noise(t * e.len / 170, e.k * 7.3, 3.1) * 90 * math.sin(math.pi * t)
			local x, z = e.ax + dx * t - dz / e.len * wob, e.az + dz * t + dx / e.len * wob
			local g = ground(x, z)
			for _, p in workspace:GetPartBoundsInBox(CF(g + V3(0, 5, 0)), V3(10, 5, 10), op) do
				p:Destroy()
				n += 1
			end
		end
	end
	return n
end

-- weathered fences beside the roads, with gaps and fallen rails. heroes can smash them, foes walk through
function Dr.fences()
	local f, n = folder("Fences"), 0
	local op = OverlapParams.new()
	op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { workspace.Terrain }
	local STEP = 9
	local function rail(size, cf)
		local p = part(f, size, cf, WOOD:Lerp(rgb(46, 38, 40), rng:NextNumber(0, 0.6)), M.SmoothPlastic, { CollisionGroup = "Fence" })
		p:AddTag("Smash")
		n += 1
	end
	for k, e in WG.roads do
		local dx, dz = e.bx - e.ax, e.bz - e.az
		local function at(q, side)
			local t = q * STEP / e.len
			local wob = math.noise(t * e.len / 170, e.k * 7.3, 3.1) * 90 * math.sin(math.pi * t)
			local x, z = e.ax + dx * t - dz / e.len * (wob + side), e.az + dz * t + dx / e.len * (wob + side)
			local _, _, _, rd, _, wet = WG.height(x, z)
			if wet or rd < 7 or rd > 15 then
				return
			end
			for _, p in Realm.POI do
				if (p.x - x) ^ 2 + (p.z - z) ^ 2 < (p.r + 4) ^ 2 then
					return
				end
			end
			local g, up = ground(x, z)
			if up.Y < 0.9 or g.Y < 3 or #workspace:GetPartBoundsInBox(CF(g + V3(0, 3, 0)), V3(STEP, 4, STEP), op) > 0 then
				return
			end
			return g
		end
		for _, side in { -11, 11 } do
			local last
			for q = 1, e.len // STEP - 1 do
				local g = if math.noise(q / 7, k * 3.7, side) > 0.06 then at(q, side) else nil
				if g then
					local lean = ANG(rng:NextNumber(-0.12, 0.12), rng:NextNumber(0, 6), rng:NextNumber(-0.12, 0.12))
					rail(V3(0.8, 5.4, 0.8), CF(g + V3(0, 1.6, 0)) * lean)
					if last and math.abs(last.Y - g.Y) < 4 then
						for _, h in { 1.7, 3.3 } do
							local roll = rng:NextNumber()
							if roll > 0.16 then
								local a, b = last + V3(0, h, 0), g + V3(0, h + (if roll < 0.28 then -h + 0.4 else 0), 0)
								rail(V3(0.35, 0.7, (b - a).Magnitude + 1), CFrame.lookAt((a + b) / 2, b))
							end
						end
					end
				end
				last = g
			end
		end
		task.wait()
	end
	f.Parent = root
	return n
end

function Dr.wilds()
	local t, r = scatter({ name = "Forest", x = 0, z = 0, r = 1980, tries = 13000, trees = 1500, rocks = 420, thin = 0.03, into = root })
	local stones = folder("Stone") -- all the cliff faces live here
	stones.Parent = root
	Dr.stones = Dr.cliffs(stones, 0, 0, 2060)
	Dr.wet = { Dr.water() }
	Dr.cleared = Dr.clearRoads()
	-- sea stacks around the coast
	local f = folder("Coast")
	for i = 1, 60 do
		local a = rng:NextNumber(0, 6.28)
		local d = rng:NextNumber(2020, 2500)
		local x, z = math.cos(a) * d, math.sin(a) * d
		if WG.height(x, z) < -10 then
			put(f, "Boulder", x, z, rng:NextNumber(5, 16), rng:NextNumber(0, 360), { y = -12, sink = 0 })
		end
	end
	-- lanterns, broken arches, chests and shrines along the roads
	local n = 0
	local spots = {}
	for i = 1, 26000 do
		local x, z = rng:NextNumber(-1800, 1800), rng:NextNumber(-1800, 1800)
		local h, _, _, rd = WG.height(x, z)
		if n < 130 and h > 4 and rd > 8 and rd < 12 then
			local ok = true
			for _, q in spots do
				if (q.X - x) ^ 2 + (q.Y - z) ^ 2 < 95 ^ 2 then
					ok = false
					break
				end
			end
			for _, p in Realm.POI do
				ok = ok and (p.x - x) ^ 2 + (p.z - z) ^ 2 > (p.r + 6) ^ 2
			end
			if ok then
				n += 1
				table.insert(spots, Vector2.new(x, z))
				if n % 11 == 0 then
					chest(f, x, z, rng:NextNumber(0, 360), 1)
				elseif n % 13 == 0 then
					shrine(f, x, z, rng:NextNumber(0, 360))
				elseif n % 6 == 0 then
					put(f, "Arch", x, z, 0.9, rng:NextNumber(0, 360), { roll = rng:NextNumber(-6, 6), sink = 2 })
				elseif n % 7 == 0 then
					put(f, "Statue", x, z, 0.6, rng:NextNumber(0, 360))
				else
					lamp(f, stand(x, z), GOLD, 34)
				end
			end
		end
	end
	f.Parent = root
	Dr.fenced = Dr.fences()
	local u = folder("Updrafts")
	u.Parent = root
	return t, r, n, Dr.updrafts(u, 0, 0, 1750, 42)
end

-- swap a circle of the island for its shifted self. nil puts everything back
local stash
local function swapGround(list, back) -- one ground material for another, over the whole island
	local from, to = if back then 2 else 1, if back then 1 else 2
	local n = 0
	for x = -2048, 2047, 256 do
		for z = -2048, 2047, 256 do
			local r = Region3.new(V3(x, -20, z), V3(x + 256, 520, z + 256))
			for _, e in list do
				workspace.Terrain:ReplaceMaterial(r, 4, Enum.Material[e[from] ], Enum.Material[e[to] ])
			end
			n += 1
			if n % 3 == 0 then
				task.wait()
			end
		end
	end
end
local function scree() -- pale stones at the cliff feet, laid by hand once and kept in a list
	local n = 0
	for x0, x1, z0, z1, y in require(script.Parent.Scree):gmatch("(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+)") do
		local r = Region3.new(V3(x0 * 4 - 4, y * 4 - 8, z0 * 4 - 4), V3(x1 * 4, y * 4 + 8, z1 * 4))
		for _, m in { "Grass", "LeafyGrass", "Ground" } do
			workspace.Terrain:ReplaceMaterial(r, 4, Enum.Material[m], Enum.Material.Limestone)
		end
		n += 1
		if n % 150 == 0 then
			task.wait()
		end
	end
end
function Dr.shift(id)
	root = workspace:WaitForChild("World")
	stash = stash or folder("Stash")
	local old = Dr.live
	if old == id then
		return
	end
	if old then
		local f = root:FindFirstChild("Shift")
		if f then
			f:Destroy()
		end
		local s = Realm.Shifts[old]
		if s.look.swap then
			swapGround(s.look.swap, true)
		end
		WG.use(nil)
		WG.build(s.x, s.z, s.r + 40, 0.03)
		for _, p in s.poi do
			if p.extra then
				WG.build(p.x, p.z, p.r + 70, 0.03)
			end
		end
		for _, m in stash:GetChildren() do
			local home = m:GetAttribute("Home")
			m.Parent = if home then root:FindFirstChild(home) or root else root
		end
		scree()
	end
	Dr.live = id
	if not id then
		return
	end
	local s = Realm.Shifts[id]
	WG.use(id)
	WG.build(s.x, s.z, s.r + 40, 0.03)
	for _, p in s.poi do
		if p.extra then
			WG.build(p.x, p.z, p.r + 70, 0.03)
		end
	end
	local keep = Realm.active(id)
	local n = 0
	local function away(m, p)
		if (p.X - s.x) ^ 2 + (p.Z - s.z) ^ 2 < (s.r * 0.95) ^ 2 then
			return true
		end
		for _, q in s.poi do
			if q.extra and (p.X - q.x) ^ 2 + (p.Z - q.z) ^ 2 < (q.r + 20) ^ 2 then
				return true
			end
		end
		return false
	end
	for _, m in root:GetChildren() do
		if m.Name == "Forest" or m.Name == "Coast" or m.Name == "Updrafts" or m.Name == "Water" or m.Name == "Fences" then
			m:SetAttribute("Home", nil)
			for _, t in m:GetChildren() do
				local p = if t:IsA("Model") then t:GetPivot().Position else t.Position
				if away(t, p) then
					t:SetAttribute("Home", m.Name)
					t.Parent = stash
					n += 1
					if n % 200 == 0 then
						task.wait()
					end
				end
			end
		elseif m.Name == "Stone" then
			for _, g in m:GetChildren() do
				-- blocks put back by an earlier shift hang straight off Stone
				for _, t in if g:IsA("BasePart") then { g } else g:GetChildren() do
					if away(t, t.Position) then
						t:SetAttribute("Home", "Stone")
						t.Parent = stash
						n += 1
						if n % 200 == 0 then
							task.wait()
						end
					end
				end
			end
		elseif Realm.POI[m.Name] and not keep[m.Name] then
			m.Parent = stash
		end
	end
	local f = folder("Shift")
	f.Parent = root
	for k, p in s.poi do
		local ok, err = pcall(place, k, p, f)
		if not ok then
			warn("[Belltide] could not build " .. k .. ": " .. tostring(err)) -- one bad landmark never costs the whole dream
		end
		task.wait()
	end
	local base = { name = "Growth", x = s.x, z = s.z, r = s.r, tries = 1500, trees = 110, rocks = 60, thin = 0, into = f, inside = true }
	if id == "Frost" then
		base.pick = function() return if rng:NextNumber() < 0.6 then "Pine" else "DeadTree" end
		base.rock = function(g, x, z) shard(g, x, z, rng:NextNumber(8, 24), ICE, rng:NextNumber() < 0.25) end
	elseif id == "Ember" then
		base.trees, base.pick = 60, function() return "DeadTree" end
		base.rock = function(g, x, z) shard(g, x, z, rng:NextNumber(8, 26), rgb(58, 48, 52)) end
	elseif id == "Rot" then
		base.trees, base.pick = 150, function() return "DeadTree" end
	else
		base.trees, base.rocks = 30, 110
		base.rock = function(g, x, z)
			if rng:NextNumber() < 0.5 then
				put(g, "Coral", x, z, rng:NextNumber(0.7, 1.7), rng:NextNumber(0, 360))
			else
				put(g, "WallBroken", x, z, rng:NextNumber(0.8, 1.3), rng:NextNumber(0, 360), { sink = 2 })
			end
		end
	end
	scatter(base)
	if id == "Rot" then
		sheet(f, V3(0.3, s.r * 1.96, s.r * 1.96), CF(s.x, -0.25, s.z) * ANG(0, 0, math.pi / 2), rgb(74, 34, 40), 0.2).Shape = Enum.PartType.Cylinder
	end
	if id == "Frost" or id == "Ember" then
		Dr.cliffs(f, s.x, s.z, s.r, function(x, z) return away(nil, V3(x, 0, z)) end)
	end
	Dr.updrafts(f, s.x, s.z, s.r * 0.8, 3)
	-- and the rest of the island gets its share
	local over = OverlapParams.new()
	over.FilterType = Enum.RaycastFilterType.Include
	over.FilterDescendantsInstances = { root }
	local LIT = {
		Frost = function(g, x, z) shard(g, x, z, rng:NextNumber(9, 30), ICE, rng:NextNumber() < 0.3) end,
		Ember = function(g, x, z)
			local hot = rng:NextNumber() < 0.4
			shard(g, x, z, rng:NextNumber(8, 28), if hot then rgb(255, 116, 50) else rgb(54, 44, 48), hot)
			if hot then
				shard(g, x + 5, z + 3, rng:NextNumber(6, 10), rgb(54, 44, 48))
			end
		end,
		Rot = function(g, x, z)
			local h = rng:NextNumber(7, 34)
			cap(g, stand(x, z, h * 40), h, h * rng:NextNumber(0.6, 0.95), rgb(172, 40, 62):Lerp(rgb(230, 110, 84), rng:NextNumber()), rgb(246, 156, 126))
		end,
		City = function(g, x, z)
			local q = rng:NextNumber()
			if q < 0.5 then
				put(g, "Coral", x, z, rng:NextNumber(0.9, 2.4), rng:NextNumber(0, 360))
			elseif q < 0.75 then
				lamp(g, stand(x, z), SEA, 40)
			else
				put(g, "WallBroken", x, z, rng:NextNumber(0.8, 1.2), rng:NextNumber(0, 360), { sink = 2 })
			end
		end,
	}
	scatter({ name = "Litter", x = 0, z = 0, r = 1850, tries = 5200, trees = 0, rocks = 260, thin = 9, into = f, rock = function(g, x, z)
		if away(nil, V3(x, 0, z)) or #workspace:GetPartBoundsInRadius(ground(x, z) + V3(0, 7, 0), 6, over) > 0 then
			return
		end
		LIT[id](g, x, z)
	end })
	if s.look.swap then
		swapGround(s.look.swap)
	end
end

-- the sovereign's arena: a black mirror far out at sea
function Dr.arena()
	do
		return require(game:GetService("ServerStorage").LastGen).sands(D.Arena, D.ArenaRadius)
	end
	local f = folder("Arena")
	local C = D.Arena
	local R = D.ArenaRadius
	part(f, Vector3.new(6, R * 2, R * 2), CFrame.new(C - Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(54, 58, 76), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	for i = 1, 5 do -- inlaid rings
		local d = R * 2 * i / 5.4
		part(f, Vector3.new(0.1, d, d), CFrame.new(C + Vector3.new(0, 0.06 - i * 0.01, 0)) * CFrame.Angles(0, 0, math.pi / 2), if i % 2 == 0 then rgb(54, 58, 76) else rgb(70, 74, 94), M.SmoothPlastic, { Shape = Enum.PartType.Cylinder, CanCollide = false })
	end
	for i = 0, 11 do
		local a = i / 12 * 6.283
		local pos = C + Vector3.new(math.cos(a) * 118, 0, math.sin(a) * 118)
		part(f, Vector3.new(1.4, 7, 1.4), CFrame.new(pos + Vector3.new(0, 3.5, 0)), rgb(52, 56, 78), M.SmoothPlastic)
		local b = part(f, Vector3.new(2.2, 2.2, 2.2), CFrame.new(pos + Vector3.new(0, 8.4, 0)) * CFrame.Angles(0.6, a, 0.6), rgb(120, 168, 214), M.Neon, { CanCollide = false })
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = b.Color, 50, 1.6
		l.Parent = b
	end
	part(f, Vector3.one * 340, CFrame.new(C + Vector3.new(260, 520, -1400)), rgb(226, 234, 255), M.Neon, { Shape = Enum.PartType.Ball, CanCollide = false, CanQuery = false, CastShadow = false })
	for i = 0, 27 do -- invisible rim
		local a = i / 28 * 6.283
		part(f, Vector3.new(36, 70, 2), CFrame.new(C + Vector3.new(math.cos(a) * (R - 2), 34, math.sin(a) * (R - 2))) * CFrame.Angles(0, -a + math.pi / 2, 0), rgb(0, 0, 0), M.Air == nil and M.SmoothPlastic or M.SmoothPlastic, { Transparency = 1, CastShadow = false })
	end
	for i = 0, 15 do
		local a = i / 16 * 6.283 + 0.2
		local x, z = C.X + math.cos(a) * (R - 10), C.Z + math.sin(a) * (R - 10)
		if i % 4 == 0 then
			put(f, "Statue", x, z, 1.4, -math.deg(a) - 90, { y = C.Y, sink = 3 })
		elseif i % 2 == 0 then
			put(f, "Coral", x, z, 1.7, math.deg(a), { y = C.Y, sink = 1.5 })
		else
			put(f, "Arch", x, z, 2, -math.deg(a) + 90, { y = C.Y, sink = 1.5, roll = (i % 3 - 1) * 5 })
		end
	end
	put(f, "Cathedral", C.X, C.Z - R - 70, 3.4, 0, { y = -10, sink = 0 })
	put(f, "Bell", C.X - 120, C.Z - 150, 2.6, 20, { y = -8, sink = 12, roll = 24 })
	put(f, "Wreck", C.X + 190, C.Z - 60, 3.4, 30, { y = -8, sink = 8, roll = 18 })
	put(f, "Wreck", C.X - 210, C.Z + 50, 2.6, 130, { y = -8, sink = 8, roll = -15 })
	f.Parent = root
end

-- rebuild single places at edit time
function Dr.only(ids)
	root = workspace.World
	for _, id in ids do
		local was = root:FindFirstChild(id)
		if was then was:Destroy() end
		place(id, Realm.POI[id], root)
		task.wait()
	end
end
function Dr.all()
	root = workspace:FindFirstChild("World")
	for _, c in root:GetChildren() do
		if c.Name ~= "OuterSea" and c.Name ~= "SeaTop" then
			c:Destroy()
		end
	end
	task.wait()
	WG.use(nil)
	Dr.sites()
	local t, r, n, u = Dr.wilds()
	Dr.arena()
	return t, r, n, u, #root:GetDescendants()
end

return Dr
