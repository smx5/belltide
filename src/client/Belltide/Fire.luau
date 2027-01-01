-- Every flame in the game. The map only marks where fire is (tag "Fire", attributes Size and Tint);
-- this draws it on the player's own screen, in one of a few styles, and only for the fires close enough to matter.
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Art = RS:WaitForChild("Assets"):WaitForChild("Fx")
local V3, rgb, NR = Vector3.new, Color3.fromRGB, NumberRange.new
local SPARK, SMOKE, PUFF = "rbxasset://textures/particles/sparkles_main.dds", "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds"
local WARM = rgb(255, 160, 70)
local REACH = 230
local Fire = { default = "B" }

local function NS(t)
	local k = {}
	for i, q in t do
		k[i] = NumberSequenceKeypoint.new(q[1], q[2], q[3] or 0)
	end
	return NumberSequence.new(k)
end
local function CSq(...)
	local t = { ... }
	local k = {}
	for i, c in t do
		k[i] = ColorSequenceKeypoint.new((i - 1) / (#t - 1), c)
	end
	return ColorSequence.new(k)
end
local function emit(f, y, props)
	local at = Instance.new("Attachment")
	at.Parent = workspace.Terrain
	at.WorldCFrame = CFrame.new(f.pos + V3(0, y, 0))
	local e = Instance.new("ParticleEmitter")
	e.LightInfluence, e.EmissionDirection = 0, Enum.NormalId.Top
	for k, v in props do
		e[k] = v
	end
	e.Parent = at
	table.insert(f.made, at)
	return e
end
-- one tongue of fire drawn as a 64 frame loop. Two or three overlap, each fading in and out, so it never blinks
local function tongue(f, art, k, bright, extra)
	local s = f.size * k
	local e = emit(f, s * 0.86, {
		Texture = art, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8, FlipbookMode = Enum.ParticleFlipbookMode.Loop, FlipbookFramerate = NR(26, 32), FlipbookStartRandom = true,
		Orientation = Enum.ParticleOrientation.FacingCameraWorldUp, Rate = 2.4, Lifetime = NR(1.2), Speed = NR(0.02), Size = NS({ { 0, s * 0.92 }, { 0.5, s * 1.04, s * 0.05 }, { 1, s * 0.9 } }),
		Transparency = NS({ { 0, 1 }, { 0.22, 0 }, { 0.78, 0 }, { 1, 1 } }), LightEmission = 0.35, Brightness = bright,
	})
	for q, v in extra or {} do
		e[q] = v
	end
	return e
end
local function embers(f, rate, col)
	emit(f, f.size * 0.7, {
		Texture = SPARK, Color = ColorSequence.new(col:Lerp(rgb(255, 255, 255), 0.35), col), LightEmission = 1, Brightness = 2.4, Rate = rate, Lifetime = NR(0.9, 2), Speed = NR(2 * f.size ^ 0.5, 5 * f.size ^ 0.5),
		Size = NS({ { 0, 0.09 * f.size ^ 0.5 + 0.06 }, { 1, 0 } }), SpreadAngle = Vector2.new(22, 22), Drag = 0.8, Acceleration = V3(0.5, 2.2, 0),
	})
end
local function smoke(f, rate)
	emit(f, f.size * 1.5, {
		Texture = SMOKE, Color = ColorSequence.new(rgb(70, 64, 72), rgb(40, 38, 46)), LightInfluence = 0.7, Rate = rate, Lifetime = NR(1.8, 3), Speed = NR(1.6, 2.8), RotSpeed = NR(-20, 20), Rotation = NR(0, 360),
		Size = NS({ { 0, f.size * 0.35 }, { 1, f.size * 1.5 } }), Transparency = NS({ { 0, 1 }, { 0.25, 0.8 }, { 1, 1 } }), SpreadAngle = Vector2.new(8, 8), Acceleration = V3(0.6, 0.4, 0),
	})
end
local function hue(f)
	return if f.cold then CSq(f.tint:Lerp(rgb(255, 255, 255), 0.25), f.tint) else nil
end
Fire.styles = {
	A = { name = "PAINTED FLAME", draw = function(f) -- three flat tones with a hard edge, like the drawn clothes
		tongue(f, Art:GetAttribute(if f.cold then "ashtoon" else "toon"), 1, 1.35, { Color = hue(f) or ColorSequence.new(rgb(255, 255, 255)), LightEmission = 0.1, Rate = 1.7 })
		embers(f, 4, f.tint) smoke(f, 1.6)
	end },
	B = { name = "LIVING FIRE", draw = function(f) -- soft and hot, white heart, sparks and smoke
		local art = Art:GetAttribute(if f.cold then "ashsoft" else "soft")
		local c = hue(f)
		tongue(f, art, 1.12, 1.35, { Color = c or CSq(rgb(255, 226, 206), rgb(255, 190, 160)), LightEmission = 0.7 })
		tongue(f, art, 0.6, 1.65, { ZOffset = 0.5, Color = ColorSequence.new(if c then rgb(255, 255, 255) else rgb(255, 244, 220)), LightEmission = 0.9 })
		embers(f, 7, f.tint) smoke(f, 2.6)
	end },
	C = { name = "CLASSIC ROBLOX", draw = function(f) -- the Fire object everybody knows
		local p = Instance.new("Part")
		p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CFrame = V3(0.6, 0.2, 0.6), 1, true, false, false, false, CFrame.new(f.pos)
		local x = Instance.new("Fire")
		x.Color, x.SecondaryColor, x.Size, x.Heat = if f.cold then f.tint else rgb(236, 139, 70), if f.cold then f.tint:Lerp(rgb(255, 255, 255), 0.5) else rgb(139, 80, 55), math.clamp(f.size * 2.1, 2, 30), 7
		x.Parent = p
		p.Parent = workspace.Terrain
		table.insert(f.made, p)
	end },
	D = { name = "ROLLING BLAZE", draw = function(f) -- a tall fire built from many small tongues climbing over each other
		local a, b = f.tint:Lerp(rgb(255, 246, 214), 0.72), f.tint
		local dark = if f.cold then f.tint:Lerp(rgb(20, 14, 50), 0.45) else rgb(196, 44, 18)
		emit(f, f.size * 0.2, { Texture = PUFF, Color = CSq(a, b, dark), LightEmission = 0.85, Brightness = 2, Rate = 26, Lifetime = NR(0.5, 0.95), Speed = NR(1.9 * f.size, 2.9 * f.size), SpreadAngle = Vector2.new(9, 9), Rotation = NR(-14, 14), RotSpeed = NR(-30, 30),
			Size = NS({ { 0, f.size * 0.62 }, { 0.3, f.size * 0.72, f.size * 0.1 }, { 1, f.size * 0.1 } }), Transparency = NS({ { 0, 0.6 }, { 0.15, 0.12 }, { 0.7, 0.35 }, { 1, 1 } }) })
		emit(f, f.size * 0.15, { Texture = PUFF, Color = ColorSequence.new(rgb(255, 250, 226), a), LightEmission = 1, Brightness = 2.6, ZOffset = 0.5, Rate = 14, Lifetime = NR(0.3, 0.5), Speed = NR(1.2 * f.size, 2 * f.size), SpreadAngle = Vector2.new(6, 6),
			Size = NS({ { 0, f.size * 0.44 }, { 1, f.size * 0.08 } }), Transparency = NS({ { 0, 0.35 }, { 1, 1 } }) })
		embers(f, 9, f.tint) smoke(f, 2)
	end },
	E = { name = "GHOST FIRE", draw = function(f) -- cold and thin: the dream's own fire
		tongue(f, Art:GetAttribute("wisp"), 1.25, 1.7, { LightEmission = 0.8 })
		tongue(f, Art:GetAttribute("wisp"), 0.7, 2.2, { LightEmission = 1, ZOffset = 0.4 })
		embers(f, 6, rgb(120, 210, 255))
	end },
}

local all = {}
local function clear(f)
	for _, x in f.made do
		x:Destroy()
	end
	f.made, f.on = {}, nil
end
local function build(f, id)
	clear(f)
	f.on = id
	Fire.styles[id].draw(f)
	if f.light then
		f.light.Color = if id == "E" then rgb(110, 190, 255) else f.glow
	end
end
local function add(x)
	if all[x] then
		return
	end
	local pos = if x:IsA("Attachment") then x.WorldPosition else x.Position - V3(0, x.Size.Y / 2, 0)
	local tint = x:GetAttribute("Tint")
	local light = x:FindFirstChildWhichIsA("PointLight") or (if x:IsA("Attachment") then x.Parent:FindFirstChildWhichIsA("PointLight") else nil)
	local cold = tint ~= nil and not (tint.R > 0.8 and tint.G > 0.45 and tint.B < 0.6)
	all[x] = { pos = pos, size = x:GetAttribute("Size") or 2.4, tint = tint or WARM, cold = cold, style = x:GetAttribute("Style"), light = light, base = light and light.Brightness, glow = light and light.Color, made = {}, k = math.random() * 40 }
end
local function drop(x)
	if all[x] then
		clear(all[x])
		all[x] = nil
	end
end
CS:GetInstanceAddedSignal("Fire"):Connect(add)
CS:GetInstanceRemovedSignal("Fire"):Connect(drop)
for _, x in CS:GetTagged("Fire") do
	add(x)
end
local at = 0
function Fire.step(dt)
	at += dt
	if at > 0.35 then
		at = 0
		local cam = workspace.CurrentCamera.CFrame.Position
		local now = workspace:GetAttribute("FireStyle") or Fire.default
		local made = 0
		for _, f in all do
			local d = (f.pos - cam).Magnitude
			local want = if d < REACH + f.size * 12 then (f.style or now) else nil
			f.near = d < 120
			if want ~= f.on and made < 6 then -- a few at a time, so walking into a town never hitches
				if want then
					build(f, want)
					made += 1
				else
					clear(f)
				end
			end
		end
	end
	local t = os.clock()
	for _, f in all do
		if f.light and f.near then -- fire breathes; it never pulses evenly
			local q = t + f.k
			f.light.Brightness = f.base * (1 + 0.1 * math.sin(q * 7) + 0.06 * math.sin(q * 13.3) + 0.22 * math.noise(q * 4, f.k))
		end
	end
end
if RunService:IsRunning() then
	RunService.Heartbeat:Connect(Fire.step)
end
return Fire
