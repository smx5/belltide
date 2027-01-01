-- The tall mirror in the vestry. Stand near it and it shows you. Open the wardrobe and you step up in front of it,
-- wearing whatever you point at, before a single mark is spent. Nothing here leaves this screen: the server only
-- ever hears about it when something is bought or put on.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local Rigs = require(script.Parent:WaitForChild("Rigs"))
local me = Players.LocalPlayer
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles

local F = { on = false, turn = 0, visit = 0 }
local GLASS, STEP = D.Hall.origin + V3(80.8, 0, 0), D.Hall.origin + V3(75.4, 1.1, 0)
local you, root, weapon -- the one on the step
local worn, slot, swingAt, hid = {}, nil, 0, {}

local function body()
	local c = me.Character
	return if c and c:FindFirstChild("HumanoidRootPart") then c else nil
end
-- a still copy: no scripts, nothing that collides, sounds or can be found by the rest of the game
local function copy(c)
	local was = c.Archivable
	c.Archivable = true
	local m = c:Clone()
	c.Archivable = was
	if not m then
		return nil
	end
	for _, x in m:GetDescendants() do
		if x:IsA("BasePart") then
			x.CanCollide, x.CanQuery, x.CanTouch, x.LocalTransparencyModifier = false, false, false, 0
		elseif x:IsA("Decal") then
			x.LocalTransparencyModifier = 0
		elseif x:IsA("BaseScript") or x:IsA("Sound") or x:IsA("ForceField") or x:IsA("LinearVelocity") or x:IsA("AlignOrientation") then
			x:Destroy()
		end
	end
	return m
end

------------------------------------------------------------------- trying things on
local function show()
	if not you then
		return
	end
	D.dye(you, me:GetAttribute("Hero") or "Blade", worn.dye or "sworn")
	D.adorn(you, worn.aura or "")
	if weapon then
		weapon:SetAttribute("Trail", worn.trail or "")
		Rigs.retrail(you)
	end
end
function F.try(kind, id) -- nil puts back what is really worn
	slot = kind
	worn = { dye = me:GetAttribute("P_dye"), aura = me:GetAttribute("P_aura"), trail = me:GetAttribute("P_trail") }
	if kind then
		worn[kind] = id
	end
	swingAt = os.clock() + 0.25
	show()
end
local function place(cf) -- every part of the copy, not only the one the joints hang from
	you:PivotTo(cf * root.CFrame:Inverse() * you:GetPivot())
end
function F.begin()
	F.finish()
	local c = body()
	if not c or (c.HumanoidRootPart.Position - D.Hall.origin).Magnitude > 400 then
		return false
	end
	you = copy(c)
	if not you then
		return false
	end
	F.visit += 1
	you.Name = "Fitting"
	root = you:FindFirstChild("HumanoidRootPart")
	weapon = you:FindFirstChild("Weapon")
	root.Anchored = true
	F.lift = 3
	local sole = 1e9 -- stood on the soles, whatever boots this oath wears
	for _, x in you:GetDescendants() do
		if x:IsA("BasePart") and x ~= root and not (weapon and (x == weapon or x:IsDescendantOf(weapon))) then
			local c = x.CFrame
			local s = x.Size / 2
			sole = math.min(sole, c.Y - math.abs(c.RightVector.Y) * s.X - math.abs(c.UpVector.Y) * s.Y - math.abs(c.LookVector.Y) * s.Z)
		end
	end
	if sole < 1e8 and math.abs(root.Position.Y - sole - 3) < 2.5 then
		F.lift = root.Position.Y - sole
	end
	F.turn, F.on = math.rad(-12), true
	place(CF(STEP + V3(0, F.lift, 0)) * ANG(0, math.pi / 2, 0))
	you.Parent = workspace
	F.try(nil)
	return true
end
function F.finish()
	F.on, F.peer = false, nil
	if you then
		you:Destroy()
	end
	you, root, weapon, slot = nil, nil, nil, nil
	for p in hid do
		p.LocalTransparencyModifier = 0
	end
	table.clear(hid)
end
-- everyone who happens to be standing between you and the glass steps out of the picture
local function clear()
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if r and (r.Position - STEP).Magnitude < 17 then
			for _, x in c:GetDescendants() do
				if (x:IsA("BasePart") or x:IsA("Decal")) and x.LocalTransparencyModifier < 1 then
					x.LocalTransparencyModifier = 1
					hid[x] = true
				end
			end
		end
	end
end

-- where the view stands: back towards the arch, and to one side, so you stand left of the shelves
function F.meet(id) -- someone in the hall, seen the same way: them on the left, the words about them on the right
	F.finish()
	local folk = me:GetAttribute("Hall") and workspace:FindFirstChild("Hall") and workspace.Hall:FindFirstChild("Folk")
	local who = folk and folk:FindFirstChild(id)
	F.peer = who and who:FindFirstChild("HumanoidRootPart")
	F.on = F.peer ~= nil
	return F.on
end
function F.part()
	if F.peer then
		F.peer, F.on = nil, false
	end
end
function F.view()
	if F.peer and F.peer.Parent then
		local r = F.peer.CFrame
		return CFrame.lookAlong(r * V3(-5.4, 0.5, -10.4), -r.LookVector), 50
	end
	local size = workspace.CurrentCamera.ViewportSize
	local tall = size.Y > size.X -- a phone held upright: stand in the middle, above the list
	local at = STEP + (if tall then V3(-17, 0.6, 0) else V3(-14, 3.7, 4.2))
	return CFrame.lookAlong(at, V3(1, 0, 0)), 42
end

------------------------------------------------------------------- the glass
local pane, world, twin, from, pairs_ = nil, nil, nil, nil, {}
local function drop()
	if twin then
		twin:Destroy()
	end
	twin, from = nil, nil
	table.clear(pairs_)
end
local function build()
	local glass = nil
	local hall = workspace:FindFirstChild("Hall")
	for _, p in if hall then hall:GetDescendants() else {} do
		if p.Name == "Mirror" and p:IsA("BasePart") and p.Material == Enum.Material.Glass then
			glass = p
		end
	end
	if not glass then
		return
	end
	local g = Instance.new("SurfaceGui")
	g.Name, g.ResetOnSpawn, g.LightInfluence, g.Brightness = "Mirror", false, 0, 1
	g.SizingMode, g.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 60
	-- the side that looks into the room
	local out = glass.CFrame:VectorToObjectSpace(V3(-1, 0, 0))
	g.Face = if out.Z < -0.5 then Enum.NormalId.Front elseif out.Z > 0.5 then Enum.NormalId.Back elseif out.X > 0.5 then Enum.NormalId.Right else Enum.NormalId.Left
	g.Adornee = glass
	pane = Instance.new("ViewportFrame")
	pane.Size, pane.BackgroundColor3, pane.BorderSizePixel = UDim2.fromScale(1, 1), Color3.fromRGB(34, 38, 48), 0
	pane.Ambient, pane.LightColor, pane.LightDirection = Color3.fromRGB(96, 90, 98), Color3.fromRGB(255, 226, 190), V3(-0.5, -1, 0.2)
	pane.ImageColor3 = Color3.fromRGB(214, 222, 228) -- old glass is a little cold
	local shade = Instance.new("UIGradient")
	shade.Rotation, shade.Color = 90, ColorSequence.new(Color3.fromRGB(120, 132, 156), Color3.fromRGB(255, 244, 228))
	shade.Parent = pane
	pane.Parent = g
	world = Instance.new("WorldModel")
	world.Parent = pane
	local cam = Instance.new("Camera")
	-- a reflection is what you would see from as far behind the glass as you are in front of it
	local h = glass.Size.Y
	local back = 15
	cam.FieldOfView = math.deg(2 * math.atan(h / 2 / back))
	cam.CFrame = CFrame.lookAlong(V3(GLASS.X + back, glass.Position.Y, GLASS.Z), V3(-1, 0, 0))
	cam.Parent = pane
	pane.CurrentCamera = cam
	g.Parent = me:WaitForChild("PlayerGui")
	F.pane = pane
end
local function follow(c) -- a twin of whoever stands before it, copied part by part
	drop()
	twin = copy(c)
	if not twin then
		return
	end
	from = c
	for _, x in twin:GetDescendants() do
		if x:IsA("JointInstance") or x:IsA("WeldConstraint") or x:IsA("ParticleEmitter") or x:IsA("Trail") or x:IsA("Light") then
			x:Destroy()
		end
	end
	twin:RemoveTag("Rig")
	local a, b = c:GetDescendants(), {}
	for _, x in twin:GetDescendants() do
		if x:IsA("BasePart") then
			x.Anchored = true
			local key = x:GetFullName()
			b[key] = b[key] or {}
			table.insert(b[key], x)
		end
	end
	local top, mine = #twin:GetFullName(), #c:GetFullName()
	local at = {}
	for _, x in a do
		if x:IsA("BasePart") then
			local key = twin:GetFullName() .. x:GetFullName():sub(mine + 1)
			at[key] = (at[key] or 0) + 1
			local y = b[key] and b[key][at[key]]
			if y then
				table.insert(pairs_, { x, y })
			end
		end
	end
	twin.Parent = world
	return top
end
-- mirror a place and a turn across the glass's middle, left for right
local function flip(cf)
	local x, y, z, a, b, c, d, e, f, g, h, i = cf:GetComponents()
	return CF(x, y, 2 * GLASS.Z - z, a, b, -c, d, e, -f, -g, -h, i)
end
local seenAt = 0
RunService.PreRender:Connect(function()
	local cam = workspace.CurrentCamera.CFrame.Position
	local near = (cam - GLASS).Magnitude < 46 and cam.X < GLASS.X + 1
	if not near then
		if twin then
			drop()
		end
		return
	end
	if not pane then
		if os.clock() - seenAt < 2 then
			return
		end
		seenAt = os.clock()
		build()
		if not pane then
			return
		end
	end
	local c = you or body()
	if c ~= from or #pairs_ == 0 or not pairs_[1][1].Parent or not pairs_[#pairs_][1].Parent then
		if os.clock() - seenAt < 0.4 and from == c then
			return
		end
		seenAt = os.clock()
		if not c then
			drop()
			return
		end
		follow(c)
	end
	for _, q in pairs_ do
		q[2].CFrame = flip(q[1].CFrame)
		if q[2].Color ~= q[1].Color then
			q[2].Color = q[1].Color
		end
	end
end)
-- called every frame while the wardrobe is open
function F.step(dt)
	if not you or not root then
		return
	end
	clear()
	F.sway = (F.sway or 0) + dt
	if not F.drag then
		F.turn += math.sin(F.sway * 0.55) * 0.1 * dt
	end
	place(CF(STEP + V3(0, F.lift, 0)) * ANG(0, math.pi / 2 + F.turn, 0))
	if slot == "trail" and os.clock() > swingAt then -- a trail can only be judged by swinging it
		local w = D.Weapons[me:GetAttribute("Weapon") or "Sword"]
		F.n = (F.n or 0) % math.min(3, #w.light) + 1
		Rigs.play(you, w.light[F.n], 1, 0)
		swingAt = os.clock() + 1.25
	end
end
return F
