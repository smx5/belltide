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
	for _, t in look[1] do
		bit(m, m[t[1]], t[2], t[3], place(t[4], t[5]), t[6], t[7])
	end
	for _, t in (if shield then look[2] else {}) do
		bit(m, m.LeftLowerArm, t[1], t[2], shield * place(t[3], t[4]), t[5], t[6])
	end
	return m
end
return Dress
