--!strict
-- Puts a finished character on a stand. In Studio it is a posed statue; when the game runs,
-- ServerScriptService.Showcase swaps the statue for a living one (idle animation, moving cloth, effects).
local RS = game:GetService("ReplicatedStorage")
local K = {}

-- the weapon, held the same way the game holds it
local function arm(m: Model, name: string, scale: number, Rig: any)
	local src = RS.Assets.Weapons[name]
	local _, C = Rig.calibrate(m)
	local hand = m:FindFirstChild("RightHand") :: BasePart
	local w = src:Clone()
	w.Name = "Weapon"
	for _, p in w:GetChildren() do
		if p:IsA("BasePart") then
			local rel = src.CFrame:ToObjectSpace(p.CFrame)
			p.Size *= scale
			for _, b in p:GetDescendants() do
				if b:IsA("Bone") then
					b.CFrame = b.CFrame.Rotation + b.CFrame.Position * scale
				end
			end
			local wd = Instance.new("Weld")
			wd.Part0, wd.Part1, wd.C0 = w, p, CFrame.new(rel.Position * scale) * rel.Rotation
			wd.Parent = p
		end
	end
	w.Size *= scale
	local grip = hand:FindFirstChild("RightGripAttachment") :: Attachment
	local weld = Instance.new("Weld")
	weld.Name = "Hold"
	weld.Part0, weld.Part1 = hand, w
	weld.C0 = CFrame.new(grip.Position) * C.RW:Inverse() * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.rad(90), 0)
	weld.Parent = w
	w.Parent = m
end

function K.statue(rig: string, weapon: string, foot: CFrame, scale: number, stance: string): Model
	local Rig = require((RS.Shared :: any):Clone().Rig) :: any -- a fresh copy, so edits made in Studio count
	local m = (RS.Assets.Rigs :: any)[rig]:Clone() :: Model
	m:ScaleTo(scale)
	arm(m, weapon, scale, Rig)
	m:SetAttribute("Stance", stance)
	local hum, root = m:FindFirstChildOfClass("Humanoid") :: Humanoid, m:FindFirstChild("HumanoidRootPart") :: BasePart
	m:PivotTo(foot * CFrame.new(0, hum.HipHeight + root.Size.Y / 2, 0))
	local a = Rig.new(m)
	for _ = 1, 30 do
		a:step(1 / 60)
	end
	-- forward kinematics from the joints, then everything that hangs on them
	local done: { [Instance]: boolean } = { [root] = true }
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	local moved = true
	while moved do
		moved = false
		for _, j in a.J do
			local p0, p1 = j.Attachment0.Parent, j.Attachment1.Parent
			if done[p0] and not done[p1] then
				p1.CFrame = p0.CFrame * j.Attachment0.CFrame * j.Transform * j.Attachment1.CFrame:Inverse()
				done[p1], moved = true, true
			end
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("Accessory") then
			local h = d:FindFirstChild("Handle") :: BasePart
			local seat = h:FindFirstChildOfClass("Attachment") :: Attachment
			for _, p in m:GetChildren() do
				local on = p:IsA("BasePart") and done[p] and p:FindFirstChild(seat.Name)
				if on and on:IsA("Attachment") then
					h.CFrame = (p :: BasePart).CFrame * on.CFrame * seat.CFrame:Inverse()
				end
			end
		end
	end
	for _, w in m:GetDescendants() do
		if w:IsA("Weld") and (w.Name == "CapeJoint" or w.Name == "Hold") and w.Part0 and w.Part1 then
			w.Part1.CFrame = w.Part0.CFrame * w.C0 * w.C1:Inverse()
		end
	end
	local wpn = m:FindFirstChild("Weapon")
	if wpn then
		for _, w in wpn:GetDescendants() do
			if w:IsA("Weld") and w.Part0 == wpn and w.Part1 then
				w.Part1.CFrame = (wpn :: BasePart).CFrame * w.C0
			end
		end
	end
	-- let the cloth settle, then keep that shape in the bones
	local cloth = require((game:GetService("StarterPlayer") :: any).StarterPlayerScripts.Belltide.Cloth:Clone()) :: any
	local c = cloth.new(m)
	if c then
		c.waist, c.capes = {}, {}
		for _ = 1, 90 do
			c:step(1 / 60)
		end
		for _, b in m:GetDescendants() do
			if b:IsA("Bone") then
				b.CFrame *= b.Transform
				b.Transform = CFrame.identity
			end
		end
	end
	m.Name = "Statue"
	m:SetAttribute("Rig", rig)
	m:SetAttribute("WeaponName", weapon)
	m:SetAttribute("ShowScale", scale)
	return m
end
return K
