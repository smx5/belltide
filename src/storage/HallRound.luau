-- The inside of the Hall of Oaths: a round chapel that the storm has got into. One light owns the room. It burns where the
-- clapper of the Great Bell fell through the table, and nobody has moved it since. Everything else is seen by that light,
-- or by the few candles of whoever has made a corner their own.
-- Built from cut stone, not flat plastic: every wall is laid block by block, every arch is a ring of stones.
local RS = game:GetService("ReplicatedStorage")
local M = Enum.Material
local rgb, V3, CF, R, A = Color3.fromRGB, Vector3.new, CFrame.new, math.rad, CFrame.Angles
local O = V3(0, 60, 5200)
local RAD, WALL = 56, 34 -- from the middle to a wall, and how high the walls stand
local FACE = 2 * RAD * math.tan(R(15))
local STONE, COLD, DARK, SLAB = rgb(116, 111, 102), rgb(92, 94, 98), rgb(56, 58, 64), rgb(98, 94, 88)
local MOSS, WOOD, OAK, IRON = rgb(70, 82, 54), rgb(74, 52, 38), rgb(104, 76, 52), rgb(48, 48, 54)
local BRONZE, GOLD, BONE, WAX = rgb(108, 80, 46), rgb(150, 114, 60), rgb(214, 202, 176), rgb(226, 214, 186)
local BLUE, RED, GREEN = rgb(40, 52, 84), rgb(98, 32, 34), rgb(44, 66, 52)
local FLAME, EMBER, MOON = rgb(255, 178, 88), rgb(255, 122, 52), rgb(150, 182, 255)

return function(hall, kit, racks, showWeapon)
	local rng = Random.new(41)
	local shell, props, lights = hall.Shell, hall.Props, hall.Lights
	local function rnd(a, b)
		return a + (b - a) * rng:NextNumber()
	end
	local function tone(c, k)
		local j = 1 + (rng:NextNumber() - 0.5) * k
		return Color3.new(math.clamp(c.R * j, 0, 1), math.clamp(c.G * j, 0, 1), math.clamp(c.B * j, 0, 1))
	end
	local function at(x, y, z, yaw)
		return CF(O + V3(x, y, z)) * A(0, R(yaw or 0), 0)
	end
	-- a place by compass and distance. 0 is north, 90 east. It looks back at the table, so +z is away from it
	local function pol(a, r, y)
		return CF(O + V3(math.sin(R(a)) * r, y or 0, -math.cos(R(a)) * r)) * A(0, R(180 - a), 0)
	end
	local function box(size, cf, color, mat, o)
		o = o or {}
		local p = Instance.new(if o.wedge then "WedgePart" else "Part")
		p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, 0, 0
		if o.round then
			p.Shape = o.round
		end
		p.Size, p.CFrame, p.Color, p.Material = size, cf, color, mat or M.Limestone
		p.CanCollide, p.CanQuery = not o.ghost, not o.ghost
		p.CastShadow = not o.noshadow and (not o.ghost or math.max(size.X, size.Y, size.Z) > 1.3) -- crumbs and candle stubs do not need shadows of their own
		p.Transparency = o.t or 0
		p.Name = o.name or "Part"
		p.Parent = o.into or props
		return p
	end
	local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
	local function post(r, h, cf, color, mat, o) -- an upright drum standing on cf
		o = table.clone(o or {})
		o.round = CYL
		return box(V3(h, r * 2, r * 2), cf * CF(0, h / 2, 0) * A(0, 0, R(90)), color, mat, o)
	end
	local function beam(a, b, w, color, mat, o) -- a bar from one point to another
		return box(V3(w, w, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color, mat, o)
	end
	local function lamp(cf, color, range, bright, shadows)
		local p = box(V3(0.2, 0.2, 0.2), cf, color, M.SmoothPlastic, { ghost = true, t = 1, noshadow = true, name = "Glow", into = lights })
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = color, range, bright, shadows == true
		l.Parent = p
		return l
	end
	local function spot(from, to, color, range, bright, angle, shadows)
		local p = box(V3(0.2, 0.2, 0.2), CFrame.lookAt(from, to), color, M.SmoothPlastic, { ghost = true, t = 1, noshadow = true, name = "Beam", into = lights })
		local l = Instance.new("SpotLight")
		l.Face, l.Color, l.Range, l.Brightness, l.Angle, l.Shadows = Enum.NormalId.Front, color, range, bright, angle, shadows == true
		l.Parent = p
		return l
	end
	local function fire(cf, size, tint)
		local p = box(V3(size * 0.5, 0.4, size * 0.5), cf, FLAME, M.SmoothPlastic, { ghost = true, t = 1, noshadow = true, name = "Flame" })
		p:SetAttribute("Size", size)
		if tint then
			p:SetAttribute("Tint", tint)
		end
		p:AddTag("Fire")
		return p
	end
	-- a huddle of candles, some burnt out, melted into each other
	local function candles(cf, n, spread, lit)
		for i = 1, n do
			local a, d = rng:NextNumber() * 6.28, math.sqrt(rng:NextNumber()) * spread
			local h, r = rnd(0.35, 1.3), rnd(0.13, 0.24)
			local c = cf * CF(math.cos(a) * d, 0, math.sin(a) * d)
			post(r, h, c, tone(WAX, 0.12), M.SmoothPlastic, { ghost = true, name = "Candle" })
			if i <= (lit or math.ceil(n * 0.6)) then
				box(V3(0.13, 0.34, 0.13), c * CF(0, h + 0.2, 0), rgb(255, 214, 140), M.Neon, { ghost = true, noshadow = true, name = "Wick" })
			end
		end
		post(spread * 0.8, 0.1, cf, tone(WAX, 0.1), M.SmoothPlastic, { ghost = true, name = "Wax" })
	end
	local function rubble(cf, n, spread, big, moss)
		for _ = 1, n do
			local a, d = rng:NextNumber() * 6.28, math.sqrt(rng:NextNumber()) * spread
			local s = rnd(0.3, 1) ^ 2 * big
			box(V3(s * rnd(0.8, 1.5), s * rnd(0.5, 0.9), s * rnd(0.7, 1.2)), cf * CF(math.cos(a) * d, s * 0.22, math.sin(a) * d) * A(rnd(-0.5, 0.5), rnd(0, 6), rnd(-0.5, 0.5)), if moss and rng:NextNumber() < 0.3 then tone(MOSS, 0.2) else tone(STONE, 0.24), M.Limestone, { ghost = s < 1.2, name = "Rubble" })
		end
	end
	local function ivy(cf, w, h, n) -- leaves that hang down a wall face
		for _ = 1, n do
			local x = rnd(-w / 2, w / 2)
			local l = h * rnd(0.25, 1) * (1 - math.abs(x / w) * 0.8)
			for k = 0, math.floor(l / 1.4) do
				box(V3(rnd(0.7, 1.5), rnd(0.7, 1.5), 0.24), cf * CF(x + rnd(-0.5, 0.5), -k * 1.4, -rnd(0.1, 0.4)) * A(rnd(-0.3, 0.3), rnd(-0.4, 0.4), rnd(0, 3)), tone(MOSS, 0.4), M.LeafyGrass, { ghost = true, noshadow = true, name = "Ivy" })
			end
		end
	end
	local function flag(cf, w, l, color, crest) -- old cloth: strips of different length, so the hem is torn
		beam(cf * V3(-w / 2 - 0.6, 0.2, 0), cf * V3(w / 2 + 0.6, 0.2, 0), 0.35, WOOD, M.Wood, { ghost = true, name = "Rod" })
		local n = math.max(3, math.floor(w / 0.8))
		for i = 1, n do
			local len = l * rnd(0.72, 1) * (if i == 1 or i == n then 0.9 else 1)
			box(V3(w / n + 0.02, len, 0.12), cf * CF((i - 0.5) * w / n - w / 2, -len / 2, math.sin(i * 1.7) * 0.12), tone(color, 0.14), M.Fabric, { ghost = true, name = "Cloth" })
		end
		if crest then -- a small bell, sewn on
			local c = cf * CF(0, -l * 0.34, -0.24)
			box(V3(w * 0.3, w * 0.34, 0.08), c, crest, M.Fabric, { ghost = true, name = "Crest" })
			box(V3(w * 0.46, w * 0.09, 0.08), c * CF(0, -w * 0.2, 0), crest, M.Fabric, { ghost = true, name = "Crest" })
			box(V3(w * 0.09, w * 0.12, 0.08), c * CF(0, -w * 0.31, 0), crest, M.Fabric, { ghost = true, name = "Crest" })
		end
	end
	local function crate(cf, s, color)
		box(V3(s, s, s), cf * CF(0, s / 2, 0), tone(color or OAK, 0.16), M.WoodPlanks, { name = "Crate" })
		for k = -1, 1, 2 do
			box(V3(s + 0.12, s * 0.14, s + 0.12), cf * CF(0, s / 2 + k * s * 0.43, 0), tone(WOOD, 0.12), M.Wood, { ghost = true, name = "Crate" })
		end
	end
	local function barrel(cf, r, h)
		post(r, h, cf, tone(OAK, 0.14), M.WoodPlanks, { name = "Barrel" })
		for _, y in { 0.16, 0.84 } do
			post(r + 0.09, h * 0.08, cf * CF(0, h * y - h * 0.04, 0), IRON, M.Metal, { ghost = true, name = "Hoop" })
		end
	end
	local function chair(cf, cloth)
		box(V3(2.6, 0.4, 2.4), cf * CF(0, 2.1, 0), tone(OAK, 0.1), M.Wood, { name = "Chair" })
		box(V3(2.2, 0.24, 2), cf * CF(0, 2.38, -0.05), cloth or RED, M.Fabric, { ghost = true, name = "Chair" })
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				box(V3(0.34, if z > 0 then 6.6 else 2, 0.34), cf * CF(1.1 * x, if z > 0 then 3.3 else 1, 1.02 * z), tone(WOOD, 0.1), M.Wood, { ghost = true, name = "Chair" })
			end
			box(V3(0.3, 0.3, 2.2), cf * CF(1.1 * x, 3.5, 0), tone(WOOD, 0.1), M.Wood, { ghost = true, name = "Chair" })
			box(V3(0.3, 1.4, 0.3), cf * CF(1.1 * x, 2.9, -0.95), tone(WOOD, 0.1), M.Wood, { ghost = true, name = "Chair" })
			post(0.26, 0.6, cf * CF(1.1 * x, 6.6, 1.02), BRONZE, M.Metal, { ghost = true, name = "Chair" })
		end
		box(V3(1.9, 3.2, 0.24), cf * CF(0, 4.5, 1.04), cloth or RED, M.Fabric, { ghost = true, name = "Chair" })
		box(V3(2.4, 0.5, 0.36), cf * CF(0, 6.3, 1.04), tone(WOOD, 0.1), M.Wood, { ghost = true, name = "Chair" })
	end
	-- a bell-ringer in stone, hood down, holding up the bell that called everyone home. h is how tall
	local function ringer(cf, h, side)
		local k = h / 14
		local function s(size, c, color, o)
			o = o or {}
			o.name = "Statue"
			return box(size * k, cf * CF(c.Position * k) * c.Rotation, tone(color or COLD, 0.08), M.Limestone, o)
		end
		s(V3(6, 1.2, 6), CF(0, 0.6, 0)) s(V3(5, 2.4, 5), CF(0, 2.4, 0), STONE) s(V3(5.6, 0.6, 5.6), CF(0, 3.8, 0))
		s(V3(3.8, 3.4, 3), CF(0, 5.7, 0)) s(V3(3.3, 3.2, 2.6), CF(0, 8.6, 0)) s(V3(4.2, 1.2, 2.7), CF(0, 10.3, 0))
		for i = -1, 1 do -- folds of the robe
			s(V3(0.5, 6, 0.4), CF(i * 1.1, 7, -1.55), COLD, { ghost = true })
		end
		s(V3(2, 2, 2), CF(0, 11.9, -0.1)) s(V3(2.7, 2.6, 1.4), CF(0, 12, 0.6), COLD, { ghost = true }) s(V3(2.7, 0.5, 2.4), CF(0, 13.3, 0), COLD, { ghost = true })
		s(V3(1.1, 4, 1.2), CF(-2.4 * side, 8.6, -0.2) * A(R(10), 0, R(-6 * side)))
		s(V3(1.1, 3, 1.2), CF(2.5 * side, 10.8, -0.7) * A(R(-52), 0, R(10 * side)))
		s(V3(1, 2.8, 1), CF(2.8 * side, 12.8, -2) * A(R(-14), 0, 0))
		local b = CF(2.8 * side, 14.6, -2.3)
		s(V3(0.3, 1, 0.3), b * CF(0, 0.6, 0), BRONZE) s(V3(1, 1, 1), b * CF(0, -0.4, 0), BRONZE) s(V3(1.5, 0.6, 1.5), b * CF(0, -1.1, 0), BRONZE)
	end

	---------------------------------------------------------------- walls
	-- one side of the room, laid in courses. gap: half the width of its archway. spring: where the arch begins to turn.
	-- worn(x): how high the wall still stands there, for the sides the storm has taken down
	local function wall(a, o)
		o = o or {}
		local cf = pol(a, RAD)
		local g, spring = o.gap, o.spring or 12
		local w = FACE / 2 + 1
		local function open(y) -- half the opening at this height
			if not g or y > spring + g then
				return 0
			end
			return if y <= spring then g else math.sqrt(math.max(0, g * g - (y - spring) ^ 2))
		end
		local y = 0
		local row = 0
		while y < WALL - 0.1 do
			local h = math.min(WALL - y, rnd(2.5, 3.5))
			if WALL - y - h < 1.2 then
				h = WALL - y
			end
			local x = -w - rnd(0, 2.4)
			local clear = math.max(open(y), open(y + h * 0.5))
			while x < w do
				local x1 = x + rnd(3.4, 6.6)
				local l, r = math.max(x, -w), math.min(x1, w)
				local pieces = { { l, r } }
				if clear > 0 then
					pieces = { { l, math.min(r, -clear) }, { math.max(l, clear), r } }
				end
				for _, q in pieces do
					local len = q[2] - q[1]
					local mid = (q[1] + q[2]) / 2
					if len > 0.25 and not (o.worn and y + h * 0.5 > o.worn(mid)) then
						local low = y < 3
						local d = 3 + (if low then 0.5 else 0) + rnd(0, 0.34)
						box(V3(len, h, d), cf * CF(mid, y + h / 2, 3 - d / 2), if o.damp and rng:NextNumber() < 0.22 then tone(MOSS:Lerp(STONE, 0.45), 0.2) else tone(if low then COLD else STONE, 0.2), M.Limestone, { into = shell, name = "Wall" })
					end
				end
				x = x1
			end
			y += h
			row += 1
		end
		if g then -- the ring of stones over the opening, and the posts that carry it
			local n = math.max(7, math.floor(g * 1.6)) + (if math.floor(g * 1.6) % 2 == 0 then 1 else 0)
			for i = 0, n - 1 do
				local t = math.pi * (i + 0.5) / n
				local c = CF(math.cos(t) * (g + 0.7), spring + math.sin(t) * (g + 0.7), 1.1) * A(0, 0, t)
				if not (o.worn and c.Position.Y > o.worn(c.Position.X) + 2) then
					box(V3(if i == (n - 1) / 2 then 2.9 else 2.1, math.pi * (g + 0.7) / n + 0.12, 4.9 + rnd(0, 0.3)), cf * c, tone(rgb(134, 127, 114), 0.12), M.Limestone, { into = shell, name = "Arch" })
				end
			end
			for k = -1, 1, 2 do
				local p = cf * CF((g + 0.5) * k, 0, 0)
				box(V3(2.6, 1.4, 5.2), p * CF(0, 0.7, 1), tone(COLD, 0.1), M.Limestone, { into = shell, name = "Jamb" })
				local z = 1.4
				while z < spring - 1.2 do
					local h = math.min(spring - 1.2 - z, rnd(2, 2.9))
					box(V3(1.9 + rnd(0, 0.24), h, 4.6), p * CF(0, z + h / 2, 1), tone(rgb(128, 121, 110), 0.14), M.Limestone, { into = shell, name = "Jamb" })
					z += h
				end
				box(V3(2.8, 1.2, 5.4), p * CF(0, spring - 0.6, 1), tone(STONE, 0.1), M.Limestone, { into = shell, name = "Impost" })
			end
		end
		return cf
	end
	-- the storm came in from the north-west
	local function torn(base, amp, seed)
		return function(x)
			return base + amp * math.noise(x * 0.16 + seed, seed) * 2 + 1.6 * math.noise(x * 0.9, seed * 3)
		end
	end
	wall(0, { gap = 7.5, spring = 14 })
	wall(30, { gap = 4, spring = 7.6 })
	wall(60)
	wall(90, { gap = 10, spring = 9 })
	wall(120)
	wall(150)
	wall(180, { gap = 7, spring = 11 })
	wall(210)
	wall(240, { damp = true, worn = function(x) return 24 + 10 * math.clamp(-x / 15, -1, 1) + 3 * math.noise(x * 0.3, 2) end })
	wall(270, { gap = 10, spring = 9 })
	wall(300, { damp = true, worn = torn(14, 6, 3.3) })
	wall(330, { gap = 6.4, spring = 10, damp = true, worn = function(x) return 21 + x * 0.55 + 3 * math.noise(x * 0.4, 7) end })

	---------------------------------------------------------------- columns, the gallery, the broken dome
	local CORNER = RAD / math.cos(R(15))
	local BROKEN = { [9] = 15, [10] = 23 } -- which columns came down, and how much still stands
	local TOP, EYE = 60, 14
	local ROWS = { { CORNER + 0.4, WALL }, { 49, 45 }, { 37, 53.4 }, { 25, 58.4 }, { EYE, TOP } }
	for i = 0, 11 do
		local cf = pol(i * 30 + 15, CORNER - 1.9)
		local high = BROKEN[i] or 31
		box(V3(6.6, 1.2, 6.6), cf * CF(0, 0.6, 0), tone(COLD, 0.1), M.Limestone, { into = shell, name = "Base" })
		post(2.9, 0.9, cf * CF(0, 1.2, 0), tone(STONE, 0.1), M.Limestone, { into = shell, name = "Base" })
		local y = 2.1
		while y < high do -- drums, not one smooth pipe
			local h = math.min(high - y, rnd(3.6, 5))
			post(2.1 + rnd(-0.05, 0.05), h, cf * CF(rnd(-0.04, 0.04), y, 0), tone(STONE, 0.16), M.Limestone, { into = shell, name = "Column" })
			y += h
		end
		for k = 0, 3 do
			post(0.55, high - 2.1 - rnd(0, if BROKEN[i] then 5 else 0), cf * A(0, R(45 + 90 * k), 0) * CF(0, 2.1, -2.2), tone(COLD, 0.1), M.Limestone, { into = shell, ghost = true, name = "Shaft" })
		end
		if not BROKEN[i] then
			post(2.6, 0.8, cf * CF(0, 30, 0), tone(STONE, 0.1), M.Limestone, { into = shell, name = "Capital" })
			post(3.1, 1.1, cf * CF(0, 30.8, 0), tone(STONE, 0.1), M.Limestone, { into = shell, name = "Capital" })
			box(V3(7, 1.5, 7), cf * CF(0, 32.6, 0), tone(COLD, 0.08), M.Limestone, { into = shell, name = "Capital" })
		end
		for n = 1, #ROWS - 1 do
			local p, q = ROWS[n], ROWS[n + 1]
			local from, to = pol(i * 30 + 15, p[1] - 1.6, p[2]).Position, pol(i * 30 + 15, q[1] - 0.6, q[2]).Position
			if not BROKEN[i] then
				box(V3(2, 2.6, (to - from).Magnitude + 1), CFrame.lookAt((from + to) / 2, to), tone(STONE, 0.12), M.Limestone, { into = shell, ghost = true, name = "Rib" })
			end
			local gone = (i == 10 or i == 11) and n < 4 or i == 9 and n < 3 or i == 0 and n == 3
			if not gone then
				local r0, r1 = p[1] * math.cos(R(15)), q[1] * math.cos(R(15))
				local a0, a1 = pol(i * 30, r0 + 0.8, p[2] + 0.6).Position, pol(i * 30, r1 + 0.8, q[2] + 0.6).Position
				local m = CFrame.lookAt((a0 + a1) / 2, a1)
				local len, wide = (a1 - a0).Magnitude, 2 * r0 * math.tan(R(15))
				for s = 0, 2 do -- three courses to a panel
					box(V3(wide + 1.6, 1.1 + rnd(0, 0.3), len / 3 + 0.4), m * CF(0, 0, (s - 1) * len / 3), tone(DARK, 0.2), M.Limestone, { into = shell, name = "Dome" })
				end
				box(V3(wide + 2.4, 0.9, len + 1.6), m * CF(0, 1.5, 0), tone(DARK, 0.1), M.RoofShingles, { into = shell, name = "Roof" })
			end
		end
		box(V3(2 * EYE * math.tan(R(15)) + 1.6, 3, 2.4), pol(i * 30, EYE * math.cos(R(15)), TOP + 0.4), tone(COLD, 0.1), M.Limestone, { into = shell, ghost = true, name = "Eye" })
		-- a walk along the wall, above the arches
		if i ~= 10 and i ~= 11 then
			local g = pol(i * 30, RAD - 2, 22.6)
			local w = FACE - 5.4
			box(V3(w + 2, 1, 4.6), g, tone(COLD, 0.1), M.Limestone, { into = shell, ghost = true, name = "Gallery" })
			for k = -3, 3 do
				box(V3(0.9, 1.9, 2.6), g * CF(k * w / 6.4, -1.3, 0.9), tone(STONE, 0.12), M.Limestone, { into = shell, ghost = true, name = "Corbel" })
			end
			local n = 11
			for k = 0, n do
				if rng:NextNumber() > 0.1 then
					post(0.24, 2.3, g * CF(k * w / n - w / 2, 0.5, -1.8), tone(STONE, 0.14), M.Limestone, { into = shell, ghost = true, name = "Baluster" })
				end
			end
			box(V3(w + 0.8, 0.5, 0.9), g * CF(0, 3, -1.8), tone(STONE, 0.1), M.Limestone, { into = shell, ghost = true, name = "Rail" })
		end
	end
	-- what fell: drums of the broken columns, and the stones of the dome
	for _, q in { { 322, 44, 74 }, { 330, 33, 20 }, { 316, 47, 130 }, { 284, 45, 100 } } do
		local c = pol(q[1], q[2], 1.9)
		box(V3(rnd(3.6, 5), 4.1, 4.1), c * A(0, R(q[3]), 0), tone(STONE, 0.14), M.Limestone, { into = shell, round = CYL, name = "Drum" })
	end
	rubble(pol(316, 48), 34, 9, 3.4, true)
	rubble(pol(300, 53), 26, 6, 3, true)
	rubble(pol(330, 40), 14, 7, 1.6, true)
	rubble(at(0, 0, 0), 26, 34, 0.9)
	ivy(pol(300, RAD - 0.4, 14), 26, 12, 13)
	ivy(pol(330, RAD - 0.4, 22), 24, 14, 8)
	ivy(pol(240, RAD - 0.4, 22), 22, 15, 9)

	---------------------------------------------------------------- the floor: flagstones worn into a dish, sunk and cracked
	local bed = box(V3(4, 128, 128), at(0, -2.5, 0) * A(0, 0, R(90)), rgb(58, 54, 50), M.Limestone, { into = shell, round = CYL, name = "Bed" })
	bed.CastShadow = false
	local r = 16
	local rings = { { 5.2, 16 }, { 6, 20 }, { 6.6, 26 }, { 7.2, 30 }, { 8, 36 }, { 9.4, 40 } }
	for ring, q in rings do
		local d, n = q[1], q[2]
		for i = 0, n - 1 do
			local a = (i + (ring % 2) * 0.5) * 360 / n
			local mid = r + d / 2
			local wide = 2 * math.pi * (mid + d * 0.45) / n
			local ruin = math.abs((-a % 360) - 315) < 36 and mid > 28 -- north-west, under the hole
			local sink = rnd(0, 0.1) + (if ruin then rnd(0, 0.16) else 0)
			for s = 0, 1 do -- each stone is two, split at its own place
				local cut = rnd(0.38, 0.62)
				local w = wide * (if s == 0 then cut else 1 - cut)
				local x = if s == 0 then -wide / 2 + w / 2 else wide / 2 - w / 2
				box(V3(w - 0.14, 0.5, d - 0.14 - rnd(0, 0.12)), at(0, -0.2 - sink * (if s == 0 then 1 else 0.4), 0, a) * CF(x, 0, -mid) * A(R(rnd(-0.7, 0.7)), R(rnd(-0.4, 0.4)), R(rnd(-0.7, 0.7))), if ruin and rng:NextNumber() < 0.34 then tone(MOSS:Lerp(SLAB, 0.4), 0.2) else tone(if ring % 2 == 0 then SLAB else COLD, 0.26), M.Limestone, { into = shell, name = "Slab" })
			end
		end
		r += d
	end
	-- two low steps up to the table
	for i, q in { { 15.8, 0.42 }, { 13.2, 0.84 } } do
		local n = 22 - i * 4
		for k = 0, n - 1 do
			local d = if i == 1 then 3.4 else 13.4
			local wide = 2 * math.pi * q[1] / n
			box(V3(wide - 0.1, 0.9, d), at(0, q[2] - 0.45, 0, (k + i * 0.4) * 360 / n) * CF(0, 0, -q[1] + d / 2), tone(if i == 1 then STONE else SLAB, 0.2), M.Limestone, { into = shell, name = "Step" })
		end
	end
	for k = 0, 23 do -- a bronze line let into the floor round the table. Some of it has been prised out
		if k % 7 ~= 3 and k ~= 12 then
			box(V3(3.2, 0.14, 0.5), at(0, 0.84, 0, k * 15) * CF(0, 0, -12.2), tone(BRONZE, 0.2), M.Metal, { ghost = true, name = "Inlay" })
		end
	end
	for k = 0, 8 do -- what is left of the carpet from the door
		if k ~= 5 then
			local w = 7 - (k % 3) * 0.5
			box(V3(w, 0.1, 3.5 + rnd(0, 0.8)), at(rnd(-0.3, 0.3), 0.1, 52 - k * 4.1, rnd(-2, 2)), tone(rgb(96, 26, 30), 0.2), M.Fabric, { ghost = true, noshadow = true, name = "Carpet" })
			for s = -1, 1, 2 do
				box(V3(0.3, 0.12, 3.4), at(s * (w / 2 - 0.5), 0.1, 52 - k * 4.1), tone(BRONZE, 0.2), M.Fabric, { ghost = true, noshadow = true, name = "Carpet" })
			end
		end
	end

	---------------------------------------------------------------- the table, the clapper that fell through it, and the fire that has burned there since
	local mid = at(0, 0.84, 0)
	post(3.2, 0.8, mid, tone(COLD, 0.1), M.Limestone, { name = "RoundTable" })
	post(2.4, 2, mid * CF(0, 0.6, 0), tone(STONE, 0.1), M.Limestone, { name = "RoundTable" })
	for k = 0, 6 do
		local c = mid * A(0, R(k * 360 / 7 + 9), 0) * CF(0, 0, -4.9)
		post(0.62, 2.4, c, tone(STONE, 0.14), M.Limestone, { name = "RoundTable" })
		box(V3(1.7, 0.4, 1.7), c * CF(0, 0.2, 0), tone(COLD, 0.1), M.Limestone, { name = "RoundTable" })
	end
	local GAP = { [4] = true, [5] = true } -- the piece that is missing faces the door
	for k = 0, 15 do
		local a = k * 22.5 + 78.75
		if not GAP[k] then
			local dip = if k == 3 or k == 6 then R(-5) else 0
			local c = mid * A(0, R(a), 0) * CF(0, 2.75, 0) * A(dip, 0, 0)
			box(V3(3.05, 0.85, 3.2), c * CF(0, 0, -5.9), tone(STONE, 0.16), M.Limestone, { name = "RoundTable" })
			box(V3(1.75, 0.8, 2.6), c * CF(0, 0.02, -3.2), tone(STONE, 0.16), M.Limestone, { name = "RoundTable" })
			box(V3(3.2, 0.36, 0.6), c * CF(0, 0.38, -7.3), tone(rgb(134, 127, 114), 0.1), M.Limestone, { ghost = true, name = "RoundTable" })
			box(V3(2.1, 0.08, 0.24), c * CF(0, 0.44, -4.9), BRONZE, M.Metal, { ghost = true, name = "RoundTable" })
		end
	end
	box(V3(3, 0.85, 3), at(2.6, 1.3, 9.6, 24) * A(R(24), 0, R(8)), tone(STONE, 0.1), M.Limestone, { name = "RoundTable" })
	box(V3(2.4, 0.8, 2.4), at(-1.4, 1.2, 8.2, -30) * A(R(-14), 0, R(12)), tone(STONE, 0.1), M.Limestone, { name = "RoundTable" })
	-- the wound: light in the cracks
	for k = 0, 8 do
		local a = k * 40 + 12
		box(V3(0.22, 0.12, rnd(2, 4.6)), mid * A(0, R(a + rnd(-6, 6)), 0) * CF(0, 3.2, -3) * A(0, R(rnd(-16, 16)), 0), rgb(255, 176, 74), M.Neon, { ghost = true, noshadow = true, name = "Wound" })
	end
	post(1.5, 0.3, mid * CF(0, 2.95, 0), rgb(255, 190, 96), M.Neon, { ghost = true, noshadow = true, name = "Wound" })
	-- the clapper, leaning where it came to rest
	local foot, head = mid * V3(-0.5, 2.6, 0.3), mid * V3(-8.4, 13.4, -4.2)
	beam(foot, head, 0.95, BRONZE, M.Metal, { name = "Clapper", ghost = true })
	box(V3(3.3, 3.3, 3.3), CF(foot + V3(0, 0.3, 0)), BRONZE, M.Metal, { round = BALL, ghost = true, name = "Clapper" })
	box(V3(1.5, 1.5, 0.5), CFrame.lookAt(head, foot), BRONZE, M.Metal, { ghost = true, name = "Clapper" })
	for i = 0, 5 do -- the links it hung by, straight down now
		box(V3(if i % 2 == 0 then 0.6 else 0.2, 0.9, if i % 2 == 0 then 0.2 else 0.6), CF(head + V3(-0.2, -0.3 - i * 0.7, 0)), IRON, M.Metal, { ghost = true, name = "Clapper" })
	end
	fire(mid * CF(0.4, 3.2, 0.2), 6.8)
	fire(mid * CF(0.2, 7.6, 0.1), 4.4)
	lamp(mid * CF(0.6, 10, 1.4), rgb(255, 184, 100), 60, 3.6, true).Name = "Heart"
	lamp(mid * CF(0, 5, 0), rgb(255, 150, 60), 22, 1.4)
	lamp(at(0, 24, 0), rgb(255, 190, 132), 60, 1.8) -- what the stone gives back
	lamp(pol(318, 40, 26), MOON, 60, 1) -- and what the hole lets in
	local SEATS = { { 24, 11.4, 8 }, { 72, 11, -20 }, { 128, 12.4, 30 }, { 232, 11.2, -8 }, { 282, 12.8, 26 }, { 334, 11.2, 4 } }
	for i, q in SEATS do
		local y = 0.84
		chair(pol(q[1], q[2], y) * A(0, R(q[3]), 0), if i % 2 == 0 then BLUE else RED)
	end
	chair(at(9.4, 1.8, 12.8, 40) * A(R(-90), 0, R(12)) * CF(0, -1.2, 0), RED) -- two went over backwards
	chair(at(-12.6, 1.8, 9.2, 150) * A(R(-90), 0, R(-8)) * CF(0, -1.2, 0), BLUE)
	for _, q in { { 100, 6.2 }, { 200, 6.4 }, { 318, 5.8 } } do
		candles(pol(q[1], q[2], 4.02), 5, 0.6)
	end
	for _, q in { { 60, 5.6 }, { 160, 6 }, { 262, 5.4 }, { 20, 6 } } do -- cups nobody came back for
		post(0.26, 0.6, pol(q[1], q[2], 4.02) * A(0, 0, R(if q[1] == 160 then 80 else 0)), GOLD, M.Metal, { ghost = true, name = "Cup" })
	end
	-- the bell above it, silent, with nothing inside
	local SHAPE = { { 10.6, 0 }, { 9.8, 1.8 }, { 8.2, 5 }, { 7.2, 10 }, { 6.6, 15 }, { 5.4, 18.6 }, { 2.6, 20.6 } } -- half its width, and how high
	local function ring(cf, size, staves, name) -- a bell, hollow, made of staves
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = props
		for n = 1, #SHAPE - 1 do
			local a, b = SHAPE[n], SHAPE[n + 1]
			for k = 0, staves - 1 do
				local turn = cf * A(0, k * 2 * math.pi / staves, 0)
				local lo, hi = turn * V3(0, a[2] * size, -a[1] * size), turn * V3(0, b[2] * size, -b[1] * size)
				local face = CFrame.lookAt((lo + hi) / 2, hi, (turn * V3(0, a[2] * size, -a[1] * size - 1)) - lo)
				box(V3(2 * math.max(a[1], b[1]) * size * math.tan(math.pi / staves) + 0.12 * size, (if n == 1 then 1.3 else 0.8) * size, (hi - lo).Magnitude + 0.1 * size), face, tone(if n == 1 or n == 3 then rgb(104, 78, 46) else rgb(82, 64, 42), 0.1), M.Metal, { ghost = true, into = m, name = "Bronze" })
			end
		end
		return m
	end
	ring(at(0, 34, 0), 1, 16, "SilentBell")
	for q = 0, 3 do
		beam(at(0, 54, 0, q * 90 + 45) * V3(0, 0, -2), at(0, TOP - 1, 0, q * 90 + 45) * V3(0, 0, -12), 0.4, IRON, M.Metal, { ghost = true, name = "Chain" })
	end

	---------------------------------------------------------------- north: the small bell, under the tall window
	for i = 0, 2 do
		for k = -2, 2 do
			box(V3(5 - i * 0.7, 0.8, 14 - i * 2), at(k * (5 - i * 0.7), 0.4 + i * 0.8, -51 - i * 0.8), tone(if i == 2 then STONE else SLAB, 0.18), M.Limestone, { into = shell, name = "Dais" })
		end
	end
	box(V3(24, 3, 14), at(0, -1.5, -62), DARK, M.Limestone, { into = shell, name = "Bed" })
	for y = 0, 9 do -- the little chancel behind it
		for k = -1, 1, 2 do
			box(V3(2.6 + rnd(0, 0.2), 3, 11), at(9.8 * k, 1.5 + y * 3, -61.4), tone(STONE, 0.18), M.Limestone, { into = shell, name = "Wall" })
			box(V3(5 + rnd(0, 0.6), 3, 2.4), at(7.4 * k, 1.5 + y * 3, -67), tone(STONE, 0.18), M.Limestone, { into = shell, name = "Wall" })
		end
	end
	box(V3(10.6, 5, 2.4), at(0, 2.5, -67), tone(STONE, 0.1), M.Limestone, { into = shell, name = "Wall" })
	box(V3(24, 1.6, 15), at(0, 30.4, -61), DARK, M.Limestone, { into = shell, name = "Ceiling" })
	for i = -1, 1 do
		local h = if i == 0 then 21 else 17
		box(V3(2.8, h, 0.3), at(i * 3.4, 5 + h / 2, -67.2), rgb(120, 158, 206), M.Neon, { into = shell, ghost = true, t = 0.35, noshadow = true, name = "Glass" })
		box(V3(2, 2, 0.3), at(i * 3.4, 5 + h, -67.2) * A(0, 0, R(45)), rgb(120, 158, 206), M.Neon, { into = shell, ghost = true, t = 0.35, noshadow = true, name = "Glass" })
		for n = 1, math.floor(h / 4) do
			box(V3(3, 0.24, 0.5), at(i * 3.4, 5 + n * 4, -67), DARK, M.Metal, { into = shell, ghost = true, name = "Mullion" })
		end
		for k = -1, 1, 2 do
			box(V3(0.6, 27, 1.6), at(i * 3.4 + 1.7 * k, 18.5, -67), tone(COLD, 0.1), M.Limestone, { into = shell, ghost = true, name = "Mullion" })
		end
	end
	spot(at(0, 24, -65).Position, at(0, 1, -38).Position, MOON, 50, 2.6, 62, true)
	-- the one that still rings: small, in a plain frame, on a stone with a cloth over it
	local s = at(0, 2.4, -53)
	box(V3(7, 1, 4.4), s * CF(0, 0.5, 0), tone(COLD, 0.1), M.Limestone, { name = "Altar" })
	box(V3(6, 2.2, 3.4), s * CF(0, 2.1, 0), tone(STONE, 0.1), M.Limestone, { name = "Altar" })
	box(V3(6.8, 0.6, 4.2), s * CF(0, 3.5, 0), tone(STONE, 0.1), M.Limestone, { name = "Altar" })
	box(V3(2.6, 0.1, 4.4), s * CF(0, 3.86, 0), tone(BLUE, 0.1), M.Fabric, { ghost = true, name = "Altar" })
	box(V3(2.6, 2.3, 0.1), s * CF(0, 2.7, 2.24), tone(BLUE, 0.1), M.Fabric, { ghost = true, name = "Altar" })
	box(V3(1, 1, 0.12), s * CF(0, 2.8, 2.28) * A(0, 0, R(45)), GOLD, M.Fabric, { ghost = true, name = "Altar" })
	for k = -1, 1, 2 do
		box(V3(0.5, 5.4, 0.6), s * CF(2.5 * k, 6.5, 0), tone(OAK, 0.1), M.Wood, { ghost = true, name = "Frame" })
		beam(s * V3(2.5 * k, 7.6, 0), s * V3(1.2 * k, 9, 0), 0.34, tone(OAK, 0.1), M.Wood, { ghost = true, name = "Frame" })
		candles(s * CF(2.6 * k, 3.8, 1.2), 3, 0.4, 3)
	end
	box(V3(6.6, 0.7, 0.8), s * CF(0, 9.3, 0), tone(OAK, 0.1), M.Wood, { ghost = true, name = "Frame" })
	ring(s * CF(0, 5.6, 0), 0.155, 10, "SmallBell")
	box(V3(0.34, 0.5, 0.34), s * CF(0, 5.7, 0), IRON, M.Metal, { round = BALL, ghost = true, name = "Tongue" })
	for i = -1, 1 do -- where the chimes hang
		local c = s * CF(i * 0.9 + (if i == 0 then 0 else i * 0.9), 8.9, 0.6)
		beam(c.Position, c.Position - V3(0, 0.5, 0), 0.06, IRON, M.Metal, { ghost = true, name = "Hook" })
		post(0.13, 1.1, c * CF(0, -1.6 - math.abs(i) * 0.2, 0), rgb(196, 200, 206), M.Metal, { ghost = true, name = "Chime" })
	end
	lamp(at(0, 8, -49), rgb(170, 214, 255), 16, 1.3)
	for k = -1, 1, 2 do
		ringer(pol(13.5 * k, 48.4), 15, -k)
		candles(at(5.6 * k, 2.4, -48), 9, 1.3)
		candles(at(9 * k, 0, -42.6), 6, 1)
		lamp(at(6.4 * k, 5, -46.4), FLAME, 15, 1)
		lamp(pol(11 * k, 42, 4), rgb(255, 188, 120), 17, 1.5)
		flag(pol(15 * k + 0.5 * k, 53.5, 21), 3.6, 13, BLUE, GOLD)
	end

	---------------------------------------------------------------- a room behind an arch: w along the wall, d deep
	local function room(a, w, d, tall, floorCol, floorMat)
		local cf = pol(a, RAD + 3 + d / 2)
		box(V3(w + 4, 3, d + 4), cf * CF(0, -1.7, 0), DARK, M.Limestone, { into = shell, name = "Bed" })
		local n = math.floor(d / 2.2)
		for i = 0, n - 1 do
			local x = -w / 2
			while x < w / 2 - 0.1 do
				local l = math.min(rnd(6, 13), w / 2 - x)
				box(V3(l - 0.08, 0.3, d / n - 0.08), cf * CF(x + l / 2, -0.06 - rnd(0, 0.04), (i + 0.5) * d / n - d / 2), tone(floorCol, 0.24), floorMat, { into = shell, name = "Slab" })
				x += l
			end
		end
		local function lay(c, len) -- a plain wall in courses
			local y = 0
			while y < tall do
				local h = math.min(tall - y, rnd(2.6, 3.4))
				local x = -len / 2
				while x < len / 2 - 0.1 do
					local l = math.min(rnd(3.6, 6.6), len / 2 - x)
					box(V3(l, h, 2.4 + rnd(0, 0.3)), c * CF(x + l / 2, y + h / 2, 0), tone(if y < 3 then COLD else STONE, 0.2), M.Limestone, { into = shell, name = "Wall" })
					x += l
				end
				y += h
			end
		end
		lay(cf * CF(0, 0, d / 2 + 1.2), w + 4)
		for k = -1, 1, 2 do
			lay(cf * CF((w / 2 + 1.2) * k, 0, 0) * A(0, R(90), 0), d + 2)
			lay(cf * CF((w / 2 + FACE / 2) / 2 * k, 0, -d / 2 - 0.8), (w - FACE) / 2 + 3)
		end
		box(V3(w + 6, 1.6, d + 6), cf * CF(0, tall + 0.6, 0), DARK, M.RoofShingles, { into = shell, name = "Ceiling" })
		for i = -3, 3 do
			box(V3(1.1, 1.3, d), cf * CF(i * w / 7, tall - 0.8, 0), tone(WOOD, 0.14), M.Wood, { into = shell, ghost = true, name = "Beam" })
		end
		box(V3(w, 1, 1), cf * CF(0, tall - 1.9, 0), tone(WOOD, 0.1), M.Wood, { into = shell, ghost = true, name = "Beam" })
		return cf
	end

	---------------------------------------------------------------- east: the vestry. Who you are, and how you look
	local v = room(90, 46, 24, 21, OAK, M.WoodPlanks)
	for k = -1, 1, 2 do -- rose glass on both sides of the arch. Nothing else in the hall burns this colour
		local c = v * CF(11.4 * k, 11.5, -16.6)
		beam(c * V3(0, 1, 0), c * V3(0, 1.4, 2.4), 0.26, IRON, M.Metal, { ghost = true, name = "Hook" })
		box(V3(1, 1.5, 1), c, rgb(176, 84, 96), M.Neon, { ghost = true, noshadow = true, name = "RoseGlass" })
		for _, y in { 0.86, -0.86 } do
			box(V3(1.5, 0.26, 1.5), c * CF(0, y, 0), IRON, M.Metal, { ghost = true, name = "Lantern" })
		end
		lamp(c * CF(0, -0.4, -1.4), rgb(255, 146, 150), 12, 1.5)
		lamp(v * CF(5.5 * k, 7, -12.4), rgb(255, 190, 160), 13, 2) -- the inside of the arch catches the light of the room
	end
	-- the glass on its step, tall enough for the whole of you
	post(5.6, 0.5, v * CF(0, 0, 5.4), tone(STONE, 0.1), M.Limestone, { name = "Dressing" })
	post(4.7, 0.5, v * CF(0, 0.5, 5.4), tone(SLAB, 0.1), M.Limestone, { name = "Dressing" })
	post(4, 0.08, v * CF(0, 1, 5.4), rgb(78, 26, 30), M.Fabric, { ghost = true, name = "Dressing" })
	local g = v * CF(0, 1, 11)
	box(V3(6, 11, 0.3), g * CF(0, 6, 0), rgb(52, 60, 74), M.Glass, { t = 0.05, name = "Mirror" }).Reflectance = 0.12
	for k = -1, 1, 2 do
		box(V3(0.9, 12.4, 0.9), g * CF(3.4 * k, 6.2, -0.1), tone(GOLD, 0.1), M.Metal, { name = "Mirror" })
		box(V3(0.8, 4.6, 0.8), g * CF(1.7 * k, 13.4, -0.1) * A(0, 0, R(52 * k)), tone(GOLD, 0.1), M.Metal, { ghost = true, name = "Mirror" })
		candles(g * CF(4.8 * k, -0.4, -1.4), 7, 0.9)
		box(V3(1.6, 1.6, 1.6), g * CF(3.4 * k, 12.6, -0.1), GOLD, M.Metal, { round = BALL, ghost = true, name = "Mirror" })
	end
	box(V3(7.6, 0.8, 1.2), g * CF(0, 0.2, -0.1), tone(GOLD, 0.1), M.Metal, { name = "Mirror" })
	for k = -1, 1, 2 do -- long curtains drawn back
		for i = 0, 5 do
			box(V3(1.1, 17 - i * 0.2, 0.9), v * CF((8.2 + i * 0.95) * k, 10.4, 10.4 - (i % 2) * 0.5), tone(rgb(76, 36, 50), 0.2), M.Fabric, { ghost = true, name = "Curtain" })
		end
	end
	beam(v * V3(-14.6, 19.2, 10.2), v * V3(14.6, 19.2, 10.2), 0.4, GOLD, M.Metal, { ghost = true, name = "Rod" })
	spot(v * V3(0, 19, -3), v * V3(0, 2, 6), rgb(255, 226, 186), 34, 6.5, 66, true)
	lamp(v * CF(0, 9, 1), rgb(255, 206, 160), 34, 2.6)
	for k = -1, 1, 2 do -- the end walls are washed with light, so the four oaths stand out against them
		spot(v * V3(12.6 * k, 19, -3), v * V3(23 * k, 8.5, -2.4), rgb(255, 190, 170), 34, 4.4, 82)
	end
	-- the tailor's bench: cloth on rolls, two figures half dressed, thread, shears
	local b = v * CF(-15.6, 0, 7.6) * A(0, R(-14), 0)
	box(V3(8, 0.5, 3.4), b * CF(0, 3.2, 0), tone(OAK, 0.1), M.WoodPlanks, { name = "Bench" })
	for x = -1, 1, 2 do
		box(V3(0.6, 3, 2.8), b * CF(3.4 * x, 1.5, 0), tone(WOOD, 0.1), M.Wood, { name = "Bench" })
	end
	for i, c in { rgb(120, 52, 92), rgb(36, 92, 98), rgb(170, 130, 62), rgb(64, 84, 130), rgb(130, 44, 40) } do
		box(V3(3.4, 0.9, 0.9), b * CF(-2 + (i % 3) * 0.3, 3.9 + math.floor((i - 1) / 3) * 0.86, -0.9 + ((i - 1) % 3) * 0.95), c, M.Fabric, { ghost = true, round = CYL, name = "Roll" })
	end
	box(V3(2.4, 0.08, 1.8), b * CF(2.2, 3.5, 0.2) * A(0, R(12), 0), rgb(120, 52, 92), M.Fabric, { ghost = true, name = "Roll" })
	candles(b * CF(3.2, 3.45, -1), 3, 0.3)
	for i, q in { { 15, 8.4, rgb(120, 52, 92) }, { 19, 6.8, rgb(36, 74, 92) } } do
		local f = v * CF(q[1], 0, q[2]) * A(0, R(20), 0)
		post(0.2, 3, f, IRON, M.Metal, { ghost = true, name = "Figure" })
		post(0.9, 0.2, f, IRON, M.Metal, { ghost = true, name = "Figure" })
		box(V3(1.9, 1.2, 1.1), f * CF(0, 4.9, 0), tone(BONE, 0.1), M.Fabric, { name = "Figure" })
		box(V3(1.4, 1.2, 0.95), f * CF(0, 3.8, 0), tone(BONE, 0.1), M.Fabric, { name = "Figure" })
		post(0.3, 0.7, f * CF(0, 5.4, 0), tone(BONE, 0.1), M.Fabric, { ghost = true, name = "Figure" })
		post(0.36, 0.2, f * CF(0, 6.05, 0), OAK, M.Wood, { ghost = true, name = "Figure" })
		-- a coat half pinned: one shoulder done, the skirt in panels of its own lengths
		box(V3(if i == 1 then 1.04 else 2.1, 1.3, 1.3), f * CF(if i == 1 then 0.54 else 0, 4.95, 0), q[3], M.Fabric, { ghost = true, name = "Figure" })
		box(V3(1.6, 1.2, 1.12), f * CF(0, 3.8, 0), tone(q[3], 0.1), M.Fabric, { ghost = true, name = "Figure" })
		box(V3(1.7, 0.24, 1.22), f * CF(0, 3.3, 0), GOLD, M.Fabric, { ghost = true, name = "Figure" })
		for k = 0, 7 do
			local l = rnd(1.8, 2.5)
			box(V3(0.86, l, 0.16), f * A(0, R(k * 45), 0) * CF(0, 3.2, -0.62) * A(R(11), 0, 0) * CF(0, -l / 2, 0), tone(q[3], 0.16), M.Fabric, { ghost = true, name = "Figure" })
		end
	end
	-- the four who swore an oath: two and two at the ends of the room, each before their own colours
	for i, q in { { -20.6, -6, rgb(60, 96, 150) }, { -20.6, 1, rgb(58, 128, 122) }, { 20.6, 1, rgb(140, 52, 44) }, { 20.6, -6, rgb(80, 108, 58) } } do
		local side = math.sign(q[1])
		local f = v * CF(q[1], 0, q[2])
		box(V3(4.6, 0.5, 5), f * CF(0, 0.25, 0), tone(STONE, 0.1), M.Limestone, { name = "Plinth" })
		box(V3(3.8, 0.4, 4.2), f * CF(0, 0.7, 0), tone(SLAB, 0.1), M.Limestone, { name = "Plinth" })
		flag(f * CF(1.9 * side, 17, 0) * A(0, R(90 * side), 0), 4, 12, q[3], BONE)
		candles(f * CF(0, 0, -3.1), 4, 0.5)
		if i % 2 == 0 then
			lamp(f * CF(-4 * side, 9, -2), rgb(255, 196, 168), 18, 0.7)
		end
	end

	---------------------------------------------------------------- west: the armoury. Iron, oil and an open coal bed
	local w = room(270, 46, 22, 21, SLAB, M.Limestone)
	for i, id in racks do
		local x = (i - 6) * 4.1
		local f = w * CF(x, 0, 9.8)
		box(V3(3.7, 13, 0.5), f * CF(0, 7, 0.6), tone(WOOD, 0.2), M.WoodPlanks, { name = "Panel" })
		box(V3(3.9, 1.1, 3), w * CF(x, 0.55, 7.6), tone(COLD, 0.12), M.Limestone, { name = "Stand" })
		box(V3(0.6, 14.4, 0.9), f * CF(-2.05, 7.2, 0.3), tone(OAK, 0.14), M.Wood, { name = "Panel" })
		box(V3(2.2, 0.3, 0.9), f * CF(0, 5.4, 0.1), IRON, M.Metal, { ghost = true, name = "Bracket" })
		showWeapon(id, at(-77.4, 0, x, -90) * CF(0, 3, 0.9) * A(0, math.pi, 0), props)
	end
	box(V3(0.6, 14.4, 0.9), w * CF(22.6, 7.2, 10.1), tone(OAK, 0.14), M.Wood, { name = "Panel" })
	box(V3(46, 1.1, 1.4), w * CF(0, 14.8, 10), tone(OAK, 0.1), M.Wood, { ghost = true, name = "Panel" })
	for i = -2, 2 do -- shields over the beam
		local c = w * CF(i * 8.2, 17.4, 10.5)
		box(V3(0.4, 3.4, 3.4), c * A(0, R(90), 0), tone(if i % 2 == 0 then RED else BLUE, 0.1), M.Wood, { round = CYL, ghost = true, name = "Shield" })
		box(V3(0.5, 3.8, 3.8), c * CF(0, 0, 0.12) * A(0, R(90), 0), IRON, M.Metal, { round = CYL, ghost = true, name = "Shield" })
		box(V3(0.9, 1, 1), c * CF(0, 0, -0.1) * A(0, R(90), 0), GOLD, M.Metal, { round = CYL, ghost = true, name = "Shield" })
	end
	for i = -1, 1 do -- iron cages with a flame in each, hung before the wall so the steel shines
		local c = w * CF(i * 14, 13, 2.6)
		beam(c * V3(0, 1, 0), c * V3(0, 6.6, 0), 0.16, IRON, M.Metal, { ghost = true, name = "Chain" })
		for q = 0, 3 do
			box(V3(0.14, 1.8, 0.14), c * A(0, R(90 * q + 45), 0) * CF(0, 0, 0.6), IRON, M.Metal, { ghost = true, name = "Cage" })
		end
		box(V3(1.2, 0.16, 1.2), c * CF(0, 0.9, 0), IRON, M.Metal, { ghost = true, name = "Cage" })
		box(V3(1.2, 0.16, 1.2), c * CF(0, -0.9, 0), IRON, M.Metal, { ghost = true, name = "Cage" })
		box(V3(0.5, 0.8, 0.5), c, rgb(255, 176, 96), M.Neon, { ghost = true, noshadow = true, name = "Wick" })
		lamp(c * CF(0, -1.6, 0), rgb(255, 150, 78), 24, 1.05)
	end
	-- a bed of coals and an anvil, still warm
	local f = w * CF(-18, 0, -3.4)
	box(V3(6, 2.6, 5), f * CF(0, 1.3, 0), tone(DARK, 0.1), M.Limestone, { name = "Coals" })
	box(V3(5, 0.3, 4), f * CF(0, 2.6, 0), rgb(255, 104, 40), M.Neon, { ghost = true, noshadow = true, name = "Coals" })
	for _ = 1, 16 do
		box(V3(0.7, 0.6, 0.7), f * CF(rnd(-2.3, 2.3), 2.8, rnd(-1.8, 1.8)) * A(rnd(0, 3), rnd(0, 3), 0), tone(rgb(38, 34, 36), 0.3), M.Basalt, { ghost = true, name = "Coal" })
	end
	fire(f * CF(0, 2.7, 0), 2.4, rgb(255, 130, 60))
	lamp(f * CF(1, 5, 0), EMBER, 26, 2.4)
	local n = w * CF(-11.6, 0, -4) * A(0, R(30), 0)
	post(1.5, 1.9, n, tone(WOOD, 0.1), M.Wood, { name = "Block" })
	box(V3(1.4, 0.9, 1), n * CF(0, 2.3, 0), IRON, M.Metal, { name = "Anvil" })
	box(V3(3.2, 0.8, 1.3), n * CF(0.2, 3.1, 0), rgb(66, 66, 72), M.Metal, { name = "Anvil" })
	box(V3(1.3, 0.6, 0.8), n * CF(-1.9, 3.1, 0) * A(0, 0, R(8)), rgb(66, 66, 72), M.Metal, { ghost = true, name = "Anvil" })
	beam(n * V3(0.2, 3.7, -0.8), n * V3(1.4, 3.9, 0.8), 0.2, OAK, M.Wood, { ghost = true, name = "Hammer" })
	box(V3(0.6, 0.6, 1), n * CF(0.2, 3.8, -0.8) * A(0, R(50), 0), IRON, M.Metal, { ghost = true, name = "Hammer" })
	for i = 0, 1 do
		barrel(w * CF(17 + i * 3.2, 0, -7 + i * 2.6), 1.3, 3.2)
	end
	for i = 0, 4 do -- spare shafts standing in one of them
		local c = w * CF(17, 2, -7) * A(R(rnd(-9, 9)), 0, R(rnd(-9, 9)))
		box(V3(0.22, 8, 0.22), c * CF(0, 3, 0), tone(OAK, 0.2), M.Wood, { ghost = true, name = "Shaft" })
		box(V3(0.4, 1, 0.14), c * CF(0, 7.4, 0), rgb(150, 154, 160), M.Metal, { ghost = true, name = "Shaft" })
	end
	crate(w * CF(20, 0, 0.4) * A(0, R(14), 0), 3)

	---------------------------------------------------------------- north-east: the library, floor to gallery
	local l = pol(60, RAD)
	local SPINE = { rgb(110, 44, 40), rgb(44, 66, 92), rgb(52, 78, 58), rgb(120, 92, 50), rgb(70, 48, 78), rgb(94, 80, 66) }
	for i = -1, 1 do
		local c = l * CF(i * 8.6, 0, -1.2)
		box(V3(8.2, 18, 0.4), c * CF(0, 9, 1), tone(WOOD, 0.1), M.WoodPlanks, { name = "Shelf" })
		for k = -1, 1, 2 do
			box(V3(0.6, 18.4, 2.4), c * CF(4 * k, 9.2, 0), tone(OAK, 0.1), M.Wood, { name = "Shelf" })
		end
		for n = 0, 6 do
			local y = 0.6 + n * 2.86
			box(V3(8, 0.34, 2.3), c * CF(0, y, 0), tone(OAK, 0.1), M.Wood, { ghost = n > 1, name = "Shelf" })
			local x = -3.5
			while n < 6 and x < 3.4 do -- books by the handful
				local wide = rnd(0.7, 1.7)
				if rng:NextNumber() > 0.12 then
					local h = rnd(1.5, 2.2)
					box(V3(wide, h, 1.5), c * CF(x + wide / 2, y + 0.17 + h / 2, 0.1) * A(0, 0, if rng:NextNumber() < 0.14 then R(9) else 0), tone(SPINE[rng:NextInteger(1, #SPINE)], 0.3), M.Fabric, { ghost = true, noshadow = true, name = "Books" })
				end
				x += wide + 0.08
			end
		end
	end
	beam(l * V3(6.2, 0, -6.4), l * V3(5.4, 17, -2.6), 0.3, tone(OAK, 0.1), M.Wood, { ghost = true, name = "Ladder" })
	beam(l * V3(8.2, 0, -6.4), l * V3(7.4, 17, -2.6), 0.3, tone(OAK, 0.1), M.Wood, { ghost = true, name = "Ladder" })
	for i = 1, 9 do
		beam(l * V3(6.2 - i * 0.08, i * 1.7, -6.4 + i * 0.38), l * V3(8.2 - i * 0.08, i * 1.7, -6.4 + i * 0.38), 0.2, tone(OAK, 0.1), M.Wood, { ghost = true, name = "Ladder" })
	end
	local d = l * CF(-1, 0, -11.4) -- the desk, with the book of dreams open on it
	box(V3(8.4, 0.5, 3.8), d * CF(0, 3.2, 0), tone(OAK, 0.1), M.WoodPlanks, { name = "Desk" })
	for k = -1, 1, 2 do
		box(V3(1.4, 3, 3.4), d * CF(3.2 * k, 1.5, 0), tone(WOOD, 0.1), M.Wood, { name = "Desk" })
		box(V3(1.5, 0.1, 1.9), d * CF(0.76 * k, 3.6, -0.2) * A(R(6), 0, R(7 * k)), tone(BONE, 0.06), M.Fabric, { ghost = true, name = "Page" })
	end
	candles(d * CF(3.1, 3.45, 0.4), 6, 0.6, 2)
	candles(d * CF(-3.2, 3.45, 0.8), 4, 0.4, 1)
	for i, q in { { 6.2, 1.6 }, { -6.4, 0.4 }, { -5.6, 2.8 } } do -- the books that did not fit
		for n = 0, 2 + i do
			box(V3(2 + rnd(0, 0.4), 0.5, 1.5), d * CF(q[1], 0.25 + n * 0.5, q[2]) * A(0, rnd(-0.5, 0.5), 0), tone(SPINE[rng:NextInteger(1, #SPINE)], 0.3), M.Fabric, { ghost = true, name = "Books" })
		end
	end
	box(V3(15, 0.1, 10), l * CF(-1, 0.06, -10.6), tone(BLUE, 0.1), M.Fabric, { ghost = true, noshadow = true, name = "Rug" })
	box(V3(13.6, 0.12, 8.6), l * CF(-1, 0.06, -10.6), tone(rgb(58, 62, 80), 0.1), M.Fabric, { ghost = true, noshadow = true, name = "Rug" })
	lamp(d * CF(0.6, 6.4, 0.4), rgb(255, 206, 140), 18, 0.95)

	---------------------------------------------------------------- south-east: bounties. A board, a lantern, and a soldier's corner
	l = pol(120, RAD)
	for k = -1, 1, 2 do
		box(V3(0.9, 13.6, 0.9), l * CF(6 * k, 6.8, -1.4), tone(OAK, 0.1), M.Wood, { name = "Board" })
	end
	for i = 0, 4 do
		box(V3(12.4, 1.5, 0.4), l * CF(rnd(-0.1, 0.1), 4 + i * 1.56, -1.5), tone(WOOD, 0.24), M.Wood, { name = "Board" })
	end
	box(V3(14.4, 0.6, 3), l * CF(0, 13.4, -2) * A(R(-16), 0, 0), tone(WOOD, 0.1), M.WoodPlanks, { ghost = true, name = "Board" })
	for i, q in { { -4, 8.2, 3 }, { -0.2, 7.8, -4 }, { 3.9, 8.4, 2 }, { -4.6, 4.7, -7 }, { 4.8, 4.8, 9 }, { 1.6, 4.4, -3 } } do
		local big = i <= 3
		box(V3(if big then 2.6 else 1.5, if big then 3.4 else 1.8, 0.08), l * CF(q[1], q[2], -1.76) * A(R(rnd(-3, 0)), 0, R(q[3])), tone(rgb(206, 190, 150), 0.14), M.Fabric, { ghost = true, name = "Notice" })
		if big then
			box(V3(1.5, 1.4, 0.1), l * CF(q[1], q[2] + 0.4, -1.82) * A(0, 0, R(q[3])), rgb(74, 60, 50), M.Fabric, { ghost = true, name = "Notice" })
			box(V3(0.5, 0.5, 0.14), l * CF(q[1], q[2] - 1.2, -1.84), RED, M.SmoothPlastic, { ghost = true, name = "Seal" })
		end
	end
	beam(l * V3(5.8, 12, -1.6), l * V3(5.8, 12, -4.4), 0.3, IRON, M.Metal, { ghost = true, name = "Hook" })
	box(V3(0.9, 1.3, 0.9), l * CF(5.8, 10.9, -4.2), rgb(255, 170, 96), M.Neon, { ghost = true, noshadow = true, name = "Wick" })
	box(V3(1.3, 0.24, 1.3), l * CF(5.8, 11.7, -4.2), IRON, M.Metal, { ghost = true, name = "Lantern" })
	box(V3(1.3, 0.24, 1.3), l * CF(5.8, 10.1, -4.2), IRON, M.Metal, { ghost = true, name = "Lantern" })
	lamp(l * CF(4.6, 10, -6), rgb(255, 164, 96), 20, 0.7)
	crate(l * CF(-9.4, 0, -3.4) * A(0, R(20), 0), 3.4)
	crate(l * CF(-9, 3.4, -3.2) * A(0, R(-14), 0), 2.2)
	barrel(l * CF(10.2, 0, -3.4), 1.5, 3.8)
	flag(l * CF(-11.4, 20.4, -0.6), 3.4, 12, RED, BONE)

	---------------------------------------------------------------- north-west: rain has filled a bowl under the hole in the roof. The island shows in it
	local e = pol(300, 44)
	for i = 0, 15 do
		box(V3(2.1, 2.6 + rnd(0, 0.3), 1.6), e * A(0, R(i * 22.5), 0) * CF(0, 1.3, -4.6), tone(if i % 3 == 0 then MOSS:Lerp(STONE, 0.5) else STONE, 0.2), M.Limestone, { name = "Bowl" })
	end
	post(4.3, 2.1, e, rgb(18, 34, 44), M.Limestone, { name = "Bowl" })
	local wet = post(4.1, 0.16, e * CF(0, 2.1, 0), rgb(96, 150, 186), M.Glass, { ghost = true, t = 0.35, noshadow = true, name = "Water" })
	wet.Reflectance = 0.2
	for _, q in { { 0, 0, 2, 0.9 }, { 1.7, 1, 1.2, 0.5 }, { -1.6, -1.3, 1.4, 0.7 }, { 0.8, -2, 1, 0.4 } } do
		box(V3(q[3], q[4], q[3]), e * CF(q[1], 2.2 + q[4] / 2, q[2]) * A(0, R(30), 0), tone(MOSS, 0.2), M.Grass, { ghost = true, name = "Isle" })
	end
	spot(at(-54, 46, -36).Position, e * V3(0, 0, -2), MOON, 60, 9, 40, true).Parent.Name = "Moon"
	lamp(e * CF(0, 5, 0), rgb(130, 176, 240), 20, 1.1)
	local dust = box(V3(0.2, 0.2, 0.2), CFrame.new(at(-58, 50, -41).Position), MOON, M.SmoothPlastic, { ghost = true, noshadow = true, t = 1, name = "Shaft" }) -- the moon has dust to shine on
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = dust, dust
	a1.WorldPosition = e * V3(0, 0, 0)
	for _, w in { { 9, 22 }, { 4, 12 } } do
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1, b.FaceCamera, b.Width0, b.Width1 = a0, a1, true, w[1], w[2]
		b.Texture, b.TextureMode, b.TextureSpeed = "rbxassetid://135507118763183", Enum.TextureMode.Stretch, 0
		b.Color, b.LightEmission, b.LightInfluence = ColorSequence.new(rgb(170, 198, 255)), 1, 0
		b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.82), NumberSequenceKeypoint.new(0.75, 0.86), NumberSequenceKeypoint.new(1, 1) })
		b.Parent = dust
	end

	---------------------------------------------------------------- south-west, first: a shelf of candles, one for everybody they know by name. Eleven are lit
	l = pol(240, RAD)
	for n = 0, 3 do
		local y = 1.6 + n * 2.4
		box(V3(17 - n * 1.6, 0.5, 2.6 - n * 0.3), l * CF(0, y, -1.8), tone(STONE, 0.16), M.Limestone, { name = "Shelf" })
		if n == 0 then
			box(V3(16, 1.4, 2), l * CF(0, 0.7, -1.6), tone(COLD, 0.1), M.Limestone, { name = "Shelf" })
		end
		for i = 0, 12 do
			local h = rnd(0.4, 1.5)
			local c = l * CF((i - 6) * (1.24 - n * 0.12) + rnd(-0.2, 0.2), y + 0.25, -2 + rnd(-0.4, 0.4))
			post(rnd(0.16, 0.26), h, c, tone(WAX, 0.16), M.SmoothPlastic, { ghost = true, noshadow = true, name = "Candle" })
			if (n * 13 + i) % 5 == 2 then
				box(V3(0.14, 0.38, 0.14), c * CF(0, h + 0.2, 0), rgb(255, 214, 140), M.Neon, { ghost = true, noshadow = true, name = "Wick" })
			end
		end
	end
	lamp(l * CF(0, 7, -5), rgb(255, 170, 100), 17, 0.7)
	for i = 0, 3 do -- things left for them
		box(V3(rnd(0.8, 1.6), rnd(0.4, 0.9), rnd(0.8, 1.4)), l * CF(-5 + i * 3.2, 0.4, -5 + rnd(-0.6, 0.6)) * A(0, rnd(0, 3), 0), tone(({ RED, BLUE, OAK, GREEN })[i + 1], 0.2), M.Fabric, { ghost = true, name = "Gift" })
	end

	---------------------------------------------------------------- south-west, second: Tobb moved in and never moved out
	l = pol(210, RAD)
	local c = l * CF(0, 0, -3.4)
	box(V3(12, 0.5, 3), c * CF(0, 3.3, -1), tone(OAK, 0.1), M.WoodPlanks, { name = "Stall" })
	for i = 0, 7 do
		box(V3(1.4, 3, 0.3), c * CF(-5.2 + i * 1.49, 1.6, -2.2), tone(if i % 2 == 0 then WOOD else OAK, 0.16), M.Wood, { name = "Stall" })
	end
	for x = -1, 1, 2 do
		box(V3(0.5, 9.6, 0.5), c * CF(6 * x, 4.8, -2.6) * A(0, 0, R(1.5 * x)), tone(WOOD, 0.1), M.Wood, { ghost = true, name = "Stall" })
		box(V3(0.5, 11.4, 0.5), c * CF(6 * x, 5.7, 2.4), tone(WOOD, 0.1), M.Wood, { ghost = true, name = "Stall" })
	end
	for i = 0, 8 do -- the awning, in stripes, sagging in the middle
		local x = -5.6 + i * 1.4
		local sag = 0.5 * math.cos((i - 4) / 4 * 1.57)
		local col = if i % 2 == 0 then rgb(120, 62, 46) else rgb(176, 152, 108)
		beam(c * V3(x, 11.2 - sag, 2.6), c * V3(x, 9.3 - sag, -3.4), 0.16, col, M.Fabric, { ghost = true, name = "Awning" }).Size = V3(1.44, 0.14, 6.4)
		box(V3(1.44, rnd(0.9, 1.5), 0.12), c * CF(x, 8.6 - sag, -3.4), tone(col, 0.1), M.Fabric, { ghost = true, name = "Awning" })
	end
	for i = 0, 2 do -- shelves at the back, full of other people's dreams
		box(V3(11.4, 0.3, 1.4), c * CF(0, 4 + i * 2, 2.4), tone(OAK, 0.14), M.Wood, { ghost = true, name = "Shelf" })
		for k = 0, 8 do
			if rng:NextNumber() < 0.8 then
				local h = rnd(0.7, 1.3)
				local lit = rng:NextNumber() < 0.34
				post(rnd(0.24, 0.42), h, c * CF(-5 + k * 1.24, 4.15 + i * 2, 2.4), if lit then ({ rgb(140, 220, 200), rgb(220, 160, 255), rgb(255, 206, 130) })[rng:NextInteger(1, 3)] else tone(rgb(96, 110, 104), 0.4), if lit then M.Neon else M.Glass, { ghost = true, noshadow = true, t = 0.2, name = "Jar" })
				box(V3(0.4, 0.2, 0.4), c * CF(-5 + k * 1.24, 4.25 + h + i * 2, 2.4), OAK, M.Wood, { ghost = true, name = "Jar" })
			end
		end
	end
	for i, q in { { -4.4, 0.9, 0.9, RED }, { -3, 0.6, 1.2, GOLD }, { 1.2, 1, 0.8, GREEN }, { 2.8, 0.5, 0.5, BONE }, { 4.4, 1.2, 1, BLUE } } do
		box(V3(q[3], q[2], q[3]), c * CF(q[1], 3.55 + q[2] / 2, -1.1 + rnd(-0.5, 0.5)) * A(0, rnd(0, 2), 0), tone(q[4], 0.1), if i == 2 then M.Metal else M.Fabric, { ghost = true, name = "Ware" })
	end
	candles(c * CF(-1, 3.55, -1.4), 3, 0.35, 3)
	for _, q in { { -9.6, -3, 3.2, 12 }, { -9.4, -6.4, 2.4, -20 }, { 9.6, -3.2, 3, -8 }, { 9, -6.6, 2.2, 30 }, { -11.6, -6, 2, 50 } } do
		crate(l * CF(q[1], 0, q[2]) * A(0, R(q[4]), 0), q[3])
	end
	crate(l * CF(-9.6, 3.2, -3) * A(0, R(-9), 0), 2.2)
	barrel(l * CF(12, 0, -4.6), 1.3, 3.2)
	for i, q in { { 0, -8, 13, 6.4, rgb(110, 48, 44) }, { 1.6, -9.4, 8, 5, rgb(54, 84, 78) } } do
		box(V3(q[3], 0.1, q[4]), l * CF(q[1], 0.05 + i * 0.03, q[2]) * A(0, R(i * 9 - 10), 0), tone(q[5], 0.1), M.Fabric, { ghost = true, noshadow = true, name = "Rug" })
	end
	for i, q in { { -5.4, 12.4, rgb(120, 220, 190) }, { -1.8, 11.4, rgb(255, 190, 110) }, { 2, 12, rgb(210, 140, 255) }, { 5.4, 11.2, rgb(255, 170, 100) } } do
		local c = l * CF(q[1], q[2], -6.4)
		beam(c.Position, c.Position + V3(0, 9 + i % 2, 0), 0.1, IRON, M.Metal, { ghost = true, name = "Cord" })
		box(V3(0.9, 1.2, 0.9), c, q[3], M.Neon, { ghost = true, noshadow = true, t = 0.1, name = "Lantern" })
		box(V3(1.1, 0.2, 1.1), c * CF(0, 0.7, 0), IRON, M.Metal, { ghost = true, name = "Lantern" })
	end
	lamp(l * CF(0, 9, -7), rgb(214, 214, 150), 20, 0.7)

	---------------------------------------------------------------- south: the way out to the yard, and the fire everybody ends up at
	l = pol(150, RAD)
	local h = l * CF(0, 0, -0.4)
	for x = -1, 1, 2 do -- the chimney breast: two piers, a mantel, and the flue going up into the dark
		for i = 0, 3 do
			box(V3(2.6 + rnd(0, 0.2), 1.6, 4.4 + rnd(0, 0.3)), h * CF(4.6 * x, 0.8 + i * 1.6, -1.6), tone(STONE, 0.22), M.Limestone, { name = "Fireplace" })
		end
	end
	for i = 0, 8 do
		local t = math.pi * (i + 0.5) / 9
		box(V3(1.5, 1.32, 4.5), h * CF(math.cos(t) * 3.7, 4.6 + math.sin(t) * 2.1, -1.6) * A(0, 0, t), tone(rgb(134, 127, 114), 0.12), M.Limestone, { ghost = true, name = "Fireplace" })
	end
	for i = 0, 6 do
		local wide = 11.6 - i * 0.7
		for k = 0, 2 do
			box(V3(wide / 3 - 0.04, 2.2, 4 - i * 0.24 + rnd(0, 0.2)), h * CF((k - 1) * wide / 3, 8.6 + i * 2.2, -1.2), tone(STONE, 0.22), M.Limestone, { name = "Fireplace" })
		end
	end
	box(V3(13, 0.9, 5.6), h * CF(0, 7.4, -2), tone(WOOD, 0.1), M.Wood, { name = "Mantel" })
	box(V3(7, 6, 0.6), h * CF(0, 3, 0.6), rgb(30, 26, 26), M.Basalt, { name = "Fireplace" })
	box(V3(8.6, 0.5, 6.4), h * CF(0, 0.1, -3), tone(DARK, 0.1), M.Limestone, { name = "Fireplace" })
	for i, q in { { -0.9, 0.5, -1.4, 20 }, { 0.8, 0.5, -1.2, -24 }, { 0, 1.1, -1.4, 4 } } do
		box(V3(4, 0.8, 0.8), h * CF(q[1], q[2], q[3]) * A(0, R(q[4]), 0), tone(rgb(52, 38, 32), 0.2), M.Wood, { round = CYL, ghost = true, name = "Log" })
	end
	for _ = 1, 12 do
		box(V3(0.5, 0.3, 0.5), h * CF(rnd(-2, 2), 0.4, rnd(-2, -0.6)), rgb(255, 120, 44), M.Neon, { ghost = true, noshadow = true, name = "Ember" })
	end
	fire(h * CF(0, 1, -1.4), 3.6)
	for i, q in { { -5.2, 0.5, 1.2, RED }, { -4, 0.3, 0.8, GOLD }, { 2.6, 0.5, 0.5, BONE }, { 3.6, 0.7, 1.4, BLUE }, { 5, 0.4, 0.7, OAK } } do -- what people have put down here and left
		box(V3(q[2], q[3], q[2]), h * CF(q[1], 7.85 + q[3] / 2, -3), tone(q[4], 0.1), M.Wood, { ghost = true, name = "Keepsake" })
	end
	candles(h * CF(-0.6, 7.85, -3), 4, 0.6, 3)
	lamp(l * CF(0, 4.4, -5), rgb(255, 144, 70), 30, 3, true)
	box(V3(13, 0.1, 8), l * CF(0, 0.06, -9.6), tone(rgb(96, 54, 40), 0.1), M.Fabric, { ghost = true, noshadow = true, name = "Rug" })
	for k = -1, 1, 2 do
		local c = l * CF(6.8 * k, 0, -9.8) * A(0, R(-90 * k + 8 * k), 0)
		box(V3(7, 0.5, 2.2), c * CF(0, 1.9, 0), tone(OAK, 0.1), M.WoodPlanks, { name = "Bench" })
		for x = -1, 1, 2 do
			box(V3(0.6, 1.7, 1.9), c * CF(2.8 * x, 0.85, 0), tone(WOOD, 0.1), M.Wood, { name = "Bench" })
		end
		box(V3(2.6, 0.12, 2.3), c * CF(-1.4 * k, 2.2, 0), tone(if k > 0 then GREEN else RED, 0.1), M.Fabric, { ghost = true, name = "Bench" })
	end
	box(V3(4, 0.7, 6.6), l * CF(11.4, 0.4, -5) * A(0, R(16), 0), tone(BLUE, 0.1), M.Fabric, { ghost = true, name = "Bedroll" }) -- somebody sleeps here on purpose
	box(V3(2.6, 0.7, 1.2), l * CF(11.8, 0.9, -2.6) * A(0, R(16), 0), tone(BONE, 0.1), M.Fabric, { ghost = true, name = "Bedroll" })
	for i = 0, 4 do -- wood for tonight
		box(V3(3.4, 0.8, 0.8), l * CF(-10.6, 0.4 + math.floor(i / 3) * 0.75, -2.4 - (i % 3) * 0.9 - math.floor(i / 3) * 0.4), tone(WOOD, 0.3), M.Wood, { round = CYL, name = "Log" })
	end
	post(0.8, 1, l * CF(4.2, 0, -5), IRON, M.Metal, { ghost = true, name = "Kettle" })
	for i = -1, 1 do -- drawings, pinned low, where a child could reach
		box(V3(1.3, 1, 0.06), l * CF(10 + i * 1.7, 3.6 + (i % 2) * 0.5, -0.5) * A(0, 0, R(i * 5)), tone(rgb(212, 200, 170), 0.1), M.Fabric, { ghost = true, name = "Drawing" })
	end
	for k = -1, 1, 2 do
		local s = pol(180 + 13.6 * k, 49.6)
		box(V3(2.4, 0.8, 2.4), s * CF(0, 0.4, 0), tone(COLD, 0.1), M.Limestone, { name = "Torch" })
		post(0.3, 6.6, s, IRON, M.Metal, { name = "Torch" })
		post(1.1, 0.8, s * CF(0, 6.4, 0), IRON, M.Metal, { ghost = true, name = "Torch" })
		fire(s * CF(0, 7.2, 0), 2)
		lamp(s * CF(0, 9, 0), FLAME, 20, 1.3)
	end
	-- one candle at each garden door, so nobody walks into the dark
	for _, a in { 30, 330 } do
		for k = -1, 1, 2 do
			candles(pol(a + 8.4 * k, 52.6), 4, 0.6)
		end
		lamp(pol(a, 52, 3), FLAME, 11, 0.8)
	end
	lamp(pol(30, 62, 6), MOON, 20, 1.4)
end
