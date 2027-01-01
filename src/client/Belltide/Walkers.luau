-- The rows in the test zone that show how each oath moves: one figure as the game is today, one with the new way of moving,
-- and the same movement cut into frames. A figure is driven through a made-up field of its own (a "stage"), so it can run
-- for ever without leaving its place, and the frames are cut from exactly the same run.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local Z = require(RS.Shared:WaitForChild("ZoneMap"))
local Moves = require(RS.Shared:WaitForChild("Moves"))
local Rig = require(RS.Shared:WaitForChild("Rig"))
local Rigs = require(script.Parent:WaitForChild("Rigs"))
local W, V3, V0 = Z.moves, Vector3.new, Vector3.zero
local GO = V3(-1, 0, 0) -- the way they run
local G = 196.2
local M = {}

------------------------------------------------------------------- the stage: what the player would press, and how a body answers
local Stage = {}
Stage.__index = Stage
local TODAY = { dodge = { clip = "Roll", rate = 1.1, dur = 0.4, speed = 47 }, back = { clip = "Roll", rate = 1.1, dur = 0.4, speed = 47, front = true } }
function Stage.new(kind, style, high)
	local s = setmetatable({ kind = kind, way = if style then Moves.Styles[style] else TODAY, high = high, t = 0, p = V0, v = V0, face = GO, y = 0, up = 0, air = false, want = V0, mark = 0, n = 0 }, Stage)
	if kind == "Locked" then
		s.face = V3(0, 0, -1)
	end
	return s
end
function Stage.push(s, q, dir) -- a dodge or a backstep begins
	s.go = { q = q, dir = dir, t = 0 }
	s.mark, s.n = s.t, s.n + 1
	if s.rig then
		s.rig:play(q.clip, q.rate, 0)
	end
end
function Stage.step(s, dt)
	s.t += dt
	local k, t = s.kind, s.t
	local ask, top = V0, D.Move.walk
	if k == "Run" or k == "Jump" then
		ask = GO
		top = if k == "Jump" then 17 else top
	elseif k == "Sprint" then
		ask, top = GO, 27
	elseif k == "Weave" then
		local n = math.floor(t / 1.1)
		if n ~= s.n then
			s.n, s.mark = n, t
		end
		ask, top = GO * (if n % 2 == 0 then 1 else -1), 19
	elseif k == "Locked" then
		local n = math.floor(t / 1.1)
		if n ~= s.n then
			s.n, s.mark = n, t
		end
		ask = GO * (if n % 2 == 0 then 1 else -1)
	elseif k == "Dodge" and not s.go and t - s.mark > 1.7 then
		if s.n > 0 then
			s.face = -s.face
			s.turn = t
		end
		s:push(s.way.dodge, s.face)
	elseif k == "Back" and not s.go then
		if t - s.mark > 1.9 then
			s:push(s.way.back, if s.way.back.front then s.face else -s.face)
		elseif t - s.mark > 0.9 and s.n > 0 and (s.p - s.home):Dot(GO) < -0.4 then
			ask, top = GO, 7 -- walks back up to where it began
		elseif s.way.back.front and t - s.mark > 0.9 and s.n > 0 then
			s.p, s.face = V0, GO
		end
	end
	s.home = s.home or V0
	if s.go then
		local g = s.go
		g.t += dt
		local u = g.t / g.q.dur
		if u >= 1 then
			s.go, s.v = nil, V0
		else
			s.v = g.dir * g.q.speed * (1.05 - 0.6 * u * u)
		end
	else -- the same weight in the legs as the player has, see Stride
		local goal = ask * top
		local gap = goal - s.v
		local need, sp = gap.Magnitude, s.v.Magnitude
		if need > 1e-3 then
			local cos = if sp > 0.5 and goal.Magnitude > 0.5 then goal.Unit:Dot(s.v / sp) else 1
			local a = if goal.Magnitude < 0.5 or cos < -0.25 then (62 + 4.2 * sp) * (if cos < -0.25 then 1.12 else 1) else math.max(56 + 5 * need - 1.5 * math.max(0, sp - 14), 30)
			s.v = if need <= a * dt then goal else s.v + gap / need * a * dt
		end
	end
	s.want = if s.go then s.v else ask * top
	if ask.Magnitude > 0 and k ~= "Locked" and k ~= "Back" then
		local a = math.atan2(s.face.Z * ask.X - s.face.X * ask.Z, s.face:Dot(ask))
		s.face = CFrame.fromAxisAngle(Vector3.yAxis, a * (1 - math.exp(-dt * 14))) * s.face
	end
	if k == "Jump" then
		if not s.air and t - s.mark > 1.7 and t > 0.8 then
			s.air, s.up, s.mark, s.n = true, math.sqrt(2 * G * 8), t, s.n + 1
		end
		if s.air then
			s.y += s.up * dt - G * dt * dt / 2
			s.up -= G * dt
			if s.y <= 0 then
				s.y, s.up, s.air = 0, 0, false
			end
		end
	end
	s.p += s.v * dt
end
function Stage.cf(s) -- in its own field
	local at = s.p + V3(0, s.high + s.y, 0)
	return CFrame.lookAlong(at, s.face)
end
function Stage.wire(s, rig) -- the figure takes its bearings from the field, not from the place it is shown in
	s.rig = rig
	s.root = { Parent = true, CFrame = s:cf(), Position = s:cf().Position }
	rig.root, rig.last, rig.face = s.root, s.root.Position, s.face
	rig.grounded = function()
		return not s.air
	end
	if rig.gait then
		rig.gait.set = false
	end
end
function Stage.tell(s)
	s.root.CFrame = s:cf()
	s.root.Position = s.root.CFrame.Position
	s.rig.want = s.want
end
-- where the figure is shown, from its place on the floor
function Stage.show(s)
	local x = if s.kind == "Dodge" or s.kind == "Back" then s.p.X else 0
	if s.kind == "Dodge" then
		x -= GO.X * 7 -- goes to and fro about its place
	end
	return CFrame.new(x, s.y, 0) * CFrame.lookAlong(V0, s.face)
end

------------------------------------------------------------------- the figures
local function high(m)
	return m:FindFirstChildWhichIsA("Humanoid").HipHeight + m.HumanoidRootPart.Size.Y / 2
end
local LOOK = { Stand = 0.0, Run = 1, Sprint = 1, Weave = 1, Locked = 1, Jump = 1, Dodge = 1, Back = 1 }
-- when to cut, in seconds of the stage, for one kind of movement
local function cuts(kind, style, s0)
	local out, n = {}, W.frames
	local function even(a, b)
		for i = 1, n do
			out[i] = a + (b - a) * (i - 1) / (n - 1)
		end
	end
	local way = Moves.Styles[style]
	if kind == "Stand" then
		even(2.2, 6.4)
	elseif kind == "Run" or kind == "Sprint" then
		local v = if kind == "Run" then D.Move.walk else 27
		local len = (if kind == "Run" then 9.8 else 16.6) * (way.gait[2] or 1) -- the stride table in Shared.Gait
		even(2, 2 + len / v * (n - 1) / n)
	elseif kind == "Weave" or kind == "Locked" then
		even(2.2 - 0.03, 2.2 + 0.6)
	elseif kind == "Jump" then
		even(1.7 - 0.02, 1.7 + 2 * math.sqrt(2 * 8 / G) + 0.16)
	else
		local q = if kind == "Dodge" then way.dodge else way.back
		local at = if kind == "Dodge" then 1.7 else 1.9
		even(at + 0.05, at + q.dur + 0.22)
	end
	return out
end
local folk = {} -- what stands there now
local job = 0
local function make(body, id, x, z, style)
	local h = D.Heroes[id]
	local m = body(RS.Assets.Heroes[id], "Mover", 1, CFrame.new(x, 0, z), { weapon = h.weapon })
	m:RemoveTag("Rig")
	m:SetAttribute("Style", style)
	return m
end
local function base(x, z)
	return CFrame.new(D.Test + V3(x, 0.15, z))
end
local function cape(m, speed)
	local c = m:FindFirstChild("Cape")
	local w = c and c:FindFirstChildWhichIsA("Weld")
	if w then
		w:SetAttribute("Rest", w:GetAttribute("Rest") or w.C0)
		local h = c.Size.Y / 2
		w.C0 = w:GetAttribute("Rest") * CFrame.new(0, h, 0) * CFrame.Angles(math.rad(math.clamp(speed * 2.1, 0, 52) + 3), 0, 0) * CFrame.new(0, -h, 0)
	end
end
-- the same run, stopped at each cut, and every joint copied into a figure that never moves again
local function freeze(row, kind)
	local first = row.frames[1]
	local from, joints = Rig.new(first), {}
	local stage = Stage.new(kind, row.id, high(first))
	stage:wire(from)
	from.time, from.seed, from.phase = 3, 4, 0
	for i, m in row.frames do
		joints[i] = Rig.findJoints(m)
	end
	local marks, i, poses = cuts(kind, row.id), 1, {}
	local dt = 1 / 120
	while i <= #marks do
		stage:step(dt)
		stage:tell()
		from:step(dt)
		if stage.t >= marks[i] then
			local pose = {}
			for k, j in from.J do
				pose[k] = j.Transform
			end
			poses[i] = { pose = pose, show = stage:show(), speed = from.speed, at = stage.t - marks[1] }
			i += 1
		end
	end
	for i, m in row.frames do
		local q = poses[i]
		for k, j in joints[i] do
			j.Transform = q.pose[k]
		end
		local spot = q.show.Rotation + V3(if kind == "Dodge" or kind == "Back" then 0 else q.show.X, q.show.Y, 0)
		m:PivotTo(base(W.x.first - (i - 1) * W.x.apart, row.z) * CFrame.new(0, high(m), 0) * spot)
		cape(m, q.speed)
		m:SetAttribute("At", math.floor(q.at * 1000 + 0.5))
	end
end
local function set(kind)
	job += 1
	local mine = job
	for _, row in folk do
		for _, a in row.live do
			a.stage = Stage.new(kind, a.style, high(a.m))
			if a.rig then
				a.rig:stop(0)
				a.stage:wire(a.rig)
			end
		end
	end
	for _, row in folk do
		task.wait()
		if job ~= mine then
			return
		end
		freeze(row, kind)
	end
end
local function clear()
	job += 1
	for _, row in folk do
		for _, a in row.live do
			a.m:Destroy()
		end
		for _, m in row.frames do
			m:Destroy()
		end
	end
	folk = {}
end

function M.start(body)
	local at = D.Test + W.at
	local place = workspace:WaitForChild("Proving")
	local shown, kind = false, nil
	RunService.PreSimulation:Connect(function(dt)
		dt = math.min(dt, 0.05)
		for _, row in folk do
			for _, a in row.live do
				local s = a.stage
				local e = Rigs.live[a.m]
				if s and e then
					if a.rig ~= e.rig then -- Rigs has just taken it in: from now on it looks at the field
						a.rig = e.rig
						s:wire(e.rig)
					end
					s:step(dt)
					s:tell()
					a.m:PivotTo(base(a.x, row.z) * CFrame.new(0, a.high, 0) * s:show())
				end
			end
		end
	end)
	while true do
		task.wait(0.25)
		local c = me.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local d = if root and me:GetAttribute("Test") then (root.Position - at).Magnitude else math.huge
		if not shown and d < 175 then
			shown, kind = true, nil
			local made = {}
			for _, r in W.rows do
				local row = { id = r.id, z = r.z, live = {}, frames = {} }
				for _, q in { { W.x.now }, { W.x.new, r.id } } do
					local m = make(body, r.id, q[1], r.z, q[2])
					m:AddTag("Rig")
					table.insert(row.live, { m = m, x = q[1], style = q[2], high = high(m) })
				end
				task.wait()
				for i = 1, W.frames do
					row.frames[i] = make(body, r.id, W.x.first - (i - 1) * W.x.apart, r.z, r.id)
					task.wait()
				end
				table.insert(made, row)
			end
			folk = made
		elseif shown and d > 215 then
			shown = false
			clear()
		end
		local want = place:GetAttribute("Moves") or "Run"
		if shown and want ~= kind then
			kind = want
			local ok, err = pcall(set, want)
			if not ok then
				warn("[Belltide] the movement rows could not be shown:", err)
			end
		end
	end
end
return M
