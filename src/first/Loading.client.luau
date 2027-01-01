-- The first thing anybody sees. It loads the game for real, one asset at a time, and says what it is doing and how long is left.
local RF = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local CP = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local me = Players.LocalPlayer
local rgb, D2 = Color3.fromRGB, UDim2.fromOffset
local STORM, RING, GLOW, PETAL = "rbxassetid://120882767024338", "rbxassetid://100035976137747", "rbxassetid://138131691595750", "rbxassetid://90707691749908"
local GOLD, BONE = rgb(222, 184, 112), rgb(236, 228, 210)
local GOTH = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Medium)
local HALF = Vector2.new(0.5, 0.5)
local TIPS = {
	"The Great Bell stopped, and the world fell asleep. You are one of the few still awake.",
	"Roll through a swing, not away from it. The gap is behind the blade.",
	"Any ledge you can reach, you can climb. For a tall cliff, look for a gravestone or a wind lift.",
	"The tide closes twice each day. It never opens again until morning.",
	"Hit a friend who has fallen and they will get up. Hitting works. Nobody knows why.",
	"Break all three seals and the keeper of the camp must come out to meet you.",
	"Green pools rot. Go round them, or go through them fast.",
	"If you are tired, tell somebody. That is how all of this could have been avoided.",
	"Every sovereign has one wound the others do not. Try more than one element.",
	"A shrine bell mends you, fills your flasks and remembers where you stood.",
}

local gui = Instance.new("ScreenGui")
gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "BelltideLoading", true, 100, false
local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Active = true }, gui)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(14, 10, 30)), ColorSequenceKeypoint.new(0.55, rgb(34, 22, 58)), ColorSequenceKeypoint.new(1, rgb(8, 7, 14)) }) }, back)
local function pic(id, size, pos, col, tr, z)
	return make("ImageLabel", { Image = id, BackgroundTransparency = 1, AnchorPoint = HALF, Position = pos, Size = size, SizeConstraint = Enum.SizeConstraint.RelativeYY, ImageColor3 = col, ImageTransparency = tr, ZIndex = z or 1 }, back)
end
local storm = pic(STORM, UDim2.fromScale(1.9, 1.9), UDim2.fromScale(0.5, 0.36), rgb(255, 255, 255), 0.45)
local storm2 = pic(STORM, UDim2.fromScale(1.05, 1.05), UDim2.fromScale(0.5, 0.36), rgb(255, 224, 255), 0.6)
pic(GLOW, UDim2.fromScale(1.1, 1.1), UDim2.fromScale(0.5, 0.36), rgb(170, 110, 255), 0.45)
local ring = pic(RING, UDim2.fromScale(0.74, 0.74), UDim2.fromScale(0.5, 0.36), GOLD, 0.55, 2)
local ring2 = pic(RING, UDim2.fromScale(0.98, 0.98), UDim2.fromScale(0.5, 0.36), rgb(180, 140, 255), 0.7, 2)
local box = make("Frame", { AnchorPoint = HALF, Position = UDim2.fromScale(0.5, 0.5), Size = D2(1200, 860), BackgroundTransparency = 1, ZIndex = 5 }, back)
local fit = make("UIScale", {}, box)
local function label(str, y, h, px, col, font)
	return make("TextLabel", { Text = str, AnchorPoint = HALF, Position = UDim2.new(0.5, 0, 0, y), Size = D2(1000, h), TextSize = px, TextColor3 = col, Font = font or Enum.Font.Garamond, BackgroundTransparency = 1, TextStrokeTransparency = 0.6, ZIndex = 6 }, box)
end
-- the bell, cut from plain shapes
for _, q in { { 0, -30, 16, 16, 8 }, { 0, -8, 40, 38, 18 }, { 0, 12, 52, 20, 4 }, { 0, 25, 68, 8, 4 }, { 0, 36, 14, 14, 7 } } do
	local f = make("Frame", { AnchorPoint = HALF, Position = UDim2.new(0.5, q[1], 0, 212 + q[2]), Size = D2(q[3], q[4]), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 6 }, box)
	make("UICorner", { CornerRadius = UDim.new(0, q[5]) }, f)
end
local name = label("Belltide", 330, 160, 100, GOLD)
name.FontFace = GOTH
make("UIScale", { Scale = 1.4 }, name)
label("The Long Sleep", 420, 40, 32, BONE)
local tip = label(TIPS[1], 632, 60, 25, BONE)
tip.TextWrapped = true
local bar = make("Frame", { AnchorPoint = HALF, Position = UDim2.new(0.5, 0, 0, 712), Size = D2(720, 12), BackgroundColor3 = rgb(12, 10, 18), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 6 }, box)
make("UIStroke", { Color = rgb(150, 124, 78), Thickness = 1.2 }, bar)
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 7 }, bar)
make("UIGradient", { Color = ColorSequence.new(rgb(150, 104, 220), rgb(255, 255, 255)) }, fill)
local spark = make("ImageLabel", { Image = GLOW, BackgroundTransparency = 1, AnchorPoint = HALF, Position = UDim2.fromScale(1, 0.5), Size = D2(90, 90), ImageColor3 = rgb(255, 226, 170), ZIndex = 8 }, fill)
for x = 0, 1 do
	local d = make("Frame", { AnchorPoint = HALF, Position = UDim2.fromScale(x, 0.5), Size = D2(15, 15), Rotation = 45, BackgroundColor3 = rgb(24, 20, 26), BorderSizePixel = 0, ZIndex = 9 }, bar)
	make("UIStroke", { Color = GOLD, Thickness = 1.5 }, d)
end
local function side(x, align, col)
	return make("TextLabel", { AnchorPoint = Vector2.new(x, 0), Position = UDim2.new(x, 0, 0, 22), Size = D2(400, 26), Text = "", TextSize = 21, TextColor3 = col, Font = Enum.Font.Garamond, TextXAlignment = align, BackgroundTransparency = 1, ZIndex = 6 }, bar)
end
local doing, left = side(0, Enum.TextXAlignment.Left, BONE), side(1, Enum.TextXAlignment.Right, GOLD)
local skip = make("TextButton", { Text = "Skip and load the rest while you play", AnchorPoint = HALF, Position = UDim2.new(0.5, 0, 0, 800), Size = D2(400, 38), TextSize = 21, Font = Enum.Font.Garamond, TextColor3 = BONE, BackgroundColor3 = rgb(24, 22, 30), BackgroundTransparency = 0.2, Visible = false, ZIndex = 6 }, box)
make("UIStroke", { Color = rgb(150, 124, 78), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, skip)
gui.Parent = me:WaitForChild("PlayerGui")
RF:RemoveDefaultLoadingScreen()

-- petals drift past
local petals = {}
for i = 1, 16 do
	petals[i] = { o = pic(PETAL, UDim2.fromScale(0.03, 0.03), UDim2.fromScale(0, 0), rgb(216, 170, 255), 0.3, 3), x = math.random(), y = math.random(), v = 0.03 + math.random() * 0.05, r = math.random() * 360, s = 0.4 + math.random() * 0.9 }
end
local t0 = os.clock()
local goal, shown, done, stage = 0, 0, false, "Finding the island"
local count, total = 0, 0
local con
con = RunService.RenderStepped:Connect(function(dt)
	local t = os.clock() - t0
	local v = back.AbsoluteSize
	fit.Scale = math.clamp(math.min(v.Y / 860, v.X / 1100), 0.4, 1.8)
	storm.Rotation, storm2.Rotation, ring.Rotation, ring2.Rotation = -t * 3, -t * 7, t * 5, -t * 2.4
	shown += (goal - shown) * math.min(1, dt * 5)
	fill.Size = UDim2.fromScale(shown, 1)
	spark.ImageTransparency = 0.35 + 0.15 * math.sin(t * 5)
	doing.Text = stage .. (if total > 0 then "   " .. count .. " / " .. total else "")
	local pct = math.floor(shown * 100 + 0.5)
	if done then
		left.Text = "Ready"
	elseif total > 0 and count > 12 then -- from how fast the last pieces came in
		local s = (os.clock() - t0) * (1 - goal) / math.max(goal, 0.05)
		left.Text = pct .. "%   about " .. (if s < 1.5 then "1 second" else math.ceil(s) .. " seconds") .. " left"
	else
		left.Text = pct .. "%"
	end
	skip.Visible = t > 12 and not done
	for _, p in petals do
		p.y += p.v * dt
		p.x += p.v * 0.5 * dt
		if p.y > 1.05 then
			p.y, p.x = -0.05, math.random() * 1.1 - 0.1
		end
		p.o.Position = UDim2.fromScale(p.x + 0.012 * math.sin(t + p.r), p.y)
		p.o.Rotation, p.o.Size = p.r + t * 40 * p.s, UDim2.fromScale(0.03 * p.s, 0.03 * p.s * math.abs(math.cos(t * p.s + p.r)) + 0.004)
	end
end)
task.spawn(function()
	local i = math.random(#TIPS)
	while gui.Parent do
		tip.Text = TIPS[i]
		TweenService:Create(tip, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
		task.wait(4.6)
		TweenService:Create(tip, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
		task.wait(0.45)
		i = i % #TIPS + 1
	end
end)

local skipped = false
skip.Activated:Connect(function()
	skipped = true
end)
task.spawn(function() -- the map itself arrives first; Roblox does not say how much of it is left, so this part only creeps
	while not game:IsLoaded() do
		goal = math.min(0.14, goal + 0.004)
		task.wait(0.1)
	end
end)
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local RS = game:GetService("ReplicatedStorage")
local Assets = RS:WaitForChild("Assets")
local hall = workspace:WaitForChild("Hall", 20)
-- one of each different mesh and picture, in the order they are needed
local seen, jobs = {}, {}
local function gather(what, root, limit)
	local n = 0
	for _, x in if root then root:GetDescendants() else {} do
		local id = if x:IsA("MeshPart") then x.MeshId elseif x:IsA("Shirt") then x.ShirtTemplate elseif x:IsA("Pants") then x.PantsTemplate elseif x:IsA("Decal") then x.Texture elseif x:IsA("Sound") then x.SoundId else nil
		if id and id ~= "" and not seen[id] then
			seen[id] = true
			n += 1
			table.insert(jobs, { what, x })
			if limit and n >= limit then
				break
			end
		end
	end
end
for _, v in Assets.Fx:GetAttributes() do
	table.insert(jobs, { "Lighting the fires", v })
end
gather("Opening the Hall of Oaths", hall)
gather("Sharpening the blades", Assets:FindFirstChild("Weapons"))
gather("Dressing the oathsworn", Assets:FindFirstChild("Heroes"))
gather("Lighting the lanterns", Assets:FindFirstChild("Folk"))
gather("Waking the drowned", Assets:FindFirstChild("Rigs"))
gather("Growing the violet tree", Assets:FindFirstChild("NightTree"))
gather("Raising the island", workspace:FindFirstChild("World"))
gather("Tuning the bells", game:GetService("SoundService"))
total = #jobs
local from = math.max(goal, 0.15)
local at, idle = 0, 0
for _ = 1, 10 do
	task.spawn(function()
		while at < total and not skipped do
			at += 1
			local j = jobs[at]
			stage = j[1]
			pcall(CP.PreloadAsync, CP, { j[2] })
			count += 1
			goal = from + (1 - from) * count / total
		end
		idle += 1
	end)
end
local seen, seenAt = 0, os.clock()
while idle < 10 and not skipped and os.clock() - t0 < 60 do
	task.wait(0.05)
	if count ~= seen then
		seen, seenAt = count, os.clock()
	elseif count > total * 0.95 and os.clock() - seenAt > 2 then -- one last piece that never answers must not keep anybody at the door
		break
	end
end
while os.clock() - t0 < 2.4 do -- long enough to be read, never longer than it needs
	task.wait()
end
goal, done, stage, total = 1, true, "The bell is ringing", 0
task.wait(0.7)
me:SetAttribute("Loaded", true)
for _, x in gui:GetDescendants() do
	local q = if x:IsA("ImageLabel") then { ImageTransparency = 1 } elseif x:IsA("TextLabel") or x:IsA("TextButton") then { TextTransparency = 1, TextStrokeTransparency = 1, BackgroundTransparency = 1 } elseif x:IsA("Frame") then { BackgroundTransparency = 1 } elseif x:IsA("UIStroke") then { Transparency = 1 } else nil
	if q then
		TweenService:Create(x, TweenInfo.new(0.9), q):Play()
	end
end
con:Disconnect()
task.wait(1)
gui:Destroy()
-- if the game itself never got up, say so in plain words. A black screen tells nobody anything
local wait0 = os.clock()
while not me:GetAttribute("Up") and os.clock() - wait0 < 20 do
	task.wait(0.25)
end
if not me:GetAttribute("Up") then
	local why = ""
	for _, m in game:GetService("LogService"):GetLogHistory() do
		if m.messageType == Enum.MessageType.MessageError then
			why = m.message
			break
		end
	end
	local s = make("ScreenGui", { Name = "BelltideStuck", IgnoreGuiInset = true, DisplayOrder = 101, ResetOnSpawn = false })
	local f = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(12, 10, 20), BorderSizePixel = 0 }, s)
	make("TextLabel", { AnchorPoint = HALF, Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromScale(0.8, 0.3), BackgroundTransparency = 1, Font = Enum.Font.Garamond, TextSize = 28, TextWrapped = true, TextColor3 = BONE,
		Text = "Belltide did not start. Please leave and come back in.\n\nIf it happens again, send us this line:\n" .. (if why == "" then "no error was written down" else why:sub(1, 300)) }, f)
	s.Parent = me:WaitForChild("PlayerGui")
end
