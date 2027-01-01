-- Putting a weapon into a hand and a colour onto clothes. The server does it for everybody; the test zone does it for the figures it shows.
local RS = game:GetService("ReplicatedStorage")
local D = require(script.Parent.Data)
local Rig = require(script.Parent.Rig)
local Equip = {}

-- a wash of colour over clothes and trim. Skin, faces, weapons and anything that glows are left alone
function Equip.dye(m, c, k)
	for _, b in m:GetDescendants() do
		if b:IsA("Shirt") or b:IsA("Pants") then
			b.Color3 = Color3.new(1, 1, 1):Lerp(c, k)
		elseif b:IsA("BasePart") and b.Name == "Trim" and b.Material ~= Enum.Material.Neon then
			b.Color = b.Color:Lerp(c, k)
		end
	end
end

-- weld a weapon to a rig so the blade runs forward out of the fist
function Equip.equip(model, weaponName, scale)
	for _, n in { "Weapon", "Weapon2" } do
		local old = model:FindFirstChild(n)
		if old then
			old:Destroy()
		end
	end
	local src = RS.Assets.Weapons:FindFirstChild(weaponName)
	local def = D.Weapons[weaponName] or { stance = if weaponName:find("Bow") then "bow" else "" } -- boss weapons have art but no stats
	if not src then
		return
	end
	local _, C = Rig.calibrate(model)
	if def.twin then -- the second blade first, so the one in the right hand is the last word on everything
		Equip.hold(model, src, def, scale, C, true).Name = "Weapon2"
	end
	return Equip.hold(model, src, def, scale, C, def.stance == "bow")
end
function Equip.hold(model, src, def, scale, C, left)
	local hand = model:FindFirstChild(if left then "LeftHand" else "RightHand")
	if not hand then
		return
	end
	local w = src:Clone()
	w.Name = "Weapon"
	local k = scale * (def.size or 1)
	local parts = w:GetChildren()
	for _, p in parts do
		local rel = src.CFrame:ToObjectSpace(p.CFrame)
		p.Size *= k
		for _, b in p:GetDescendants() do
			if b:IsA("Bone") then
				b.CFrame = b.CFrame.Rotation + b.CFrame.Position * k
			end
		end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
		local wd = Instance.new("Weld")
		wd.Part0, wd.Part1 = w, p
		wd.C0 = CFrame.new(rel.Position * k) * rel.Rotation
		wd.Parent = p
	end
	w.Size *= k
	w.Anchored, w.CanCollide, w.CanQuery, w.CanTouch, w.Massless = false, false, false, false, true
	local inv = (if left then C.LW else C.RW):Inverse()
	local at = hand:FindFirstChild(if left then "LeftGripAttachment" else "RightGripAttachment")
	local c0 = CFrame.new(at and at.Position or Vector3.zero) * inv * CFrame.Angles(math.rad(-90), 0, 0)
	c0 *= CFrame.Angles(0, math.rad(if def.stance == "bow" then 0 else 90), 0)
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1, weld.C0 = hand, w, c0
	weld.Parent = w
	local tip, hilt = Instance.new("Attachment"), Instance.new("Attachment")
	tip.Name, hilt.Name = "Tip", "Hilt"
	tip.Position = Vector3.new(0, (src:GetAttribute("Tip") or 4) * k, 0)
	hilt.Position = Vector3.new(0, 0.9 * k, 0)
	tip.Parent, hilt.Parent = w, w
	w.Parent = model
	model:SetAttribute("Stance", def.stance)
	return w
end

return Equip
