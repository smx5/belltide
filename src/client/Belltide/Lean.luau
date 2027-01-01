-- Keeps the game smooth on slower machines. It watches the frame rate, and when the device is struggling it puts small
-- details away one step at a time: first the shadows of little things and half the grass, then the rest of both.
local RunService = game:GetService("RunService")
local me = game:GetService("Players").LocalPlayer
local Cover = require(script.Parent:WaitForChild("Cover"))
local Lean = { level = 0 }
local STEPS = { [0] = { size = 0, grass = 1, sparks = 1 }, { size = 7, grass = 0.55, sparks = 0.7 }, { size = 24, grass = 0, sparks = 0.35 } }
local dark, rates, job = {}, {}, 0 -- what was put away, and what every spark emitter gave before
local function set(level)
	Lean.level = level
	job += 1
	local mine, s = job, STEPS[level]
	Cover.share(s.grass)
	task.spawn(function() -- a few hundred things a frame, so the change itself is never felt
		local n = 0
		local function breathe()
			n += 1
			if n % 700 == 0 then
				task.wait()
			end
			return job == mine
		end
		for p in dark do
			if not breathe() then
				return
			end
			if not p.Parent then
				dark[p] = nil
			elseif p.Size.Magnitude >= s.size then
				p.CastShadow = true
				dark[p] = nil
			end
		end
		for _, name in { "World", "Hall", "Spire" } do
			local place = workspace:FindFirstChild(name)
			for _, d in place and (s.size > 0 or next(rates)) and place:GetDescendants() or {} do
				if not breathe() then
					return
				end
				if d:IsA("BasePart") then
					if d.CastShadow and d.Size.Magnitude < s.size then
						d.CastShadow = false
						dark[d] = true
					end
				elseif d:IsA("ParticleEmitter") then
					rates[d] = rates[d] or d.Rate
					d.Rate = rates[d] * s.sparks
				end
			end
		end
	end)
end
-- what the player chose in the settings. 0 is automatic
local frames, since, slow, wait_ = 0, os.clock(), 0, 12
local function choice()
	local v = me:GetAttribute("P_oLook") or 0
	slow, wait_ = 0, 12
	local want = if v == 0 then Lean.level else v - 1
	if want ~= Lean.level then
		set(want)
	end
end
me:GetAttributeChangedSignal("P_oLook"):Connect(choice)
choice()
RunService.Heartbeat:Connect(function()
	frames += 1
	local t = os.clock()
	if t - since < 4 then
		return
	end
	local fps = frames / (t - since)
	frames, since = 0, t
	wait_ -= 4
	if wait_ > 0 or (me:GetAttribute("P_oLook") or 0) ~= 0 or Lean.level >= 2 then
		return
	end
	slow = if fps < 36 and fps > 2 then slow + 1 else 0 -- under 2 is a window left in the background
	if slow >= 3 then
		slow, wait_ = 0, 12
		set(Lean.level + 1)
	end
end)
return Lean
