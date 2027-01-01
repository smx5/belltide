--!strict
-- Dresses the plain R15 body (ServerStorage.WidowBase) in the polished Gale Widow's clothes (ServerStorage.WidowImportHD).
-- Every piece is a normal Accessory on a standard Roblox attachment; sleeves and trousers bend with the joints, see the client's Cloth module.
local SS = game:GetService("ServerStorage")
local T = {}
T.Veil = "rbxassetid://79475502921748"
T.Name, T.Lance = "GaleWidowHD", "StormLanceHD"
local GLOW = Color3.fromRGB(255, 228, 60)
local ON: { [string]: { string } } = {
	Hat = { "Mourning Hat", "Head", "HatAttachment" }, Bloom = { "Hat Flower", "Head", "HatAttachment" }, Ribbon = { "Hat Ribbons", "Head", "HatAttachment" }, Veil = { "Mourning Veil", "Head", "HatAttachment" },
	Hair = { "Dark Bob", "Head", "HairAttachment" }, Tress = { "Long Tresses", "Head", "HairAttachment" }, Mask = { "Porcelain Mask", "Head", "FaceFrontAttachment" }, Eyes = { "Storm Eyes", "Head", "FaceFrontAttachment" },
	Shawl = { "Crossed Shawl", "UpperTorso", "NeckAttachment" }, Robe = { "Under-robe", "UpperTorso", "NeckAttachment" }, LeftCape = { "Left Shoulder Cape", "UpperTorso", "LeftCollarAttachment" }, RightCape = { "Right Shoulder Cape", "UpperTorso", "RightCollarAttachment" },
	Belt = { "Brass Belt", "LowerTorso", "WaistCenterAttachment" }, Coat = { "Storm Coat", "LowerTorso", "WaistCenterAttachment" },
}
for _, s in { "Left", "Right" } do
	ON[s .. "Sleeve"] = { s .. " Sleeve", s .. "UpperArm", s .. "ShoulderAttachment" }
	ON[s .. "Cuff"] = { s .. " Cuff", s .. "LowerArm", s .. "WristRigAttachment" }
	ON[s .. "Glove"] = { s .. " Glove", s .. "Hand", s .. "GripAttachment" }
	ON[s .. "Trouser"] = { s .. " Trouser", s .. "UpperLeg", s .. "KneeRigAttachment" }
	ON[s .. "Boot"] = { s .. " Boot", s .. "Foot", s .. "FootAttachment" }
end
local function plain(h: BasePart)
	h.Anchored, h.CanCollide, h.CanTouch, h.CanQuery, h.Massless = false, false, false, false, true
	h.Material = Enum.Material.SmoothPlastic
	h.Color = Color3.new(1, 1, 1)
end
-- a clean copy of an imported mesh with its bones, placed in the space of the rig's root
local function take(src: Model, piece: string, to: CFrame): MeshPart
	local base = src:FindFirstChild("RootPart") :: BasePart
	local from = src:FindFirstChild(piece) :: MeshPart
	local h = from:Clone()
	for _, c in h:GetChildren() do
		if not c:IsA("SurfaceAppearance") then
			c:Destroy()
		end
	end
	plain(h)
	h.CFrame = to * base.CFrame:ToObjectSpace(from.CFrame)
	local bones = base:FindFirstChild(piece .. "Root") :: Bone?
	if bones then
		local w = base.CFrame:ToObjectSpace(bones.WorldCFrame)
		local b = bones:Clone()
		b.Parent = h
		b.CFrame = h.CFrame:ToObjectSpace(to * w)
	end
	if piece == "Eyes" or piece == "LanceGem" then
		h.Material, h.Color, h.TextureID, h.CastShadow = Enum.Material.Neon, GLOW, "", false
	elseif piece == "Veil" then
		h.TextureID, h.DoubleSided, h.Transparency, h.CastShadow = "", true, .02, false
		local sa = Instance.new("SurfaceAppearance")
		sa.AlphaMode = Enum.AlphaMode.Transparency
		sa.ColorMap = T.Veil
		sa.Parent = h
	elseif piece == "Ribbon" or piece == "Streamer" or piece:find("Cape") or piece == "Coat" then
		h.DoubleSided = true
	end
	return h
end
function T.dress(): Model
	local src = SS:FindFirstChild("WidowImportHD") :: Model
	local m = (SS:FindFirstChild("WidowBase") :: Model):Clone()
	m.Name = T.Name
	local hum = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	hum.AutomaticScalingEnabled = false -- the clothes are cut for this exact body
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local R = (m:FindFirstChild("HumanoidRootPart") :: BasePart).CFrame
	for piece, to in ON do
		local h = take(src, piece, R)
		h.Name = "Handle"
		local body = m:FindFirstChild(to[2]) :: BasePart
		local at = body:FindFirstChild(to[3]) :: Attachment
		local seat = Instance.new("Attachment")
		seat.Name = to[3]
		seat.CFrame = h.CFrame:ToObjectSpace(body.CFrame * at.CFrame)
		seat.Parent = h
		local w = Instance.new("Weld")
		w.Name, w.Part0, w.Part1, w.C0, w.C1 = "AccessoryWeld", h, body, seat.CFrame, at.CFrame
		w.Parent = h
		if piece == "LeftCape" or piece == "RightCape" then -- these ride up with the arms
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
	m:SetAttribute("Outfit", "tailored")
	m:SetAttribute("Aura", "Gale")
	m:SetAttribute("Wide", 5)
	for _, p in m:GetChildren() do -- she is dressed from hat to boots: the body blocks underneath stay hidden
		if p:IsA("BasePart") and p.Name ~= "LeftCape" and p.Name ~= "RightCape" then
			p.Transparency = 1
		end
	end
	local face = (m:FindFirstChild("Head") :: Instance):FindFirstChildOfClass("Decal")
	if face then
		face:Destroy()
	end
	return m
end
function T.weapon(): Part -- the lance in the game's weapon format: blade along +Y, fist at the centre of the part
	local src = SS:FindFirstChild("WidowImportHD") :: Model
	local grip, size = -.55, 1.1
	local w = Instance.new("Part")
	w.Name, w.Size, w.Transparency, w.Anchored, w.CanCollide = T.Lance, Vector3.new(.3, 6, .3), 1, true, false
	w.CFrame = CFrame.identity
	w:SetAttribute("Tip", (4.02 - grip) * size)
	for _, n in { "Lance", "LanceGem", "Streamer" } do
		local h = take(src, n, CFrame.identity)
		local cf = h.CFrame
		h.Name = n
		h.Size *= size
		for _, b in h:GetDescendants() do
			if b:IsA("Bone") then
				b.CFrame = b.CFrame.Rotation + b.CFrame.Position * size
			end
		end
		h.CFrame = CFrame.new((cf.Position - Vector3.new(0, grip, 0)) * size) * cf.Rotation
		h.Anchored = true
		h.Parent = w
	end
	return w
end
return T
