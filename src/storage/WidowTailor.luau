--!strict
-- Dresses the plain R15 body (ServerStorage.WidowBase) in the Gale Widow's clothes (ServerStorage.WidowImport).
-- Every piece is a normal Accessory held by a standard Roblox attachment, so the rig animates like any other R15.
local SS = game:GetService("ServerStorage")
local T = {}
T.Veil, T.Shirt, T.Pants = "rbxassetid://111689851618764", "rbxassetid://140312643052332", "rbxassetid://125384733978272"
local ON: { [string]: { string } } = {
	Hat = { "Mourning Hat", "Head", "HatAttachment" }, Ribbon = { "Hat Ribbons", "Head", "HatAttachment" }, Veil = { "Mourning Veil", "Head", "HatAttachment" },
	Hair = { "Dark Bob", "Head", "HairAttachment" }, Mask = { "Porcelain Mask", "Head", "FaceFrontAttachment" }, Eyes = { "Storm Eyes", "Head", "FaceFrontAttachment" },
	Shawl = { "Crossed Shawl", "UpperTorso", "NeckAttachment" }, LeftCape = { "Left Shoulder Cape", "UpperTorso", "LeftCollarAttachment" }, RightCape = { "Right Shoulder Cape", "UpperTorso", "RightCollarAttachment" },
	Belt = { "Brass Belt", "LowerTorso", "WaistCenterAttachment" }, Coat = { "Storm Coat", "LowerTorso", "WaistCenterAttachment" },
}
for _, s in { "Left", "Right" } do
	ON[s .. "UpperArm"] = { s .. " Sleeve", s .. "UpperArm", s .. "ShoulderAttachment" }
	ON[s .. "LowerArm"] = { s .. " Cuff", s .. "LowerArm", s .. "WristRigAttachment" }
	ON[s .. "Hand"] = { s .. " Glove", s .. "Hand", s .. "GripAttachment" }
	ON[s .. "UpperLeg"] = { s .. " Trouser", s .. "UpperLeg", s .. "KneeRigAttachment" }
	ON[s .. "LowerLeg"] = { s .. " Boot", s .. "LowerLeg", s .. "AnkleRigAttachment" }
end
local function plain(h: BasePart)
	h.Anchored, h.CanCollide, h.CanTouch, h.CanQuery, h.Massless = false, false, false, false, true
	h.Material = Enum.Material.SmoothPlastic
end
function T.dress(): Model
	local src = SS:FindFirstChild("WidowImport") :: Model
	local m = (SS:FindFirstChild("WidowBase") :: Model):Clone()
	m.Name = "GaleWidow"
	local hum = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	hum.AutomaticScalingEnabled = false -- the clothes are cut for this exact body
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local R = (m:FindFirstChild("HumanoidRootPart") :: BasePart).CFrame
	local home = (src:FindFirstChild("RootPart") :: BasePart).CFrame
	for piece, to in ON do
		local from = src:FindFirstChild(piece) :: MeshPart
		local h = from:Clone()
		h:ClearAllChildren()
		plain(h)
		h.Name = "Handle"
		h.CFrame = R * home:ToObjectSpace(from.CFrame)
		local bones = (src:FindFirstChild("RootPart") :: Instance):FindFirstChild(piece .. "Root") :: Bone?
		if bones then
			local w = home:ToObjectSpace(bones.WorldCFrame)
			local b = bones:Clone()
			b.Parent = h
			b.CFrame = h.CFrame:ToObjectSpace(R * w)
		end
		local body = m:FindFirstChild(to[2]) :: BasePart
		local at = body:FindFirstChild(to[3]) :: Attachment
		local seat = Instance.new("Attachment")
		seat.Name = to[3]
		seat.CFrame = h.CFrame:ToObjectSpace(body.CFrame * at.CFrame)
		seat.Parent = h
		local w = Instance.new("Weld")
		w.Name, w.Part0, w.Part1, w.C0, w.C1 = "AccessoryWeld", h, body, seat.CFrame, at.CFrame
		w.Parent = h
		if piece == "Eyes" then
			h.Material, h.Color, h.TextureID = Enum.Material.Neon, Color3.fromRGB(255, 236, 40), ""
		elseif piece == "Veil" then
			h.TextureID, h.DoubleSided, h.Transparency, h.CastShadow = "", true, .02, false
			local sa = Instance.new("SurfaceAppearance")
			sa.AlphaMode = Enum.AlphaMode.Transparency
			sa.ColorMap = T.Veil
			sa.Parent = h
		end
		if piece == "LeftCape" or piece == "RightCape" then -- these ride up with the arms, see the client's Cloth module
			w.Name, w.Part0, w.Part1, w.C0, w.C1 = "CapeJoint", body, h, body.CFrame:ToObjectSpace(h.CFrame), CFrame.identity
			h.Name = piece
			h.Parent = m
			continue
		end
		local a = Instance.new("Accessory")
		a.Name = to[1]
		a:SetAttribute("Piece", piece)
		h.Parent = a
		a.Parent = m
	end
	local shirt, pants = Instance.new("Shirt"), Instance.new("Pants")
	shirt.Name, shirt.ShirtTemplate, shirt.Parent = "Under-robe", T.Shirt, m
	pants.Name, pants.PantsTemplate, pants.Parent = "Trousers", T.Pants, m
	m:SetAttribute("Outfit", "tailored")
	m:SetAttribute("Wide", 4)
	for _, s in { "LeftUpperArm", "RightUpperArm", "UpperTorso", "LowerTorso" } do -- robe and sleeves are cut closer than these blocks
		(m:FindFirstChild(s) :: BasePart).Transparency = 1
	end
	local face = (m:FindFirstChild("Head") :: Instance):FindFirstChildOfClass("Decal")
	if face then face:Destroy() end
	return m
end
function T.lance(): Model -- blade up (+Y), grip at the pivot
	local src = SS:FindFirstChild("WidowImport") :: Model
	local home = (src:FindFirstChild("RootPart") :: BasePart).CFrame
	local out = Instance.new("Model")
	out.Name = "StormLance"
	local grip: BasePart? = nil
	for _, n in { "Lance", "LanceGem" } do
		local from = src:FindFirstChild(n) :: MeshPart
		local h = from:Clone()
		h:ClearAllChildren()
		plain(h)
		h.CFrame = home:ToObjectSpace(from.CFrame)
		if n == "LanceGem" then
			h.Material, h.Color, h.TextureID = Enum.Material.Neon, Color3.fromRGB(255, 236, 40), ""
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = grip, h, h
		else
			grip = h
			out.PrimaryPart = h
			h.PivotOffset = h.CFrame:Inverse()
		end
		h.Parent = out
	end
	return out
end
function T.weapon(): Part -- the lance in the game's weapon format: blade along +Y, fist at the centre of the part
	local grip, size = -.55, 1.1
	local w = Instance.new("Part")
	w.Name, w.Size, w.Transparency, w.Anchored, w.CanCollide = "StormLance", Vector3.new(.3, 6, .3), 1, true, false
	w.CFrame = CFrame.identity
	w:SetAttribute("Tip", (4.02 - grip) * size)
	local l = T.lance()
	for _, p in l:GetChildren() do
		if p:IsA("MeshPart") then
			local cf = p.CFrame
			p:ClearAllChildren()
			p.Size *= size
			p.CFrame = CFrame.new((cf.Position - Vector3.new(0, grip, 0)) * size) * cf.Rotation
			p.Anchored = true
			p.Parent = w
		end
	end
	l:Destroy()
	return w
end
return T
