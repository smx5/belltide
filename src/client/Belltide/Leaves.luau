-- Leaves in the air: falling from a tree, closing round somebody, flying apart.
local RunService = game:GetService("RunService")
local leaf = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):WaitForChild("Leaf")
local V3, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = {}
local COLORS = { rgb(222, 158, 62), rgb(204, 132, 42), rgb(232, 180, 88), rgb(176, 104, 36) }
local rng = Random.new()
local bin = Instance.new("Folder")
bin.Name, bin.Parent = "Leaves", workspace

local function leaves(n, size)
	local t = table.create(n)
	for i = 1, n do
		local p = leaf:Clone()
		p.Size *= size * rng:NextNumber(0.7, 1.3)
		p.Color, p.Material = COLORS[i % #COLORS + 1], Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = bin
		t[i] = p
	end
	return t
end
local function tumble(i, t)
	return CFrame.Angles(t * 2.3 + i, t * 1.7 + i * 2.1, t * 1.1 + i)
end
-- moves n leaves with place(i, t) for secs seconds, then they are gone
local function fly(n, size, secs, place)
	local parts, cfs, t0 = leaves(n, size), table.create(n), os.clock()
	local c
	c = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		if t > secs then
			c:Disconnect()
			for _, p in parts do
				p:Destroy()
			end
			return
		end
		for i = 1, n do
			cfs[i] = CF(place(i, t)) * tumble(i, t)
		end
		workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function M.close(at, secs) -- from the ground all round, in and up, until nothing else can be seen
	local from, high, late = {}, {}, {}
	for i = 1, 260 do
		from[i], high[i], late[i] = rng:NextNumber(12, 30), rng:NextNumber(-2.6, 9), rng:NextNumber(0, 0.4)
	end
	fly(260, 0.95, secs, function(i, t)
		local k = math.clamp((t / secs - late[i]) / (1 - late[i]), 0, 1)
		local e = k * k * (3 - 2 * k)
		local r, a = from[i] + (2.6 + i % 5 - from[i]) * e, i * 2.4 + e * 8 + t * 0.5
		return at + V3(math.cos(a) * r, high[i] + (i / 260 * 11 - 3 - high[i]) * e + math.sin(t * 3 + i) * 0.4, math.sin(a) * r)
	end)
end
function M.apart(at, secs)
	local out = {}
	for i = 1, 120 do
		out[i] = V3(math.cos(i * 2.4), rng:NextNumber(-0.05, 0.7), math.sin(i * 2.4)) * rng:NextNumber(18, 60)
	end
	fly(120, 0.9, secs, function(i, t)
		local k = 1 - (1 - t / secs) ^ 2
		return at + out[i].Unit * 3 + out[i] * k - V3(0, 9 * (t / secs) ^ 2, 0)
	end)
end
function M.fall(foot, radius, height, n) -- from a tree, for as long as somebody is near enough to see it
	local parts, cfs, x, z, speed = leaves(n, 0.75), table.create(n), {}, {}, {}
	for i = 1, n do
		local a, r = rng:NextNumber(0, 6.28), radius * math.sqrt(rng:NextNumber())
		x[i], z[i], speed[i] = math.cos(a) * r, math.sin(a) * r, rng:NextNumber(2, 3.6)
	end
	RunService.PreRender:Connect(function()
		if (workspace.CurrentCamera.CFrame.Position - foot).Magnitude > 260 then
			return
		end
		local t = os.clock()
		for i = 1, n do
			local y = height - (t * speed[i] + i * 7.3) % height
			cfs[i] = CF(foot + V3(x[i] + math.sin(t * 0.9 + i) * 2.2, y, z[i] + math.cos(t * 0.7 + i) * 2.2)) * tumble(i, t * 0.7)
		end
		workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end
return M
