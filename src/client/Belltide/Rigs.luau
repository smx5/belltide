-- Animates every tagged character on this client, plus weapon trails, capes and rarity glow.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Rig = require(RS:WaitForChild("Shared"):WaitForChild("Rig"))
local Clips = require(RS.Shared.Clips)
local Cloth = require(script.Parent:WaitForChild("Cloth"))
local Storm = require(script.Parent:WaitForChild("Storm"))
local React = require(script.Parent:WaitForChild("React"))
local Beast = require(RS.Shared:WaitForChild("Beast"))
local D = require(RS.Shared.Data)

local Rigs = { live = {}, onStep = nil }
local live = Rigs.live
local frame = 0

local Ribbon = require(script.Parent:WaitForChild("Ribbon"))
local function trailFor(e, w)
	local tip, hilt = w:WaitForChild("Tip", 5), w:WaitForChild("Hilt", 5)
	if not (tip and hilt) then
		return
	end
	local color = Color3.fromRGB(186, 194, 206) -- bare steel
	local el, rar = w:GetAttribute("Element"), w:GetAttribute("Rarity") or 1
	if el and el ~= "" and D.Elements[el] then
		color = D.Elements[el].color
	elseif rar > 1 then
		color = D.Rarity[rar].color
	else
		local foe = e.model:GetAttribute("Foe")
		if foe then
			color = D.Enemies[foe].color or Color3.fromRGB(230, 120, 110)
		end
	end
	for _, tr in D.Trails do
		if tr.id == w:GetAttribute("Trail") then
			color = tr.color
		end
	end
	-- only the outer part of the blade cuts the air, never the whole length from the hand: that was a white sheet
	local function along(name, k)
		local at = w:FindFirstChild(name)
		if not at then
			at = Instance.new("Attachment")
			at.Name = name
			at.Parent = w
		end
		at.Position = hilt.Position:Lerp(tip.Position, k)
		return at
	end
	local function mk(from, a, col, life, glow)
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = tip, from
		t.Texture, t.TextureMode = Storm.tex.trail, Enum.TextureMode.Stretch
		t.Color = ColorSequence.new(col)
		t.LightEmission, t.LightInfluence, t.FaceCamera = glow, 1 - glow, false
		t.Lifetime, t.MinLength = life, 0.05
		t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(0.5, a + (1 - a) * 0.5), NumberSequenceKeypoint.new(1, 1) })
		t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15) })
		t.Enabled = false
		t.Parent = w
		return t
	end
	if e.ribbon then
		e.ribbon:destroy()
		e.ribbon = nil
	end
	e.trails = {}
	if not e.storm then
		e.ribbon = Ribbon.new(w, color)
		local other = e.model:FindFirstChild("Weapon2")
		if other then
			e.ribbon:blade(other)
		end
	end
	if e.storm then
		e.trails = { mk(along("TrailMid", 0.5), 0.4, color, 0.15, 0.3), mk(along("TrailEdge", 0.9), 0.05, color:Lerp(Color3.new(1, 1, 1), 0.55), 0.09, 0.9) } -- the lance tears streaks out of the air
		for i, t in e.trails do
			t.Texture, t.TextureMode = Storm.tex.trail, Enum.TextureMode.Stretch
			t.Lifetime, t.Brightness = if i == 1 then 0.34 else 0.2, 1.6
		end
	end
	if el and el ~= "" and D.Elements[el] then
		local p = Instance.new("ParticleEmitter")
		p.Texture = if el == "Ember" then "rbxasset://textures/particles/fire_main.dds" else "rbxasset://textures/particles/sparkles_main.dds"
		p.Color = ColorSequence.new(color)
		p.LightEmission, p.Rate, p.Lifetime = 1, 14, NumberRange.new(0.3, 0.6)
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) })
		p.Transparency = NumberSequence.new(0.35, 1)
		p.Speed = NumberRange.new(0.4, 1.4)
		p.Parent = w
	end
	if rar >= 3 then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = color, 9, 1.4
		l.Parent = w
	end
end

local waiting = {} -- a clip asked of somebody whose body has not arrived yet
local function add(m)
	if live[m] then
		return
	end
	local root = m:WaitForChild("HumanoidRootPart", 8)
	local t0 = os.clock()
	local beast = m:GetAttribute("Beast")
	repeat
		local j = if beast then {} else Rig.findJoints(m)
		if beast then -- every joint has to be there, and so does what hangs on it
			for _, d in m:GetDescendants() do
				if d:IsA("Motor6D") and d.Part0 and d.Part1 then
					table.insert(j, d)
				end
			end
		end
		local n = 0
		for _ in j do
			n += 1
		end
		if n >= (if beast then 21 else 15) then
			break
		end
		task.wait(0.1)
	until os.clock() - t0 > 6 or not m.Parent
	if not root or not m.Parent then
		return
	end
	local e = { model = m, rig = (if beast then Beast else Rig).new(m), root = root }
	live[m] = e
	e.rig.react = React.step -- blows bend whatever is playing
	e.rig.onStep = function(speed, side, at, hard)
		if Rigs.onStep then
			Rigs.onStep(m, root, speed, side, at, hard)
		end
	end
	e.rig.onLand = function(v)
		if Rigs.onLand then
			Rigs.onLand(m, root, v)
		end
	end
	e.rig.onHop = function(speed)
		if Rigs.onHop then
			Rigs.onHop(m, root, speed)
		end
	end
	if m == Players.LocalPlayer.Character then -- only the owner can feel the floor
		local hum = m:FindFirstChildWhichIsA("Humanoid")
		e.rig.grounded = function()
			return hum.FloorMaterial ~= Enum.Material.Air or hum:GetState() == Enum.HumanoidStateType.Seated
		end
	end
	if m:GetAttribute("Aura") == "Gale" then
		e.storm = Storm.aura(m)
	end
	local w = m:FindFirstChild("Weapon")
	if w then
		task.spawn(trailFor, e, w)
	end
	m.ChildAdded:Connect(function(c)
		if c.Name == "Weapon" then
			e.trails = nil
			task.spawn(trailFor, e, c)
			if c:FindFirstChildWhichIsA("Bone", true) then -- cloth tied to the weapon
				e.cloth = Cloth.new(m)
			end
		end
	end)
	local w0 = waiting[m]
	waiting[m] = nil
	if w0 and os.clock() - w0[5] < 1 then
		e.rig:play(w0[1], w0[2], w0[3], w0[4])
	end
	e.folk = m:GetAttribute("Folk")
	e.cloth = Cloth.new(m)
	local cape = m:FindFirstChild("Cape")
	if cape then
		e.cape = cape:FindFirstChildWhichIsA("Weld")
		e.cape0 = e.cape and e.cape.C0
		e.capeLen = cape.Size.Y
		e.sway = 0
	end
end

function Rigs.start()
	CS:GetInstanceAddedSignal("Rig"):Connect(add)
	CS:GetInstanceRemovedSignal("Rig"):Connect(function(m)
		if live[m] and live[m].storm then
			live[m].storm:stop()
		end
		if live[m] and live[m].ribbon then
			live[m].ribbon:destroy()
		end
		live[m] = nil
	end)
	for _, m in CS:GetTagged("Rig") do
		task.spawn(add, m)
	end
	RunService.PreSimulation:Connect(function(dt)
		frame += 1
		local cam = workspace.CurrentCamera.CFrame.Position
		local me = Players.LocalPlayer.Character
		local i = 0
		for m, e in live do
			i += 1
			if not m.Parent then
				if e.storm then
					e.storm:stop()
				end
				if e.ribbon then
					e.ribbon:destroy()
				end
				live[m] = nil
				continue
			end
			local d = (e.root.Position - cam).Magnitude
			local skip = if m == me or m:GetAttribute("Boss") then 1 elseif d > 320 then 0 elseif d > 170 then 4 elseif d > 90 then 2 else 1
			e.acc = (e.acc or 0) + dt
			if skip == 0 or (frame + i) % skip ~= 0 then
				continue
			end
			local step = math.min(e.acc, 0.1)
			e.acc = 0
			if e.folk then -- people in the hall watch you pass
				local r = me and me:FindFirstChild("HumanoidRootPart")
				local y, p = 0, 0
				if r and not m:GetAttribute("Asleep") and (r.Position - e.root.Position).Magnitude < 26 then
					local l = e.root.CFrame:PointToObjectSpace(r.Position)
					y = math.deg(math.atan2(-l.X, -l.Z))
					y = if math.abs(y) > 100 then 0 else math.clamp(y, -60, 60)
					p = math.clamp(math.deg(math.atan2(l.Y, Vector3.new(l.X, 0, l.Z).Magnitude)), -20, 20)
				end
				e.rig.lookYaw += (y - e.rig.lookYaw) * math.min(1, step * 4)
				e.rig.lookPitch += (p - e.rig.lookPitch) * math.min(1, step * 4)
			end
			e.rig.near = d < 70 or m == me or m:GetAttribute("Boss") == true or m:GetAttribute("Elite") == true and d < 150
			e.rig.fine = d < 60 and (m:GetAttribute("Hero") ~= nil or m:GetAttribute("Boss") ~= nil or e.rig.blow ~= nil)
			e.rig:step(step)
			local r = e.rig
			if e.trails then
				local on = false
				if r.name and Clips[r.name].trail and os.clock() >= r.freeze then
					local tr = Clips[r.name].trail
					on = r.t >= tr[1] and r.t <= tr[2]
				end
				for _, t in e.trails do
					t.Enabled = on
				end
				if e.ribbon then
					local held = os.clock() < r.freeze
					if on and m:GetScale() > 1.6 and (r.name == "Great3" or r.name == "LeapSlam" or r.name == "GreatFall") then
						on = false -- a giant's weapon comes straight down at you: its streak stands in the sky like a pillar
					end
					e.ribbon.on, e.ribbon.held = on and d < 160, held
					if on then
						e.ribbon.heavy = r.name:match("H$") ~= nil or r.name:match("3$") ~= nil or r.name == "Whirl" or r.name == "LeapSlam" or r.name == "GreatFall"
					end
				end
			end
			if e.storm then
				e.storm:step(step, e.trails ~= nil and e.trails[1] ~= nil and e.trails[1].Enabled, d > 200)
			end
			if e.cloth and d < 220 then
				e.cloth:step(step)
			end
			if e.cape0 then
				local target = math.clamp((r.speed or 0) * 2.1, 0, 52) + 3 + math.sin(os.clock() * 2.3 + i) * 3 + math.sin(os.clock() * 9 + i) * math.min((r.speed or 0) * 0.25, 4)
				e.sway += (target - e.sway) * math.min(1, step * 7)
				local h = e.capeLen / 2
				e.cape.C0 = e.cape0 * CFrame.new(0, h, 0) * CFrame.Angles(math.rad(e.sway), 0, 0) * CFrame.new(0, -h, 0)
			end
		end
	end)
end

-- the flask itself: out of the belt into the left hand, emptied, and put away again
local sips = {}
local function sip(m, rate)
	local hand = m:FindFirstChild("LeftHand")
	if not hand then
		return
	end
	if sips[m] then
		sips[m]:Destroy()
	end
	local k = hand.Size.X
	local f = Instance.new("Model")
	f.Name = "Flask"
	local function bit(shape, size, at, color, mat, clear)
		local p = Instance.new("Part")
		p.Shape, p.Size, p.Color, p.Material, p.Transparency = shape, size * k, color, mat, clear or 0
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.CastShadow = false, false, false, true, false
		local w = Instance.new("Weld")
		-- the hand closes round the neck; the mouth of the flask points out past the thumb
		w.Part0, w.Part1, w.C0 = hand, p, CFrame.new(0, Rig.Flask.y * k, Rig.Flask.z * k) * CFrame.Angles(math.rad(-90), 0, 0) * at
		w.Parent = p
		p.Parent = f
		return p
	end
	local BALL, TUBE, up = Enum.PartType.Ball, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.pi / 2)
	local drink = bit(BALL, Vector3.new(0.86, 0.86, 0.86), CFrame.new(0, -0.62, 0), Color3.fromRGB(255, 168, 60), Enum.Material.Neon, 0.1)
	bit(BALL, Vector3.new(1.06, 1.06, 1.06), CFrame.new(0, -0.62, 0), Color3.fromRGB(214, 236, 240), Enum.Material.Glass, 0.6)
	bit(TUBE, Vector3.new(0.7, 0.36, 0.36), CFrame.new(0, 0.1, 0) * up, Color3.fromRGB(200, 226, 230), Enum.Material.Glass, 0.4)
	bit(TUBE, Vector3.new(0.12, 0.52, 0.52), CFrame.new(0, 0.42, 0) * up, Color3.fromRGB(196, 148, 70), Enum.Material.Metal)
	bit(TUBE, Vector3.new(0.12, 0.56, 0.56), CFrame.new(0, -0.14, 0) * up, Color3.fromRGB(196, 148, 70), Enum.Material.Metal)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = Color3.fromRGB(255, 178, 88), 7, 1.4, drink
	f.Parent = m
	sips[m] = f
	local dur = Clips.Drink.dur / (rate or 1)
	local TS = game:GetService("TweenService")
	local gulp = TweenInfo.new(dur * 0.4, Enum.EasingStyle.Sine)
	task.delay(dur * 0.35, function() -- the glow drains out of it
		if drink.Parent then
			TS:Create(drink, gulp, { Transparency = 1 }):Play()
			TS:Create(l, gulp, { Brightness = 0 }):Play()
		end
	end)
	local e = live[m]
	task.spawn(function() -- gone when the drink is over, or when something knocks it away
		local t0 = os.clock()
		while os.clock() - t0 < dur * 0.92 and m.Parent and (not e or e.rig.name == "Drink" or os.clock() - t0 < 0.1) do
			task.wait()
		end
		f:Destroy()
		if sips[m] == f then
			sips[m] = nil
		end
	end)
end

function Rigs.play(m, clip, rate, hold, fade)
	local e = m and live[m]
	if not e then
		if m and clip ~= "" and m:HasTag("Rig") then
			waiting[m] = { clip, rate, hold, fade, os.clock() }
			task.delay(1.2, function()
				waiting[m] = nil
			end)
		end
		return
	end
	if clip == "" then
		e.rig:stop(0.12)
	else
		e.rig:play(clip, rate, hold, fade)
		if clip == "Drink" then
			sip(m, rate)
		end
	end
end
function Rigs.stop(m, fade)
	if live[m] then
		live[m].rig:stop(fade)
	end
end
function Rigs.freeze(m, t)
	if live[m] then
		live[m].rig.freeze = math.max(live[m].rig.freeze, os.clock() + t)
	end
end
function Rigs.retrail(m) -- the weapon's trail in the colour it now asks for
	local e = m and live[m]
	local w = m and m:FindFirstChild("Weapon")
	if e and w and e.trails then
		for _, t in e.trails do
			t:Destroy()
		end
		e.trails = nil
		trailFor(e, w)
	end
end
function Rigs.hide(m, on) -- gone with the wind: no trails or petals while she cannot be seen
	if live[m] and live[m].storm then
		live[m].storm.hidden = on
	end
end
function Rigs.nudge(m, dir, deg, how) -- a blow from outside: dir is the way it drives, deg how far the body folds. how: see React.hit
	if live[m] then
		React.hit(live[m].rig, dir, deg, how)
	end
end
function Rigs.shake(m, t)
	if live[m] then
		live[m].rig.shake = t
	end
end

return Rigs
