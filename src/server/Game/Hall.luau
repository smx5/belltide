-- The Hall of Oaths: people to talk to, straw to hit, and where everyone waits between runs.
local RS = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local O = D.Hall.origin
local inHub = D.Hub.walk and game:GetService("RunService"):IsStudio() and game:GetService("ServerStorage"):FindFirstChild("HubRooms") ~= nil
local Hall = {}
Ctx.Hall = Hall

local function station(id, pos, label, info, from)
	local p = Instance.new("Part")
	p.Name = id
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Size, p.Position = Vector3.new(1, 1, 1), (if D.Stations[id] and D.Stations[id].test then D.Test else from or O) + pos
	p:SetAttribute("Kind", "hall")
	p:SetAttribute("Label", label)
	p:SetAttribute("Info", info)
	p:SetAttribute("Talk", id)
	p.Parent = Hall.folder
	p:AddTag("Interact")
	return p
end

local function person(id, d, at, yaw, parent)
	local src = if d.hero then RS.Assets.Heroes[d.hero] else RS.Assets.Folk[d.look]
	local m = src:Clone()
	m.Name = id
	local held = m:FindFirstChild("MenuWeapon")
	if held then
		held:Destroy()
	end
	if d.tint then -- the same few outfits, dyed
		Ctx.dye(m, d.tint, 0.5)
	end
	local hum, root = m.Humanoid, m.HumanoidRootPart
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.EvaluateStateMachine = false
	root.Anchored = true
	m:PivotTo(CFrame.new(at + Vector3.new(0, hum.HipHeight + root.Size.Y / 2, 0)) * CFrame.Angles(0, math.rad(yaw), 0))
	local w = if d.hero then D.Heroes[d.hero].weapon else d.weapon
	if w then
		Ctx.equip(m, w, 1)
	end
	m:SetAttribute("Rigged", true)
	m:SetAttribute("Folk", id)
	m.Parent = parent
	m:AddTag("Rig")
	return root
end

function Hall.start()
	require(game:GetService("ServerStorage").HallGen).renew(workspace:WaitForChild("Hall"))
	local f = Instance.new("Folder")
	f.Name = "Folk"
	f.Parent = workspace:WaitForChild("Hall")
	Hall.folder = f
	for id, d in D.Folk do
		if inHub and D.Hub.folk[id] then
			continue
		end
		local root = person(id, d, O + d.pos, d.yaw, f)
		station(id, d.pos + root.CFrame.LookVector * 1.5 + Vector3.new(0, 3, 0), "Speak with " .. d.name, d.title)
	end
	if inHub then
		game:GetService("ServerStorage").HubRooms.Parent = workspace
	end
	for id, s in D.Stations do
		local places = inHub and D.Hub.stations[id]
		for _, pos in places or {} do
			station(id, pos, s.label, s.info, D.Hub.origin)
		end
		if not places and not s.hub then
			station(id, s.pos, s.label, s.info)
		end
	end
	-- the garden: old beds become stone benches with their lanterns, all but one
	local beds = workspace.Hall.Beds
	local keep = beds[tostring(D.Sleepers[1].bed)].Position
	for _, b in beds:GetChildren() do
		if (b.Position - keep).Magnitude < 9 or b.Name == "Lamp" or b.Name == "Lantern" then
			continue
		elseif b.Name == "Step" then
			b.Size = Vector3.new(7, 2.6, 2.6)
			b.CFrame *= CFrame.new(0, 0.5, 1)
		else
			b:Destroy()
		end
	end
	-- the bell-ringer. Each player sees their own: asleep until that player has rung the Great Bell often enough
	for i, q in D.Sleepers do
		local bed = beds[tostring(q.bed)]
		local m = RS.Assets.Folk[q.look]:Clone()
		m.Name = q.id
		Ctx.dye(m, q.tint, 0.55)
		local hum, root = m.Humanoid, m.HumanoidRootPart
		hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.EvaluateStateMachine = false
		root.Anchored = true
		m:SetAttribute("High", hum.HipHeight + root.Size.Y / 2)
		m:PivotTo(bed.CFrame * CFrame.new(0, 1.9 + m:GetAttribute("High"), 0))
		m:SetAttribute("Rigged", true)
		m:SetAttribute("Folk", q.id)
		m:SetAttribute("Sleeper", i)
		m.Parent = f
		m:AddTag("Rig")
		station(q.id, bed.Position + bed.CFrame.LookVector * 6 + Vector3.new(0, 3, 0) - O, "Look at the sleeper", "")
	end
	for _, q in if inHub then {} else D.Hall.dummies do
		local e = Ctx.Foes_.spawn("Dummy", O + Vector3.new(q[1], 0, q[2]), { yaw = math.rad(q[3]) })
		e.root.Anchored = true
	end
	for _, place in if inHub then { workspace.Hall, workspace:FindFirstChild("Showcase") } else {} do -- it stands on the horizon of the new hub
		for _, d in place:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.Transparency = 1
			elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Beam") then
				d.Enabled = false
			end
		end
	end
	for id, q in if inHub then D.Hub.folk else {} do
		local d = D.Folk[id]
		local root = person(id, d, D.Hub.origin + q.pos, q.yaw, f)
		station(id, q.pos + root.CFrame.LookVector * 1.5 + Vector3.new(0, 3, 0), "Speak with " .. d.name, d.title, D.Hub.origin)
	end
end

function Hall.inYard(p)
	return p.root ~= nil and p.root.Position.Z > O.Z + D.Hall.yardZ
end

function Hall.home()
	if inHub then
		return CFrame.lookAt(D.Hub.origin + Vector3.new(13, 0.4, 36), D.Hub.origin + Vector3.new(-3, 0.4, -30))
	end
	return CFrame.new(O + D.Hall.spawn)
end

-- the i-th of n comes to the tree, if they are not there yet. Gives where they stand, and whether they were far
function Hall.gather(p, i, n)
	if not inHub or not p.root then
		return nil
	end
	local tree, here = D.Hub.origin + D.Hub.tree, p.root.Position
	local far = (here - tree).Magnitude > 50
	if far then
		local a = math.rad((i - (n + 1) / 2) * 16)
		here = tree + Vector3.new(math.sin(a) * 31, 3.5, math.cos(a) * 31)
	end
	local at = CFrame.lookAt(here, Vector3.new(tree.X, here.Y, tree.Z))
	if far then
		p.grace = Ctx.now() + 3
		task.delay(0.45, function()
			if p.root then
				p.char:PivotTo(at)
				p.safePos = at.Position
			end
		end)
	end
	return at, far
end

function Hall.arrive(p)
	if not p.plr.Parent then
		return
	end
	local cf = CFrame.new(O + D.Hall.spawn + Vector3.new(math.random(-7, 7), 0, math.random(-3, 3)))
	if not p.seenGate then -- the first time, you come in through the gate and see all of it
		p.seenGate = true
		cf = CFrame.new(O + Vector3.new(math.random(-20, 20) / 10, 0.4, 91 + math.random(-2, 2)))
	end
	if inHub then
		cf = Hall.home()
	end
	local woke = if inHub then nil else p.woke -- the beds are only in the old Hall
	p.woke = nil
	if woke then -- beside the tree, looking at whoever has just opened their eyes
		local at = O + Vector3.new(0, 0.6, -74)
		local bed = workspace.Hall.Beds[tostring(D.Sleepers[woke].bed)].Position
		cf = CFrame.lookAt(at, Vector3.new(bed.X, at.Y, bed.Z))
	end
	Ctx.Hero.spawn(p, cf, true)
	if p.hall then
		Ctx.fxTo(p.plr, "arrive", cf)
		if woke then
			Ctx.fxTo(p.plr, "woken", woke)
		end
	end
end

return Hall
