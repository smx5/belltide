-- The long sleep, as this player sees it: falling asleep, the leap, the Great Bell, and the scenes of the four stories.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local Rigs = require(script.Parent:WaitForChild("Rigs"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local Leaves = require(script.Parent:WaitForChild("Leaves"))
local me = Players.LocalPlayer
local V3, rgb = Vector3.new, Color3.fromRGB
local M = {}

local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut), props)
	tw:Play()
	return tw
end

------------------------------------------------------------------- eyelids
local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "Eyelids", true, 8, false
gui.Parent = me:WaitForChild("PlayerGui")
local lids = {}
for i = 0, 1 do
	local f = Instance.new("Frame")
	f.BorderSizePixel, f.BackgroundColor3 = 0, Color3.new()
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, i), UDim2.fromScale(0.5, i), UDim2.fromScale(1.6, 0)
	f.Visible, f.Parent = false, gui
	local soft = Instance.new("Frame") -- a soft edge, like lashes
	soft.BorderSizePixel, soft.BackgroundColor3 = 0, Color3.new()
	soft.AnchorPoint, soft.Position, soft.Size = Vector2.new(0, i), UDim2.fromScale(0, 1 - i), UDim2.new(1, 0, 0, 120)
	local g = Instance.new("UIGradient")
	g.Rotation, g.Transparency = if i == 0 then 90 else 270, NumberSequence.new(0, 1)
	g.Parent = soft
	soft.Parent = f
	lids[i + 1] = f
end
local line = Instance.new("TextLabel")
line.BackgroundTransparency, line.TextTransparency, line.Font = 1, 1, Enum.Font.Garamond
line.TextSize, line.TextColor3 = 34, rgb(238, 228, 208)
line.AnchorPoint, line.Position, line.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.9, 0.2)
line.ZIndex, line.TextWrapped, line.Parent = 5, true, gui
local veil = Instance.new("Frame") -- what you see when the leaves are all round you
veil.BorderSizePixel, veil.BackgroundColor3, veil.BackgroundTransparency = 0, rgb(58, 36, 14), 1
veil.Size, veil.ZIndex, veil.Parent = UDim2.fromScale(1, 1), 4, gui
local blur = Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Enabled, blur.Parent = "Drowsy", 0, false, Lighting
local function shut(k, t) -- 0 open, 1 closed
	for _, f in lids do
		f.Visible = true
		tween(f, t, { Size = UDim2.fromScale(1.6, 0.52 * k) })
	end
end
local function say(str, hold)
	line.Text = str
	tween(line, 0.5, { TextTransparency = 0 })
	task.delay(hold, function()
		if line.Text == str then
			tween(line, 0.45, { TextTransparency = 1 })
		end
	end)
end

local turn = 0
M.asleep = false
local function under()
	turn += 1
	local mine = turn
	M.asleep = true
	Hud.closeAll()
	Hud.modal = "sleep"
	Audio.play("bell", nil, 0.62, 1.2)
	task.delay(12, function() -- whatever happens, nobody is left in the dark
		if turn == mine and M.asleep then
			M.open()
		end
	end)
end
local function tell(long)
	if long then
		say("When the Great Bell fell silent, the whole world fell asleep.", 1.9)
		task.wait(2.4)
		say("Walk into their dream. Ring the bell. Wake them.", 1.9)
	else
		say(({ "Deeper.", "Listen for the bell.", "Somebody is waiting to wake up.", "Sleep comes in like a tide." })[math.random(4)], 1.1)
	end
end
function M.gather(at, long, far) -- under the tree: the leaves close round you
	under()
	if far then
		shut(1, 0.3)
		task.wait(0.8)
		shut(0, 0.5)
	end
	Leaves.close(at, 2.8)
	task.wait(1.9)
	tween(veil, 0.8, { BackgroundTransparency = 0 })
	task.wait(0.9)
	tell(long)
end
function M.sleep(char, long)
	under()
	Rigs.play(char, "LieDown", 1, 0, 0.2)
	blur.Enabled, blur.Size = true, 0
	tween(blur, 1.4, { Size = 22 })
	shut(0.45, 0.7)
	task.wait(0.75)
	shut(0.2, 0.35)
	task.wait(0.4)
	shut(1, 0.8)
	task.wait(0.9)
	Audio.play("bell", nil, 0.5, 1)
	tell(long)
end
function M.open()
	M.asleep = false
	if Hud.modal == "sleep" then
		Hud.modal = nil
	end
	shut(0, 0.8)
	tween(veil, 1.1, { BackgroundTransparency = 1 })
	tween(blur, 1, { Size = 0 })
	task.delay(1.05, function()
		if not M.asleep then
			blur.Enabled = false
			for _, f in lids do
				f.Visible = false
			end
		end
	end)
end

-- a bell swinging on its beam; top is how far the hinge sits above its foot
local swinging = {}
function M.swing(bell, top, amp, secs)
	if swinging[bell] then
		return
	end
	local home = bell:GetPivot()
	swinging[bell] = true
	local hinge = home + V3(0, top, 0)
	local rel = hinge:ToObjectSpace(home)
	local t0 = os.clock()
	local c
	c = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		if t > secs or not bell.Parent then
			c:Disconnect()
			swinging[bell] = nil
			if bell.Parent then
				bell:PivotTo(home)
			end
			return
		end
		bell:PivotTo(hinge * CFrame.Angles(math.sin(t * 2.4) * amp * (1 - t / secs) ^ 1.3, 0, 0) * rel)
	end)
end

function M.wake(char, long, leaves)
	local t0 = os.clock()
	while not Rigs.live[char] and os.clock() - t0 < 3 do
		task.wait()
	end
	if not leaves then
		Rigs.play(char, "Wake", if long then 0.8 else 1, 0)
	end
	local dream = workspace:FindFirstChild("Dream")
	task.wait(0.25)
	if dream then
		M.swing(dream.Bell, 28, 0.3, 11)
		Audio.play("bell", dream.Bell:FindFirstChildWhichIsA("BasePart"), 0.7, 1.5)
	end
	if leaves then
		Leaves.apart(char:GetPivot().Position, 2.4)
	else
		shut(0.62, 0.5)
		task.wait(0.5)
		shut(0.9, 0.25)
		task.wait(0.3)
	end
	M.open()
	task.wait(1.1)
	Hud.banner("THE LONG SLEEP", "Run to the edge, and leap", D.Colors.gold, 2.6)
end

------------------------------------------------------------------- the way down
local FALL = { slow = 27, fast = 96, cruise = 78, dive = 128 }
local glide = { on = false, done = false, v = 40, sink = 10, yaw = 0, bank = 0, t0 = 0 }
M.glide = glide
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
local names, marks -- the big places, written over the island while choosing where to land
local function places(on)
	if names then
		names:Destroy()
		names, marks = nil, nil
	end
	if not on then
		return
	end
	names, marks = Instance.new("ScreenGui"), {}
	names.Name, names.IgnoreGuiInset, names.DisplayOrder, names.ResetOnSpawn = "Places", true, 0, false
	for _, q in D.Realm.active(RS.RunState:GetAttribute("Shift")) do
		if q.big then
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency, t.Size, t.AnchorPoint = 1, UDim2.fromOffset(300, 22), Vector2.new(0.5, 1)
			t.Font, t.TextSize, t.Text, t.Visible = Enum.Font.Garamond, 18, q.title, false
			t.TextColor3, t.TextStrokeColor3 = if q.tier and q.tier >= 3 then D.Colors.gold else D.Colors.bone, rgb(14, 12, 18)
			t.TextTransparency, t.TextStrokeTransparency = 1, 1
			local dot = Instance.new("Frame")
			dot.AnchorPoint, dot.Position, dot.Size, dot.Rotation, dot.BorderSizePixel = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 1, 7), UDim2.fromOffset(6, 6), 45, 0
			dot.BackgroundColor3, dot.Parent = t.TextColor3, t
			t.Parent = names
			table.insert(marks, { t = t, dot = dot, at = V3(q.x, (q.h or 60) + 70, q.z), k = 0 })
		end
	end
	names.Parent = me.PlayerGui
end
RunService.PreRender:Connect(function(dt) -- far names do not draw as billboards, so they are laid on the screen here
	if not marks then
		return
	end
	local cam = workspace.CurrentCamera
	local list = {}
	for _, m in marks do
		local p, seen = cam:WorldToViewportPoint(m.at)
		m.p, m.want = p, seen and p.Z > 130 and p.Z < 2300
		if m.want then
			table.insert(list, m)
		end
	end
	table.sort(list, function(a, b)
		return a.p.Z < b.p.Z
	end)
	for i, m in list do -- the nearer name wins where two would overlap
		for j = 1, i - 1 do
			local o = list[j]
			if o.want and math.abs(o.p.X - m.p.X) < 210 and math.abs(o.p.Y - m.p.Y) < 28 then
				m.want = false
				break
			end
		end
	end
	for _, m in marks do
		m.k = math.clamp(m.k + (if m.want then dt * 2 else -dt * 4), 0, 1)
		m.t.Visible = m.k > 0 and m.p.Z > 0
		if m.t.Visible then
			m.t.Position = UDim2.fromOffset(m.p.X, m.p.Y)
			m.t.TextTransparency, m.t.TextStrokeTransparency, m.dot.BackgroundTransparency = 1 - m.k, 1 - m.k * 0.6, 1 - m.k
		end
	end
end)
function M.begin() -- on the bridge, not yet in the air
	glide.on, glide.done = false, false
	places(false)
end
function M.land(char)
	glide.done = true
	places(false)
	if glide.on then
		glide.on = false
		Rigs.play(char, "Touchdown", 1, 0, 0.05)
	end
end
-- called every physics step while the server says we are on the way in. Returns the flat velocity, or nil on foot
function M.fly(dt, root, hum, align, look, move, send)
	if glide.done then
		return nil
	end
	local char = root.Parent
	if not glide.on then
		local bridge = workspace:FindFirstChild("Dream")
		local l = bridge and bridge:GetPivot():PointToObjectSpace(root.Position)
		local onBridge = l and l.Z > bridge:GetAttribute("Edge") and l.Z < 60 and l.Y > -7 and l.Y < 60 and math.abs(l.X) < 44
		if onBridge or hum.FloorMaterial ~= Enum.Material.Air then
			return nil
		end
		glide.on, glide.t0 = true, os.clock()
		local v = root.AssemblyLinearVelocity
		glide.v, glide.sink = math.max(34, V3(v.X, 0, v.Z).Magnitude), -10 -- a last lift, then the long way down
		glide.yaw = math.atan2(-look.X, -look.Z)
		send("leap")
		Rigs.play(char, "Glide", 1, 0, 0.12)
		Audio.play("swingBig", nil, 0.7, 1.4)
		places(true)
	end
	ray.FilterDescendantsInstances = { workspace.Terrain, workspace.World }
	local under = workspace:Raycast(root.Position, V3(0, -46, 0), ray)
	local gap = if under then root.Position.Y - under.Position.Y else 99
	if gap < 4.6 or hum.FloorMaterial ~= Enum.Material.Air and os.clock() - glide.t0 > 0.6 or root.Position.Y < 5 then
		M.land(char)
		return nil
	end
	-- nose up to float, nose down to dive
	local dive = math.clamp((-look.Y - 0.22) / 0.55, 0, 1)
	local sink = FALL.slow + (FALL.fast - FALL.slow) * dive
	if gap < 40 then
		sink = math.min(sink, 14 + gap * 1.1)
	end
	local k = 1 - math.exp(-dt * 2.6)
	glide.v += (FALL.cruise + (FALL.dive - FALL.cruise) * dive - glide.v) * k * 0.8
	glide.sink += (sink - glide.sink) * k
	local by = (math.atan2(-look.X, -look.Z) - glide.yaw + math.pi) % (2 * math.pi) - math.pi
	glide.yaw += by * (1 - math.exp(-dt * 3.4))
	glide.bank += (math.clamp(by * 1.5, -0.75, 0.75) - glide.bank) * (1 - math.exp(-dt * 6))
	local dir = V3(-math.sin(glide.yaw), 0, -math.cos(glide.yaw))
	align.Responsiveness = 30
	align.CFrame = CFrame.lookAlong(Vector3.zero, dir) * CFrame.Angles(0, 0, glide.bank)
	local v = dir * glide.v + move * 16
	root.AssemblyLinearVelocity = V3(v.X, -glide.sink, v.Z)
	return v, dive
end

-- light streaming off the arms, seen by everyone
local streams = {}
function M.leap(char)
	if not char or streams[char] then
		return
	end
	local s = {}
	for _, n in { "LeftHand", "RightHand" } do
		local h = char:FindFirstChild(n)
		if h then
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			a.Position, b.Position = V3(0, 0.09, 0), V3(0, -0.09, 0)
			a.Parent, b.Parent = h, h
			local t = Instance.new("Trail")
			t.Attachment0, t.Attachment1 = a, b
			t.Color = ColorSequence.new(rgb(255, 226, 160), rgb(190, 140, 255))
			t.LightEmission, t.LightInfluence, t.Lifetime, t.FaceCamera = 1, 0, if char == me.Character then 0.13 else 0.8, true -- our own must end before it reaches the camera
			t.Transparency, t.WidthScale = NumberSequence.new(0.35, 1), NumberSequence.new(1, 0.1)
			t.Parent = h
			for _, o in { a, b, t } do
				table.insert(s, o)
			end
		end
	end
	local torso = char:FindFirstChild("UpperTorso")
	if torso then
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color, e.LightEmission, e.Rate, e.Lifetime = ColorSequence.new(rgb(255, 220, 150)), 1, 26, NumberRange.new(0.6, 1.4)
		e.Size, e.Speed, e.SpreadAngle = NumberSequence.new(0.35, 0), NumberRange.new(1, 4), Vector2.new(180, 180)
		e.Parent = torso
		table.insert(s, e)
	end
	streams[char] = s
end
function M.landed(char, pos, wet)
	if not char then
		return
	end
	for _, o in streams[char] or {} do
		if not o:IsA("Attachment") then
			o.Enabled = false
		end
		Debris:AddItem(o, 1.5)
	end
	streams[char] = nil
	local mine = char == me.Character
	if mine and not glide.done then
		M.land(char)
	elseif not mine then
		Rigs.play(char, "Touchdown", 1, 0, 0.05)
	end
	if wet then
		if mine then
			Hud.note("The shallows carry you ashore", D.Colors.sea)
		end
		return
	end
	Vfx.boom(pos, 13, D.Colors.gold, "arrive")
	Vfx.debris(pos, 9, 8)
	for i = 1, 3 do -- the ground rings like a bell
		task.delay(i * 0.13, Vfx.ring, pos, 2, 13 + i * 9, 0.9, D.Colors.gold, 9 - i * 2)
	end
	Audio.play("bell", pos, 1.25, 1.1)
end

------------------------------------------------------------------- the Great Bell
local great
function M.bellDown(at)
	if great then
		great:Destroy()
	end
	local bell = RS.Assets.Props.Bell:Clone()
	great = bell
	bell:ScaleTo(1.25)
	for _, p in bell:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		end
	end
	bell:PivotTo(CFrame.new(at + V3(0, 170, 0)))
	bell.Parent = workspace
	Vfx.pillar(at, 26, 260, D.Colors.gold, 3.4)
	Audio.play("rock", nil, 0.5, 1)
	local v = Instance.new("NumberValue")
	v.Value = 170
	v.Changed:Connect(function(y)
		bell:PivotTo(CFrame.new(at + V3(0, y, 0)) * CFrame.Angles(0, (y - 8) * 0.01, 0))
	end)
	tween(v, 3.2, { Value = 8 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = D.Colors.gold, 58, 2.2
	l.Parent = bell:FindFirstChildWhichIsA("BasePart")
	task.delay(1.4, function()
		Vfx.shake(0.6, 0.7)
		Vfx.ring(at, 3, 44, 1.2, D.Colors.gold, 12)
	end)
end
function M.toll(at)
	if not great then
		M.bellDown(at)
	end
	local mine = great
	M.swing(mine, 48, 0.42, 14)
	Vfx.shake(1.2, 1.4)
	Vfx.boom(at, 30, D.Colors.gold, "ult")
	Audio.play("boom", nil, 0.7, 1)
	for i = 0, 3 do
		task.delay(i * 1.7, function()
			if mine.Parent then
				Audio.play("bell", nil, 0.54, 1.7 - i * 0.3)
				Vfx.ring(at, 6, 145, 2.2, D.Colors.gold, 14)
				Vfx.emit("glow", at + V3(0, 26, 0), 40, D.Colors.gold, 4)
				Vfx.shake(0.35, 0.6)
			end
		end)
	end
	-- the picture washes out to gold for a breath
	local w = Instance.new("Frame")
	w.BackgroundColor3, w.BackgroundTransparency, w.BorderSizePixel, w.Size = rgb(255, 238, 200), 1, 0, UDim2.fromScale(1, 1)
	w.Parent = gui
	tween(w, 0.14, { BackgroundTransparency = 0.12 })
	task.delay(0.2, function()
		tween(w, 1.8, { BackgroundTransparency = 1 })
		Debris:AddItem(w, 2)
	end)
	local n = (me:GetAttribute("P_wins") or 0) + 1
	task.delay(2, function()
		Hud.banner("THE GREAT BELL RINGS", if n == 1 then "For the first time in years, somebody opens their eyes" elseif n == D.Sleepers[1].need then "In the garden under the tree, somebody is stirring" else "All over the world, people open their eyes. " .. n .. " times now", D.Colors.gold, 5)
	end)
	task.delay(24, function()
		if great == mine then
			great = nil
		end
		mine:Destroy()
	end)
end

------------------------------------------------------------------- the twelve under the tree
local tree, leaves
local function grow(n)
	if not tree then
		tree, leaves = workspace.Hall.Props:FindFirstChild("GreatTree"), {}
		for _, p in tree and tree:GetDescendants() or {} do
			if p:IsA("BasePart") and p.Size.X > 13 then
				leaves[p] = p.Color
			end
		end
	end
	if tree and tree:GetAttribute("Awake") ~= n then
		tree:SetAttribute("Awake", n)
		local k = n / D.Rings
		tree:ScaleTo(0.4 + 0.34 * k)
		for p, c in leaves do
			p.Color = rgb(118, 92, 84):Lerp(c, 0.45 + 0.55 * k)
		end
	end
end
local function beds()
	local n = me:GetAttribute("P_wins") or 0
	grow(math.min(n, D.Rings))
	for m, e in Rigs.live do
		local i = m:GetAttribute("Sleeper")
		local q = i and D.Sleepers[i]
		local bed = q and workspace.Hall.Beds:FindFirstChild(tostring(q.bed))
		if not bed then
			continue
		end
		local s
		for _, x in workspace.Hall.Folk:GetChildren() do
			s = if x.Name == q.id and x:IsA("BasePart") then x else s
		end
		local up = n >= q.need
		if s then
			s:SetAttribute("Label", if up then "Speak with " .. q.name else "Look at the one in the bed")
			s:SetAttribute("Info", if up then q.title else "Asleep since the bell stopped")
		end
		if e.up == up then
			continue
		end
		e.up = up
		local high = m:GetAttribute("High")
		m:PivotTo(bed.CFrame * (if up then CFrame.new(3.4, high + 0.35, -6) * CFrame.Angles(0, math.rad(-24), 0) else CFrame.new(0, 1.98 + high, -0.2)))
		m:SetAttribute("Asleep", not up)
		if up then
			Rigs.stop(m, 0.1)
		else
			Rigs.play(m, "Abed", 1, 0)
		end
		local face = m.Head:FindFirstChild("face")
		if face then
			e.eyes = e.eyes or face.Texture
			face.Texture = if up then e.eyes else RS.Assets.Fx:GetAttribute("sleep")
		end
		bed.Blanket.Size = V3(4.7, if up then 0.7 else 1.25, if up then 1.8 else 5)
		bed.Blanket.CFrame = bed.CFrame * (if up then CFrame.new(0, 2.3, -3.2) else CFrame.new(0, 2.35, -1.7))
		bed.Fold.Transparency = if up then 1 else 0
	end
end

------------------------------------------------------------------- scenes: two people on a lit stage in the dark, and a camera that listens
M.view = nil -- while a scene plays, the camera belongs to it: { cf, fov }
local STAGE = V3(0, 3200, 5200)
local bars, sub, who, tip
do
	local g = Instance.new("ScreenGui")
	g.Name, g.IgnoreGuiInset, g.DisplayOrder, g.ResetOnSpawn, g.Enabled = "Scene", true, 9, false, false
	g.Parent = me:WaitForChild("PlayerGui")
	bars = g
	for i = 0, 1 do
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3 = 0, Color3.new()
		f.AnchorPoint, f.Position, f.Size = Vector2.new(0, i), UDim2.fromScale(0, i), UDim2.fromScale(1, if i == 0 then 0.1 else 0.22)
		f.Parent = g
	end
	local function label(y, h, px, color)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Font, t.TextColor3, t.TextWrapped = 1, Enum.Font.Garamond, color, true
		t.AnchorPoint, t.Position, t.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, y), UDim2.fromScale(0.66, h)
		t.TextScaled, t.ZIndex = true, 3
		local c = Instance.new("UITextSizeConstraint")
		c.MaxTextSize = px
		c.Parent = t
		t.Text, t.Parent = "", g
		return t
	end
	who = label(0.795, 0.035, 26, rgb(226, 188, 116))
	sub = label(0.835, 0.1, 34, rgb(238, 230, 214))
	tip = label(0.955, 0.028, 18, rgb(140, 134, 122))
end
local function figure(src, cf, scale, tint, parent)
	local f = src:Clone()
	f.Humanoid.EvaluateStateMachine = false
	f.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	f.HumanoidRootPart.Anchored = true
	if scale ~= 1 then
		f:ScaleTo(scale)
	end
	if tint then
		for _, b in f:GetDescendants() do
			if b:IsA("Shirt") or b:IsA("Pants") then
				b.Color3 = Color3.new(1, 1, 1):Lerp(tint, 0.55)
			elseif b:IsA("BasePart") and b.Name == "Trim" and b.Material ~= Enum.Material.Neon then
				b.Color = b.Color:Lerp(tint, 0.55)
			end
		end
	end
	f:PivotTo(cf + V3(0, f.Humanoid.HipHeight + f.HumanoidRootPart.Size.Y / 2, 0))
	f:SetAttribute("Rigged", true)
	f.Parent = parent
	f:AddTag("Rig")
	return f
end
-- lines are { "A" or "B", words, gesture for A, gesture for B }
function M.scene(id, lines, done)
	if M.view then
		return
	end
	Hud.closeAll()
	Hud.modal = "scene"
	local tale, hero = D.Tales[id], D.Heroes[id]
	local set = Instance.new("Folder")
	set.Name = "Scene"
	set.Parent = workspace
	local function slab(size, at, color, mat)
		local b = Instance.new("Part")
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
		b.Size, b.Position, b.Color, b.Material = size, STAGE + at, color, mat or Enum.Material.SmoothPlastic
		b.TopSurface, b.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		b.Parent = set
		return b
	end
	-- a dark room, so that only the two of them matter
	local dark = rgb(9, 9, 15)
	for _, q in { { 160, 2, 160, 0, -1, 0 }, { 160, 2, 160, 0, 80, 0 }, { 2, 82, 160, 80, 40, 0 }, { 2, 82, 160, -80, 40, 0 }, { 160, 82, 2, 0, 40, 80 }, { 160, 82, 2, 0, 40, -80 } } do
		slab(V3(q[1], q[2], q[3]), V3(q[4], q[5], q[6]), dark)
	end
	local disc = slab(V3(0.5, 34, 34), V3(0, 0.1, 0), hero.color:Lerp(rgb(30, 30, 40), 0.72), Enum.Material.Slate)
	disc.Shape = Enum.PartType.Cylinder
	disc.CFrame = CFrame.new(STAGE + V3(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	for _, q in { { -7, 15, 9, 34, 2.4, rgb(255, 232, 200) }, { 9, 11, -10, 30, 1.8, hero.color } } do
		local at = Instance.new("Attachment")
		at.Parent = disc -- a world position only means something once it has a parent
		at.WorldPosition = STAGE + V3(q[1], q[2], q[3])
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows = q[4], q[5], q[6], false
		l.Parent = at
	end
	local prop = RS.Assets.Props:FindFirstChild(tale.prop)
	if prop then
		prop = prop:Clone()
		if prop:IsA("Model") then
			prop:ScaleTo(prop:GetScale() * 17 / math.max(1, prop:GetExtentsSize().Y))
		end
		prop:PivotTo(CFrame.new(STAGE + V3(0, 0.3, -11)))
		prop.Parent = set
	end
	local both = false
	for _, l in lines do
		both = both or l[1] == "B"
	end
	local floor_ = STAGE + V3(0, 0.35, 0)
	local A = figure(RS.Assets.Heroes[id], CFrame.lookAt(floor_ + V3(if both then -3 else 0, 0, 0), floor_ + (if both then V3(6, 0, 2.5) else V3(0.8, 0, 6))), 1, nil, set)
	local held = A:FindFirstChild("MenuWeapon")
	if held and not lines[1][3] then
		held:Destroy()
	end
	local B = if both then figure(RS.Assets.Folk[tale.B.look], CFrame.lookAt(floor_ + V3(3, 0, 0), floor_ + V3(-6, 0, 2.5)), tale.B.scale, tale.B.tint, set) else nil
	local cast = { A = { m = A, name = D.Folk[id].name, color = hero.color }, B = B and { m = B, name = tale.B.name, color = tale.B.tint:Lerp(rgb(255, 255, 255), 0.35) } }
	shut(1, 0.35)
	task.wait(0.4)
	bars.Enabled = true
	who.Text, sub.Text = "", ""
	tip.Text = if UIS.PreferredInput == Enum.PreferredInput.Touch then "Tap to go on" else "Any key to go on"
	local press = false
	local con = UIS.InputBegan:Connect(function(io)
		local k = io.UserInputType
		if k == Enum.UserInputType.Keyboard or k == Enum.UserInputType.MouseButton1 or k == Enum.UserInputType.Touch or k.Name:find("Gamepad") then
			press = true
		end
	end)
	local ok, err = pcall(function()
		for n, l in lines do
			local c = cast[l[1]] or cast.A
			local h = c.m.Head.Position
			local look = c.m.HumanoidRootPart.CFrame.LookVector
			local side = V3(0, 1, 0):Cross(look) * (if n % 2 == 0 then 1 else -1)
			if both and side.Z < 0 then
				side = -side -- with two on the stage, always film from the front, never from inside the other one
			end
			local far = if n % 2 == 0 then 1.25 else 1
			-- the first line is wide; after that the camera sits close, on a different side each time
			local from, to, at, fov
			if n == 1 then
				from, to, at, fov = STAGE + V3(3, 5.5, 21), STAGE + V3(1, 4.6, 17), STAGE + V3(0, 3.6, 0), 42
			elseif both and n % 4 == 0 then
				from, to, at, fov = STAGE + V3(-2, 4.4, 15), STAGE + V3(2, 4.2, 14.4), STAGE + V3(0, 3.4, 0), 40
			else
				at = h + V3(0, -0.35, 0)
				from = h + look * 5 * far + side * 4 * far + V3(0, 0.5, 0)
				to = h + look * 4.4 * far + side * 3.2 * far + V3(0, 0.2, 0)
				fov = 40
			end
			M.view = { cf = CFrame.lookAt(from, at), fov = fov }
			if n == 1 then
				shut(0, 0.7)
			end
			who.Text, who.TextColor3 = c.name, c.color
			sub.Text = l[2]
			for _, q in { { A, l[3] }, { B, l[4] } } do
				if q[1] and q[2] then
					Rigs.play(q[1], q[2], 1, 0)
				end
			end
			Audio.play("coin", nil, if l[1] == "B" then 0.62 else 0.45, 0.3)
			local t0, long = os.clock(), 2.4 + #l[2] * 0.055
			press = false
			while os.clock() - t0 < long do
				local k = (os.clock() - t0) / long
				M.view.cf = CFrame.lookAt(from:Lerp(to, k), at)
				sub.MaxVisibleGraphemes = math.floor((os.clock() - t0) * 42)
				if press and os.clock() - t0 > 0.3 then
					if sub.MaxVisibleGraphemes < #l[2] then
						t0 -= #l[2] / 42 -- the first press finishes the sentence, the next one moves on
						press = false
					else
						break
					end
				end
				task.wait()
			end
		end
	end)
	con:Disconnect()
	shut(1, 0.4)
	task.wait(0.45)
	M.view = nil
	bars.Enabled = false
	set:Destroy()
	if Hud.modal == "scene" then
		Hud.modal = nil
	end
	shut(0, 0.7)
	task.delay(0.75, function()
		if not M.asleep and not M.view then
			for _, f in lids do
				f.Visible = false
			end
		end
	end)
	if not ok then
		warn("[Belltide] scene failed:", err)
	end
	if done then
		done()
	end
end
Hud.scene = M.scene
function M.start()
	task.spawn(function()
		local hall = workspace:WaitForChild("Hall")
		hall:WaitForChild("Beds")
		hall:WaitForChild("Folk")
		if workspace:FindFirstChild("HubRooms") then
			Leaves.fall(D.Hub.origin + D.Hub.tree, 44, 52, 34)
		end
		while true do
			if me:GetAttribute("Hall") then
				beds()
			end
			task.wait(0.5)
		end
	end)
end
return M
