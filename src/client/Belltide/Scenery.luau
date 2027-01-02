-- The living world on this client: time of day, the edge of the night, rain, loot on the ground, chest lids.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local Cover = require(script.Parent:WaitForChild("Cover"))
local state = RS:WaitForChild("RunState")
local rgb = Color3.fromRGB

local S = {}
local bin = Instance.new("Folder")
bin.Name = "Scenery"
bin.Parent = workspace

------------------------------------------------------------------- time of day
local atmo = Lighting:WaitForChild("Atmosphere")
local grade = Lighting:FindFirstChildWhichIsA("ColorCorrectionEffect")
local clouds = workspace.Terrain:FindFirstChildWhichIsA("Clouds")
local plr = game:GetService("Players").LocalPlayer
local function inHall()
	return plr:GetAttribute("Hall") == true
end
local LOOK = {
	-- inside: one fire, a few candles, and the dark between them. The numbers were matched to a picture, see tools/hubcheck.py
	nave = { t = 18.7, b = 1.1, amb = rgb(38, 42, 54), out = rgb(70, 76, 104), e = 0.25, air = rgb(96, 100, 128), decay = rgb(60, 56, 84), den = 0.2, haze = 0.8, tint = rgb(255, 250, 244), sat = -0.04, con = 0.1, cl = rgb(150, 150, 184), cov = 0.62 },
	hub = { t = 9.4, b = 0.9, amb = rgb(28, 37, 41), out = rgb(104, 118, 122), e = 0.04, air = rgb(84, 104, 118), decay = rgb(44, 58, 68), den = 0.46, haze = 2.4, tint = rgb(240, 252, 244), sat = -0.16, con = 0.14, cl = rgb(172, 182, 184), cov = 0.86 },
	cliff = { t = 9.4, b = 1.3, amb = rgb(74, 82, 88), out = rgb(128, 136, 140), e = 0.06, air = rgb(152, 168, 174), decay = rgb(98, 112, 120), den = 0.4, haze = 2.4, tint = rgb(246, 252, 248), sat = -0.1, con = 0.1, cl = rgb(166, 176, 180), cov = 0.84 },
	hall = { t = 18.7, b = 1.5, amb = rgb(60, 60, 86), out = rgb(120, 118, 158), e = 0.06, air = rgb(92, 84, 116), decay = rgb(64, 50, 86), den = 0.3, haze = 1.7, tint = rgb(248, 242, 255), sat = -0.1, con = 0.13, cl = rgb(150, 132, 160), cov = 0.62 },
	lobby = { t = 17.72, b = 2.4, amb = rgb(74, 70, 104), out = rgb(112, 104, 140), e = 0.1, air = rgb(190, 170, 196), decay = rgb(120, 90, 130), den = 0.34, haze = 2.2, tint = rgb(255, 240, 236), sat = 0, con = 0.06, cl = rgb(200, 180, 206), cov = 0.7 },
	proving = { t = 15.9, b = 2.6, amb = rgb(96, 98, 118), out = rgb(140, 140, 158), e = 0.05, air = rgb(176, 184, 204), decay = rgb(120, 126, 160), den = 0.22, haze = 1.3, tint = rgb(250, 248, 246), sat = -0.04, con = 0.08, cl = rgb(190, 192, 206), cov = 0.7 },
	day1 = { t = 15.9, b = 2.7, amb = rgb(108, 108, 114), out = rgb(146, 145, 148), e = 0.12, air = rgb(168, 163, 150), decay = rgb(92, 94, 106), den = 0.36, haze = 2.3, tint = rgb(255, 247, 234), sat = -0.12, con = 0.1, cl = rgb(150, 146, 142), cov = 0.84 },
	day2 = { t = 16.6, b = 2.6, amb = rgb(110, 100, 100), out = rgb(140, 128, 126), e = 0.1, air = rgb(172, 136, 108), decay = rgb(98, 62, 58), den = 0.36, haze = 2.4, tint = rgb(255, 240, 224), sat = -0.1, con = 0.14, cl = rgb(142, 114, 102), cov = 0.84 },
	dream = { t = 17.35, b = 2.4, amb = rgb(96, 90, 108), out = rgb(124, 114, 130), e = 0.06, air = rgb(178, 152, 144), decay = rgb(108, 82, 110), den = 0.28, haze = 1.8, tint = rgb(255, 244, 232), sat = -0.06, con = 0.11, cl = rgb(158, 134, 134), cov = 0.84 },
	spire = { t = 12.4, b = 2.3, amb = rgb(176, 176, 186), out = rgb(196, 196, 206), e = 0.12, air = rgb(244, 244, 248), decay = rgb(226, 228, 240), den = 0.46, haze = 7, tint = rgb(255, 254, 250), sat = -0.18, con = 0.06, cl = rgb(255, 255, 255), cov = 0.86 },
	dawn = { t = 6.6, b = 3, amb = rgb(140, 126, 130), out = rgb(176, 156, 150), e = 0.16, air = rgb(255, 208, 160), decay = rgb(226, 140, 110), den = 0.3, haze = 1.9, tint = rgb(255, 246, 230), sat = 0.1, con = 0.08, cl = rgb(255, 200, 160), cov = 0.5 },
	dusk = { t = 17.7, b = 2, amb = rgb(98, 92, 110), out = rgb(130, 122, 140), e = 0.2, air = rgb(112, 92, 112), decay = rgb(62, 44, 74), den = 0.36, haze = 2.1, tint = rgb(246, 238, 246), sat = -0.12, con = 0.15, cl = rgb(104, 86, 108), cov = 0.84 },
	night = { t = 21, b = 2.6, amb = rgb(104, 108, 132), out = rgb(134, 140, 168), e = 0.12, air = rgb(58, 64, 90), decay = rgb(30, 32, 58), den = 0.36, haze = 2, tint = rgb(236, 240, 252), sat = -0.12, con = 0.16, cl = rgb(84, 90, 122), cov = 0.8 },
	final = { t = 20.6, b = 2.8, amb = rgb(120, 110, 152), out = rgb(148, 134, 182), e = 0.12, air = rgb(102, 72, 134), decay = rgb(66, 34, 96), den = 0.34, haze = 2.2, tint = rgb(242, 235, 252), sat = -0.02, con = 0.14, cl = rgb(122, 92, 156), cov = 0.72 },
}
------------------------------------------------------------------- the dream the island is in: ground, trees, stone and sky
local Shifts = D.Realm.Shifts
local function dreamLook() -- nil in the hall and the test zone, which are always themselves
	local s = not inHall() and not plr:GetAttribute("Test") and Shifts[state:GetAttribute("Shift") or ""]
	return s and s.look or nil
end
local FORCE = { day1 = 1, day2 = 0.8, dusk = 0.62, night = 0.5, lobby = 0.6 }
local mixed = {}
local function lookFor(key)
	local L, T, f = LOOK[key], dreamLook(), FORCE[key]
	if not T or not f then
		return L
	end
	local id = key .. state:GetAttribute("Shift")
	if not mixed[id] then
		local M = table.clone(L)
		local k = T.k * f
		local dark = if key == "night" then 0.5 elseif key == "dusk" then 0.25 else 0
		local function mix(a, b, q)
			return a:Lerp(b:Lerp(rgb(0, 0, 0), dark), q)
		end
		M.air, M.decay, M.cl = mix(L.air, T.air, k), mix(L.decay, T.decay, k), mix(L.cl, T.cl, k)
		M.amb, M.out = L.amb:Lerp(T.air, 0.3 * k), L.out:Lerp(T.air, 0.3 * k)
		M.tint = L.tint:Lerp(T.tint, math.min(1, k + 0.2))
		M.sat, M.haze, M.den = L.sat + T.sat * f, L.haze + (T.haze - L.haze) * k, L.den + (T.den - L.den) * k
		mixed[id] = M
	end
	return mixed[id]
end
local terrain, ownGround = workspace.Terrain, {}
local painted
local function paintGround()
	local look = dreamLook()
	local T = if look then look.ground elseif inHall() or plr:GetAttribute("Test") then ownGround else D.Realm.Calm
	if T == painted then
		return
	end
	painted = T
	for name in Shifts.Frost.look.ground do
		local m = Enum.Material[name]
		ownGround[name] = ownGround[name] or terrain:GetMaterialColor(m)
		terrain:SetMaterialColor(m, T[name] or ownGround[name])
	end
end
local own = {} -- [part] = its first colour
local paintN = 0
local function paintWorld()
	paintN += 1
	local n = paintN
	local s = Shifts[state:GetAttribute("Shift") or ""]
	local T = s and s.look
	local clock = os.clock()
	for p in own do
		if not p.Parent then
			own[p] = nil
		end
	end
	local function set(p, col, amount)
		if col == nil and own[p] == nil then
			return
		end
		own[p] = own[p] or { p.Color, p:IsA("PartOperation") and p.UsePartColor }
		if p:IsA("PartOperation") then
			p.UsePartColor = if col then true else own[p][2]
		end
		p.Color = if col then own[p][1]:Lerp(col, amount) else own[p][1]
	end
	local function hash(p)
		return math.floor(math.abs(p.Position.X * 7.3 + p.Position.Z * 3.1))
	end
	for _, g in workspace.World:GetChildren() do
		local stone, wood = g.Name == "Stone" or g.Name == "Coast", g.Name == "Forest" or g.Name == "Shift"
		if stone or wood or D.POI[g.Name] then
			for _, p in g:GetDescendants() do
				if p:IsA("BasePart") then
					local name = if p.Parent:IsA("Model") then p.Parent.Name else ""
					if name:find("^Pine") then
						if p.Name ~= "bark" then -- the top boughs catch the light
							local c = T and T.pine[math.floor(math.abs(p.Parent:GetPivot().X * 7.3 + p.Parent:GetPivot().Z * 3.1)) % #T.pine + 1]
							set(p, if c and p.Name == "bloom" then c:Lerp(rgb(214, 196, 150), 0.2) else c, 0.92)
						end
					elseif name:find("^Gold") then
						set(p, if p.Name == "bark" or p.Name == "Trunk" then nil else T and T.gold[hash(p) % #T.gold + 1], 1)
					elseif name == "DeadTree" then
						set(p, T and T.dead, 1)
					elseif stone or name:find("^Rock") or (g.Name == "Forest" and (p:IsA("Part") or p.Name:find("^Crag"))) then
						set(p, T and T.stone, 0.62)
					end
				end
				if os.clock() - clock > 0.004 then
					task.wait()
					if n ~= paintN then
						return
					end
					clock = os.clock()
				end
			end
		end
	end
end
state:GetAttributeChangedSignal("Shift"):Connect(function()
	task.wait(1.5) -- the new land is still arriving
	paintWorld()
	task.wait(5)
	paintWorld()
end)
task.delay(6, paintWorld)

local cur
local function wanted()
	if inHall() then
		local q = workspace.CurrentCamera.Focus.Position - D.Hall.origin -- where you are, not where the view hangs behind you
		local x, z = math.abs(q.X), math.abs(q.Z)
		if (q + D.Hall.origin - D.Hub.origin).Magnitude < 700 then
			return if q.Z + D.Hall.origin.Z < D.Hub.origin.Z - 186 then "cliff" else "hub"
		end
		return if q.Y < 58 and (x * x + z * z < 57 * 57 or x < 84 and z < 24 or x < 11 and q.Z < 0 and z < 68) then "nave" else "hall"
	elseif plr:GetAttribute("Test") then
		return "proving"
	end
	local ph, st = state:GetAttribute("Phase"), state:GetAttribute("Stage") or 0
	if plr:GetAttribute("Dream") then
		return "dream"
	elseif ph == "final" and state:GetAttribute("Woke") then
		return "dawn"
	elseif ph == "final" and state:GetAttribute("Spire") then
		return "spire"
	elseif ph == "final" then
		return "final"
	elseif ph == "day" then
		if state:GetAttribute("BossUp") or st == 4 then
			return "night"
		elseif st == 3 then
			return "dusk"
		end
		return if st == 5 or state:GetAttribute("Day") == 2 then "day2" else "day1"
	end
	return "lobby"
end
local NightTree = require(script.Parent:WaitForChild("NightTree")) -- the violet tree on the horizon

-- the far sea is one flat colour taken from the air, so it never shows a seam at night
local outer = {}
task.spawn(function()
	for _, p in workspace:WaitForChild("World"):GetDescendants() do
		if (p.Name == "OuterSea" or p.Name == "SeaTop") and p:IsA("BasePart") then
			p.Material, p.CastShadow, p.Reflectance, p.Transparency = Enum.Material.SmoothPlastic, false, 0, 0
			table.insert(outer, p)
		end
	end
end)
local seaAcc = 9

-- the horizon: rings of haze that travel with the eye, so sea and sky never meet in a hard line
local haze = {}
do
	local N = 60
	local rows = { { 2850, -30, 51.2, 0.05 } }
	for k = 1, 17 do -- each a little thinner than the one below
		local a = k / 18
		table.insert(rows, { 2850, 28 + 23 * k, 51 + 23 * k, 0.05 + 0.95 * a * a * (3 - 2 * a) ^ 0.5 / 1 })
	end
	for _, b in rows do
		for i = 1, N do
			local p = Instance.new("Part")
			p.Name = "Haze"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material, p.Transparency = Enum.Material.Neon, b[4]
			p.Size = Vector3.new(2 * b[1] * math.tan(math.pi / N), b[3] - b[2], 0.05)
			haze[p] = CFrame.Angles(0, i / N * 2 * math.pi, 0) * CFrame.new(0, (b[2] + b[3]) / 2, -b[1])
			p.CFrame = haze[p]
			p.Parent = bin
		end
	end
end
local hazeAt
local function horizon(col, overcast)
	local eye = workspace.CurrentCamera.CFrame.Position
	local hide = eye.Y > 330 and eye.Z < -8200 -- the spire has clouds of its own
	local at = Vector3.new(eye.X, if hide then -2000 else 0, eye.Z)
	if not hazeAt or (hazeAt - at).Magnitude > 6 then
		hazeAt = at
		local ps, cf = {}, {}
		for p, c in haze do
			table.insert(ps, p)
			table.insert(cf, CFrame.new(at) * c)
		end
		workspace:BulkMoveTo(ps, cf, Enum.BulkMoveMode.FireCFrameChanged)
	end
	local grey = (col.R + col.G + col.B) / 3
	col = col:Lerp(Color3.new(grey, grey, grey), 0.5)
	-- one side of the sky is always breaking open: gold where the sun is, gloom behind you
	local sun = Lighting:GetSunDirection()
	local low = if overcast then 0 else math.clamp((sun.Y + 0.12) * 6, 0, 1)
	local flat = Vector3.new(sun.X, 0, sun.Z).Unit
	for p, c in haze do
		local q = c.Position
		local to = Vector3.new(q.X, 0, q.Z).Unit:Dot(flat)
		local warm = math.clamp(to * 0.5 + 0.5, 0, 1) ^ 5 * low
		local k = if overcast then 0.56 else 0.72 + 0.24 * warm
		p.Color = Color3.new(col.R * k, col.G * k, col.B * k):Lerp(rgb(236, 190, 132), warm * 0.42)
	end
end
S.pulse = 0 -- brief desaturation for perfect dodges
local wet = 0
local was, flicker
local bridgeGone = false
local function hideBridge(gone) -- the bridge of the dream hangs in the open sky, in sight of the cliff
	bridgeGone = gone
	for _, p in workspace.Dream:GetDescendants() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = if gone then 1 else 0
		end
	end
end
local function light(dt)
	NightTree.step(dt, not inHall(), bin)
	paintGround()
	local place = wanted()
	local overcast = place == "hub" or place == "cliff"
	if overcast ~= bridgeGone then
		hideBridge(overcast)
		workspace.GlobalWind = if overcast then Vector3.new(9, 0, 4) else Vector3.zero -- the clouds drift
	end
	local L = lookFor(place)
	if not cur or inHall() ~= was then -- no slow fade between places
		cur = table.clone(L)
		was = inHall()
	end
	local a = 1 - math.exp(-dt * (if inHall() then 2.2 else 0.9))
	for k, v in L do
		if typeof(v) == "Color3" then
			cur[k] = cur[k]:Lerp(v, a)
		else
			cur[k] += (v - cur[k]) * a
		end
	end
	Lighting.ClockTime, Lighting.Brightness = cur.t, cur.b
	Lighting.EnvironmentDiffuseScale = if place == "nave" or place == "hub" then 0.03 else 0.12 -- the sky does not light a room
	Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ExposureCompensation = cur.amb, cur.out, cur.e
	atmo.Color, atmo.Decay, atmo.Density, atmo.Haze = cur.air, cur.decay, cur.den + wet * 0.12, cur.haze
	seaAcc += dt
	if seaAcc > 1 then
		local arena = workspace.World:FindFirstChild("Arena")
		for _, p in if arena then arena:GetChildren() else {} do
			if p:IsA("BasePart") and p.Material == Enum.Material.Neon and p.Size.Y > 300 then
				p.LocalTransparencyModifier = if state:GetAttribute("Phase") == "final" then 0 else 1
			end
		end
		seaAcc = 0
		local deep = cur.air:Lerp(rgb(20, 30, 42), 0.68)
		terrain.WaterColor = deep
		horizon(cur.air:Lerp(cur.cl, 0.25), overcast)
		for _, p in outer do
			p.Color = deep
		end
	end
	if hazeAt and (Vector3.new(workspace.CurrentCamera.CFrame.X, hazeAt.Y, workspace.CurrentCamera.CFrame.Z) - hazeAt).Magnitude > 60 then
		horizon(cur.air:Lerp(cur.cl, 0.25), overcast)
	end
	if clouds then
		clouds.Color, clouds.Cover = cur.cl, cur.cov
	end
	S.pulse = math.max(0, S.pulse - dt * 2.2)
	if grade then
		grade.TintColor = cur.tint:Lerp(rgb(120, 196, 232), wet * 0.55)
		grade.Saturation = cur.sat - S.pulse * 0.75 - wet * 0.2
		grade.Contrast = cur.con + S.pulse * 0.12
	end
end

------------------------------------------------------------------- the tide: the edge of the night, mist that stands up round the circle
local N, W, TALL = 44, 26, 52 -- pieces, studs each, height
local post, veil = {}, {}
for i = 0, N do
	post[i] = Instance.new("Attachment")
	post[i].Parent = workspace.Terrain
end
for i = 1, N do
	local m = Instance.new("Beam")
	m.Attachment0, m.Attachment1, m.Segments = post[i - 1], post[i], 1
	m.Texture, m.TextureMode, m.TextureLength, m.TextureSpeed = "rbxassetid://79175088850912", Enum.TextureMode.Stretch, 0.25, 0
	m.Color = ColorSequence.new(rgb(112, 176, 214))
	m.LightEmission, m.LightInfluence, m.Brightness = 0.35, 0, 1
	m.Transparency = NumberSequence.new(0.12)
	m.Width0, m.Width1, m.Enabled = TALL, TALL, false
	m.Parent = workspace.Terrain
	veil[i] = m
end
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances = { workspace.Terrain }
local acc, phase = 0, 0
local function tideWall(dt, pos)
	phase += dt
	acc += dt
	if acc < 1 / 30 then
		return
	end
	acc = 0
	local x, z, r = Hud.tideNow()
	local off = Vector3.new(pos.X - x, 0, pos.Z - z)
	local show = state:GetAttribute("Phase") == "day" and not inHall() and math.abs(off.Magnitude - r) < 520
	local wide = if r < 520 then math.max(W, 6.283 * r / N) else W -- near by, the ring is always closed: the pieces stretch
	local count = if show then math.clamp(math.ceil(6.283 * r / wide - 0.01), 1, N) else 0
	for i = 1, N do
		veil[i].Enabled = i <= count
	end
	if not show then
		return
	end
	local da = if r < 520 then 6.283 / count else W / r
	local tile = da * r / 104 -- how much of the picture one piece shows
	local first = math.floor(math.atan2(off.Z, off.X) / da) - count // 2
	for i = 0, count do
		local n = first + i
		local a = n * da
		local px, pz = x + math.cos(a) * r, z + math.sin(a) * r
		local hit = workspace:Raycast(Vector3.new(px, 520, pz), Vector3.new(0, -620, 0), ray)
		local g = math.max(hit and hit.Position.Y or 0, -2)
		local along = Vector3.new(-math.sin(a), 0, math.cos(a))
		post[i].CFrame = CFrame.fromMatrix(Vector3.new(px, g + TALL / 2 - 4, pz), along, Vector3.yAxis)
		if i > 0 then
			veil[i].TextureLength = tile
			veil[i]:SetTextureOffset(((n - 1) * tile + phase * 0.02) % 1)
		end
	end
end

------------------------------------------------------------------- rain
local sky = Instance.new("Part")
sky.Size, sky.Transparency, sky.Anchored, sky.CanCollide, sky.CanQuery, sky.CanTouch = Vector3.new(90, 1, 90), 1, true, false, false, false
sky.Parent = bin
local rain = Instance.new("ParticleEmitter")
rain.Texture = "rbxasset://textures/particles/sparkles_main.dds"
rain.Color, rain.LightEmission = ColorSequence.new(rgb(176, 214, 236)), 0.5
rain.Size, rain.Squash = NumberSequence.new(0.35), NumberSequence.new(2.6)
rain.Transparency, rain.Lifetime = NumberSequence.new(0.45), NumberRange.new(0.5, 0.6)
rain.Speed, rain.EmissionDirection, rain.SpreadAngle = NumberRange.new(95, 110), Enum.NormalId.Bottom, Vector2.new(3, 3)
rain.Orientation = Enum.ParticleOrientation.VelocityParallel
rain.Rate = 0
rain.Parent = sky

------------------------------------------------------------------- what the dream breathes out: snow, ash, spores, lights in the mist
local air = Instance.new("Part")
air.Size, air.Transparency, air.Anchored, air.CanCollide, air.CanQuery, air.CanTouch = Vector3.new(130, 56, 130), 1, true, false, false, false
air.Parent = bin
local drift = {}
for id, w in {
	snow = { { rgb(255, 255, 255), 0.3, 260, NumberRange.new(9, 15), Enum.NormalId.Bottom, 24, 4.5, 0.35, Vector3.new(5, 0, 2) } },
	ash = { { rgb(150, 136, 134), 0.26, 90, NumberRange.new(4, 7), Enum.NormalId.Bottom, 40, 6, 0, Vector3.new(4, 0, 0) }, { rgb(255, 138, 54), 0.2, 80, NumberRange.new(4, 11), Enum.NormalId.Top, 40, 3.4, 1, Vector3.new(3, 2, 1) } },
	spore = { { rgb(255, 150, 160), 0.24, 90, NumberRange.new(1, 3), Enum.NormalId.Top, 180, 7, 0.8, Vector3.new(0.6, 0.2, 0.4) }, { rgb(214, 60, 84), 0.4, 26, NumberRange.new(2, 4), Enum.NormalId.Bottom, 60, 7, 0.1, Vector3.new(1, 0, 0) } },
	mist = { { rgb(140, 246, 232), 0.22, 70, NumberRange.new(1, 3), Enum.NormalId.Top, 70, 7, 1, Vector3.new(0, 0.5, 0) } },
} do
	drift[id] = {}
	for _, v in w do
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Shape = "rbxasset://textures/particles/sparkles_main.dds", Enum.ParticleEmitterShape.Box
		e.Color, e.Size, e.LightEmission, e.LightInfluence = ColorSequence.new(v[1]), NumberSequence.new(v[2]), v[8], 1 - v[8]
		e.Speed, e.EmissionDirection, e.SpreadAngle, e.Lifetime, e.Acceleration = v[4], v[5], Vector2.new(v[6], v[6]), NumberRange.new(v[7] * 0.7, v[7]), v[9]
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) })
		e.Rate = 0
		e.Parent = air
		table.insert(drift[id], { e, v[3] })
	end
end
local function breathe(on)
	local T = on and dreamLook()
	for id, list in drift do
		for _, v in list do
			v[1].Rate = if T and T.weather == id then v[2] else 0
		end
	end
	air.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position + Vector3.new(0, 12, 0))
	for _, p in CS:GetTagged("Pulse") do
		p.Transparency = 0.1 + 0.3 * math.abs(math.sin(os.clock() * 1.6)) ^ 3
	end
end

------------------------------------------------------------------- weapons lying in the world
local shown = {}
-- an echo: a small bell of light over the place where something great fell. Only its owner can see it
local function showEcho(d)
	if shown[d] or d:GetAttribute("For") ~= plr.UserId then
		return
	end
	local color = D.Gifts[d:GetAttribute("Gift") or "mixed"].color:Lerp(D.Colors.gold, 0.35)
	local bell = {}
	local w = Instance.new("Part")
	w.Size, w.Transparency, w.Anchored, w.CanCollide, w.CanQuery, w.CastShadow = Vector3.one, 1, true, false, false, false
	w.CFrame = CFrame.new(d.Position)
	local function bit(size, y, shape, tr)
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material, p.Transparency = size, color, Enum.Material.Neon, tr
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Shape = shape
		p.Parent = w
		bell[p] = CFrame.new(0, y, 0) * (if shape == Enum.PartType.Cylinder then CFrame.Angles(0, 0, math.rad(90)) else CFrame.identity)
	end
	bit(Vector3.new(1.5, 1.5, 1.5), 0.55, Enum.PartType.Ball, 0.1)
	bit(Vector3.new(1.1, 1.7, 1.7), 0, Enum.PartType.Cylinder, 0.1)
	bit(Vector3.new(0.22, 2.5, 2.5), -0.6, Enum.PartType.Cylinder, 0)
	bit(Vector3.new(0.5, 0.5, 0.5), -0.95, Enum.PartType.Ball, 0)
	bit(Vector3.new(0.45, 0.45, 0.45), 1.5, Enum.PartType.Ball, 0)
	local beam = Instance.new("Part")
	beam.Size, beam.CFrame, beam.Transparency = Vector3.one, CFrame.new(d.Position), 1
	beam.Anchored, beam.CanCollide, beam.CanQuery, beam.CastShadow = true, false, false, false
	local lo, hi = Instance.new("Attachment"), Instance.new("Attachment")
	lo.Position, hi.Position = Vector3.new(0, -3, 0), Vector3.new(0, 70, 0)
	lo.Parent, hi.Parent = beam, beam
	for k, q in { { 4, 0.6 }, { 1, 0.2 } } do -- tall enough to find again from the next hill
		local ray = Instance.new("Beam")
		ray.Attachment0, ray.Attachment1, ray.FaceCamera, ray.LightEmission, ray.LightInfluence = lo, hi, true, 0.8, 0
		ray.Width0, ray.Width1 = q[1], q[1] * 0.3
		ray.Texture, ray.TextureMode, ray.TextureSpeed = RS.Assets.Fx:GetAttribute("ribbon"), Enum.TextureMode.Stretch, 0.2
		ray.Color = ColorSequence.new(if k == 1 then color else color:Lerp(Color3.new(1, 1, 1), 0.5))
		ray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.06, q[2]), NumberSequenceKeypoint.new(0.4, q[2] + 0.25), NumberSequenceKeypoint.new(1, 1) })
		ray.Parent = beam
	end
	w.Parent, beam.Parent = bin, bin
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, 22, 2.6
	l.Parent = w
	shown[d] = { w = w, rel = bell, beam = beam, pos = d.Position, mid = 0 }
end
local function showDrop(d)
	if d:GetAttribute("Kind") == "echo" then
		showEcho(d)
		return
	end
	if d:GetAttribute("Kind") ~= "weapon" or shown[d] then
		return
	end
	local src = RS.Assets.Weapons:FindFirstChild(d:GetAttribute("Weapon"))
	if not src then
		return
	end
	local color = D.Rarity[d:GetAttribute("Rarity") or 1].color
	local w = src:Clone()
	local rel = {}
	for _, p in w:GetChildren() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			rel[p] = src.CFrame:ToObjectSpace(p.CFrame)
		end
	end
	w.Anchored, w.CanCollide, w.CanQuery = true, false, false
	w.Parent = bin
	local beam = Instance.new("Part")
	beam.Size, beam.CFrame, beam.Transparency = Vector3.one, CFrame.new(d.Position), 1
	beam.Anchored, beam.CanCollide, beam.CanQuery, beam.CastShadow = true, false, false, false
	local rank = d:GetAttribute("Rarity") or 1 -- the better the find, the taller its light
	local lo, hi = Instance.new("Attachment"), Instance.new("Attachment")
	lo.Position, hi.Position = Vector3.new(0, -2.4, 0), Vector3.new(0, 3 + rank * 6, 0)
	lo.Parent, hi.Parent = beam, beam
	for k, q in { { 1.5, 0.62 }, { 0.35, 0.25 } } do
		local ray = Instance.new("Beam")
		ray.Attachment0, ray.Attachment1, ray.FaceCamera, ray.LightEmission, ray.LightInfluence = lo, hi, true, 0.7, 0
		ray.Width0, ray.Width1 = q[1], q[1] * 0.25
		ray.Texture, ray.TextureMode, ray.TextureSpeed = RS.Assets.Fx:GetAttribute("ribbon"), Enum.TextureMode.Stretch, 0.25
		ray.Color = ColorSequence.new(if k == 1 then color else color:Lerp(Color3.new(1, 1, 1), 0.4))
		ray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, q[2]), NumberSequenceKeypoint.new(0.5, q[2] + 0.2), NumberSequenceKeypoint.new(1, 1) })
		ray.Parent = beam
	end
	beam.Parent = bin
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, 14, 2
	l.Parent = w
	shown[d] = { w = w, rel = rel, beam = beam, pos = d.Position, mid = (src:GetAttribute("Tip") or 4) / 2 }
end
local function hideDrop(d)
	local s = shown[d]
	if s then
		s.w:Destroy()
		s.beam:Destroy()
		shown[d] = nil
	end
end
CS:GetInstanceAddedSignal("Interact"):Connect(showDrop)
CS:GetInstanceRemovedSignal("Interact"):Connect(hideDrop)
for _, d in CS:GetTagged("Interact") do
	task.spawn(showDrop, d)
end

-- chest lids swing on their back edge
local function chest(c)
	local lid = c.Parent:WaitForChild("Lid", 5)
	if not lid then
		return
	end
	local home = lid:GetPivot()
	local cf, size = lid:GetBoundingBox()
	local hinge = c.CFrame.Rotation + (cf.Position - c.CFrame.UpVector * size.Y / 2 + c.CFrame.LookVector * math.min(size.Z, size.X) / 2)
	local rel = hinge:ToObjectSpace(home)
	local v = Instance.new("NumberValue")
	v.Changed:Connect(function(a)
		lid:PivotTo(hinge * CFrame.Angles(math.rad(-a), 0, 0) * rel)
	end)
	local function set()
		local open = c:GetAttribute("Open")
		TweenService:Create(v, TweenInfo.new(if open then 0.6 else 0.2, if open then Enum.EasingStyle.Back else Enum.EasingStyle.Quad), { Value = if open then 78 else 0 }):Play()
	end
	c:GetAttributeChangedSignal("Open"):Connect(set)
	if c:GetAttribute("Open") then
		set()
	end
end
CS:GetInstanceAddedSignal("Chest"):Connect(chest)
for _, c in CS:GetTagged("Chest") do
	task.spawn(chest, c)
end

------------------------------------------------------------------- see-through scenery between the camera and the player
local trees = {} -- [model]
local function addTree(m)
	if m:IsA("Model") and (m.Name:find("^Pine") or m.Name:find("^Gold") or m.Name == "GreatTree") then
		local _, size = m:GetBoundingBox()
		if size.Y > 1 then
			trees[m] = { pos = m:GetPivot().Position, r = math.max(size.X, size.Z) * 0.45, h = size.Y }
		end
	end
end
for _, m in workspace:WaitForChild("World"):GetDescendants() do
	addTree(m)
end
workspace.World.DescendantAdded:Connect(function(m) -- the island changes between runs
	if m:IsA("Model") then
		task.delay(1, addTree, m)
	end
end)
workspace.World.DescendantRemoving:Connect(function(m)
	trees[m] = nil
end)
local faded = {} -- [part] = amount
local over = OverlapParams.new()
over.FilterType = Enum.RaycastFilterType.Include
over.FilterDescendantsInstances = { workspace.World, workspace:WaitForChild("Hall"):WaitForChild("Props") }
local fadeAcc = 0
function S.clear(dt, from, to)
	fadeAcc += dt
	if fadeAcc < 1 / 20 then
		return
	end
	local step = fadeAcc * 6
	fadeAcc = 0
	local want = {}
	local d = to - from
	if d.Magnitude > 2 then
		local len = d.Magnitude - 1.5
		for _, p in workspace:GetPartBoundsInBox(CFrame.lookAt(from, to) * CFrame.new(0, 0.4, -len / 2 + 1), Vector3.new(3.5, 3, len + 2), over) do
			-- floors stay solid; walls, props and pillars give way
			if p.Position.Y + p.Size.Y / 2 > to.Y - 4.4 and p.Transparency < 1 then
				want[p] = true
			end
		end
		-- enemies standing in the sight line turn to ghosts
		local live = workspace:FindFirstChild("Live")
		for _, m in if live then live:GetChildren() else {} do
			local r = m:GetAttribute("Foe") and m:FindFirstChild("HumanoidRootPart")
			if r then
				local a = (r.Position - from):Dot(d) / d:Dot(d)
				local size = m:GetScale()
				if a > -0.25 and a < 0.86 and (from + d * a - r.Position).Magnitude < 3 * size then
					for _, p in m:GetDescendants() do
						if p:IsA("BasePart") and p.Transparency < 1 then
							want[p] = true
						end
					end
				end
			end
		end
		local mid = (from + to) / 2
		for m, t in trees do
			local f = Vector3.new(t.pos.X - mid.X, 0, t.pos.Z - mid.Z).Magnitude
			if f < t.r + d.Magnitude / 2 then
				-- closest approach of the sight line to the trunk
				local flatD = Vector3.new(d.X, 0, d.Z)
				local a = math.clamp((Vector3.new(t.pos.X - from.X, 0, t.pos.Z - from.Z)):Dot(flatD) / math.max(flatD:Dot(flatD), 1), 0, 1)
				local c = from + d * a
				if Vector3.new(t.pos.X - c.X, 0, t.pos.Z - c.Z).Magnitude < t.r * math.clamp(1.15 - (c.Y - t.pos.Y) / t.h, 0.15, 1) + 1.5 then
					for _, p in m:GetDescendants() do
						if p:IsA("BasePart") then
							want[p] = true
						end
					end
				end
			end
		end
	end
	for p in want do
		faded[p] = faded[p] or 0
	end
	for p, k in faded do
		k += if want[p] then step else -step
		k = math.clamp(k, 0, 0.82)
		p.LocalTransparencyModifier = k
		faded[p] = if k <= 0 and not want[p] then nil else k
	end
end

------------------------------------------------------------------- the hall: breathing firelight, sparks, dust in the sun
local flames = {}
task.spawn(function()
	local hall = workspace:WaitForChild("Hall")
	for i, p in hall:WaitForChild("Lights"):GetChildren() do
		local l = p:FindFirstChildWhichIsA("PointLight")
		if l and l.Color.R > l.Color.B then
			table.insert(flames, { l = l, b = l.Brightness, k = i * 7.7 })
		end
	end
	for _, m in hall:WaitForChild("Props"):GetChildren() do
		if m.Name == "Brazier" or m.Name == "Hearth" then
			local g = m:FindFirstChild(m.Name .. "_warm")
			local at = Instance.new("Part")
			at.Size, at.Transparency, at.Anchored, at.CanCollide, at.CanQuery, at.CanTouch = Vector3.new(if m.Name == "Hearth" then 4 else 1.4, 0.4, if m.Name == "Hearth" then 1.4 else 1.4), 1, true, false, false, false
			at.CFrame = m:GetPivot().Rotation + m:GetPivot():PointToWorldSpace(if m.Name == "Hearth" then Vector3.new(0, 2, 0.9) else Vector3.new(0, 5.6, 0))
			at:SetAttribute("Size", if m.Name == "Hearth" then 3.4 else 2.7)
			at.Parent = bin
			at:AddTag("Fire")
		end
	end
	local dust = Instance.new("Part")
	dust.Size, dust.Transparency, dust.Anchored, dust.CanCollide, dust.CanQuery, dust.CanTouch = Vector3.new(90, 40, 90), 1, true, false, false, false
	dust.Position = D.Hall.origin + Vector3.new(0, 21, 0)
	dust.Parent = bin
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color, e.LightEmission, e.Rate = ColorSequence.new(rgb(255, 226, 180)), 0.8, 48
	e.Size, e.Lifetime = NumberSequence.new(0.09), NumberRange.new(5, 9)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Speed, e.SpreadAngle = NumberRange.new(0.2, 0.7), Vector2.new(180, 180)
	e.Shape = Enum.ParticleEmitterShape.Box
	e.Parent = dust
end)
function flicker(t)
	for _, f in flames do
		f.l.Brightness = f.b * (0.9 + 0.22 * math.noise(t * 2.6, f.k))
	end
end

------------------------------------------------------------------- per frame
local seaAt = 0
-- ripples drift down the shallow water near the camera
local ripT, ripFind, near = 0, 0, {}
local ripple -- the picture of the ripples, drawn once here so it never has to be downloaded
pcall(function()
	local N, tau = 256, 2 * math.pi
	local sin = math.sin
	local function f(x, y, s) -- a smooth tiling surface; one of its level lines is a ripple
		return sin(tau * (x + 2 * y) + s + 1.3 * sin(tau * (x - y) + s * 2)) + sin(tau * (3 * y - x) + s * 3 + 1.1 * sin(tau * (2 * x + y))) + 0.6 * sin(tau * (4 * y + 2 * x) + s * 5)
	end
	local F = { {}, {} }
	for s = 1, 2 do
		for j = 0, N - 1 do
			for i = 0, N - 1 do
				F[s][j * N + i] = f(i / N, j / N, s * 1.7)
			end
		end
	end
	local b = buffer.create(N * N * 4)
	for j = 0, N - 1 do
		for i = 0, N - 1 do
			local a = 0
			for s = 1, 2 do
				local v = F[s][j * N + i]
				local gx, gy = F[s][j * N + (i + 1) % N] - v, F[s][((j + 1) % N) * N + i] - v
				local d = (v - 0.3) / (math.sqrt(gx * gx + gy * gy) + 0.01)
				local gate = math.clamp(F[3 - s][((j + 60) % N) * N + (i + 90) % N] * 0.5, 0, 1)
				a += gate * (math.exp(-(d / 1.5) ^ 2) * 0.8 + math.exp(-(d / 6) ^ 2) * 0.35)
			end
			buffer.writeu32(b, (j * N + i) * 4, 0xFFFFFF + math.floor(math.min(a, 1) * 255) * 0x1000000)
		end
	end
	local im = game:GetService("AssetService"):CreateEditableImage({ Size = Vector2.new(N, N) })
	im:WritePixelsBuffer(Vector2.zero, Vector2.new(N, N), b)
	ripple = Content.fromObject(im)
end)
local falling = {}
local function ripples(dt)
	ripT += dt
	ripFind -= dt
	if ripFind <= 0 then
		ripFind = 1
		table.clear(near)
		table.clear(falling)
		for _, t in CS:GetTagged("Streak") do -- falling water
			local p = t.Parent
			if p and p:IsDescendantOf(workspace) and (p.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 420 then
				table.insert(falling, t)
			end
		end
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, t in CS:GetTagged("Ripple") do
			local p = t.Parent
			if p and p:IsDescendantOf(workspace) then
				local l = p.CFrame:PointToObjectSpace(eye)
				local h = p.Size / 2
				if Vector3.new(math.max(math.abs(l.X) - h.X, 0), l.Y, math.max(math.abs(l.Z) - h.Z, 0)).Magnitude < 240 then
					local u = t:GetAttribute("U")
					if not u then
						u = t.OffsetStudsU
						t:SetAttribute("U", u)
						t:SetAttribute("V", t.OffsetStudsV)
						if ripple then
							t.ColorMapContent = ripple
						end
					end
					table.insert(near, { t, u, t:GetAttribute("V"), if t.StudsPerTileU > 40 then -0.7 else 1 })
				end
			end
		end
	end
	for _, t in falling do
		t.OffsetStudsV = -(ripT * (if t.StudsPerTileU > 10 then 30 else 22)) % t.StudsPerTileV
	end
	for _, n in near do
		local t, k = n[1], n[4]
		t.OffsetStudsU = n[2] + (ripT * 1.1 * k + math.sin(ripT * 0.5) * 0.8) % t.StudsPerTileU
		t.OffsetStudsV = n[3] + (ripT * 0.8) % t.StudsPerTileV
	end
end
function S.step(dt, pos)
	Cover.step(pos, not inHall() and not plr:GetAttribute("Dream") and not plr:GetAttribute("Test") and pos.Y < 420 and pos.Z > -3000)
	ripples(dt)
	local x, z, r = Hud.tideNow()
	local ph, st = state:GetAttribute("Phase"), state:GetAttribute("Stage") or 0
	if inHall() then
		ph = "hall"
	end
	local out = ph == "day" and Vector3.new(pos.X - x, 0, pos.Z - z).Magnitude > r
	wet += ((if out then 1 else 0) - wet) * math.min(1, dt * 3)
	light(dt)
	tideWall(dt, pos)
	local pour = if out then 420 elseif ph == "day" and st >= 3 and st < 5 then 170 else 0
	rain.Rate = pour
	breathe(ph == "day" and st >= 0 and not plr:GetAttribute("Dream"))
	sky.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position + Vector3.new(0, 34, 0))
	seaAt += dt
	if seaAt > 0.3 then
		seaAt = 0
		Audio.storm(if ph == "hall" then 0 else math.clamp(pour / 420 + math.clamp(1 - (r - Vector3.new(pos.X - x, 0, pos.Z - z).Magnitude) / 140, 0, 0.7), 0, 1))
	end
	local t = os.clock()
	if ph == "hall" then
		flicker(t)
	end
	for _, s in shown do
		if (s.pos - pos).Magnitude < 220 then
			local cf = CFrame.new(s.pos + Vector3.new(0, 1 + math.sin(t * 2) * 0.25, 0)) * CFrame.Angles(0, t * 1.4, 0) * CFrame.Angles(0, 0, math.rad(24)) * CFrame.new(0, -s.mid, 0)
			s.w.CFrame = cf
			for p, r2 in s.rel do
				p.CFrame = cf * r2
			end
		end
	end
	return out
end

return S
