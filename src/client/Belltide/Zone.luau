-- What the test zone shows: the weapons turning over their plates and the foes asleep in their bays. They are only pictures,
-- made here on each player's own screen, and only what is close by exists at all.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local Z = require(RS.Shared:WaitForChild("ZoneMap"))
local Equip = require(RS.Shared:WaitForChild("Equip"))
local Zone = { shown = 0 }

local folder = Instance.new("Folder")
folder.Name = "ZoneShow"
folder.Parent = workspace

local function still(m)
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") then
			b.CanCollide, b.CanTouch, b.CanQuery, b.Massless = false, false, false, true
		end
	end
end
-- a body that stands there and breathes
local function body(src, name, scale, cf, o)
	local m = src:Clone()
	m.Name = name
	local held = m:FindFirstChild("MenuWeapon")
	if held then
		held:Destroy()
	end
	local hum, root = m:FindFirstChildWhichIsA("Humanoid"), m:FindFirstChild("HumanoidRootPart")
	m:ScaleTo(scale)
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.EvaluateStateMachine = false
	root.Anchored = true
	if o.weapon then
		Equip.equip(m, o.weapon, scale)
	end
	if o.stance then
		m:SetAttribute("Stance", o.stance)
	end
	if o.tone then
		Equip.dye(m, o.tone, 0.45)
	end
	if o.glow then
		local h = Instance.new("Highlight")
		h.FillColor, h.FillTransparency, h.OutlineColor, h.DepthMode = o.glow, 0.45, o.glow, Enum.HighlightDepthMode.Occluded
		h.Parent = m
	end
	still(m)
	m:SetAttribute("Rigged", true)
	m:PivotTo(CFrame.new(D.Test) * cf * CFrame.new(0, hum.HipHeight + root.Size.Y / 2 + 0.1, 0))
	m.Parent = folder
	m:AddTag("Rig")
	return m
end
-- a weapon on its own, as long as a man is tall and more
local function arm(q)
	local src = RS.Assets.Weapons:FindFirstChild(q.id)
	if not src then
		return nil
	end
	local m = Instance.new("Model")
	m.Name = q.id
	local twin = D.Weapons[q.id].twin
	for i = 1, if twin then 2 else 1 do
		local c = src:Clone()
		for _, b in c:GetDescendants() do
			if b:IsA("BasePart") then
				b.Anchored = true
			end
		end
		c.Anchored = true
		c.Parent = m
		if twin then -- a pair hangs crossed
			local g = Instance.new("Model")
			c.Parent = g
			g:PivotTo(CFrame.new((i - 1.5) * 1.6, 0, (i - 1.5) * 0.4) * CFrame.Angles(0, if i == 1 then 0 else math.pi, math.rad(if i == 1 then -16 else 16)))
			g.Parent = m
		end
	end
	still(m)
	local cf, size = m:GetBoundingBox()
	m:ScaleTo(7.6 / math.max(size.X, size.Y, size.Z))
	cf, size = m:GetBoundingBox()
	m.WorldPivot = CFrame.new(cf.Position)
	m.Parent = folder
	return m
end

-- everything there is to show: where, from how far, and how to make it
local list = {}
local spin = {}
for i, q in Z.weapons do
	table.insert(list, { at = D.Test + q.at, far = 125, make = function()
		local m = arm(q)
		if m then
			spin[m] = { at = D.Test + q.at + Vector3.new(0, 8.2, 0), off = i * 0.7 }
		end
		return m
	end })
end
local bays = table.clone(Z.foes)
table.insert(bays, Z.spar)
for i, b in bays do
	local def = D.Enemies[b.id]
	table.insert(list, { at = D.Test + b.cf.Position, far = if b.group == "boss" then 210 else 135, awake = "Awake" .. i, make = function()
		local src = RS.Assets.Rigs:FindFirstChild(def.outfit or b.id) or RS.Assets.Rigs:FindFirstChild("Husk")
		return body(src, def.name, def.scale, b.cf, def)
	end })
end
for _, q in Z.folk do
	table.insert(list, { at = D.Test + q.cf.Position, far = 140, make = function()
		local src = RS.Assets[q.from]:FindFirstChild(q.id)
		return src and body(src, q.name, 1, q.cf, { weapon = q.weapon })
	end })
end

local function clear(q)
	if q.m then
		spin[q.m] = nil
		q.m:Destroy()
		q.m = nil
	end
end
task.spawn(function()
	local turn = 0
	while true do
		task.wait(0.05)
		local c = me.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local here = root and me:GetAttribute("Test") and (root.Position - D.Test).Magnitude < 760
		turn += 1
		if not here then
			if turn % 20 == 0 then
				for _, q in list do
					clear(q)
				end
			end
			continue
		end
		local place = workspace:FindFirstChild("Proving")
		local best, bd = nil, math.huge -- one new thing each time, the nearest first, so walking in never stutters
		local n = 0
		for _, q in list do
			local d = (q.at - root.Position).Magnitude
			local gone = q.awake and place and place:GetAttribute(q.awake)
			if q.m and (d > q.far + 30 or gone) then
				clear(q)
			elseif not q.m and not gone and not q.none and d < q.far and d < bd then
				best, bd = q, d
			end
			n += if q.m then 1 else 0
		end
		Zone.shown = n
		if best then
			local ok, m = pcall(best.make)
			if ok and m then
				best.m = m
			else
				best.none = true -- say it once and go on
				warn("[Belltide] could not show something in the test zone:", m)
			end
		end
	end
end)
RunService.PreRender:Connect(function()
	local t = os.clock()
	for m, s in spin do
		m:PivotTo(CFrame.new(s.at + Vector3.new(0, math.sin(t * 1.1 + s.off) * 0.25, 0)) * CFrame.Angles(0, t * 0.6 + s.off, 0) * CFrame.Angles(0, 0, math.rad(14)))
	end
end)

task.spawn(function()
	require(script.Parent:WaitForChild("Walkers")).start(body, folder)
end)

-- what stepping on a plate feels like
function Zone.start(Fx, Hud, Audio)
	function Fx.plate(kind, name, more)
		if kind == "arm" then
			Hud.note(name .. ". " .. more)
			Audio.play("metal", nil, 1.1, 0.6)
		elseif kind == "wake" then
			Hud.note(name .. " wakes")
			Audio.play("bell2", nil, 0.8, 0.7)
		elseif kind == "moves" then
			Hud.note(name .. ". " .. more)
			Audio.play("shimmer", nil, 1.1, 0.5)
		elseif kind == "style" then
			Hud.note(if name then "You now move like " .. name:sub(1, 1) .. name:sub(2):lower() else "You move like yourself again")
			Audio.play("metal", nil, 1.1, 0.6)
		elseif kind == "rest" then
			Hud.note(name .. " goes back to sleep")
			Audio.play("shimmer", nil, 0.8, 0.5)
		else
			Audio.play("shimmer", nil, 1.3, 0.5)
		end
	end
end
return Zone
