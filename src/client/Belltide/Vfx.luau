-- All combat visuals. Everything is client-side, pooled or self-cleaning.
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local RS = game:GetService("ReplicatedStorage")
local Audio = require(script.Parent.Audio)
local Storm = require(script.Parent:WaitForChild("Storm"))
local Grit = require(script.Parent:WaitForChild("Grit"))
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))

local V = { shake = function(_, _) end, hide = function(_, _) end }
local T = "rbxasset://textures/particles/"
local WHITE = Color3.new(1, 1, 1)
local bin = Instance.new("Folder")
bin.Name = "Vfx"
bin.Parent = workspace

local function NS(...)
	local k = {}
	for i, p in { ... } do
		k[i] = NumberSequenceKeypoint.new(p[1], p[2])
	end
	return NumberSequence.new(k)
end
local function part(size, cf, color, mat, tr)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material, p.Transparency = size, cf, color, mat or Enum.Material.Neon, tr or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.TopSurface, p.BottomSurface = 0, 0
	p.Parent = bin
	return p
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
local function floor(pos)
	local land = { workspace.Terrain }
	for _, n in { "World", "Spire", "Proving", "Hall", "Dream" } do -- every place that has ground of its own
		table.insert(land, (workspace:FindFirstChild(n)))
	end
	ray.FilterDescendantsInstances = land
	local h = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -30, 0), ray)
	if h then
		return h.Position, h.Normal
	end
	return pos, Vector3.yAxis
end
V.floor = floor

------------------------------------------------------------------- burst emitters
local EMIT = {
	spark = { Texture = T .. "fire_sparks_main.dds", LightEmission = 1, Lifetime = NumberRange.new(0.18, 0.45), Speed = NumberRange.new(18, 46), Drag = 5, SpreadAngle = Vector2.new(180, 180), Size = NS({ 0, 0.9 }, { 1, 0 }), Acceleration = Vector3.new(0, -34, 0) },
	flash = { Texture = T .. "explosion01_core_main.dds", LightEmission = 1, Lifetime = NumberRange.new(0.08, 0.14), Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 360), Size = NS({ 0, 2.6 }, { 1, 5 }), Transparency = NS({ 0, 0 }, { 1, 1 }) },
	contact = { Texture = "rbxassetid://100114722852606", LightEmission = 1, LightInfluence = 0, Brightness = 5, ZOffset = 1.5, Lifetime = NumberRange.new(0.05, 0.05), Speed = NumberRange.new(0), Rotation = NumberRange.new(0, 360), Size = NS({ 0, 3.4 }, { 1, 2.4 }), Transparency = NS({ 0, 0 }, { 1, 0.15 }) },
	dust = { Texture = "rbxassetid://92300370612152", FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot, LightEmission = 0, LightInfluence = 1, Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(4, 12), Drag = 5, SpreadAngle = Vector2.new(70, 70), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Size = NS({ 0, 1.4 }, { 0.3, 3.4 }, { 1, 4.6 }), Transparency = NS({ 0, 0.25 }, { 0.35, 0.45 }, { 1, 1 }) },
	smoke = { Texture = T .. "smoke_main.dds", LightEmission = 0.1, Lifetime = NumberRange.new(0.6, 1.3), Speed = NumberRange.new(5, 17), Drag = 4, SpreadAngle = Vector2.new(180, 40), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Size = NS({ 0, 1.6 }, { 1, 6 }), Transparency = NS({ 0, 0.55 }, { 0.4, 0.75 }, { 1, 1 }) },
	glow = { Texture = T .. "sparkles_main.dds", LightEmission = 1, Lifetime = NumberRange.new(0.5, 1.2), Speed = NumberRange.new(4, 15), Drag = 3, SpreadAngle = Vector2.new(180, 180), Size = NS({ 0, 0.1 }, { 0.2, 0.7 }, { 1, 0 }), Acceleration = Vector3.new(0, 6, 0) },
	fire = { Texture = T .. "fire_main.dds", LightEmission = 0.9, Lifetime = NumberRange.new(0.3, 0.75), Speed = NumberRange.new(8, 24), Drag = 4, SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120), Size = NS({ 0, 2 }, { 1, 0.3 }), Transparency = NS({ 0, 0.2 }, { 1, 1 }) },
	drop = { Texture = T .. "smoke_main.dds", LightEmission = 0.4, Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(16, 34), SpreadAngle = Vector2.new(38, 38), EmissionDirection = Enum.NormalId.Top, Size = NS({ 0, 1.1 }, { 1, 0.3 }), Transparency = NS({ 0, 0.2 }, { 1, 1 }), Acceleration = Vector3.new(0, -70, 0) },
}
local pool = {}
for name, props in EMIT do
	pool[name] = { i = 0 }
	for i = 1, 14 do
		local a = Instance.new("Attachment")
		a.Parent = workspace.Terrain
		local e = Instance.new("ParticleEmitter")
		for k, v in props do
			(e :: any)[k] = v
		end
		e.Enabled = false
		e.Parent = a
		pool[name][i] = { a = a, e = e }
	end
end
function V.emit(name, pos, n, color, scale)
	local p = pool[name]
	p.i = p.i % #p + 1
	local s = p[p.i]
	s.a.WorldPosition = pos
	s.e.Color = ColorSequence.new(color or WHITE)
	scale = scale or 1
	local base = EMIT[name]
	local k = {}
	for i, q in base.Size.Keypoints do
		k[i] = NumberSequenceKeypoint.new(q.Time, math.min(10, q.Value * scale))
	end
	s.e.Size = NumberSequence.new(k)
	s.e.Speed = NumberRange.new(base.Speed.Min * math.sqrt(scale), base.Speed.Max * math.sqrt(scale))
	s.e:Emit(n)
end

local function light(pos, color, range, t)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = pos
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, math.min(range, 44), 2.6 * Storm.lamp()
	l.Parent = a
	tween(l, t, { Brightness = 0 })
	Debris:AddItem(a, t)
end
V.light = light

------------------------------------------------------------------- flat ground decals drawn with UI strokes: crisp at any size
local function disc(pos, radius, color, fill, stroke)
	local g, n = floor(pos)
	local p = part(Vector3.new(radius * 2, 0.05, radius * 2), CFrame.new(g + n * 0.35) * CFrame.fromMatrix(Vector3.zero, n:Cross(Vector3.zAxis).Magnitude > 0.1 and n:Cross(Vector3.zAxis).Unit or Vector3.xAxis, n), color, nil, 1)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.LightInfluence, sg.Brightness = Enum.NormalId.Top, 0, 2.2
	sg.CanvasSize = Vector2.new(512, 512)
	sg.MaxDistance = 400
	sg.ZOffset = 1
	sg.Parent = p
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, -24, 1, -24)
	f.BackgroundColor3, f.BackgroundTransparency = color, 1 - fill
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness = color, stroke
	s.Parent = f
	f.Parent = sg
	return p, f, s, sg
end

local teles = {}
local function marks() -- the extra help in the settings
	return (game:GetService("Players").LocalPlayer:GetAttribute("P_oMark") or 0) == 1
end
V.marks = marks
-- something is coming up from below: the ground splits from the middle out, and the light in it grows until it bursts
local function brew(pos, radius, dur, color, owner)
	local g = floor(pos)
	local n = math.clamp(math.floor(radius * 0.8), 7, 14)
	local mine = {}
	for i = 1, n do
		local a = i / n * 6.283 + math.random() * 0.3
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local len = radius * (0.82 + math.random() * 0.18)
		local at = floor(g + dir * len * 0.5) + Vector3.new(0, 0.05, 0)
		local c = part(Vector3.new(0.12, 0.1, 0.2), CFrame.lookAlong(g + Vector3.new(0, 0.05, 0), dir), color:Lerp(Color3.new(), 0.45), Enum.Material.Neon, 0.35)
		tween(c, dur * 0.72, { Size = Vector3.new(0.22 + radius * 0.014, 0.1, len), CFrame = CFrame.lookAlong(at, dir) }, Enum.EasingStyle.Quad)
		task.delay(dur * 0.72, function()
			tween(c, dur * 0.28, { Color = color:Lerp(WHITE, 0.4), Transparency = 0 })
		end)
		Debris:AddItem(c, dur + 0.05)
		table.insert(mine, c)
	end
	local lamp = part(Vector3.one * 0.2, CFrame.new(g + Vector3.new(0, 1.5, 0)), color, nil, 1)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, math.min(60, radius * 1.7), 0
	l.Parent = lamp
	tween(l, dur, { Brightness = 3 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Debris:AddItem(lamp, dur + 0.05)
	table.insert(mine, lamp)
	for i = 0, 2 do
		task.delay(dur * i / 3, V.emit, "glow", g, 4 + i * 4, color, 0.9)
	end
	if owner then
		teles[owner] = teles[owner] or {}
		for _, p in mine do
			table.insert(teles[owner], p)
		end
	end
end
-- something is coming down from above: only its shadow gives it away
local function shade(pos, radius, dur, owner)
	local p, f, s = disc(pos, radius * 0.45, Color3.new(), 0.1, 1)
	s:Destroy()
	f.BackgroundTransparency = 0.85
	tween(p, dur, { Size = Vector3.new(radius * 1.7, 0.05, radius * 1.7) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(f, dur, { BackgroundTransparency = 0.35 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Debris:AddItem(p, dur + 0.05)
	if owner then
		teles[owner] = teles[owner] or {}
		table.insert(teles[owner], p)
	end
end
function V.tele(pos, radius, dur, color, owner, what)
	if what == "shadow" then
		shade(pos, radius, dur, owner)
	elseif what ~= "slam" then
		brew(pos, radius, dur, color, owner)
	end
	if not marks() then
		return
	end
	local p, f, s, sg = disc(pos, radius, color, 0.12, 7)
	local inner = f:Clone()
	inner:FindFirstChildWhichIsA("UIStroke"):Destroy()
	inner.Size = UDim2.fromScale(0, 0)
	inner.BackgroundTransparency = 0.6
	inner.Parent = sg
	tween(inner, dur, { Size = UDim2.new(1, -24, 1, -24) }, Enum.EasingStyle.Linear)
	s.Transparency = 1
	tween(s, 0.12, { Transparency = 0 })
	if owner then
		teles[owner] = teles[owner] or {}
		table.insert(teles[owner], p)
	end
	task.delay(dur, function()
		tween(inner, 0.12, { BackgroundTransparency = 1 })
		tween(f, 0.12, { BackgroundTransparency = 1 })
		tween(s, 0.12, { Transparency = 1 })
		Debris:AddItem(p, 0.15)
	end)
end
function V.cancel(owner)
	for _, p in teles[owner] or {} do
		p:Destroy()
	end
	teles[owner] = nil
	V.untell(owner)
end

function V.ring(pos, r0, r1, dur, color, thick)
	-- was a glowing circle on the floor for thirty unrelated things. Now the ground answers: low dust pushed outward
	local n = math.clamp(math.floor(r1 * 0.8), 4, 9)
	local grey = Color3.fromRGB(128, 122, 120):Lerp(color or WHITE, 0.18)
	for i = 1, n do
		local a = i / n * 6.283 + math.random() * 0.5
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		V.emit("dust", floor(pos + d * r1 * (0.45 + math.random() * 0.4)) + Vector3.new(0, 0.3, 0), 2, grey, math.clamp(r1 / 10, 0.3, 1.3))
	end
end

-- the ground broken by a weight: one picture, laid flat on the slope there
function V.scar(pos, radius)
	local g, up = floor(pos)
	local turn = math.random() * 6.283
	local p = part(Vector3.new(radius * 1.7, 0.05, radius * 1.7), CFrame.lookAlong(g + up * 0.06, up:Cross(Vector3.new(math.cos(turn), 0, math.sin(turn))), up), WHITE, Enum.Material.SmoothPlastic, 1)
	local d = Instance.new("Decal")
	d.Face, d.Texture = Enum.NormalId.Top, "rbxassetid://108231057709647"
	d.Parent = p
	task.delay(1.8, tween, d, 1.4, { Transparency = 1 })
	Debris:AddItem(p, 3.3)
end
function V.debris(pos, radius, n)
	local g = floor(pos)
	Grit.throw("stone", g + Vector3.new(0, 0.3, 0), Vector3.yAxis, n, 22 + radius, 0.75, g.Y, Color3.fromRGB(74, 70, 72), math.clamp(radius * 0.045, 0.3, 0.9))
end

-- fan of upward spikes / pillar of light
local function pillar(pos, radius, height, color, dur)
	local p = part(Vector3.new(height, radius * 0.6, radius * 0.6), CFrame.new(pos + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, Enum.Material.Neon, 0.25)
	p.Shape = Enum.PartType.Cylinder
	tween(p, dur, { Size = Vector3.new(height, 0.1, 0.1), Transparency = 1 })
	Debris:AddItem(p, dur)
	local q = part(Vector3.new(height, radius * 1.4, radius * 1.4), p.CFrame, color, Enum.Material.ForceField, 0.2)
	q.Shape = Enum.PartType.Cylinder
	tween(q, dur * 1.2, { Size = Vector3.new(height, radius * 2, radius * 2), Transparency = 1 })
	Debris:AddItem(q, dur * 1.2)
end
V.pillar = pillar
local function dome(pos, r0, r1, color, dur)
	local s = part(Vector3.one * r0 * 2, CFrame.new(pos), color, Enum.Material.ForceField, 0)
	s.Shape = Enum.PartType.Ball
	tween(s, dur, { Size = Vector3.one * r1 * 2, Transparency = 1 }, Enum.EasingStyle.Quart)
	Debris:AddItem(s, dur)
end

-- dust driven out low over the ground to the edge of the blow: it shows how far it reached, with nothing drawn on the floor
function V.skirt(pos, r, color)
	local g = floor(pos)
	local n = math.clamp(math.floor(r * 1.2), 8, 13)
	for i = 1, n do
		local a = i / n * 6.283 + math.random() * 0.3
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		V.emit("dust", floor(g + d * r * (if i % 3 == 0 then 0.5 else 0.95)) + Vector3.new(0, 0.4, 0), 2, color, math.clamp(r / 15, 0.45, 1.1))
	end
end
function V.boom(pos, r, color, style)
	local dist = (workspace.CurrentCamera.CFrame.Position - pos).Magnitude
	local k = math.clamp(1 - dist / 150, 0, 1)
	if style == "dust" then
		V.emit("smoke", pos + Vector3.new(0, 0.8, 0), 8, Color3.fromRGB(150, 140, 132), r / 9)
		-- no ring here: this is the dust of a swing, and a ring would read as an area blast
		V.shake(0.25 * k, 0.2)
		Audio.play("rock", pos, 1, 0.6)
		return
	end
	if style == "rake" then -- long claws dragged through the ground toward their owner
		local g, from, near = floor(pos), nil, 40
		for _, m in game:GetService("CollectionService"):GetTagged("Rig") do
			local q = m:GetAttribute("Foe") == "Mourner" and m:FindFirstChild("HumanoidRootPart")
			if q and (q.Position - pos).Magnitude < near then
				from, near = q.Position, (q.Position - pos).Magnitude
			end
		end
		local dir = from and (from - pos) * Vector3.new(1, 0, 1) or Vector3.zAxis
		dir = if dir.Magnitude > 0.1 then dir.Unit else Vector3.zAxis
		local side = Vector3.new(-dir.Z, 0, dir.X)
		for i = -1, 1 do
			local len = r * (1.5 - math.abs(i) * 0.3)
			local at = floor(g + side * i * r * 0.34) + Vector3.new(0, 0.05, 0)
			local c = part(Vector3.new(0.5, 0.1, 0.4), CFrame.lookAlong(at - dir * len * 0.5, dir), Color3.fromRGB(34, 27, 24), Enum.Material.Ground, 0)
			tween(c, 0.13, { Size = Vector3.new(0.42, 0.1, len), CFrame = CFrame.lookAlong(at, dir) })
			task.delay(1.4, tween, c, 0.9, { Transparency = 1, Size = Vector3.new(0.05, 0.1, len) })
			Debris:AddItem(c, 2.4)
			V.emit("dust", at, 3, Color3.fromRGB(104, 88, 74), 0.6)
		end
		V.debris(pos, r * 0.7, 5)
		V.shake(0.28 * k, 0.2)
		Audio.play("wood", pos, 0.6, 1)
		Audio.play("rock", pos, 1.35, 0.45)
		return
	end
	if style == "slam" or style == "ground" then -- a body, a fist or a blade comes down with its whole weight
		V.emit("smoke", pos + Vector3.new(0, 0.5, 0), 5, Color3.fromRGB(104, 97, 92), r / 14)
		V.skirt(pos, r, Color3.fromRGB(122, 114, 106))
		V.scar(pos, r)
		V.debris(pos, r, math.clamp(math.floor(r * 1.4), 6, 14))
		Grit.throw("spark", floor(pos) + Vector3.new(0, 0.3, 0), Vector3.yAxis, 8, 30, 0.9, floor(pos).Y)
		V.shake(math.clamp(0.35 + r * 0.03, 0.4, 0.85) * k, 0.36)
		Audio.play("boom", pos, math.clamp(1.35 - r * 0.035, 0.8, 1.2), 0.9)
		Audio.play("rock", pos, 0.8, 0.9)
		return
	end
	if style == "cleave" then -- a great weapon meets the ground: stone and dust and weight, nothing that glows
		V.emit("smoke", pos + Vector3.new(0, 0.5, 0), 8, Color3.fromRGB(104, 97, 92), r / 13)
		V.skirt(pos, r, Color3.fromRGB(122, 114, 106))
		V.scar(pos, r)
		V.debris(pos, r, 12)
		V.shake(0.75 * k, 0.4)
		Audio.play("boom", pos, 0.9, 1)
		Audio.play("rock", pos, 0.75, 1)
		return
	end
	local big = style == "ult"
	V.emit("flash", pos + Vector3.new(0, 1.5, 0), 3, color, r / 6)
	V.emit("spark", pos + Vector3.new(0, 1, 0), if big then 60 else 28, color, r / 11)
	V.emit("smoke", pos + Vector3.new(0, 0.8, 0), if big then 26 else 14, Color3.fromRGB(128, 122, 124), r / 9)
	if big or style == "arrive" then
		V.ring(pos, 1.5, r * 1.12, 0.7, color, 20)
	else
		V.skirt(pos, r, Color3.fromRGB(128, 122, 124):Lerp(color, 0.25))
	end
	light(pos + Vector3.new(0, 4, 0), color, r * 3, 0.5)
	if style ~= "arrive" then
		V.scar(pos, r)
		V.debris(pos, r, if big then 16 else 9)
	end
	if big or style == "arrive" then
		pillar(pos, r * 0.5, 90, color, 0.8)
		dome(pos, 2, r, color, 0.6)
	end
	V.shake((if big then 1 else 0.6) * k, if big then 0.6 else 0.35)
	Audio.play("boom", pos, if big then 0.85 else 1.2, if big then 1.2 else 0.8)
	if style ~= "arrive" then
		Audio.play("rock", pos)
	end
end

-- what flies out of a body, thrown the way the blow drives. spec: { how many, how wide the fan is, how fast, how big }
local SHAPE = { -- stretch, how it slows, how it falls
	needle = { 2.4, 7, -20 }, arc = { 1.2, 4, -60 }, line = { 3, 8, -8 }, ring = { 0, 6, -10 }, cone = { 1.8, 5, -50 }, slab = { 0.9, 4, -80 }, burst = { 0, 5, -95 }, motes = { 0, 6, 9 },
}
local shed = { i = 0 }
local STEEL = Color3.fromRGB(255, 176, 92) -- steel struck hot
function V.spray(pos, dir, spec, color, shape, scale)
	shed.i = shed.i % 16 + 1
	local s = shed[shed.i]
	if not s then
		local a = Instance.new("Attachment")
		a.Parent = workspace.Terrain
		local e = Instance.new("ParticleEmitter")
		e.Enabled, e.LightInfluence, e.LightEmission = false, 0.2, 0.65
		e.Texture = T .. "smoke_main.dds"
		e.EmissionDirection = Enum.NormalId.Front
		e.Transparency = NS({ 0, 0.05 }, { 0.7, 0.3 }, { 1, 1 })
		e.Parent = a
		s = { a = a, e = e }
		shed[shed.i] = s
	end
	local q, e = SHAPE[shape] or SHAPE.arc, s.e
	s.a.CFrame = CFrame.lookAlong(pos, if math.abs(dir.Y) > 0.98 then dir + Vector3.new(0.03, 0, 0) else dir)
	e.Color = ColorSequence.new(color)
	local hot = shape == "line" and color == STEEL
	e.LightEmission, e.Brightness = if hot then 1 else 0.65, if hot then 3 else 1
	e.SpreadAngle = Vector2.new(spec[2], if shape == "arc" or shape == "slab" then spec[2] * 0.35 else spec[2])
	e.Speed = NumberRange.new(14 * spec[3], 38 * spec[3])
	e.Lifetime = if shape == "motes" then NumberRange.new(0.5, 1) else NumberRange.new(0.18, 0.42)
	e.Orientation = if q[1] > 0 then Enum.ParticleOrientation.VelocityParallel else Enum.ParticleOrientation.FacingCamera
	e.Squash = NumberSequence.new(q[1])
	e.Drag, e.Acceleration = q[2], Vector3.new(0, q[3], 0)
	local w = spec[4] * scale
	e.Size = NS({ 0, w }, { 0.3, w * 0.8 }, { 1, 0 })
	e:Emit(math.min(40, math.floor(spec[1] * scale)))
end
-- the flash where it meets. fam: a row of Shared.Weight, so a point, an edge and a hammer do not look alike. cut: the way it was going
function V.hit(pos, dir, color, kind, fam, cut)
	local heavy = kind ~= "light"
	local shape, big = if fam then fam.shape else "arc", if fam then fam.spray[4] else 0.8
	V.emit("flash", pos, 1, STEEL:Lerp(color, 0.25), (if heavy then 0.5 else 0.3) * (0.6 + 0.5 * big))
	V.emit("spark", pos, math.floor((if heavy then 16 else 8) * (0.5 + 0.6 * big)), color:Lerp(WHITE, 0.3), if heavy then 1.1 else 0.75)
	local function streak(axis, len, thick, t)
		if axis.Magnitude < 0.01 then
			return
		end
		-- many thin sparks thrown along the cut, never one solid stick of light
		V.spray(pos, axis.Unit, { 5 + len * 1.4, 12, 0.7 + len * 0.13, 0.26 + thick * 0.9 }, STEEL, "line", 1)
	end
	local up = Vector3.yAxis
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local along = if cut == "down" then up - dir * 0.35 elseif cut == "rise" then up + dir * 0.6 elseif cut == "left" or cut == "right" then dir + up * 0.12 else dir
	local k = if heavy then 1.5 else 1
	if shape == "ring" or shape == "motes" then
		V.ring(pos - Vector3.new(0, 2.4, 0), 0.6, (if shape == "ring" then 5 else 3.4) * k, 0.4, color, 10)
	elseif shape == "burst" then -- a hammer: everything goes out at once
		for i = 0, 2 do
			streak(CFrame.fromAxisAngle(dir, i * 1.05):VectorToWorldSpace(up), 4.4 * k, 0.3, 0.17)
		end
		V.ring(pos - Vector3.new(0, 2.6, 0), 1, 6 * k, 0.32, color, 14)
	elseif shape == "cone" then -- a point: straight in and out at the back
		streak(dir, 6 * k, 0.16, 0.14)
	else
		streak(along, (if shape == "needle" then 3.6 elseif shape == "line" then 9 else 6.4 * big + 1.4) * k, if shape == "slab" then 0.34 elseif shape == "arc" then 0.16 else 0.08, if shape == "line" then 0.24 else 0.15)
		if shape == "needle" or heavy and shape == "arc" then
			streak(along + side * 0.7, 3.4 * k, 0.08, 0.13)
		end
	end
	if heavy then
		light(pos, color, 12 + 6 * big, 0.2)
	end
end

-- steel arrives. i: 1 light, 2 heavy, 3 critical. plate: it rings and throws sparks; anything softer bleeds what it is made of
function V.contact(pos, dir, i, k, plate, stuff)
	local ground = floor(pos).Y
	V.emit("contact", pos, 1, Color3.fromRGB(255, 232, 196), (if i > 1 then 1.3 else 1) * k * (if plate then 1 else 0.75))
	if plate then
		pos += (workspace.CurrentCamera.CFrame.Position - pos).Unit * 0.5 -- out of the armour
		if dir.Y < -0.1 then -- a blow from above glances off to both sides
			local side = workspace.CurrentCamera.CFrame.RightVector + Vector3.yAxis * 0.45
			Grit.throw("spark", pos, side, 11, 46, 0.34, ground)
			Grit.throw("spark", pos, side * Vector3.new(-1, 1, -1), 11, 46, 0.34, ground)
		else
			Grit.throw("spark", pos, dir + Vector3.yAxis * 0.35, if i > 1 then 22 else 18, if i > 1 then 46 else 40, 0.34, ground)
		end
		light(pos, Color3.fromRGB(255, 170, 90), if i > 1 then 16 else 10, 0.09)
	else
		Grit.throw("drop", pos, dir, if i > 1 then 16 else 8, if i > 1 then 30 else 22, 0.4, ground, stuff.color)
		V.spray(pos, dir, { if i > 1 then 9 else 5, 22, 0.8, 0.9 }, stuff.color, "arc", if i > 1 then 1.3 else 1)
	end
end
-- the ground gives under a heavy step
function V.kick(pos, dir, k)
	local g = floor(pos)
	local d = dir * Vector3.new(1, 0, 1)
	d = if d.Magnitude > 0.05 then d.Unit else Vector3.zAxis
	for i = -1, 1 do
		V.emit("dust", g + d * (0.6 + 0.5 * math.abs(i)) + d:Cross(Vector3.yAxis) * i * 1.1 * k + Vector3.new(0, 0.35, 0), 2, Color3.fromRGB(168, 156, 142), 0.62 * k)
	end
end
function V.flash(model, color, t)
	local h = Instance.new("Highlight")
	h.FillColor, h.FillTransparency, h.OutlineTransparency = color or WHITE, 0.68, 1 -- a flinch of light; the body stays readable
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = model
	h.Parent = bin
	tween(h, t or 0.14, { FillTransparency = 1 })
	Debris:AddItem(h, (t or 0.14) + 0.02)
end

function V.glint(model, color, size)
	local w = model:FindFirstChild("Weapon")
	local at = w and w:FindFirstChild("Tip")
	local a = Instance.new("Attachment")
	if not at then
		local h = model:FindFirstChild(if model:GetAttribute("Beast") then "Jaw" else "RightHand")
		if not h then
			return
		end
		a.Parent = h
		at = a
	end
	local b = Instance.new("BillboardGui")
	b.Size, b.LightInfluence, b.Brightness, b.AlwaysOnTop = UDim2.fromScale(0, 0), 0, 3, true
	b.Adornee = at
	for i = 0, 1 do
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 0.045)
		f.Rotation = 45 + i * 90
		f.BorderSizePixel, f.BackgroundColor3 = 0, color or Color3.fromRGB(255, 240, 210)
		f.Parent = b
	end
	b.Parent = bin
	local s = model:GetScale() * (size or 1)
	tween(b, 0.14, { Size = UDim2.fromScale(5 * s, 5 * s) })
	task.delay(0.14, function()
		tween(b, 0.22, { Size = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end)
	Debris:AddItem(b, 0.4)
	Debris:AddItem(a, 0.5)
end

------------------------------------------------------------------- telling a blow: a ring that closes on the moment it lands, and a flash and a note just before
local told = {} -- model -> { n, gui }
local edge = Instance.new("ScreenGui")
edge.Name, edge.IgnoreGuiInset, edge.ResetOnSpawn, edge.DisplayOrder = "Threat", true, false, 2
edge.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function circle(parent, size, color, th, tr)
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(size, size)
	f.BackgroundTransparency = 1
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency = color, th, tr
	s.Parent = f
	f.Parent = parent
	return f, s
end
function V.untell(m)
	local q = told[m]
	if q then
		q.n += 1
		if q.burn then
			q.burn:Destroy()
			q.burn = nil
		end
		if q.gui then
			q.gui:Destroy()
			q.gui = nil
		end
		if not m or not m.Parent then
			told[m] = nil
		end
	end
end
-- behind you, or off the screen: a mark on the edge, on the side it comes from
local function threat(root, dur, color, q, n)
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Size, f.Rotation = Vector2.new(0.5, 0.5), UDim2.fromOffset(30, 30), 45
	f.BackgroundColor3, f.BorderSizePixel, f.Visible = color, 0, false
	local g = Instance.new("UIStroke")
	g.Color, g.Thickness, g.Transparency = color, 6, 0.6
	g.Parent = f
	f.Parent = edge
	local t0, c = os.clock(), nil
	c = RunService.PreRender:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 or q.n ~= n or not root.Parent then
			c:Disconnect()
			f:Destroy()
			return
		end
		local cam = workspace.CurrentCamera
		local view = cam.ViewportSize
		local p, seen = cam:WorldToViewportPoint(root.Position)
		f.Visible = not seen
		if not seen then
			local l = cam.CFrame:PointToObjectSpace(root.Position)
			local dir = Vector2.new(l.X, if l.Z > 0 then math.abs(l.Z) + math.max(0, -l.Y) else -l.Y)
			dir = if dir.Magnitude > 0.01 then dir.Unit else Vector2.yAxis
			f.Position = UDim2.fromOffset(view.X * (0.5 + 0.42 * dir.X), view.Y * (0.5 + 0.38 * dir.Y))
			f.BackgroundTransparency = 0.55 - 0.5 * k
			f.Size = UDim2.fromOffset(22 + 18 * k, 22 + 18 * k)
		end
	end)
end
function V.tell(m, lead, kind, first, me)
	local def = D.Tell.kinds[kind] or D.Tell.kinds.swing
	local root = m:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	if not root or (root.Position - cam.CFrame.Position).Magnitude > 170 then
		return
	end
	V.untell(m)
	local q = told[m]
	if not q then
		q = { n = 0 }
		told[m] = q
		m.Destroying:Once(function()
			V.untell(m)
			told[m] = nil
		end)
	end
	local n, s, color = q.n, m:GetScale(), def.color
	-- is this one meant for you?
	local mine = false
	if me then
		local to = (me.Position - root.Position) * Vector3.new(1, 0, 1)
		mine = to.Magnitude < 22 + 16 * s and (to.Magnitude < 6 * s or root.CFrame.LookVector:Dot(to.Unit) > 0.25)
	end
	if mine and marks() then
		local b = Instance.new("BillboardGui")
		local w = 9 * s ^ 0.7
		b.Size, b.LightInfluence, b.Brightness, b.AlwaysOnTop, b.MaxDistance = UDim2.fromScale(w, w), 0, 2, true, 150
		b.Adornee = m:FindFirstChild("UpperTorso") or root
		circle(b, 0.3, color, 2, 0.35)
		local f, st = circle(b, 1, color, 3, 0.9)
		b.Parent = bin
		q.gui = b
		tween(st, math.min(0.25, lead * 0.4), { Transparency = 0.1 })
		tween(f, lead, { Size = UDim2.fromScale(0.3, 0.3) }, Enum.EasingStyle.Linear)
		task.delay(lead, function()
			if q.n == n and b.Parent then
				tween(f, 0.12, { Size = UDim2.fromScale(0.5, 0.5) })
				tween(st, 0.12, { Transparency = 1, Thickness = 8 })
				Debris:AddItem(b, 0.13)
			end
		end)
		threat(root, lead, color, q, n)
	end
	local red = kind == "red" or kind == "grab"
	if red then -- no guard will help: the weapon itself burns for the whole of the wind-up
		local w = m:FindFirstChild("Weapon") or m:FindFirstChild("RightHand")
		if w then
			local h = Instance.new("Highlight")
			h.FillColor, h.FillTransparency, h.OutlineColor, h.OutlineTransparency = color, 1, color, 1
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Adornee = w
			h.Parent = bin
			q.burn = h
			tween(h, lead * 0.6, { FillTransparency = 0.25, OutlineTransparency = 0.1 })
			Debris:AddItem(h, lead + 0.15)
		end
	end
	if first and s > 1.5 and (kind == "heavy" or kind == "red" or kind == "grab") then
		Audio.play("growl", root, 0.95 / math.sqrt(s), 1.2)
	end
	task.delay(math.max(0, lead - D.Tell.cue), function()
		if q.n ~= n or not root.Parent then
			return
		end
		V.glint(m, color, if red then 1.1 else 0.75)
		Audio.play(if kind == "red" then "tellRed" elseif kind == "grab" then "tellGrab" elseif kind == "heavy" then "tellHeavy" elseif kind == "area" then "tellArea" else "tellSwing", root, 1, if mine then 1.5 else 0.6)
		V.emit("smoke", root.Position - Vector3.new(0, 2.7 * s, 0), math.floor(2 + 2 * s), Color3.fromRGB(176, 168, 156), 0.35 * s) -- the feet dig in
		if red then
			V.light(root.Position, color, 14 * s, D.Tell.cue)
		end
	end)
end
-- a great one has overreached: a pale outline for as long as it stands open
function V.spent(m, dur)
	local h = Instance.new("Highlight")
	h.FillColor, h.FillTransparency, h.OutlineColor, h.OutlineTransparency = D.Colors.sea, 0.8, D.Colors.sea, 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = m
	h.Parent = bin
	tween(h, dur, { FillTransparency = 1, OutlineTransparency = 0.7 }, Enum.EasingStyle.Linear)
	Debris:AddItem(h, dur)
end

function V.charge(model, dur, color)
	local w = model:FindFirstChild("Weapon")
	local at = (w and w:FindFirstChild("Tip")) or model:FindFirstChild("Head")
	if not at then
		return
	end
	local s = model:GetScale()
	if model:GetAttribute("Aura") == "Gale" then
		Storm.gather(at, s, dur, color)
		return
	end
	local p = part(Vector3.one * 0.2, CFrame.new(at:IsA("Attachment") and at.WorldPosition or at.Position), color, Enum.Material.Neon, 0.1)
	p.Shape = Enum.PartType.Ball
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = color, 22, 4 * Storm.lamp()
	l.Parent = p
	local t0 = os.clock()
	local c
	c = RunService.PreRender:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 or not at.Parent then
			c:Disconnect()
			p:Destroy()
			return
		end
		p.Size = Vector3.one * (0.3 + 1.5 * k * s * (1 + 0.15 * math.sin(k * 60)))
		p.Position = if at:IsA("Attachment") then at.WorldPosition else at.Position + Vector3.new(0, 2 * s, 0)
		if math.random() < 0.3 then
			V.emit("glow", p.Position, 1, color, 0.8)
		end
	end)
end

------------------------------------------------------------------- comets, arrows, bells, geysers
function V.comet(at, r, color, dur)
	local from = at + Vector3.new(math.random(-26, 26), 90, math.random(-26, 26))
	local p = part(Vector3.one * math.clamp(r * 0.3, 1.5, 4.5), CFrame.new(from), color:Lerp(WHITE, 0.4))
	p.Shape = Enum.PartType.Ball
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = Vector3.new(0, p.Size.X / 2, 0), Vector3.new(0, -p.Size.X / 2, 0)
	a0.Parent, a1.Parent = p, p
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.Color, t.LightEmission = a0, a1, ColorSequence.new(color), 1
	t.Lifetime, t.Transparency, t.WidthScale, t.FaceCamera = 0.35, NumberSequence.new(0.1, 1), NumberSequence.new(1, 0), true
	t.Parent = p
	tween(p, dur, { Position = at }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(dur, function()
		p.Transparency = 1
		Debris:AddItem(p, 0.4)
		V.emit("flash", at + Vector3.new(0, 1, 0), 2, color, r / 7)
		V.emit("fire", at + Vector3.new(0, 1, 0), 14, color, r / 8)
		V.emit("spark", at + Vector3.new(0, 1, 0), 18, color)
		V.ring(at, 1, r, 0.4, color, 16)
		V.scar(at, r * 0.8)
		light(at + Vector3.new(0, 3, 0), color, r * 3, 0.35)
		local k = math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / 110, 0, 1)
		V.shake(0.35 * k, 0.25)
		Audio.play("boom", at, 1.6, 0.5)
		Audio.play("fire", at)
	end)
end
function V.geyser(at, r, color)
	local pale = color:Lerp(Color3.fromRGB(150, 160, 166), 0.55)
	Grit.throw("water", at, Vector3.yAxis, 8, 30 + r * 2, 0.3, at.Y, D.Colors.water)
	V.emit("drop", at, 7, pale, r / 8)
	V.debris(at, r * 0.7, 4)
	V.ring(at, 1, r, 0.4, color, 14)
	V.shake(0.2 * math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - at).Magnitude / 80, 0, 1), 0.2)
	Audio.play("splash", at)
end
function V.bell(at, dur)
	local b = RS.Assets.Props.Bell:Clone()
	b:ScaleTo(0.9)
	for _, p in b:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		end
	end
	local v = Instance.new("CFrameValue")
	v.Changed:Connect(function(cf)
		b:PivotTo(cf)
	end)
	v.Value = CFrame.new(at + Vector3.new(0, 110, 0))
	b.Parent = bin
	V.tele(at, 24, dur, D.Colors.ember)
	tween(v, dur, { Value = CFrame.new(at - Vector3.new(0, 1, 0)) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
	task.delay(dur, function()
		Audio.play("bell", at, 0.8, 1.5)
		tween(v, 0.9, { Value = v.Value * CFrame.Angles(0.12, 0, 0.08) }, Enum.EasingStyle.Elastic)
		task.wait(1.1)
		tween(v, 0.8, { Value = v.Value - Vector3.new(0, 30, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(b, 0.8)
	end)
end
function V.arrows(at, r, dur)
	V.tele(at, r, dur, Color3.fromRGB(150, 212, 132))
	local t0 = os.clock()
	task.spawn(function()
		while os.clock() - t0 < dur do
			for i = 1, 5 do
				local a, d = math.random() * 6.283, math.sqrt(math.random()) * r
				local g = floor(at + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d))
				local s = part(Vector3.new(0.12, 5, 0.12), CFrame.new(g + Vector3.new(6, 60, 0)) * CFrame.Angles(0, 0, 0.1), Color3.fromRGB(226, 255, 204))
				tween(s, 0.22, { CFrame = CFrame.new(g + Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, 0, 0.1) }, Enum.EasingStyle.Linear)
				task.delay(0.22, function()
					V.emit("spark", g, 3, Color3.fromRGB(190, 240, 160), 0.6)
					tween(s, 0.8, { Transparency = 1 })
					Debris:AddItem(s, 0.8)
				end)
			end
			Audio.play("arrow", at)
			task.wait(0.05)
		end
	end)
end
function V.ward(root, dur)
	local s = part(Vector3.one * 2, root.CFrame, D.Colors.ember, Enum.Material.ForceField, -0.4)
	s.Shape = Enum.PartType.Ball
	s.Anchored, s.Massless = false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = root, s
	w.Parent = s
	tween(s, 0.35, { Size = Vector3.one * 10 }, Enum.EasingStyle.Back)
	task.delay(dur - 0.4, function()
		tween(s, 0.4, { Transparency = 1 })
	end)
	Debris:AddItem(s, dur)
	Audio.play("bell2", root)
end
-- small lights that circle a body: the traces an Oracle holds, or the one left on a foe
local circling = {}
function V.circle(model, key, colors, radius, height)
	local id = circling[model] or {}
	circling[model] = id
	for _, m in id[key] and id[key].parts or {} do
		m:Destroy()
	end
	id[key] = nil
	if #colors == 0 then
		return
	end
	local set = { parts = {}, r = radius, h = height }
	for i, c in colors do
		local m = part(Vector3.one * 0.42, CFrame.new(0, -500, 0), c)
		m.Shape = Enum.PartType.Ball
		set.parts[i] = m
	end
	id[key] = set
end
RunService.PreRender:Connect(function()
	local t = os.clock()
	for model, sets in circling do
		local root = model.Parent and model:FindFirstChild("HumanoidRootPart")
		for key, s in sets do
			if not root then
				V.circle(model, key, {})
				continue
			end
			for i, m in s.parts do
				local a = t * 1.9 + i / #s.parts * 6.283
				m.Position = root.Position + Vector3.new(math.cos(a) * s.r, s.h + math.sin(t * 2.6 + i) * 0.25, math.sin(a) * s.r)
			end
		end
		if not next(sets) then
			circling[model] = nil
		end
	end
end)
function V.take(from, root, color) -- a trace drawn off a foe into the hand
	if not root then
		return
	end
	local m, t0 = part(Vector3.one * 0.6, CFrame.new(from), color), os.clock()
	m.Shape = Enum.PartType.Ball
	V.emit("glow", from, 10, color, 0.9)
	Audio.play("shimmer", root, 1.5, 0.6)
	local c
	c = RunService.PreRender:Connect(function()
		local k = math.min((os.clock() - t0) / 0.32, 1)
		if k >= 1 or not root.Parent then
			c:Disconnect()
			m:Destroy()
			return
		end
		m.Position = from:Lerp(root.Position, k * k) + Vector3.new(0, math.sin(k * 3.14) * 3, 0)
	end)
end
local WAVE = "rbxassetid://94236844094879" -- drawn by tools/fx_wave.js
task.spawn(function() -- not loaded yet, it would show as a white wall
	game:GetService("ContentProvider"):PreloadAsync({ WAVE })
end)
-- a closed wall of water: stands up at r0, waits, then runs out to r1 and sinks. high in studs, the times in seconds
function V.swell(at, r0, r1, high, rise, hold, run)
	if (workspace.CurrentCamera.CFrame.Position - at).Magnitude > r1 + 150 then
		return
	end
	at = floor(at)
	local n, posts, sheets, t0, c = 12, {}, {}, os.clock(), nil
	local STEPS = 8
	for i = 1, n do
		local a = i / n * 6.2832
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local p = Instance.new("Attachment")
		p.Parent = workspace.Terrain
		local steps, y = {}, at.Y
		for s = 0, STEPS do -- floor only sees 6 studs up, so each step starts from the height of the last
			local r = r0 + (r1 - r0) * s / STEPS
			y = floor(Vector3.new(at.X + out.X * r, y, at.Z + out.Z * r)).Y
			steps[s] = y
		end
		posts[i] = { p, out, Vector3.new(-out.Z, 0, out.X), steps }
	end
	for i = 1, n do
		local m = Instance.new("Beam")
		m.Attachment0, m.Attachment1, m.Segments = posts[i][1], posts[i % n + 1][1], 8
		m.Texture, m.TextureMode, m.TextureLength, m.TextureSpeed = WAVE, Enum.TextureMode.Stretch, 0.25, 0
		m.LightInfluence, m.Brightness = 1, 0.7
		m.Parent = workspace.Terrain
		sheets[i] = m
	end
	c = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		local away = math.clamp((t - rise - hold) / run, 0, 1)
		if away >= 1 then
			c:Disconnect()
			for i = 1, n do
				posts[i][1]:Destroy()
				sheets[i]:Destroy()
			end
			return
		end
		local up = math.sin(math.clamp(t / math.max(rise, 0.01), 0, 1) * math.pi / 2)
		local k = 1 - (1 - away) ^ 2
		local r = r0 + (r1 - r0) * k
		local h = high * 1.4 * up * (1 - away ^ 2 * 0.7)
		local lean = 0.25 + 0.6 * away -- radians outwards
		local s = math.min(STEPS - 1, math.floor(k * STEPS))
		for _, q in posts do
			local stand = q[2] * math.sin(lean) + Vector3.yAxis * math.cos(lean)
			local foot = Vector3.new(at.X + q[2].X * r, q[4][s] + (q[4][s + 1] - q[4][s]) * (k * STEPS - s) - 0.2, at.Z + q[2].Z * r)
			q[1].CFrame = CFrame.fromMatrix(foot + stand * h / 2, q[3], -stand) -- a Beam draws the right edge of its picture at the bottom
		end
		for i, m in sheets do
			m.Width0, m.Width1, m.CurveSize0, m.CurveSize1 = h, h, r * 0.1755, r * 0.1755 -- a true circle
			m.Transparency = NumberSequence.new(away ^ 3)
			m:SetTextureOffset((i * 0.25 + t * 0.12) % 1)
		end
	end)
	task.delay(rise + hold, function()
		for _, q in posts do
			Grit.throw("water", at + q[2] * r0 + Vector3.new(0, high, 0), q[2] + Vector3.yAxis * 0.7, 5, 34, 0.35, at.Y, D.Colors.water)
		end
		Audio.play("splash", at, 0.8)
	end)
end
-- lightning out of the sky: one jagged bolt with branches, gone at once
function V.strike(at, high)
	at = floor(at)
	local pale = Color3.fromRGB(206, 226, 255)
	local function bolt(a, b, n, w, far)
		local prev, joints = a, {}
		for i = 1, n do
			local p = a:Lerp(b, i / n) + (if i < n then Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * far else Vector3.zero)
			local s = part(Vector3.new(w, w, (p - prev).Magnitude + w), CFrame.lookAt(prev:Lerp(p, 0.5), p), pale, Enum.Material.Neon, 0)
			task.delay(0.1, tween, s, 0.08, { Transparency = 1 })
			Debris:AddItem(s, 0.2)
			joints[i], prev = p, p
		end
		return joints
	end
	local main = bolt(at + Vector3.new(5, high, 3), at, 8, 0.5, 8)
	for i = 1, 3 do
		local a = i * 2.1 + math.random()
		local from = main[3 + i]
		bolt(from, from + Vector3.new(math.cos(a) * 9, -7, math.sin(a) * 9), 4, 0.22, 3)
	end
	V.emit("flash", at + Vector3.new(0, 1, 0), 2, pale, 1.6)
	V.skirt(at, 9, Color3.fromRGB(120, 116, 112))
	V.debris(at, 6, 7)
	V.scar(at, 6)
	light(at + Vector3.new(0, 5, 0), pale, 60, 0.25)
	Audio.play("zap", at, 0.8)
	Audio.play("boom", at, 1.2)
end
function V.song(at, r)
	V.swell(at, 8, r, 5, 0.4, 0.3, 0.55)
	light(at + Vector3.new(0, 4, 0), D.Colors.sea, 60, 1)
	Audio.play("bell2", at, 0.6)
	Audio.play("shimmer", at, 0.8)
end
-- fire thrown out of a hand along the ground. k: how long it was held, 0 to 1
function V.blast(from, way, len, k)
	local hand = from + way * 2.5 + Vector3.new(0, 0.6, 0)
	local hot, r = Color3.fromRGB(255, 150, 64), 1.8 + 1.5 * k
	V.emit("flash", hand, 4, hot, 2.2 + 1.6 * k)
	Grit.throw("spark", hand, way + Vector3.yAxis * 0.25, math.floor(30 + 24 * k), 66 + 34 * k, 0.5, floor(from).Y)
	for i = 1, 4 do
		task.delay(i * 0.035, function()
			local at = floor(from + way * len * (i / 4.4))
			V.emit("flash", at + Vector3.new(0, 1.5 + i * 0.5, 0), 4, hot, r * (0.8 + i * 0.2))
			if k > 0.5 then -- held: it opens into a cone
				local side = way:Cross(Vector3.yAxis) * i * 1.5
				V.emit("flash", at + side + Vector3.new(0, 1.5, 0), 3, hot, r * (0.6 + i * 0.2))
				V.emit("flash", at - side + Vector3.new(0, 1.5, 0), 3, hot, r * (0.6 + i * 0.2))
			end
			V.emit("smoke", at + Vector3.new(0, 1 + i * 0.4, 0), 10, Color3.fromRGB(84, 74, 72), r * (0.5 + i * 0.12))
			V.debris(at, 6 + 5 * k, 6)
			if i % 2 == 0 then
				V.scar(at, 4 + i * 0.8 + 2 * k)
			end
		end)
	end
	if k > 0.5 then
		V.skirt(floor(from), 7, Color3.fromRGB(122, 112, 104))
	end
	light(hand, hot, 40 + 20 * k, 0.35)
	local near = math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - from).Magnitude / 150, 0, 1)
	V.shake((0.6 + 0.5 * k) * near, 0.4)
	Audio.play("boom", from, 1.15 - 0.3 * k, 1 + 0.3 * k)
	Audio.play("rock", from)
end
-- ground on which nothing can be hurt: a shell standing in the floor, and slow embers rising inside it
function V.refuge(at, r, last)
	local s = part(Vector3.one * 2, CFrame.new(at), D.Colors.ember, Enum.Material.ForceField, 0.25)
	s.Shape = Enum.PartType.Ball
	tween(s, 0.4, { Size = Vector3.one * r * 2 }, Enum.EasingStyle.Back)
	task.delay(last - 0.5, tween, s, 0.5, { Transparency = 1 })
	Debris:AddItem(s, last)
	light(at + Vector3.new(0, 3, 0), D.Colors.ember, r * 2.4, last)
	Audio.play("bell2", at, 0.8)
	task.spawn(function()
		for _ = 1, math.floor(last / 0.3) do
			local a, d = math.random() * 6.283, math.sqrt(math.random()) * r * 0.8
			V.emit("glow", at + Vector3.new(math.cos(a) * d, 0.6, math.sin(a) * d), 2, D.Colors.ember, 0.7)
			task.wait(0.3)
		end
	end)
end
function V.tide(at, r)
	for i = 0, 2 do
		task.delay(i * 0.14, function()
			V.ring(at, 1, r, 0.9, D.Colors.sea, 14)
		end)
	end
	V.emit("drop", at, 40, D.Colors.sea, 1.6)
	V.emit("glow", at + Vector3.new(0, 2, 0), 40, D.Colors.sea, 1.8)
	dome(at, 3, r * 0.6, D.Colors.sea, 0.9)
	light(at + Vector3.new(0, 4, 0), D.Colors.sea, 50, 0.9)
	Audio.play("splash", at)
	Audio.play("shimmer", at)
end
function V.zap(a, b)
	local prev = a
	for i = 1, 5 do
		local n = a:Lerp(b, i / 5) + (if i < 5 then Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 4 else Vector3.zero)
		local s = part(Vector3.new(0.25, 0.25, (n - prev).Magnitude), CFrame.lookAt(prev:Lerp(n, 0.5), n), D.Colors.storm)
		tween(s, 0.2, { Transparency = 1, Size = Vector3.new(0.02, 0.02, s.Size.Z) })
		Debris:AddItem(s, 0.2)
		prev = n
	end
	light(b, D.Colors.storm, 20, 0.2)
	Audio.play("zap", b)
end
function V.burst(pos, el, scale)
	local c = D.Elements[el].color
	V.emit("flash", pos, 2, c, 1.6 * scale)
	V.emit("spark", pos, 34, c, 1.4)
	light(pos, c, 34, 0.4)
	if el == "Frost" then
		for i = 1, 9 do
			local d = CFrame.Angles(math.random() * 6, math.random() * 6, 0)
			local s = part(Vector3.new(0.6, 0.6, 1), CFrame.new(pos) * d, c, Enum.Material.Glass, 0.2)
			tween(s, 0.5, { Size = Vector3.new(0.4, 0.4, 5 * scale), CFrame = CFrame.new(pos) * d * CFrame.new(0, 0, -3 * scale), Transparency = 1 }, Enum.EasingStyle.Quart)
			Debris:AddItem(s, 0.5)
		end
		Audio.play("ice", pos)
	else
		V.emit("drop", pos, 30, c, 1.2)
		Audio.play("hitBig", pos)
	end
end

function V.slash(cf, size, color) -- crescent afterimage for big cuts
	for i = -2, 2 do -- thin sparks running along the cut, not a row of glowing bricks
		local at = cf * CFrame.Angles(0, math.rad(i * 30), 0) * CFrame.new(0, 0, -size)
		V.spray(at.Position, -at.RightVector, { 7, 10, 1.3, 0.3 }, color:Lerp(STEEL, 0.4), "line", 1)
	end
end

------------------------------------------------------------------- projectiles
local shots = {}
function V.proj(id, kind, pos, vel, life, color, target, homing, hug)
	local p
	local s = { pos = pos, vel = vel, t = os.clock(), life = life, target = target, homing = homing, hug = hug, kind = kind, color = color }
	if kind == "great" then
		p = part(Vector3.new(0.34, 0.34, 11), CFrame.lookAlong(pos, vel), Color3.fromRGB(74, 62, 48), Enum.Material.Wood)
		local tip = Instance.new("SpecialMesh") -- a thorn: thick at the front, drawn out to nothing behind
		tip.MeshType, tip.Scale = Enum.MeshType.Sphere, Vector3.new(2.6, 2.6, 1)
		tip.Parent = p
		V.emit("flash", pos, 2, color, 1.2)
		V.emit("dust", floor(pos), 6, Color3.fromRGB(128, 122, 116), 1)
		light(pos, color, 34, 0.3)
		Audio.play("arrow", pos, 0.5, 1.4)
		Audio.play("swingBig", pos, 0.8)
	elseif kind == "arrow" or kind == "harpoon" then
		p = part(if kind == "arrow" then Vector3.new(0.16, 0.16, 3.4) else Vector3.new(0.35, 0.35, 7), CFrame.lookAlong(pos, vel), color, if kind == "arrow" then nil else Enum.Material.Metal)
		Audio.play("arrow", pos, if kind == "arrow" then 1 else 0.6)
	elseif kind == "wave" then
		p = part(Vector3.one, CFrame.lookAlong(pos, vel), color, nil, 1)
		s.fx = Storm.blade(pos, vel, color)
		Audio.play("swingBig", pos)
	elseif kind == "cyclone" then
		p = part(Vector3.one, CFrame.new(pos), color, nil, 1)
		s.fx = Storm.funnel(pos, color)
		Audio.play("swingBig", pos, 0.55)
	else
		p = part(Vector3.one * (if kind == "orb" then (if vel.Magnitude < 25 then 5.5 else 2.4) elseif kind == "jar" then 1.1 else 1.3), CFrame.new(pos), color:Lerp(WHITE, 0.45))
		p.Shape = Enum.PartType.Ball
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = color, 16, 3 * Storm.lamp()
		l.Parent = p
		Audio.play("cast", pos)
	end
	if kind ~= "wave" and kind ~= "cyclone" then
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		local w = if kind == "arrow" then 0.18 elseif kind == "great" then 0.42 else 0.6
		a0.Position, a1.Position = Vector3.new(0, w, 0), Vector3.new(0, -w, 0)
		a0.Parent, a1.Parent = p, p
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1, t.Color, t.LightEmission, t.FaceCamera = a0, a1, ColorSequence.new(color), 1, true
		t.Lifetime, t.Transparency, t.WidthScale = if kind == "arrow" then 0.14 else 0.32, NumberSequence.new(0.15, 1), NumberSequence.new(1, 0)
		if kind == "great" then
			t.Lifetime, t.Transparency, t.LightEmission = 0.3, NumberSequence.new(0.45, 1), 0.5
		end
		t.Parent = p
	end
	s.part = p
	shots[id] = s
end
-- a chain flung out and hauled back
function V.chain(from, to)
	local n = 16
	local links = {}
	for i = 1, n do
		links[i] = part(Vector3.new(if i % 2 == 0 then 1 else 0.35, 0.4, 1.9), CFrame.new(to), Color3.fromRGB(150, 128, 92), Enum.Material.SmoothPlastic)
	end
	Audio.play("metal", to, 0.7)
	V.emit("spark", to, 14, Color3.fromRGB(255, 190, 110), 1)
	local t0, c = os.clock(), nil
	c = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		if t > 0.7 or not from.Parent then
			c:Disconnect()
			for _, l in links do
				l:Destroy()
			end
			return
		end
		local a = from.Position + Vector3.new(0, 1.5, 0)
		local reach = if t < 0.12 then t / 0.12 else 1 - math.max(0, t - 0.2) / 0.5
		local tip = a:Lerp(to + Vector3.new(0, 1.5, 0), reach)
		for i, l in links do
			local k = (i - 0.5) / n
			l.CFrame = CFrame.lookAt(a:Lerp(tip, k) + Vector3.new(0, math.sin(k * math.pi) * -1.2, 0), tip + Vector3.new(0, 0.01, 0.01))
		end
	end)
end
function V.vanish(m, dur, color)
	local r = m:FindFirstChild("HumanoidRootPart")
	if not r then
		return
	end
	local gale = m:GetAttribute("Aura") == "Gale"
	local size, hum = m:GetScale(), m:FindFirstChildOfClass("Humanoid")
	local foot = r.Size.Y / 2 + (if hum then hum.HipHeight else 2)
	if gale then
		Storm.gust(r.Position, foot, size, color, 0.6)
		V.hide(m, true)
	else
		V.emit("smoke", r.Position, 16, Color3.fromRGB(70, 72, 90), 2)
		V.emit("glow", r.Position, 14, color, 1.4)
	end
	Audio.play("swingBig", r, 0.7)
	local hid = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") or p:IsA("Decal") then
			hid[p] = p.LocalTransparencyModifier
			p.LocalTransparencyModifier = 1
		end
	end
	task.delay(dur, function()
		for p, was in hid do
			p.LocalTransparencyModifier = was
		end
		if r.Parent then
			if gale then
				V.hide(m, false)
				Storm.gust(r.Position, foot, size, color, 0.4)
				return
			end
			V.emit("smoke", r.Position, 14, Color3.fromRGB(70, 72, 90), 2)
			V.ring(r.Position - Vector3.new(0, 4, 0), 2, 14, 0.35, color, 8)
		end
	end)
end

function V.projEnd(id, at, blast)
	local s = shots[id]
	if not s then
		return
	end
	shots[id] = nil
	s.part.Transparency = 1
	Debris:AddItem(s.part, 0.35)
	if s.fx then
		s.fx:stop()
	end
	if s.kind ~= "wave" then
		V.emit("spark", at, 10, s.color, 0.8)
	end
	if blast > 0 then
		V.emit("flash", at, 1, s.color, 1.2)
		V.emit("glow", at, 12, s.color)
		light(at, s.color, 18, 0.25)
		Audio.play("fire", at, 1.5, 0.5)
	end
end
RunService.PreRender:Connect(function(dt)
	for id, s in shots do
		if os.clock() - s.t > s.life + 0.4 then
			V.projEnd(id, s.pos, 0)
			continue
		end
		local tr = s.homing > 0 and s.target and s.target:FindFirstChild("HumanoidRootPart")
		if tr then
			local w = tr.Position - s.pos
			if w.Magnitude > 4 then
				s.vel = s.vel:Lerp(w.Unit * s.vel.Magnitude, math.min(1, s.homing * dt)).Unit * s.vel.Magnitude
			end
		end
		s.pos += s.vel * dt
		if s.hug then
			s.pos = Vector3.new(s.pos.X, floor(s.pos + Vector3.new(0, 4, 0)).Y + 2.4, s.pos.Z)
		end
		s.part.CFrame = CFrame.lookAlong(s.pos, s.vel)
		if s.fx then
			s.fx:step(dt, s.part.CFrame)
		end
	end
end)

-- expanding ground wave the player must clear
function V.wave(at, maxR, dur, color)
	local p, f, s = disc(at, 1, color, 0, 20)
	tween(p, dur, { Size = Vector3.new(maxR * 2, 0.05, maxR * 2) }, Enum.EasingStyle.Linear)
	tween(s, dur, { Thickness = 5 }, Enum.EasingStyle.Linear)
	Debris:AddItem(p, dur)
	local segs, t0 = {}, os.clock()
	for i = 1, 36 do
		segs[i] = part(Vector3.new(1, 2.6, 0.5), CFrame.new(at), color:Lerp(WHITE, 0.25), Enum.Material.Neon, 0.25)
	end
	local c
	c = RunService.PreRender:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 then
			c:Disconnect()
			for _, q in segs do
				q:Destroy()
			end
			return
		end
		local r = k * maxR
		for i, q in segs do
			local a = i / 36 * 6.2832
			q.Size = Vector3.new(r * 0.176, 2.6, 0.5)
			q.CFrame = CFrame.new(at + Vector3.new(math.cos(a) * r, 1, math.sin(a) * r)) * CFrame.Angles(0, -a + math.pi / 2, 0) * CFrame.Angles(0.35, 0, 0)
		end
	end)
	Audio.play("boom", at, 1.3, 0.6)
end

-- a bed of thorns that lingers
function V.briar(at, r, dur, color)
	V.emit("smoke", at, 10, Color3.fromRGB(90, 60, 70), r / 8)
	Audio.play("rock", at, 1.3)
	local p, f, s = disc(at, r, color, 0.2, 6)
	local list = {}
	for i = 1, 16 do
		local a, d = i * 2.4, r * 0.92 * math.sqrt(i / 16)
		local g = floor(at + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d))
		local h = 2.6 + (i % 4) * 0.9
		local cf = CFrame.new(g) * CFrame.Angles(math.sin(a) * 0.4, a, math.cos(a) * 0.4)
		local t = part(Vector3.new(0.7, h, 0.7), cf * CFrame.new(0, -h, 0), if i % 4 == 0 then color else Color3.fromRGB(74, 40, 58), Enum.Material.SmoothPlastic)
		tween(t, 0.22, { CFrame = cf * CFrame.new(0, h * 0.42, 0) }, Enum.EasingStyle.Back)
		list[i] = t
	end
	task.delay(dur - 0.4, function()
		for _, t in list do
			tween(t, 0.4, { CFrame = t.CFrame - Vector3.new(0, 6, 0) })
			Debris:AddItem(t, 0.45)
		end
		tween(f, 0.4, { BackgroundTransparency = 1 })
		tween(s, 0.4, { Transparency = 1 })
		Debris:AddItem(p, 0.45)
	end)
end
-- the arena drowns; only the lit circles are dry
function V.flood(c, radius, spots, r, dur, color)
	V.tele(c, radius, dur, color)
	Audio.play("bell", nil, 0.6, 1.4)
	for _, at in spots do
		local p, f, s = disc(at, r, D.Colors.gold, 0.45, 12)
		local beam = part(Vector3.new(60, r * 2, r * 2), CFrame.new(at + Vector3.new(0, 30, 0)) * CFrame.Angles(0, 0, math.pi / 2), D.Colors.gold, Enum.Material.Neon, 0.82)
		beam.Shape = Enum.PartType.Cylinder
		local mark = part(Vector3.new(70, 1.4, 1.4), beam.CFrame, D.Colors.gold, Enum.Material.Neon, 0.2)
		mark.Shape = Enum.PartType.Cylinder
		task.delay(dur + 0.5, function()
			for _, q in { beam, mark } do
				tween(q, 0.4, { Transparency = 1 })
				Debris:AddItem(q, 0.4)
			end
			p:Destroy()
		end)
	end
	task.delay(dur, function()
		V.shake(1, 0.9)
		Audio.play("splash", nil, 0.7, 1.5)
		Audio.play("boom", c, 0.8, 1.2)
		local water = part(Vector3.new(3, radius * 2, radius * 2), CFrame.new(c - Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(70, 160, 190), Enum.Material.SmoothPlastic, 0.35)
		water.Shape = Enum.PartType.Cylinder
		tween(water, 0.35, { Position = c + Vector3.new(0, 2.2, 0) }, Enum.EasingStyle.Back)
		task.delay(0.8, function()
			tween(water, 0.9, { Position = c - Vector3.new(0, 4, 0), Transparency = 1 })
			Debris:AddItem(water, 0.95)
		end)
		for i = 1, 14 do
			local a, d = i * 2.4, radius * math.sqrt(i / 15)
			local at = c + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
			local dry = false
			for _, q in spots do
				dry = dry or (q - at).Magnitude < r + 6
			end
			if not dry then
				pillar(at, 9, 34, color, 0.7)
				V.emit("drop", at, 16, color:Lerp(WHITE, 0.4), 1.6)
			end
		end
	end)
end

function V.dissolve(model, boss, color)
	task.delay(if boss then 2 else 0.75, function()
		local parts = {}
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				table.insert(parts, d)
			end
		end
		for _, d in parts do
			tween(d, if boss then 2.6 else 1.2, { Transparency = 1 })
		end
		for i = 1, if boss then 26 else 7 do
			local d = parts[math.random(#parts)]
			if d and d.Parent then
				V.emit("glow", d.Position, if boss then 14 else 5, color, if boss then 1.8 else 1)
			end
			task.wait(0.1)
		end
	end)
end

return V
