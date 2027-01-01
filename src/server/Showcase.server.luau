-- Swaps each posed statue on the stands for a living one: idle animation, moving cloth, effects.
local RS = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent:WaitForChild("Game"):WaitForChild("Ctx"))
local folder = workspace:WaitForChild("Showcase")
for _, st in folder:GetChildren() do
	if st.Name ~= "Statue" then
		continue
	end
	local m = RS.Assets.Rigs[st:GetAttribute("Rig")]:Clone()
	local at = st:GetPivot()
	m.Name = "Living"
	m:ScaleTo(st:GetAttribute("ShowScale"))
	Ctx.equip(m, st:GetAttribute("WeaponName"), st:GetAttribute("ShowScale"))
	m:SetAttribute("Stance", st:GetAttribute("Stance"))
	m:SetAttribute("Showcase", true)
	local hum, root = m:FindFirstChildOfClass("Humanoid"), m.HumanoidRootPart
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.BreakJointsOnDeath, hum.EvaluateStateMachine = false, false
	root.Anchored = true
	m:PivotTo(at)
	st:Destroy()
	m.Parent = folder
	m:AddTag("Rig")
end
