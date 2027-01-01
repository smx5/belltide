-- Ground cover: tall grass, ferns and loose stones that only exist near the eye.
-- Every cell of a fixed grid always grows the same thing, so nothing moves when you walk back to it.
local RS = game:GetService("ReplicatedStorage")
local P = RS:WaitForChild("Assets"):WaitForChild("Props")
local M = Enum.Material
local CELL, REACH = 6, 90
local N = math.ceil(REACH / CELL)
local Cover = {}
local bin = Instance.new("Folder")
bin.Name = "Cover"
bin.Parent = workspace
local GROWS = { [M.Grass] = 0.62, [M.LeafyGrass] = 0.72, [M.Salt] = 0.7, [M.Limestone] = 0.3, [M.Ground] = 0.16, [M.Mud] = 0.3 }
local pool, live, todo = {}, {}, {}
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
local at, world, shift
local none = false
local function key(i, k)
	return i * 100003 + k
end
local lean = {} -- tufts somebody has just brushed against: where they stand, how far they lean, how fast that changes
function Cover.brush(dt, pos, v)
	if not at then
		return
	end
	local ci, ck = pos.X // CELL, pos.Z // CELL
	for i = -1, 1 do
		for k = -1, 1 do
			local p = live[key(ci + i, ck + k)]
			if p and p.Name ~= "Rubble" and not lean[p] and v.Magnitude > 3 then
				local d = p.Position - pos
				if d.X * d.X + d.Z * d.Z < 9 and math.abs(d.Y) < 6 then
					lean[p] = { cf = p.CFrame, a = Vector3.zero, v = Vector3.zero, t = 0 }
				end
			end
		end
	end
	for p, l in lean do
		local d = l.cf.Position - pos
		d = Vector3.new(d.X, 0, d.Z)
		local near = math.clamp(1.3 - d.Magnitude / 2.6, 0, 1)
		local want = if near > 0 and d.Magnitude > 0.05 then (d.Unit * 0.55 + Vector3.new(v.X, 0, v.Z) * 0.022) * near else Vector3.zero
		l.t = if near > 0 then 0 else l.t + dt
		l.v += ((want - l.a) * 90 - l.v * 7) * math.min(dt, 0.033) -- a beat behind the body, then it swings back
		l.a += l.v * math.min(dt, 0.033)
		if l.t > 1.4 or p.Position.Y < -500 then
			if p.Position.Y > -500 then
				p.CFrame = l.cf
			end
			lean[p] = nil
		else
			local foot = l.cf * CFrame.new(0, -p.Size.Y / 2, 0)
			p.CFrame = CFrame.new(foot.Position) * CFrame.Angles(l.a.Z, 0, -l.a.X) * foot.Rotation * CFrame.new(0, p.Size.Y / 2, 0)
		end
	end
end
function Cover.share(k) -- how much of it to grow: 1 all, 0 none
	none = k <= 0
	N = math.max(1, math.ceil(REACH * k / CELL))
	Cover.step(Vector3.zero, false)
end
local function give(p)
	if p then
		p.CFrame = CFrame.new(0, -900, 0)
		table.insert(pool[p.Name], p)
	end
end
local function take(name)
	pool[name] = pool[name] or {}
	local p = table.remove(pool[name])
	if not p then
		p = P[name]:Clone()
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = bin
	end
	return p
end
local function grow(i, k)
	local r = Random.new(key(i, k))
	local x, z = (i + r:NextNumber()) * CELL, (k + r:NextNumber()) * CELL
	local h = workspace:Raycast(Vector3.new(x, at.Y + 60, z), Vector3.new(0, -150, 0), ray)
	if not h or h.Instance ~= workspace.Terrain or h.Normal.Y < 0.78 then
		return false
	end
	local lush = GROWS[h.Material]
	if not lush or r:NextNumber() > lush + math.noise(x / 46, z / 46, 4.2) * 0.9 then
		return false
	end
	local roll, s = r:NextNumber(), r:NextNumber(0.75, 1.35)
	local name = if roll < 0.06 then "Rubble" elseif h.Material == M.Mud or roll < 0.3 then "TuftB" elseif roll < 0.42 and h.Material ~= M.Salt then "Fern" else "TuftA"
	local p = take(name)
	local base = P[name]
	local soil = workspace.Terrain:GetMaterialColor(h.Material)
	if name == "Rubble" then
		p.Size, p.Color = Vector3.new(5, 1.5, 4.4) * s, workspace.Terrain:GetMaterialColor(M.Rock):Lerp(Color3.new(0.5, 0.49, 0.46), 0.4)
	else
		p.Size = base.Size * s
		p.Color = soil:Lerp(if name == "Fern" then Color3.fromRGB(70, 84, 54) else Color3.fromRGB(176, 146, 88), if name == "Fern" then 0.4 else r:NextNumber(0.25, 0.6))
	end
	p.CFrame = CFrame.new(h.Position) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0) * CFrame.new(0, p.Size.Y / 2 - 0.12, 0)
	return p
end
function Cover.step(pos, on)
	if not on or none then
		if at then
			at = nil
			for q, p in live do
				give(p or nil)
			end
			table.clear(live) table.clear(todo)
		end
		return
	end
	local now = workspace:FindFirstChild("RunState") or RS:FindFirstChild("RunState")
	local id = now and now:GetAttribute("Shift")
	if id ~= shift then -- a new dream has other ground
		shift = id
		task.delay(6, function() Cover.step(pos, false) end)
	end
	if not at or (Vector3.new(at.X, 0, at.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude > CELL or math.abs(at.Y - pos.Y) > 30 then
		at = pos
		world = workspace:FindFirstChild("World")
		ray.FilterDescendantsInstances = { workspace.Terrain, world }
		local ci, ck = pos.X // CELL, pos.Z // CELL
		local want = {}
		table.clear(todo)
		for i = -N, N do
			for k = -N, N do
				local d = i * i + k * k
				if d <= N * N then
					local q = key(ci + i, ck + k)
					want[q] = true
					if live[q] == nil then
						table.insert(todo, { ci + i, ck + k, d, q })
					end
				end
			end
		end
		for q, p in live do
			if not want[q] then
				give(p or nil)
				live[q] = nil
			end
		end
		table.sort(todo, function(a, b) return a[3] > b[3] end)
	end
	for _ = 1, math.min(#todo, 26) do
		local c = table.remove(todo)
		live[c[4]] = grow(c[1], c[2])
	end
end
return Cover
