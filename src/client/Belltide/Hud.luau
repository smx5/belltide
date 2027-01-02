-- Interface: vitals, boss bar, map, prompts, cards, menus.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CS = game:GetService("CollectionService")
local Shared = RS:WaitForChild("Shared")
local D = require(Shared:WaitForChild("Data"))
local Map = require(Shared:WaitForChild("MapData"))
local Audio = require(script.Parent.Audio)
local me = Players.LocalPlayer
local state = RS:WaitForChild("RunState")
local C = D.Colors
local rgb = Color3.fromRGB

local H = { modal = nil, act = nil }
local SERIF, BODY = Enum.Font.Garamond, Enum.Font.GothamMedium
local GOTH = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Medium)

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function tween(o, t, p, s, d)
	local tw = TweenService:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end
local function frame(parent, pos, size, color, tr, anchor)
	return new("Frame", { Position = pos, Size = size, BackgroundColor3 = color or rgb(10, 10, 14), BackgroundTransparency = tr or 0, BorderSizePixel = 0, AnchorPoint = anchor or Vector2.zero }, parent)
end
-- one family, seven sizes. Small words are set a little heavier so they stay readable
local SIZES = { 16, 18, 20, 24, 28, 34, 50 }
local GARA = Font.fromEnum(SERIF).Family -- there is no Garamond.json: a wrong name here quietly turns every word plain
local function face(px)
	return Font.new(GARA, if px <= 20 then Enum.FontWeight.SemiBold else Enum.FontWeight.Medium)
end
local function snap(px)
	if px > 50 then
		return px
	end
	local best = 16
	for _, s in SIZES do
		if math.abs(s - px) < math.abs(best - px) then
			best = s
		end
	end
	return best
end
local hud -- words over the world get a dark edge; words on a panel do not need one
local function text(parent, str, pos, size, px, color, font, align, anchor)
	px = snap(px)
	local over = parent == hud or hud and parent:IsDescendantOf(hud)
	local t = new("TextLabel", { Text = str, Position = pos, Size = size, TextSize = px, TextColor3 = color or C.bone, BackgroundTransparency = 1, TextXAlignment = align or Enum.TextXAlignment.Center, AnchorPoint = anchor or Vector2.zero, TextStrokeTransparency = if over then 0.55 else 1, TextStrokeColor3 = rgb(8, 7, 12) }, parent)
	if font == BODY then
		t.Font = BODY
	else
		t.FontFace = face(px)
	end
	return t
end
local function round(o, r)
	return new("UICorner", { CornerRadius = r or UDim.new(1, 0) }, o)
end
local function stroke(o, color, th, tr)
	return new("UIStroke", { Color = color, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function diamond(parent, pos, px, color, fill)
	local f = frame(parent, pos, UDim2.fromOffset(px, px), fill or rgb(14, 14, 18), 0.1, Vector2.new(0.5, 0.5))
	f.Rotation = 45
	stroke(f, color, 1.5)
	return f
end
local function rule(parent, y, w) -- ornamental divider
	local f = frame(parent, UDim2.new(0.5, 0, y[1], y[2]), UDim2.fromOffset(w, 1), C.gold, 0, Vector2.new(0.5, 0.5))
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, f)
	diamond(f, UDim2.fromScale(0.5, 0.5), 7, C.gold, C.gold)
	return f
end

-- soft dark band behind words that float over the world
local function band(parent, size, pos, tr)
	local f = frame(parent, pos or UDim2.fromScale(0.5, 0.5), size, rgb(6, 6, 12), tr or 0.35, Vector2.new(0.5, 0.5))
	f.ZIndex = 0
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.1), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) }) }, f)
	return f
end
-- the frame every panel wears: one fine gilt line above and one below, each fading to nothing at its ends
local function hair(parent, y, w, color, tr)
	local f = frame(parent, UDim2.new(0.5, 0, y, 0), UDim2.new(w or 1, 0, 0, 1), color or rgb(206, 170, 106), tr or 0, Vector2.new(0.5, 0.5))
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0.25), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.78, 0.25), NumberSequenceKeypoint.new(1, 1) }) }, f)
	return f
end

local pg = me:WaitForChild("PlayerGui")
local function screen(name, order)
	local s = new("ScreenGui", { Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, pg)
	local sc = new("UIScale", {}, s)
	local function fit()
		local v = workspace.CurrentCamera.ViewportSize
		if UIS.PreferredInput == Enum.PreferredInput.Touch then -- a phone is held close but it is small: fewer things, drawn larger
			sc.Scale = math.clamp(if order == 1 then math.min(v.Y / 560, v.X / 1000) else math.min(v.Y / 735, v.X / 1290), 0.5, 1.7)
		else
			sc.Scale = math.clamp(math.min(v.Y / 860, v.X / 1280), 0.5, 1.7)
		end
	end
	fit()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	UIS:GetPropertyChangedSignal("PreferredInput"):Connect(fit)
	return s
end
hud = screen("BelltideHud", 1)
local over = screen("BelltideOver", 5)
local menu = screen("BelltideMenu", 10)
H.gui = hud
hud.Enabled = false

------------------------------------------------------------------- vitals
local function bar(parent, x, y, w, h, color)
	local bg = frame(parent, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rgb(6, 6, 10), 0.4)
	round(bg, UDim.new(0, 2))
	local edge = stroke(bg, rgb(0, 0, 0), 1, 0.5)
	local lag = frame(bg, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), rgb(236, 206, 122), 0.1)
	local fill = frame(bg, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), color)
	round(lag, UDim.new(0, 2))
	round(fill, UDim.new(0, 2))
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(168, 168, 168)) }, fill)
	return { bg = bg, edge = edge, fill = fill, lag = lag, v = 1, l = 1 }
end
-- the painted pieces of the fight screen, "Ink and moonlight". All white, to be tinted, but for the potion and the wash
local ART = {
	health = "rbxassetid://78076204265753", mana = "rbxassetid://136690260042141", stamina = "rbxassetid://89139957567887",
	ring = "rbxassetid://134553806462596", mark = "rbxassetid://96344596002596", bell = "rbxassetid://78681706544434", potion = "rbxassetid://71954083923170",
	sword = "rbxassetid://106236216046328", wash = "rbxassetid://87599314872592", ornament = "rbxassetid://81274970031194",
}
local IVORY, MOONGOLD = rgb(240, 234, 218), rgb(255, 222, 150)
local function art(parent, name, pos, size, color, tr, anchor)
	return new("ImageLabel", { Image = ART[name], Position = pos, Size = size, ImageColor3 = color or rgb(255, 255, 255), ImageTransparency = tr or 0, BackgroundTransparency = 1, AnchorPoint = anchor or Vector2.new(0.5, 0.5) }, parent)
end
local function washOf(parent, pos, size, tr) -- the soft dark behind a row, faded to nothing before the picture ends so it leaves no line
	local w = art(parent, "wash", pos, size, nil, tr)
	w.ZIndex = 0
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1) }) }, w)
	return w
end
task.spawn(function()
	local list = {}
	for _, id in ART do
		table.insert(list, id)
	end
	game:GetService("ContentProvider"):PreloadAsync(list)
end)
-- a brush stroke that empties: the dark stroke stays, the coloured one sits in a window that narrows. Works with setBar like any bar
local function ink(parent, x, y, w, h, name, color, dark)
	local bg = frame(parent, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), nil, 1)
	local under = art(bg, name, UDim2.new(), UDim2.fromScale(1, 1), dark, 0.15, Vector2.zero)
	local function window(col)
		local f = frame(bg, UDim2.new(), UDim2.fromScale(1, 1), nil, 1)
		f.ClipsDescendants = true
		return f, art(f, name, UDim2.new(), bg.Size, col, 0, Vector2.zero)
	end
	local lag, lagI = window(rgb(236, 206, 122))
	local fill, fillI = window(color)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 255, 255)), ColorSequenceKeypoint.new(0.45, rgb(232, 232, 232)), ColorSequenceKeypoint.new(1, rgb(132, 132, 140)) }) }, fillI)
	bg:GetPropertyChangedSignal("Size"):Connect(function() -- the stroke keeps its full length inside the window
		lagI.Size, fillI.Size = bg.Size, bg.Size
	end)
	return { bg = bg, fill = fill, lag = lag, v = 1, l = 1, under = under, ink = fillI }
end
-- the fight screen is one row along the bottom: flask, skill, life, ultimate, weapon. ROW is the height of its middle
local ROW = -102
local rowWash = washOf(hud, UDim2.new(0.5, 0, 1, ROW + 5), UDim2.fromOffset(1385, 275), 0.05)
rowWash.Visible = false
local vit = frame(hud, UDim2.new(0.5, 0, 1, ROW), UDim2.fromOffset(478, 90), nil, 1, Vector2.new(0.5, 0.5))
local hpBar = ink(vit, 0, -5, 478, 43, "health", rgb(196, 26, 34), rgb(40, 14, 18))
local hpText = text(hpBar.bg, "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 20, C.bone, SERIF)
hpText.ZIndex = 4
local mnBar = ink(vit, 17, 42, 444, 24, "mana", rgb(104, 156, 226), rgb(16, 24, 40))
local stBar = ink(vit, 30, 72, 418, 17, "stamina", rgb(96, 186, 122), rgb(14, 30, 22))
-- out of breath: the whole stroke turns a dull red and beats until enough is back. A press that cannot be answered shakes it
local GREEN, DEEP, SPENT = rgb(96, 186, 122), rgb(14, 30, 22), rgb(186, 62, 50)
local spentK, shakeT = 0, -9
function H.breathless()
	shakeT = os.clock()
end
local function stepBreath(dt)
	local on = me:GetAttribute("Spent") == true
	spentK = math.clamp(spentK + (if on then dt * 9 else -dt * 4), 0, 1)
	local beat = 0.5 + 0.5 * math.sin(os.clock() * 9)
	stBar.ink.ImageColor3 = GREEN:Lerp(SPENT:Lerp(rgb(232, 112, 84), beat * 0.6), spentK)
	stBar.under.ImageColor3 = DEEP:Lerp(rgb(70, 18, 18):Lerp(rgb(150, 40, 34), beat), spentK)
	stBar.under.ImageTransparency = 0.15 * (1 - spentK)
	local s = os.clock() - shakeT
	stBar.bg.Position = UDim2.fromOffset(30 + (if s < 0.28 then math.sin(s * 70) * 7 * (1 - s / 0.28) else 0), 72)
end
local weaponText = text(vit, "", UDim2.fromOffset(39, -30), UDim2.fromOffset(400, 22), 20, C.bone, SERIF)
-- who you are this run, bottom left: level, and the relics stacked above it
local corner = frame(hud, UDim2.new(0, 40, 1, -34), UDim2.fromOffset(150, 160), nil, 1, Vector2.new(0, 1))
local lvlCap = text(corner, "LEVEL", UDim2.new(0, 0, 1, -28), UDim2.fromOffset(64, 28), 18, rgb(200, 190, 170), SERIF, Enum.TextXAlignment.Left)
local lvl = text(corner, "1", UDim2.new(0, 68, 1, -32), UDim2.fromOffset(60, 34), 34, C.gold, SERIF, Enum.TextXAlignment.Left)
local relicRow = frame(corner, UDim2.new(0, 0, 1, -38), UDim2.fromOffset(140, 90), nil, 1, Vector2.new(0, 1))
local relicGrid = new("UIGridLayout", { CellSize = UDim2.fromOffset(22, 22), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom }, relicRow)

-- the round places
local slots = frame(hud, UDim2.new(0.5, 0, 1, ROW), UDim2.fromOffset(0, 0), nil, 1)
-- a key, in a small cap that grows with its word
local caps = {}
local function cap(parent, pos, kb, pad)
	local f = frame(parent, pos, UDim2.fromOffset(28, 26), rgb(10, 12, 16), 0.3, Vector2.new(0.5, 0.5))
	round(f, UDim.new(0, 5))
	stroke(f, rgb(200, 190, 170), 1, 0.5)
	f.ZIndex = 5
	local t = text(f, kb, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 18, C.bone, SERIF)
	table.insert(caps, { f = f, t = t, kb = kb, pad = pad })
	return f
end
local function stepCaps()
	for _, c in caps do
		local want = H.key(c.kb, c.pad)
		if c.t.Text ~= want then
			c.t.Text, c.f.Size = want, UDim2.fromOffset(18 + #want * 10, 26)
		end
	end
end
-- a brushed ring that runs round like a clock hand as the thing comes back: two halves, each showing its part of one circle
local function slot(x, px, color, kind, k, tint, kb, pad)
	local d = frame(slots, UDim2.fromOffset(x, 0), UDim2.fromOffset(px * 0.86, px * 0.86), rgb(8, 10, 16), 0.62, Vector2.new(0.5, 0.5))
	round(d)
	art(slots, "ring", UDim2.fromOffset(x, 0), UDim2.fromOffset(px, px), rgb(120, 116, 106), 0.62)
	local o = { d = d, color = color, halves = {}, strokes = {}, glow = {} }
	for i = 0, 1 do
		local half = frame(slots, UDim2.fromOffset(x + (i - 0.5) * (px * 0.5 + 5), 0), UDim2.fromOffset(px * 0.5 + 6, px + 12), nil, 1, Vector2.new(0.5, 0.5))
		half.ClipsDescendants, half.ZIndex = true, 2
		local st = art(half, "ring", UDim2.new(1 - i, i - 0.5, 0.5, 0), UDim2.fromOffset(px, px))
		o.strokes[i + 1] = st
		o.halves[i + 1] = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }) }, st)
	end
	for i = 1, 3 do
		local g = art(slots, "ring", UDim2.fromOffset(x, 0), UDim2.fromOffset(px + i * 6, px + i * 6), color, 1)
		g.Visible, g.ZIndex = false, 0
		o.glow[i] = g
	end
	o.ic = { art(d, kind, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(px * k, px * k), tint) }
	for _, p in o.ic do
		p.ZIndex = 3
	end
	o.t = text(d, "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 50, C.bone, SERIF)
	o.t.ZIndex = 6
	cap(slots, UDim2.fromOffset(x, px * 0.5 + 4), kb, pad)
	return o
end
local function fillSlot(o, v, ready, color)
	local deg = math.clamp(v, 0, 1) * 360
	o.halves[1].Rotation, o.halves[2].Rotation = math.max(deg, 180), math.min(deg, 180)
	color = color or o.color
	for _, st in o.strokes do
		st.ImageColor3 = if ready then color else color:Lerp(rgb(70, 72, 80), 0.45)
	end
	for _, p in o.ic do
		p.ImageTransparency = if ready then 0 else 0.68
	end
end
local sSkill = slot(-322, 146, IVORY, "mark", 0.8, IVORY, "C", "L2")
local sUlt = slot(322, 146, MOONGOLD, "bell", 0.56, rgb(255, 232, 180), "V", "Up")
local sFlask = slot(-456, 103, IVORY, "potion", 0.64, nil, "R", "X")
-- how many are left
local badge = frame(slots, UDim2.fromOffset(-456 + 40, 32), UDim2.fromOffset(32, 32), rgb(12, 14, 18), 0.05, Vector2.new(0.5, 0.5))
badge.ZIndex = 5
round(badge)
local badgeS = stroke(badge, sFlask.color, 2, 0)
sFlask.t:Destroy()
sFlask.t = text(badge, "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 24, C.bone, SERIF)
-- the weapon in hand, and the blue stone that lights when its art can be used
local tile = frame(slots, UDim2.fromOffset(448, 0), UDim2.fromOffset(115, 115), nil, 1, Vector2.new(0.5, 0.5))
local gemGlow = diamond(slots, UDim2.fromOffset(408, -42), 34, rgb(120, 158, 246), rgb(120, 158, 246))
gemGlow.BackgroundTransparency, gemGlow.ZIndex = 0.7, 4
gemGlow:FindFirstChildWhichIsA("UIStroke").Transparency = 0.75
local gem = diamond(slots, UDim2.fromOffset(408, -42), 24, rgb(10, 16, 24), rgb(255, 255, 255))
gem.BackgroundTransparency, gem.ZIndex = 0, 5
local gemS = gem:FindFirstChildWhichIsA("UIStroke")
gemS.Thickness = 2.5
new("UIGradient", { Rotation = 45, Color = ColorSequence.new(rgb(255, 255, 255), rgb(150, 160, 190)) }, gem)
cap(slots, UDim2.fromOffset(448, 77), "X", "L1 + R2")
local artLit, tileKey, tileArm = false, "", nil
local noManaT = 0
function H.noMana()
	if os.clock() - noManaT > 1.2 then
		H.note("Not enough mana. Land hits and dodge well to earn it back", rgb(150, 178, 246))
	end
	noManaT = os.clock()
end

-- tolls
local tollBox = frame(hud, UDim2.new(1, -36, 1, -26), UDim2.fromOffset(210, 34), nil, 1, Vector2.new(1, 1))
local tollText = text(tollBox, "0", UDim2.fromScale(0, 0), UDim2.new(1, -40, 1, 0), 34, C.bone, SERIF, Enum.TextXAlignment.Right)
diamond(tollBox, UDim2.new(1, -16, 0.5, 0), 16, C.gold, C.gold)
local tollGain = text(hud, "", UDim2.new(1, -44, 1, -146), UDim2.fromOffset(200, 26), 24, C.gold, SERIF, Enum.TextXAlignment.Right, Vector2.new(1, 0))
tollGain.TextTransparency = 1
tollGain.TextStrokeTransparency = 1
local tollAt = tollGain.Position
local canLevel = text(hud, "", UDim2.new(1, -44, 1, -226), UDim2.fromOffset(340, 20), 15, C.gold, SERIF, Enum.TextXAlignment.Right, Vector2.new(1, 0))

-- allies
local allies = frame(hud, UDim2.fromOffset(40, 40), UDim2.fromOffset(240, 200), nil, 1)
new("UIListLayout", { Padding = UDim.new(0, 10) }, allies)
local allyRows = {}

------------------------------------------------------------------- phase line
local phase = frame(hud, UDim2.new(0.5, 0, 0, 26), UDim2.fromOffset(420, 60), nil, 1, Vector2.new(0.5, 0))
local phaseB = band(phase, UDim2.fromOffset(380, 30), UDim2.new(0.5, 0, 0, 13), 0.7)
local phaseT = text(phase, "", UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 24), 20, C.gold)
local phaseC = text(phase, "", UDim2.fromOffset(0, 22), UDim2.new(1, 0, 0, 34), 32, C.bone)
phaseC:GetPropertyChangedSignal("Text"):Connect(function()
	local two = phaseC.Text ~= ""
	phaseB.Visible = two or phaseT.Text ~= ""
	phaseB.Size, phaseB.Position = UDim2.fromOffset(380, if two then 64 else 30), UDim2.new(0.5, 0, 0, if two then 29 else 13)
end)
phaseT:GetPropertyChangedSignal("Text"):Connect(function()
	phaseB.Visible = phaseT.Text ~= "" or phaseC.Text ~= ""
end)

-- one plain line: what to do now
local goalT = text(hud, "", UDim2.new(0.5, 0, 0, 90), UDim2.fromOffset(760, 24), 20, rgb(236, 224, 196), SERIF, nil, Vector2.new(0.5, 0))
goalT.RichText = true
------------------------------------------------------------------- boss bar
local boss = frame(hud, UDim2.new(0.5, 0, 0, 24), UDim2.fromOffset(640, 54), nil, 1, Vector2.new(0.5, 0))
local bossWash = washOf(boss, UDim2.new(0.5, 0, 0, 44), UDim2.fromOffset(930, 107), 0.2)
local bossName = text(boss, "", UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 32), 28, C.bone, SERIF)
local bossBar = ink(boss, 0, 31, 640, 26, "health", rgb(196, 26, 34), rgb(40, 14, 18))
for i = 0, 1 do -- a wrought point at each end, the left one turned round
	local o = art(boss, "ornament", UDim2.new(i, if i == 0 then -32 else 32, 0, 44), UDim2.fromOffset(77, 31), IVORY)
	if i == 0 then
		o.ImageRectOffset, o.ImageRectSize = Vector2.new(507, 0), Vector2.new(-507, 204)
	end
end
local bossDmg = text(boss, "", UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 32), 24, C.gold, SERIF, Enum.TextXAlignment.Right)
boss.Visible = false
local bossAcc, bossAccT = 0, 0

------------------------------------------------------------------- map
local function buildMap(parent, px)
	local g = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(16, 24, 36), BorderSizePixel = 0 }, parent)
	local body = frame(g, UDim2.fromScale(0, 0), UDim2.fromOffset(px, px), rgb(16, 24, 36), 1)
	new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://114386555394151" }, body)
	local m = { group = g, body = body, px = px, dots = {} }
	function m.at(x, z)
		return UDim2.fromScale((x + Map.span) / (2 * Map.span), (z + Map.span) / (2 * Map.span))
	end
	local function circle(color, th)
		local f = frame(body, UDim2.new(), UDim2.new(), color, 1, Vector2.new(0.5, 0.5))
		round(f)
		local s = stroke(f, color, th)
		return f
	end
	m.tide, m.nxt = circle(C.sea, 3), circle(C.bone, 2)
	-- places, roads and the changed quarter are redrawn whenever the sea changes the island
	local big = px < 1000
	local marks
	local taken = {}
	function m.block(a, b, c, d)
		table.insert(taken, { a, b, c, d, true })
	end
	-- a name beside its mark: under it, over it, right or left, wherever there is room. No room, no name
	function m.name(parent, x, z, str, color, size, off, keep)
		local sc = px / (2 * Map.span)
		local cx, cy, w, h = (x + Map.span) * sc, (z + Map.span) * sc, #str * size * 0.47 + 6, size + 1
		for _, q in { { -w / 2, off }, { -w / 2, -off - h }, { off + 3, -h / 2 }, { -off - 3 - w, -h / 2 } } do
			local x0, y0 = cx + q[1], cy + q[2]
			local free = x0 > 4 and x0 + w < px - 4 and y0 > 4 and y0 + h < px - 4
			for _, o in taken do
				free = free and (x0 > o[3] or x0 + w < o[1] or y0 > o[4] or y0 + h < o[2])
			end
			if free then
				table.insert(taken, { x0, y0, x0 + w, y0 + h, keep })
				return text(parent, str, UDim2.fromOffset(x0, y0), UDim2.fromOffset(w, h), size, color, SERIF)
			end
		end
		return nil
	end
	function m.fill()
		if marks then
			marks:Destroy()
		end
		marks = frame(body, UDim2.new(), UDim2.fromScale(1, 1), nil, 1)
		for i = #taken, 1, -1 do
			if not taken[i][5] then
				table.remove(taken, i)
			end
		end
		local id = state:GetAttribute("Shift")
		local s = D.Realm.Shifts[id or ""]
		local places = D.Realm.active(id)
		local k = px / (2 * Map.span)
		if s then
			frame(marks, UDim2.new(), UDim2.fromScale(1, 1), s.look.ground.Grass:Lerp(s.look.air, 0.25), 0.55) -- the whole island wears the dream's colour
			local f = frame(marks, m.at(s.x, s.z), UDim2.fromOffset(s.r * 2 * k, s.r * 2 * k), s.color, 0.72, Vector2.new(0.5, 0.5))
			round(f)
			stroke(f, s.color, 1.5, 0.3)
		end
		local function road(a, b)
			a, b = places[a], places[b]
			if a and b then
				local dx, dz = b.x - a.x, b.z - a.z
				local f = frame(marks, m.at((a.x + b.x) / 2, (a.z + b.z) / 2), UDim2.fromOffset(math.sqrt(dx * dx + dz * dz) * k, if big then 1.5 else 3), rgb(222, 198, 150), 0.6, Vector2.new(0.5, 0.5))
				f.Rotation = math.deg(math.atan2(dz, dx))
			end
		end
		for _, r in D.Realm.Roads do
			road(r[1], r[2])
		end
		for _, r in if s then s.roads else {} do
			road(r[1], r[2])
		end
		local gifts = {}
		for _, g in string.split(state:GetAttribute("Gifts") or "", ";") do
			local pid, kind, el = g:match("^(%w+):(%a+):(%a*)$")
			if pid then
				gifts[pid] = { kind, el }
			end
		end
		local later = {}
		if big then
			local sc = px / (2 * Map.span)
			for pid, p in places do -- names keep off every mark, not only off each other
				if gifts[pid] or p.kind ~= "font" and p.kind ~= "camp" and p.kind ~= "ruin" then
					local x, y, r_ = (p.x + Map.span) * sc, (p.z + Map.span) * sc, if p.big or p.kind == "field" then 12 else 9
					table.insert(taken, { x - r_, y - r_, x + r_, y + r_ })
				end
			end
		end
		for pid, p in places do
			local at = m.at(p.x, p.z)
			local g = gifts[pid]
			if g and H.pic then -- a place with something to give shows what it is
				local def, k_ = D.Gifts[g[1]], if p.big or p.kind == "field" then 1 else 0.74
				local boss_ = p.elite ~= nil or p.kind == "field"
				local f = frame(marks, at, UDim2.fromOffset(24 * k_, 24 * k_), rgb(16, 15, 22), 0.08, Vector2.new(0.5, 0.5))
				round(f)
				stroke(f, if g[2] ~= "" then D.Elements[g[2]].color elseif boss_ then rgb(232, 92, 84) else rgb(206, 196, 176), if boss_ then 2 else 1.2, 0.1)
				H.pic(f, UDim2.fromScale(0.5, 0.5), def.icon, def.color, 0.52 * k_, rgb(16, 15, 22))
				if big and (p.big or p.kind == "castle") then
					table.insert(later, p)
				end
			elseif p.kind == "field" then
				local f = frame(marks, at, UDim2.fromOffset(13, 13), rgb(160, 110, 230), 0.35, Vector2.new(0.5, 0.5))
				round(f)
				stroke(f, rgb(214, 186, 255), 1.5)
			elseif p.kind == "font" then
				local f = frame(marks, at, UDim2.fromOffset(8, 8), rgb(110, 236, 224), 0, Vector2.new(0.5, 0.5))
				round(f)
				stroke(f, rgb(14, 40, 44), 1)
			elseif p.kind == "rise" then
				diamond(marks, at, 8, rgb(150, 190, 255), rgb(60, 84, 150))
			elseif p.kind == "camp" then
				frame(marks, at, UDim2.fromOffset(6, 6), rgb(222, 110, 80), 0, Vector2.new(0.5, 0.5))
			elseif p.kind == "ruin" then
				frame(marks, at, UDim2.fromOffset(6, 6), rgb(170, 166, 160), 0, Vector2.new(0.5, 0.5))
			else
				diamond(marks, at, if p.kind == "castle" then 17 elseif p.tier >= 2 then 12 else 10, if p.elite then rgb(226, 90, 84) else C.gold, rgb(20, 18, 16))
				if big then
					table.insert(later, p)
				end
			end
		end
		table.sort(later, function(a, b)
			local x, y = (if a.kind == "castle" then 9 else 0) + (a.tier or 0), (if b.kind == "castle" then 9 else 0) + (b.tier or 0)
			return if x == y then a.title < b.title else x > y
		end)
		for _, p in later do
			local str = p.title:lower():gsub("^%l", string.upper):gsub(" (%l)(%l+)", function(a, b)
				return " " .. (if #b < 2 or b == "nd" or b == "he" then a else a:upper()) .. b
			end)
			m.name(marks, p.x, p.z, str, C.bone, 16, 13)
		end
	end
	m.fill()
	state:GetAttributeChangedSignal("Shift"):Connect(m.fill)
	state:GetAttributeChangedSignal("Gifts"):Connect(m.fill)
	H.fills = H.fills or {}
	table.insert(H.fills, m.fill)
	m.shrines = {}
	return m
end
local mini = frame(hud, UDim2.new(1, -40, 0, 40), UDim2.fromOffset(190, 190), rgb(10, 10, 14), 0, Vector2.new(1, 0))
round(mini)
stroke(mini, rgb(214, 184, 126), 1, 0.45)
local mm = buildMap(mini, 1400)
round(mm.group)
local bigWrap = frame(over, UDim2.new(0.5, 190, 0.5, 0), UDim2.fromOffset(716, 716), rgb(10, 10, 14), 0, Vector2.new(0.5, 0.5))
bigWrap.Visible = false
local bigVeil = frame(bigWrap, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(5, 5), rgb(5, 5, 9), 0.05, Vector2.new(0.5, 0.5))
bigVeil.ZIndex = -5
local bm = buildMap(bigWrap, 716)
local key = frame(bigWrap, UDim2.new(0, -40, 0, 0), UDim2.fromOffset(340, 700), nil, 1, Vector2.new(1, 0))
text(key, "WHERE TONIGHT", UDim2.new(), UDim2.fromOffset(340, 22), 18, C.gold, nil, Enum.TextXAlignment.Left)
text(key, "The Island", UDim2.fromOffset(0, 18), UDim2.fromOffset(340, 66), 60, C.bone, nil, Enum.TextXAlignment.Left).FontFace = GOTH
H.fills = H.fills or {}
local function mapKey() -- what each mark gives
	for i, q in { { "arms", "Weapons" }, { "relic", "Relics" }, { "boon", "Strength" }, { "mixed", "A choice of all three" } } do
		local g = D.Gifts[q[1]]
		local f = frame(key, UDim2.fromOffset(18, 128 + (i - 1) * 46), UDim2.fromOffset(34, 34), rgb(16, 15, 22), 0, Vector2.new(0.5, 0.5))
		round(f)
		stroke(f, g.color, 1.5, 0.3)
		H.pic(f, UDim2.fromScale(0.5, 0.5), g.icon, g.color, 0.72, rgb(16, 15, 22))
		text(key, q[2], UDim2.fromOffset(52, 114 + (i - 1) * 46), UDim2.fromOffset(280, 28), 22, C.bone, nil, Enum.TextXAlignment.Left)
	end
	for i, q in { { rgb(232, 92, 84), "Red edge: a captain or a field boss", 0.5 }, { rgb(110, 236, 224), "Healing font: one more flask", 0.5 }, { rgb(222, 110, 80), "Camp: a few foes and an item", 0 }, { rgb(150, 190, 255), "Spire: a riddle to open", 0 }, { C.gold, "Wayside bell: rest and level up", 0.5 } } do
		local f = frame(key, UDim2.fromOffset(18, 330 + (i - 1) * 34), UDim2.fromOffset(if i == 1 then 18 else 11, if i == 1 then 18 else 11), q[1], if i == 1 then 1 else 0, Vector2.new(0.5, 0.5))
		if q[3] > 0 then
			round(f)
		end
		if i == 1 then
			stroke(f, q[1], 2)
		end
		text(key, q[2], UDim2.fromOffset(52, 317 + (i - 1) * 34), UDim2.fromOffset(290, 26), 18, rgb(206, 198, 180), nil, Enum.TextXAlignment.Left)
	end
	text(key, "The bright ring is where the night will leave you standing", UDim2.fromOffset(0, 520), UDim2.fromOffset(320, 60), 18, rgb(160, 152, 138), nil, Enum.TextXAlignment.Left).TextWrapped = true
end
function H.toggleMap()
	if me:GetAttribute("Hall") then
		return
	end
	bigWrap.Visible = not bigWrap.Visible
end
local function arrow(m)
	local f = text(m.body, "▲", UDim2.new(), UDim2.fromOffset(20, 20), 17, rgb(255, 255, 255), BODY, nil, Vector2.new(0.5, 0.5))
	return f
end
mm.me, bm.me = arrow(mm), arrow(bm)
local function setCircle(f, m, x, z, r)
	f.Position = m.at(x, z)
	f.Size = UDim2.fromScale(r / Map.span, r / Map.span)
end

------------------------------------------------------------------- prompts, notes, numbers
local prompt = frame(hud, UDim2.new(0.5, 0, 0.67, 0), UDim2.fromOffset(420, 42), rgb(8, 8, 10), 0.3, Vector2.new(0.5, 0.5))
new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }) }, prompt)
local promptT = text(prompt, "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 22)
promptT.RichText = true
local promptS = text(prompt, "", UDim2.fromOffset(-100, 38), UDim2.new(1, 200, 0, 22), 18, rgb(214, 206, 188))
local promptB = band(prompt, UDim2.fromOffset(620, 28), UDim2.new(0.5, 0, 0, 50), 0.3)
promptS:GetPropertyChangedSignal("Text"):Connect(function()
	promptB.Visible = promptS.Text ~= ""
end)
promptB.Visible = false
prompt.Visible = false
function H.key(kb, pad)
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		return pad
	elseif UIS.PreferredInput == Enum.PreferredInput.Touch then
		return "Tap"
	end
	return kb
end
-- in one word, whether a weapon is worth this hero's time
function H.suits(weapon)
	local k = D.fits(me:GetAttribute("Hero") or "Blade", weapon)
	return if k > 0.9 then "Suits you well" elseif k > 0.72 then "You can use it" else "Hard for you to use"
end
function H.prompt(inst)
	if not inst then
		prompt.Visible = false
		return
	end
	prompt.Visible = true
	local label = inst:GetAttribute("Label") or ""
	local k = "<font color='#e8c680'>[" .. H.key("E", "Y") .. "]</font>  "
	if inst:GetAttribute("Kind") == "weapon" then
		local r = D.Rarity[inst:GetAttribute("Rarity")]
		local hero, lv = me:GetAttribute("Hero") or "Blade", me:GetAttribute("Level") or 1
		local mine = D.power(hero, lv, me:GetAttribute("Weapon") or "Sword", me:GetAttribute("Rarity") or 1)
		local deals = math.floor(D.power(hero, lv, inst:GetAttribute("Weapon"), inst:GetAttribute("Rarity")) + 0.5)
		local diff = deals - math.floor(mine + 0.5)
		promptT.Text = k .. "<font color='#" .. r.color:ToHex() .. "'>" .. label .. "</font>  " .. (if (inst:GetAttribute("Element") or "") ~= "" then "<font color='#beb49e'>" .. inst:GetAttribute("Element") .. "</font>  " else "") .. "<font color='" .. (if diff == 0 then "#beb49e'>" .. deals .. " damage, the same as yours" elseif diff > 0 then "#8fe08a'>" .. deals .. " damage, " .. diff .. " more than yours" else "#e07a72'>" .. deals .. " damage, " .. -diff .. " less than yours") .. "</font>"
	else
		promptT.Text = k .. label
	end
	promptS.Text = if inst:GetAttribute("Kind") == "weapon" then D.FamName[D.Weapons[inst:GetAttribute("Weapon")].fam] .. ".  " .. D.Weapons[inst:GetAttribute("Weapon")].own[3] .. ".  " .. H.suits(inst:GetAttribute("Weapon")) .. (if (inst:GetAttribute("Element") or "") ~= "" then ".  " .. D.Elements[inst:GetAttribute("Element")].desc else "") else inst:GetAttribute("Info") or ""
end

local note = text(hud, "", UDim2.new(0.5, 0, 0.61, 0), UDim2.fromOffset(700, 30), 22, C.bone, SERIF, nil, Vector2.new(0.5, 0.5))
note.TextTransparency, note.TextStrokeTransparency = 1, 1
local noteN = 0
function H.note(str, color)
	noteN += 1
	local n = noteN
	note.Text, note.TextColor3 = str, color or C.bone
	tween(note, 0.2, { TextTransparency = 0, TextStrokeTransparency = 0.6 })
	task.delay(2.6, function()
		if n == noteN then
			tween(note, 0.6, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
end

local numPool, numI = {}, 0
for i = 1, 26 do
	local a = new("Attachment", {}, workspace.Terrain)
	local b = new("BillboardGui", { Size = UDim2.fromOffset(160, 50), AlwaysOnTop = true, Enabled = false, Adornee = a, MaxDistance = 220 }, pg)
	b.ResetOnSpawn = false
	local t = text(b, "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 24)
	t.TextStrokeTransparency = 0.35
	numPool[i] = { a = a, b = b, t = t }
end
function H.number(pos, str, px, color)
	numI = numI % #numPool + 1
	local n = numPool[numI]
	n.a.WorldPosition = pos + Vector3.new((math.random() - 0.5) * 3, math.random() * 1.2, (math.random() - 0.5) * 3)
	n.b.Enabled = true
	n.b.StudsOffset = Vector3.zero
	n.t.Text, n.t.TextColor3, n.t.TextTransparency, n.t.TextStrokeTransparency = str, color, 0, 0.35
	n.t.TextSize = px * 1.7
	tween(n.t, 0.13, { TextSize = px }, Enum.EasingStyle.Back)
	tween(n.b, 0.75, { StudsOffset = Vector3.new(0, 3, 0) })
	local my = numI
	n.k = (n.k or 0) + 1
	local k = n.k
	task.delay(0.45, function()
		if n.k == k then
			tween(n.t, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
end

-- party marks: one per player, held to the screen edge when out of view
local PARTY = { rgb(126, 206, 255), rgb(255, 178, 92), rgb(170, 232, 120), rgb(230, 150, 255), rgb(255, 226, 120), rgb(255, 140, 150) }
function H.partyColor(plr)
	local ids = {}
	for _, p in Players:GetPlayers() do
		table.insert(ids, p.UserId)
	end
	table.sort(ids)
	return PARTY[((table.find(ids, plr.UserId) or 1) - 1) % #PARTY + 1]
end
local marks = {}
function H.unmark(key)
	if marks[key] then
		marks[key].f:Destroy()
		for _, d in marks[key].dots do
			d:Destroy()
		end
		marks[key] = nil
	end
end
function H.mark(key, plr, kind, label, pos, target, life)
	H.unmark(key)
	local col = if kind == "help" then rgb(255, 92, 84) else H.partyColor(plr)
	local f = frame(hud, UDim2.new(), UDim2.fromOffset(0, 0), nil, 1, Vector2.new(0.5, 0.5))
	f.ZIndex = 4
	local d = diamond(f, UDim2.new(), 26, col, col:Lerp(rgb(0, 0, 0), 0.55))
	local g = text(f, if kind == "foe" then "!" elseif kind == "help" then "+" elseif kind == "find" then "*" else "v", UDim2.new(), UDim2.fromOffset(30, 26), 20, rgb(255, 255, 255), BODY, nil, Vector2.new(0.5, 0.5))
	local who = text(f, if key == "goal" or key == "tolls" then label else plr.DisplayName .. ":  " .. label, UDim2.fromOffset(0, 28), UDim2.fromOffset(320, 20), 17, col:Lerp(rgb(255, 255, 255), 0.35), SERIF, nil, Vector2.new(0.5, 0.5))
	local far = text(f, "", UDim2.fromOffset(0, 46), UDim2.fromOffset(120, 18), 15, C.bone, BODY, nil, Vector2.new(0.5, 0.5))
	local dots = {}
	for _, m in { mm, bm } do
		table.insert(dots, diamond(m.body, m.at(pos.X, pos.Z), 13, rgb(255, 255, 255), col))
	end
	new("UIScale", { Scale = 1.8 }, f)
	tween(f:FindFirstChildWhichIsA("UIScale"), 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	marks[key] = { f = f, d = d, g = g, who = who, far = far, pos = pos, target = target, tracked = target ~= nil, stop = os.clock() + (life or 9), dots = dots }
end
local function stepMarks()
	local cam = workspace.CurrentCamera
	local sc = hud:FindFirstChildWhichIsA("UIScale").Scale
	local v = cam.ViewportSize
	for key, m in marks do
		if m.target and m.target.Parent then
			m.pos = m.target.Position
		end
		if os.clock() > m.stop or (m.tracked and not (m.target and m.target:IsDescendantOf(workspace))) then
			H.unmark(key)
			continue
		end
		local p = cam:WorldToViewportPoint(m.pos + Vector3.new(0, if m.tracked then 4 else 2, 0))
		local x, y = p.X, p.Y
		if p.Z < 0 then -- behind the camera: push to the nearer side
			x, y = v.X - x, v.Y
		end
		local mx, my = 90 * sc, 90 * sc
		local cx, cy = math.clamp(x, mx, v.X - mx), math.clamp(y, my, v.Y - my * 2)
		local off = p.Z < 0 or cx ~= x or cy ~= y
		m.f.Position = UDim2.fromOffset(cx / sc, cy / sc)
		m.who.Visible = not off
		m.far.Position = UDim2.fromOffset(0, if off then 28 else 46)
		m.far.Text = math.floor((m.pos - cam.CFrame.Position).Magnitude / 3) .. " m"
		for i, map in { mm, bm } do
			m.dots[i].Position = map.at(m.pos.X, m.pos.Z)
		end
	end
end

-- the rite being fought nearby
local rite = frame(hud, UDim2.new(0.5, 0, 0, 122), UDim2.fromOffset(420, 54), rgb(8, 8, 10), 0.35, Vector2.new(0.5, 0))
new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }) }, rite)
local riteT = text(rite, "", UDim2.fromOffset(0, 3), UDim2.new(1, 0, 0, 24), 20, C.gold)
local riteS = text(rite, "", UDim2.fromOffset(0, 26), UDim2.new(1, 0, 0, 22), 19, C.bone)
rite.Visible = false

-- first steps: each line goes away once the player has done it
local hint = frame(hud, UDim2.new(0.5, 0, 1, -198), UDim2.fromOffset(620, 40), rgb(8, 8, 10), 0.3, Vector2.new(0.5, 0.5))
new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) }) }, hint)
local hintT = text(hint, "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 21)
hintT.RichText = true
hint.Visible = false
local HINTS = {
	{ "Sprint", "Shift", "L3", "Hold to sprint. It only tires you in a fight" }, { "Climb", "Space", "A", "Jump at a ledge to pull up. Jump again off the wall to reach higher. Tall cliffs need a gravestone or a wind lift" }, { "Light", "Left click", "R1", "Strike. Keep striking to finish the combo" }, { "Heavy", "Right click", "R2", "Heavy blow. Hold it for a stronger one that breaks stances" },
	{ "Roll", "Q", "B", "Roll as the weapon glints" }, { "Lock", "T", "R3", "Lock on to a foe" }, { "Guard", "F", "L1", "Hold to guard. Tap it as the ring closes to parry" },
	{ "Art", "X", "L1 + R2", "Weapon art. Costs mana, and hits earn mana back" }, { "Skill", "C", "L2", "Your oath's skill" }, { "Flask", "R", "X", "Drink to heal" }, { "Map", "M", "Select", "Open the map. Coloured marks are rites" }, { "Mark", "G", "D-pad right", "Mark a foe, a find or a place for your party" },
}
local hintI, hintAt
function H.startHints()
	hintI, hintAt = 1, os.clock()
end
function H.did(name)
	local h = hintI and HINTS[hintI]
	if h and h[1] == name and os.clock() - hintAt > 0.6 then
		hintI += 1
		hintAt = os.clock()
	end
end
local function hints()
	local h = hintI and HINTS[hintI]
	if h and (me:GetAttribute("Dream") or H.modal == "sleep") then
		hintAt = os.clock() + 4 -- the way down is for looking, not for lessons
	end
	local waited = h and os.clock() - hintAt or 0
	if h and waited > 14 then -- never nag
		hintI += 1
		hintAt = os.clock()
	end
	hint.Visible = h ~= nil and waited > 0.7 and not H.modal and not prompt.Visible and not state:GetAttribute("BossUp") and UIS.PreferredInput ~= Enum.PreferredInput.Touch
	if hint.Visible then
		hintT.Text = "<font color='#e8c680'>[" .. H.key(h[2], h[3]) .. "]</font>  " .. h[4]
	end
end

-- the training card
do
	local les = frame(hud, UDim2.new(0.5, 0, 0, 132), UDim2.fromOffset(820, 142), rgb(10, 10, 16), 0.1, Vector2.new(0.5, 0))
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.22, 0.1), NumberSequenceKeypoint.new(0.78, 0.1), NumberSequenceKeypoint.new(1, 1) }) }, les)
	les.Visible = false
	local lesN = text(les, "", UDim2.fromOffset(0, 12), UDim2.new(1, 0, 0, 18), 15, rgb(190, 182, 164), BODY)
	local lesT = text(les, "", UDim2.fromOffset(0, 28), UDim2.new(1, 0, 0, 34), 30, C.gold)
	local lesS = text(les, "", UDim2.fromOffset(110, 60), UDim2.new(1, -220, 0, 44), 20, C.bone)
	lesS.TextWrapped = true
	local lesK = text(les, "", UDim2.fromOffset(0, 104), UDim2.new(1, 0, 0, 20), 18, C.bone)
	lesK.RichText = true
	local lesSkip = new("TextButton", { Text = "Skip this step", Font = SERIF, TextSize = 18, TextColor3 = C.bone, BackgroundColor3 = rgb(24, 22, 26), BackgroundTransparency = 0.2, Position = UDim2.new(0.5, 0, 1, 10), AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(150, 36), Visible = false }, les)
	lesSkip.Activated:Connect(function()
		H.act("lessonSkip")
	end)
	function H.lesson(i, n)
		local def = i and D.Lessons[i]
		H.lessonOn = def ~= nil
		les.Visible = def ~= nil
		if not def then
			return
		end
		local touch = UIS.PreferredInput == Enum.PreferredInput.Touch
		lesN.Text = "LESSON " .. i .. " OF " .. #D.Lessons
		lesT.Text, lesS.Text = def.title, def.say
		local pips = if def.need > 1 then ("<font color='#ffce60'>%d of %d</font>"):format(math.min(n, def.need), def.need) else ""
		lesK.Text = "<font color='#e8c680'>[" .. def.keys[if touch then 3 elseif UIS.PreferredInput == Enum.PreferredInput.Gamepad then 2 else 1] .. "]</font>    " .. pips .. (if touch then "" else "   <font color='#968e82'>" .. H.key("N", "D-pad down") .. " to skip</font>")
		lesSkip.Visible = touch
		if n >= def.need then
			lesT.Text = "Good!"
			Audio.play("shimmer", nil, 1.2)
			les.BackgroundColor3 = rgb(70, 56, 24)
			tween(les, 0.9, { BackgroundColor3 = rgb(14, 13, 18) })
		elseif n > 0 then
			Audio.play("coin", nil, 1.3)
		end
	end
end

-- small bars over wounded foes
local foeBars = {}
function H.foeBar(m)
	if m:GetAttribute("Boss") then
		return
	end
	local f = foeBars[m]
	if not f then
		local head = m:FindFirstChild("Head")
		if not head then
			return
		end
		local b = new("BillboardGui", { Size = UDim2.fromOffset(if m:GetAttribute("Elite") then 130 else 84, 24), StudsOffsetWorldSpace = Vector3.new(0, 2.4 * m:GetScale(), 0), AlwaysOnTop = true, Adornee = head, MaxDistance = 140, ResetOnSpawn = false }, pg)
		local bg = frame(b, UDim2.fromScale(0, 0.7), UDim2.new(1, 0, 0, 5), rgb(8, 8, 10), 0.2)
		if m:GetAttribute("Elite") then
			text(b, m.Name, UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 15), 15)
		end
		local lag = frame(bg, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), rgb(236, 206, 122))
		local fill = frame(bg, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), rgb(190, 44, 50))
		f = { b = b, fill = fill, lag = lag }
		foeBars[m] = f
		m.Destroying:Connect(function()
			b:Destroy()
			foeBars[m] = nil
		end)
	end
	local k = math.clamp((m:GetAttribute("HP") or 0) / (m:GetAttribute("MaxHP") or 1), 0, 1)
	f.fill.Size = UDim2.fromScale(k, 1)
	tween(f.lag, 0.5, { Size = UDim2.fromScale(k, 1) })
	if k <= 0 then
		f.b.Enabled = false
	end
end

-- lock-on reticle
local ret = new("BillboardGui", { Size = UDim2.fromOffset(16, 16), AlwaysOnTop = true, Enabled = false, ResetOnSpawn = false }, pg)
local rd = diamond(ret, UDim2.fromScale(0.5, 0.5), 9, rgb(255, 255, 255), rgb(255, 255, 255))
function H.reticle(part)
	ret.Adornee, ret.Enabled = part, part ~= nil
end
local cross = frame(hud, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(5, 5), rgb(255, 255, 255), 0.25, Vector2.new(0.5, 0.5))
round(cross)
stroke(cross, rgb(0, 0, 0), 1, 0.5)
function H.crosshair(on)
	cross.Visible = on
end

------------------------------------------------------------------- banners
local ban = frame(over, UDim2.fromScale(0.5, 0.36), UDim2.new(1, 200, 0, 170), rgb(0, 0, 0), 1, Vector2.new(0.5, 0.5))
local banG = new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, ban)
local banT = text(ban, "", UDim2.new(0.5, 0, 0.42, 0), UDim2.fromOffset(1200, 80), 74, C.gold, SERIF, nil, Vector2.new(0.5, 0.5))
local banS = text(ban, "", UDim2.new(0.5, 0, 0.78, 0), UDim2.fromOffset(1000, 30), 24, C.bone, SERIF, nil, Vector2.new(0.5, 0.5))
for _, t in { banT, banS } do
	t.TextTransparency, t.TextStrokeTransparency = 1, 1
end
local banN = 0
function H.banner(title, sub, color, hold)
	banN += 1
	local n = banN
	banT.Text, banS.Text, banT.TextColor3 = title, sub or "", color or C.gold
	banT.TextSize = 60
	tween(ban, 0.4, { BackgroundTransparency = 0.35 })
	tween(banT, 0.6, { TextTransparency = 0, TextStrokeTransparency = 0.7 })
	tween(banT, (hold or 2.8) + 1.4, { TextSize = 72 }, Enum.EasingStyle.Sine)
	task.delay(0.35, function()
		if n == banN then
			tween(banS, 0.6, { TextTransparency = 0.05, TextStrokeTransparency = 0.7 })
		end
	end)
	task.delay(hold or 2.8, function()
		if n == banN then
			tween(ban, 0.8, { BackgroundTransparency = 1 })
			tween(banT, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 })
			tween(banS, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
end

-- screen washes
local function wash(color, z)
	local f = frame(over, UDim2.fromScale(0.5, 0.5), UDim2.new(2, 0, 2, 0), color, 1, Vector2.new(0.5, 0.5))
	f.ZIndex = z
	return f
end
local black = wash(rgb(0, 0, 0), 50)
function H.fade(t)
	tween(black, 0.6, { BackgroundTransparency = 0 })
	task.delay(t + 0.6, function()
		tween(black, 0.9, { BackgroundTransparency = 1 })
	end)
end
local vig = {}
for i, d in { { 0, 0, 1, 0.24, 90 }, { 0, 0.76, 1, 0.24, 270 }, { 0, 0, 0.16, 1, 0 }, { 0.84, 0, 0.16, 1, 180 } } do
	local f = frame(over, UDim2.fromScale(d[1], d[2]), UDim2.fromScale(d[3], d[4]), rgb(150, 10, 18), 1)
	new("UIGradient", { Rotation = d[5], Transparency = NumberSequence.new(0.1, 1) }, f)
	vig[i] = f
end
local hurtK = 0
function H.hurt(k)
	hurtK = math.min(1, hurtK + 0.35 + k * 1.4)
end

------------------------------------------------------------------- downed
local down = frame(over, UDim2.fromScale(0.5, 0.62), UDim2.fromOffset(520, 130), nil, 1, Vector2.new(0.5, 0.5))
down.Visible = false
text(down, "YOU ARE FALLING DEEPER", UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 44), 42, rgb(214, 66, 66))
local downS = text(down, "", UDim2.fromOffset(0, 48), UDim2.new(1, 0, 0, 24), 20)
local downB = bar(down, 110, 82, 300, 8, C.sea)

------------------------------------------------------------------- modal plumbing
local function button(parent, str, pos, size, px, cb, anchor)
	local b = new("TextButton", { Text = str, Position = pos, Size = size, TextSize = snap(px), FontFace = face(px), TextColor3 = C.bone, BackgroundColor3 = rgb(30, 29, 40), BackgroundTransparency = 0.35, BorderSizePixel = 0, AutoButtonColor = false, AnchorPoint = anchor or Vector2.zero }, parent)
	round(b, UDim.new(0, 3))
	local s = stroke(b, rgb(214, 184, 126), 1, 0.82)
	-- a wash of gold that comes in from the left when it is the one you are on
	local glow = frame(b, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), rgb(196, 150, 78), 1)
	glow.ZIndex = 0
	round(glow, UDim.new(0, 3))
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, glow)
	local edge = frame(b, UDim2.fromScale(0, 0.5), UDim2.new(0, 3, 0, 0), C.gold, 0, Vector2.new(0, 0.5))
	local function lit(on)
		tween(glow, if on then 0.12 else 0.25, { BackgroundTransparency = if on then 0.55 else 1 })
		tween(edge, if on then 0.14 else 0.25, { Size = UDim2.new(0, 3, if on then 1 else 0, 0) })
		tween(s, 0.15, { Transparency = if on then 0.25 else 0.82 })
	end
	b.SelectionGained:Connect(function()
		lit(true)
	end)
	b.SelectionLost:Connect(function()
		lit(false)
	end)
	b.MouseEnter:Connect(function()
		lit(true)
		Audio.play("coin", nil, 1.5, 0.35)
	end)
	b.MouseLeave:Connect(function()
		lit(false)
	end)
	b.Activated:Connect(function()
		Audio.play("coin", nil, 0.7)
		cb()
	end)
	return b
end
local function focus(b)
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		game:GetService("GuiService").SelectedObject = b
	end
end

-- the title: the hall seen from the air, until somebody presses something
function H.title(done)
	H.modal = "title"
	local g = frame(menu, UDim2.fromScale(0.5, 0.5), UDim2.new(2, 0, 2, 0), rgb(4, 4, 10), 0, Vector2.new(0.5, 0.5))
	g.Name = "Title"
	tween(g, 2.2, { BackgroundTransparency = 0.62 })
	local c = frame(menu, UDim2.fromScale(0.5, 0.42), UDim2.fromOffset(1100, 330), nil, 1, Vector2.new(0.5, 0.5))
	c.Name = "TitleWords"
	local bell = H.pic(c, UDim2.fromOffset(550, 34), "bell", C.gold, 2):GetChildren()
	local name = text(c, "Belltide", UDim2.new(0.5, 0, 0, 128), UDim2.fromOffset(1000, 160), 100, C.gold, nil, nil, Vector2.new(0.5, 0.5))
	name.FontFace = GOTH
	new("UIScale", { Scale = 1.5 }, name)
	local line = rule(c, { 0, 206 }, 560)
	local sub = text(c, "The Long Sleep", UDim2.new(0.5, 0, 0, 236), UDim2.fromOffset(800, 40), 32, C.bone, nil, nil, Vector2.new(0.5, 0.5))
	local go = text(menu, "", UDim2.new(0.5, 0, 0.84, 0), UDim2.fromOffset(600, 34), 24, C.bone, nil, nil, Vector2.new(0.5, 0.5))
	for _, t in { name, sub, go } do
		t.TextTransparency, t.TextStrokeTransparency = 1, 1
	end
	for _, f in bell do
		f.BackgroundTransparency = 1
		tween(f, 2, { BackgroundTransparency = 0 })
	end
	tween(name, 2, { TextTransparency = 0, TextStrokeTransparency = 0.6 })
	tween(sub, 2.8, { TextTransparency = 0.05, TextStrokeTransparency = 0.6 })
	local over_ = false
	local con
	local function finish()
		if over_ then
			return
		end
		over_ = true
		con:Disconnect()
		H.fade(0.3)
		task.wait(0.65)
		for _, o in { g, c, go } do
			o:Destroy()
		end
		if H.modal == "title" then
			H.modal = nil
		end
		done()
	end
	local t0 = os.clock()
	con = UIS.InputBegan:Connect(function(io)
		local k = io.UserInputType
		if os.clock() - t0 > 1.2 and (k == Enum.UserInputType.Keyboard or k == Enum.UserInputType.MouseButton1 or k == Enum.UserInputType.Touch or k.Name:find("Gamepad")) then
			finish()
		end
	end)
	task.spawn(function()
		while not over_ do
			local a = os.clock() - t0
			go.Text = if UIS.PreferredInput == Enum.PreferredInput.Touch then "Tap to wake" else "Press any key to wake"
			go.TextTransparency = if a < 1.6 then 1 else 0.3 + 0.3 * math.cos(a * 2.4)
			go.TextStrokeTransparency = if a < 1.6 then 1 else 0.6
			if me:GetAttribute("Ready") or me:GetAttribute("Test") then
				finish()
			end
			task.wait()
		end
	end)
	return line
end

------------------------------------------------------------------- the hall: panels, talk, the title
local host
function H.closePanel()
	if host then
		local h = host
		host = nil
		h:Destroy()
	end
	if H.modal == "panel" then
		H.modal = nil
	end
end
local function panel(...)
	return H.panel(...)
end
-- a slowly turning figure in a frame
local function figure(parent, pos, size, src, yaw)
	local vp = new("ViewportFrame", { Position = pos, Size = size, BackgroundColor3 = rgb(22, 22, 32), BackgroundTransparency = 0.2, Ambient = rgb(160, 160, 176), LightColor = rgb(255, 236, 210), LightDirection = Vector3.new(-1, -1, -1.4) }, parent)
	local m = src:Clone()
	local world = new("WorldModel", {}, vp)
	if m:FindFirstChild("HumanoidRootPart") then
		m.HumanoidRootPart.Anchored = true
	end
	m:PivotTo(CFrame.Angles(0, math.rad(180 + (yaw or -20)), 0))
	m.Parent = world
	local cf, sz = m:GetBoundingBox()
	local reach = math.max(sz.Y, sz.X * 0.9) * 0.5
	vp.CurrentCamera = new("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(cf.Position + Vector3.new(0, reach * 0.15, reach / math.tan(math.rad(15)) + sz.Z * 0.3), cf.Position) }, vp)
	return vp, m
end

-- a short tale over a dark screen, a line at a time. Any press moves it on
function H.story(lines, done, color)
	H.closePanel()
	H.modal = "story"
	local g = frame(over, UDim2.fromScale(0.5, 0.5), UDim2.new(2, 0, 2, 0), rgb(3, 3, 8), 1, Vector2.new(0.5, 0.5))
	g.ZIndex = 40
	g.Active = true
	tween(g, 0.8, { BackgroundTransparency = 0.12 })
	local t = text(g, "", UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(900, 160), 34, color or C.bone, SERIF, nil, Vector2.new(0.5, 0.5))
	t.TextWrapped, t.TextTransparency, t.TextStrokeTransparency, t.ZIndex = true, 1, 1, 41
	local tip = text(g, if UIS.PreferredInput == Enum.PreferredInput.Touch then "Tap to go on" else "Press any key to go on", UDim2.fromScale(0.5, 0.68), UDim2.fromOffset(500, 24), 17, rgb(150, 144, 130), SERIF, nil, Vector2.new(0.5, 0.5))
	tip.ZIndex = 41
	local press = false
	local t0 = os.clock()
	local con = UIS.InputBegan:Connect(function(io)
		local k = io.UserInputType
		if os.clock() - t0 > 0.35 and (k == Enum.UserInputType.Keyboard or k == Enum.UserInputType.MouseButton1 or k == Enum.UserInputType.Touch or k.Name:find("Gamepad")) then
			press = true
		end
	end)
	task.spawn(function()
		for _, str in lines do
			press = false
			t0 = os.clock()
			t.Text = str
			tween(t, 0.6, { TextTransparency = 0, TextStrokeTransparency = 0.6 })
			local wait_ = 2.6 + #str * 0.045
			while not press and os.clock() - t0 < wait_ do
				task.wait()
			end
			tween(t, 0.25, { TextTransparency = 1, TextStrokeTransparency = 1 })
			task.wait(0.27)
		end
		con:Disconnect()
		tween(g, 0.7, { BackgroundTransparency = 1 })
		tip:Destroy()
		game:GetService("Debris"):AddItem(g, 0.8)
		if H.modal == "story" then
			H.modal = nil
		end
		if done then
			done()
		end
	end)
end
-- a character's story: four parts, what each one asks, and what it gives
function H.tale(id)
	local tale, hero, folk = D.Tales[id], D.Heroes[id], D.Folk[id]
	local step, n = me:GetAttribute("P_t_" .. id) or 0, me:GetAttribute("P_n_" .. id) or 0
	local k, begun, all = D.taleAt(step)
	local pan = panel(960, 640, tale.title, folk.name:upper() .. "'S STORY", hero.color)
	for i, c in tale.chapters do
		local y = 118 + (i - 1) * 104
		local open_, now_ = step >= i * 2, i == k and not all
		local f = frame(pan, UDim2.fromOffset(30, y), UDim2.fromOffset(900, 94), hero.color, if now_ then 0.84 elseif open_ then 0.95 else 0.98)
		frame(f, UDim2.fromScale(0, 0), UDim2.new(0, if now_ then 4 else 1, 1, 0), hero.color, if now_ then 0 else 0.6)
		local shown = open_ or now_
		text(f, ({ "I", "II", "III", "IV" })[i], UDim2.fromOffset(0, 0), UDim2.fromOffset(70, 94), 34, if shown then C.gold else rgb(94, 88, 78))
		text(f, if shown then c.title else "Not yet told", UDim2.fromOffset(78, 12), UDim2.fromOffset(520, 32), 26, if shown then C.bone else rgb(110, 104, 94), SERIF, Enum.TextXAlignment.Left)
		text(f, if open_ then "Told" elseif now_ and begun then c.goal.text .. (if c.goal.need > 1 then "   (" .. math.min(n, c.goal.need) .. " of " .. c.goal.need .. ")" else "") elseif now_ then "Sit down and listen" else "", UDim2.fromOffset(78, 48), UDim2.fromOffset(560, 24), 19, if now_ then hero.color:Lerp(rgb(255, 255, 255), 0.25) else rgb(160, 152, 138), SERIF, Enum.TextXAlignment.Left)
		if shown then
			local pay = {}
			if c.pay.name then
				table.insert(pay, c.pay.name .. ": " .. c.pay.desc:sub(1, 1):lower() .. c.pay.desc:sub(2))
			end
			if c.pay.marks then
				table.insert(pay, c.pay.marks .. " marks")
			end
			if c.pay.dye then
				table.insert(pay, "a new colour")
			end
			local t = text(f, table.concat(pay, ".  "), UDim2.new(1, -16, 0, 8), UDim2.fromOffset(250, 50), 16, if open_ then C.gold else rgb(190, 182, 164), SERIF, Enum.TextXAlignment.Right, Vector2.new(1, 0))
			t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
		end
		if open_ then
			button(f, "Hear it again", UDim2.new(1, -12, 1, -8), UDim2.fromOffset(130, 28), 16, function()
				local all_ = table.clone(c.open)
				table.move(c.close, 1, #c.close, #all_ + 1, all_)
				task.spawn(H.scene, id, all_)
			end, Vector2.new(1, 1))
		end
	end
	local c = tale.chapters[k]
	local label, act
	if all then
		label = "The story is told"
	elseif not begun then
		label, act = "Listen", function()
			H.closePanel()
			task.spawn(H.scene, id, c.open, function()
				H.act("tale", id, "start")
				task.wait(0.4)
				if c.goal.on == "play" then
					H.act("tale", id, "play")
				else
					H.banner(c.title:upper(), c.goal.text, hero.color, 4)
				end
			end)
		end
	elseif n >= c.goal.need then
		label, act = "Tell " .. folk.name, function()
			H.closePanel()
			task.spawn(H.scene, id, c.close, function()
				H.act("tale", id, "finish")
			end)
		end
	elseif c.goal.on == "play" then
		label, act = "Step into the memory", function()
			H.closePanel()
			H.act("tale", id, "play")
		end
	else
		label = "Come back when it is done"
	end
	local b = button(pan, label, UDim2.new(0.5, -120, 1, -14), UDim2.fromOffset(280, 44), 23, act or H.closePanel, Vector2.new(0.5, 1))
	b.TextColor3 = if act then C.gold else rgb(170, 162, 146)
	focus(b)
	button(pan, "Close", UDim2.new(0.5, 150, 1, -14), UDim2.fromOffset(200, 44), 20, H.closePanel, Vector2.new(0.5, 1))
end
-- words that belong to a memory, and how the gate is holding
local memT = text(hud, "", UDim2.new(0.5, 0, 0, 112), UDim2.fromOffset(900, 40), 30, rgb(244, 232, 206), SERIF, nil, Vector2.new(0.5, 0))
local gateB = bar(hud, 0, 0, 320, 9, rgb(110, 164, 210))
gateB.bg.AnchorPoint, gateB.bg.Position, gateB.bg.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 82), false
local gateT = text(gateB.bg, "THE GATE", UDim2.new(0, 0, 0, -20), UDim2.new(1, 0, 0, 18), 15, C.bone)
gateT.Name = "Name"
local memN = 0
function H.memory(str)
	memN += 1
	local n = memN
	H.remembering = str ~= nil
	if not str then
		gateB.bg.Visible = false
		tween(memT, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
		return
	end
	memT.Text, memT.TextTransparency, memT.TextStrokeTransparency = str, 1, 1
	tween(memT, 0.5, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
	task.delay(6, function()
		if memN == n then
			tween(memT, 1, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
end
function H.gate(k)
	gateB.bg.Visible = true
	gateB.fill.Size = UDim2.fromScale(math.clamp(k / 100, 0, 1), 1)
	gateB.lag.Size = gateB.fill.Size
end
function H.settings()
	H.tabs("Settings", "Changes are kept for next time", { { "Settings", 1, function()
		local rows = {}
		for _, o in D.Options do
			table.insert(rows, { name = o.name, icon = ({ oMark = "ring", oCue = "bell", oFx = "blades", oMusic = "wave", oShake = "fist", oGoal = "star", oLook = "eye", oSway = "wing" })[o.id], desc = if o.desc ~= "" then o.desc else "The songs of the dream", cb = function()
				H.act("option", o.id)
			end, state = function()
				local v = me:GetAttribute("P_" .. o.id) or 0
				return o.values[v + 1] or o.values[1], if v == 0 then C.gold else C.sea, false
			end })
		end
		return rows
	end } })
end
function H.satchelPanel()
	H.tailor(3)
end

-- shops: the pictures and the layout live in Wares
local function shopKit()
	return { new = new, frame = frame, text = text, stroke = stroke, button = button, panel = panel, side = H.side, fit = if me:GetAttribute("Hall") then H.fit else nil, tween = tween, focus = focus, C = C, H = H, me = me, Audio = Audio, D = D }
end
-- things bought with marks: price, owned or worn
local function forSale(list, act, attr, kind, say)
	return function()
		local rows = {}
		for _, it in list do
			table.insert(rows, { id = it.id, name = it.name, desc = it.desc or say, cost = it.cost, color = it.color, tex = it.tex, kind = kind, slot = if act == "keep" then nil else act, pic = if act == "keep" then it.id else act, cb = function()
				H.act(act, it.id)
			end, state = function()
				local has = it.cost == 0 or ("," .. (me:GetAttribute("P_owned") or "") .. ","):find("," .. it.id .. ",", 1, true) ~= nil
				local worn, marks = me:GetAttribute(attr) == it.id, me:GetAttribute("P_marks") or 0
				if it.tale and not has then
					local from = "From " .. D.Folk[it.tale].name .. "'s story"
					return { label = "Story", long = from, color = D.Heroes[it.tale].color, verb = from, can = false, why = from }
				end
				if worn then
					local on = if act == "keep" then "Carried" else "Worn"
					return { on = true, label = on, long = on .. " now", color = C.sea, verb = if it.cost == 0 then on else if act == "keep" then "Put it back" else "Take it off", can = it.cost > 0 }
				elseif has then
					return { label = "Owned", long = "Yours already", color = C.bone, verb = if act == "keep" then "Carry it" else "Wear it", can = true }
				elseif marks >= it.cost then
					return { label = it.cost .. " marks", long = "Costs " .. it.cost .. " marks", color = C.gold, verb = "Buy for " .. it.cost .. " marks", can = true }
				end
				local short = "You need " .. it.cost - marks .. " more marks"
				return { label = it.cost .. " marks", long = short, color = rgb(214, 128, 112), verb = "Not enough marks", can = false, why = short }
			end })
		end
		return rows
	end
end
-- things that would cost Robux; nothing is on sale until it exists on Roblox and has an id in Data
local function storeRows()
	local rows = {}
	for _, it in D.Store do
		table.insert(rows, { id = it.id, name = it.name, desc = it.desc, grade = 300, kind = "Paid with Robux", pic = it.id, state = function()
			return { label = "View", color = C.gold, verb = "See the price", can = true }
		end, cb = function()
			if it.kind == "pass" then
				game:GetService("MarketplaceService"):PromptGamePassPurchase(me, it.asset)
			else
				game:GetService("MarketplaceService"):PromptProductPurchase(me, it.asset)
			end
		end })
	end
	return rows
end
function H.tailor(at)
	require(script.Parent.Wares).open(shopKit(), "The Wardrobe", { "Every swing of any weapon leaves its colour in the air. Looks only", "Drifts round you wherever you go. Looks only", "Shown on your own oath. Looks only", "Carry one into each run. A small head start, earned with marks", "Bought with Robux. Nothing here makes anyone stronger" }, {
		{ "Weapon trails", forSale(D.Trails, "trail", "P_trail", "Weapon trail", "Every swing of any weapon leaves this colour in the air.") },
		{ "Auras", forSale(D.Auras, "aura", "P_aura", "Aura", "Drifts round you wherever you go.") },
		{ "Dyes", forSale(D.Dyes, "dye", "P_dye", "Dye", "Colours the cloth of all four oaths.") },
		{ "Keepsakes", forSale(D.Keeps, "keep", "P_keep", "Keepsake") },
		if #D.Store > 0 then { "Shop", storeRows } else nil,
	}, at, function()
		return (me:GetAttribute("P_marks") or 0) .. " marks"
	end)
end
function H.shop()
	H.tailor(5)
end

function H.merchant(inst, stock, mine)
	require(script.Parent.Wares).open(shopKit(), "The Drifter's Cart", "Paid in tolls. One of each to a customer", { { "The cart", function()
		local rows = {}
		for i, id in stock do
			for _, g in D.Goods do
				if g.id == id then
					table.insert(rows, { id = id, name = g.name, desc = g.desc, cost = g.cost, kind = "For this run", pic = id, cb = function()
						H.act("buy", inst, i)
					end, state = function()
						local tolls = me:GetAttribute("Tolls") or 0
						if mine[id] then
							return { on = true, label = "Bought", color = C.sea, verb = "Bought", can = false }
						elseif tolls >= g.cost then
							return { label = g.cost .. " tolls", long = "Costs " .. g.cost .. " tolls", color = C.gold, verb = "Buy for " .. g.cost .. " tolls", can = true }
						end
						local short = "You need " .. g.cost - tolls .. " more tolls"
						return { label = g.cost .. " tolls", long = short, color = rgb(214, 128, 112), verb = "Not enough tolls", can = false, why = short }
					end })
				end
			end
		end
		return rows
	end } }, 1, function()
		return (me:GetAttribute("Tolls") or 0) .. " tolls"
	end)
end

local function daily()
	local ok, d = pcall(function()
		return game:GetService("HttpService"):JSONDecode(me:GetAttribute("P_daily") or "")
	end)
	return if ok and type(d) == "table" then d else { pick = {}, n = {} }
end
function H.bounties()
	H.tabs("The Bounty Board", "Three a day, paid in marks the moment they are done", { { "Today", 1, function()
		local rows = { { name = "The bell-ringer's dole", icon = "coin", desc = "A little something for turning up, once a day", cb = function()
			H.act("gift")
		end, state = function()
			local got = daily().gift
			return if got then "Taken" else "Take " .. D.DailyGift .. " marks", if got then rgb(140, 132, 118) else C.gold, not got
		end } }
		for i, k in daily().pick do
			local b = D.Bounties[k]
			table.insert(rows, { name = if b.text:find("%%d") then b.text:format(b.n) else b.text, icon = "crown", desc = "Pays " .. b.marks .. " marks", state = function()
				local n = daily().n[i] or 0
				return if n >= b.n then "Paid" else n .. " of " .. b.n, if n >= b.n then C.sea else C.bone, n >= b.n
			end })
		end
		return rows
	end } }, 1, 520)
end
function H.cook()
	H.tabs("The Cook's Pot", "One free meal before you sleep. It lasts one dream", { { "Meals", 1, function()
		local rows = {}
		for _, m in D.Meals do
			table.insert(rows, { name = m.name, icon = "flask", desc = m.desc, cb = function()
				H.act("meal", m.id)
			end, state = function()
				local on = me:GetAttribute("Meal") == m.id
				return if on then "Eaten" else "Eat", if on then C.sea else C.gold, on
			end })
		end
		return rows
	end } }, 1, 440)
end
-- a small piece of each dream, modelled, for the cards
local function diorama(id)
	local s = D.Realm.Shifts[id]
	local T = s and s.look
	local m = Instance.new("Model")
	m.WorldPivot = CFrame.new()
	local P = RS.Assets.Props
	local function part(size, cf, col, neon, shape)
		local p = new("Part", { Size = size, CFrame = cf, Color = col, Anchored = true, Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, TopSurface = 0, BottomSurface = 0 }, m)
		if shape then
			p.Shape = shape
		end
		return p
	end
	local function prop(name, x, y, z, h, col, yaw)
		local c = P[name]:Clone()
		local _, sz = c:GetBoundingBox()
		c:ScaleTo(c:GetScale() * h / sz.Y)
		c:PivotTo(CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw or x * 40), 0))
		local cf, sz2 = c:GetBoundingBox()
		c:PivotTo(c:GetPivot() + Vector3.new(0, y - (cf.Position.Y - sz2.Y / 2), 0))
		for _, p in c:GetDescendants() do
			if p:IsA("BasePart") and col then
				if p:IsA("PartOperation") then
					p.UsePartColor = true
				end
				p.Color = col
			end
		end
		c.Parent = m
	end
	local g = if T then T.ground else { Grass = rgb(106, 131, 72), Rock = rgb(84, 85, 95) }
	part(Vector3.new(4, 20, 20), CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, math.pi / 2), g.Grass, false, Enum.PartType.Cylinder)
	part(Vector3.new(5, 15, 15), CFrame.new(0, -5.5, 0) * CFrame.Angles(0, 0, math.pi / 2), g.Rock, false, Enum.PartType.Cylinder)
	part(Vector3.new(4, 8, 8), CFrame.new(0, -9, 0) * CFrame.Angles(0, 0, math.pi / 2), g.Rock:Lerp(rgb(0, 0, 0), 0.2), false, Enum.PartType.Cylinder)
	local pine = if T then T.pine else {}
	prop("PineA", -5.4, 0, -2, 11, pine[1]) prop("PineB", 5.8, 0, -3.4, 9, pine[2])
	if id == "Frost" then
		for i = 0, 4 do
			part(Vector3.new(1.8, 8 - i, 1.8), CFrame.new(-1 + i * 1.5, 2.4 - i * 0.4, 1.6 + (i % 2) * 2) * CFrame.Angles(0.2, i, 0.3 - i * 0.12), if i % 2 == 0 then rgb(170, 220, 250) else rgb(214, 238, 255), i == 1)
		end
	elseif id == "Ember" then
		for i = 0, 4 do
			part(Vector3.new(1.7, 7 - i * 0.8, 1.7), CFrame.new(-1.4 + i * 1.5, 1.8, 2 + (i % 2) * 2) * CFrame.Angles(0.2, i, 0.34 - i * 0.14), if i % 2 == 0 then rgb(58, 46, 50) else rgb(255, 122, 50), i % 2 == 1)
		end
		part(Vector3.new(0.3, 9, 9), CFrame.new(0, 0.1, 1.4) * CFrame.Angles(0, 0, math.pi / 2), rgb(255, 128, 44), true, Enum.PartType.Cylinder)
	elseif id == "Rot" then
		for i, q in { { 0.4, 7, 6 }, { -3, 3.4, 3.6 }, { 4, 4.6, 4 } } do
			part(Vector3.new(q[3] * 0.24, q[2], q[3] * 0.24), CFrame.new(q[1], q[2] / 2, 2.6), rgb(226, 206, 194))
			part(Vector3.new(q[3] * 0.24, q[3], q[3]), CFrame.new(q[1], q[2], 2.6) * CFrame.Angles(0, 0, math.pi / 2), rgb(188, 44, 66):Lerp(rgb(236, 120, 90), i / 4), false, Enum.PartType.Cylinder)
			part(Vector3.new(q[3] * 0.2, q[3] * 0.62, q[3] * 0.62), CFrame.new(q[1], q[2] + q[3] * 0.18, 2.6) * CFrame.Angles(0, 0, math.pi / 2), rgb(240, 146, 116), false, Enum.PartType.Cylinder)
		end
	elseif id == "City" then
		prop("Arch", 0, 0, 0, 9, nil, 0) prop("Coral", -3.6, 0, 4.4, 4, nil, 30) prop("Coral", 4, 0, 4, 3, nil, 200)
	else
		prop("GoldA", 1, 0, 1.6, 8) prop("RockA", -2.6, 0, 5, 2.4)
	end
	return m
end
function H.mood()
	local pan = panel(1140, 600, "Where shall we wake?", "THE WATER TABLE   THE ISLAND MOST PEOPLE TOUCH IS THE ONE WE GET", C.sea)
	local ids = { "calm", table.unpack(D.Realm.ShiftOrder) }
	local cards = {}
	for i, id in ids do
		local s = D.Realm.Shifts[id]
		local T = s and s.look
		local b = new("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(26 + (i - 1) * 215, 122), Size = UDim2.fromOffset(207, 392), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, ClipsDescendants = true }, pan)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, if T then T.decay:Lerp(rgb(10, 10, 18), 0.35) else rgb(52, 60, 92)), ColorSequenceKeypoint.new(0.5, if T then T.air else rgb(150, 150, 176)), ColorSequenceKeypoint.new(0.62, rgb(20, 19, 26)), ColorSequenceKeypoint.new(1, rgb(14, 13, 18)) }) }, b)
		local edge = stroke(b, rgb(96, 82, 60), 1)
		local col = if s then s.color else rgb(196, 214, 150)
		local vp = figure(b, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 218), diorama(id), 180)
		vp.BackgroundTransparency = 1
		local cam = vp.CurrentCamera
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 14, 40), Vector3.new(0, 0.5, 0))
		text(b, if s then s.dream:gsub("^THE ", "The "):gsub("(%u)(%u+)", function(x, y) return x .. y:lower() end) else "The Quiet Isle", UDim2.fromOffset(8, 226), UDim2.new(1, -16, 0, 28), 25, col:Lerp(rgb(255, 255, 255), 0.25))
		local line = text(b, if s then s.line else "The island as it always was. Grass, gold trees, and no surprises", UDim2.fromOffset(12, 256), UDim2.new(1, -24, 0, 58), 16, rgb(206, 198, 180))
		line.TextWrapped, line.TextYAlignment = true, Enum.TextYAlignment.Top
		local prize = text(b, if s then s.boon.name else "", UDim2.fromOffset(8, 318), UDim2.new(1, -16, 0, 20), 17, C.gold)
		local what = text(b, if s then s.boon.desc else "", UDim2.fromOffset(12, 338), UDim2.new(1, -24, 0, 34), 14, rgb(180, 172, 156))
		what.TextWrapped, what.TextYAlignment = true, Enum.TextYAlignment.Top
		local votes = text(b, "", UDim2.new(0, 10, 0, 8), UDim2.new(1, -20, 0, 22), 18, C.bone, SERIF, Enum.TextXAlignment.Left)
		b.MouseEnter:Connect(function() tween(cam, 0.35, { FieldOfView = 26 }) end)
		b.MouseLeave:Connect(function() tween(cam, 0.35, { FieldOfView = 30 }) end)
		b.Activated:Connect(function()
			H.act("dream", id)
			Audio.play("coin", nil, 0.8)
		end)
		cards[id] = { edge = edge, votes = votes }
		if i == 1 then
			focus(b)
		end
	end
	local foot = text(pan, "", UDim2.new(0, 0, 1, -62), UDim2.new(1, -240, 0, 40), 19, rgb(214, 206, 188))
	button(pan, "Close", UDim2.new(1, -26, 1, -18), UDim2.fromOffset(200, 38), 20, H.closePanel, Vector2.new(1, 1))
	task.spawn(function()
		while pan.Parent do
			local n = {}
			for _, p in Players:GetPlayers() do
				local v = p:GetAttribute("DreamVote") or ""
				n[v] = (n[v] or 0) + 1
			end
			local here = state:GetAttribute("Shift") or ""
			here = if here == "" then "calm" else here
			for id, c in cards do
				local mine = me:GetAttribute("DreamVote") == id
				c.edge.Color, c.edge.Thickness, c.edge.Transparency = if mine then C.gold else C.sea, 3, if mine or here == id then 0 else 1
				c.votes.Text = (if here == id then "Now  " else "") .. (if n[id] then ("%d vote%s"):format(n[id], if n[id] == 1 then "" else "s") else "")
			end
			foot.Text = if state:GetAttribute("Moving") then "The sea is moving the island..." elseif state:GetAttribute("Phase") ~= "lobby" then "Others are out there now. This is for the next dream" else "Every dream has two landmarks of its own, and a power at its heart"
			task.wait(0.15)
		end
	end)
end

-- the debug menu (P). The server checks who is asking; hiding it here is only tidiness
local function run(...)
	local a = { ... }
	return function()
		H.act("debug", table.unpack(a))
	end
end
local function toggle(attr)
	return function()
		local on = me:GetAttribute(attr) == true
		return if on then "ON" else "off", if on then C.sea else rgb(140, 132, 118), on
	end
end
function H.debug(at)
	local dev = me:GetAttribute("Dev") == true
	local function foesTab()
		local rows = { { name = "Clear every foe", color = rgb(236, 120, 96), cb = run("clear") }, { name = "Heal me", color = C.sea, cb = run("heal") }, { name = "Foes hold still", cb = run("freeze"), state = function()
			local on = state:GetAttribute("Frozen") == true
			return if on then "ON" else "off", if on then C.sea else rgb(140, 132, 118), on
		end } }
		local ids = {}
		for id, e in D.Enemies do
			if not e.dummy then
				table.insert(ids, id)
			end
		end
		local function rank(e)
			return if e.final then 4 elseif e.boss then 3 elseif e.elite then 2 else 1
		end
		table.sort(ids, function(a, b)
			local x, y = rank(D.Enemies[a]), rank(D.Enemies[b])
			return if x ~= y then x < y else a < b
		end)
		for _, id in ids do
			local e = D.Enemies[id]
			table.insert(rows, { name = (e.name:match("^(.-),") or e.name), color = ({ C.bone, rgb(255, 196, 120), rgb(206, 160, 255), rgb(255, 120, 110) })[rank(e)], cb = run("spawn", id) })
		end
		return rows
	end
	if not dev then
		return H.tabs("Call a Foe", "Practice here costs nothing", { { "Foes", 3, foesTab } })
	end
	H.tabs("Debug", "P or F2 opens this anywhere. Only you and people on the tester list have it", {
		{ "Run", 2, function()
			return { { name = "Start a run now", color = C.gold, cb = run("start") }, { name = "Skip to the next phase", cb = run("skip") }, { name = "Leave the run, back to the hall", cb = run("hall") }, { name = "Go to the test zone", cb = run("test") },
				{ name = "Cannot be hurt", cb = run("god"), state = toggle("God") }, { name = "Run four times faster", cb = run("fast"), state = toggle("Fast") },
				{ name = "Heal and refill flasks", cb = run("heal") }, { name = "Ultimate and skill ready", cb = run("ult") }, { name = "+1000 tolls", cb = run("tolls", 1000) }, { name = "+1 level", cb = run("level", 1) }, { name = "+5 levels", cb = run("level", 5) }, { name = "+500 marks", cb = run("marks", 500) },
				{ name = "Choose a relic", cb = run("offer") }, { name = "+3 random relics", cb = run("relics", 3) }, { name = "+1 flask", cb = run("flask") }, { name = "Open every tide level", cb = run("tides") }, { name = "Ring the Great Bell once more", cb = run("wake", 1) }, { name = "As if it never rang", cb = run("wake", -12) } }
		end },
		{ "Weapons", 4, function()
			local rows, ids = {}, {}
			for id in D.Weapons do
				table.insert(ids, id)
			end
			table.sort(ids)
			for _, id in ids do
				for r = 1, #D.Weapons[id].names do
					table.insert(rows, { name = D.Weapons[id].names[r], color = D.Rarity[r].color, cb = run("weapon", id, r) })
				end
			end
			return rows
		end },
		{ "Foes", 3, foesTab },
		{ "Travel", 3, function()
			local rows = { { name = "Hall", color = C.gold, cb = run("hall") }, { name = "Test zone", color = C.gold, cb = run("test") }, { name = "Sovereign's arena", color = C.gold, cb = run("tp", "arena") } }
			for i, l in D.Realm.Landings do
				table.insert(rows, { name = "Landing: " .. l[1], color = C.sea, cb = run("tp", "land", i) })
			end
			local ids = {}
			local places = D.Realm.active(state:GetAttribute("Shift"))
			for id, p in places do
				table.insert(ids, id)
			end
			table.sort(ids, function(a, b)
				local x, y = places[a], places[b]
				return if x.big ~= y.big then x.big else x.title < y.title
			end)
			for _, id in ids do
				table.insert(rows, { name = places[id].title, cb = run("tp", "place", id) })
			end
			for _, r in rows do
				local go = r.cb
				r.cb = function()
					go()
					H.closePanel()
				end
			end
			return rows
		end },
		{ "Story", 2, function()
			local id = me:GetAttribute("Hero") or "Blade"
			local rows = { { name = "This task counts as done", color = C.gold, cb = run("taleGoal") }, { name = "Open " .. D.Folk[id].name .. "'s story", color = C.gold, cb = function()
				H.tale(id)
			end } }
			for i = 0, 8 do
				table.insert(rows, { name = if i == 8 then "All of it told" else "Part " .. (i // 2 + 1) .. (if i % 2 == 0 then ", not begun" else ", begun"), cb = run("tale", i), state = function()
					local on = (me:GetAttribute("P_t_" .. id) or 0) == i
					return if on then "Now" else "", C.sea, on
				end })
			end
			return rows
		end },
		{ "Difficulty", 2, function()
			local rows = {}
			for _, r in { { "foeHp", "Foe health" }, { "foeDmg", "Foe damage" }, { "bossHp", "Captain and boss health" }, { "bossDmg", "Captain and boss damage" } } do
				for _, s in { -0.1, 0.1 } do
					table.insert(rows, { name = r[2] .. (if s > 0 then "  more" else "  less"), color = if s > 0 then rgb(236, 120, 96) else C.sea, cb = run("dial", r[1], s), state = function()
						local v = state:GetAttribute("Dial_" .. r[1]) or D.Balance[r[1]]
						return math.floor(v * 100 + 0.5) .. "%", if v == 1 then rgb(140, 132, 118) else C.gold, v ~= 1
					end })
				end
			end
			return rows
		end },
		{ "Island", 2, function()
			local rows = {}
			for _, id in { "", table.unpack(D.Realm.ShiftOrder) } do
				local s = D.Realm.Shifts[id]
				table.insert(rows, { name = if s then s.title else "Unchanged island", color = s and s.color, cb = run("mood", id), state = function()
					local on = (state:GetAttribute("Shift") or "") == id
					return if on then "Now" elseif state:GetAttribute("NextShift") == id then "Next run" else "", C.sea, on
				end })
			end
			return rows
		end },
	}, at)
end
-- the big screens live in a book of their own
local S = require(script.Parent:WaitForChild("Screens"))(H, { new = new, tween = tween, frame = frame, text = text, round = round, stroke = stroke, hair = hair, button = button, focus = focus, Audio = Audio, GOTH = GOTH, menu = menu, hud = hud, state = state, figure = figure, host = function(f)
	host = f
end })
require(script.Parent:WaitForChild("Panels"))(H, { new = new, tween = tween, frame = frame, text = text, round = round, button = button, focus = focus, Audio = Audio, GOTH = GOTH, menu = menu, figure = figure, host = function(f)
	host = f
end }, S)
require(script.Parent:WaitForChild("Chimes"))(H, { new = new, tween = tween, frame = frame, text = text, round = round, stroke = stroke, button = button, focus = focus, Audio = Audio, GOTH = GOTH, menu = menu, figure = figure, host = function(f)
	host = f
end }, S)
H.pic = S.icon
mapKey()
for _, f in H.fills do
	f()
end
H.open = { teach = function() H.act("lesson") end, settings = H.settings, table = H.table, satchel = H.satchelPanel, foes = H.foes, arms = H.arms, relics = H.relicBook, record = H.record, chimes = H.chimes, tailor = H.tailor, shop = H.shop, bounties = H.bounties, cook = H.cook, mood = H.mood, call = function()
	H.debug(if me:GetAttribute("Dev") then 3 else 1)
end }
do -- a small reminder, and the only way in on a phone
	local b = button(menu, "Debug  (P)", UDim2.new(0, 34, 0, 8), UDim2.fromOffset(104, 26), 16, function()
		if H.modal == "panel" then
			H.closePanel()
		elseif not H.modal then
			H.debug()
		end
	end)
	b.Visible = me:GetAttribute("Dev") == true
	me:GetAttributeChangedSignal("Dev"):Connect(function()
		b.Visible = me:GetAttribute("Dev") == true
	end)
end

do
	local b = button(menu, "You", UDim2.new(0, 146, 0, 8), UDim2.fromOffset(84, 26), 16, function()
		if H.modal == "panel" then
			H.closePanel()
		elseif not H.modal then
			H.sheet()
		end
	end)
	b.Name = "You"
	task.spawn(function()
		while b.Parent do
			b.Text = if UIS.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then "You  (Tab)" else "You"
			b.Visible = H.modal == nil and me:GetAttribute("Alive") ~= nil and not me:GetAttribute("Dream")
			task.wait(0.4)
		end
	end)
end

-- speaking with someone
local talkBox
H.talking = nil
function H.closeTalk()
	if talkBox then
		talkBox:Destroy()
		talkBox = nil
	end
	H.talking = nil
	if H.modal == "talk" then
		H.modal = nil
	end
end
function H.talk(id)
	local d = D.Folk[id]
	for _, q in D.Sleepers do
		if q.id == id then
			local n = me:GetAttribute("P_wins") or 0
			d = if n >= q.need then q else { name = q.name, title = q.title .. ", asleep", greet = { q.dream[math.min(n + 1, #q.dream)] } }
		end
	end
	if not d then
		return
	end
	H.closePanel()
	H.closeTalk()
	H.modal, H.talking = "talk", id
	local box = frame(menu, UDim2.new(0.5, 0, 1, -30), UDim2.fromOffset(1000, 190), rgb(10, 9, 13), 1, Vector2.new(0.5, 1))
	talkBox = box
	local shade = frame(box, UDim2.new(0.5, 0, 0, -60), UDim2.fromOffset(3200, 300), rgb(6, 6, 11), 0.04, Vector2.new(0.5, 0))
	shade.ZIndex = 0
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.3), NumberSequenceKeypoint.new(1, 0) }) }, shade)
	hair(box, 0, 1.1, nil, 0.3).Position = UDim2.new(0.5, 0, 0, 76)
	local hero = d.hero and D.Heroes[d.hero]
	text(box, d.name, UDim2.fromOffset(30, 14), UDim2.fromOffset(500, 40), 36, if hero then hero.color else C.gold, SERIF, Enum.TextXAlignment.Left)
	text(box, d.title, UDim2.fromOffset(32, 48), UDim2.fromOffset(500, 22), 18, rgb(190, 182, 164), SERIF, Enum.TextXAlignment.Left)
	local line = text(box, "", UDim2.fromOffset(30, 90), UDim2.new(1, -60, 0, 96), 24, C.bone, SERIF, Enum.TextXAlignment.Left)
	line.TextWrapped, line.TextYAlignment = true, Enum.TextYAlignment.Top
	local opts = frame(box, UDim2.new(1, 0, 0, -14), UDim2.fromOffset(400, 400), nil, 1, Vector2.new(1, 1))
	new("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, opts)
	local gen = 0
	local function say(str)
		gen += 1
		local g = gen
		line.Text, line.MaxVisibleGraphemes = str, 0
		task.spawn(function()
			local n = utf8.len(str) or #str
			for i = 1, n, 2 do
				if g ~= gen or talkBox ~= box then
					return
				end
				line.MaxVisibleGraphemes = i
				if i % 6 == 1 then
					Audio.play("coin", nil, 0.42 + 0.05 * (i % 4), 0.12)
				end
				task.wait(1 / 30)
			end
			line.MaxVisibleGraphemes = -1
		end)
	end
	local first
	local count = 0
	local function opt(str, color, fn)
		count += 1
		local b = button(opts, str, UDim2.new(), UDim2.fromOffset(380, 42), 21, fn)
		b.LayoutOrder = count
		b.TextColor3 = color or C.bone
		first = first or b
	end
	if hero then
		local function swear()
			if me:GetAttribute("Hero") == d.hero then
				say("You already carry my oath. Go and make use of it.")
			elseif me:GetAttribute("Ready") then
				say("The bell is already ringing. Step back from the table first.")
			else
				H.act("oath", d.hero)
				Audio.play("bell", nil, 1.2)
				H.closeTalk()
				H.note("You are sworn to " .. hero.title:sub(1, 1) .. hero.title:sub(2):lower(), hero.color)
			end
		end
		if me:GetAttribute("Hero") ~= d.hero then
			opt("Swear this oath", C.gold, swear)
		end
		opt("Show me your strengths", C.gold, function()
			H.closeTalk()
			H.oath(d.hero)
		end)
		if me:GetAttribute("Hero") == d.hero then
			local k, begun, all = D.taleAt(me:GetAttribute("P_t_" .. d.hero) or 0)
			local ready = begun and (me:GetAttribute("P_n_" .. d.hero) or 0) >= D.Tales[d.hero].chapters[k].goal.need
			opt(if all then "Tell me your story again" elseif ready then "I did what you asked" elseif begun then "About your story" else "Tell me your story", hero.color:Lerp(rgb(255, 255, 255), 0.2), function()
				H.closeTalk()
				H.tale(d.hero)
			end)
		else
			opt("What is your story?", nil, function()
				say("That is for people who carry my oath. Swear it, and I will tell you.")
			end)
		end
		opt("What can you do?", nil, function()
			say(("%s: %s. %s: %s. %s."):format(hero.skill, hero.skillDesc:lower(), hero.ult, hero.ultDesc:lower(), hero.passive))
		end)
		opt("How do you fight?", nil, function()
			say(hero.blurb .. " " .. D.vitals(D.statsAt(d.hero, 1)) .. " health, and a " .. hero.weapon:lower() .. " to begin with. Any oath can wield any weapon it finds.")
		end)
	end
	for _, a in d.act or {} do
		opt(a[1], C.gold, function()
			H.closeTalk()
			H.open[a[2]]()
		end)
	end
	for _, q in d.ask or {} do
		opt(q[1], nil, function()
			say(q[2])
		end)
	end
	opt("Farewell", rgb(180, 172, 156), H.closeTalk)
	focus(first)
	say(d.greet[math.random(#d.greet)])
end

function H.closeAll()
	H.closePanel()
	H.closeTalk()
end

------------------------------------------------------------------- feedback from events
function H.tolls(n)
	tollGain.Text = "+" .. n
	tollGain.TextTransparency, tollGain.TextStrokeTransparency = 0, 0.6
	tollGain.Position = tollAt
	tween(tollGain, 1.1, { Position = tollAt - UDim2.fromOffset(0, 22), TextTransparency = 1, TextStrokeTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Audio.play("coin")
end
function H.relicGot(id, quiet)
	local r = D.RelicById[id]
	if r and not quiet then
		H.note(r.name, C.gold)
	end
end
function H.resetRun()
	H.clearCards()
end
local relicKey = ""
local function stepRelics()
	local key = me:GetAttribute("Relics") or ""
	if key == relicKey then
		return
	end
	relicKey = key
	for _, c in relicRow:GetChildren() do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	for i, o in S.relics() do
		if i > 14 then
			break
		end
		local col = D.RankColor[o.rank]
		local h = frame(relicRow, UDim2.new(), UDim2.fromOffset(22, 22), nil, 1)
		h.LayoutOrder = i
		S.icon(h, UDim2.fromScale(0.5, 0.5), S.relicPic(o.r), col:Lerp(C.bone, 0.35), 0.62, rgb(20, 20, 28))
	end
end
function H.bossHit(n)
	bossAcc = (if os.clock() - bossAccT > 1.6 then 0 else bossAcc) + n
	bossAccT = os.clock()
end

------------------------------------------------------------------- touch controls
-- laid out around the platform's own jump button, in real pixels: the thumb rests there and everything is one short reach away
local touchBtns
local pads
local PADS = { -- from the middle of the jump button, for a phone: x, y, size
	Light = { "Strike", -84, -14, 78 }, Roll = { "Dodge", 0, -72, 58 }, Heavy = { "Heavy", -64, -88, 56 }, Guard = { "Guard", -128, -78, 54 },
	Flask = { "Flask", -156, -20, 50 }, Skill = { "Skill", -2, -132, 52 }, Ult = { "Ult", -58, -148, 52 }, Art = { "Art", -114, -138, 52 },
	Swap = { "Swap", -226, -80, 42 }, Item = { "Item", -212, -128, 42 }, Lock = { "Lock", -182, -72, 44 }, Mark = { "Mark", -168, -126, 40 }, Interact = { "Use", -212, -26, 48 },
}
-- the same brushed ring as the desk's round places. Those that come back over time get the running halves and a picture
local PAD_ART = { Skill = { "mark", 0.84, IVORY, IVORY }, Ult = { "bell", 0.58, rgb(255, 232, 180), MOONGOLD }, Flask = { "potion", 0.66, nil, IVORY }, Light = { "sword", 0.74, IVORY } }
local padFx = {}
local function dressPad(t, name)
	local q = PAD_ART[name]
	local mid = UDim2.fromScale(0.5, 0.5)
	local fx = { halves = {}, strokes = {}, ring = art(t, "ring", mid, UDim2.fromScale(1.1, 1.1), if name == "Light" then MOONGOLD else IVORY, if q and q[4] then 0.72 elseif name == "Light" then 0 else 0.25) }
	padFx[name] = fx
	if not q then
		return
	end
	fx.icon = art(t, q[1], mid, UDim2.fromScale(q[2], q[2]), q[3])
	if not q[4] then
		return
	end
	fx.color = q[4]
	for i = 0, 1 do
		local half = frame(t, UDim2.fromScale(0.5 + (i - 0.5) * 0.55, 0.5), UDim2.fromScale(0.55, 1.1), nil, 1, Vector2.new(0.5, 0.5))
		half.ClipsDescendants = true
		local st = art(half, "ring", UDim2.fromScale(1 - i, 0.5), UDim2.fromScale(2, 1))
		fx.strokes[i + 1] = st
		fx.halves[i + 1] = new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }) }, st)
	end
	fx.num = text(t, "", if name == "Flask" then UDim2.fromScale(0.84, 0.8) else mid, UDim2.fromScale(1, 1), 24, C.bone, SERIF, nil, Vector2.new(0.5, 0.5))
	fx.num.ZIndex, fx.num.TextStrokeTransparency = 4, 0.3
end
local function copySlot(name, o) -- a button shows what its place on the desk would show
	local fx = padFx[name]
	for i, g in fx.halves do
		g.Rotation, fx.strokes[i].ImageColor3 = o.halves[i].Rotation, o.strokes[i].ImageColor3
	end
	fx.icon.ImageTransparency = o.ic[1].ImageTransparency
	fx.num.Text, fx.num.TextColor3 = o.t.Text, o.t.TextColor3
end
function H.touch(actions)
	if touchBtns or UIS.PreferredInput ~= Enum.PreferredInput.Touch then
		return touchBtns
	end
	touchBtns = {}
	pads = new("ScreenGui", { Name = "BelltidePads", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2, Enabled = false }, pg)
	for name, q in PADS do
		local t = new("TextButton", { Text = q[1], FontFace = face(16), TextColor3 = C.bone, TextStrokeTransparency = 0.6, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = rgb(10, 10, 16), BackgroundTransparency = 0.5, AutoButtonColor = true }, pads)
		round(t)
		dressPad(t, name)
		if PAD_ART[name] then
			t.Text = ""
		end
		touchBtns[name] = t
	end
	local function lay()
		local v = workspace.CurrentCamera.ViewportSize
		local small = math.min(v.X, v.Y) <= 500 -- the same test the platform uses to size its jump button
		local jump = if small then Vector2.new(-60, -55) else Vector2.new(-110, -150)
		local k = if small then 1 else 1.5
		for name, q in PADS do
			local t = touchBtns[name]
			t.Position = UDim2.new(1, jump.X + q[2] * k, 1, jump.Y + q[3] * k)
			t.Size = UDim2.fromOffset(q[4] * k, q[4] * k)
			t.TextSize = math.floor(q[4] * k * 0.27)
			if padFx[name].num then
				padFx[name].num.TextSize = math.floor(q[4] * k * 0.42)
			end
		end
	end
	lay()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(lay)
	-- what the keys show on a desk goes to other places here: the state of each skill onto its own button, the rest to the top
	slots.Position = UDim2.new(0, 0, 2, 0)
	vit.AnchorPoint, vit.Position, vit.Size = Vector2.zero, UDim2.fromOffset(34, 40), UDim2.fromOffset(460, 120)
	for b, q in { [hpBar] = { 9, 300, 24 }, [mnBar] = { 34, 230, 14 }, [stBar] = { 48, 230, 12 } } do
		b.bg.Position, b.bg.Size = UDim2.fromOffset(76, q[1]), UDim2.fromOffset(q[2], q[3])
	end
	weaponText.Position, weaponText.TextXAlignment = UDim2.fromOffset(76, 60), Enum.TextXAlignment.Left
	corner.AnchorPoint, corner.Position = Vector2.zero, UDim2.fromOffset(34, 40)
	lvl.AnchorPoint, lvl.Position, lvl.TextXAlignment = Vector2.new(0.5, 0.5), UDim2.fromOffset(30, 26), Enum.TextXAlignment.Center
	lvlCap.AnchorPoint, lvlCap.Position, lvlCap.TextXAlignment = Vector2.new(0.5, 0.5), UDim2.fromOffset(30, 52), Enum.TextXAlignment.Center
	relicRow.AnchorPoint, relicRow.Position, relicRow.Size = Vector2.zero, UDim2.fromOffset(76, 84), UDim2.fromOffset(400, 24)
	relicGrid.VerticalAlignment = Enum.VerticalAlignment.Top
	boss.AnchorPoint = Vector2.new(0.5, 0)
	tollBox.Position, tollBox.AnchorPoint = UDim2.new(0, 60, 0, 148), Vector2.new(0, 0)
	tollBox.Size = UDim2.fromOffset(120, 30)
	tollAt = UDim2.new(0, 260, 0, 150)
	tollGain.Position = tollAt
	canLevel.Position, canLevel.AnchorPoint, canLevel.TextXAlignment = UDim2.new(0, 190, 0, 155), Vector2.zero, Enum.TextXAlignment.Left
	allies.Position = UDim2.fromOffset(40, 190)
	boss.Position = UDim2.new(0.43, 0, 1, -78)
	mini.Size = UDim2.fromOffset(150, 150)
	prompt.Position = UDim2.new(0.42, 0, 0.6, 0)
	return touchBtns
end
local function stepPads(yard, inRun)
	if not pads then
		return
	end
	pads.Enabled = hud.Enabled and not H.modal and UIS.PreferredInput == Enum.PreferredInput.Touch
	local fight = inRun or yard
	for name, t in touchBtns do
		t.Visible = if name == "Interact" then prompt.Visible elseif name == "Swap" then fight and #S.bag() > 1 elseif name == "Item" then fight and S.pouch()[1] ~= nil else fight and (name ~= "Mark" or #Players:GetPlayers() > 1)
	end
	local first = S.pouch()[1]
	touchBtns.Item.Text = if first then D.Items[first.id].name:match("^%S+") .. " " .. first.n else "Item"
	copySlot("Skill", sSkill)
	copySlot("Ult", sUlt)
	copySlot("Flask", sFlask)
	touchBtns.Art.TextTransparency = if artLit then 0 else 0.6
	padFx.Art.ring.ImageColor3, padFx.Art.ring.ImageTransparency = if artLit then rgb(150, 182, 255) else IVORY, if artLit then 0 else 0.6
	local w = D.Weapons[me:GetAttribute("Weapon") or "Sword"]
	local blade = w ~= nil and w.fam == "Sword"
	padFx.Light.icon.Visible, touchBtns.Light.Text = blade, if blade then "" else "Strike"
end

------------------------------------------------------------------- per-frame
local function setBar(b, v, dt)
	b.v = v
	b.fill.Size = UDim2.fromScale(math.clamp(v, 0, 1), 1)
	if v > b.l then
		b.l = v
	else
		b.wait = if b.pv and v < b.pv - 0.001 then 0.45 else math.max(0, (b.wait or 0) - dt)
		if b.wait <= 0 then
			b.l += (v - b.l) * math.min(1, dt * 7)
		end
	end
	b.pv = v
	b.lag.Size = UDim2.fromScale(math.clamp(b.l, 0, 1), 1)
end

function H.tideNow()
	local g = function(k) return state:GetAttribute(k) or 0 end
	local a = math.clamp((workspace:GetServerTimeNow() - g("TT0")) / math.max(g("TT1") - g("TT0"), 0.01), 0, 1)
	return g("TX0") + (g("TX1") - g("TX0")) * a, g("TZ0") + (g("TZ1") - g("TZ0")) * a, g("TR0") + (g("TR1") - g("TR0")) * a
end

-- what to do now, in one line, and a mark on it while it is still new
local goalOn
local function setGoal(str, label, pos)
	local show = (me:GetAttribute("P_oGoal") or 0) == 0 and not H.lessonOn
	if goalT.Text ~= (if show then str else "") then
		goalT.Text, H.goalAt = if show then str else "", os.clock()
	end
	-- it says its piece, fades to a whisper, and speaks up again now and then
	local since = os.clock() - (H.goalAt or 0)
	local k = if H.modal then 1 elseif since % 40 < 9 then 0 else 0.55
	goalT.TextTransparency += (k - goalT.TextTransparency) * 0.12
	goalT.TextStrokeTransparency = 0.55 + 0.45 * goalT.TextTransparency
	local key = if show and pos then label .. tostring(pos) else nil
	if key ~= goalOn then
		goalOn = key
		if key then
			H.mark("goal", me, "go", label, pos, nil, 1e9)
		else
			H.unmark("goal")
		end
	end
end
-- somebody has something to say
local function taleGoal()
	local id = me:GetAttribute("Hero") or "Blade"
	local k, begun, all = D.taleAt(me:GetAttribute("P_t_" .. id) or 0)
	local name = D.Folk[id].name
	local person = workspace.Hall:FindFirstChild("Folk") and workspace.Hall.Folk:FindFirstChild(id)
	local ready = begun and (me:GetAttribute("P_n_" .. id) or 0) >= D.Tales[id].chapters[k].goal.need
	if all or begun and not ready and D.Tales[id].chapters[k].goal.on ~= "play" then
		return false
	end
	setGoal(if ready then name .. " is waiting to hear what you did" elseif begun then name .. "'s story has one part left. Go and see it through" else name .. " has a story to tell you, when you have a moment", name, if person then person:GetPivot().Position + Vector3.new(0, 3, 0) else nil)
	return true
end
local function hallGoal(ph)
	local runs = me:GetAttribute("P_runs") or 0
	local tree = workspace.Hall:FindFirstChild("Folk") and workspace.Hall.Folk:FindFirstChild("Tree")
	if me:GetAttribute("Ready") then
		setGoal("The bell is ringing. The dream begins in a moment")
	elseif ph == "day" or ph == "final" then
		setGoal("Join the others at the Round Table, or wait for their dream to end")
	elseif runs > 0 and taleGoal() then
		return
	elseif tree then
		setGoal("Go out to the golden tree. The leaves take you to the island", "The Golden Tree", if runs < 2 then tree.Position + Vector3.new(0, 3, 0) else nil)
	else
		setGoal(if runs < 2 and os.clock() % 16 > 10 then "Want another character? Speak with the four in the vestry, to the east" else "Go to the Round Table and ring the small bell to begin", "The Round Table", if runs < 2 then D.Hall.origin + D.Stations.Table.pos + Vector3.new(0, 3, 0) else nil)
	end
end
local function runGoal(ph, st, day)
	if ph == "final" then
		setGoal(if state:GetAttribute("BellFree") then "The bell is free. Strike it" elseif state:GetAttribute("BossUp") then "Beat the sovereign to free the Great Bell" else "Get ready. The sovereign is next")
	elseif state:GetAttribute("BossUp") then
		setGoal("Beat the night guardian to end the night")
	elseif state:GetAttribute("Vanguard") then
		setGoal("Cut down what comes first. The guardian is close behind")
	elseif st == 0 then
		setGoal(if (me:GetAttribute("Flasks") or 0) == 0 then "Your flask is dry. Rest at a wayside bell to fill it" elseif day == 1 then "Beat captains and choose what they leave behind. Level up at wayside bells" else "Day " .. day .. ". Look at the map (M) for what each place gives, then beat the captains that hold it")
	elseif st == 1 or st == 3 then
		setGoal("The circle is closing. Stay inside it, or the storm will hurt you")
	elseif st == 2 then
		setGoal("The circle holds for now. Finish what you started")
	else
		setGoal("")
	end
end

local slow = 0
function H.step(dt)
	local ph = state:GetAttribute("Phase")
	local test = me:GetAttribute("Test") == true and me:GetAttribute("Alive") ~= nil
	local inRun = test or (ph == "day" or ph == "final") and me:GetAttribute("Alive") ~= nil and me:GetAttribute("Ready") == true
	local hall = not inRun and me:GetAttribute("Hall") == true 
	hud.Enabled = (inRun or hall) and not me:GetAttribute("Dream") and H.modal ~= "sleep" and H.modal ~= "title" and H.modal ~= "scene" and H.modal ~= "story" and H.modal ~= "panel"
	menu.Enabled = H.modal ~= "scene" and H.modal ~= "story"
	local ch0 = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local yard = hall and ch0 ~= nil and ch0.Position.Z > D.Hall.origin.Z + D.Hall.yardZ
	stepPads(yard, inRun)
	S.stepBelt((inRun or yard) and H.modal ~= "talk")
	stepRelics()
	local free = H.modal ~= "talk"
	slots.Visible = (inRun or yard) and free
	vit.Visible = (inRun or yard) and (free or pads ~= nil)
	rowWash.Visible = slots.Visible and pads == nil
	corner.Visible = vit.Visible
	stepCaps()
	tollBox.Visible, canLevel.Visible, allies.Visible = inRun, inRun, inRun
	stepMarks()
	hurtK = math.max(0, hurtK - dt * 1.5)
	local hp, max = me:GetAttribute("HP") or 1, me:GetAttribute("MaxHP") or 1
	local low = if inRun and hp / max < 0.3 then 0.35 + 0.15 * math.sin(os.clock() * 5) else 0
	for _, f in vig do
		f.BackgroundTransparency = 1 - math.clamp(math.max(hurtK * 0.8, low), 0, 0.85)
	end
	if not inRun and not hall then
		down.Visible = false
		return
	end
	setBar(hpBar, hp / max, dt)
	hpText.Text = hp .. " / " .. max
	if hp ~= H.hpWas or hp / max < 0.5 then -- the number shows only while it matters
		H.hpWas, H.hpAt = hp, os.clock()
	end
	local quiet = math.clamp((os.clock() - (H.hpAt or 0) - 2.5) / 0.6, 0, 1)
	hpText.TextTransparency, hpText.TextStrokeTransparency = quiet, 0.55 + 0.45 * quiet
	if weaponText.Text ~= H.wasWeapon then
		H.wasWeapon, H.weaponAt = weaponText.Text, os.clock()
	end
	quiet = math.clamp((os.clock() - (H.weaponAt or 0) - 5) / 0.8, 0, 1)
	weaponText.TextTransparency, weaponText.TextStrokeTransparency = quiet, 0.55 + 0.45 * quiet
	stepBreath(dt)
	setBar(stBar, math.max(0, me:GetAttribute("Stamina") or 0) / (me:GetAttribute("MaxStamina") or 1), dt)
	local mana = me:GetAttribute("Mana") or 0
	setBar(mnBar, mana / math.max(1, me:GetAttribute("MaxMana") or 1), dt)
	local cost = D.artCost(me:GetAttribute("Hero") or "Blade", me:GetAttribute("Weapon") or "Sword")
	local lit = mana >= cost
	artLit = lit
	local short = os.clock() - noManaT < 0.35
	gem.BackgroundColor3 = if short then rgb(236, 90, 80) elseif lit then rgb(120, 162, 255) else rgb(38, 46, 66)
	gemGlow.Visible = lit or short
	gemS.Color = if lit then rgb(214, 226, 255) else rgb(92, 98, 116)
	lvl.Text = tostring(me:GetAttribute("Level") or 1)
	local r = D.Rarity[me:GetAttribute("Rarity") or 1]
	weaponText.Text, weaponText.TextColor3 = me:GetAttribute("WeaponName") or "", r.color
	local held = me:GetAttribute("Weapon") or "Sword"
	if held ~= tileKey and slots.Visible and not pads then
		tileKey = held
		if tileArm then
			tileArm:Destroy()
		end
		tileArm = if D.Weapons[held] and D.Weapons[held].fam == "Sword" then art(tile, "sword", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1), IVORY) else S.arm(tile, UDim2.fromOffset(10, 10), UDim2.fromOffset(95, 95), held, true)
	end
	local flasks = me:GetAttribute("Flasks") or 0
	sFlask.t.Text = tostring(flasks)
	sFlask.t.TextColor3 = if flasks > 0 then C.bone else rgb(226, 110, 96)
	fillSlot(sFlask, flasks / math.max(1, me:GetAttribute("MaxFlasks") or 1), flasks > 0)
	badgeS.Color = if flasks > 0 then sFlask.color else rgb(110, 90, 84)
	local left = (me:GetAttribute("SkillAt") or 0) - workspace:GetServerTimeNow()
	fillSlot(sSkill, 1 - left / math.max(0.01, me:GetAttribute("SkillCd") or 1), left <= 0)
	sSkill.t.Text = if left > 0 then tostring(math.ceil(left)) else ""
	local u = me:GetAttribute("Ult") or 0
	fillSlot(sUlt, u, u >= 1)
	sUlt.t.Text = if u >= 1 then "" else math.floor(u * 100) .. ""
	local beat = 0.5 + 0.5 * math.sin(os.clock() * 4)
	for i, g in sUlt.glow do
		g.Visible = u >= 1
		g.ImageTransparency = 0.5 + i * 0.13 + beat * 0.1
	end

	if hall then
		phase.Visible = true
		boss.Visible, down.Visible, mini.Visible, bigWrap.Visible, rite.Visible, hint.Visible = false, false, false, false, false, false
		local left2 = (state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow()
		local waiting = ph == "lobby" and left2 > 0
		hallGoal(ph)
		phaseT.Text = if waiting then "THE BELL TOLLS" elseif ph == "day" or ph == "final" then "OTHERS ARE DREAMING" else "THE HALL OF OATHS"
		phaseC.Text = if waiting then tostring(math.ceil(left2)) else ""
		return
	end

	-- boss
	local ref = RS:FindFirstChild("BossRef")
	local b = ref and ref.Value
	boss.Visible = b ~= nil and state:GetAttribute("BossUp") == true and not test
	phase.Visible = not boss.Visible or pads ~= nil -- the bar takes the place of the clock
	if boss.Visible then
		local wide = workspace.CurrentCamera.ViewportSize.X / hud:FindFirstChildWhichIsA("UIScale").Scale
		local w = if pads then math.min(460, wide * 0.38) else math.clamp(wide - 740, 420, 640) -- with its two points, clear of the party on the left and the map on the right
		boss.Size, bossBar.bg.Size, bossWash.Size = UDim2.fromOffset(w, 54), UDim2.fromOffset(w, 26), UDim2.fromOffset(w * 1.45, 107)
		bossName.Text = state:GetAttribute("BossName") or ""
		setBar(bossBar, (b:GetAttribute("HP") or 0) / (b:GetAttribute("MaxHP") or 1), dt)
		bossDmg.Text = if os.clock() - bossAccT < 1.6 and bossAcc > 0 then tostring(bossAcc) else ""
	end

	-- downed
	local dn = me:GetAttribute("Downed") or 0
	down.Visible = dn > 0 and me:GetAttribute("Alive") == true
	if down.Visible then
		setBar(downB, 1 - dn, dt)
		downS.Text = if #Players:GetPlayers() > 1 then ((me:GetAttribute("Falls") or 1) > 1 and "It takes more blows to raise you each time you fall" or "An ally can strike you to raise you") else "Press " .. H.key("E", "Y") .. " to let go"
	end

	slow += dt
	if slow < 0.08 then
		return
	end
	slow = 0
	tollText.Text = tostring(me:GetAttribute("Tolls") or 0)
	local lv = me:GetAttribute("Level") or 1
	canLevel.Text = if lv < D.Run.maxLevel and (me:GetAttribute("Tolls") or 0) >= D.levelCost(lv) then "Level ready. Find a wayside bell" else ""

	-- phase text
	local st, day = state:GetAttribute("Stage") or 0, state:GetAttribute("Day") or 0
	local ends = (state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow()
	local names = { [0] = "DAY " .. ("I"):rep(day), "THE TIDE CLOSES", "THE RING HOLDS", "NIGHT FALLS", "", "TOUCH THE DREAM" }
	phaseT.Text = if ph == "final" then (if state:GetAttribute("BellFree") then "RING THE GREAT BELL" elseif state:GetAttribute("Woke") then "MORNING" elseif state:GetAttribute("Spire") then "THE WHITE SPIRE" else "THE LAST NIGHT") else names[st] or ""
	phaseC.Text = if ends > 0 and not state:GetAttribute("BossUp") then ("%d:%02d"):format(ends // 60, ends % 60) else ""
	local ch = me.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local proving = test and root ~= nil and (root.Position - D.Test).Magnitude < 700 or H.remembering == true
	if test then
		phaseT.Text, phaseC.Text = if H.remembering then "" elseif proving then "THE PROVING GROUND" else "SCOUTING THE ISLAND", ""
	end
	phaseC.TextColor3 = if ends < 15 and ends > 0 then rgb(236, 120, 96) else C.bone
	if test then
		setGoal("")
	else
		runGoal(ph, st, day)
	end
	if H.lessonOn then
		phaseT.Text = ""
	end
	-- somebody who is nearly gone and has not found the flask yet
	if (me:GetAttribute("P_runs") or 0) < 3 and hp / max < 0.4 and (me:GetAttribute("Flasks") or 0) > 0 and (me:GetAttribute("Downed") or 0) == 0 and not H.lessonOn and os.clock() - (H.healTip or -99) > 25 then
		H.healTip = os.clock()
		H.note("You are badly hurt. Press " .. H.key("R", "X") .. " to drink and heal", rgb(240, 170, 90))
	end

	hints()
	-- maps
	local mapOn = if test then not proving else ph == "day"
	mini.Visible = mapOn
	if not mapOn then
		bigWrap.Visible = false
	end
	if root and mapOn then
		local pos = root.Position
		local x, z, rr = H.tideNow()
		local look = workspace.CurrentCamera.CFrame.LookVector
		for _, m in { mm, bm } do
			if m == mm or bigWrap.Visible then
				setCircle(m.tide, m, x, z, rr)
				setCircle(m.nxt, m, state:GetAttribute("NX") or 0, state:GetAttribute("NZ") or 0, state:GetAttribute("NR") or 0)
				m.nxt.Visible, m.tide.Visible = st < 4 and ph == "day", ph == "day"
				m.me.Position = m.at(pos.X, pos.Z)
				m.me.Rotation = math.deg(math.atan2(look.X, -look.Z))
				local i = 0
				for _, s in CS:GetTagged("Shrine") do
					if s.Position.X > 3000 then
						continue -- the practice one
					end
					i += 1
					if not m.shrines[i] then
						local d = frame(m.body, UDim2.new(), UDim2.fromOffset(6, 6), rgb(255, 226, 150), 0, Vector2.new(0.5, 0.5))
						round(d)
						stroke(d, rgb(30, 24, 14), 1)
						m.shrines[i] = d
					end
					m.shrines[i].Position = m.at(s.Position.X, s.Position.Z)
				end
				m.rites = m.rites or {}
				local seen, fresh = {}, false
				for _, q in CS:GetTagged("Rite") do
					local def = D.Rites[q:GetAttribute("Rite")]
					if def then
						seen[q] = true
						if not m.rites[q] then
							m.rites[q] = diamond(m.body, m.at(q.Position.X, q.Position.Z), if m == mm then 11 else 14, rgb(255, 255, 255), def.color)
							if m == bm then
								fresh = true
								local sc = 716 / (2 * Map.span)
								local cx, cy = (q.Position.X + Map.span) * sc, (q.Position.Z + Map.span) * sc
								m.block(cx - 9, cy - 9, cx + 9, cy + 9)
								local tx = m.name(m.body, q.Position.X, q.Position.Z, def.title:sub(1, 1) .. def.title:sub(2):lower(), def.color, 16, 11, true)
								if tx then
									m.rites[q].Destroying:Connect(function()
										tx:Destroy()
									end)
								end
							end
						end
					end
				end
				if fresh then
					m.fill() -- the names of places make room for what is new
				end
				for q, icon in m.rites do
					if not seen[q] then
						icon:Destroy()
						m.rites[q] = nil
					end
				end
				local k = 0
				for _, p in Players:GetPlayers() do
					local r2 = p ~= me and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if r2 then
						k += 1
						if not m.dots[k] then
							m.dots[k] = frame(m.body, UDim2.new(), UDim2.fromOffset(9, 9), rgb(120, 200, 255), 0, Vector2.new(0.5, 0.5))
							round(m.dots[k])
							stroke(m.dots[k], rgb(20, 18, 24), 1)
						end
						m.dots[k].Visible = true
						m.dots[k].BackgroundColor3 = H.partyColor(p)
						m.dots[k].Position = m.at(r2.Position.X, r2.Position.Z)
					end
				end
				for q = k + 1, #m.dots do
					m.dots[q].Visible = false
				end
			end
		end
		local u2, v2 = (pos.X + Map.span) / (2 * Map.span) * mm.px, (pos.Z + Map.span) / (2 * Map.span) * mm.px
		mm.body.Position = UDim2.fromOffset(95 - u2, 95 - v2)
	end
	local live
	for _, q in CS:GetTagged("Rite") do
		if root and (q:GetAttribute("Status") or "") ~= "" and (q.Position - root.Position).Magnitude < 180 then
			live = q
		end
	end
	rite.Visible = live ~= nil
	if live then
		local def = D.Rites[live:GetAttribute("Rite")]
		riteT.Text, riteT.TextColor3, riteS.Text = def.title, def.color:Lerp(rgb(255, 255, 255), 0.25), live:GetAttribute("Status")
	end

	-- allies
	for _, p in Players:GetPlayers() do
		if p ~= me and p:GetAttribute("Ready") then
			local row = allyRows[p]
			if not row then
				local f = frame(allies, UDim2.new(), UDim2.fromOffset(220, 32), nil, 1)
				row = { f = f, t = text(f, p.DisplayName, UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 20), 18, C.bone, SERIF, Enum.TextXAlignment.Left), b = bar(f, 0, 22, 180, 7, rgb(168, 34, 42)) }
				allyRows[p] = row
			end
			setBar(row.b, (p:GetAttribute("HP") or 0) / (p:GetAttribute("MaxHP") or 1), 0.08)
			local d2 = (p:GetAttribute("Downed") or 0) > 0
			row.t.TextColor3 = if d2 then rgb(230, 80, 76) else C.bone
			row.t.Text = p.DisplayName .. (if d2 then "  strike to raise  " .. math.floor((1 - (p:GetAttribute("Downed") or 0)) * 100) .. "%" else "")
		end
	end
	for p, row in allyRows do
		if not p.Parent or not p:GetAttribute("Ready") then
			row.f:Destroy()
			allyRows[p] = nil
		end
	end
end

return H
