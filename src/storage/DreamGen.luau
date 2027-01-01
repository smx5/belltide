-- Edit-time builder for the broken bridge in the sky where every dream starts. Not used at runtime; run .build() to rebuild.
-- Origin: the middle of the round dais, on its floor. -Z runs along the bridge to the edge you leap from.
local RS = game:GetService("ReplicatedStorage")
local G = {}
local rgb, V3, CF, R = Color3.fromRGB, Vector3.new, CFrame.new, math.rad
local STONE, STONE2, DARK, GOLD, MOSS = rgb(122, 120, 134), rgb(98, 98, 116), rgb(66, 66, 86), rgb(206, 164, 88), rgb(84, 100, 84)
function G.build()
	local rng = Random.new(12)
	local old = workspace:FindFirstChild("Dream")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Model")
	root.Name = "Dream"
	local function tone(c, k)
		local j = 1 + (rng:NextNumber() - 0.5) * k
		return Color3.new(math.clamp(c.R * j, 0, 1), math.clamp(c.G * j, 0, 1), math.clamp(c.B * j, 0, 1))
	end
	local function part(size, cf, col, o)
		o = o or {}
		local p = Instance.new(if o.wedge then "WedgePart" else "Part")
		p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, 0, 0
		p.Size, p.CFrame, p.Color, p.Material = size, cf, col, o.mat or Enum.Material.SmoothPlastic
		if o.shape then
			p.Shape = o.shape
		end
		if o.ghost then
			p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
		end
		p.Transparency = o.t or 0
		p.Name = o.name or "Stone"
		p.Parent = o.into or root
		return p
	end
	local function put(name, cf, scale, o)
		o = o or {}
		local src = game.ServerStorage.HallKit:FindFirstChild(name) or RS.Assets.Props:FindFirstChild(name)
		local c = src:Clone()
		c:ScaleTo(scale)
		c:PivotTo(cf)
		for _, p in c:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
				if o.ghost then
					p.CanCollide, p.CanQuery = false, false
				end
			end
		end
		c.Parent = root
		return c
	end
	local function lamp(x, y, z, broken)
		part(V3(1, if broken then 3.4 else 7, 1), CF(x, y + (if broken then 1.7 else 3.5), z) * CFrame.Angles(0, 0, if broken then 0.14 else 0), DARK, { name = "Lamp" })
		if not broken then
			part(V3(2, 0.5, 2), CF(x, y + 7.2, z), DARK, { name = "Lamp" })
			local b = part(V3(1.4, 1.9, 1.4), CF(x, y + 8.4, z), rgb(255, 212, 128), { t = 1, ghost = true, name = "Flame" })
			b:SetAttribute("Size", 1.15) b:AddTag("Fire")
			part(V3(2.2, 0.6, 2.2), CF(x, y + 9.6, z), DARK, { name = "Lamp" })
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Shadows = rgb(255, 206, 130), 30, 1.5, false
			l.Parent = b
		end
	end
	local function under(x, z, y, s) -- the torn rock a piece of the bridge still hangs from
		for i = 1, 3 do
			local k = s * (1.2 - i * 0.28)
			put(({ "RockA", "RockB", "RockC" })[rng:NextInteger(1, 3)], CF(x + rng:NextNumber(-3, 3), y - 1 - (i - 1) * s * 7, z + rng:NextNumber(-3, 3)) * CFrame.Angles(math.pi, rng:NextNumber(0, 6), 0), k)
		end
	end

	-- the dais
	local cyl = Enum.PartType.Cylinder
	part(V3(5, 60, 60), CF(0, -3.4, 0) * CFrame.Angles(0, 0, R(90)), STONE2, { shape = cyl })
	part(V3(1.2, 50, 50), CF(0, -0.6, 0) * CFrame.Angles(0, 0, R(90)), STONE, { shape = cyl })
	part(V3(0.12, 34, 34), CF(0, 0.02, 0) * CFrame.Angles(0, 0, R(90)), GOLD, { shape = cyl, ghost = true, name = "Inlay" })
	part(V3(0.12, 32.4, 32.4), CF(0, 0.05, 0) * CFrame.Angles(0, 0, R(90)), DARK, { shape = cyl, ghost = true, name = "Inlay" })
	part(V3(0.12, 13, 13), CF(0, 0.08, 0) * CFrame.Angles(0, 0, R(90)), GOLD, { shape = cyl, ghost = true, name = "Inlay" })
	part(V3(0.12, 11.8, 11.8), CF(0, 0.11, 0) * CFrame.Angles(0, 0, R(90)), STONE2, { shape = cyl, ghost = true, name = "Inlay" })
	for i = 0, 11 do -- twelve marks, one for each sleeper
		part(V3(0.7, 0.1, 5), CFrame.Angles(0, i / 12 * 6.283, 0) * CF(0, 0.1, -11), GOLD, { ghost = true, name = "Inlay" })
	end
	for i = 0, 15 do -- what is left of the rim
		local a = i / 16 * 6.283
		local z = math.cos(a)
		if z > -0.86 and rng:NextNumber() < 0.8 then
			local h = rng:NextNumber(1.6, 4.6)
			part(V3(10.6, h, 2.6), CFrame.Angles(0, a, 0) * CF(0, h / 2 - 1.1, 28) * CFrame.Angles(0, 0, rng:NextNumber(-0.04, 0.04)), tone(STONE2, 0.14))
		end
	end
	under(0, 0, -5, 3.4) under(-15, 9, -5, 2) under(15, 6, -5, 2.1) under(4, -16, -5, 1.8)

	-- the bell and its frame
	for k = -1, 1, 2 do
		put("Pillar", CF(18.5 * k, -1, 17), 1.62)
		put("Pillar", CF(18.5 * k, -1, 25), 1.1)
		part(V3(3, 13, 3), CF(12.6 * k, 32.4, 17) * CFrame.Angles(0, 0, R(48 * k)), DARK, { name = "Brace" })
	end
	part(V3(49, 4.4, 5.4), CF(0, 39, 17), DARK, { name = "Beam" })
	part(V3(51, 1.2, 6.6), CF(0, 41.6, 17), STONE2, { name = "Beam" })
	for k = -1, 1, 2 do
		part(V3(7, 5, 6.6), CF(25 * k, 44, 17), STONE2, { wedge = false, name = "Beam" })
	end
	local bell = put("Bell", CF(0, 9, 17), 0.88)
	bell.Name = "Bell"
	part(V3(1.6, 9, 1.6), CF(0, 10.5, 17), DARK, { into = bell, name = "Clapper", ghost = true })
	part(V3(3.4, 3.4, 3.4), CF(0, 6.6, 17), GOLD, { into = bell, name = "Clapper", shape = Enum.PartType.Ball, ghost = true })

	-- the bridge: flagstones that thin out until they stop
	local z = -29
	local gaps = { [4] = 5, [6] = 7, [8] = 8 }
	for i = 1, 9 do
		local w = 17 - i * 0.55
		local len = 11.6
		local roll, drop = rng:NextNumber(-0.025, 0.025), -0.25 * i
		if gaps[i] then
			z -= gaps[i]
		end
		local at = CF(rng:NextNumber(-0.5, 0.5), drop, z - len / 2) * CFrame.Angles(0, rng:NextNumber(-0.03, 0.03), roll)
		part(V3(w, 3, len), at * CF(0, -1.5, 0), tone(STONE2, 0.1))
		for q = -1, 1 do
			part(V3(w / 3 - 0.3, 0.5, len - 0.3), at * CF(q * w / 3, 0.02, 0), tone(STONE, 0.16))
		end
		for k = -1, 1, 2 do -- parapet, broken here and there
			if rng:NextNumber() < 0.72 then
				local h, l = rng:NextNumber(1.4, 3.6), len * rng:NextNumber(0.5, 0.95)
				part(V3(1.6, h, l), at * CF(k * (w / 2 - 0.8), h / 2, rng:NextNumber(-1, 1)), tone(STONE2, 0.16))
				part(V3(2.1, 0.5, l + 0.3), at * CF(k * (w / 2 - 0.8), h + 0.2, 0), tone(STONE, 0.1))
			end
		end
		if i % 2 == 1 then
			under(at.Position.X, at.Position.Z, drop - 3.5, 1.25 - i * 0.04)
			for k = -1, 1, 2 do
				lamp(at.Position.X + k * (w / 2 - 0.8), drop, at.Position.Z + 5, i == 5 and k == 1)
			end
		elseif i < 8 then
			put("Arch", CF(at.Position.X, drop - 19.6, at.Position.Z), 1)
		end
		z -= len
	end
	root:SetAttribute("Edge", z) -- where the bridge ends
	-- the last stone: a prow to leap from, watched by two statues
	local tip = CF(0, -2.2, z - 1)
	part(V3(18, 3, 13), tip * CF(0, -1.5, 0), STONE2)
	part(V3(17.4, 0.5, 12.6), tip, STONE)
	part(V3(10, 3, 12), tip * CF(0, -1.5, -12.4), STONE2)
	part(V3(9.4, 0.5, 11.8), tip * CF(0, 0, -12.4), STONE)
	part(V3(0.6, 0.1, 20), tip * CF(0, 0.3, -7), GOLD, { ghost = true, name = "Inlay" })
	under(0, z - 6, -6, 1.7)
	for k = -1, 1, 2 do
		put("KnightStatue", tip * CF(6.6 * k, 0.2, 1.5) * CFrame.Angles(0, math.pi, 0), 1.05)
	end
	root:SetAttribute("Edge", z - 18)

	-- pieces of the same dream, drifting alongside
	for _, q in { { -62, -14, -40, 1.7, "GoldA" }, { 66, 8, -70, 1.5, "GoldB" }, { -52, 14, -128, 1.2, "GoldA" }, { 58, -20, -150, 1.6, "GoldB" }, { -84, 30, 24, 2, "GoldB" }, { 78, 26, 14, 1.7, "GoldA" }, { -34, -34, -196, 1.1 }, { 44, 12, -210, 0.9 }, { 24, 44, 66, 1.3 }, { -100, -4, -96, 1.4, "Arch" }, { 104, -8, -120, 1.5, "GraveA" } } do
		local c = CF(q[1], q[2], q[3]) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		put("RockB", c * CFrame.Angles(math.pi, 0, 0), q[4] * 1.3)
		put("RockC", c * CF(2, -7 * q[4], 1) * CFrame.Angles(math.pi, 1, 0), q[4] * 0.9)
		part(V3(13 * q[4], 1.4, 12 * q[4]), c * CF(0, 0.2, 0), MOSS, { name = "Turf" })
		if q[5] then
			put(q[5], c * CF(0, 0.6, 0), if q[5]:find("Gold") then 0.7 * q[4] else 0.8 * q[4])
		end
	end
	-- petals from the sleeping tree, and mist under the stones
	local air = part(V3(150, 60, 230), CF(0, 24, -60), DARK, { ghost = true, t = 1, name = "Air" })
	local e = Instance.new("ParticleEmitter")
	e.Name, e.Texture = "Petals", "rbxassetid://102909035576259"
	e.Color, e.LightEmission, e.LightInfluence = ColorSequence.new(rgb(206, 150, 255), rgb(255, 206, 150)), 0.5, 0.3
	e.Rate, e.Lifetime, e.Speed = 46, NumberRange.new(5, 9), NumberRange.new(1, 4)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.1, 0.42), NumberSequenceKeypoint.new(0.85, 0.4), NumberSequenceKeypoint.new(1, 0) })
	e.Acceleration, e.SpreadAngle, e.Rotation, e.RotSpeed = V3(2.2, -0.9, -1.4), Vector2.new(180, 180), NumberRange.new(0, 360), NumberRange.new(-160, 160)
	e.Shape = Enum.ParticleEmitterShape.Box
	e.Parent = air
	local low = part(V3(110, 4, 210), CF(0, -34, -70), DARK, { ghost = true, t = 1, name = "Air" })
	local f = Instance.new("ParticleEmitter")
	f.Name, f.Texture = "Mist", "rbxasset://textures/particles/smoke_main.dds"
	f.Color, f.LightEmission, f.LightInfluence = ColorSequence.new(rgb(214, 200, 236)), 0.2, 0.6
	f.Rate, f.Lifetime, f.Speed = 7, NumberRange.new(9, 14), NumberRange.new(1, 3)
	f.Size = NumberSequence.new(10)
	f.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(0.7, 0.86), NumberSequenceKeypoint.new(1, 1) })
	f.Rotation, f.RotSpeed, f.SpreadAngle = NumberRange.new(0, 360), NumberRange.new(-8, 8), Vector2.new(180, 180)
	f.Shape = Enum.ParticleEmitterShape.Box
	f.Parent = low
	root.WorldPivot = CF(0, 0, 0)
	root:PivotTo(CFrame.lookAt(V3(-530, 610, 1945), V3(0, 610, 0)))
	root.Parent = workspace
	return root
end
return G
