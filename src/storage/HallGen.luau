-- Edit-time builder for the Hall of Oaths (the walkable lobby). Not used at runtime; re-run H.build() to rebuild it.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local H = {}
H.origin = Vector3.new(0, 60, 5200)
local rgb, V3, CF, R = Color3.fromRGB, Vector3.new, CFrame.new, math.rad
local STONE, STONE2, DARK, WOOD, WOOD2 = rgb(104, 104, 112), rgb(84, 86, 98), rgb(58, 60, 74), rgb(84, 68, 58), rgb(58, 50, 48)
local TEAL, GOLD = rgb(34, 92, 98), rgb(190, 148, 78)
local root, shell, props, lights
local SS_KIT
local function at(x, y, z, yaw)
	return CF(H.origin + V3(x, y, z)) * CFrame.Angles(0, R(yaw or 0), 0)
end
H.at = at
local function part(parent, size, cf, color, o)
	o = o or {}
	local p = Instance.new(if o.wedge then "WedgePart" else "Part")
	p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, 0, 0
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, o.mat or Enum.Material.SmoothPlastic
	if o.ghost then
		p.CanCollide, p.CanQuery = false, false
	end
	if o.t then
		p.Transparency = o.t
	end
	p.CastShadow = not o.noshadow
	p.Name = o.name or "Part"
	p.Parent = parent
	return p
end
local function put(name, cf, parent, scale)
	SS_KIT = SS_KIT or script.Parent.HallKit
	local src = SS_KIT:FindFirstChild(name) or RS.Assets.Props:FindFirstChild(name)
	local m = src:Clone()
	if scale then
		m:ScaleTo(scale)
	end
	m:PivotTo(cf)
	m.Parent = parent or props
	return m
end
local WARM_ = rgb(255, 196, 142)
local function flame(p, at, size) -- drawn by the client, see Fire
	local a = Instance.new("Attachment")
	a.Name = "Flame"
	a.Parent = p
	a.WorldPosition = at
	a:SetAttribute("Size", size)
	a:SetAttribute("Tint", rgb(255, 168, 84))
	a:AddTag("Fire")
end
H.flame = flame
local function cup(parent, cf, w) -- an iron cup with a flame in it. cf: where its foot stands
	local p = part(parent, V3(0.7, w, w), cf * CF(0, 0.35, 0) * CFrame.Angles(0, 0, math.pi / 2), rgb(44, 42, 50), { name = "Lantern", mat = Enum.Material.Metal, ghost = true })
	p.Shape = Enum.PartType.Cylinder
	flame(p, cf.Position + V3(0, 0.55, 0), w * 1.25)
	return p
end
local function glow(cf, color, range, bright, shadows)
	local p = part(lights, V3(0.2, 0.2, 0.2), cf, color, { ghost = true, t = 1, name = "Glow", noshadow = true })
	local l = Instance.new("PointLight")
	-- indoors it is candlelight: pools of warm light with dark between them
	local q = cf.Position - H.origin
	local inside = q.Y < 26 and (math.abs(q.X) < 32 and math.abs(q.Z) < 52 or q.X > 32 and q.X < 78 and q.Z > 14 and q.Z < 54 or q.X < -32 and q.X > -78 and q.Z > -46 and q.Z < 6)
	if inside and color == WARM_ then
		color = rgb(255, 166, 96)
	end
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, bright * (if inside then 0.13 else 0.4), shadows == true
	l.Parent = p
	return p
end
local WARM, COOL = rgb(255, 196, 142), rgb(120, 226, 222)
local rng = Random.new(7)
local function tone(c, k)
	local j = 1 + (rng:NextNumber() - 0.5) * k
	return Color3.new(math.clamp(c.R * j, 0, 1), math.clamp(c.G * j, 0, 1), math.clamp(c.B * j, 0, 1))
end

local ROOF = { { 18.6, 0 }, { 16.6, 8 }, { 13.6, 15 }, { 8.6, 21.4 }, { 0, 26.6 } }
local SPRING = 23.3
function H.shell()
	-- floor: big flagstones laid in broken courses, dark border, inlaid circle under the table
	part(shell, V3(70, 3, 110), at(0, -1.85, 0), DARK, { name = "Bed" })
	for row = 0, 19 do
		local x = -30
		local z = -47.5 + row * 5
		while x < 29.9 do
			local w = math.min(rng:NextInteger(4, 8), 30 - x)
			if 30 - x - w < 3 then
				w = 30 - x
			end
			part(shell, V3(w - 0.16, 0.5, 4.84), at(x + w / 2, -0.25 - rng:NextNumber() * 0.08, z), tone(if math.abs(x + w / 2) > 15 then STONE2 else STONE, 0.16), { name = "Slab" })
			x += w
		end
	end
	-- runner
	for _, s in { { 0, 34, 31 }, { 0, -27, 18 } } do
		part(shell, V3(9, 0.12, s[3]), at(s[1], 0.05, s[2]), TEAL, { name = "Runner" })
		for k = -1, 1, 2 do
			part(shell, V3(0.5, 0.14, s[3]), at(s[1] + 4 * k, 0.05, s[2]), GOLD, { name = "Runner" })
		end
	end
	for i, r in { 15.5, 14.6, 11.4, 10.9 } do
		local p = part(shell, V3(0.1 + i * 0.02, r * 2, r * 2), at(0, 0.02, 0) * CFrame.Angles(0, 0, R(90)), ({ GOLD, TEAL, GOLD, rgb(74, 76, 90) })[i], { name = "Inlay" })
		p.Shape = Enum.PartType.Cylinder
	end
	for i = 0, 7 do
		part(shell, V3(0.5, 0.2, 3), at(0, 0.02, 0, i * 45) * CF(0, 0, 13), GOLD, { name = "Inlay" })
	end
	-- walls
	for i = 0, 4 do
		local z = -40 + i * 20
		put(if i == 1 then "DoorWall" elseif i % 2 == 1 then "WindowWall" else "Wall", at(-30, 0, z, 90), shell)
		put(if i == 4 then "DoorWall" elseif i % 2 == 1 then "WindowWall" else "Wall", at(30, 0, z, -90), shell)
	end
	for i = -1, 1 do
		put("WindowWall", at(i * 20, 0, -50, 0), shell)
		put(if i == 0 then "DoorWall" else "Wall", at(i * 20, 0, 50, 180), shell)
	end
	put("WindowWall", at(0, 26, -50, 0), shell)
	put("WindowWall", at(0, 26, 50, 180), shell)
	-- the same walls again facing out, so the garden sees dressed stone too
	for i = 0, 4 do
		local z = -40 + i * 20
		put(if i == 1 then "DoorWall" elseif i % 2 == 1 then "WindowWall" else "Wall", at(-32.2, 0, z, -90), shell)
		put(if i == 4 then "DoorWall" elseif i % 2 == 1 then "WindowWall" else "Wall", at(32.2, 0, z, 90), shell)
	end
	for i = -1, 1 do
		put("WindowWall", at(i * 20, 0, -52.2, 180), shell)
		put(if i == 0 then "DoorWall" else "Wall", at(i * 20, 0, 52.2, 0), shell)
	end
	put("WindowWall", at(0, 26, -52.2, 180), shell)
	put("WindowWall", at(0, 26, 52.2, 0), shell)
	for _, c in { { -32, -52 }, { 32, -52 }, { -32, 52 }, { 32, 52 } } do
		part(shell, V3(7, 32, 7), at(c[1], 15, c[2]), STONE2, { name = "Corner" })
		part(shell, V3(8, 1.6, 8), at(c[1], 31.6, c[2]), STONE, { name = "Corner" })
		part(shell, V3(4, 5, 4), at(c[1], 34.8, c[2]), STONE2, { name = "Corner" })
	end
	-- gable shoulders either side of the upper windows
	for _, z in { -51.6, 51.6 } do
		for k = -1, 1, 2 do
			for j = 0, 5 do
				local x = 10.6 + j * 1.45
				local h = 26
				for n = 1, #ROOF - 1 do
					local a, b = ROOF[n], ROOF[n + 1]
					if x <= a[1] and x >= b[1] then
						h = a[2] + (b[2] - a[2]) * (a[1] - x) / (a[1] - b[1])
					end
				end
				local top = SPRING + h + 1.6
				if top > 26 then
					part(shell, V3(1.47, top - 25, 2.4), at(x * k, (top + 25) / 2, z), rgb(112, 110, 122), { name = "Gable" })
				end
			end
		end
	end
	for k = -1, 1, 2 do
		for _, z in { -51.6, 51.6 } do
			part(shell, V3(2.4, 5, 12.4), at(25 * k, 28.6, z, -90 * k), STONE2, { wedge = true, name = "Gable" })
		end
	end
	-- arcade and vault
	for i = 0, 4 do
		local z = -40 + i * 20
		for k = -1, 1, 2 do
			put("Pillar", at(16.5 * k, 0, z), shell)
		end
		put("VaultRib", at(0, SPRING, z), shell)
	end
	for k = -1, 1, 2 do
		part(shell, V3(3, 2.4, 100), at(16.8 * k, SPRING + 1.2, 0), STONE2, { name = "Beam" })
		-- aisle ceiling: boards and joists
		part(shell, V3(15, 0.8, 104), at(24 * k, 26.6, 0), WOOD2, { name = "Ceiling" })
		for j = 0, 20 do
			part(shell, V3(13, 0.9, 0.9), at(23.5 * k, 25.9, -50 + j * 5), WOOD, { name = "Joist" })
		end
		-- slates over the aisle
		for j = -1, 3 do
			part(shell, V3(4.6, 0.7, 110 - j * 0.4), at((31.4 - j * 3.9) * k, 27.6 + j * 1.5, 0) * CFrame.Angles(0, 0, R(-21 * k)), tone(DARK, 0.14), { name = "Roof" })
		end
	end
	for n = 1, #ROOF - 1 do
		local a, b = ROOF[n], ROOF[n + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local len = math.sqrt(dx * dx + dy * dy)
		for k = -1, 1, 2 do
			local mid = at((a[1] + b[1]) / 2 * k, SPRING + (a[2] + b[2]) / 2, 0)
			local ang = math.atan2(dy, dx * k)
			part(shell, V3(len + 0.5, 0.6, 104), mid * CFrame.Angles(0, 0, ang), tone(WOOD2, 0.1), { name = "Vault" })
			part(shell, V3(len + 0.9, 0.8, 106), mid * CFrame.Angles(0, 0, ang) * CF(0, -0.8 * k, 0), tone(DARK, 0.12), { name = "Roof" })
			for j = 1, 3 do -- purlins
				if n > 1 or j > 1 then
					local t = j / 3 - 0.16
					part(shell, V3(0.5, 0.7, 100), at((a[1] + dx * t) * 0.97 * k, SPRING + a[2] + dy * t - 0.5, 0), WOOD, { name = "Purlin", noshadow = true })
				end
			end
		end
	end
	part(shell, V3(2.4, 1.6, 107), at(0, SPRING + 27.6, 0), STONE2, { name = "Ridge" })
	-- dais for the altar
	for i = 0, 2 do
		part(shell, V3(24 - i * 3, 0.8, 14 - i * 1.5), at(0, 0.4 + i * 0.8, -43 + i * 0.1 - i * 0.6), tone(if i == 2 then STONE else STONE2, 0.06), { name = "Dais" })
	end
end

function H.dress()
	put("RoundTable", at(0, 0.1, 0))
	for i = 0, 7 do
		put("Chair", at(0, 0.1, 0, i * 45 + 22.5) * CF(0, 0, 8.6) * CFrame.Angles(0, math.pi, 0))
	end
	glow(at(0, 6.6, 0), WARM, 22, 1.4)
	for _, z in { -24, 0, 26 } do
		put("Chandelier", at(0, if z == 0 then 19 else 21, z), props, if z == 0 then 1.7 else 1.2)
		local top = if z == 0 then 31 else 29.6
		part(props, V3(0.35, 48 - top, 0.35), at(0, (48 + top) / 2, z), rgb(52, 50, 56), { name = "Chain", ghost = true })
		glow(at(0, if z == 0 then 23 else 24, z), WARM, 46, if z == 0 then 2.6 else 1.9, z == 0)
	end
	-- altar
	local alt = put("RelicAltar", at(0, 2.4, -43.6))
	alt.Name = "RelicAltar"
	glow(at(0, 9.6, -41), COOL, 30, 2.4)
	for k = -1, 1, 2 do
		put("Candelabra", at(8.4 * k, 1.6, -40))
		glow(at(8.4 * k, 9, -40), WARM, 16, 1.2)
		put("KnightStatue", at(9 * k, 0, 45, 180))
		put("Brazier", at(7.6 * k, 0, -31))
		glow(at(7.6 * k, 7.6, -31), WARM, 24, 1.8)
	end
	-- banners on the arcade
	for i = 0, 4 do
		local z = -40 + i * 20
		for k = -1, 1, 2 do
			if i ~= 0 then
				put("Banner", at(13.5 * k, 9.2, z, -90 * k))
			end
		end
	end
	-- west aisle: hearth, mirror, books
	put("Hearth", at(-26.4, 0, 0, 90))
	glow(at(-23, 5, 0), rgb(255, 150, 74), 36, 3.4, true)
	put("Bench", at(-19.6, 0, 7, 90))
	put("Bench", at(-19.6, 0, -7, 90))
	put("Mirror", at(-26.6, 0, 20, 90))
	glow(at(-23.6, 6, 20), COOL, 14, 1.2)
	put("Candelabra", at(-26.6, 0, 26, 90))
	for i = 0, 2 do
		put("Bookshelf", at(-27.2, 0, -44.6 + i * 8.2, 90))
	end
	put("Bookshelf", at(-21, 0, -47.4, 0))
	put("Candelabra", at(-19.6, 0, -41, 90))
	glow(at(-20.4, 7, -38), WARM, 22, 1.8)
	-- east aisle: the four sworn stand on low plinths beneath their banners
	for i = 1, 4 do
		local z = ({ -34, -14, 6, 26 })[i]
		part(props, V3(8, 0.7, 8), at(25.4, 0.35, z), STONE2, { name = "Plinth" })
		part(props, V3(7, 0.5, 7), at(25.4, 0.85, z), tone(STONE, 0.05), { name = "Plinth" })
		put("Candelabra", at(27.4, 0, z + 5.6, -90), props, 0.9)
		glow(at(24, 9, z), WARM, 20, 1.7)
	end
	-- the peddler by the door
	put("MerchantStall", at(-24.6, 0, 38, 90))
	glow(at(-20.4, 7, 38), COOL, 20, 1.5)
end

function H.yard()
	-- ruined gate over the path, sparring ring to the west, graves and gold trees to the east
	put("HallGate", at(0, -0.2, 82))
	put("FlagPath", at(0, -0.2, 82))
	local far = put("FlagPath", at(0, -0.2, 128, 180)).Path
	far.Size = V3(far.Size.X, far.Size.Y, 40)
	far.CFrame = at(0, -0.33, 128, 180)
	for k = -1, 1, 2 do
		put("Brazier", at(9.4 * k, -0.1, 57.6))
		glow(at(9.4 * k, 7.4, 57.6), WARM, 26, 2)
		put("Tomb", at(16 * k + 4, -0.2, 104, 90 * k + 90), props)
	end
	-- sparring ring
	local ring = part(shell, V3(0.8, 34, 34), at(-31, -0.28, 78) * CFrame.Angles(0, 0, R(90)), rgb(146, 122, 92), { name = "Ring", mat = Enum.Material.Sand })
	ring.Shape = Enum.PartType.Cylinder
	for i = 0, 23 do
		if i < 21 then
			part(props, V3(4.3, 1.1 + (i % 3) * 0.14, 1.5), at(-31, 0.35, 78, i * 15 + 122) * CF(0, 0, 17.6), tone(STONE2, 0.16), { name = "Kerb" })
		end
	end
	put("WeaponRack", at(-31, 0, 57, 0))
	put("WeaponRack", at(-41, 0, 58.6, 14))
	put("Anvil", at(-17, 0, 58.4, 24))
	glow(at(-16, 5, 60), rgb(255, 140, 70), 16, 1.4)
	for _, t in { { "GoldA", 50, 108, 0, 1.1 }, { "GoldB", 34, 116, 60, 1 }, { "GoldA", 22, 118, 130, 0.95 }, { "GoldB", -46, 112, 210, 1.1 }, { "GoldA", -22, 122, 300, 0.9 }, { "PineB", 104, 66, 0, 1 }, { "PineA", 100, 34, 40, 1.1 }, { "PineC", 92, 6, 0, 1.1 }, { "PineB", -70, 44, 70, 1 }, { "PineA", -96, 20, 0, 1.1 }, { "PineB", 62, -24, 10, 1 }, { "PineA", -100, -30, 80, 1 }, { "PineC", 118, 92, 20, 1.2 }, { "PineB", -112, 74, 50, 1.2 }, { "PineA", -108, 128, 10, 1.1 }, { "PineC", 60, 176, 0, 1.1 }, { "PineB", -54, 184, 30, 1.2 }, { "GoldA", 40, 150, 40, 1.2 }, { "PineA", 112, -20, 0, 1.2 }, { "PineC", 74, -70, 60, 1.1 }, { "PineB", -78, -78, 10, 1.2 } } do
		put(t[1], at(t[2], -0.8, t[3], t[4]), props, t[5])
	end
	for i, g in { { 18, 66 }, { 25, 62 }, { 19, 92 }, { 27, 88 }, { 35, 92 }, { 44, 80 } } do
		put(if i % 2 == 0 then "GraveA" else "GraveB", at(g[1], -0.3, g[2], rng:NextInteger(-20, 20) + 180))
	end
	for _, r in { { "RockA", -104, 96, 1.8 }, { "RockB", 64, 150, 1.7 }, { "RockC", 30, 172, 1.6 }, { "RockB", -36, 164, 1.6 }, { "RockA", 126, 60, 2 }, { "RockC", -92, 62, 1.8 }, { "RockA", 96, -46, 1.9 }, { "RockB", -104, -58, 1.9 } } do
		put(r[1], at(r[2], -0.6, r[3], r[2] * 7), props, r[4])
	end
	put("Bench", at(17, 0, 78, 90))
end

-- a side room: walls with one doorway a side at most, windows, a boarded gable
local function room(x0, x1, z0, z1, h, doors, col)
	local cx, cz, w, d = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
	part(shell, V3(w + 3, 3, d + 3), at(cx, -1.6, cz), DARK, { name = "Bed" })
	for i = 0, math.floor(w / 6) - 1 do
		for k = 0, math.floor(d / 6) - 1 do
			part(shell, V3(w / math.floor(w / 6) - 0.16, 0.4, d / math.floor(d / 6) - 0.16), at(x0 + (i + 0.5) * w / math.floor(w / 6), -0.2, z0 + (k + 0.5) * d / math.floor(d / 6)), tone(STONE2, 0.16), { name = "Slab" })
		end
	end
	local function side(cf, len, door) -- cf: middle of the wall, looking out
		local function seg(a, b, y0, y1)
			if b - a > 0.2 then
				part(shell, V3(b - a, y1 - y0, 2.4), cf * CF((a + b) / 2, (y0 + y1) / 2, 0), STONE, { name = "Wall" })
				part(shell, V3(b - a, 2, 3), cf * CF((a + b) / 2, y0 + 1, 0), STONE2, { name = "Wall" })
			end
		end
		if door then
			seg(-len / 2, door - 5, 0, h) seg(door + 5, len / 2, 0, h)
			part(shell, V3(10, h - 12, 2.4), cf * CF(door, (h + 12) / 2, 0), STONE, { name = "Wall" })
			part(shell, V3(12, 1.4, 3.4), cf * CF(door, 12.4, 0), STONE2, { name = "Lintel" })
		else
			seg(-len / 2, len / 2, 0, h)
		end
		local n = math.max(1, math.floor(len / 14))
		for i = 1, n do
			local x = (i - 0.5) / n * len - len / 2
			if not door or math.abs(x - door) > 8 then
				part(shell, V3(2.4, 7, 2.7), cf * CF(x, 10.5, 0), rgb(255, 214, 150), { name = "Window", mat = Enum.Material.Neon, ghost = true })
				part(shell, V3(3.6, 0.8, 3.2), cf * CF(x, 6.6, 0), STONE2, { name = "Sill" })
			end
		end
	end
	side(at(cx, 0, z0, 0), w, doors.n)
	side(at(cx, 0, z1, 180), w, doors.s and -doors.s)
	if not doors.openW then
		side(at(x0, 0, cz, 90), d, doors.w)
	end
	if not doors.openE then
		side(at(x1, 0, cz, -90), d, doors.e)
	end
	for _, c in { { x0, z0 }, { x1, z0 }, { x0, z1 }, { x1, z1 } } do
		part(shell, V3(4.4, h + 2, 4.4), at(c[1], h / 2, c[2]), STONE2, { name = "Corner" })
	end
	-- roof: boards inside, slates outside
	local rise = 9
	local half = w / 2 + 2
	local len, ang = math.sqrt(half * half + rise * rise), math.atan2(rise, half)
	for k = -1, 1, 2 do
		part(shell, V3(len + 0.6, 0.6, d + 4), at(cx + k * half / 2, h + rise / 2 + 0.4, cz) * CFrame.Angles(0, 0, -ang * k), WOOD2, { name = "Vault" })
		part(shell, V3(len + 1.4, 0.8, d + 6), at(cx + k * half / 2, h + rise / 2 + 1.2, cz) * CFrame.Angles(0, 0, -ang * k), tone(col or DARK, 0.1), { name = "Roof" })
		for _, z in { z0, z1 } do
			part(shell, V3(2.4, rise, half), at(cx + k * half / 2, h + rise / 2, z, -90 * k), STONE, { wedge = true, name = "Gable" })
		end
	end
	for i = 0, math.floor(d / 10) do
		part(shell, V3(w, 1, 1), at(cx, h - 0.4, z0 + 1 + i * (d - 2) / math.floor(d / 10)), WOOD, { name = "Tie" })
	end
end
local function showWeapon(id, cf, parent)
	local srcW = RS.Assets.Weapons[id]
	local m = Instance.new("Model")
	m.Name = "Shown" .. id
	local c = srcW:Clone()
	for _, p in c:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		end
	end
	c.Anchored, c.CanCollide, c.CanQuery = true, false, false
	c.Parent = m
	m.PrimaryPart = c
	m:PivotTo(cf)
	m.Parent = parent
end
local ARMS = { "Bow", "Greatsword", "Maul", "Scimitar", "Spear", "Staff", "Sword" } -- the seven the training yard was built with
local RACKS = require(RS.Shared.Data).Racks -- every kind of weapon, in the order the stations stand
local function sign(parent, cf, w, str)
	local p = part(parent, V3(w, 3, 0.4), cf, WOOD2, { name = "Sign" })
	for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui")
		g.Face, g.PixelsPerStud, g.LightInfluence = f, 40, 0.2
		local t = Instance.new("TextLabel")
		t.Size, t.BackgroundTransparency, t.Text, t.Font = UDim2.fromScale(1, 1), 1, str, Enum.Font.Garamond
		t.TextScaled, t.TextColor3 = true, rgb(240, 222, 186)
		t.Parent = g
		g.Parent = p
	end
	return p
end

function H.wings()
	-- east: the armoury, with the tailor at the back
	room(34, 78, 14, 54, 18, { openW = true, s = 0, e = nil }, rgb(70, 52, 56))
	part(shell, V3(40, 0.12, 8), at(55, 0.06, 40), rgb(110, 36, 44), { name = "Runner" })
	for i, id in ARMS do
		local x = 35 + i * 5.2
		part(props, V3(4, 1, 3), at(x, 0.5, 17.4), STONE2, { name = "Plinth" })
		part(props, V3(3.4, 7, 0.6), at(x, 4.4, 16), WOOD, { name = "Backboard" })
		showWeapon(id, at(x, 2.2, 16.9), props)
	end
	for k = 0, 2 do
		glow(at(42 + k * 13, 12, 26), WARM, 24, 1.7)
	end
	sign(props, at(55, 14.4, 15.9), 12, "THE ARMOURY")
	put("Mirror", at(75, 0, 40, -90))
	put("Candelabra", at(75.4, 0, 48, -90))
	put("Candelabra", at(75.4, 0, 33, -90))
	for i = 0, 2 do -- bolts of cloth and dressed stands
		part(props, V3(1.6, 5.6, 1.6), at(64 + i * 4, 2.8, 51), ({ rgb(120, 52, 92), rgb(36, 92, 98), rgb(190, 148, 78) })[i + 1], { name = "Cloth" })
		part(props, V3(2.4, 0.5, 2.4), at(64 + i * 4, 0.3, 51), WOOD, { name = "Stand" })
	end
	part(props, V3(9, 3, 3.4), at(60, 1.5, 47), WOOD, { name = "Counter" })
	-- west: the library
	room(-78, -34, -46, 6, 18, { openE = true, n = 0, s = 0 }, rgb(46, 56, 74))
	part(shell, V3(40, 0.12, 8), at(-55, 0.06, -20), TEAL, { name = "Runner" })
	for i = 0, 2 do
		put("Bookshelf", at(-75.6, 0, -40 + i * 8.2, 90))
		put("Bookshelf", at(-37.8, 0, -42.6 + i * 8.2 * 0.9, -90))
	end
	put("Bookshelf", at(-68, 0, -43.4, 0))
	put("Bookshelf", at(-44, 0, 3.4, 180))
	for k = 0, 2 do
		glow(at(-66 + k * 11, 12, -20), WARM, 26, 1.7)
	end
	-- the water table: a bowl that shows the island
	local b = part(props, V3(3, 9, 9), at(-54, 1.5, -8) * CFrame.Angles(0, 0, R(90)), STONE2, { name = "Bowl" })
	b.Shape = Enum.PartType.Cylinder
	local w = part(props, V3(0.2, 7.6, 7.6), at(-54, 3.05, -8) * CFrame.Angles(0, 0, R(90)), rgb(60, 170, 186), { name = "Water", mat = Enum.Material.Neon, ghost = true, t = 0.25 })
	w.Shape = Enum.PartType.Cylinder
	for _, q in { { 0, 0, 1.8, 1.1 }, { 1.8, 1, 1.1, 0.5 }, { -1.6, -1.4, 1.3, 0.8 }, { 0.8, -2, 0.9, 0.5 } } do
		part(props, V3(q[3], q[4], q[3]), at(-54 + q[1], 3.2 + q[4] / 2, -8 + q[2], 30), rgb(110, 124, 92), { name = "Isle" })
	end
	glow(at(-54, 7, -8), COOL, 22, 2)
	-- the bounty board
	part(props, V3(0.6, 7, 10), at(-76.2, 6, -4), WOOD, { name = "Board" })
	for i = 0, 2 do
		part(props, V3(0.2, 3.4, 2.4), at(-75.8, 6 + (i % 2) * 0.6, -7 + i * 3) * CFrame.Angles(R(4 - i * 4), 0, 0), rgb(222, 208, 172), { name = "Notice" })
	end
	sign(props, at(-75.7, 10.6, -4, 90), 9, "BOUNTIES")
	glow(at(-71, 9, -4), WARM, 18, 1.6)
end

function H.grounds()
	-- archery lane, east yard
	for i = 0, 2 do
		part(shell, V3(9, 0.3, 26), at(70 + i * 16, -0.2, 84 + i * 6, 28), rgb(146, 122, 92), { name = "Lane", mat = Enum.Material.Sand })
	end
	sign(props, at(74, 6, 66, 0), 8, "THE RANGE")
	part(props, V3(0.7, 8, 0.7), at(70.6, 4, 66), WOOD, { name = "Post" })
	part(props, V3(0.7, 8, 0.7), at(77.4, 4, 66), WOOD, { name = "Post" })
	put("WeaponRack", at(84, 0, 62, 0))
	for k = -1, 1, 2 do
		part(props, V3(0.8, 3, 22), at(100 + k * 26, 1.2, 128, 28), WOOD, { name = "Fence" })
	end
	-- the proving stone
	part(shell, V3(14, 0.8, 12), at(58, -0.1, 82), STONE2, { name = "Step" })
	for k = -1, 1, 2 do
		part(props, V3(2.4, 13, 2.4), at(58 + 4.6 * k, 6.5, 80) * CFrame.Angles(0, 0, R(-2 * k)), STONE, { name = "Stone" })
	end
	part(props, V3(13, 2.6, 3), at(58, 14, 80), STONE2, { name = "Stone" })
	part(props, V3(7, 12, 0.4), at(58, 6.4, 80), rgb(110, 226, 214), { name = "Veil", mat = Enum.Material.Neon, ghost = true, t = 0.45 })
	glow(at(58, 7, 83), COOL, 30, 2.6)
	sign(props, at(58, 16.6, 80, 180), 12, "TEST ZONE")
	-- the cook's camp
	put("Brazier", at(-68, 0, 116))
	glow(at(-68, 6, 116), rgb(255, 150, 74), 34, 2.6)
	local pot = part(props, V3(2.6, 4, 4), at(-68, 6.6, 116) * CFrame.Angles(0, 0, R(90)), rgb(44, 42, 46), { name = "Pot" })
	pot.Shape = Enum.PartType.Cylinder
	for i = 0, 3 do
		local a = i * 1.35 + 0.4
		local log = part(props, V3(6, 1.8, 1.8), at(-68 + math.cos(a) * 9, 0.5, 116 + math.sin(a) * 9, -math.deg(a) + 90), WOOD, { name = "Log" })
		log.Shape = Enum.PartType.Cylinder
	end
	for k = -1, 1, 2 do -- tent
		part(props, V3(0.4, 11, 14), at(-88 + 3.4 * k, 4.2, 104) * CFrame.Angles(0, 0, R(33 * k)), rgb(150, 110, 78), { name = "Tent" })
	end
	put("Bench", at(-60, 0, 104, 30))
	-- fire baskets along the road to the ship
	for i = 0, 5 do
		for k = -1, 1, 2 do
			local z = 92 + i * 10
			if i % 2 == 0 then
				flame(put("FireBasket", at(9.6 * k, -0.2, z, z * 3 * k)).Basket, at(9.6 * k, 5.5, z).Position, 2)
				glow(at(9.6 * k, 7.2, z), WARM, 24, 1.6)
			end
		end
	end
end

-- the outside: what you see from the ship and from the yard. A bell tower that has gone quiet, spires, buttresses, a gatehouse
local function spire(cf, w, h, col) -- four-sided point; cf is the middle of its foot
	for i = 0, 3 do
		local p = Instance.new("CornerWedgePart")
		p.Anchored, p.CanTouch, p.CanCollide, p.CanQuery = true, false, false, false
		p.Size, p.Color, p.Material, p.Name = V3(w / 2, h, w / 2), tone(col, 0.1), Enum.Material.SmoothPlastic, "Spire"
		p.CFrame = cf * CFrame.Angles(0, R(i * 90), 0) * CF(-w / 4, h / 2, w / 4)
		p.Parent = shell
	end
	part(shell, V3(w + 1.6, 1.4, w + 1.6), cf * CF(0, 0.1, 0), STONE2, { name = "Cornice" })
	part(shell, V3(0.5, h * 0.16, 0.5), cf * CF(0, h * 1.05, 0), GOLD, { name = "Finial", ghost = true })
	part(shell, V3(1.7, 1.7, 1.7), cf * CF(0, h * 1.02, 0) * CFrame.Angles(R(45), R(45), 0), GOLD, { name = "Finial", ghost = true })
end
local function pinnacle(cf, w, h) -- a small pointed post
	part(shell, V3(w, h, w), cf * CF(0, h / 2, 0), STONE2, { name = "Pinnacle" })
	spire(cf * CF(0, h, 0), w * 0.9, w * 2.4, DARK)
end
local function lancet(cf, w, h, col) -- tall glass with a pointed head and a stone frame; cf is the sill, +z out
	local g = { name = "Glass", mat = Enum.Material.Neon, ghost = true, noshadow = true }
	part(shell, V3(w, h, 0.5), cf * CF(0, h / 2, 0.1), col, g)
	part(shell, V3(w * 0.707, w * 0.707, 0.5), cf * CF(0, h, 0.1) * CFrame.Angles(0, 0, R(45)), col, g)
	for k = -1, 1, 2 do
		part(shell, V3(0.7, h + 0.6, 1.4), cf * CF((w / 2 + 0.3) * k, h / 2, 0.2), STONE, { name = "Frame", ghost = true })
		part(shell, V3(0.7, w * 0.92, 1.4), cf * CF(w * 0.27 * k, h + w * 0.3, 0.2) * CFrame.Angles(0, 0, R(45 * k)), STONE, { name = "Frame", ghost = true })
	end
	part(shell, V3(0.4, h + w * 0.4, 0.9), cf * CF(0, (h + w * 0.4) / 2, 0.2), DARK, { name = "Mullion", ghost = true })
	for i = 1, math.floor(h / 4) do
		part(shell, V3(w, 0.35, 0.8), cf * CF(0, i * 4 - 0.4, 0.2), DARK, { name = "Mullion", ghost = true })
	end
	part(shell, V3(w + 2.4, 0.9, 2), cf * CF(0, -0.4, 0.3), STONE, { name = "Sill", ghost = true })
end
local function crown(cf, w, n, h) -- battlements round a square of side w
	for i = 0, 3 do
		local f = cf * CFrame.Angles(0, R(i * 90), 0)
		part(shell, V3(w + 1.4, 1.4, 1.6), f * CF(0, 0.7, w / 2), STONE, { name = "Parapet" })
		for j = 0, n - 1 do
			part(shell, V3(w / n * 0.56, h, 1.5), f * CF((j + 0.5) / n * w - w / 2, 1.4 + h / 2, w / 2), STONE2, { name = "Merlon" })
		end
	end
end
-- square tower: storeys of ribbed stone with a lancet a side, set back a little each time
local function tower(c, w, storeys, sh, top, o)
	o = o or {}
	local y = o.y or 0
	for i = 1, storeys do
		local ww = w - (i - 1) * 1.2
		part(shell, V3(ww, sh, ww), c * CF(0, y + sh / 2, 0), tone(STONE2, 0.05), { name = "Tower" })
		part(shell, V3(ww + 1.8, 1.5, ww + 1.8), c * CF(0, y + sh - 0.4, 0), STONE, { name = "Course" })
		for q = 0, 3 do
			local f = c * CFrame.Angles(0, R(q * 90), 0)
			part(shell, V3(2.6, sh, 2.6), f * CF(ww / 2 - 0.4, y + sh / 2, ww / 2 - 0.4), tone(STONE, 0.06), { name = "Quoin" })
			if ww > 13 then
				part(shell, V3(1, sh - 2, 1), f * CF(ww * 0.27, y + sh / 2, ww / 2 + 0.2), STONE, { name = "Rib", ghost = true })
				part(shell, V3(1, sh - 2, 1), f * CF(-ww * 0.27, y + sh / 2, ww / 2 + 0.2), STONE, { name = "Rib", ghost = true })
			end
			if i > 1 or o.low then
				lancet(f * CF(0, y + sh * 0.24, ww / 2), ww * 0.2, sh * 0.42, o.glass or rgb(255, 200, 120))
			end
		end
		y += sh
	end
	local ww = w - (storeys - 1) * 1.2
	if top == "crown" then
		part(shell, V3(ww + 2.4, 1.6, ww + 2.4), c * CF(0, y + 0.6, 0), STONE2, { name = "Course" })
		crown(c * CF(0, y + 1.4, 0), ww + 1.6, 4, 2.6)
	elseif top then
		for q = 0, 3 do
			pinnacle(c * CFrame.Angles(0, R(q * 90), 0) * CF(ww / 2, y - 1, ww / 2), 2.4, 6)
		end
		spire(c * CF(0, y, 0), ww, top, o.roof or DARK)
	end
	return y, ww
end

function H.castle()
	local TEALG, WARMG = rgb(110, 226, 214), rgb(255, 200, 120)
	-- the bell tower: tallest thing on the rock, and the bell in it does not ring
	local b = at(-46, -3, 45)
	local y, w = tower(b, 22, 4, 25, nil, { glass = WARMG })
	for q = 0, 3 do
		local f = b * CFrame.Angles(0, R(q * 90), 0)
		part(shell, V3(4, 26, 4), f * CF(w / 2 - 1.4, y + 13, w / 2 - 1.4), STONE, { name = "Post" })
		for k = -1, 1, 2 do -- pointed openings
			part(shell, V3(2, 10, 1.8), f * CF(4 * k, y + 20.6, w / 2 - 1) * CFrame.Angles(0, 0, R(42 * k)), STONE2, { name = "Arch", ghost = true })
		end
		part(shell, V3(w, 3, 2), f * CF(0, y + 25, w / 2 - 1), STONE2, { name = "Lintel" })
		pinnacle(f * CF(w / 2, y + 25, w / 2), 3, 9)
	end
	part(shell, V3(w - 2, 1.5, w - 2), b * CF(0, y + 26, 0), DARK, { name = "Loft" })
	spire(b * CF(0, y + 27, 0), w + 1, 52, rgb(40, 58, 72))
	local bell = put("Bell", b * CF(0, y + 0.4, 0), props, 0.62)
	bell.Name = "GreatBell"
	glow(b * CF(0, y + 10, 0), COOL, 60, 5)
	-- the lantern tower over the crossing. Its foot follows the roof so nothing shows inside
	for i = 0, 9 do
		local x = -11.7 + i * 2.6
		local h = 26.6
		for n = 1, #ROOF - 1 do
			local a, c = ROOF[n], ROOF[n + 1]
			if math.abs(x) <= a[1] and math.abs(x) >= c[1] then
				h = a[2] + (c[2] - a[2]) * (a[1] - math.abs(x)) / (a[1] - c[1])
			end
		end
		local foot = SPRING + h + 1.6
		part(shell, V3(2.62, 53 - foot, 26), at(x, (53 + foot) / 2, 0), STONE2, { name = "Foot" })
	end
	local c = at(0, 52, 0)
	y, w = tower(c, 26, 1, 26, 58, { glass = TEALG, low = true, roof = rgb(40, 58, 72) })
	glow(c * CF(0, 14, 20), COOL, 40, 3) glow(c * CF(0, 14, -20), COOL, 40, 3)
	-- the front: a rose window, a steep gable, two stair towers
	local r = at(0, 39.4, 54.2)
	part(shell, V3(21.5, 27, 2.6), at(0, 39.4, 52.6), STONE2, { name = "Front" })
	for i, d in { { 17, STONE }, { 15, DARK } } do
		local p = part(shell, V3(1.2 + i * 0.2, d[1], d[1]), r * CFrame.Angles(0, R(90), 0), d[2], { name = "Rose", ghost = true })
		p.Shape = Enum.PartType.Cylinder
	end
	for i = 0, 11 do
		local f = r * CFrame.Angles(0, 0, R(i * 30))
		local col = if i % 2 == 0 then TEALG else WARMG
		local g = part(shell, V3(0.5, 2.7, 2.7), f * CF(0, 5.4, 0.6) * CFrame.Angles(0, R(90), 0), col, { name = "Glass", mat = Enum.Material.Neon, ghost = true })
		g.Shape = Enum.PartType.Cylinder
		part(shell, V3(1, 2.4, 0.5), f * CF(0, 2.7, 0.6), col:Lerp(rgb(255, 255, 255), 0.25), { name = "Glass", mat = Enum.Material.Neon, ghost = true })
	end
	local eye = part(shell, V3(0.7, 2.4, 2.4), r * CF(0, 0, 0.6) * CFrame.Angles(0, R(90), 0), GOLD, { name = "Glass", mat = Enum.Material.Neon, ghost = true })
	eye.Shape = Enum.PartType.Cylinder
	glow(r * CF(0, 0, 9), rgb(132, 146, 186), 36, 2)
	for k = -1, 1, 2 do
		part(shell, V3(2.8, 15, 13.2), at(6.6 * k, 60.4, 52.6, -90 * k), STONE2, { wedge = true, name = "Gable" })
		part(shell, V3(1.6, 21, 3.6), at(6.9 * k, 60.9, 53) * CFrame.Angles(0, 0, R(41.3 * k)), STONE, { name = "Coping" })
		pinnacle(at(12.4 * k, 26, 54), 3.4, 26)
		part(shell, V3(5, 28, 5), at(12.4 * k, 12, 55), STONE2, { name = "Buttress" })
		part(shell, V3(6.4, 1.4, 6.4), at(12.4 * k, 26.4, 55), STONE, { name = "Course" })
		-- pointed hood over the great door
		part(shell, V3(1.8, 13, 3), at(4.4 * k, 22.4, 55) * CFrame.Angles(0, 0, R(45 * k)), STONE, { name = "Hood" })
	end
	part(shell, V3(1.8, 1.8, 1.8), at(0, 27.4, 55.6) * CFrame.Angles(0, 0, R(45)), GOLD, { name = "Boss" })
	tower(at(42, -3, 62.5), 13, 3, 23, 36, { glass = WARMG })
	for k = -1, 1, 2 do -- the quiet end, over the tree
		tower(at(37 * k, -3, -53), 11, 3, 20, 28, { glass = TEALG })
	end
	-- buttresses that lean on the high roof
	for _, q in { { 1, -38 }, { 1, -20 }, { 1, -2 }, { -1, 14 }, { -1, 28 } } do
		local k, z = q[1], q[2]
		part(shell, V3(5, 32, 4), at(41 * k, 13, z), STONE2, { name = "Buttress" })
		part(shell, V3(6.2, 1.2, 5.2), at(41 * k, 18, z), STONE, { name = "Course" })
		pinnacle(at(41 * k, 29, z), 3.4, 6)
		part(shell, V3(27, 2.2, 2.4), at(29 * k, 33.6, z) * CFrame.Angles(0, 0, R(-32 * k)), STONE, { name = "Flyer" })
		part(shell, V3(24, 1, 1.4), at(29.6 * k, 30.8, z) * CFrame.Angles(0, 0, R(-32 * k)), STONE2, { name = "Flyer" })
	end
	-- the gatehouse at the head of the stair, and the wall that runs out from it
	for k = -1, 1, 2 do
		local t = at(19.5 * k, -4, 139)
		tower(t, 16, 2, 23, "crown", { glass = WARMG })
		put("Banner", at(19.5 * k, 21, 148, 0), props, 1.35)
		put("Brazier", at(8.8 * k, -2.4, 150))
		glow(at(8.8 * k, 5, 150), WARM, 30, 2.4)
		glow(at(8 * k, 9, 131), WARM, 26, 2)
	end
	part(shell, V3(25, 14, 11), at(0, 30, 139), STONE2, { name = "Gate" })
	part(shell, V3(26, 1.6, 12.4), at(0, 24, 139), STONE, { name = "Course" })
	crown(at(0, 36.6, 139), 11, 3, 2.4)
	for k = -1, 1, 2 do
		part(shell, V3(3, 14, 9), at(8 * k, 18.6, 139) * CFrame.Angles(0, 0, R(48 * k)), STONE, { name = "Arch" })
		for i = 0, 5 do
			part(shell, V3(2, 3, 1.4), at((7.5 + i * 0) * k, 38, 134 + i * 2), STONE2, { name = "Merlon" })
		end
	end
	for i = -3, 3 do -- portcullis, drawn up
		part(shell, V3(0.7, 5, 0.7), at(i * 2, 21.6, 143.6), rgb(44, 44, 52), { name = "Bar", ghost = true })
		part(shell, V3(0.8, 1, 0.8), at(i * 2, 18.8, 143.6) * CFrame.Angles(R(45), 0, R(45)), rgb(44, 44, 52), { name = "Bar", ghost = true })
	end
	local function wall(x0, x1, z0, z1)
		local a, e = V3(x0, 0, z0), V3(x1, 0, z1)
		local len = (e - a).Magnitude
		local f = at(0, 0, 0) * CFrame.lookAt((a + e) / 2, e) * CFrame.Angles(0, R(90), 0)
		part(shell, V3(len, 22, 5), f * CF(0, 6, 0), tone(STONE2, 0.06), { name = "Rampart" })
		part(shell, V3(len, 1.2, 6.6), f * CF(0, 17.2, 0), STONE, { name = "Course" })
		part(shell, V3(len, 3, 7), f * CF(0, -3, 0), STONE, { name = "Course" })
		local n = math.floor(len / 5)
		for i = 0, n - 1 do
			part(shell, V3(2.9, 3, 1.4), f * CF((i + 0.5) / n * len - len / 2, 19.2, 2.2), STONE2, { name = "Merlon" })
			part(shell, V3(2.9, 3, 1.4), f * CF((i + 0.5) / n * len - len / 2, 19.2, -2.2), STONE2, { name = "Merlon" })
		end
	end
	wall(-27, -84, 139, 139) wall(-94, -118, 133, 92) wall(27, 50, 139, 139)
	tower(at(-89, -5, 137), 14, 2, 19, 24, { glass = WARMG })
	tower(at(-120, -6, 86), 14, 2, 20, 24, { glass = WARMG })
	tower(at(56, -5, 139), 13, 2, 17, "crown", { glass = WARMG })
end

-- behind the hall: the gold tree, the names, a bell over the sea
function H.terrace()
	for row = 0, 11 do
		part(shell, V3(8 - (row % 2), 0.7, 3.8), at((rng:NextNumber() - 0.5), -0.2, -52 - row * 4.2, (rng:NextNumber() - 0.5) * 6), tone(STONE2, 0.2), { name = "Flag" })
	end
	for i = 0, 5 do
		part(shell, V3(6, 0.7, 3.8), at(-55 + i * 8.6, -0.2, -50 - i * 3.4, 60), tone(STONE2, 0.2), { name = "Flag" })
	end
	put("GreatTree", at(0, 3, -112), props, 0.62)
	glow(at(0, 22, -100), rgb(255, 206, 110), 60, 3)
	for k = -1, 1, 2 do
		put("Bench", at(28 * k, 0, -66, 180))
		put("Brazier", at(8 * k, 0, -60))
		glow(at(8 * k, 7.6, -60), WARM, 24, 1.8)
		put("KnightStatue", at(16 * k, 0, -58, 180))
	end
	-- the lookout
	part(shell, V3(26, 1.4, 18), at(-64, 0.2, -104, 20), STONE2, { name = "Lookout" })
	put("Bell", at(-64, 1, -106, 20), props, 0.7)
	glow(at(-64, 8, -100), COOL, 28, 2)
end

-- twelve beds in a ring under the tree, feet towards the trunk. Runs on its own once the ground exists
function H.beds(list)
	local hall = workspace.Hall
	local old = hall:FindFirstChild("Beds")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "Beds"
	local D = require(RS.Shared.Data)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.Terrain }
	local tree = H.origin + V3(0, 0, -112)
	for i, q in list or D.Sleepers do
		local a = R(118 + (i - 1) * 304 / 11)
		local p = tree + V3(math.cos(a) * 33, 0, math.sin(a) * 33)
		local hit = workspace:Raycast(p + V3(0, 60, 0), V3(0, -120, 0), ray)
		p = V3(p.X, hit and hit.Position.Y or p.Y, p.Z)
		local c = CFrame.lookAt(p, V3(tree.X, p.Y, tree.Z))
		local mark = part(f, V3(1, 1, 1), c, STONE, { ghost = true, t = 1, noshadow = true, name = tostring(i) })
		part(f, V3(6.4, 2, 10.6), c * CF(0, -0.6, 0), STONE2, { name = "Step" })
		part(f, V3(5, 1.6, 9), c * CF(0, 1, 0), tone(STONE, 0.1), { name = "Bed" })
		part(f, V3(4.6, 0.3, 8.6), c * CF(0, 1.85, 0), rgb(212, 200, 180), { name = "Sheet" })
		part(f, V3(3.2, 0.7, 1.7), c * CF(0, 2.1, 3.3) * CFrame.Angles(R(-8), 0, 0), rgb(236, 230, 216), { name = "Pillow" })
		part(f, V3(5.4, 5.2, 0.9), c * CF(0, 2.4, 5), STONE2, { name = "Head" })
		part(f, V3(3.4, 1.2, 0.9), c * CF(0, 5.5, 5), STONE2, { name = "Head" })
		part(f, V3(1, 1, 0.2), c * CF(0, 4.1, 4.5) * CFrame.Angles(0, 0, R(45)), q.tint, { name = "Sign", mat = Enum.Material.Neon, ghost = true })
		part(mark, V3(4.7, 1.25, 5), c * CF(0, 2.35, -1.7), q.tint:Lerp(rgb(255, 255, 255), 0.12), { name = "Blanket", ghost = true })
		part(mark, V3(4.8, 0.5, 1), c * CF(0, 2.8, 0.7), q.tint:Lerp(rgb(255, 255, 255), 0.5), { name = "Fold", ghost = true })
		-- a lantern on every other bed's corner
		if i % 2 == 0 then
			part(f, V3(0.5, 4.4, 0.5), c * CF(4, 2, 4.4), DARK, { name = "Lamp" })
			local b = cup(f, c * CF(4, 4.1, 4.4), 1.1)
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = WARM, 20, 0.8
			l.Parent = b
		end
	end
	f.Parent = hall
	return f
end

-- the stair down the cliff, the quay and the ship
function H.dock()
	for i = 0, 40 do
		part(shell, V3(18, 4, 2.9), at(0, -2.4 - i * 1.15, 150 + i * 2.5), tone(if i % 2 == 0 then STONE else STONE2, 0.08), { name = "Stair" })
	end
	for i = 0, 5 do
		for k = -1, 1, 2 do
			local z = 156 + i * 18
			local y = -(z - 150) * 0.46
			part(shell, V3(2, 5, 2), at(10 * k, y + 1.5, z), STONE2, { name = "Post" })
			cup(props, at(10 * k, y + 4.1, z), 1.4)
			if i % 2 == 0 then
				glow(at(10 * k, y + 5, z), WARM, 26, 1.6)
			end
		end
	end
	for i = 0, 13 do
		part(shell, V3(30, 1, 3.6), at(0, -47.1, 252 + i * 3.9), tone(WOOD, 0.14), { name = "Plank" })
	end
	for i = 0, 3 do
		for k = -1, 1, 2 do
			part(shell, V3(1.8, 16, 1.8), at(14 * k, -50, 254 + i * 15), WOOD2, { name = "Pile" })
		end
	end
	-- the ship: hull, deck, mast, sail
	local s = at(27, -47, 280)
	local function b(x, y, z, sx, sy, sz, col, o)
		return part(shell, V3(sx, sy, sz), s * CF(x, y, z), col, o or { name = "Ship" })
	end
	b(0, -5, 0, 18, 9, 52, WOOD2)
	b(0, -0.2, 0, 17, 0.8, 52, WOOD)
	for k = -1, 1, 2 do
		b(8.8 * k, 1.4, if k < 0 then 14 else 0, 1, 3, if k < 0 then 24 else 52, WOOD2)
	end
	b(0, 2.6, 23, 17, 5, 7, WOOD)
	b(0, 1.4, -26, 17, 3, 1, WOOD2)
	for k = -1, 1, 2 do
		part(shell, V3(9, 14, 9), s * CF(4.5 * k, -5, -30.4) * CFrame.Angles(0, R(if k > 0 then 0 else 0), 0) * CFrame.Angles(R(-90), 0, 0) * CF(0, 0, 0), WOOD2, { name = "Prow", wedge = true })
	end
	b(-10, 0.1, -6, 9, 0.5, 6, WOOD, { name = "Gangplank" })
	b(0, 20, 0, 1.6, 44, 1.6, WOOD, { name = "Mast" })
	b(0, 36, 0, 26, 1, 1, WOOD, { name = "Yard" })
	part(props, V3(24, 20, 0.5), s * CF(0, 25.6, -1) * CFrame.Angles(R(-5), 0, 0), rgb(214, 204, 184), { name = "Sail", ghost = true })
	part(props, V3(8, 8, 0.6), s * CF(0, 26, -1.2) * CFrame.Angles(R(-5), 0, R(45)), TEAL, { name = "Crest", ghost = true })
	cup(shell, s * CF(0, 6.5, 26), 1.4)
	glow(s * CF(0, 8, 24), WARM, 36, 2.4)
	for i = 0, 4 do
		part(props, V3(2.8, 2.8, 2.8), at(-11 + (i % 2) * 3.2, -45.2 + (i // 4) * 2.8, 288 + (i // 2) * 3.2, i * 11), tone(WOOD, 0.2), { name = "Crate" })
	end
end

-- the test zone has a builder of its own
function H.proving()
	return require(script.Parent.TestGen).build()
end

-- a tall rock in the sea: cliffs with ledges, stacks around it
function H.land()
	local T = workspace.Terrain
	local o = H.origin
	local M = Enum.Material
	local n = math.noise
	local function height(x, z)
		local dz = z - 40
		local a = math.atan2(dz, x)
		local r = math.sqrt((x / 0.86) ^ 2 + (dz / 1.16) ^ 2)
		local edge = 168 + 16 * n(math.cos(a) * 1.7, math.sin(a) * 1.7, 4.2) + 7 * n(math.cos(a) * 6, math.sin(a) * 6, 9)
		local d = edge - r
		local h
		if d > 0 then
			h = -2.2 + 2.6 * math.max(0, n(x / 26, z / 26, 3)) * math.clamp((14 - d) / 10, 0, 1)
			if math.abs(x) < 34 and math.abs(z) < 54 then
				h = -4
			elseif x > 30 and x < 80 and z > 10 and z < 58 or x < -30 and x > -80 and z > -48 and z < 8 then
				h = -4
			elseif math.abs(x) < 9 and z > 0 and z < 152 or (x + 31) ^ 2 + (z - 78) ^ 2 < 20 ^ 2 then
				h = -2.2
			elseif z < -56 then -- the garden mound under the tree
				h += 6 * math.exp(-(x * x + (z + 112) ^ 2) / 700)
			end
		else
			local k = -d
			local step = k + 5 * n(x / 18, z / 18, 6)
			h = -1 - step * 2.1
			h = math.floor(h / 13) * 13 + math.clamp((h % 13) * 3, 0, 13) - 13 + 12
			h = math.min(h, -1 - k * 0.9)
		end
		if math.abs(x) < 17 and z > 148 then
			local road = -3.4 - (z - 148) * 0.47
			h = if z < 256 then road else math.min(h, road - (z - 256))
		end
		for _, s in { { -270, -108, 34, -4 }, { 297, 18, 38, 14 }, { 252, 306, 30, -14 }, { -306, 270, 42, 10 }, { 108, -306, 32, -10 }, { -144, -342, 40, 20 }, { 410, -216, 44, 34 }, { 130, 420, 30, -20 }, { -120, 400, 24, -30 } } do
			local q = math.sqrt((x - s[1]) ^ 2 + (z - s[2]) ^ 2) + 9 * n(x / 14, z / 14, s[3])
			if q < s[3] * 1.8 then
				h = math.max(h, s[4] - math.max(0, q - s[3] * 0.55) * 3.4)
			end
		end
		return h
	end
	local Y0, Y1 = -84, 44 -- relative to the floor
	local base = V3(math.round(o.X / 4) * 4, math.round(o.Y / 4) * 4, math.round(o.Z / 4) * 4)
	local ny = (Y1 - Y0) / 4
	T:FillBlock(CF(base.X, base.Y - 60, base.Z), V3(1500, 260, 1500), M.Air)
	for i = -4, 4 do -- open water first, so the rocks stand in it
		for k = -4, 4 do
			T:FillBlock(CF(base + V3(i * 640, -62, 20 + k * 720)), V3(640, 12, 720), M.Water)
		end
	end
	for bx = -6, 5 do
		for bz = -6, 5 do
			local X0, Z0 = bx * 80, bz * 80 - 20
			local mats, occ = {}, {}
			for i = 1, 20 do
				mats[i], occ[i] = {}, {}
				local cols, sl = {}, {}
				for k = 1, 20 do
					local x, z = X0 + i * 4 - 2, Z0 + k * 4 - 2
					cols[k] = height(x, z)
					sl[k] = math.abs(height(x + 3, z) - cols[k]) + math.abs(height(x, z + 3) - cols[k])
				end
				for j = 1, ny do
					mats[i][j], occ[i][j] = {}, {}
					local y = Y0 + j * 4 - 2
					for k = 1, 20 do
						local f = math.clamp((cols[k] - y) / 4 + 0.5, 0, 1)
						local m = M.Air
						if f > 0 then
							local steep = sl[k] > 4.5
							m = if steep or y < cols[k] - 7 then (if n((X0 + i * 4) / 40, y / 15, (Z0 + k * 4) / 40) > 0.1 then M.Slate else M.Rock) elseif y < -46 then M.Sand elseif n(i / 6 + bx * 3.3, k / 6 + bz * 3.3, 2) > 0.05 then M.LeafyGrass else M.Grass
						elseif y < -54 then
							m, f = M.Water, 1
						end
						mats[i][j][k], occ[i][j][k] = m, f
					end
				end
			end
			local a = base + V3(X0, Y0, Z0)
			T:WriteVoxels(Region3.new(a, a + V3(80, ny * 4, 80)), 4, mats, occ)
			task.wait()
		end
	end
	-- open water out to the haze
	for i = -4, 4 do
		for k = -4, 4 do
		end
	end
	H.height = height
	local sea = workspace.World:FindFirstChild("OuterSea")
	for i = -3, 3 do
		for k = -3, 3 do
			-- never over the island, whose lowlands a slab of sea would drown
			if (math.abs(i) > 1 or math.abs(k) > 1) and base.Z + k * 2048 > 3000 then
				local p = sea:Clone()
				p.Size, p.CFrame = V3(2048, 4, 2048), CF(base + V3(i * 2048 * 0.98, -59.4, k * 2048))
				p.Parent = root
			end
		end
	end
end

------------------------------------------------------------------- the great round hall (built when the server starts, in place of the old nave)
-- twelve sides, 112 across. One thing to do on each side, its name over it, and every one of them in sight of the table.
-- sides are counted by compass: 0 north (the altar and the garden), 90 east (the oaths), 180 south (the yard), 270 west (the armoury)
local RAD, WALL = 56, 34
local FACE = 2 * RAD * math.tan(math.rad(15))
local function pol(a, r, y) -- a place by compass and distance, looking back at the table
	return CF(H.origin + V3(math.sin(R(a)) * r, y or 0, -math.cos(R(a)) * r)) * CFrame.Angles(0, R(180 - a), 0)
end
-- the inside is laid by its own book, stone by stone. What follows here is only what the yard and the garden see
function H.rotunda()
	require(script.Parent.HallRound)(root, SS_KIT, RACKS, showWeapon)
	local COOLG, WARMG = rgb(110, 226, 214), rgb(255, 206, 130)
	local CORNER = RAD / math.cos(R(15))
	for i = 0, 11 do
		if i ~= 10 then
			pinnacle(pol(i * 30 + 15, CORNER + 2, WALL - 3), 3.4, if i == 9 then 5 else 11)
		end
		part(shell, V3(5, if i == 10 then 22 elseif i == 9 then WALL - 4 else WALL + 4, 5), pol(i * 30 + 15, CORNER + 3.6, if i == 10 then 9 else WALL / 2 - 2), STONE2, { name = "Buttress", mat = Enum.Material.Limestone })
		pinnacle(pol(i * 30 + 15, 16, 63), 1.6, 6)
	end
	-- outside: a front with a rose window for the yard to look at
	local f = at(0, 0, 60.4)
	part(shell, V3(28, 20, 4), f * CF(0, 34, 0), STONE2, { name = "Front" })
	for k = -1, 1, 2 do
		part(shell, V3(5, 48, 6), f * CF(12.6 * k, 20, 0.6), STONE2, { name = "Buttress" })
		part(shell, V3(6.4, 1.4, 7.4), f * CF(12.6 * k, 23, 0.6), STONE, { name = "Course" })
		pinnacle(f * CF(12.6 * k, 44, 0.6), 4, 12)
		part(shell, V3(4, 15, 14), f * CF(7 * k, 51.4, 0) * CFrame.Angles(0, R(-90 * k), 0), STONE2, { wedge = true, name = "Gable" })
		part(shell, V3(1.8, 14, 3.6), f * CF(5 * k, 21.4, 2) * CFrame.Angles(0, 0, R(45 * k)), STONE, { name = "Hood" })
	end
	local r = f * CF(0, 37, 2.4)
	for i, d in { { 17, STONE }, { 15, DARK } } do
		local p = part(shell, V3(1.2 + i * 0.2, d[1], d[1]), r * CFrame.Angles(0, R(90), 0), d[2], { name = "Rose", ghost = true })
		p.Shape = Enum.PartType.Cylinder
	end
	for i = 0, 11 do
		local q = r * CFrame.Angles(0, 0, R(i * 30))
		local col = if i % 2 == 0 then COOLG else WARMG
		local g = part(shell, V3(0.5, 2.7, 2.7), q * CF(0, 5.4, 0.7) * CFrame.Angles(0, R(90), 0), col, { name = "Glass", mat = Enum.Material.Neon, ghost = true })
		g.Shape = Enum.PartType.Cylinder
		part(shell, V3(1, 2.4, 0.5), q * CF(0, 2.7, 0.7), col:Lerp(rgb(255, 255, 255), 0.25), { name = "Glass", mat = Enum.Material.Neon, ghost = true })
	end
	glow(r * CF(0, 0, 9), rgb(132, 146, 186), 36, 2)
	-- the bell tower, on the seaward corner: the tallest thing on the rock, and the bell in it does not ring
	local t = at(84, -4, -58)
	local y, ww = tower(t, 22, 4, 25, nil, { glass = WARMG })
	for q = 0, 3 do
		local g = t * CFrame.Angles(0, R(q * 90), 0)
		part(shell, V3(4, 26, 4), g * CF(ww / 2 - 1.4, y + 13, ww / 2 - 1.4), STONE, { name = "Post" })
		part(shell, V3(ww, 3, 2), g * CF(0, y + 25, ww / 2 - 1), STONE2, { name = "Lintel" })
		pinnacle(g * CF(ww / 2, y + 25, ww / 2), 3, 9)
	end
	part(shell, V3(ww - 2, 1.5, ww - 2), t * CF(0, y + 26, 0), DARK, { name = "Loft" })
	spire(t * CF(0, y + 27, 0), ww + 1, 52, rgb(40, 58, 72))
	put("Bell", t * CF(0, y + 0.4, 0), props, 0.62).Name = "GreatBell"
	glow(t * CF(0, y + 10, 0), COOL, 60, 5)
	-- steps out into the garden
	for _, a in { 30, 330 } do
		for i = 0, 3 do
			part(shell, V3(12, 0.7, 4), pol(a, 61 + i * 4.3, -0.25), tone(STONE2, 0.16), { name = "Flag" })
		end
	end
	for k = -1, 1, 2 do
		put("Brazier", at(24 * k, 0, -68))
		glow(at(24 * k, 7.6, -68), WARM, 24, 1.8)
	end
end
-- clears the ground of the old nave and its wings, then raises the round hall there
function H.renew(hall)
	SS_KIT = script.Parent.HallKit
	rng = Random.new(11)
	root, shell, props, lights = hall, hall.Shell, hall.Props, hall.Lights
	for _, f in { shell, props, lights } do
		for _, m in f:GetChildren() do
			local cf
			if m:IsA("BasePart") then
				cf = m.CFrame
			else
				cf = m:GetPivot()
			end
			local q = cf.Position - H.origin
			local x, z = math.abs(q.X), q.Z
			local n = m.Name
			local old = x < 86 and z > -62 and z < 53.5 -- the nave, the wings, the towers against them
			old = old or x < 31 and z >= 53.5 and z < 57 and q.Y > -1.2 and f ~= props
			old = old or x < 14 and z >= 53 and z < 60 and (q.Y > 9 or n == "Buttress" or n == "Course")
			old = old or f == shell and z >= 50 and z < 60 and x > 30 and x < 84 -- the back wall of the old armoury, the foot of the old bell tower
			old = old or f == shell and z >= 50 and z < 74 and q.X > 33 and q.X < 52 and n ~= "Lane" and n ~= "Flag" -- the stair tower beside it
			if old then
				m:Destroy()
			end
		end
	end
	H.rotunda()
end

function H.build(what)
	SS_KIT = script.Parent.HallKit
	rng = Random.new(7)
	local was = workspace:FindFirstChild("Hall")
	if was then
		was:Destroy()
	end
	root = Instance.new("Folder")
	root.Name = "Hall"
	local function f(n)
		local x = Instance.new("Folder")
		x.Name = n
		x.Parent = root
		return x
	end
	shell, props, lights = f("Shell"), f("Props"), f("Lights")
	H.shell()
	H.dress()
	H.yard()
	H.wings()
	H.grounds()
	H.castle()
	H.terrace()
	H.dock()
	root.Parent = workspace
	if what ~= "noland" then
		H.land()
	end
	workspace.Terrain:ReplaceMaterial(Region3.new(H.origin + V3(-8, -8, 56), H.origin + V3(8, 4, 148)), 4, Enum.Material.Grass, Enum.Material.LeafyGrass) -- only Grass grows blades
	H.beds()
	return root
end
return H
