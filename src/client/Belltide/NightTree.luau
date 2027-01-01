-- The violet tree, far out over the western sea: a hollow trunk with light burning inside it, a slow storm turning over the
-- crown, rings of old writing round the trunk, and lost lights that circle it and never land.
local RS = game:GetService("ReplicatedStorage")
local Assets = RS:WaitForChild("Assets")
local Art = Assets:WaitForChild("Fx")
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local TRUE = V3(-3000, -20, 2650) -- parts past 3000 studs are not drawn, so the tree keeps within reach of the eye
local K = 0.72
local T = {}
local HUB = CF()

local model = Assets:WaitForChild("NightTree"):Clone()
model.Name = "FarTree"
local function ghost(name, size, col, tr)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Transparency = name, size, col or rgb(255, 255, 255), tr or 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Material = true, false, false, false, false, Enum.Material.Neon
	p.Parent = model
	return p
end
local function disc(name, art, size, col, tr, bright)
	local p = ghost(name, V3(size, 1, size))
	for _, f in { Enum.NormalId.Top, Enum.NormalId.Bottom } do
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.Brightness, g.ClipsDescendants = f, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(1024, 1024), 0, bright or 1, false
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency, i.Size, i.Image, i.ImageColor3, i.ImageTransparency = 1, UDim2.fromScale(1, 1), Art:GetAttribute(art), col, tr
		i.Parent = g
		g.Parent = p
	end
	return p
end
local core = ghost("Core", V3(1, 1, 1))
core.CFrame = CF()
local function pin(y, x, z)
	local a = Instance.new("Attachment")
	a.Position = V3(x or 0, y, z or 0)
	a.Parent = core
	return a
end
local function beam(a, b, w0, w1, col, tr, speed, len)
	local q = Instance.new("Beam")
	q.Attachment0, q.Attachment1, q.Width0, q.Width1, q.FaceCamera = a, b, w0, w1, true
	q.Texture, q.TextureMode, q.TextureLength, q.TextureSpeed = Art:GetAttribute("ribbon"), Enum.TextureMode.Stretch, len or 1, speed
	q.Color, q.LightEmission, q.LightInfluence, q.Brightness = ColorSequence.new(col), 1, 0, 1.6
	q.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, tr), NumberSequenceKeypoint.new(0.8, tr), NumberSequenceKeypoint.new(1, 1) })
	q.Segments = 24
	q.Parent = core
	return q
end
-- light climbs the hollow trunk, passes through the crown and feeds the storm
beam(pin(-40), pin(2260), 260, 420, rgb(206, 150, 255), 0.35, 0.16)
beam(pin(200), pin(2160), 110, 150, rgb(255, 224, 255), 0.25, 0.3)
-- the glow behind it, so the outline is cut out of light
local sky = ghost("Sky", V3(2040, 2040, 1))
local gale
do
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.Brightness, g.ClipsDescendants = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(1024, 1024), 0, 3, true
	-- a slow wheel of storm standing behind the crown, with light inside it (dark cloud would only fade into the haze)
	for k, q in { { "glow", 0.7, rgb(120, 50, 210), 0.45 }, { "storm", 0.98, rgb(190, 120, 255), 0 }, { "storm", 0.6, rgb(255, 190, 255), 0.15 } } do
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency, i.AnchorPoint, i.Position, i.Size, i.Image, i.ImageColor3, i.ImageTransparency, i.ZIndex = 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(q[2], q[2]), Art:GetAttribute(q[1]), q[3], q[4], k
		i.Parent = g
		if k == 2 then
			gale = i
		end
	end
	g.Parent = sky
end
-- what turns: { part, height, tilt, speed }
local turning = {
	{ disc("Storm", "storm", 2040, rgb(255, 255, 255), 0.02, 1.7), 2080, 0.5, 0.030 },
	{ disc("StormIn", "storm", 1120, rgb(255, 220, 255), 0.15, 2), 2030, 0.5, 0.075 },
	{ disc("Ring", "ring", 1700, rgb(255, 208, 140), 0.05, 2.2), 800, 0.30, -0.05 },
	{ disc("RingIn", "ring", 1050, rgb(214, 160, 255), 0.1, 2.2), 1080, 0.22, 0.09 },
	{ disc("RingLow", "ring", 2040, rgb(150, 110, 255), 0.35, 1.8), 120, 0.12, 0.03 },
}
-- the lost lights
local rng = Random.new(3)
local lights = {}
for i = 1, 9 do
	local gold = i % 3 == 0
	local col = if gold then rgb(255, 214, 140) else rgb(226, 178, 255)
	local p = ghost("Light", V3(1, 1, 1) * (if gold then 22 else 15), col, 0)
	p.Shape = Enum.PartType.Ball
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = V3(0, 9, 0), V3(0, -9, 0)
	a.Parent, b.Parent = p, p
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1, t.Lifetime, t.LightEmission, t.LightInfluence, t.Brightness, t.FaceCamera, t.MinLength = a, b, 7, 1, 0, 2, true, 3
	t.Color, t.Transparency, t.WidthScale = ColorSequence.new(col, rgb(120, 70, 220)), NumberSequence.new(0.1, 1), NumberSequence.new(1, 0)
	t.Parent = p
	table.insert(lights, { p = p, trail = t, r = rng:NextNumber(480, 1050), y = rng:NextNumber(300, 1800), a = rng:NextNumber(0, 6.28), v = rng:NextNumber(0.1, 0.2) * (if i % 4 == 0 then -1 else 1), b = rng:NextNumber(0, 6.28), h = rng:NextNumber(60, 170) })
end
-- petals come off the crown and take a long time to reach the sea
local crown = ghost("Shed", V3(1500, 60, 1400))
do
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.LightInfluence, e.LightEmission, e.Brightness = Art:GetAttribute("petal"), 0, 0.5, 1.4
	e.Color = ColorSequence.new(rgb(240, 200, 255), rgb(150, 96, 230))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.1, 17, 6), NumberSequenceKeypoint.new(1, 6) })
	e.Rate, e.Lifetime, e.Speed, e.EmissionDirection, e.SpreadAngle = 14, NumberRange.new(14, 20), NumberRange.new(26, 48), Enum.NormalId.Bottom, Vector2.new(24, 24)
	e.Rotation, e.RotSpeed, e.Acceleration, e.Drag = NumberRange.new(0, 360), NumberRange.new(-50, 50), V3(5, 0, 2), 0
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.1), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = crown
end
crown.CFrame = CF(0, 1650, 0)
model.WorldPivot = CF()
-- lightning, now and then, from the storm into the crown
local bolts, flash, nextBolt = {}, 0, 4
for i = 1, 14 do
	bolts[i] = ghost("Bolt", V3(9, 9, 100), rgb(236, 214, 255), 1)
end
local function strike()
	flash = 0.34
	local a = rng:NextNumber(0, 6.28)
	local top, low = V3(math.cos(a) * 420, 2060, math.sin(a) * 420), V3(math.cos(a) * rng:NextNumber(200, 760), 1560, math.sin(a) * rng:NextNumber(200, 760))
	local p, fork = top, nil
	for i, b in bolts do
		local main = i <= 9
		if i == 10 then
			p = fork
		end
		local f = if main then i / 9 else (i - 9) / 5
		local to = (if main then top:Lerp(low, f) else fork + V3(math.cos(a + 1) * 260, -230, math.sin(a + 1) * 260) * f) + V3(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) * (if main and i == 9 then 0 else 58)
		local d = (to - p).Magnitude
		local w = if main then 11 else 6
		b.Size = V3(w, w, d + 6) * K
		b.CFrame = HUB * CFrame.lookAt((p + to) / 2 * K, to * K)
		p = to
		if i == 4 then
			fork = to
		end
	end
end

-- the whole tree is modelled large, then brought down so its crown fits in the view from the island
model:ScaleTo(K)
sky.Size = V3(2040, 2040, 1)
local shown, turn, acc = false, 0, 1
-- a little light of your own, so your armour can be read in the Hall and at night
local fill = Instance.new("PointLight")
fill.Name, fill.Color, fill.Range, fill.Brightness, fill.Shadows = "Fill", rgb(206, 200, 236), 9, 0.9, false
function T.step(dt, show, bin)
	local c = game:GetService("Players").LocalPlayer.Character
	local at = c and c:FindFirstChild("UpperTorso")
	if at and fill.Parent ~= at then
		pcall(function()
			fill.Parent = at
		end)
	end
	if show ~= shown then
		shown = show
		model.Parent = if show then bin else nil
		for _, l in lights do
			l.trail:Clear()
		end
	end
	if not show then
		return
	end
	local eye = workspace.CurrentCamera.CFrame.Position
	local to = V3(TRUE.X - eye.X, 0, TRUE.Z - eye.Z)
	local p0 = V3(eye.X, TRUE.Y, eye.Z) + to.Unit * math.min(to.Magnitude, 1980)
	local moved = (p0 - HUB.Position).Magnitude > 1.5
	acc += dt
	turn += dt
	if moved then
		HUB = CF(p0)
		model:PivotTo(HUB)
	elseif acc < 0.033 then
		return
	end
	acc = 0
	nextBolt -= math.min(dt, 0.1) * 2
	if nextBolt < 0 then
		nextBolt = rng:NextNumber(4, 13)
		strike()
	end
	if flash > -1 then
		flash -= 0.033
		local on = flash > 0.22 or (flash > 0.06 and flash < 0.15)
		for _, b in bolts do
			b.Transparency = if on then 0 else 1
		end
		if flash <= 0 then
			flash = -2
		end
	end
	local parts, cfs = {}, {}
	local face = CFrame.lookAt(Vector3.zero, -to.Unit) -- everything leans towards the island so the shapes can be read from the ground
	for _, q in turning do
		table.insert(parts, q[1])
		table.insert(cfs, HUB * CF(0, q[2] * K, 0) * face * CFrame.Angles(q[3], 0, 0) * CFrame.Angles(0, turn * q[4], 0))
	end
	for _, l in lights do
		local a = l.a + turn * l.v
		table.insert(parts, l.p)
		table.insert(cfs, HUB * CF(math.cos(a) * l.r * K, (l.y + math.sin(a * 2 + l.b) * l.h) * K, math.sin(a) * l.r * K))
	end
	table.insert(parts, sky)
	table.insert(cfs, HUB * face * CF(0, 1230, 480))
	gale.Rotation = turn * -1.5
	workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end
return T
