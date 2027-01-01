-- Edit-time builders for the last night: the White Spire (rest before the end) and the Drowned Sands (the sovereign's arena).
local RS = game:GetService("ReplicatedStorage")
local G = {}
local rgb, V3, CF, R = Color3.fromRGB, Vector3.new, CFrame.new, math.rad
local CYL = Enum.PartType.Cylinder
local function maker(root, rng)
	local K = {}
	function K.part(size, cf, col, o)
		o = o or {}
		local p = Instance.new(if o.wedge then "WedgePart" else "Part")
		p.Anchored, p.CanTouch, p.TopSurface, p.BottomSurface = true, false, 0, 0
		if o.shape then
			p.Shape = o.shape
		end
		p.Size, p.CFrame, p.Color, p.Material = size, cf, col, o.mat or Enum.Material.SmoothPlastic
		if o.ghost then
			p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
		end
		p.Transparency, p.Name, p.Parent = o.t or 0, o.name or "Stone", o.into or root
		return p
	end
	function K.disc(d, h, cf, col, o)
		o = o or {}
		o.shape = CYL
		return K.part(V3(h, d, d), cf * CFrame.Angles(0, 0, R(90)), col, o)
	end
	function K.put(name, cf, scale, paint, o)
		local src = game.ServerStorage.HallKit:FindFirstChild(name) or RS.Assets.Props:FindFirstChild(name)
		local c = src:Clone()
		c:ScaleTo(scale)
		c:PivotTo(cf)
		for _, p in c:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
				if paint then
					local l = p.Color.R * 0.3 + p.Color.G * 0.5 + p.Color.B * 0.2
					p.Color = paint(l, p)
					if p:IsA("UnionOperation") then
						p.UsePartColor = true
					end
				end
				if o and o.ghost then
					p.CanCollide, p.CanQuery = false, false
				end
			end
		end
		c.Parent = root
		return c
	end
	return K
end

---------------------------------------------------------------- the White Spire
function G.spire(at)
	local rng = Random.new(5)
	local old = workspace:FindFirstChild("Spire")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Model")
	root.Name = "Spire"
	local K = maker(root, rng)
	local part, disc = K.part, K.disc
	local W1, W2, W3, GOLD = rgb(240, 238, 236), rgb(222, 221, 226), rgb(198, 199, 210), rgb(222, 188, 118)
	local o = CF(at)
	local white = function(l)
		local v = math.clamp(0.72 + l * 0.34, 0, 0.98)
		return Color3.new(v, v * 0.995, math.min(1, v * 1.01))
	end
	-- the floor, stepped, and the long shaft of the tower under it
	disc(96, 4, o * CF(0, -2, 0), W1) disc(104, 4, o * CF(0, -5, 0), W2) disc(90, 60, o * CF(0, -36, 0), W1) disc(98, 4, o * CF(0, -68, 0), W2) disc(82, 260, o * CF(0, -200, 0), W3)
	disc(76, 0.12, o * CF(0, 0.02, 0), GOLD, { ghost = true }) disc(74.8, 0.12, o * CF(0, 0.05, 0), W2, { ghost = true })
	disc(30, 0.12, o * CF(0, 0.08, 0), GOLD, { ghost = true }) disc(29, 0.12, o * CF(0, 0.11, 0), W1, { ghost = true })
	-- twelve pillars for twelve sleepers, some of them broken
	local tops = {}
	for i = 0, 11 do
		local a = R(i * 30 + 15)
		local c = o * CF(math.sin(a) * 42, 0, -math.cos(a) * 42) * CFrame.Angles(0, -a, 0)
		local h = ({ 38, 38, 38, 22, 38, 38, 13, 38, 38, 28, 38, 38 })[i + 1]
		part(V3(7, 2.4, 7), c * CF(0, 1.2, 0), W2) part(V3(5.8, 1.4, 5.8), c * CF(0, 3, 0), W1)
		disc(4.4, h, c * CF(0, 3.6 + h / 2, 0), W1)
		for k = 0, 3 do
			part(V3(0.7, h, 4.9), c * CF(0, 3.6 + h / 2, 0) * CFrame.Angles(0, R(45 * k), 0), W2)
		end
		if h == 38 then
			part(V3(6.4, 1.6, 6.4), c * CF(0, 42.4, 0), W2) part(V3(8, 2, 8), c * CF(0, 44.2, 0), W1)
			tops[i] = c
		else
			part(V3(3.4, 2.6, 3), c * CF(0.5, 4.4 + h, 0.2) * CFrame.Angles(0.3, 0.4, 0.2), W2)
			part(V3(4, 9, 4), c * CF(rng:NextNumber(-7, 7), 1.6, 9) * CFrame.Angles(R(84), rng:NextNumber(0, 3), 0.2), W1)
		end
	end
	for i = 0, 11 do -- the ring they carried
		if tops[i] and tops[(i + 1) % 12] then
			local a, b = tops[i].Position + V3(0, 47, 0), tops[(i + 1) % 12].Position + V3(0, 47, 0)
			part(V3(5.4, 4, (a - b).Magnitude + 2), CFrame.lookAt((a + b) / 2, b), W1)
			part(V3(6.4, 1.2, (a - b).Magnitude + 3), CFrame.lookAt((a + b) / 2, b) * CF(0, 2.5, 0), W2)
		end
	end
	-- the sleepers' tree, drained of colour, grown up through the back of the tower
	K.put("GreatTree", o * CF(0, -30, 78), 1.15, white, nil)
	for i = 1, 9 do -- its roots come over the edge and lie across the floor
		local a = R(118 + i * 13)
		local dir = V3(math.sin(a), 0, -math.cos(a))
		local p = at + dir * 58 + V3(0, -16, 0)
		local reach, wob = rng:NextInteger(6, 8), rng:NextNumber(-0.3, 0.3)
		for k = 1, reach do
			local n = at + dir * (58 - k * 6.2) + V3(math.cos(a) * math.sin(k * 0.9 + i) * 3.4, ({ -3, 3.4, 3.2, 1.6, 0.7, 0.4, 0.2, 0 })[k] , math.sin(a) * math.sin(k * 0.9 + i) * 3.4)
			local w = 4.2 - k * 0.38
			part(V3(w, w, (n - p).Magnitude + w * 0.9), CFrame.lookAt((p + n) / 2, n) * CFrame.Angles(0, 0, 0.78), if k % 2 == 0 then W2 else W3, { name = "Root" })
			p = n
		end
	end
	-- a rail nobody can fall over, open only where the bridge leaves
	for i = 0, 23 do
		local a = R(i * 15 + 7.5)
		if not (i == 0 or i == 23) then
			part(V3(13, 40, 1.4), o * CF(math.sin(a) * 48.6, 18, -math.cos(a) * 48.6) * CFrame.Angles(0, -a, 0), W1, { t = 1 })
			if i % 2 == 1 then
				part(V3(11, 3.4, 1.2), o * CF(math.sin(a) * 47.4, 1.7, -math.cos(a) * 47.4) * CFrame.Angles(0, -a, 0), W2)
			end
		end
	end
	-- the bridge to the last door
	local L = 150
	part(V3(16, 3, L), o * CF(0, -1.5, -46 - L / 2), W1)
	part(V3(10, 0.12, L), o * CF(0, 0.02, -46 - L / 2), W2, { ghost = true })
	for s = -1, 1, 2 do
		part(V3(1.6, 2.6, L), o * CF(s * 7.6, 1.3, -46 - L / 2), W2)
		part(V3(1, 40, L), o * CF(s * 8.2, 18, -46 - L / 2), W1, { t = 1 })
		for i = 0, 5 do
			local c = o * CF(s * 7.6, 0, -58 - i * 25)
			part(V3(2.6, 9, 2.6), c * CF(0, 4.5, 0), W1) part(V3(3.4, 0.9, 3.4), c * CF(0, 9.4, 0), W2)
			local f = part(V3(1.3, 1.9, 1.3), c * CF(0, 11, 0) * CFrame.Angles(0, 0.78, 0), rgb(255, 244, 214), { t = 1, ghost = true, name = "Flame" })
			f:SetAttribute("Size", 1.7) f:AddTag("Fire")
			if i % 2 == 0 then
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness, l.Parent = rgb(255, 236, 200), 22, 0.7, f
			end
		end
	end
	for i = 0, 4 do -- arches that hold it up from below
		disc(6, 90, o * CF(0, -46, -66 - i * 32), W3)
		part(V3(14, 5, 9), o * CF(0, -5, -66 - i * 32), W2)
	end
	-- the door
	local d = o * CF(0, 0, -46 - L - 16)
	disc(52, 4, d * CF(0, -2, 0), W1) disc(46, 70, d * CF(0, -38, 0), W3)
	for s = -1, 1, 2 do
		part(V3(9, 62, 11), d * CF(s * 17.5, 31, -10), W1) part(V3(11, 3, 13), d * CF(s * 17.5, 63, -10), W2) part(V3(11, 5, 13), d * CF(s * 17.5, 2.5, -10), W2)
		part(V3(9, 16, 9), d * CF(s * 17.5, 72, -10), W1)
		part(V3(12.4, 46, 2.4), d * CF(s * 6.3, 23, -11), W2, { name = "Leaf" })
		for k = 0, 2 do
			part(V3(9, 11, 0.8), d * CF(s * 6.3, 8.5 + k * 14, -9.7), W1, { name = "Leaf" })
		end
		part(V3(1, 60, 40), d * CF(s * 23, 28, 0), W1, { t = 1 })
	end
	part(V3(28, 8, 10), d * CF(0, 50, -10), W1) part(V3(32, 3, 12), d * CF(0, 55, -10), W2)
	for i, q in { { 3, 3, 40.6 }, { 7, 6, 36.4 }, { 10, 1.6, 32.6 }, { 2, 2, 30.8 } } do -- the bell worked into it
		part(V3(q[1], q[2], 0.8), d * CF(0, q[3], -9), GOLD, { name = "Emblem" })
	end
	part(V3(0.7, 46, 0.4), d * CF(0, 23, -9.5), rgb(255, 246, 222), { mat = Enum.Material.Neon, ghost = true, name = "Light" })
	local door = part(V3(14, 9, 8), d * CF(0, 4.5, -4), W1, { t = 1, ghost = true, name = "LastDoor" })
	door:SetAttribute("Kind", "ready")
	door:SetAttribute("Label", "Go through the door")
	door:SetAttribute("Info", "The deepest sleeper is on the other side")
	-- a bell to rest at, an anvil, and somewhere for the drifter
	local shrine = K.put("Shrine", o * CF(0, -0.2, 6) * CFrame.Angles(0, math.pi, 0), 1.05, white)
	local s = part(V3(6, 6, 4), shrine:GetPivot() * CF(0, 5, 0), W1, { t = 1, ghost = true, name = "Shrine", into = shrine })
	s:AddTag("Shrine") s:AddTag("Interact")
	s:SetAttribute("Kind", "shrine") s:SetAttribute("Label", "Rest at the last bell")
	for i = 0, 4 do -- a white fire in front of it
		part(V3(0.8, 0.8, 4), o * CF(0, 0.4, -4) * CFrame.Angles(0, R(72 * i), 0) * CF(0, 0, -1.2) * CFrame.Angles(0.25, 0, 0), W3, { ghost = true })
	end
	local core = part(V3(1, 1, 1), o * CF(0, 1, -4), W1, { t = 1, ghost = true })
	core:SetAttribute("Size", 4) core:AddTag("Fire")
	local fl = Instance.new("PointLight")
	fl.Color, fl.Range, fl.Brightness, fl.Parent = rgb(255, 228, 176), 34, 1.4, core
	local av = K.put("Anvil", o * CF(-24, 0, -6) * CFrame.Angles(0, R(60), 0), 1.25, white)
	local ab, as = av:GetBoundingBox()
	av:PivotTo(av:GetPivot() + V3(0, at.Y - (ab.Position.Y - as.Y / 2), 0))
	local an = part(V3(6, 6, 6), o * CF(-24, 3, -6), W1, { t = 1, ghost = true, name = "Anvil" })
	an:AddTag("Interact")
	an:SetAttribute("Kind", "anvil") an:SetAttribute("Label", "Temper your weapon") an:SetAttribute("Info", "Once. One rank better")
	part(V3(1, 1, 1), o * CF(25, 0.6, -5) * CFrame.Angles(0, R(-65), 0), W1, { t = 1, ghost = true, name = "TraderSpot" })
	local rug = part(V3(9, 0.2, 7), o * CF(25, 0.1, -5) * CFrame.Angles(0, R(-65), 0), GOLD, { ghost = true })
	-- soft white air, inside and far below
	local air = part(V3(110, 50, 260), o * CF(0, 26, -70), W1, { t = 1, ghost = true })
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightEmission, e.LightInfluence = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(rgb(255, 250, 236)), 0.6, 0
	e.Rate, e.Lifetime, e.Speed, e.Size = 22, NumberRange.new(5, 9), NumberRange.new(0.3, 1.5), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.3), NumberSequenceKeypoint.new(1, 0) })
	e.SpreadAngle, e.Shape, e.Parent = Vector2.new(180, 180), Enum.ParticleEmitterShape.Box, air
	for i = 1, 26 do
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(80, 420)
		local c = part(V3(rng:NextNumber(90, 190), rng:NextNumber(18, 34), rng:NextNumber(70, 130)), CF(at + V3(math.cos(a) * r, -70 - rng:NextNumber(0, 60), math.sin(a) * r - 60)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), rgb(246, 246, 250), { shape = Enum.PartType.Block, ghost = true, t = 0.25, name = "Cloud" })
		local m = Instance.new("SpecialMesh")
		m.MeshType, m.Parent = Enum.MeshType.Sphere, c
	end
	-- below that, cloud in every direction: nothing to see out there but white
	for i = 0, 8 do
		part(V3(2040, 6, 2040), CF(at + V3((i % 3 - 1) * 2040, -140, (i // 3 - 1) * 2040)), rgb(236, 236, 242), { ghost = true, name = "Cloud" })
	end
	for i = 1, 60 do
		local a, r = i * 2.4, 260 + i * 22
		local w = 130 + (i * 37 % 120)
		local c = part(V3(w * 1.6, 44 + i % 5 * 14, w), CF(at + V3(math.cos(a) * r, -138, math.sin(a) * r)) * CFrame.Angles(0, a, 0), rgb(246, 246, 250), { ghost = true, name = "Cloud" })
		local m = Instance.new("SpecialMesh")
		m.MeshType, m.Parent = Enum.MeshType.Sphere, c
	end
	root.Parent = workspace
	return root
end

---------------------------------------------------------------- the Drowned Sands
function G.sands(C, R0)
	local rng = Random.new(21)
	local W = workspace.World
	local old = W:FindFirstChild("Arena")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Model")
	root.Name = "Arena"
	local K = maker(root, rng)
	local part = K.part
	local OUT = R0 + 150
	local function height(x, z)
		local r = math.sqrt(x * x + z * z)
		local n = math.noise(x / 46, z / 46, 3.1)
		if r <= R0 - 10 then
			return C.Y + math.noise(x / 30, z / 12, 7.7) * 0.7 * math.clamp((r - 40) / 60, 0, 1)
		end
		local k = math.clamp((r - R0 + 10) / 70, 0, 1)
		k = k * k * (3 - 2 * k)
		local top = C.Y + k * (34 + n * 26)
		local f = math.clamp((r - R0 - 75) / 70, 0, 1)
		return top + (-22 - top) * f * f
	end
	local terrain = workspace.Terrain
	local S = 4
	local lo, hi = -24, 84
	local ny = (hi - lo) / S
	local cells = math.ceil(OUT * 2 / S)
	local CH = 40
	for ix = 0, cells - 1, CH do
		for iz = 0, cells - 1, CH do
			local nx, nz = math.min(CH, cells - ix), math.min(CH, cells - iz)
			local x0, z0 = math.floor((C.X - OUT) / S) * S + ix * S, math.floor((C.Z - OUT) / S) * S + iz * S
			local mats, occ = table.create(nx), table.create(nx)
			for i = 1, nx do
				mats[i], occ[i] = {}, {}
				for j = 1, ny do
					mats[i][j], occ[i][j] = table.create(nz, Enum.Material.Air), table.create(nz, 0)
				end
				for k = 1, nz do
					local h = height(x0 + (i - 0.5) * S - C.X, z0 + (k - 0.5) * S - C.Z)
					for j = 1, ny do
						local o = math.clamp((h - (lo + (j - 1) * S)) / S, 0, 1)
						if o > 0 then
							mats[i][j][k], occ[i][j][k] = Enum.Material.Sand, o
						end
					end
				end
			end
			terrain:WriteVoxels(Region3.new(V3(x0, lo, z0), V3(x0 + nx * S, hi, z0 + nz * S)), S, mats, occ)
		end
		task.wait()
	end
	local function on(x, z)
		return C.Y + (height(x, z) - C.Y)
	end
	for i = 0, 47 do -- nobody leaves
		local a = i / 48 * math.pi * 2
		part(V3(R0 * 0.14, 130, 2), CF(C + V3(math.cos(a) * (R0 + 24), 60, math.sin(a) * (R0 + 24))) * CFrame.Angles(0, -a + math.pi / 2, 0), rgb(0, 0, 0), { t = 1, name = "Rim" }).CastShadow = false
	end
	local pale = function(l)
		return rgb(74, 72, 92):Lerp(rgb(172, 160, 158), math.clamp(l, 0, 1))
	end
	local function prop(name, a, r, s, lean, sink, yaw)
		local x, z = math.cos(a) * r, math.sin(a) * r
		return K.put(name, CF(C.X + x, on(x, z) - sink, C.Z + z) * CFrame.Angles(0, yaw or -a - math.pi / 2, 0) * CFrame.Angles(lean, 0, lean * 0.6), s, if name == "Bell" then nil else pale)
	end
	-- bells that rang once and fell; half of each is under the sand
	prop("Bell", 0.5, 176, 3.4, 0.62, 12) prop("Bell", 2.5, 188, 2.4, -0.8, 8) prop("Bell", 3.7, 164, 1.7, 1.1, 3) prop("Bell", 5.5, 196, 4.4, 0.4, 20)
	-- old kings, buried to the chest
	prop("Statue", 1.15, R0 + 4, 7, 0.12, 26) prop("Statue", 2.05, R0 + 8, 8, -0.1, 34) prop("Statue", 4.25, R0 + 2, 6, 0.16, 20) prop("Statue", 0.0, R0 + 12, 8, 0.08, 36)
	for i = 0, 8 do
		prop("Arch", i * 0.698 + 0.33, R0 - 34 + (i % 3) * 14, 2.4 + (i % 2) * 0.8, (i % 3 - 1) * 0.16, 5)
	end
	for i = 0, 13 do
		prop(({ "RockA", "RockB", "RockC" })[i % 3 + 1], i * 0.449 + 0.1, rng:NextNumber(150, R0 - 14), rng:NextNumber(1, 2.4), 0.1, 2, rng:NextNumber(0, 6))
	end
	K.put("Cathedral", CF(C + V3(0, -10, -R0 - 96)), 4.6, pale)
	-- the waking ring: twelve lamps, dark until somebody walks between them
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2 + 0.26
		local p = C + V3(math.cos(a) * 96, 0, math.sin(a) * 96)
		local c = CF(p) * CFrame.Angles(0, -a, 0)
		part(V3(4.4, 3, 4.4), c * CF(0, 0.6, 0), rgb(74, 72, 92)) part(V3(2, 13, 2), c * CF(0, 7, 0) * CFrame.Angles(0, 0, 0.06), rgb(96, 92, 108)) part(V3(4, 1, 4), c * CF(-0.4, 13.6, 0), rgb(74, 72, 92))
		local b = part(V3(2.3, 3, 2.3), c * CF(-0.4, 15.6, 0) * CFrame.Angles(0, 0.78, 0), rgb(52, 50, 62), { ghost = true, name = "Lamp" })
		b:AddTag("ArenaLamp")
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Enabled, l.Parent = rgb(140, 190, 255), 60, 1.7, false, b
	end
	part(Vector3.one * 340, CF(C + V3(260, 620, -1500)), rgb(226, 234, 255), { shape = Enum.PartType.Ball, ghost = true, mat = Enum.Material.Neon, name = "Moon" })
	local air = part(V3(R0 * 1.6, 16, R0 * 1.6), CF(C + V3(0, 8, 0)), rgb(0, 0, 0), { t = 1, ghost = true, name = "Air" })
	local e = Instance.new("ParticleEmitter") -- sand on the wind
	e.Texture, e.Color, e.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(214, 190, 170)), 0.8
	e.Rate, e.Lifetime, e.Speed, e.Size = 26, NumberRange.new(4, 7), NumberRange.new(2, 6), NumberSequence.new(9, 20)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.9), NumberSequenceKeypoint.new(1, 1) })
	e.Acceleration, e.SpreadAngle, e.Shape, e.Parent = V3(5, 0.2, 2), Vector2.new(180, 180), Enum.ParticleEmitterShape.Box, air
	root.Parent = W
	return root
end
return G
