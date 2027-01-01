-- If you can reach the edge you can climb it: jump, catch the ledge, pull up. One kick off the wall per jump reaches a
-- little higher. Bare cliffs cannot be climbed at all, except where a gravestone is set into them: that is the way up.
local CS = game:GetService("CollectionService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local D = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Data"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local Rigs = require(script.Parent:WaitForChild("Rigs"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local me = Players.LocalPlayer
local V3 = Vector3.new
local GRIP, UP, SIDE = 2.9, 23, 13
local NOT = { Forest = true, Fences = true, Water = true, Arena = true, OuterSea = true, SeaTop = true, Updrafts = true }
local M = { on = false, grip = GRIP, vault = 0, others = {} }
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
local n, burst, cool, airAt, beat, hand, want, slip = Vector3.zero, 0, 0, 0, 0, 1, 0, false
local out, used = Vector3.zero, {}
local KICK, BESIDE, ABOVE = 58, 10, 44 -- the speed of a kick up the wall; how far a gravestone reaches, sideways and up or down
local pressed, asked, kicked = 0, 0, false -- the last fresh press of jump, the last request at all, and whether this jump has had its kick

UIS.JumpRequest:Connect(function()
	want = os.clock()
	if want - asked > 0.1 then -- a held button asks again every frame. Only a new press counts
		pressed = want
	end
	asked = want
end)

local function wall(from, dir, len)
	ray.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("World"), workspace:FindFirstChild("Proving") }
	local r = workspace:Raycast(from, dir * len, ray)
	if not r or math.abs(r.Normal.Y) > 0.6 then
		return nil
	end
	local top = r.Instance
	while top.Parent and top.Parent ~= workspace:FindFirstChild("World") and top.Parent ~= workspace:FindFirstChild("Proving") and top ~= workspace.Terrain do
		top = top.Parent
	end
	if NOT[top.Name] or not r.Instance.CanCollide then
		return nil
	end
	return r
end
local function flat(v)
	return V3(v.X, 0, v.Z)
end
-- is there a gravestone in this stretch of cliff?
local function marked(at)
	for _, g in CS:GetTagged("Gravestone") do
		local d = g.Position - at
		if math.abs(d.Y) < ABOVE and d.X * d.X + d.Z * d.Z < BESIDE * BESIDE then
			return true
		end
	end
	return false
end
-- a wall to hold on to, in front of somebody pushing towards `to`. One ray is a coin toss against rough stone, a thin
-- pillar or a slanted approach, so hands feel around: across, and at the height of the chest, the head and the hips
local ANGLES, HEIGHTS = { 0, 0.42, -0.42, 0.85, -0.85 }, { 0.4, 1.8, -0.9, 3 }
local function feel(root, to, len)
	local best, bs = nil, math.huge
	for i, a in ANGLES do
		local d = if a == 0 then to else CFrame.fromAxisAngle(Vector3.yAxis, a):VectorToWorldSpace(to)
		for j, h in HEIGHTS do
			if i <= 3 or j == 1 then
				local r = wall(root.Position + V3(0, h, 0), d, len)
				if r then
					local face = flat(r.Normal).Unit
					local into = -face:Dot(to)
					local s = r.Distance + (if j == 4 then 0.6 else 0) + (1 - into)
					if into > 0.24 and s < bs then
						best, bs = r, s
					end
				end
			end
		end
		if best and i ~= 2 then
			break
		end
	end
	return best
end
-- the flat ground just past the lip, if there is any within reach
local function lip(root, face, lo, hi, near)
	ray.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("World"), workspace:FindFirstChild("Proving") }
	for _, d in if near then { near, 2.6, 3.6 } else { 2.6, 3.6, 1.7 } do
		local r = workspace:Raycast(root.Position - face * d + V3(0, hi + 1, 0), V3(0, lo - hi - 1, 0), ray)
		if r and r.Normal.Y > 0.6 and r.Instance.CanCollide then
			local room = workspace:Raycast(r.Position + V3(0, 0.3, 0), V3(0, 4.6, 0), ray)
			if not room then
				return r.Position
			end
		end
	end
	return nil
end
local HANG, PULL, OVER = 0.13, 0.4, 0.58
local function grab(root, face, top, hip, send)
	local char, t = root.Parent, os.clock()
	if M.on then
		M.on = false
		send("climb", false)
	end
	M.ledge = { t = t, from = root.Position, top = top, n = face, hip = hip }
	n, cool, burst = face, t + 0.9, 0
	Hud.did("Climb")
	Rigs.play(char, "Mantle", 1, 0, 0.05)
	Audio.play("step", root, 0.7, 1.1)
	Vfx.debris(V3(root.Position.X, top.Y, root.Position.Z) - face * 1.2, 2, 3)
end
local function haul(dt, root, align)
	local l = M.ledge
	local k = os.clock() - l.t + dt
	local hang = V3(l.from.X, l.top.Y - 2.5, l.from.Z)
	local up = V3(l.from.X, l.top.Y + l.hip * 0.75, l.from.Z)
	local on = V3(l.top.X, l.top.Y + l.hip + 0.1, l.top.Z)
	local function ease(x)
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	local at
	if l.from.Y > hang.Y then
		hang = l.from
	end
	if k < HANG then
		at = l.from:Lerp(hang, ease(k / HANG))
	elseif k < PULL then
		at = hang:Lerp(up, ease((k - HANG) / (PULL - HANG)))
	else
		at = up:Lerp(on, ease((k - PULL) / (OVER - PULL)))
	end
	local v = (at - root.Position) / math.max(dt, 1 / 120)
	if v.Magnitude > 60 then
		v = v.Unit * 60
	end
	root.AssemblyLinearVelocity = v
	align.Responsiveness = 60
	align.CFrame = CFrame.lookAlong(Vector3.zero, -l.n)
	if k >= OVER or (root.Position - at).Magnitude > 7 then
		M.ledge = nil
		root.AssemblyLinearVelocity = -l.n * 14
		return -l.n * 14
	end
	return V3(v.X, 0, v.Z)
end
function M.stop(char, send)
	if M.on then
		M.on = false
		send("climb", false)
		Rigs.stop(char, 0.15)
	end
end

-- every physics step. Returns the flat velocity while on the wall, or nil when the legs are in charge
local function climb(dt, root, hum, align, move, free, send)
	local t, char = os.clock(), root.Parent
	local ground = hum.FloorMaterial ~= Enum.Material.Air
	if ground and not M.on then
		airAt, M.grip, slip, kicked = t, math.min(GRIP, M.grip + dt * 8), false, false
		table.clear(used)
	end
	if not free then
		M.stop(char, send)
		M.vault, M.ledge = 0, nil
		return nil
	end
	if M.ledge then
		return haul(dt, root, align)
	end
	if t < M.vault then -- rolling over the lip
		local k = 1 - (M.vault - t) / 0.36
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = V3(v.X, if k < 0.55 then 31 else math.min(v.Y, 4), v.Z)
		return -n * (if k < 0.4 then 5 else 24)
	end
	if t < burst and not M.on then -- kicked off the wall
		return out
	end
	if not M.on then
		local vy = root.AssemblyLinearVelocity.Y
		if ground or t - airAt < 0.06 or t < cool or M.grip <= 0 or move.Magnitude < 0.2 or vy > 40 then
			return nil
		end
		local to = move.Unit
		local go = flat(root.AssemblyLinearVelocity)
		local r = feel(root, to, 3.1 + math.max(0, go:Dot(to)) * dt * 1.5) -- fast feet cover ground between two looks
		if not r then
			-- the chest has cleared the stone but the feet will not: hands still find the edge
			local top = vy < 4 and lip(root, -to, -1.5, 0.6, 1.8)
			if top and wall(V3(root.Position.X, top.Y - 0.5, root.Position.Z), to, 3.4) then
				n = -to
				grab(root, n, top, hum.HipHeight + root.Size.Y / 2, send)
				return Vector3.zero
			end
			return nil
		end
		n = flat(r.Normal).Unit
		local top = lip(root, n, -1.2, 4.4, math.max(1, (root.Position - r.Position):Dot(n) + 0.8))
		if top then -- the edge is in reach: catch it
			grab(root, n, top, hum.HipHeight + root.Size.Y / 2, send)
			return Vector3.zero
		end
		if not marked(root.Position) then -- bare rock gives no hold: one kick upwards, and then only an edge will do
			if not kicked and pressed > airAt + 0.1 and t - pressed < 0.2 then
				kicked, want, cool = true, 0, t + 0.1
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = V3(v.X, KICK, v.Z)
				Rigs.play(char, "WallLeap", 1.2, 0, 0.05)
				Audio.play("swing", root, 0.8, 0.8)
				Vfx.debris(r.Position, 3, 4)
			end
			return nil
		end
		M.spot = r.Position
		M.on, beat, want, burst = true, 0, 0, 0
		send("climb", true)
		Hud.did("Climb")
		Audio.play("step", root, 0.8, 1)
		Vfx.debris(r.Position, 2, 3)
	end

	-- hold on to whatever is in front
	local r = wall(root.Position, -n, 6) or wall(root.Position - V3(0, 1.8, 0), -n, 6)
	local face
	if r then
		face = flat(r.Normal).Unit
		if face:Dot(n) < 0.94 and not wall(root.Position, -face, 6) then -- on a corner: straight in from here there is stone, square to its face there is none
			face = n
		end
	elseif M.spot and math.abs(M.spot.Y - root.Position.Y) < 3 then
		local d = flat(M.spot - root.Position)
		r = if d.Magnitude > 0.05 then wall(root.Position, d.Unit, 6) else nil
		face = if r then -d.Unit else nil
	end
	if r then
		M.spot = r.Position
	end
	if not r or r.Position.Y < root.Position.Y - 1 then -- nothing left: over the edge
		local top = lip(root, n, -4, 4)
		if top then
			grab(root, n, top, hum.HipHeight + root.Size.Y / 2, send)
			return Vector3.zero
		end
	end
	if not r then
		M.on = false
		send("climb", false)
		M.vault, cool = t + 0.36, t + 0.5
		Rigs.play(char, "Vault", 1, 0, 0.05)
		return -n * 5
	end
	if not marked(root.Position) then -- strayed too far from the stones
		M.stop(char, send)
		cool = t + 0.6
		return nil
	end
	n = (n + (face - n) * math.min(1, dt * 14)).Unit
	local side = n:Cross(Vector3.yAxis)
	local into = move:Dot(-n)
	if ground and t - airAt > 0.4 and into < 0.5 then
		M.stop(char, send)
		return nil
	end
	for _, g in CS:GetTagged("Gravestone") do -- a gravestone in the wall: a new breath, and a throw
		if not used[g] and (g.Position - root.Position).Magnitude < 6.5 then
			used[g] = true
			M.grip, burst, slip = GRIP, t + 0.45, false
			Vfx.ring(g.Position, 1, 9, 0.5, D.Colors.sea, 3)
			Vfx.emit("glow", g.Position, 14, D.Colors.sea, 1.2)
			Audio.play("bell", root, 1.5, 0.6)
		end
	end
	if t - want < 0.12 and t > cool then
		want = 0
		cool = t + 0.42
		Audio.play("swing", root, 0.8, 0.8)
		Vfx.debris(r.Position, 3, 4)
		if into < -0.35 then -- away from the wall
			M.stop(char, send)
			out, burst = n * 27, t + 0.32
			root.AssemblyLinearVelocity = V3(0, 48, 0)
			Rigs.play(char, "WallLeap", 1, 0, 0.05)
			return out
		end
		if M.grip > 0 then
			burst = t + 0.3
			M.grip -= 0.3
			Rigs.play(char, "WallLeap", 1.2, 0, 0.05)
			beat = t + 0.28
		end
	end
	M.grip -= dt
	local up
	if M.grip <= 0 then
		up = -15
		if not slip then
			slip = true
			Audio.play("rock", root, 1.2, 0.7)
		end
	elseif t < burst then
		up = 47
	else
		up = UP * math.clamp(0.25 + into, -0.6, 1)
	end
	if t > beat then -- hand over hand
		beat, hand = t + 0.23, -hand
		Rigs.play(char, if hand > 0 then "ClimbR" else "ClimbL", 1, 0, 0.08)
		Audio.play("step", root, 1.15 + 0.1 * hand, 0.5)
		if slip or hand > 0 then
			Vfx.debris(r.Position - V3(0, 2, 0), 1.4, if slip then 4 else 1)
		end
	end
	align.Responsiveness = 60
	align.CFrame = CFrame.lookAlong(Vector3.zero, -n)
	local gap = (root.Position - r.Position):Dot(n)
	for h = 1.5, 5.5, 2 do -- stone that juts out above: swing out around it before going on up
		local o = wall(root.Position + n * 6 + V3(0, h, 0), -n, 6 + gap)
		if o then
			gap = math.min(gap, (root.Position - o.Position):Dot(n))
		end
	end
	if gap < 0.7 and up > 0 then
		up = math.min(up, 5)
	end
	local v = side * (move:Dot(side) * SIDE) - n * math.clamp((gap - 1.5) * 9, -26, 10)
	root.AssemblyLinearVelocity = V3(v.X, up, v.Z)
	return v
end

-- both hands are needed on a wall, so the weapon is put away until the climb is over
local stowed
local function stow(char, away)
	local w = char:FindFirstChild("Weapon")
	if w and stowed ~= (if away then w else nil) then
		stowed = if away then w else nil
		for _, p in w:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if away then 1 else 0
			end
		end
	end
end
function M.step(dt, root, hum, align, move, free, send)
	local v = climb(dt, root, hum, align, move, free, send)
	stow(root.Parent, M.on or M.ledge ~= nil)
	return v
end

function M.other(char, on) -- somebody else on a wall
	if not char or char == me.Character then
		return
	end
	M.others[char] = on or nil
	if on then
		local h = 1
		while M.others[char] and char.Parent do
			h = -h
			Rigs.play(char, if h > 0 then "ClimbR" else "ClimbL", 1, 0, 0.08)
			task.wait(0.23)
		end
		M.others[char] = nil
	else
		Rigs.play(char, "Vault", 1, 0, 0.05)
	end
end
return M
