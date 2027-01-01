-- What the great attacks and the critical blows look and sound like, plus being held in a boss's fist.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local Audio = require(script.Parent.Audio)
local Vfx = require(script.Parent.Vfx)
local Rigs = require(script.Parent.Rigs)
local D = require(RS.Shared.Data)
local V3, CF = Vector3.new, CFrame.new
local WHITE, GOLD = Color3.new(1, 1, 1), D.Colors.gold
local W = {}
local clock = os.clock

local bin = Instance.new("Folder")
bin.Name = "WildVfx"
bin.Parent = workspace
local function part(size, cf, color, tr, mat, shape)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Transparency, p.Material = size, cf, color, tr or 0, mat or Enum.Material.Neon
	p.Shape = shape or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = bin
	return p
end
local function tween(o, t, props, style, dir)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play()
end
local function gone(p, t)
	tween(p, t, { Transparency = 1 })
	Debris:AddItem(p, t)
end
local function near(pos, r)
	return math.clamp(1 - (pos - workspace.CurrentCamera.CFrame.Position).Magnitude / r, 0, 1)
end
local function rootOf(m)
	return m and m:FindFirstChild("HumanoidRootPart")
end

function W.attach(Fx, H, Hud)
	------------------------------------------------------------ an opening, and the blow that takes it
	function Fx.open(m, dur)
		local r = rootOf(m)
		if not r then
			return
		end
		local g = Instance.new("BillboardGui")
		g.Size, g.AlwaysOnTop, g.LightInfluence, g.MaxDistance = UDim2.fromOffset(190, 74), true, 0, 160
		g.StudsOffsetWorldSpace, g.Adornee = V3(0, 0, 0), r
		local d = Instance.new("Frame")
		d.AnchorPoint, d.Position, d.Size, d.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.36), UDim2.fromOffset(30, 30), 45
		d.BackgroundColor3, d.BackgroundTransparency, d.BorderSizePixel, d.Parent = GOLD, 0.15, 0, g
		local s = Instance.new("UIStroke")
		s.Color, s.Thickness, s.Parent = WHITE, 2, d
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Size, t.Position = 1, UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 1, -22)
		t.FontFace, t.TextSize, t.TextColor3, t.TextStrokeTransparency = Font.fromEnum(Enum.Font.Garamond), 21, GOLD, 0.4
		t.Text = (if UIS.PreferredInput == Enum.PreferredInput.Touch then "Heavy" elseif UIS.PreferredInput == Enum.PreferredInput.Gamepad then "Heavy blow" else "Right click") .. "  -  Critical"
		t.Parent = g
		g.Parent = bin
		g.Name = "Open"
		TweenService:Create(d, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(42, 42) }):Play()
		local tag = Instance.new("ObjectValue")
		tag.Name, tag.Value, tag.Parent = "Who", m, g
		Debris:AddItem(g, dur)
		local mine = H.root()
		if mine and (mine.Position - r.Position).Magnitude < 90 then
			Hud.note(if UIS.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then "Right click now: critical strike" else "Heavy attack now: critical strike", GOLD)
		end
	end
	local function shut(m)
		for _, g in bin:GetChildren() do
			if g.Name == "Open" and g:FindFirstChild("Who") and g.Who.Value == m then
				g:Destroy()
			end
		end
	end
	function Fx.reckon(m, c)
		local r, q = rootOf(m), rootOf(c)
		if not r then
			return
		end
		shut(m)
		local mine = c == H.char()
		local at = r.Position + V3(0, 1, 0)
		Vfx.emit("flash", at, 4, GOLD, 2 * m:GetScale())
		Vfx.emit("spark", at, 70, GOLD, 2.4)
		Vfx.ring(r.Position, 2, 13 * m:GetScale(), 0.6, GOLD, 18)
		Vfx.light(at, GOLD, 40, 0.5)
		if q then -- one long cut of light through the body
			local dir = (r.Position - q.Position) * V3(1, 0, 1)
			dir = if dir.Magnitude > 0.1 then dir.Unit else Vector3.zAxis
			for i = -1, 1, 2 do
				local cut = part(V3(0.7, 0.7, 26 * math.sqrt(m:GetScale())), CFrame.lookAlong(at, dir) * CFrame.Angles(math.rad(26 * i), math.rad(70 * i), 0), WHITE)
				tween(cut, 0.4, { Size = V3(0.05, 0.05, cut.Size.Z * 1.5), Transparency = 1 }, Enum.EasingStyle.Quart)
				Debris:AddItem(cut, 0.42)
			end
		end
		Hud.number(at + V3(0, 2.6 * m:GetScale(), 0), "CRITICAL", 40, GOLD)
		Audio.play("boom", at, 0.7, 1.3)
		Audio.play("bell", at, 1.5, 0.9)
		Audio.play("hitBig", at, 0.6)
		Rigs.freeze(m, 0.2)
		Rigs.shake(m, 0.5)
		if mine then
			Rigs.freeze(c, 0.2)
			H.kick(13)
			Vfx.shake(1, 0.5)
			H.pulse(0.8)
		end
	end
	function Fx.ready2() -- you held: now is the time
		H.counter()
		local c = H.char()
		local w = c and c:FindFirstChild("Weapon")
		if w then
			Vfx.emit("glow", w.Position, 7, GOLD, 0.8)
		end
	end
	function Fx.counter(c)
		local r = rootOf(c)
		if r then
			Vfx.emit("spark", r.Position + r.CFrame.LookVector * 3, 26, GOLD, 1.4)
			Vfx.light(r.Position, GOLD, 22, 0.35)
			Audio.play("parry", r, 0.8, 0.8)
			if c == H.char() then
				Hud.number(r.Position + V3(0, 3, 0), "COUNTER", 26, GOLD)
				H.kick(6)
			end
		end
	end

	------------------------------------------------------------ the half-way turn
	function Fx.turn(words, color, sands)
		if not words then
			return
		end
		H.pulse(1)
		task.delay(0.9, function()
			Hud.banner(words[1], words[2], color, 2.6)
			Audio.play("bell", nil, 0.5, 1.6)
		end)
		if sands then
			for i, b in game:GetService("CollectionService"):GetTagged("ArenaLamp") do
				task.delay(0.9 + (i % 12) * 0.07, function()
					Vfx.pillar(b.Position, 5, 60, color, 0.9)
					b.Color = color
					local l = b:FindFirstChildOfClass("PointLight")
					if l then
						l.Color = color
					end
				end)
			end
		end
	end

	------------------------------------------------------------ up, a shadow, down
	local relock
	function Fx.skyup(m, color)
		local r = rootOf(m)
		if not r then
			return
		end
		relock = if H.lock() == m then m else nil
		Vfx.boom(r.Position - V3(0, 3, 0), 18, color, "slam")
		Vfx.pillar(r.Position, 9, 160, color, 0.9)
		Audio.play("roarBig", r.Position, 1.15, 0.8)
	end
	function Fx.hunt(c, dur, radius, color)
		local q = rootOf(c)
		if not q then
			return
		end
		local g = Vfx.floor(q.Position)
		local sh = part(V3(0.2, 2, 2), CF(g) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(8, 6, 14), 0.4, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local rim = part(V3(0.12, 2, 2), sh.CFrame, color, 0.2, Enum.Material.Neon, Enum.PartType.Cylinder)
		if c == H.char() then
			Hud.number(q.Position + V3(0, 5, 0), "ABOVE YOU", 32, Color3.fromRGB(255, 104, 84))
			Audio.play("growl", nil, 0.6, 1)
		end
		local t0 = clock()
		local con
		con = RunService.PreRender:Connect(function()
			local k = (clock() - t0) / dur
			if k >= 1 or not q.Parent then
				con:Disconnect()
				gone(sh, 0.5)
				gone(rim, 0.5)
				return
			end
			local at = Vfx.floor(q.Position) + V3(0, 0.22, 0)
			local s = radius * 2 * (0.25 + 0.65 * k)
			sh.Size, rim.Size = V3(0.2, s, s), V3(0.12, s + 0.7, s + 0.7)
			sh.CFrame, rim.CFrame = CF(at) * CFrame.Angles(0, 0, math.pi / 2), CF(at) * CFrame.Angles(0, 0, math.pi / 2)
		end)
	end
	function Fx.skydown(m, at, radius, dur, color)
		Audio.play("swingBig", at, 0.45, 2)
		local star = part(V3(90, 7, 7), CF(at + V3(0, 260, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, 0.2, Enum.Material.Neon, Enum.PartType.Cylinder)
		local core = part(V3(60, 3, 3), star.CFrame, WHITE, 0, Enum.Material.Neon, Enum.PartType.Cylinder)
		for _, p in { star, core } do
			tween(p, dur, { Position = at + V3(0, 26, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(p, dur)
		end
		task.delay(dur, function()
			Vfx.ring(at, 4, radius * 2.1, 0.9, color, 22)
			Vfx.shake(1.5 * near(at, 220), 0.8)
			H.pulse(0.5 * near(at, 200))
			if m and m.Parent and relock == m then
				relock = nil
				H.setLock(m)
			end
		end)
	end

	------------------------------------------------------------ walls across the sand
	function Fx.walls(c, dir, r, speed, gaps, gap, color)
		local lat = V3(-dir.Z, 0, dir.X)
		local list, cfs, parts = {}, {}, {}
		local STEP = 20
		local n = math.ceil(r / STEP)
		local rot = CFrame.lookAlong(Vector3.zero, dir)
		local function add(p, l, y, tilt, z)
			table.insert(parts, p)
			table.insert(list, { l, y, tilt, z or 0 })
		end
		for i = -n, n - 1 do
			-- cut each stretch of wall around the gaps
			local a, b = i * STEP, (i + 1) * STEP
			local cuts = { { a, b } }
			for _, g in gaps do
				local out = {}
				for _, s in cuts do
					local lo, hi = g - gap / 2, g + gap / 2
					if s[2] <= lo or s[1] >= hi then
						table.insert(out, s)
					else
						if s[1] < lo then table.insert(out, { s[1], lo }) end
						if s[2] > hi then table.insert(out, { hi, s[2] }) end
					end
				end
				cuts = out
			end
			for _, s in cuts do
				local w, mid = s[2] - s[1], (s[1] + s[2]) / 2
				if w > 0.5 then
					-- a breaking wave in four bands: a deep foot, a steep face, a lip that curls over, and foam
					local h = 20 + math.noise(mid / 60, gaps[1]) * 5
					local deep, face = color:Lerp(Color3.fromRGB(14, 22, 58), 0.72), color:Lerp(Color3.fromRGB(26, 60, 110), 0.4)
					add(part(V3(w + 0.1, h * 0.6, 9), CF(c), deep, 0.04, Enum.Material.SmoothPlastic), mid, h * 0.22, -0.42, -3)
					add(part(V3(w + 0.1, h * 0.5, 5), CF(c), face, 0.08, Enum.Material.SmoothPlastic), mid, h * 0.62, 0.05, -1.4)
					add(part(V3(w + 0.1, h * 0.34, 3.4), CF(c), color:Lerp(WHITE, 0.15), 0.1, Enum.Material.SmoothPlastic), mid, h * 0.9, 0.8, 1.6)
					add(part(V3(w + 0.1, 1.5, 2.6), CF(c), color:Lerp(WHITE, 0.8), 0, Enum.Material.SmoothPlastic), mid, h * 0.98, 1.1, 4.8)
					add(part(V3(w + 0.1, 0.8, 7), CF(c), color:Lerp(WHITE, 0.7), 0.2, Enum.Material.SmoothPlastic), mid, 0.5, 0, 5)
				end
			end
		end
		for _, g in gaps do -- gold posts: the way through
			for k = -1, 1, 2 do
				add(part(V3(1.4, 40, 1.4), CF(c), GOLD, 0.05), g + k * (gap / 2 + 0.6), 19, 0)
			end
			add(part(V3(gap, 0.15, 60), CF(c), GOLD, 0.75), g, 0.25, 0)
		end
		Audio.play("splash", nil, 0.55, 1.6)
		Audio.play("rock", nil, 0.5, 1)
		local t0, passed = clock(), false
		local con
		con = RunService.PreRender:Connect(function()
			local front = -r + (clock() - t0) * speed
			if front > r then
				con:Disconnect()
				for _, p in parts do
					gone(p, 0.5)
				end
				return
			end
			local rise = math.clamp((front + r) / 26, 0, 1)
			for i, s in list do
				local ahead = if s[2] == 0.25 then 34 else 0
				cfs[i] = CF(c + dir * (front + ahead + s[4]) + lat * s[1] + V3(0, s[2] - (1 - rise) * 26, 0)) * rot * CFrame.Angles(-s[3], 0, 0)
			end
			workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
			local me_ = H.root()
			if me_ and not passed and (me_.Position - c):Dot(dir) < front then
				passed = true
				Vfx.shake(0.8, 0.5)
				Audio.play("splash", nil, 0.8, 1.2)
			end
		end)
	end

	------------------------------------------------------------ held
	function Fx.held(c, m, dur, color)
		local r = rootOf(m)
		if not c or not r then
			return
		end
		Audio.play("roar", r, 0.9)
		Vfx.emit("flash", r.Position, 3, Color3.fromRGB(255, 70, 60), 2)
		if c == H.char() then
			W.fist = { m = m, hand = m:FindFirstChild("RightHand") or r, stop = clock() + dur + 0.6 }
			Rigs.play(c, "Hit", 0.4, 0.2)
			Hud.note(if UIS.PreferredInput == Enum.PreferredInput.Touch then "Tap attack to break free" else "Click fast to break free", Color3.fromRGB(255, 120, 96))
			H.release()
		else
			Hud.note("Hit the boss to free your friend", GOLD)
		end
	end
	function Fx.squeeze(c)
		local r = rootOf(c)
		if r then
			Vfx.emit("spark", r.Position, 12, D.Colors.blood, 1)
			Audio.play("hit", r, 0.7)
			if c == H.char() then
				Vfx.shake(0.5, 0.3)
				Hud.hurt(0.06)
			end
		end
	end
	function Fx.freed(c, v, free)
		local r = rootOf(c)
		if c == H.char() and W.fist then
			W.fist = nil
			if r then
				r.AssemblyLinearVelocity = v
			end
		end
		if r then
			Vfx.emit("flash", r.Position, 3, if free then GOLD else WHITE, 1.6)
			if free then
				Hud.number(r.Position + V3(0, 3, 0), "FREE", 34, GOLD)
				Audio.play("parry", r, 1.1)
			else
				Audio.play("boom", r, 1.2)
			end
		end
	end

	------------------------------------------------------------ the long gathering
	local live
	function Fx.hush(m, at, dur, color, name, r)
		if live then
			live.stop()
		end
		local me_ = { parts = {}, on = true }
		live = me_
		local up = at + V3(0, 44, 0)
		local dark = part(V3(4, 4, 4), CF(up), Color3.fromRGB(10, 6, 20), 0, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		local shell = part(V3(5, 5, 5), CF(up), color, 0.35, Enum.Material.Neon, Enum.PartType.Ball)
		local beam = part(V3(40, 2, 2), CF(at + V3(0, 20, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, 0.4, Enum.Material.Neon, Enum.PartType.Cylinder)
		local bands = {}
		for i = 1, 3 do
			bands[i] = part(V3(1, 1, 1), CF(up), color:Lerp(WHITE, 0.5), 0.1)
		end
		me_.parts = { dark, shell, beam, table.unpack(bands) }
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name, cc.Parent = "Hush", Lighting
		tween(cc, 2, { Saturation = -0.45, Brightness = -0.05, Contrast = 0.12, TintColor = WHITE:Lerp(color, 0.25) })
		me_.cc = cc
		-- what can hide you lights up
		me_.glow = {}
		local sands = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Arena")
		if sands and at.Z < -3000 then
			for _, b in sands:GetChildren() do
				if b.Name == "Bell" then
					local h = Instance.new("Highlight")
					h.FillColor, h.FillTransparency, h.OutlineColor = GOLD, 0.7, GOLD
					h.DepthMode, h.Adornee, h.Parent = Enum.HighlightDepthMode.Occluded, b, bin
					table.insert(me_.glow, h)
				end
			end
		end
		Hud.banner(name or "The Long Hush", if #me_.glow > 0 then "Break it, or hide behind a bell" else "Break it, or roll as it lands", color, 3.4)
		local t0, beat = clock(), 0
		me_.con = RunService.PreRender:Connect(function()
			local t = clock() - t0
			local k = math.clamp(t / dur, 0, 1)
			local hurt = m and m.Parent and m:GetAttribute("Hush") or 0
			local jit = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * (hurt * 2.4 + k * 0.6)
			local s = (8 + 38 * k) * (1 - 0.5 * hurt)
			dark.Size, shell.Size = Vector3.one * s, Vector3.one * (s * 1.14 + math.sin(t * (6 + k * 20)) * 0.5)
			dark.Position, shell.Position = up + jit, up + jit
			shell.Transparency = 0.95 - 0.05 * k
			shell.Color = color:Lerp(GOLD, hurt)
			beam.Size = V3(40, 1 + 2.5 * k, 1 + 2.5 * k)
			for i, b in bands do
				b.Size = V3(s * 1.75 + i * 2, 0.7, 0.7)
				b.CFrame = CF(up + jit) * CFrame.Angles(t * (0.8 + i * 0.5) * (1 + k * 2), t * (1.1 + i * 0.3), i)
			end
			if t > beat then
				beat = t + 1.25 - 0.95 * k
				Vfx.ring(at, 70, 5, 0.7, color:Lerp(GOLD, hurt), 14)
				Audio.play("bell", up, 0.5 + k * 0.9, 0.9)
				Vfx.shake(0.12 + 0.35 * k, 0.4)
			end
		end)
		function me_.stop()
			if not me_.on then
				return
			end
			me_.on = false
			live = nil
			me_.con:Disconnect()
			for _, p in me_.parts do
				p:Destroy()
			end
			for _, h in me_.glow do
				Debris:AddItem(h, 0.4)
			end
			tween(cc, 1.2, { Saturation = 0, Brightness = 0, Contrast = 0, TintColor = WHITE })
			Debris:AddItem(cc, 1.25)
		end
		task.delay(dur + 2, me_.stop)
	end
	function Fx.hushEnd(m, broke, at, r, color)
		if live then
			live.stop()
		end
		local up = at + V3(0, 44, 0)
		H.pulse(1)
		if broke then
			Vfx.emit("flash", up, 5, GOLD, 5)
			Vfx.emit("spark", up, 90, GOLD, 4)
			Vfx.pillar(at, 12, 120, GOLD, 1)
			Vfx.ring(at, 4, 60, 0.9, GOLD, 20)
			for i = 1, 22 do -- the dark comes down in pieces
				local s = 1 + math.random() * 4
				local p = part(V3(s, s * 1.4, s * 0.6), CF(up) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), if i % 3 == 0 then GOLD else Color3.fromRGB(24, 16, 40), 0, if i % 3 == 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic)
				p.Anchored = false
				p.AssemblyLinearVelocity = V3(math.random(-60, 60), math.random(10, 60), math.random(-60, 60))
				p.AssemblyAngularVelocity = V3(math.random(-9, 9), math.random(-9, 9), 0)
				Debris:AddItem(p, 1.8)
			end
			Hud.banner("Broken", "Now. Everything you have", GOLD, 1.3)
			Audio.play("bell", nil, 1.25, 1.6)
			Audio.play("boom", at, 0.7, 1.4)
			H.kick(12)
			Vfx.shake(1.2, 0.8)
			return
		end
		local s = part(Vector3.one * 20, CF(up), WHITE, 0.05, Enum.Material.Neon, Enum.PartType.Ball)
		tween(s, 0.5, { Size = Vector3.one * math.min(r * 2.4, 700), Transparency = 1 }, Enum.EasingStyle.Quad)
		Debris:AddItem(s, 0.52)
		local ring = part(V3(9, 20, 20), CF(at + V3(0, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2), color, 0.25, Enum.Material.Neon, Enum.PartType.Cylinder)
		tween(ring, 0.8, { Size = V3(2, r * 2.4, r * 2.4), Transparency = 1 }, Enum.EasingStyle.Quad)
		Debris:AddItem(ring, 0.85)
		Audio.play("bell", nil, 0.4, 2)
		Audio.play("boom", nil, 0.55, 2)
		Vfx.shake(2.2, 1.3)
	end
end

-- a giant standing between the camera and the player turns to glass until it moves
local glass = {}
function W.clear(root, cam)
	local from, to = cam.CFrame.Position, root and root.Position
	for _, m in workspace.Live:GetChildren() do
		if m:GetAttribute("Boss") then
			local r = rootOf(m)
			local block = false
			if r and to then
				local flat = V3(1, 0, 1)
				local a, b, c = from * flat, to * flat, r.Position * flat
				local ab = b - a
				local k = if ab.Magnitude > 0.1 then (c - a):Dot(ab) / ab:Dot(ab) else 1
				local rad = 2.3 * m:GetScale()
				block = k < 0.93 and (c - (a + ab * math.clamp(k, 0, 1))).Magnitude < rad and from.Y < r.Position.Y + 4.5 * m:GetScale()
			end
			if block ~= (glass[m] or false) then
				glass[m] = block or nil
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") then
						p.LocalTransparencyModifier = if block then 0.82 else 0
					end
				end
			end
		end
	end
	for m in glass do
		if not m.Parent then
			glass[m] = nil
		end
	end
end

-- called before physics: while seized, the body follows the fist
function W.pin(root, hum, align, drive)
	local f = W.fist
	if not f then
		return false
	end
	if clock() > f.stop or not f.hand.Parent then
		W.fist = nil
		return false
	end
	local s = f.m:GetScale()
	local boss = rootOf(f.m)
	local face = boss and -boss.CFrame.LookVector * V3(1, 0, 1) or Vector3.zAxis
	local goal = CFrame.lookAlong(f.hand.Position + V3(0, 0.6 * s, 0), face)
	root.CFrame = root.CFrame:Lerp(goal, 0.45)
	root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	align.CFrame = goal.Rotation
	drive.Enabled = false
	hum.WalkSpeed = 0
	return true
end
return W
