-- Dresses a plain body in armour made of simple shapes. Used while building only: the finished bodies are kept in Assets.Rigs.
local V3 = Vector3.new
local rgb = Color3.fromRGB
local Dress = {}
local IRON, DARK, BRASS, CLOTH, EMBER, WOOD = rgb(74, 74, 84), rgb(34, 33, 40), rgb(146, 112, 62), rgb(74, 30, 34), rgb(255, 132, 48), rgb(66, 50, 42)

-- part of the body, shape, size, place, turn, colour, material
Dress.Warden = { body = DARK, head = rgb(40, 38, 42), {
	-- a closed helm with the crown hammered onto it
	{ "Head", "Part", V3(1.34, 1.22, 1.36), V3(0, 0.02, 0), V3(), IRON, "Metal" }, { "Head", "WedgePart", V3(1.34, 0.5, 0.42), V3(0, -0.36, -0.86), V3(0, 0, 180), IRON, "Metal" },
	{ "Head", "Part", V3(0.98, 0.1, 0.08), V3(0, 0.12, -0.69), V3(), EMBER, "Neon" }, { "Head", "Part", V3(0.12, 0.72, 0.1), V3(0, -0.1, -0.71), V3(), BRASS, "Metal" },
	{ "Head", "Part", V3(1.46, 0.24, 1.48), V3(0, 0.62, 0), V3(), BRASS, "Metal" },
	{ "Head", "WedgePart", V3(0.14, 0.72, 0.34), V3(0, 1.06, -0.68), V3(), BRASS, "Metal" }, { "Head", "WedgePart", V3(0.14, 0.56, 0.34), V3(-0.62, 0.98, -0.5), V3(0, 45, 0), BRASS, "Metal" }, { "Head", "WedgePart", V3(0.14, 0.26, 0.34), V3(0.62, 0.84, -0.5), V3(0, -45, 0), BRASS, "Metal" },
	{ "Head", "WedgePart", V3(0.14, 0.6, 0.34), V3(-0.7, 1, 0.2), V3(0, 100, 0), BRASS, "Metal" }, { "Head", "WedgePart", V3(0.14, 0.6, 0.34), V3(0.7, 1, 0.2), V3(0, -100, 0), BRASS, "Metal" },
	-- plate over a torn coat
	{ "UpperTorso", "Part", V3(2.14, 1.2, 1.24), V3(0, 0.24, 0), V3(), IRON, "Metal" }, { "UpperTorso", "WedgePart", V3(1.5, 0.9, 0.3), V3(0, 0.2, -0.76), V3(0, 0, 180), IRON, "Metal" },
	{ "UpperTorso", "Part", V3(2.08, 0.3, 1.16), V3(0, -0.66, 0), V3(), WOOD }, { "UpperTorso", "Part", V3(0.44, 0.44, 0.14), V3(0, -0.66, -0.6), V3(0, 0, 45), BRASS, "Metal" },
	{ "LowerTorso", "Part", V3(0.86, 1.7, 0.14), V3(0, -0.86, -0.58), V3(5, 0, 0), CLOTH, "Fabric" }, { "LowerTorso", "WedgePart", V3(0.14, 0.6, 0.86), V3(0, -1.98, -0.68), V3(5, 90, 180), CLOTH, "Fabric" },
	{ "LowerTorso", "Part", V3(1.9, 1.9, 0.14), V3(0, -0.9, 0.6), V3(-6, 0, 0), CLOTH, "Fabric" }, { "LowerTorso", "WedgePart", V3(0.14, 0.7, 0.95), V3(-0.47, -2.18, 0.73), V3(-6, 90, 180), CLOTH, "Fabric" }, { "LowerTorso", "WedgePart", V3(0.14, 0.4, 0.95), V3(0.47, -2.04, 0.72), V3(-6, -90, 180), CLOTH, "Fabric" },
	{ "LeftUpperArm", "Part", V3(1.44, 0.5, 1.42), V3(-0.1, 0.5, 0), V3(0, 0, 12), IRON, "Metal" }, { "LeftUpperArm", "Part", V3(1.3, 0.4, 1.3), V3(-0.14, 0.14, 0), V3(0, 0, 12), DARK, "Metal" },
	{ "RightUpperArm", "Part", V3(1.44, 0.5, 1.42), V3(0.1, 0.5, 0), V3(0, 0, -12), IRON, "Metal" }, { "RightUpperArm", "WedgePart", V3(0.2, 0.8, 0.7), V3(0.5, 1, 0), V3(0, 0, -24), BRASS, "Metal" },
	{ "RightLowerArm", "Part", V3(1.14, 0.86, 1.14), V3(0, -0.06, 0), V3(), IRON, "Metal" }, { "LeftLowerArm", "Part", V3(1.14, 0.86, 1.14), V3(0, -0.06, 0), V3(), IRON, "Metal" },
	{ "LeftLowerLeg", "Part", V3(1.12, 1.06, 1.12), V3(0, -0.06, 0), V3(), IRON, "Metal" }, { "RightLowerLeg", "Part", V3(1.12, 1.06, 1.12), V3(0, -0.06, 0), V3(), IRON, "Metal" },
	{ "LeftLowerLeg", "WedgePart", V3(0.7, 0.5, 0.3), V3(0, 0.56, -0.56), V3(), BRASS, "Metal" }, { "RightLowerLeg", "WedgePart", V3(0.7, 0.5, 0.3), V3(0, 0.56, -0.56), V3(), BRASS, "Metal" },
}, { -- the shield, from its own middle: a door of the gate he was buried under
	{ "Part", V3(2.5, 3.5, 0.24), V3(), V3(), WOOD, "WoodPlanks" }, { "WedgePart", V3(0.24, 0.8, 1.25), V3(-0.625, -2.15, 0), V3(0, 90, 180), WOOD, "WoodPlanks" }, { "WedgePart", V3(0.24, 0.8, 1.25), V3(0.625, -2.15, 0), V3(0, -90, 180), WOOD, "WoodPlanks" },
	{ "Part", V3(2.7, 0.24, 0.34), V3(0, 1.72, 0), V3(), IRON, "Metal" }, { "Part", V3(2.7, 0.24, 0.34), V3(0, -1.5, 0), V3(), IRON, "Metal" }, { "Part", V3(0.22, 3.4, 0.34), V3(-1.24, 0.1, 0), V3(), IRON, "Metal" }, { "Part", V3(0.22, 3.4, 0.34), V3(1.24, 0.1, 0), V3(), IRON, "Metal" },
	{ "Part", V3(0.94, 0.94, 0.3), V3(0, 0.3, -0.16), V3(0, 0, 45), BRASS, "Metal" }, { "Part", V3(0.4, 0.4, 0.3), V3(0, 0.3, -0.3), V3(0, 0, 45), IRON, "Metal" },
	{ "Part", V3(0.08, 1.5, 0.28), V3(0.72, 0.9, -0.02), V3(0, 0, 12), rgb(14, 12, 14) },
} }
-- stood at a grave until it grew thorns. Narrow and tall, with arms that reach the ground
local BONE, BARK, VEIL, PALE = rgb(158, 148, 130), rgb(58, 48, 44), rgb(38, 36, 44), rgb(190, 226, 206)
local A = CFrame.Angles
local mourn = {
	{ "Head", "Part", V3(1, 1.14, 1), V3(0, 0, 0), V3(), BONE }, { "Head", "Part", V3(0.26, 0.34, 0.08), V3(-0.24, 0.08, -0.5), V3(0, 0, -8), rgb(18, 16, 20) }, { "Head", "Part", V3(0.26, 0.34, 0.08), V3(0.24, 0.08, -0.5), V3(0, 0, 8), rgb(18, 16, 20) },
	{ "Head", "Part", V3(0.1, 0.1, 0.06), V3(-0.24, 0.06, -0.54), V3(), PALE, "Neon" }, { "Head", "Part", V3(0.1, 0.1, 0.06), V3(0.24, 0.06, -0.54), V3(), PALE, "Neon" }, { "Head", "Part", V3(0.2, 0.44, 0.06), V3(0, -0.4, -0.5), V3(), rgb(18, 16, 20) },
	{ "Head", "Part", V3(1.14, 0.42, 1.14), V3(0, 0.48, 0.04), V3(), VEIL, "Fabric" }, { "Head", "Part", V3(1.14, 1.4, 0.12), V3(0, -0.25, 0.6), V3(6, 0, 0), VEIL, "Fabric" },
	{ "Head", "Part", V3(0.1, 1.3, 0.72), V3(-0.58, -0.2, 0.24), V3(), VEIL, "Fabric" }, { "Head", "Part", V3(0.1, 1.3, 0.72), V3(0.58, -0.2, 0.24), V3(), VEIL, "Fabric" },
	{ "UpperTorso", "Part", V3(1.5, 0.9, 0.9), V3(0, 0.56, 0), V3(), VEIL, "Fabric" }, { "UpperTorso", "Part", V3(0.9, 1.1, 0.16), V3(0, -0.36, -0.36), V3(), BONE }, { "UpperTorso", "Part", V3(1, 0.1, 0.1), V3(0, -0.1, -0.46), V3(), BARK }, { "UpperTorso", "Part", V3(0.94, 0.1, 0.1), V3(0, -0.4, -0.46), V3(), BARK }, { "UpperTorso", "Part", V3(0.84, 0.1, 0.1), V3(0, -0.7, -0.46), V3(), BARK },
	{ "LowerTorso", "Part", V3(1.24, 2.2, 0.12), V3(0, -1.1, -0.5), V3(7, 0, 0), VEIL, "Fabric" }, { "LowerTorso", "WedgePart", V3(0.12, 0.9, 1.24), V3(0, -2.6, -0.68), V3(7, 90, 180), VEIL, "Fabric" },
	{ "LowerTorso", "Part", V3(1.3, 2.6, 0.12), V3(0, -1.3, 0.5), V3(-7, 0, 0), VEIL, "Fabric" }, { "LowerTorso", "WedgePart", V3(0.12, 0.8, 1.3), V3(0, -2.95, 0.7), V3(-7, -90, 180), VEIL, "Fabric" },
}
for i = 0, 8 do -- the crown grew out of the head
	table.insert(mourn, { "Head", "WedgePart", V3(0.1, if i % 2 == 0 then 1 else 0.66, 0.2), A(0, math.rad(i * 40), 0) * CFrame.new(0, 0.82, -0.52) * A(math.rad(-34), 0, 0), nil, BARK })
end
for s, side in { Left = -1, Right = 1 } do
	for i = -1, 1 do
		table.insert(mourn, { s .. "Hand", "WedgePart", V3(0.14, 1.7 - math.abs(i) * 0.2, 0.26), CFrame.new(side * 0.02, -0.84, i * 0.26) * A(math.rad(i * -9), 0, math.rad(180)), nil, BARK })
	end
	table.insert(mourn, { s .. "LowerArm", "WedgePart", V3(0.1, 0.8, 0.22), CFrame.new(side * 0.34, 0.5, 0.1) * A(0, 0, math.rad(-side * 38)), nil, BARK })
	table.insert(mourn, { s .. "LowerArm", "WedgePart", V3(0.1, 0.6, 0.2), CFrame.new(side * 0.1, -0.1, 0.34) * A(math.rad(42), 0, 0), nil, BARK })
	table.insert(mourn, { s .. "UpperArm", "WedgePart", V3(0.1, 0.9, 0.24), CFrame.new(side * 0.3, 0.9, 0.05) * A(0, 0, math.rad(-side * 30)), nil, BARK })
end
Dress.Mourner = { body = BARK, head = BONE, mourn, {}, shape = {
	UpperTorso = V3(0.7, 1.15, 0.72), LowerTorso = V3(0.62, 1, 0.72), Head = V3(0.82, 0.9, 0.82), UpperArm = V3(0.48, 2.4, 0.48), LowerArm = V3(0.44, 2.75, 0.44), Hand = V3(0.6, 1.2, 0.8), UpperLeg = V3(0.52, 1.25, 0.56), LowerLeg = V3(0.46, 1.35, 0.5), Foot = V3(0.7, 1, 1),
} }

-- a road stone that got up. The light it held shows through the crack in its back
local DIM = rgb(104, 82, 56) -- cold cracks in front: the light is only behind
local STONE, DEEP, MOSS, LIT = rgb(112, 110, 108), rgb(78, 78, 82), rgb(74, 88, 56), rgb(255, 190, 92)
local stone = {
	{ "UpperTorso", "Part", V3(3, 2.2, 1.7), V3(0, 0.16, 0), V3(0, 0, 2), STONE, "Slate" }, { "UpperTorso", "Part", V3(2.2, 3.5, 0.8), V3(0.1, 1, 0.95), V3(-7, 0, 4), DEEP, "Slate" }, { "UpperTorso", "WedgePart", V3(0.8, 0.7, 2.2), V3(-0.06, 3.06, 0.72), V3(0, 90, 4), DEEP, "Slate" },
	{ "UpperTorso", "Part", V3(2.2, 0.14, 1), V3(-0.3, 1.3, -0.3), V3(0, 0, 2), MOSS, "Grass" }, { "UpperTorso", "Part", V3(0.9, 0.5, 0.2), V3(0.8, 2.3, 0.5), V3(-7, 0, 4), MOSS, "Grass" },
	-- the crack
	{ "UpperTorso", "Part", V3(0.42, 1.25, 0.18), V3(0.28, 1.9, 1.28), V3(-7, 0, 22), LIT, "Neon" }, { "UpperTorso", "Part", V3(0.56, 1.15, 0.18), V3(0.2, 0.98, 1.38), V3(-7, 0, -26), LIT, "Neon" }, { "UpperTorso", "Part", V3(0.4, 1.05, 0.18), V3(0.24, 0.1, 1.48), V3(-7, 0, 18), LIT, "Neon" }, { "UpperTorso", "Part", V3(0.14, 0.8, 0.16), V3(-0.28, 1.3, 1.34), V3(-7, 0, 62), LIT, "Neon" },
	{ "UpperTorso", "Part", V3(0.1, 0.9, 0.1), V3(-0.5, 0.3, -0.86), V3(0, 0, -20), DIM }, { "UpperTorso", "Part", V3(0.1, 0.5, 0.1), V3(-0.26, -0.14, -0.86), V3(0, 0, 34), DIM },
	{ "LowerTorso", "Part", V3(2.2, 0.9, 1.5), V3(0, 0, 0), V3(), DEEP, "Slate" },
	{ "Head", "Part", V3(1.1, 0.9, 1.1), V3(0, -0.06, 0), V3(0, 6, -3), STONE, "Slate" }, { "Head", "WedgePart", V3(1.1, 0.4, 1.1), V3(0, 0.56, 0), V3(0, 186, -3), STONE, "Slate" }, { "Head", "Part", V3(0.7, 0.13, 0.1), V3(-0.02, 0, -0.56), V3(0, 6, -3), LIT, "Neon" },
}
for s, side in { Left = -1, Right = 1 } do
	local big = if side == 1 then 1.16 else 0.94 -- no two sides the same
	for _, t in {
		{ "UpperArm", "Part", V3(1.7, 1.3, 1.7) * big, V3(side * 0.16, 0.5, 0), V3(0, 12, side * -9), STONE, "Slate" }, { "UpperArm", "Part", V3(1.2, 0.12, 1.2) * big, V3(side * 0.06, 0.5 + 0.7 * big, 0), V3(0, 12, side * -9), MOSS, "Grass" },
		{ "LowerArm", "Part", V3(1.7, 1.7, 1.7) * big, V3(0, -0.1, 0), V3(0, 8, side * 4), DEEP, "Slate" }, { "LowerArm", "Part", V3(0.1, 1, 0.1), V3(side * 0.3, -0.1, -0.86 * big), V3(0, 8, side * 24), DIM }, { "Hand", "Part", V3(1.9, 0.9, 1.8) * big, V3(0, -0.1, 0), V3(0, -6, 0), STONE, "Slate" },
		{ "UpperLeg", "Part", V3(1.3, 1.2, 1.4), V3(0, 0, 0), V3(0, 5, 0), DEEP, "Slate" }, { "LowerLeg", "Part", V3(1.5, 1.05, 1.6), V3(0, 0, 0), V3(0, -7, 0), STONE, "Slate" }, { "Foot", "Part", V3(1.6, 0.34, 1.8), V3(0, 0, -0.1), V3(0, -7, 0), DEEP, "Slate" },
	} do
		t[1] = s .. t[1]
		table.insert(stone, t)
	end
end
Dress.Waystone = { body = DEEP, head = STONE, stone, {}, shape = {
	UpperTorso = V3(1.36, 1.1, 1.3), LowerTorso = V3(1.15, 1.2, 1.3), Head = V3(0.8, 0.7, 0.8), UpperArm = V3(1.2, 1.15, 1.2), LowerArm = V3(1.3, 1.4, 1.3), Hand = V3(1.4, 2, 1.4), UpperLeg = V3(1.15, 0.85, 1.2), LowerLeg = V3(1.3, 0.85, 1.3), Foot = V3(1.4, 1.1, 1.4),
} }
-- other proportions: each part and the joints on it stretch together, then everything is put back in its place
local function reshape(m, shape)
	local root, grow = m.HumanoidRootPart, 0
	for _, p in m:GetChildren() do
		local f = p:IsA("BasePart") and (shape[p.Name] or shape[(p.Name:gsub("^Left", ""):gsub("^Right", ""))])
		if f then
			p.Size *= f
			for _, a in p:GetChildren() do
				if a:IsA("Attachment") then
					a.Position *= f
				end
			end
		end
	end
	local at, left = { [root] = root.CFrame }, true
	while left do
		left = false
		for _, j in m:GetDescendants() do
			if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
				local a, b = j.Attachment0.Parent, j.Attachment1.Parent
				if at[a] and not at[b] then
					at[b], left = at[a] * j.Attachment0.CFrame * j.Attachment1.CFrame:Inverse(), true
				end
			end
		end
	end
	local low = math.huge
	for p, cf in at do
		p.CFrame = cf
		if p.Name:find("Foot") then
			low = math.min(low, (cf * CFrame.new(0, -p.Size.Y / 2, 0)).Y)
		end
	end
	grow = (root.Position.Y - root.Size.Y / 2 - low)
	m.Humanoid.HipHeight = grow
end
local function bit(m, body, shape, size, at, color, mat)
	local p = Instance.new(shape)
	p.Name, p.Size, p.Color, p.Material = "Trim", size, color, Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = body, p, at
	p.CFrame = body.CFrame * at
	w.Parent, p.Parent = p, m
	return p
end
local function place(v, r)
	if typeof(v) == "CFrame" then
		return v
	end
	return CFrame.new(v) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
end
-- shield: where its middle is on the left forearm
function Dress.make(name, from, shield)
	local look = Dress[name]
	local m = from:Clone()
	m.Name = name
	for _, c in m:GetChildren() do
		if c.Name == "Trim" or c.Name == "Cape" or c:IsA("Clothing") then
			c:Destroy()
		elseif c:IsA("BasePart") and c.Name ~= "HumanoidRootPart" then
			c.Color = if c.Name == "Head" then look.head else look.body
		end
	end
	local face = m.Head:FindFirstChildWhichIsA("Decal")
	if face then
		face:Destroy()
	end
	if look.shape then
		reshape(m, look.shape)
	end
	for _, t in look[1] do
		bit(m, m[t[1]], t[2], t[3], place(t[4], t[5]), t[6], t[7])
	end
	for _, t in (if shield then look[2] else {}) do
		bit(m, m.LeftLowerArm, t[1], t[2], shield * place(t[3], t[4]), t[5], t[6])
	end
	return m
end
return Dress
