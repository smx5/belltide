-- Four legs. The people of this game are moved by Shared.Rig; a hunting animal has another skeleton and another way of
-- going, so it has a small one of its own. To the rest of the game it looks the same: play, stop, step, freeze, blow.
-- Beast.build makes the body; the finished model is kept in Assets.Rigs, like everybody else's.
local Clips = require(script.Parent:WaitForChild("Clips"))
local V3, V0 = Vector3.new, Vector3.zero
local rad, deg, sin, cos, acos, atan2, sqrt = math.rad, math.deg, math.sin, math.cos, math.acos, math.atan2, math.sqrt
local clamp, max, min, exp, abs = math.clamp, math.max, math.min, math.exp, math.abs
local M = {}
M.__index = M
local function smooth(t)
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

------------------------------------------------------------------- the body
local rgb = Color3.fromRGB
local FUR, UNDER, MANE, CLAW, EMBER, IRON, BRASS = rgb(40, 37, 48), rgb(28, 26, 34), rgb(92, 86, 100), rgb(150, 142, 134), rgb(255, 150, 62), rgb(66, 62, 64), rgb(132, 100, 56)
local STAND = 2.4 -- the middle of the root above the ground
-- name, parent, where it hangs on its parent, the middle of the part from there, size, colour. A limb hangs straight down
local BONES = {
	{ "UpperTorso", "HumanoidRootPart", V3(0, 0.5, 0), V3(0, 0.08, -0.6), V3(1.5, 1.75, 2.1), FUR, "Body" },
	{ "LowerTorso", "UpperTorso", V3(0, 0, 0.3), V3(0, -0.02, 0.75), V3(1.12, 1.2, 1.9), FUR, "Hips" },
	{ "Neck", "UpperTorso", V3(0, 0.42, -1.3), V3(0, 0.05, -0.65), V3(0.86, 1, 1.6), FUR, "NeckJ" },
	{ "Head", "Neck", V3(0, 0.1, -1.3), V3(0, 0.05, -0.4), V3(0.92, 0.8, 1), FUR, "HeadJ" },
	{ "Jaw", "Head", V3(0, -0.24, -0.6), V3(0, -0.08, -0.52), V3(0.42, 0.18, 1), UNDER, "JawJ" },
	{ "Tail", "LowerTorso", V3(0, 0.35, 1.6), V3(0, 0, 0.7), V3(0.3, 0.3, 1.5), FUR, "TailJ" },
	{ "Tail2", "Tail", V3(0, 0, 1.35), V3(0, 0, 0.65), V3(0.42, 0.42, 1.5), MANE, "Tail2J" },
}
local A1, A2, B1, B2, B3 = 1.25, 1.22, 1.25, 1.12, 0.85 -- front: arm and forearm. Back: thigh, shin and the long foot
for s, side in { Left = -1, Right = 1 } do
	local k = s:sub(1, 1)
	for _, b in {
		{ s .. "UpperArm", "UpperTorso", V3(side * 0.64, -0.3, -1.05), V3(0, -0.55, 0), V3(0.5, 1.5, 0.72), FUR, k .. "F1" },
		{ s .. "LowerArm", s .. "UpperArm", V3(0, -A1, 0), V3(0, -0.58, 0), V3(0.34, 1.35, 0.4), UNDER, k .. "F2" },
		{ s .. "Hand", s .. "LowerArm", V3(0, -A2, 0), V3(0, -0.1, -0.16), V3(0.5, 0.26, 0.76), FUR, k .. "F3" },
		{ s .. "UpperLeg", "LowerTorso", V3(side * 0.48, -0.15, 1.15), V3(0, -0.52, 0), V3(0.56, 1.45, 0.92), FUR, k .. "B1" },
		{ s .. "LowerLeg", s .. "UpperLeg", V3(0, -B1, 0), V3(0, -0.54, 0), V3(0.36, 1.24, 0.46), FUR, k .. "B2" },
		{ s .. "Shank", s .. "LowerLeg", V3(0, -B2, 0), V3(0, -0.4, 0), V3(0.26, 0.96, 0.3), UNDER, k .. "B3" },
		{ s .. "Foot", s .. "Shank", V3(0, -B3, 0), V3(0, -0.1, -0.16), V3(0.46, 0.26, 0.72), FUR, k .. "B4" },
	} do
		table.insert(BONES, b)
	end
end
local BY = {}
for _, b in BONES do
	BY[b[1]] = b
end
-- fur, ears, eyes, the collar: part of which bone, shape, size, place from the joint, turn, colour
local TRIM = {
	{ "Head", "Part", V3(0.5, 0.34, 1), V3(0, -0.09, -1.3), V0, UNDER }, { "Head", "WedgePart", V3(0.44, 0.24, 0.9), V3(0, 0.18, -1.24), V0, FUR },
	{ "Head", "Part", V3(0.24, 0.16, 0.16), V3(0, 0.1, -1.82), V0, rgb(16, 14, 18) },
	{ "Head", "WedgePart", V3(0.2, 0.78, 0.4), V3(-0.33, 0.72, 0), V3(-22, 0, 14), FUR }, { "Head", "WedgePart", V3(0.2, 0.78, 0.4), V3(0.33, 0.72, 0), V3(-22, 0, -14), FUR },
	{ "Head", "Part", V3(0.07, 0.13, 0.26), V3(-0.45, 0.16, -0.66), V3(0, 0, 0), EMBER, "Neon" }, { "Head", "Part", V3(0.07, 0.13, 0.26), V3(0.45, 0.16, -0.66), V3(0, 0, 0), EMBER, "Neon" },
	{ "Jaw", "WedgePart", V3(0.1, 0.24, 0.14), V3(-0.17, 0.08, -0.92), V0, CLAW }, { "Jaw", "WedgePart", V3(0.1, 0.24, 0.14), V3(0.17, 0.08, -0.92), V0, CLAW },
	-- the ruff: long shocks laid back over the shoulders, the outline you know it by
	{ "Neck", "WedgePart", V3(0.66, 0.9, 1.3), V3(0, 0.72, -0.75), V3(-150, 0, 180), MANE },
	{ "Neck", "WedgePart", V3(0.3, 0.8, 1.2), V3(-0.5, 0.28, -0.6), V3(-150, 0, 145), MANE }, { "Neck", "WedgePart", V3(0.3, 0.8, 1.2), V3(0.5, 0.28, -0.6), V3(-150, 0, -145), MANE },
	{ "UpperTorso", "WedgePart", V3(0.95, 1.05, 1.5), V3(0, 1.1, -0.95), V3(-155, 0, 180), MANE },
	{ "UpperTorso", "WedgePart", V3(0.4, 0.9, 1.3), V3(-0.68, 0.72, -0.8), V3(-152, 0, 150), MANE }, { "UpperTorso", "WedgePart", V3(0.4, 0.9, 1.3), V3(0.68, 0.72, -0.8), V3(-152, 0, -150), MANE },
	{ "UpperTorso", "WedgePart", V3(0.6, 0.7, 1.2), V3(0, 0.98, 0.1), V3(-160, 0, 180), MANE },
	{ "LowerTorso", "WedgePart", V3(0.4, 0.45, 1), V3(0, 0.62, 0.7), V3(-162, 0, 180), MANE },
	{ "UpperTorso", "WedgePart", V3(0.9, 0.6, 1.3), V3(0, -0.98, -1), V3(0, 180, 180), UNDER },
	-- the collar it was given, and the bell that has cracked
	{ "Neck", "Part", V3(1, 1.16, 0.24), V3(0, 0.02, -0.22), V3(8, 0, 0), IRON },
	{ "Neck", "Part", V3(0.46, 0.44, 0.46), V3(0, -0.84, -0.3), V3(20, 0, 0), BRASS, "Metal" }, { "Neck", "Part", V3(0.62, 0.14, 0.62), V3(0, -1.08, -0.36), V3(20, 0, 0), BRASS, "Metal" },
	{ "Neck", "Part", V3(0.06, 0.4, 0.05), V3(0.08, -0.9, -0.56), V3(20, 0, 14), rgb(20, 16, 14) },
}
-- the modelled body (tools/models/hound.py): pieces called Bone__stuff in Assets.Beasts, each with the place of its middle ("At")
local STUFF = { fur = { FUR }, under = { UNDER }, mane = { MANE }, claw = { CLAW }, eye = { EMBER, "Neon" }, iron = { IRON, "Metal" }, brass = { BRASS, "Metal" }, gum = { rgb(96, 30, 40) }, scar = { rgb(122, 74, 76) } }
local FLIP = CFrame.Angles(0, math.pi, 0) -- the importer turns every piece round
local function dress(m, made, joint, kit)
	local function place(piece)
		return CFrame.new(piece:GetAttribute("At")) * FLIP
	end
	local function take(piece, name)
		local p, s = piece:Clone(), STUFF[piece.Name:match("__(%w+)$")]
		p.Name, p.Color, p.Material = name, s[1], Enum.Material[s[2] or "SmoothPlastic"]
		p.Anchored, p.CanCollide, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, s[2] ~= "Neon"
		return p
	end
	local main, frame = {}, { HumanoidRootPart = CFrame.identity }
	for _, b in BONES do
		local piece = kit:FindFirstChild(b[1] .. "__fur") or kit:FindFirstChild(b[1] .. "__under") or kit:FindFirstChild(b[1] .. "__mane")
		main[piece] = true
		local p = take(piece, b[1])
		joint[b[1]], frame[b[1]] = joint[b[2]] * CFrame.new(b[3]), place(piece)
		p.CFrame = joint[b[1]] * frame[b[1]]
		local j = Instance.new("Motor6D")
		j.Name, j.Part0, j.Part1, j.C0, j.C1 = b[7], made[b[2]], p, frame[b[2]]:Inverse() * CFrame.new(b[3]), frame[b[1]]:Inverse()
		j.Parent, p.Parent = p, m
		made[b[1]] = p
	end
	for _, piece in kit:GetChildren() do
		if not main[piece] then
			local bone = piece.Name:match("^(%w-)__")
			local p, w = take(piece, "Trim"), Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = made[bone], p, frame[bone]:Inverse() * place(piece)
			p.CFrame = made[bone].CFrame * w.C0
			w.Parent, p.Parent = p, m
		end
	end
end
function M.build(name)
	local m = Instance.new("Model")
	m.Name = name or "Bellhound"
	local function part(kind, size, color, mat)
		local p = Instance.new(kind)
		p.Size, p.Color, p.Material = size, color, Enum.Material[mat or "SmoothPlastic"]
		p.CanCollide, p.CanTouch, p.Massless = false, false, true
		if p:IsA("Part") then
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		end
		return p
	end
	local root = part("Part", V3(1.8, 2, 2.6), FUR)
	root.Name, root.Transparency, root.CanCollide, root.Massless = "HumanoidRootPart", 1, true, false
	root.CFrame = CFrame.new(0, STAND, 0)
	root.Parent = m
	m.PrimaryPart = root
	local made, joint = { HumanoidRootPart = root }, { HumanoidRootPart = root.CFrame }
	local kits = script.Parent.Parent.Assets:FindFirstChild("Beasts")
	local kit = kits and (kits:FindFirstChild(m.Name) or kits:FindFirstChild("Bellhound"))
	if kit then
		dress(m, made, joint, kit)
	end
	for _, b in if kit then {} else BONES do
		local p = part("Part", b[5], b[6])
		p.Name = b[1]
		joint[b[1]] = joint[b[2]] * CFrame.new(b[3])
		p.CFrame = joint[b[1]] * CFrame.new(b[4])
		local j = Instance.new("Motor6D")
		local pm = if BY[b[2]] then BY[b[2]][4] else V0
		j.Name, j.Part0, j.Part1, j.C0, j.C1 = b[7], made[b[2]], p, CFrame.new(b[3] - pm), CFrame.new(-b[4])
		j.Parent, p.Parent = p, m
		made[b[1]] = p
	end
	for _, t in if kit then {} else TRIM do
		local p = part(t[2], t[3], t[6], t[7])
		p.Name = "Trim"
		p.CastShadow = t[7] ~= "Neon"
		local w = Instance.new("Weld")
		local at = CFrame.new(t[4] - BY[t[1]][4]) * CFrame.Angles(rad(t[5].X), rad(t[5].Y), rad(t[5].Z))
		w.Part0, w.Part1, w.C0 = made[t[1]], p, at
		p.CFrame = made[t[1]].CFrame * at
		w.Parent, p.Parent = p, m
	end
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = EMBER, 6, 0.7, made.Head
	local h = Instance.new("Humanoid")
	h.RigType, h.HipHeight, h.RequiresNeck, h.BreakJointsOnDeath = Enum.HumanoidRigType.R15, STAND - 1, false, false
	h.Parent = m
	m:SetAttribute("Beast", true)
	return m
end

------------------------------------------------------------------- how it holds itself
-- pitch, lift, back, roll: the whole body (degrees, studs). hips, neck, head, jaw, tail: degrees, up is more. turn, tilt: the head to the side
-- front, hind: feet moved ahead and up. loose: 1 when the legs belong to the body and no longer to the ground
local REST = { pitch = 0, lift = 0, back = 0, roll = 0, yaw = 0, hips = 0, neck = 24, head = -26, jaw = 4, tail = -38, turn = 0, tilt = 0, frontZ = 0, frontY = 0, hindZ = 0, hindY = 0, loose = 0 }
local function P(t)
	for k, v in REST do
		if t[k] == nil then
			t[k] = v
		end
	end
	return t
end
-- { time, pose, how it gets there }. At the clip's own wind time it waits for as long as it is told to
local CROUCH = P({ pitch = -7, lift = -0.95, back = 0.5, neck = -6, head = 8, jaw = 16, tail = -4, frontZ = 0.25, hindZ = 0.2, hips = 10 })
local ACTS = {
	Bite = { { 0.3, P({ pitch = 5, lift = -0.45, back = 0.75, neck = 46, head = -50, jaw = 40, tail = -12, frontZ = 0.3, hips = -6 }), "io" }, { 0.42, P({ pitch = -6, lift = -0.2, back = -0.85, neck = 2, head = -4, jaw = 0, tail = -50, frontZ = 0.5, hindZ = -0.5 }), "x" }, { 0.56, P({ pitch = -5, lift = -0.3, back = -0.7, neck = -6, head = -10, jaw = 2, frontZ = 0.45, hindZ = -0.4 }), "o" }, { 0.9, P({}), "io" } },
	Rend = { { 0.28, P({ pitch = 2, lift = -0.4, back = 0.4, yaw = -14, neck = 26, head = -20, turn = -46, tilt = -24, jaw = 42 }), "io" }, { 0.4, P({ pitch = -4, lift = -0.3, back = -0.7, yaw = 12, neck = 6, head = -10, turn = 44, tilt = 26, jaw = 0, frontZ = 0.4, hindZ = -0.4 }), "x" }, { 0.58, P({ lift = -0.35, back = -0.5, yaw = 10, neck = 2, head = -12, turn = 34, tilt = 18, jaw = 4 }), "o" }, { 1, P({}), "io" } },
	Pounce = { { 0.3, CROUCH, "io" }, { 0.43, CROUCH, "io" }, { 0.5, P({ pitch = 14, lift = 0.1, back = -0.4, neck = 20, head = -16, jaw = 22, tail = -20, hindZ = -0.9, frontZ = 0.6, frontY = 1, loose = 0.3 }), "x" }, { 0.62, P({ pitch = 12, lift = 0.4, neck = 10, head = -14, jaw = 44, tail = -8, frontZ = 1.5, frontY = 0.9, hindZ = -1.5, hindY = 0.3, loose = 1 }), "o" }, { 0.96, P({ pitch = -14, lift = 0.1, neck = 4, head = -4, jaw = 50, tail = 12, frontZ = 1.1, frontY = 0.1, hindZ = 0.4, hindY = 0.9, loose = 0.8 }), "io" }, { 1.08, P({ pitch = -10, lift = -0.9, neck = -12, head = 0, jaw = 0, tail = 6, frontZ = 0.7, hindZ = 0.5 }), "x" }, { 1.5, P({ pitch = -4, lift = -0.6, neck = -4, head = -12, jaw = 14, frontZ = 0.4 }), "o" }, { 1.95, P({}), "io" } },
	Howl = { { 0.35, P({ pitch = -6, lift = -0.3, neck = -10, head = -20 }), "io" }, { 0.7, P({ pitch = 12, lift = 0.05, neck = 44, head = 4, jaw = 30, tail = -52 }), "io" }, { 0.9, P({ pitch = 12, lift = 0.05, neck = 48, head = 6, jaw = 26, tail = -52 }), "io" } },
	Hurt = { { 0.08, P({ pitch = 6, lift = -0.4, back = 0.5, roll = 9, neck = 34, head = -44, turn = 30, jaw = 26, tail = -66 }), "o" }, { 1, P({ lift = -0.3, neck = 6, head = -30 }), "io" } },
	Fold = { { 0.1, P({ pitch = -12, lift = -1.1, roll = 12, neck = -24, head = -20, jaw = 24, tail = -70, frontZ = 0.7, hindZ = 0.5 }), "o" }, { 0.8, P({ pitch = -14, lift = -1.2, roll = 7, neck = -30, head = -14, jaw = 14, tail = -66, frontZ = 0.7, hindZ = 0.5 }), "io" }, { 1, P({ lift = -0.4 }), "io" } },
	Pant = { { 0.16, P({ pitch = -4, lift = -0.4, neck = -18, head = -14, jaw = 30, tail = -60 }), "io" }, { 0.88, P({ pitch = -4, lift = -0.35, neck = -16, head = -16, jaw = 22, tail = -60 }), "io" }, { 1, P({}), "io" } },
	Death = { { 0.14, P({ pitch = 8, lift = -0.2, roll = 16, neck = 50, head = -30, jaw = 40 }), "o" }, { 0.5, P({ lift = -1.75, roll = 84, neck = 8, head = -20, jaw = 24, tail = -10, loose = 1, frontZ = 0.7, hindZ = -0.5, frontY = 0.1, hindY = 0.1 }), "x" }, { 1, P({ lift = -1.78, roll = 88, neck = -4, head = -14, jaw = 14, tail = 0, loose = 1, frontZ = 0.8, hindZ = -0.6, frontY = 0.1, hindY = 0.1 }), "o" } },
}
local SAME = { Claw1 = "Bite", Claw2 = "Rend", LeapSlam = "Pounce", Roar = "Howl", Rally = "Howl", Call = "Howl", Drown = "Howl", Spent = "Pant", Death = "Death", Knockdown = "Fold", Stagger = "Fold", Broken = "Fold" }
local EASE = { io = smooth, o = function(t) return 1 - (1 - t) ^ 3 end, x = function(t) return t ^ 2.2 end }

local LEGS = {
	LF = { front = true, side = -1, off = 0 }, RF = { front = true, side = 1, off = 0.5 }, LB = { side = -1, off = 0.5 }, RB = { side = 1, off = 0 },
}
local GALLOP = { LF = 0.5, RF = 0.62, LB = 0, RB = 0.1 }

function M.new(model)
	local root = model:WaitForChild("HumanoidRootPart")
	local J = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") then
			J[d.Name] = d
		end
	end
	local self = setmetatable({
		model = model, root = root, J = J, k = model:GetScale(), name = nil, act = nil, t = 0, rate = 1, holdT = 0, freeze = 0, shake = 0, blow = nil, owed = 0,
		phase = math.random(), time = math.random() * 20, speed = 0, vel = V0, last = root.Position, run = 0, go = 0, lookYaw = 0, lookPitch = 0, face = root.CFrame.LookVector, spin = 0, bend = 0,
		pose = table.clone(REST), from = table.clone(REST), fade = 1, fadeDur = 0.1, near = true, air = 0,
	}, M)
	return self
end

function M.play(self, name, rate, hold, fade)
	local c = Clips[name]
	local a = ACTS[name] or ACTS[SAME[name] or ""] or ACTS.Hurt
	self.from = table.clone(self.pose)
	self.name, self.act, self.clip = name, a, c
	self.t, self.rate, self.holdT, self.hold0 = 0, rate or 1, hold or 0, hold or 0
	self.owed, self.fade, self.fadeDur = 0, 0, fade or 0.08
	-- an act of its own runs on the clock of its clip; the others are stretched over whatever time they are given
	local own = ACTS[name] ~= nil and name ~= "Death"
	self.dur = if c then c.dur else a[#a][1]
	self.pace = if own then 1 else a[#a][1] / self.dur
	self.stay = name == "Death"
end
function M.stop(self, fade)
	if self.act then
		self.from = table.clone(self.pose)
		self.name, self.act, self.clip = nil, nil, nil
		self.fade, self.fadeDur = 0, fade or 0.15
	end
end

-- two bones from a joint to a point. fore: 1 when the knee points ahead. Returns both angles from straight down, ahead is more
local function reach(a, b, y, z, fore)
	local d = clamp(sqrt(y * y + z * z), abs(a - b) + 0.05, (a + b) * 0.998)
	local p = atan2(-z, -y)
	local al = acos(clamp((a * a + d * d - b * b) / (2 * a * d), -1, 1))
	local be = acos(clamp((b * b + d * d - a * a) / (2 * b * d), -1, 1))
	return p + al * fore, p - be * fore
end

function M.step(self, dt)
	local root, J, k = self.root, self.J, self.k
	if not root.Parent or not J.Body then
		return
	end
	self.time += dt
	local at = root.Position
	local raw = (at - self.last) / max(dt, 1e-3)
	self.last = at
	raw = if raw.Magnitude > 220 then V0 else raw
	self.vel = self.vel:Lerp(raw, 1 - exp(-dt * 12))
	local lv = root.CFrame:VectorToObjectSpace(self.vel) / k
	local flat = V3(lv.X, 0, lv.Z)
	local speed = flat.Magnitude
	speed = if speed < 0.5 then 0 else speed
	self.speed = speed
	local look = root.CFrame.LookVector
	local spin = deg(atan2(self.face.Z * look.X - self.face.X * look.Z, self.face.X * look.X + self.face.Z * look.Z)) / max(dt, 1e-3)
	self.face = look
	self.spin += (clamp(spin, -500, 500) - self.spin) * (1 - exp(-dt * 9))
	local run = smooth((speed - 9) / 7)
	self.run += (run - self.run) * (1 - exp(-dt * 7))
	run = self.run
	self.go += ((if speed > 0 or abs(self.spin) > 50 then 1 else 0) - self.go) * (1 - exp(-dt * 10))
	local go = self.go

	-- the act it is in
	local now = os.clock()
	local pose = table.clone(REST)
	if self.act then
		local gone = 0
		if now >= self.freeze then
			gone = min(self.owed, dt * 0.9)
			self.owed -= gone
			gone += dt
		else
			self.owed += dt
		end
		local wind = self.clip and self.clip.wind
		if gone > 0 then
			if wind and self.holdT > 0 and self.t >= wind then
				self.holdT -= gone
			else
				self.t += gone * self.rate
			end
		end
		if self.t >= self.dur and not self.stay then
			self:stop(0.16)
		else
			local t = self.t * self.pace
			local a = self.act
			local p0, t0 = self.from, 0
			local nxt = a[#a]
			for _, key in a do
				if t < key[1] then
					nxt = key
					break
				end
				p0, t0 = key[2], key[1]
			end
			local e = if nxt[1] > t0 then EASE[nxt[3]](clamp((t - t0) / (nxt[1] - t0), 0, 1)) else 1
			for c, v in nxt[2] do
				pose[c] = (p0[c] or 0) + (v - (p0[c] or 0)) * e
			end
			if wind and self.holdT > 0 and self.t >= wind then -- it trembles before it lets go
				local q = 1 - clamp(self.holdT / max(self.hold0, 0.01), 0, 1)
				pose.lift -= 0.16 * q
				pose.roll += sin(self.time * 62) * 0.9 * q
			end
		end
	end
	if self.fade < self.fadeDur then
		self.fade += dt
		if not self.act then
			local f = smooth(self.fade / self.fadeDur)
			for c, v in pose do
				pose[c] = self.from[c] + (v - self.from[c]) * f
			end
		end
	end
	for c, v in pose do
		self.pose[c] = v
	end

	-- going: a trot with opposite legs, then a gallop that folds and throws the whole back
	local calm = if self.act then 0.35 else 1
	local len = 2.7 + speed * 0.1 + run * 3.6
	local duty = 0.6 - 0.28 * run
	self.phase = (self.phase + max(speed * dt / len, (if speed == 0 then abs(self.spin) * 0.0028 else 0) * dt)) % 1
	local ph = self.phase * 6.2832
	local breath = sin(self.time * 2.1)
	local p = self.pose
	local pitch = p.pitch + (sin(ph + 0.6) * 6.5 * run) * calm
	local lift = p.lift + (0.03 * breath * (1 - go) + abs(sin(ph)) * 0.08 * go * (1 - run) + sin(ph + 1.9) * 0.24 * run - 0.12 * run) * calm
	local hips = p.hips + sin(ph - 0.7) * 15 * run * calm
	local neck = p.neck - 16 * run * calm - sin(ph + 0.6) * 7 * run * calm + 2 * breath * (1 - go)
	local head = p.head + 14 * run * calm
	local tail = p.tail + 32 * run * calm
	local roll, yaw, back = p.roll + clamp(self.spin * 0.02, -9, 9) * go, p.yaw, p.back
	self.bend += (clamp(self.spin * 0.09, -24, 24) - self.bend) * (1 - exp(-dt * 8))
	local turn = p.turn - self.bend

	-- a blow bends it whatever it is doing
	local b = self.blow
	if b then
		b.t += dt
		local q = if b.t < b.rise then sin(b.t / b.rise * 1.5708) else 1 - smooth((b.t - b.rise - b.stop) / b.rest)
		local d, am = b.dir, b.amount * q
		pitch += -d.Z * am * 0.28
		roll += -d.X * am * 0.4
		back += d.Z * am * 0.014
		lift -= am * 0.011
		neck += am * 0.5
		head -= am * 0.9
		turn += -d.X * am
		if b.t > b.rise + b.stop + b.rest then
			self.blow = nil
		end
	end
	-- the ground under the front and the back paws: on a hill the whole body lies along it
	self.feel = (self.feel or 0) - dt
	if self.feel <= 0 then
		self.feel = 0.1
		local skip = RaycastParams.new()
		skip.RespectCanCollide = true
		skip.FilterDescendantsInstances = game:GetService("CollectionService"):GetTagged("Rig")
		skip:AddToFilter(self.model or root.Parent)
		local function under(z)
			local hit = workspace:Raycast(root.CFrame * V3(0, 0.6 * k, z * k), V3(0, -(STAND + 2.6) * k, 0), skip)
			return if hit then clamp((hit.Position.Y - root.Position.Y) / k + STAND, -1.3, 1.3) else 0
		end
		self.hfTo, self.hbTo = under(-1.1), under(1.7)
	end
	local near = 1 - exp(-dt * 12)
	self.hf = (self.hf or 0) + (self.hfTo - (self.hf or 0)) * near
	self.hb = (self.hb or 0) + (self.hbTo - (self.hb or 0)) * near
	local hf, hb = self.hf, self.hb
	local slope = deg(atan2(hf - hb, 2.8)) * (1 - p.loose)
	pitch += slope
	lift += (hf * 0.6 + hb * 0.4) * (1 - p.loose)
	local jit = V0
	if self.shake > 0 then
		self.shake = max(0, self.shake - dt)
		jit = V3(math.random() - 0.5, 0, math.random() - 0.5) * 0.18
	end

	local body = CFrame.new(V3(0, lift, back) + jit) * CFrame.Angles(0, rad(yaw), 0) * CFrame.Angles(rad(pitch), 0, 0) * CFrame.Angles(0, 0, rad(roll))
	local bodyAt = CFrame.new(BY.UpperTorso[3]) * body
	local hipsT = CFrame.Angles(rad(hips), rad(self.bend * 0.8), 0)
	local hipsAt = bodyAt * CFrame.new(BY.LowerTorso[3]) * hipsT
	local function set(name, cf)
		local j = J[name]
		if j then
			j.Transform = CFrame.new(cf.Position * k) * cf.Rotation
		end
	end
	set("Body", body)
	set("Hips", hipsT)
	set("NeckJ", CFrame.Angles(0, rad(turn * 0.45), 0) * CFrame.Angles(rad(neck), 0, 0))
	set("HeadJ", CFrame.Angles(rad(head), 0, 0) * CFrame.Angles(0, rad(turn * 0.55), rad(p.tilt)))
	set("JawJ", CFrame.Angles(-rad(p.jaw + 5 * run * (0.5 + 0.5 * sin(ph))), 0, 0))
	local wag = sin(self.time * 1.7) * 7 * (1 - go) + sin(ph) * 6 * go - self.bend * 0.7
	set("TailJ", CFrame.Angles(rad(-tail), rad(wag), 0))
	set("Tail2J", CFrame.Angles(rad(tail * 0.35 + 6 * sin(ph - 1.2) * run), rad(wag * 1.3), 0))

	local dir = if speed > 0 then flat / speed else V3(0, 0, -1)
	for name, leg in LEGS do
		local front = leg.front
		local off = leg.off + (GALLOP[name] - leg.off) * run
		local u = (self.phase + off) % 1
		local reachZ, up = 0, 0
		local sweep = len * duty / 2
		if u < duty then -- on the ground: carried back at just the speed the body goes forward
			reachZ = 1 - 2 * u / duty
		else
			local s = (u - duty) / (1 - duty)
			reachZ = -1 + 2 * smooth(s)
			up = sin(math.pi * s ^ 0.8) * (0.42 + 0.75 * run)
		end
		if leg.up and u < duty and self.onStep and front and go > 0.5 then
			self.onStep(speed, leg.side, root.CFrame * V3(leg.side * 0.6 * k, -STAND * k, -1.1 * k), false)
		end
		leg.up = u >= duty
		local moving = if speed > 0 then go else go * 0.25
		local step = dir * reachZ * sweep * moving * (if self.act then clamp(speed / 10, 0.5, 1) else 1)
		up *= go
		local level = -STAND + (if front then hf else hb) * (1 - p.loose)
		local base = if front then V3(leg.side * 0.6, level, -1.02 - p.frontZ + step.Z) else V3(leg.side * 0.52, level, 1.72 - p.hindZ + step.Z)
		local from = if front then bodyAt * CFrame.new(leg.side * 0.64, -0.3, -1.05) else hipsAt * CFrame.new(leg.side * 0.48, -0.15, 1.15)
		local foot = base + V3(step.X, up + (if front then p.frontY else p.hindY) * (1 - p.loose), 0)
		local to = from:PointToObjectSpace(foot + V3(0, 0.22, 0))
		if p.loose > 0 then -- hung from the body, off the ground
			local free = if front then V3(0, -1.9 + p.frontY, -p.frontZ) else V3(0, -2 + p.hindY, 0.5 - p.hindZ)
			to = to:Lerp(free, p.loose)
		end
		local side = atan2(to.X, -to.Y)
		local down = sqrt(to.X * to.X + to.Y * to.Y)
		local tip = pitch - slope + (if front then 0 else hips)
		local s = name:sub(1, 1)
		if front then
			local a1, a2 = reach(A1, A2, -down, to.Z, -1)
			set(s .. "F1", CFrame.Angles(0, 0, side) * CFrame.Angles(a1, 0, 0))
			set(s .. "F2", CFrame.Angles(a2 - a1, 0, 0))
			local flatten = (1 - p.loose) * -rad(tip) + p.loose * (a2 - 0.5)
			set(s .. "F3", CFrame.Angles(flatten - a2 - (if u > duty then 0.9 * sin(math.pi * (u - duty) / (1 - duty)) * go else 0), 0, 0))
		else
			local heel = rad(-24 - tip * (1 - p.loose)) - 0.5 * (if u > duty then sin(math.pi * (u - duty) / (1 - duty)) * go else 0)
			-- from the paw back up to the hock
			local hz, hy = to.Z + B3 * sin(-heel), -down + B3 * cos(heel)
			local a1, a2 = reach(B1, B2, hy, hz, 1)
			set(s .. "B1", CFrame.Angles(0, 0, side) * CFrame.Angles(a1, 0, 0))
			set(s .. "B2", CFrame.Angles(a2 - a1, 0, 0))
			local a3 = -heel
			set(s .. "B3", CFrame.Angles(a3 - a2, 0, 0))
			set(s .. "B4", CFrame.Angles((1 - p.loose) * -rad(tip) - a3 * (1 - p.loose), 0, 0))
		end
	end
end
return M
