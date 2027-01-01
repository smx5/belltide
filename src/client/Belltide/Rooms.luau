-- Knowing where you are without a sign on the wall: the name of a place comes up quietly as you walk in and goes away
-- again, and every place in the hall sounds like itself.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local Audio = require(script.Parent:WaitForChild("Audio"))
local me = Players.LocalPlayer
local state = RS:WaitForChild("RunState")
local V3 = Vector3.new
local O = D.Hall.origin
local Rooms = { here = nil }

------------------------------------------------------------------- the name
local card, title, line
local function build()
	local g = Instance.new("ScreenGui")
	g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder = "PlaceName", false, true, 2
	local s = Instance.new("UIScale")
	s.Parent = g
	Rooms.scale = s
	card = Instance.new("Frame")
	card.AnchorPoint, card.Position, card.Size, card.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.235), UDim2.fromOffset(700, 60), 1
	card.Parent = g
	title = Instance.new("TextLabel")
	title.BackgroundTransparency, title.Size, title.Text = 1, UDim2.new(1, 0, 0, 40), ""
	title.Font, title.TextSize, title.TextColor3 = Enum.Font.Garamond, 34, D.Colors.bone
	title.TextStrokeColor3, title.TextTransparency, title.TextStrokeTransparency = Color3.fromRGB(8, 8, 14), 1, 1
	title.Parent = card
	line = Instance.new("Frame")
	line.AnchorPoint, line.Position, line.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 44), UDim2.fromOffset(0, 1)
	line.BackgroundColor3, line.BorderSizePixel, line.BackgroundTransparency = D.Colors.gold, 0, 1
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
	fade.Parent = line
	line.Parent = card
	g.Parent = me:WaitForChild("PlayerGui")
end
local function tween(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Sine), props):Play()
end
local turn = 0
function Rooms.say(name)
	if not card then
		build()
	end
	local v = workspace.CurrentCamera.ViewportSize
	Rooms.scale.Scale = math.clamp(math.min(v.Y / 760, v.X / 1100), 0.55, 1.7)
	turn += 1
	local n = turn
	title.Text = name
	line.Size = UDim2.fromOffset(0, 1)
	tween(title, 0.7, { TextTransparency = 0.08, TextStrokeTransparency = 0.65 })
	tween(line, 1.1, { BackgroundTransparency = 0.2, Size = UDim2.fromOffset(260, 1) })
	task.delay(2.3, function()
		if n == turn then
			tween(title, 1, { TextTransparency = 1, TextStrokeTransparency = 1 })
			tween(line, 1, { BackgroundTransparency = 1 })
		end
	end)
end

------------------------------------------------------------------- where am I
local function inside(r, q)
	if q.Y < -14 or q.Y > (r.top or 24) then
		return false
	elseif r.half then
		return math.abs(q.X - r.at.X) < r.half.X and math.abs(q.Z - r.at.Z) < r.half.Z
	end
	return (q.X - r.at.X) ^ 2 + (q.Z - r.at.Z) ^ 2 < r.r * r.r
end
function Rooms.at(pos) -- the place this spot belongs to: { id, name, ... } or nil
	if me:GetAttribute("Hall") then
		for _, r in D.Rooms do
			if inside(r, pos - O) then
				return r
			end
		end
	elseif state:GetAttribute("Phase") == "day" and not me:GetAttribute("Test") and not me:GetAttribute("Dream") then
		local best, bd = nil, 1
		for id, p in D.Realm.active(state:GetAttribute("Shift")) do
			local k = ((pos.X - p.x) ^ 2 + (pos.Z - p.z) ^ 2) / (p.r * p.r)
			if k < bd then
				best, bd = p, k
				best.id = id
			end
		end
		if best then
			best.name = best.name or best.title:lower():gsub("(%a)([%w']*)", function(a, b)
				return a:upper() .. b
			end):gsub(" Of ", " of "):gsub(" The ", " the ")
		end
		return best
	end
	return nil
end

------------------------------------------------------------------- how it sounds
local eq, knobs = nil, { LowGain = 0, MidGain = 0, HighGain = 0 }
local function soundOf(r)
	local s = r and r.sound or {}
	if not eq then
		local g = SoundService:FindFirstChild("Belltide")
		if not g then
			return
		end
		eq = Instance.new("EqualizerSoundEffect")
		eq.Name = "Room"
		eq.LowGain, eq.MidGain, eq.HighGain = 0, 0, 0
		eq.Parent = g
	end
	for k in knobs do
		knobs[k] = s[k] or 0
	end
	tween(eq, 0.8, knobs)
	SoundService.AmbientReverb = Enum.ReverbType[s.reverb or "NoReverb"]
end
-- the hall has no tune anybody wrote down: the small bell and the wind find one between them, a note at a time
local NOTES, step = { 1, 9 / 8, 5 / 4, 3 / 2, 5 / 3, 2 }, 1
local nextNote, nextCrack, nextDrip = 0, 0, 0
local FLAMES = { V3(0, 5, 0), V3(27, 3, 47) }
local BOWL = V3(-26, 2, -26)
local function murmur(t, q)
	if t > nextNote then
		step = math.clamp(step + math.random(-2, 2), 1, #NOTES)
		nextNote = t + (if math.random() < 0.35 then 1.1 else math.random(40, 90) / 10)
		Audio.play("bell2", O + V3(0, 9, -50), 0.62 * NOTES[step], 0.2)
	end
	if t > nextCrack then
		nextCrack = t + math.random(8, 55) / 100
		for _, f in FLAMES do
			if (q - f).Magnitude < 46 and math.random() < 0.7 then
				Audio.play("wood", O + f, 2.4 + math.random() * 2.2, 0.05 + 0.07 * math.random())
			end
		end
	end
	if t > nextDrip then
		nextDrip = t + math.random(12, 42) / 10
		if (q - BOWL).Magnitude < 44 then
			Audio.play("splash", O + BOWL, 2.9 + math.random() * 0.7, 0.1)
		end
	end
end

------------------------------------------------------------------- the round
local shown, since, was, last, busy = {}, 0, nil, 0, nil
function Rooms.quiet(f) -- f() says whether something louder is on the screen
	busy = f
end
function Rooms.step()
	local t = os.clock()
	if t - last < 0.15 then
		return
	end
	last = t
	local c = me.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local r = Rooms.at(root.Position)
	Rooms.here = r
	if r ~= was then
		was, since = r, t
		soundOf(r)
	end
	if card and title.Text ~= "" and busy and busy() then -- something louder has come up: get out of its way
		title.Text = ""
		turn += 1
		tween(title, 0.2, { TextTransparency = 1, TextStrokeTransparency = 1 })
		tween(line, 0.2, { BackgroundTransparency = 1 })
	end
	if r and r.name and t - since > 0.45 and not (busy and busy()) and t - (shown[r.id] or -1e9) > 60 then
		Rooms.say(r.name)
	end
	if r and r.name and t - since > 0.45 then
		shown[r.id] = t -- counted from when you were last there
	end
	if me:GetAttribute("Hall") then
		murmur(t, root.Position - O)
	end
end
RunService.Heartbeat:Connect(Rooms.step)
return Rooms
