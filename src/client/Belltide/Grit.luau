-- Small things with weight: sparks off steel, drops out of a body. They fly, fall and meet the floor.
local RunService = game:GetService("RunService")
local Grit = {}
local MAX = 90
local V3 = Vector3.new
local pool, free, live = {}, {}, {}
local bin = Instance.new("Folder")
bin.Name = "Grit"
bin.Parent = workspace
local AWAY = CFrame.new(0, -4000, 0)
local function get()
	local p = table.remove(free)
	if not p then
		if #pool >= MAX then
			return nil
		end
		p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.TopSurface, p.BottomSurface = 0, 0
		p.Parent = bin
		table.insert(pool, p)
	end
	return p
end
-- kind: "spark" or "drop". dir: the way the cut went. wide: how far they fan out. floor: height of the ground there
function Grit.throw(kind, pos, dir, n, speed, wide, floor, color)
	for _ = 1, n do
		local p = get()
		if not p then
			return
		end
		local r = V3(math.random() - 0.5, math.random() - 0.3, math.random() - 0.5) * 2 * wide
		local v = (dir + r).Unit * speed * (0.35 + math.random() * 0.8)
		local spark = kind == "spark"
		p.Material = if spark then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Color = if spark then Color3.fromRGB(255, 186 - math.random(0, 50), 84) else color
		p.Transparency = 0
		table.insert(live, { p = p, at = pos, v = v, t = 0, life = if spark then 0.28 + math.random() * 0.42 else 0.9, spark = spark, floor = floor, fat = if spark then 0.045 + math.random() * 0.04 else 0.1 + math.random() * 0.12 })
	end
end
RunService.PostSimulation:Connect(function(dt)
	local i = 1
	while i <= #live do
		local g = live[i]
		g.t += dt
		g.v = g.v * (1 - (if g.spark then 2.2 else 0.8) * dt) - V3(0, (if g.spark then 85 else 110) * dt, 0)
		g.at += g.v * dt
		local done = g.t > g.life
		if g.at.Y < g.floor + 0.05 and g.v.Y < 0 then
			if g.spark and g.v.Y < -7 then
				g.at = V3(g.at.X, g.floor + 0.06, g.at.Z)
				g.v = V3(g.v.X * 0.55 + math.random() * 5 - 2.5, -g.v.Y * 0.38, g.v.Z * 0.55 + math.random() * 5 - 2.5)
			else
				done = true
			end
		end
		if done then
			g.p.CFrame = AWAY
			table.insert(free, g.p)
			live[i] = live[#live]
			live[#live] = nil
		else
			local s = g.v.Magnitude
			local f = 1 - g.t / g.life
			local fat = g.fat * (if g.spark then 0.4 + 0.6 * f else 1)
			g.p.Size = V3(fat, fat, math.clamp(s * (if g.spark then 0.022 else 0.012), fat, 1.3))
			g.p.CFrame = if s > 0.1 then CFrame.lookAlong(g.at, g.v / s, if math.abs(g.v.Y / s) > 0.98 then Vector3.xAxis else Vector3.yAxis) else CFrame.new(g.at)
			if g.spark and f < 0.45 then
				g.p.Color = Color3.fromRGB(214, 70, 24) -- cooling
			end
			i += 1
		end
	end
end)
return Grit
