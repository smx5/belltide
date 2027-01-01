--!strict
-- Procedural character animator. Calibrates itself to any R15 skeleton (whatever pose it was modelled in),
-- layers locomotion + weapon stance + one-shot clips, and writes joint Transforms on the client.
local Clips = require(script.Parent.Clips)
local Gait = require(script.Parent.Gait)
local Moves = require(script.Parent.Moves)

local Rig = {}
Rig.__index = Rig

local JOINTS = { "R", "W", "N", "RS", "RE", "RW", "LS", "LE", "LW", "RH", "RK", "RA", "LH", "LK", "LA" }
local NAMES = { R = "Root", W = "Waist", N = "Neck", RS = "RightShoulder", RE = "RightElbow", RW = "RightWrist", LS = "LeftShoulder", LE = "LeftElbow", LW = "LeftWrist", RH = "RightHip", RK = "RightKnee", RA = "RightAnkle", LH = "LeftHip", LK = "LeftKnee", LA = "LeftAnkle" }
local LEG = { R = true, RH = true, RK = true, RA = true, LH = true, LK = true, LA = true }
local V0 = Vector3.zero
local rad, sin, cos, clamp, abs, max, min = math.rad, math.sin, math.cos, math.clamp, math.abs, math.max, math.min

local Ease: { [string]: (number) -> number } = {
	l = function(t) return t end,
	o = function(t) return 1 - (1 - t) * (1 - t) end,
	i = function(t) return t * t end,
	io = function(t) return t * t * (3 - 2 * t) end,
	x = function(t) return 1 - (1 - t) ^ 4 end,
	b = function(t) local u = t - 1 return 1 + 2.4 * u * u * u + 1.4 * u * u end,
}

-- compile clips to Vector3 keys once
local compiled: { [string]: any } = {}
for name, clip in Clips do
	local keys = {}
	for i, k in clip.keys do
		local pose, pos = {}, V0
		for j, a in k[2] do
			pose[j] = Vector3.new(a[1] or 0, a[2] or 0, a[3] or 0)
			if j == "R" then
				pos = Vector3.new(a[4] or 0, a[5] or 0, a[6] or 0)
			end
		end
		-- a square arm cannot fold flat across a square chest: past a point, the waist turns instead of the shoulder
		for j, side in { RS = 1, LS = -1 } do
			local v = pose[j]
			local over = v and v.X > 20 and v.X < 140 and v.Y * side - 34 or 0
			if over > 0 then
				pose[j] = Vector3.new(v.X, 34 * side, v.Z + 6 * side)
				pose.W = (pose.W or V0) + Vector3.new(0, over * 0.6 * side, 0)
				pose.N = (pose.N or V0) - Vector3.new(0, over * 0.5 * side, 0)
			end
		end
		keys[i] = { t = k[1], pose = pose, pos = pos, ease = Ease[k[3] or "io"] }
	end
	compiled[name] = { clip = clip, keys = keys }
	if clip.big and clip.wind then -- the same clip with a foe's wind-up in it
		local at, near = 1, math.huge
		for i, k in keys do
			if abs(k.t - clip.wind) < near then
				at, near = i, abs(k.t - clip.wind)
			end
		end
		local own = table.clone(keys)
		local function put(i: number, from: any, ease: any) -- the wind-up, and the turn of the hips that comes out of it
			local pose, pos = {}, V0
			for j, a in from do
				pose[j] = Vector3.new(a[1] or 0, a[2] or 0, a[3] or 0)
				if j == "R" then
					pos = Vector3.new(a[4] or 0, a[5] or 0, a[6] or 0)
				end
			end
			own[i] = { t = keys[i].t, pose = pose, pos = pos, ease = ease }
		end
		put(at, clip.big, Ease.io)
		if clip.bigLead then
			put(at + 1, clip.bigLead, keys[at + 1].ease)
		end
		compiled[name].foe = { clip = clip, keys = own, at = at }
	end
end

-- held-weapon stances; layered under everything
local S = Vector3.new
local STANCE: { [string]: { [string]: Vector3 } } = {
	none = {},
	sword = { W = S(-3, -14, 0), N = S(2, 12, 0), RS = S(16, -8, 9), RE = S(44, 0, 0), RW = S(-48, 0, 0), LS = S(12, 10, -9), LE = S(34, 0, 0) },
	great = { W = S(-5, -20, 0), N = S(3, 18, 0), RS = S(30, -6, 12), RE = S(96, 0, 0), RW = S(26, 0, 0), LS = S(20, 6, -10), LE = S(40, 0, 0) },
	spear = { W = S(-4, -22, 0), N = S(2, 20, 0), RS = S(16, -14, 16), RE = S(70, 0, 0), RW = S(-30, 0, 0), LS = S(40, -10, -6), LE = S(50, 0, 0) },
	staff = { W = S(-2, -8, 0), N = S(2, 6, 0), RS = S(34, -16, 12), RE = S(56, 0, 0), RW = S(-4, 0, 0), LS = S(10, 6, -10), LE = S(30, 0, 0) },
	bow = { W = S(-4, 10, 0), N = S(2, -8, 0), LS = S(20, 8, -14), LE = S(46, 0, 0), LW = S(0, 0, 0), RS = S(6, -6, 9), RE = S(28, 0, 0) },
	twin = { W = S(-5, -4, 0), N = S(3, 4, 0), RS = S(20, -8, 12), RE = S(58, 0, 0), RW = S(-54, 0, 0), LS = S(26, 8, -12), LE = S(62, 0, 0), LW = S(-54, 0, 0) },
	moon = { W = S(-6, 22, 0), N = S(4, -20, 0), RS = S(18, 26, 6), RE = S(62, 0, 0), RW = S(-88, 0, 0), LS = S(20, 14, -6), LE = S(60, 0, 0) },
	ward = { W = S(-8, -14, 0), N = S(4, 12, 0), RS = S(14, -14, 20), RE = S(62, 0, 0), RW = S(-40, 0, 0), LS = S(52, 26, 0), LE = S(64, 0, 0) }, -- behind a tall shield
	mourn = { W = S(-30, 6, 4), N = S(20, -8, 12), RS = S(0, 0, 13), RE = S(98, 0, 0), LS = S(8, 0, -15), LE = S(86, 0, 0) }, -- bowed over, arms too long to hang: they are folded in front of it
	stone = { W = S(-12, 0, 0), N = S(8, 0, 0), RS = S(14, 0, 16), RE = S(20, 0, 0), LS = S(10, 0, -16), LE = S(24, 0, 0) },
	husk = { W = S(-26, 8, 6), N = S(16, -10, -8), RS = S(38, 0, 6), RE = S(24, 0, 0), LS = S(26, 0, -10), LE = S(40, 0, 0) },
	priest = { W = S(-10, 0, 0), N = S(8, 0, 0), RS = S(40, -10, 10), RE = S(60, 0, 0), RW = S(-8, 0, 0), LS = S(46, 10, -6), LE = S(84, 0, 0) },
	vigil = { W = S(-2, -8, 0), N = S(5, 10, 0), RS = S(4, -4, 24), RE = S(46, 0, 0), RW = S(40, -30, 0), LS = S(6, 6, -13), LE = S(26, 0, 0) },
	king = { W = S(-7, -10, 0), N = S(6, 8, 0), RS = S(12, -10, 18), RE = S(40, 0, 0), RW = S(-52, 0, 0), LS = S(10, 10, -20), LE = S(36, 0, 0) },
}
Rig.Stances = STANCE

local function rotTo(v: Vector3): CFrame -- rotation carrying v onto straight down
	local u = v.Unit
	local d = Vector3.new(0, -1, 0)
	local ax = u:Cross(d)
	if ax.Magnitude < 1e-4 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(ax.Unit, math.acos(clamp(u:Dot(d), -1, 1)))
end

function Rig.findJoints(model: Model): { [string]: any }
	local byName = {}
	for _, d in model:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
			byName[d.Name] = d
		end
	end
	local out = {}
	for short, long in NAMES do
		out[short] = byName[long]
	end
	return out
end

local function ends(j: any): (Vector3, Vector3) -- joint position in part0 / part1 space
	if j:IsA("Motor6D") then
		return j.C0.Position, j.C1.Position
	end
	return j.Attachment0.Position, j.Attachment1.Position
end

-- correction rotations + leg lengths; pure geometry, usable on the server for weapon grips
function Rig.calibrate(model: Model)
	local J = Rig.findJoints(model)
	local C: { [string]: CFrame } = {}
	for _, k in JOINTS do
		C[k] = CFrame.identity
	end
	local function chain(a: string, b: string, c: string)
		if not (J[a] and J[b] and J[c]) then
			return 1, 1
		end
		local _, top = ends(J[a])
		local mid0, mid1 = ends(J[b])
		local low0 = ends(J[c])
		C[a] = rotTo(mid0 - top)
		C[b] = rotTo(low0 - mid1)
		C[c] = C[b]
		return (mid0 - top).Magnitude, (low0 - mid1).Magnitude
	end
	chain("RS", "RE", "RW")
	chain("LS", "LE", "LW")
	local l1, l2 = chain("RH", "RK", "RA")
	chain("LH", "LK", "LA")
	C.RA, C.LA = CFrame.identity, CFrame.identity
	return J, C, l1, l2
end

-- the box of the body and the box of each forearm, measured once, so an arm can be kept out of the ribs
local function frames(j: any): (CFrame, CFrame)
	if j:IsA("Motor6D") then
		return j.C0, j.C1:Inverse()
	end
	return j.Attachment0.CFrame, j.Attachment1.CFrame:Inverse()
end
local function measure(model: Model, J: any): any
	local ut, lt = model:FindFirstChild("UpperTorso") :: BasePart?, model:FindFirstChild("LowerTorso") :: BasePart?
	if not ut then
		return nil
	end
	local out = { hx = ut.Size.X / 2, hy = ut.Size.Y / 2, low = -ut.Size.Y / 2 - (if lt then lt.Size.Y else 0) - ut.Size.Y * 0.3, hz = ut.Size.Z / 2, arm = {} }
	for s, side in { R = 1, L = -1 } do
		local fore = model:FindFirstChild(if s == "R" then "RightLowerArm" else "LeftLowerArm") :: BasePart?
		local hand = model:FindFirstChild(if s == "R" then "RightHand" else "LeftHand") :: BasePart?
		if J[s .. "S"] and J[s .. "E"] and fore then
			local a0, a1 = frames(J[s .. "S"])
			local b0, b1 = frames(J[s .. "E"])
			local h = fore.Size / 2
			local pts = {}
			for x = -1, 1 do
				for y = -1, 1 do
					for z = -1, 1 do
						if abs(x) + abs(y) + abs(z) >= 2 then
							table.insert(pts, Vector3.new(x * h.X, y * h.Y - (if y < 0 and hand then hand.Size.Y * 0.8 else 0), z * h.Z))
						end
					end
				end
			end
			out.arm[s] = { side = side, a0 = a0, a1 = a1, b0 = b0, b1 = b1, pts = pts, lever = max(0.3, (a1:Inverse().Position - b0.Position).Magnitude) }
		end
	end
	return out
end

local PARENT = { RE = "RS", RW = "RE", LE = "LS", LW = "LE", RK = "RH", RA = "RK", LK = "LH", LA = "LK" }

function Rig.new(model: Model)
	local J, C, l1, l2 = Rig.calibrate(model)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local self = setmetatable({
		model = model, root = root, J = J, C = C, l1 = l1, l2 = l2,
		inv = {} :: { [string]: CFrame },
		phase = math.random() * 6, time = math.random() * 10,
		vel = V0, last = root.Position, speed = 0, air = 0, vy = 0,
		ang = 0, clip = nil :: any, t = 0, rate = 1, holdT = 0, fade = 0, fadeDur = 0.1,
		from = {} :: { [string]: Vector3 }, fromPos = V0,
		out = {} :: { [string]: Vector3 }, outPos = V0, freeze = 0, prevFree = false,
		guard = 0, shake = 0, blow = nil :: any, react = nil :: any, owed = 0, lookYaw = 0, lookPitch = 0, stepSide = 0,
		box = measure(model, J), near = true, gait = Gait.new(model, J, l1, l2),
		want = nil :: Vector3?, tip = 0, tipV = 0, rush = V0, asked = V0, hard = 0, over = 0, wrist = 0, drag = V0, dragV = V0, bladeS = "R", blade = nil :: any, tipAt = nil :: { [string]: Vector3 }?, bladeT = 0, low = V0, kept = {} :: { [string]: Vector3 },
		rest = 0, weight = 0, seed = math.random() * 90, acc = V0, lean = 0, bank = 0, turn = 0, face = root.CFrame.LookVector, spin = 0,
		big = model:GetAttribute("Foe") ~= nil, coil = 0, hold0 = 0, cue = 0.26,
		tired = 0, face_ = nil :: any,
		grounded = nil :: (() -> boolean)?, airT = 0, still = 0, lead = 1, hop = false, dip = 0, dipV = 0, fallV = 0,
		onLand = nil :: ((number) -> ())?, onHop = nil :: ((number) -> ())?,
		onStep = nil :: ((number, number, Vector3, boolean) -> ())?, onDone = nil :: (() -> ())?,
	}, Rig)
	for k, c in C do
		self.inv[k] = c:Inverse()
	end
	if self.gait then
		self.gait.onPlant = function(side: number, _: number, at: Vector3, hard: boolean)
			if self.onStep then
				self.onStep(self.speed, side, at, hard)
			end
		end
	end
	for _, k in JOINTS do
		self.out[k] = V0
		self.from[k] = V0
	end
	return self
end

local function wrap(v: Vector3): Vector3
	local function w(a: number)
		return (a + 180) % 360 - 180
	end
	return Vector3.new(w(v.X), w(v.Y), w(v.Z))
end

function Rig.play(self: any, name: string, rate: number?, hold: number?, fade: number?)
	local c = compiled[name]
	if not c then
		return
	end
	for _, k in JOINTS do
		self.from[k] = if k == "R" then wrap(self.out[k]) else self.out[k]
	end
	self.fromPos = self.outPos
	if c.foe and self.big then
		c = c.foe
	end
	self.clip, self.name = c, name
	self.face_ = nil
	self.t, self.rate, self.holdT = 0, rate or 1, hold or 0
	self.hold0, self.coil, self.owed = self.holdT, 0, 0
	self.fade, self.fadeDur = 0, fade or 0.07
end

function Rig.stop(self: any, fade: number?)
	if not self.clip then
		return
	end
	for _, k in JOINTS do
		self.from[k] = if k == "R" then wrap(self.out[k]) else self.out[k]
	end
	self.fromPos = self.outPos
	self.clip, self.name = nil, nil
	self.fade, self.fadeDur = 0, fade or 0.15
end

local function mix(a: Vector3, b: Vector3, t: number): Vector3
	return a:Lerp(b, t)
end

local base: { [string]: Vector3 } = {}
local clipPose: { [string]: Vector3 } = {}

-- one leg through one stride of a real run, sampled from hand-set keys: phase, hip, knee.
-- 0 the foot lands, .34 it pushes off behind, .62 the heel comes up under the seat, .84 the knee drives through
local RUNK = { { 0, 46, -16 }, { 0.12, 22, -34 }, { 0.24, -14, -26 }, { 0.36, -56, -8 }, { 0.48, -50, -58 }, { 0.6, -8, -108 }, { 0.72, 44, -108 }, { 0.84, 74, -74 }, { 0.93, 66, -30 } }
local RUNT = {}
do
	local n = #RUNK
	for i = 0, 127 do
		local u = i / 128
		local k = n
		for j = 1, n do
			if RUNK[j][1] <= u then
				k = j
			end
		end
		local function key(j)
			local w = (j - 1) % n + 1
			local q = RUNK[w]
			return q[1] + (j - w) / n, q[2], q[3]
		end
		local t0, a0, b0 = key(k - 1)
		local t1, a1, b1 = key(k)
		local t2, a2, b2 = key(k + 1)
		local t3, a3, b3 = key(k + 2)
		local h = t2 - t1
		local x = (u - t1) / h
		local function curve(p0, p1, p2, p3)
			local m1, m2 = (p2 - p0) / (t2 - t0) * h, (p3 - p1) / (t3 - t1) * h
			return (2 * x ^ 3 - 3 * x ^ 2 + 1) * p1 + (x ^ 3 - 2 * x ^ 2 + x) * m1 + (3 * x ^ 2 - 2 * x ^ 3) * p2 + (x ^ 3 - x ^ 2) * m2
		end
		RUNT[i] = { curve(a0, a1, a2, a3), curve(b0, b1, b2, b3) }
	end
end
local function runLeg(u: number): (number, number)
	local q = (u % 1) * 128
	local i = math.floor(q)
	local a, b, f = RUNT[i % 128], RUNT[(i + 1) % 128], q - i
	return a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f
end
-- what the arms do with the thing they carry at full tilt. A heavy weapon is dragged behind; it never swings
local CARRY: { [string]: any } = {
	great = { RS = S(-48, -6, 32), RE = S(8, 0, 0), RW = S(-80, 0, 0), keep = 0.12 },
	spear = { RS = S(-30, -8, 28), RE = S(22, 0, 0), RW = S(-128, 0, 0), keep = 0.16 },
	staff = { RS = S(-30, -8, 28), RE = S(22, 0, 0), RW = S(-128, 0, 0), keep = 0.16 },
	sword = { RS = S(-46, -6, 28), RE = S(12, 0, 0), RW = S(-74, 0, 0), keep = 0.3 },
	twin = { RS = S(-46, -6, 28), RE = S(12, 0, 0), RW = S(-74, 0, 0), LS = S(-46, 6, -28), LE = S(12, 0, 0), LW = S(-74, 0, 0), keep = 0.3 },
	moon = { RS = S(-40, 4, 24), RE = S(16, 0, 0), RW = S(-84, 0, 0), keep = 0.3 },
	bow = { LS = S(-30, 8, -28), LE = S(26, 0, 0), LW = S(0, 0, 0), keep = 0.3 },
}

-- roll a shoulder outward until the forearm no longer cuts into the body
local function clear(self: any, s: string, out: any)
	local box = self.box
	local a = box and box.arm[s]
	if not a then
		return
	end
	local C, inv = self.C, self.inv
	local e = out[s .. "E"]
	local elbow = a.b0 * (inv[s .. "S"] * CFrame.fromEulerAnglesYXZ(rad(e.X), rad(e.Y), rad(e.Z)) * C[s .. "E"]) * a.b1
	local v = out[s .. "S"]
	for _ = 1, 3 do
		local cf = a.a0 * (CFrame.fromEulerAnglesYXZ(rad(v.X), rad(v.Y), rad(v.Z)) * C[s .. "S"]) * a.a1 * elbow
		local pen = 0
		for _, q in a.pts do
			local p = cf * q
			if p.Y < box.hy and p.Y > box.low and abs(p.Z) < box.hz then
				pen = max(pen, box.hx - p.X * a.side)
			end
		end
		if pen <= 0.04 then
			break
		end
		v += Vector3.new(0, 0, a.side * math.deg(min(pen, a.lever) / a.lever) * 0.9)
	end
	out[s .. "S"] = v
end

-- a long blade carried low must not plough the ground: the wrist lifts it, and the arm helps when that is not enough
-- blow: the same for a blow that comes down. Without it the steel went through the floor to the hilt, just when it should be seen
local bearOne
local HELD = { "blade", "tipAt", "bladeS", "bladeT", "wrist", "drag", "dragV" }
local function bear(self: any, dt: number, out: any, pos: Vector3, blow: boolean?)
	bearOne(self, dt, out, pos, blow, "Weapon")
	if self.model:FindFirstChild("Weapon2") then -- the blade in the other hand, with a wrist of its own
		local o, mine = self.other, {}
		if not o then
			o = { bladeS = "L", bladeT = 0, wrist = 0, drag = V0, dragV = V0 }
			self.other = o
		end
		for _, f in HELD do
			mine[f], self[f] = self[f], o[f]
		end
		bearOne(self, dt, out, pos, blow, "Weapon2")
		for _, f in HELD do
			o[f], self[f] = self[f], mine[f]
		end
	end
end
function bearOne(self: any, dt: number, out: any, pos: Vector3, blow: boolean?, name: string)
	local g = self.gait
	self.bladeT -= dt
	if self.bladeT < 0 or self.blade and self.blade.Parent ~= self.model then
		self.bladeT = 1.2
		local w, hand = self.model:FindFirstChild(name), nil
		self.blade, self.tipAt = nil, nil
		local tip = w and w:FindFirstChild("Tip")
		if tip then
			for _, j in w:GetChildren() do
				if j:IsA("Weld") and j.Part1 == w and j.Part0 then
					hand = j.Part0
					self.blade, self.tipAt = w, (j.C0 * j.C1:Inverse()) * tip.Position
				end
			end
			self.bladeS = if hand and hand.Name == "LeftHand" then "L" else "R"
		end
	end
	local want = 0
	local s = self.bladeS
	if self.tipAt and g and self.box and self.box.arm[s] then
		local C, inv, a, J = self.C, self.inv, self.box.arm[s], self.J
		local function turn(v: Vector3): CFrame
			return CFrame.fromEulerAnglesYXZ(rad(v.X), rad(v.Y), rad(v.Z))
		end
		local r0, r1 = frames(J.R)
		local w0, w1 = frames(J.W)
		local h0, h1 = frames(J[s .. "W"])
		local arm = r0 * CFrame.new(pos) * turn(out.R) * r1 * w0 * turn(out.W) * C.W * w1 * a.a0 * turn(out[s .. "S"]) * C[s .. "S"] * a.a1 * a.b0 * inv[s .. "S"] * turn(out[s .. "E"]) * C[s .. "E"] * a.b1 * h0
		local tick = min(dt, 0.034)
		-- the steel comes a beat after the hand that carries it
		if blow then
			self.drag, self.dragV = self.drag * 0.8, V0
		end
		self.dragV += Vector3.new(clamp(-self.tipV, -140, 140) * 5 - self.dipV * 26, clamp(-self.spin, -500, 500) * 2.6, 0) * tick - (self.drag * 130 + self.dragV * 10) * tick
		self.drag += self.dragV * tick
		self.drag = Vector3.new(clamp(self.drag.X, -20, 20), clamp(self.drag.Y, -20, 20), 0)
		out[s .. "W"] += if blow then V0 else self.drag
		local wr = out[s .. "W"]
		local function point(k: number): Vector3
			return arm * inv[s .. "E"] * turn(wr + S(k, 0, 0)) * C[s .. "W"] * h1 * (self.tipAt :: any)
		end
		local function height(k: number): number
			return point(k).Y - g.floor
		end
		local y = height(if blow then 0 else self.wrist)
		local least = 0.22 * g.k
		if blow then
			-- the edge bites, and stays in sight. Once it has landed a long blade stands deeper in the ground, or it would lie there flat
			local hits = self.clip.clip.hits
			least = -(if hits and self.t >= hits[1] - 0.04 then max(0.3, 0.12 * (self.tipAt :: any).Magnitude / g.k) else 0.3) * g.k
			if self.clip.clip.bury then
				least = -0.42 * (self.tipAt :: any).Magnitude -- planted: it stands in the ground, but most of it stays in sight
			end
			if y < least then
				local way = if point(40).Z < point(-40).Z then 1 else -1 -- up and ahead, never back between the legs
				local early = not self.clip.clip.hits or self.t <= (self.clip.clip.wind or 0) + 0.02 -- drawn back it may hang behind the body
				if early and abs(self.wrist) > 3 then
					way = if self.wrist > 0 then 1 else -1 -- the side it has already chosen
				end
				local best, at = y, 0
				for i = 1, 30 do
					local a1, a2 = height(way * i * 5), if early and abs(self.wrist) <= 3 or i > 29 then height(-way * i * 5) else -99
					if a1 >= least or a2 >= least then
						local sign = if a1 >= a2 then way else -way
						local from, to = (i - 1) * 5, i * 5
						for _ = 1, 4 do -- exactly as far as it takes, so that it never jumps
							local half = (from + to) / 2
							if height(sign * half) >= least then
								to = half
							else
								from = half
							end
						end
						at = sign * to
						break
					elseif max(a1, a2) > best then
						best, at = max(a1, a2), (if a1 > a2 then way else -way) * i * 5
					end
				end
				want = at
				local most = (if early then 900 else 2400) * dt
				self.wrist += clamp(at - self.wrist, -most, most)
			end
		elseif y < least or abs(self.wrist) > 0.5 then
			local best, at = -9, 0
			for _, k in { 0, -12, 12, -24, 24, -38, 38, -54, 54, -72, 72 } do
				local h = height(k)
				if h >= least then
					best, at = h, k
					break
				elseif h > best then
					best, at = h, k
				end
			end
			want = at
		end
	end
	self.wrist += (want - self.wrist) * (1 - math.exp(-dt * 16))
	if self.tipAt then
		out[s .. "W"] += S(self.wrist, 0, 0)
	end
end

-- a body that goes over itself on the ground touches it all the way round: find the lowest point of a pose
local OUTER = { W = "UpperTorso", N = "Head", RE = "RightLowerArm", LE = "LeftLowerArm", RW = "RightHand", LW = "LeftHand", RK = "RightLowerLeg", LK = "LeftLowerLeg", RH = "RightUpperLeg", LH = "LeftUpperLeg", RS = "RightUpperArm", LS = "LeftUpperArm", RA = "RightFoot", LA = "LeftFoot" }
local CHAIN = { { "W", "R" }, { "N", "W" }, { "RS", "W" }, { "RE", "RS" }, { "RW", "RE" }, { "LS", "W" }, { "LE", "LS" }, { "LW", "LE" }, { "RH", "R" }, { "RK", "RH" }, { "RA", "RK" }, { "LH", "R" }, { "LK", "LH" }, { "LA", "LK" } }
local function lowest(self: any, out: any): number
	local J, C, inv = self.J, self.C, self.inv
	local fk = self.fk
	if not fk then
		fk = {}
		for k, name in OUTER do
			local p = self.model:FindFirstChild(name) :: BasePart?
			if J[k] and p then
				local a, b = frames(J[k])
				fk[k] = { a = a, b = b, h = p.Size / 2 }
			end
		end
		local a, b = frames(J.R)
		fk.R = { a = a, b = b }
		self.fk = fk
	end
	local v = out.R
	local at = { R = fk.R.a * CFrame.fromEulerAnglesYXZ(rad(v.X), rad(v.Y), rad(v.Z)) * fk.R.b }
	local low = 9
	for _, q in CHAIN do
		local k, f, up = q[1], fk[q[1]], at[q[2]]
		if f and up then
			v = out[k]
			local r = CFrame.fromEulerAnglesYXZ(rad(v.X), rad(v.Y), rad(v.Z))
			local pk = PARENT[k]
			local cf = up * f.a * (if pk then inv[pk] * r * C[k] else r * C[k]) * f.b
			at[k] = cf
			local ax, ay, az = cf.RightVector.Y, cf.UpVector.Y, cf.LookVector.Y
			low = min(low, cf.Y - abs(ax) * f.h.X - abs(ay) * f.h.Y - abs(az) * f.h.Z)
		end
	end
	return low
end

-- the same for a swing, which may cross in front of the chest: slide off the body by whichever way out is shortest
local function skin(self: any, s: string, out: any)
	local box = self.box
	local a = box and box.arm[s]
	if not a then
		return
	end
	local C, inv = self.C, self.inv
	local e = out[s .. "E"]
	local elbow = a.b0 * (inv[s .. "S"] * CFrame.fromEulerAnglesYXZ(rad(e.X), rad(e.Y), rad(e.Z)) * C[s .. "E"]) * a.b1
	local v = out[s .. "S"]
	local hx, hy, hz = box.hx, box.hy, box.hz
	local mid, half = (hy + box.low) / 2, (hy - box.low) / 2
	local function depth(w: Vector3): number
		local cf = a.a0 * (CFrame.fromEulerAnglesYXZ(rad(w.X), rad(w.Y), rad(w.Z)) * C[s .. "S"]) * a.a1 * elbow
		local sum = 0
		for _, q in a.pts do
			local p = cf * q
			local d = min(hx - abs(p.X), hz - abs(p.Z), half - abs(p.Y - mid))
			if d > 0 then
				sum += d
			end
		end
		return sum
	end
	local start = v
	for _ = 1, 4 do
		local d0 = depth(v)
		if d0 < 0.12 then
			break
		end
		local g = Vector3.new(depth(v + S(3, 0, 0)) - d0, depth(v + S(0, 3, 0)) - d0, depth(v + S(0, 0, 3)) - d0) / 3
		local m = g:Dot(g)
		if m < 1e-5 then
			break
		end
		local by = g * (-d0 / m * 0.8)
		if by.Magnitude > 16 then
			by = by.Unit * 16
		end
		v += by
	end
	local off = v - start
	if off.Magnitude > 42 then
		off = off.Unit * 42
	end
	-- ease the push from frame to frame, so it never snaps
	local key = "skin" .. s
	local was = self[key] or V0
	was = was:Lerp(off, 0.55)
	self[key] = was
	out[s .. "S"] = start + was
end

-- drinking. The flask is held by the neck in the left hand; wherever the mouth of this body is, the arm takes the flask to it
Rig.Flask = { y = -0.35, z = -0.3, lip = 0.48 } -- in widths of the hand: where the neck lies, and how far its rim is from there
local function mouth(model: Model): any -- the front of the face, measured on the head this body really has
	local head = model:FindFirstChild("Head") :: BasePart?
	if not head then
		return nil
	end
	local h = head.Size
	local front, y = -h.Z / 2, -h.Y * 0.2
	local face = head:FindFirstChild("FaceFrontAttachment")
	if face and abs(face.Position.Z) > h.Z * 0.25 then -- ears and hair do not move this one
		front, y = face.Position.Z, face.Position.Y - h.Y * 0.14
	end
	local visor = model:GetAttribute("Visor") == true -- this armour closes over the face. A hood or a hat does not
	for _, d in model:GetDescendants() do -- a head worn over the head: a helmet, an animal's face
		if d:IsA("BasePart") and (visor or d.Parent and d.Parent:IsA("Accessory")) and d ~= head and d.Transparency < 0.9 and (d.Position - head.Position).Magnitude < h.Y * 0.75 then
			local s = d.Size
			local rel = head.CFrame:ToObjectSpace(d.CFrame)
			local r = rel.Rotation
			local ex = abs(r.RightVector.X) * s.X + abs(r.UpVector.X) * s.Y + abs(r.LookVector.X) * s.Z
			local ey = abs(r.RightVector.Y) * s.X + abs(r.UpVector.Y) * s.Y + abs(r.LookVector.Y) * s.Z
			local ez = abs(r.RightVector.Z) * s.X + abs(r.UpVector.Z) * s.Y + abs(r.LookVector.Z) * s.Z
			local low, high = rel.Y - ey / 2, rel.Y + ey / 2
			if ex > h.X * 0.8 and low < y - h.Y * 0.1 and high > y + h.Y * 0.1 and rel.Z - ez / 2 < front and rel.Z - ez / 2 > front - h.Z then
				front = rel.Z - ez / 2
			end
		end
	end
	return Vector3.new(0, y, front)
end
local function sip(self: any, k: number, tilt: number)
	local J, C, inv, out = self.J, self.C, self.inv, self.out
	local hand = self.model:FindFirstChild("LeftHand") :: BasePart?
	local box = self.box and self.box.arm.L
	if not (hand and box and J.W and J.N and J.LW) then
		return
	end
	local at = self.face_
	if not at then
		at = mouth(self.model)
		self.face_ = at
	end
	if not at then
		return
	end
	local w0, w1 = frames(J.W)
	local n0, n1 = frames(J.N)
	local s0 = box.a0
	local h0, h1 = frames(J.LW)
	-- everything is measured from the chest
	local head = n0 * J.N.Transform * n1
	local a = rad(8 + 24 * tilt)
	local lip = head * at
	local size = hand.Size.X
	local F = Rig.Flask
	local shoulder = s0.Position
	local l1, l2 = (box.a1:Inverse().Position - box.b0.Position).Magnitude, (box.b1:Inverse().Position - h0.Position).Magnitude
	local pole = Vector3.new(-0.8, -1, 0.15)
	-- the hand comes from the front and the left, only as far to the left as the length of this arm asks for
	local rot, wrist
	for yaw = 25, 85, 10 do
		local y = rad(yaw)
		local dir = head:VectorToWorldSpace(Vector3.new(sin(y) * cos(a), -sin(a), cos(y) * cos(a))) -- the way it pours: in at the face, and down
		local up = (pole - dir * pole:Dot(dir)).Unit
		rot = CFrame.fromMatrix(V0, up:Cross(-dir), up, -dir)
		wrist = (CFrame.new(lip) * rot * CFrame.new(0, -F.y * size, (F.lip - F.z) * size) * h1:Inverse()).Position
		if (wrist - shoulder).Magnitude < (l1 + l2) * 0.98 then
			break
		end
	end
	local v = wrist - shoulder
	local far = clamp(v.Magnitude, abs(l1 - l2) + 0.02, (l1 + l2) * 0.999)
	local n = v.Unit
	local x = (far * far + l1 * l1 - l2 * l2) / (2 * far)
	local side = (pole - n * pole:Dot(n)).Unit
	local elbow = n * x + side * math.sqrt(max(0, l1 * l1 - x * x))
	local fore = (n * far - elbow).Unit
	local hinge = elbow.Unit:Cross(fore)
	hinge = if hinge.Magnitude > 0.01 then hinge.Unit else Vector3.xAxis
	local flat = s0.Rotation:Inverse()
	local r1 = flat * CFrame.fromMatrix(V0, hinge, -elbow.Unit)
	local r2 = flat * CFrame.fromMatrix(V0, hinge, -fore)
	local r3 = flat * rot * (C.LW * h1.Rotation):Inverse()
	J.LS.Transform = J.LS.Transform:Lerp(r1 * C.LS, k)
	J.LE.Transform = J.LE.Transform:Lerp(inv.LS * (r1:Inverse() * r2) * C.LE, k)
	J.LW.Transform = J.LW.Transform:Lerp(inv.LE * (r2:Inverse() * r3) * C.LW, k)
end

-- the ground came up: soak it up through the knees. v is the speed of the fall; the longer it was, the deeper and slower
function Rig.land(self: any, v: number)
	local soft, far = clamp(v / 66, 0.2, 1), clamp((v - 70) / 62, 0, 1)
	self.dipV += (6.4 * soft + 7.5 * far) * (if self.style then self.style.land else 1)
	self.hard = max(self.hard, 0.05 + 0.34 * far)
end

function Rig.step(self: any, dt: number)
	local root: BasePart = self.root
	if not root.Parent then
		return
	end
	self.time += dt
	local y = Moves.Styles[self.model:GetAttribute("Style") or ""] or Moves.Plain -- whose way of moving this is
	self.style = y
	local scale = max(self.l1 + self.l2, 0.5) / 2.6
	-- measured velocity works for every network owner
	local p = root.Position
	local raw = (p - self.last) / max(dt, 1e-3)
	self.last = p
	if raw.Magnitude > 200 then
		raw = V0
	end
	self.vel = self.vel:Lerp(raw, 1 - math.exp(-dt * 12))
	local lv = root.CFrame:VectorToObjectSpace(self.vel)
	local flat = Vector3.new(lv.X, 0, lv.Z)
	local speed = flat.Magnitude / scale
	if speed < 0.6 then
		speed = 0
	end
	self.speed = speed
	-- off the ground or on it. The owner knows; for everyone else it is read from how the body rises and falls
	local up = raw.Y / math.sqrt(scale)
	self.still = if abs(up) < 4 then self.still + dt else 0
	local fly
	if self.grounded then
		fly = not self.grounded()
	else
		fly = abs(up) > 14 or self.hop and self.still < 0.07
	end
	if speed > 90 then
		fly = false
	end
	if fly and not self.hop then
		if self.onHop and up > 14 then
			self.onHop(speed)
		end
		self.lead, self.airT, self.fallV = if sin(self.phase) > 0 then 1 else -1, 0, 0
	elseif self.hop and not fly then
		local g = self.gait
		if g then -- the feet stay where the fall put them
			local rot = CFrame.fromEulerAnglesYXZ(rad(self.out.R.X), rad(self.out.R.Y), rad(self.out.R.Z))
			local at = {}
			for _, k in { "R", "L" } do
				at[k] = Gait.ball(g, k, rot, self.outPos, self.out[k .. "H"], self.out[k .. "K"])
			end
			Gait.land(g, root.CFrame, at, if self.lead > 0 then "R" else "L", flat.Magnitude / g.k)
		end
		if self.airT > 0.12 then
			Rig.land(self, max(self.fallV, 18))
			if self.onLand then
				self.onLand(self.fallV)
			end
		end
	end
	self.hop = fly
	if fly then
		self.airT += dt
		self.fallV = max(self.fallV, -up)
	end
	self.air += ((if fly then 1 else 0) - self.air) * (1 - math.exp(-dt * (if fly then 20 else 26)))
	local g = self.gait
	local pace = flat.Magnitude / (if g then g.k else scale) -- the speed a hero sized body would feel
	-- weight: lean into a start, sit back into a stop, tip into a turn
	local look = root.CFrame.LookVector
	local spin = math.deg(math.atan2(self.face.Z * look.X - self.face.X * look.Z, self.face.X * look.X + self.face.Z * look.Z)) / max(dt, 1e-3)
	self.face = look
	self.spin += (clamp(-spin, -720, 720) - self.spin) * (1 - math.exp(-dt * 9))
	local was = self.was or lv
	self.was = lv
	local push = Vector3.new(lv.X - was.X, 0, lv.Z - was.Z) / max(dt, 1e-3) / scale
	self.acc = self.acc:Lerp(if push.Magnitude > 400 then V0 else push, 1 - math.exp(-dt * 10))
	-- the body answers a push on the stick before the feet have carried it anywhere. For everyone else the push is read from the way they move
	local beatT = min(dt, 0.034) -- springs come apart on long frames
	local rush = self.acc * 0.085
	local want: Vector3? = self.want
	if want then
		local w = root.CFrame:VectorToObjectSpace(want)
		rush = Vector3.new(w.X - lv.X, 0, w.Z - lv.Z) / (if g then g.k else scale)
		local jolt = want - self.asked
		self.asked = want
		if jolt.Magnitude > 4 then
			local j = root.CFrame:VectorToObjectSpace(jolt)
			self.tipV += clamp(-j.Z * 7, -120, 110)
			self.dipV += min(jolt.Magnitude * 0.08, if want:Dot(self.vel) < -20 then 3.4 else 1.5) -- a push off the other way sits deep
		end
	end
	self.rush = self.rush:Lerp(rush, 1 - math.exp(-dt * 26))
	local aim = clamp(-self.rush.Z * 1.15, -17, 17)
	if g and g.brake and pace > 5 then
		self.over = 0.11 + 0.003 * pace
	elseif g and not g.brake and self.over > 0 then -- the feet have stopped; the shoulders have not
		self.over -= dt
		aim = if want and want.Magnitude > 1 then aim else 15
	end
	self.tipV += ((aim - self.tip) * 190 - self.tipV * (if want and want.Magnitude < 1 then 11 else 15)) * beatT
	self.tip = clamp(self.tip + self.tipV * beatT, -20, 24)
	self.lean = self.tip
	self.bank += (clamp(self.spin * min(pace, 34) * 0.0032 * y.bank, -15, 15) + clamp(-self.rush.X * 0.35, -6, 6) - self.bank) * (1 - math.exp(-dt * 8))
	-- a damped spring in the knees; after a long fall they stay bent a moment before they push up again
	self.hard = max(0, self.hard - dt)
	local held = clamp(self.hard * 6, 0, 1)
	self.dipV += ((0.74 * held - self.dip) * 230 - self.dipV * 21) * beatT
	self.dip = clamp(self.dip + self.dipV * beatT, -0.1, 0.95)
	local walk = clamp(speed / 7, 0, 1)
	local run = clamp((speed - 11) / 9, 0, 1)

	-- hips turn into the travel direction; legs reverse when backing up
	local ang, dir = 0, 1
	if speed > 0 then
		ang = math.deg(math.atan2(-flat.X, -flat.Z))
		if abs(ang) > 100 then
			ang -= 180 * math.sign(ang)
			dir = -1
		end
		ang = clamp(ang, -86, 86)
	end
	self.ang += (ang - self.ang) * (1 - math.exp(-dt * 11))
	-- a faster run is a longer stride, not quicker feet
	local dash = clamp((speed - 9.5) / 8, 0, 1)
	local full = clamp((speed - 12) / 10, 0, 1) -- a jog is the same run with less of everything
	dash = dash * dash * (3 - 2 * dash)
	if g then
		local st = STANCE[self.model:GetAttribute("Stance") or "none"]
		g.stag = if st and next(st) then 0.24 else 0.1
		g.wide = 0.56 + rad(self.model:GetAttribute("Wide") or 0) * 1.4 + y.wide
		g.mul = y.gait
		if fly then
			g.mode, g.v, g.set = "stand", pace, false
		else
			local moved = if raw == V0 then self.vel * dt else raw * dt
			Gait.step(g, dt, root.CFrame, Vector3.new(moved.X, 0, moved.Z), self.vel, want, self.ang)
		end
		if g.mode == "go" then -- arms and shoulders keep time with the feet, and drift into it when the feet change their mind
			local on = g.phase - (self.beat or g.phase)
			on = if abs(on) < 0.4 then on * 6.2832 else 0
			local off = ((g.phase + 0.34) * 6.2832 - self.phase - on + math.pi) % 6.2832 - math.pi
			self.phase += on + off * (1 - math.exp(-dt * 11))
		end
		self.beat = g.phase
	else
		self.phase += dir * speed * dt * 6.283 / (6.2 + 6.6 * run + 5.2 * full + max(0, speed - 26) * 0.42)
	end
	local ph = self.phase
	local A = walk * (25 + 25 * run)
	local K = walk * (40 + 58 * run)
	local s, c = sin(ph), cos(ph)
	local br = sin(self.time * 1.7)
	local idle = 1 - walk

	local wide = 3 + (self.model:GetAttribute("Wide") or 0) * (1 - .6 * run) -- broad robes and boots need the feet further apart
	base.RH = S(A * s + 5 * run - 4 * idle, 0, wide)
	base.LH = S(-A * s + 5 * run + 7 * idle, 0, -wide)
	base.RK = S(-K * max(0, c * dir) - 9 * walk - 5 * idle, 0, 0)
	base.LK = S(-K * max(0, -c * dir) - 9 * walk - 12 * idle, 0, 0)
	base.RA = V0
	base.LA = V0
	-- nobody stands like a post: the chest fills, the weight goes from one leg to the other, now and then a look around
	self.rest = if idle > 0.9 and abs(self.spin) < 30 then min(1, self.rest + dt * 0.8) else max(0, self.rest - dt * 6)
	local it = self.rest * self.rest * (3 - 2 * self.rest)
	local over = clamp(math.noise(self.time * 0.16, self.seed) * 3.4, -1, 1) * it
	local glance = clamp((abs(math.noise(self.time * 0.21, self.seed + 9)) - 0.17) * 7, 0, 1) * math.sign(math.noise(self.time * 0.21, self.seed + 9)) * it
	self.weight = over
	base.R = S(-3 * walk - 7 * run, self.ang + 6 * s * walk + 3 * over, 3.4 * over)
	base.W = S(-4 * walk - 9 * run - br * 2.2 * idle, -self.ang * 0.85 - 11 * s * walk - 2 * over + 6 * glance, 2 * c * walk - 4.6 * over)
	base.N = S(3 * walk + 9 * run + br * 1.6, 5 * s * walk - self.ang * 0.1 + 20 * glance, 2.2 * over)
	base.RS = S(-A * 0.95 * s + br * 1.6 * idle, 0, 7 + br * 1.8)
	base.LS = S(A * 0.95 * s + br * 1.6 * idle, 0, -7 - br * 1.8)
	base.RE = S(12 + 14 * walk + 48 * run, 0, 0)
	base.LE = S(12 + 14 * walk + 48 * run, 0, 0)
	base.RW, base.LW = V0, V0

	local stanceName = self.model:GetAttribute("Stance") or "none"
	local speedK = clamp(speed / 5, 0, 1)
	local st = y.hold[stanceName] or STANCE[stanceName] or STANCE.none
	for k, v in st do
		local w = if k == "W" or k == "N" then 1 - 0.75 * run else 1 - 0.55 * run
		if k == "RS" or k == "LS" then
			base[k] = base[k] * (0.45 + 0.4 * run) + v * w
		elseif k == "W" or k == "N" then
			base[k] += v * w
		else
			base[k] = mix(base[k], v, w)
		end
	end
	if dash > 0 then
		local function to(k, v)
			base[k] = mix(base[k], v, dash)
		end
		local u = ph / 6.283 * 1
		local hr, kr = runLeg(u + 0.66)
		local hl, kl = runLeg(u + 0.16)
		if dir < 0 then
			hr, hl = -hr * 0.7, -hl * 0.7
		end
		local big = 0.66 + 0.34 * full
		hr, hl = hr * big, hl * big
		kr, kl = kr * (0.74 + 0.26 * full), kl * (0.74 + 0.26 * full)
		-- a run stands tall, and so does a sprint: it leans in a little more, but the chest never folds down onto the knees
		local fold = Gait.smooth((pace - 23) / 7.5) * (if self.big then 0.3 else 1)
		local lean = 5 + 10 * clamp((pace - 13) / 10, 0, 1) + 6 * fold + y.lean
		local bend = 5 + 5 * clamp((pace - 13) / 10, 0, 1) + 5 * fold + y.bend
		local sway, beat = sin(ph + 0.35), cos(2 * ph + 0.9)
		local calm = 1 - 0.45 * fold
		to("RH", S(hr + lean * 0.75, 0, 3 + wide * 0.4))
		to("LH", S(hl + lean * 0.75, 0, -3 - wide * 0.4))
		to("RK", S(kr, 0, 0))
		to("LK", S(kl, 0, 0))
		to("R", S(-lean + 1.5 * beat, self.ang + 8 * big * sway * calm * y.hips, 2.5 * sway * y.hips))
		to("W", S(-bend + 2.5 * beat, -self.ang * 0.85 - 17 * big * sway * calm * y.twist, -2.5 * sway * y.hips))
		to("N", S((lean + bend) * 0.82 + 3 - 2 * beat, 9 * sway * calm * y.twist - self.ang * 0.1, 0))
		-- the arms swing straight past the ribs, never across them; each closes as it drives forward and opens behind
		local fr, fl = -sway * y.arm, sway * y.arm
		local down = (lean + bend - 10) * 0.86 -- hanging from a folded chest, they still swing about the way down
		to("RS", S(-10 + down + 46 * big * fr, 0, 5 + 5 * fold + y.out))
		to("LS", S(-10 + down + 46 * big * fl, 0, -5 - 5 * fold - y.out))
		to("RE", S(52 + 20 * full + 24 * fr + y.elbow, 0, 0))
		to("LE", S(52 + 20 * full + 24 * fl + y.elbow, 0, 0))
		to("RW", V0)
		to("LW", V0)
		local way = self.model:GetAttribute("Stance") or "none"
		local carry = y.carry[way] or CARRY[way]
		if carry then
			local rush = y.rush[way]
			local quick = if rush then Gait.smooth((pace - 19.5) / 3) else 0
			local own = if y.carry[way] then min(1, dash * 1.7) else dash -- a carry of its own is held at a jog already, not half way to it
			for k, v in carry do
				if k ~= "keep" then
					if rush and rush[k] then
						v = mix(v, rush[k], quick)
					end
					local swing = if k == "RS" then S(44 * fr * carry.keep, 0, 0) elseif k == "LS" then S(44 * fl * carry.keep, 0, 0) else V0
					base[k] = mix(base[k], v + swing + (if k == "RS" or k == "LS" then S(max(0, down - 9), 0, 0) else V0), own)
				end
			end
		end
	end
	local ground = 1 - self.air
	base.R += S(-self.lean * 0.6 * ground, 0, self.bank * ground)
	base.W += S(-self.lean * 0.6 * ground, 0, self.bank * 0.35 * ground)
	base.N += S(self.lean * 0.8 * ground, 0, -self.bank * 0.9 * ground)
	local d = self.dip
	if abs(d) > 0.004 then -- the knees take the landing, the arms come up to balance it
		base.R -= S(18 * d, 0, 0)
		base.W -= S(34 * d, 0, 0)
		base.N += S(36 * d, 0, 0)
		base.RS += S(-14 * d, 0, 34 * d)
		base.LS += S(-14 * d, 0, -34 * d)
	end
	-- out of breath: folded over, the shoulders working. Whoever's body it is, everyone sees it
	self.tired += ((if self.model:GetAttribute("Spent") then 1 else 0) - self.tired) * (1 - math.exp(-dt * 8))
	if self.tired > 0.01 then
		local k = self.tired
		local pant = sin(self.time * 8.5)
		base.R -= S(4 * k, 0, 0)
		base.W += S((-24 + 6 * pant) * k, 0, 0)
		base.N += S((-6 + 7 * pant) * k, 0, 0)
		base.RS += S((16 + 3 * pant) * k, 0, (4 - 4 * pant) * k)
		base.LS += S((24 + 3 * pant) * k, 0, (-4 + 4 * pant) * k)
	end
	local low = 0
	if g and g.set then
		local rot = CFrame.fromEulerAnglesYXZ(rad(base.R.X), rad(base.R.Y), rad(base.R.Z))
		local shift = Vector3.new((-sin(rad(self.bank)) * 0.9 - 0.13 * self.weight) * g.k, br * 0.018 * idle * g.k, sin(rad(self.tip)) * -0.25 * g.k)
		low = Gait.drop(g, dt, root.CFrame, rot, shift, base.R.Y, d * 1.25 * g.k)
		self.low = shift + Vector3.new(0, low, 0)
		for _, k in { "R", "L" } do
			base[k .. "H"], base[k .. "K"], base[k .. "A"] = Gait.leg(g, k, root.CFrame, rot, self.low, base.R.Y, base.R)
			self.kept[k .. "H"], self.kept[k .. "K"] = base[k .. "H"], base[k .. "K"]
		end
	elseif g and self.kept.RH then
		for k, v in self.kept do
			base[k] = v
		end
	end
	if self.air > 0.02 then
		-- a jump in three beats: the drive off one foot, the tuck at the top, the reach for the ground
		local w = self.air
		if self.hop then
			self.jumpV = self.vel.Y / math.sqrt(scale) -- once down, the last pose of the fall melts into the landing
		end
		local v = self.jumpV or 0
		local drive = clamp(1 - self.airT / 0.2, 0, 1) * (if v > 0 then 1 else 0)
		drive = drive * drive * (3 - 2 * drive)
		local reach = clamp((-v + 2) / 30, 0, 1)
		reach = reach * reach * (3 - 2 * reach)
		local tuck = max(0, 1 - drive - reach)
		local go = clamp(speed / 12, 0, 1) -- a standing jump keeps the legs together
		-- the front leg and the back leg: hip, knee
		local fh = drive * (24 + 78 * go) + tuck * (52 + 30 * go) + reach * (16 + 34 * go)
		local fk = -(drive * (12 + 88 * go) + tuck * (98 + 4 * go) + reach * (14 + 10 * go))
		local bh = drive * (-10 - 40 * go) + tuck * (40 - 34 * go) + reach * (4 - 30 * go)
		local bk = -(drive * 6 + tuck * (90 - 4 * go) + reach * (10 + 38 * go))
		fh, fk, bh, bk = fh * (1 + (y.tuck - 1) * tuck), fk * (1 + (y.tuck - 1) * tuck), bh, bk * (1 + (y.tuck - 1) * tuck)
		if y.float > 0 then -- the legs hang together and trail
			local h = y.float * (1 - reach) * 0.85
			fh, fk, bh, bk = fh + (14 - fh) * h, fk + (-26 - fk) * h, bh + (-16 - bh) * h, bk + (-42 - bk) * h
		end
		local L1 = self.lead > 0
		local sway = sin(self.airT * 9) * 5 * reach
		base.RH = mix(base.RH, S(if L1 then fh else bh, 0, 5), w)
		base.RK = mix(base.RK, S(if L1 then fk else bk, 0, 0), w)
		base.LH = mix(base.LH, S(if L1 then bh else fh, 0, -5), w)
		base.LK = mix(base.LK, S(if L1 then bk else fk, 0, 0), w)
		base.R = mix(base.R, S(drive * (8 - 14 * go) - tuck * (8 + 10 * go) - reach * (4 + 6 * go), self.ang * 0.6, self.bank * 0.6), w)
		base.W = mix(base.W, S(drive * 12 - tuck * 20 + reach * 6, (if L1 then 1 else -1) * (20 * drive + 8 * tuck) * go, 0), w)
		base.N = mix(base.N, S(drive * 10 + tuck * 14 - reach * 12, 0, 0), w)
		-- the arms throw the body up, close over the tuck, then open wide to find the balance
		local afx, afz = drive * (150 - 40 * go) + tuck * 44 + reach * 30, drive * 8 + tuck * (24 + 44 * y.float) + reach * 78 + sway
		local abx, abz = drive * (150 - 214 * go) + tuck * (44 - 60 * go) + reach * -8, drive * 12 + tuck * (34 + 44 * y.float) + reach * 84 - sway
		local el = drive * 26 + tuck * 64 + reach * 24
		local armed = if st.RS and stanceName ~= "bow" then 0.45 else 1 -- the hand with the weapon stays quieter
		base.LS = mix(base.LS, S(if L1 then afx else abx, 0, -(if L1 then afz else abz)), w * (if st.LS and stanceName == "bow" then 0.45 else 1))
		base.LE = mix(base.LE, S(el, 0, 0), w)
		base.RS = mix(base.RS, S(if L1 then abx else afx, 0, if L1 then abz else afz), w * armed)
		base.RE = mix(base.RE, S(el, 0, 0), w * armed)
	end
	if stanceName == "mourn" then -- it drifts bowed, and the long arms come after the body like something dragged
		local w = sin(self.phase - 1.3)
		base.W += S(-20, 7 * sin(self.phase), 5 * sin(self.phase)) * speedK
		base.N += S(18, 0, 0) * speedK
		base.RS = base.RS:Lerp(st.RS + S(-16 + 9 * w, 0, 0) * speedK, 0.85)
		base.LS = base.LS:Lerp(st.LS + S(-16 - 9 * w, 0, 0) * speedK, 0.85)
		base.RE, base.LE = base.RE:Lerp(st.RE, 0.85), base.LE:Lerp(st.LE, 0.85)
	elseif stanceName == "stone" then -- it goes over from one foot to the other like a stone being walked
		local w = sin(self.phase)
		base.R += S(0, 7 * w, 7 * w) * speedK
		base.W += S(-4, 0, -4 * w) * speedK
		base.RS = base.RS:Lerp(st.RS + S(14 * w, 0, 4), 0.7)
		base.LS = base.LS:Lerp(st.LS + S(-14 * w, 0, -4), 0.7)
	end
	if stanceName == "ward" and self.tired < 0.5 then -- the shield stays up while he walks, it only rocks with the step
		base.LS = base.LS:Lerp(st.LS, 0.88)
		base.LE = base.LE:Lerp(st.LE, 0.94)
	end
	if self.lookYaw ~= 0 or self.lookPitch ~= 0 then
		base.N += S(self.lookPitch * 0.6, self.lookYaw * 0.6, 0)
		base.W += S(self.lookPitch * 0.25, self.lookYaw * 0.25, 0)
	end

	-- clip layer
	local now = os.clock()
	local pos, free = V0, false
	local cur = self.clip
	local src = base
	if cur then
		local clip = cur.clip
		-- a body that hangs still on a blow makes the time up straight after, or its next swing would be seen late
		local gone = 0
		if now >= self.freeze then
			gone = min(self.owed, dt * 0.9)
			self.owed -= gone
			gone += dt
		else
			self.owed += dt
		end
		if gone > 0 then
			local wind = clip.wind
			if wind and self.holdT > 0 and self.t >= wind then
				self.holdT -= gone
				-- the body winds tighter while it waits. Just before it lets go it gives one last hitch, always the same
				-- moment ahead of the blow, whatever the blow is: that is the sign to roll or parry on
				local k = clamp(1 - self.holdT / max(self.hold0, 0.01), 0, 1)
				local h = clamp((self.cue - self.holdT) / 0.09, 0, 1)
				self.coil = if self.big then 0.09 * k + 0.17 * h * (2 - h) else 0.06 * k
			else
				self.coil = max(0, self.coil - dt * 4)
				self.t += gone * self.rate
			end
		end
		local t = self.t
		if t >= clip.dur and not clip.hold then
			self:stop(0.12)
			cur = nil
			if self.onDone then
				self.onDone()
			end
		else
			local keys = cur.keys
			local prevK, nextK = nil, keys[#keys]
			for i = 1, #keys do
				if t < keys[i].t then
					nextK = keys[i]
					prevK = keys[i - 1]
					break
				else
					prevK = keys[i]
				end
			end
			local t0 = if prevK then prevK.t else 0
			local a = if nextK.t > t0 then nextK.ease(clamp((t - t0) / (nextK.t - t0), 0, 1)) else 1
			local lastPose = prevK == nil
			for _, k in JOINTS do
				local v0 = if prevK and prevK.pose[k] then prevK.pose[k] else base[k]
				local v1 = nextK.pose[k] or base[k]
				if clip.upper and LEG[k] then
					clipPose[k] = base[k]
				elseif lastPose then
					clipPose[k] = mix(self.from[k], v1, a)
				else
					clipPose[k] = mix(v0, v1, a)
				end
			end
			if self.coil > 0 and prevK and (not cur.at or prevK == keys[cur.at]) then
				local q = self.coil * (1 - a)
				for k, v in prevK.pose do
					clipPose[k] += (v - base[k]) * q
				end
				if q > 0.12 then -- shaking with it
					clipPose.RS += S(sin(self.time * 71) * 1.4, sin(self.time * 59) * 1.2, 0)
				end
			end
			local p0 = if prevK then prevK.pos else self.fromPos
			pos = p0:Lerp(nextK.pos, a)
			free = clip.free == true
			src = clipPose
		end
	end

	-- fade from the pose we were in when the state changed
	local f = 1
	if self.fade < self.fadeDur then
		self.fade += dt
		f = clamp(self.fade / self.fadeDur, 0, 1)
	end
	local out = self.out
	for _, k in JOINTS do
		if f < 1 and src == base then
			out[k] = mix(self.from[k], src[k], f)
		else
			out[k] = src[k]
		end
	end
	if self.react then -- a blow bends whatever is being shown. See StarterPlayerScripts.Belltide.React; what comes back is a copy
		out, pos = self.react(self, dt, out, pos, free)
	end
	if self.near and (src == base or cur and cur.clip.upper) then
		clear(self, "R", out)
		clear(self, "L", out)
	elseif self.near and self.fine and cur then
		skin(self, "R", out)
		skin(self, "L", out)
	end
	if not free then
		-- plant the feet: drop the pelvis by however much the legs shortened
		local rp = out.R.X
		local function depth(h: Vector3, k: Vector3): number
			return self.l1 * cos(rad(h.X + rp)) * cos(rad(h.Z)) + self.l2 * cos(rad(h.X + k.X + rp)) * cos(rad(h.Z))
		end
		local dr, dl = depth(out.RH, out.RK), depth(out.LH, out.LK)
		local y = (max(dr, dl) - (self.l1 + self.l2)) * (1 - self.air)
		if g and g.set and (src == base or cur and cur.clip.upper) then
			pos += self.low * (1 - self.air)
		else
			pos = Vector3.new(pos.X, pos.Y + y, pos.Z)
		end
		if f < 1 then
			pos = self.fromPos:Lerp(pos, f)
		end
	else
		pos = pos * scale
		local on = cur and cur.clip.ground
		if on and g then -- rolling: whatever part is lowest is the part that is on the ground
			local w = clamp(self.t / 0.05, 0, 1) * clamp((cur.clip.dur - self.t) / 0.12, 0, 1)
			pos = Vector3.new(pos.X, pos.Y + (g.floor + 0.02 - lowest(self, out) - pos.Y) * w, pos.Z)
		end
	end
	self.outPos = pos
	if self.near and (src == base or cur and cur.clip.upper) and self.air < 0.5 then
		bear(self, dt, out, pos)
	elseif self.near and cur and not cur.clip.ground and self.name ~= "Death" and (self.air < 0.5 or cur.clip.hits and self.t > cur.clip.hits[1] - 0.05) then
		bear(self, dt, out, pos, true)
	end
	-- feet stay level with the ground while planted
	if g and g.set and f >= 1 and (src == base or cur and cur.clip.upper) then
		out.RA, out.LA = base.RA:Lerp(V0, self.air), base.LA:Lerp(V0, self.air)
	else
	out.RA = S(clamp(-(out.RH.X + out.RK.X + out.R.X), -50, 45) * (if free then 0.4 else 0.85), 0, 0)
	out.LA = S(clamp(-(out.LH.X + out.LK.X + out.R.X), -50, 45) * (if free then 0.4 else 0.85), 0, 0)
	end

	local J, C, inv = self.J, self.C, self.inv
	local jit = V0
	if self.shake > 0 then
		self.shake = max(0, self.shake - dt)
		jit = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.22 * scale
	end
	for _, k in JOINTS do
		local j = J[k]
		if j then
			local v = out[k]
			local r = CFrame.fromEulerAnglesYXZ(rad(v.X), rad(v.Y), rad(v.Z))
			local pk = PARENT[k]
			if k == "R" then
				j.Transform = CFrame.new(pos + jit) * r
			elseif pk then
				j.Transform = inv[pk] * r * C[k]
			else
				j.Transform = r * C[k]
			end
		end
	end
	if self.name == "Drink" and cur then
		local t = self.t
		local function ease(x: number): number
			x = clamp(x, 0, 1)
			return x * x * (3 - 2 * x)
		end
		sip(self, ease((t - 0.04) / 0.26) * ease((1.12 - t) / 0.26), ease((t - 0.26) / 0.44))
	end
end

-- total time of a clip including a held windup
function Rig.hitTimes(name: string, rate: number, hold: number): { number }
	local clip = Clips[name]
	local out = {}
	for i, h in clip.hits or {} do
		out[i] = h / rate + (if clip.wind and h > clip.wind then hold else 0)
	end
	return out
end
function Rig.length(name: string, rate: number, hold: number): number
	return Clips[name].dur / rate + (if Clips[name].wind then hold else 0)
end

return Rig
