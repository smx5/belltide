-- The big screens: the choice after a captain falls, who you are, the round table, the books. They share one look:
-- the whole screen goes dark, one thing is large, everything else is quiet. Hud hands over its tools.
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local me = Players.LocalPlayer
local rgb = Color3.fromRGB
local C = D.Colors
local V2 = Vector2.new
local L, R = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right

return function(H, kit)
	local new, tween, frame, text, round, stroke, button, focus, Audio = kit.new, kit.tween, kit.frame, kit.text, kit.round, kit.stroke, kit.button, kit.focus, kit.Audio
	local GOTH, menu = kit.GOTH, kit.menu
	local S = {}
	local DIM, PALE = rgb(150, 144, 134), rgb(212, 204, 188)
	local INK = rgb(12, 12, 18)

	----------------------------------------------------------------- pictures cut from plain shapes: x, y, w, h, turn, corner, cut out
	local ICONS = {
		heart = { { -5, -4, 13, 13, 0, 0.5 }, { 5, -4, 13, 13, 0, 0.5 }, { 0, 2, 14, 14, 45, 0.12 } },
		wing = { { -1, -8, 26, 5, -24, 0.5 }, { 1, 0, 21, 5, -24, 0.5 }, { 3, 7, 15, 5, -24, 0.5 } },
		fist = { { 0, 4, 22, 13, 0, 0.3 }, { -8, -5, 5, 10, 0, 0.4 }, { -2.6, -7, 5, 12, 0, 0.4 }, { 2.8, -7, 5, 12, 0, 0.4 }, { 8, -5, 5, 10, 0, 0.4 } },
		up = { { -5, -6, 15, 4, -45, 0.4 }, { 5, -6, 15, 4, 45, 0.4 }, { -5, 4, 15, 4, -45, 0.4 }, { 5, 4, 15, 4, 45, 0.4 } },
		coin = { { 0, 0, 25, 25, 0, 0.5 }, { 0, 0, 18, 18, 0, 0.5, true }, { 0, 0, 9, 9, 45, 0 } },
		jar = { { 0, 4, 20, 19, 0, 0.4 }, { 0, -7, 10, 6, 0, 0 }, { 0, -11, 15, 4, 0, 0.4 } },
		blade = { { 4, -4, 4, 26, 45, 0.3 }, { -6, 6, 15, 3.5, 45, 0.4 }, { -10, 10, 4, 9, 45, 0.4 } },
		blades = { { 0, -1, 3.5, 30, 45, 0.2 }, { 0, -1, 3.5, 30, -45, 0.2 }, { -7, 6, 11, 3, 45, 0 }, { 7, 6, 11, 3, -45, 0 } },
		ring = { { 0, 3, 24, 24, 0, 0.5 }, { 0, 3, 15, 15, 0, 0.5, true }, { 0, -10, 9, 9, 45, 0.1 } },
		crown = { { 0, 9, 25, 5, 0, 0.2 }, { -9, 0, 6, 15, -14, 0.2 }, { 0, -3, 6, 21, 0, 0.2 }, { 9, 0, 6, 15, 14, 0.2 } },
		drop = { { 0, 4, 18, 18, 0, 0.5 }, { 0, -4, 12.6, 12.6, 45, 0.1 }, { 0, -12, 3.5, 7, 0, 0.5 } },
		flask = { { 0, 5, 19, 19, 0, 0.5 }, { 0, -6, 7, 9, 0, 0 }, { 0, -11, 11, 3, 0, 0.5 } },
		bell = { { 0, -12, 6, 6, 0, 0.5 }, { 0, -4, 18, 17, 0, 0.45 }, { 0, 1, 20, 11, 0, 0.12 }, { 0, 8, 27, 4, 0, 0.5 }, { 0, 13, 7, 7, 0, 0.5 } },
		star = { { 0, 0, 5, 30, 0, 0.5 }, { 0, 0, 30, 5, 0, 0.5 }, { 0, 0, 12, 12, 45, 0.2 } },
		eye = { { 0, 0, 28, 15, 0, 0.5 }, { 0, 0, 12, 12, 0, 0.5, true }, { 0, 0, 6, 6, 0, 0.5 } },
		wave = { { -8, 0, 5, 14, 18, 0.5 }, { 0, -2, 5, 22, 18, 0.5 }, { 8, 0, 5, 14, 18, 0.5 } },
		flame = { { 0, 5, 18, 17, 0, 0.5 }, { -1, -3, 13, 13, 45, 0.12 }, { 2, -10, 4, 10, 16, 0.5 }, { 0, 7, 8, 8, 0, 0.5, true } },
		moon = { { 0, 0, 25, 25, 0, 0.5 }, { 7, -4, 20, 20, 0, 0.5, true } },
		ward = { { 0, -3, 22, 18, 0, 0.2 }, { 0, 6, 15.5, 15.5, 45, 0.1 }, { 0, 0, 4, 16, 0, 0, true }, { 0, -2, 14, 4, 0, 0, true } },
	}
	function S.icon(parent, at, kind, color, k, cut)
		local f = frame(parent, at, UDim2.fromOffset(30 * k, 30 * k), nil, 1, V2(0.5, 0.5))
		for i, s in ICONS[kind] or ICONS.star do
			local q = frame(f, UDim2.new(0.5, s[1] * k, 0.5, s[2] * k), UDim2.fromOffset(s[3] * k, s[4] * k), if s[7] then cut or INK else color, 0, V2(0.5, 0.5))
			q.Rotation, q.ZIndex = s[5], 1 + i
			if s[6] > 0 then
				round(q, UDim.new(s[6], 0))
			end
		end
		return f
	end
	local PIC = { -- what a relic's rule looks like
		echo = "blades", flow = "wave", jar = "star", wound = "drop", chill = "star", cinder = "flame", poise = "fist", exec = "crown", finish = "wave", last = "heart", glass = "eye", after = "moon", dodgeHeal = "moon", dodgeSkill = "bell", riposte = "ward", stand = "bell", killHeal = "heart", leech = "drop", brew = "flask", flasks = "flask", lung = "wing", ult = "bell", hp = "heart", aura = "ward",
		charge = "fist", jump = "wing", counter = "ward", art = "drop", full = "heart", res = "ward", slayer = "crown", tolls = "coin", elem = "eye", sip = "flask", pouch = "jar", fleet = "wing",
		h_step = "blades", h_wake = "wave", h_again = "bell", h_warm = "heart", h_long = "ward", h_scald = "flame", h_hum = "wave", h_more = "star", h_cold = "star",
	}
	function S.relicPic(r)
		return PIC[r.stat] or "ring"
	end

	----------------------------------------------------------------- the stage
	local stage
	function S.close()
		if stage then
			local s = stage
			stage = nil
			s:Destroy()
		end
	end
	function S.root()
		return stage
	end
	-- a dark room the size of the screen, and a 1280 by 720 floor to set things on
	-- clear: the world stays in view up to this share of the screen, and goes dark behind the words after it
	function S.open(modal, color, shut, clear)
		H.closePanel()
		H.closeTalk()
		S.close()
		H.modal = modal
		local root = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromScale(3, 3), AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 1, BorderSizePixel = 0 }, menu)
		stage = root
		local top = (color or rgb(40, 40, 60)):Lerp(rgb(8, 8, 14), 0.8)
		local veil = new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(5, 5, 9)), ColorSequenceKeypoint.new(0.42, top), ColorSequenceKeypoint.new(0.68, rgb(5, 5, 9)), ColorSequenceKeypoint.new(1, rgb(3, 3, 6)) }) }, root)
		if clear then
			veil.Rotation, veil.Color = 0, ColorSequence.new(rgb(8, 8, 14))
			veil.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new((1 + clear) / 3 - 0.07, 1), NumberSequenceKeypoint.new((1 + clear) / 3, 0.12), NumberSequenceKeypoint.new(1, 0) })
		end
		tween(root, 0.22, { BackgroundTransparency = if modal == "reward" then 0.16 else 0.06 })
		local floor = frame(root, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(1280, 720), nil, 1, V2(0.5, 0.5))
		floor.Active = true -- a press that misses a button does nothing. Outside the floor it closes the screen
		-- a little dust in the light
		for i = 1, if clear then 0 else 10 do
			local m = frame(floor, UDim2.fromOffset(90 + i * 113 % 1130, 200 + i * 197 % 460), UDim2.fromOffset(3, 3), (color or C.gold):Lerp(C.bone, 0.5), 0.5)
			round(m)
			tween(m, 7 + i % 4, { Position = m.Position + UDim2.fromOffset(20, -170), BackgroundTransparency = 1 }, Enum.EasingStyle.Linear)
		end
		root.Activated:Connect(function()
			if shut then
				shut()
			end
		end)
		return floor
	end
	function S.title(floor, over, big, x, y, align)
		align = align or L
		local w = UDim2.fromOffset(900, 24)
		local ax = if align == L then 0 elseif align == R then 1 else 0.5
		text(floor, over, UDim2.fromOffset(x, y), w, 18, C.gold, nil, align, V2(ax, 0))
		local t = text(floor, big, UDim2.fromOffset(x, y + 18), UDim2.fromOffset(900, 66), 64, C.bone, nil, align, V2(ax, 0))
		t.FontFace, t.ZIndex = GOTH, 8
		return t
	end
	-- one slab: colour at the top runs down into the dark, a bright line on its head
	function S.slab(parent, x, y, w, h, color)
		local b = new("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.04, BorderSizePixel = 0 }, parent)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, color:Lerp(rgb(16, 16, 24), 0.52)), ColorSequenceKeypoint.new(0.46, color:Lerp(rgb(14, 14, 21), 0.88)), ColorSequenceKeypoint.new(1, rgb(11, 11, 17)) }) }, b)
		local line = frame(b, UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 3), color)
		return b, line
	end
	function S.halo(parent, at, r, color)
		for i, q in { { 1, 0.92 }, { 0.72, 0.89 }, { 0.46, 0.85 } } do
			round(frame(parent, at, UDim2.fromOffset(r * 2 * q[1], r * 2 * q[1]), color, q[2], V2(0.5, 0.5))).Name = "Halo" .. i
		end
	end
	-- a weapon lying at a slant in the light, slowly turning
	function S.arm(parent, pos, size, id, still)
		local src = RS.Assets.Weapons:FindFirstChild(id)
		if not src then
			return
		end
		local vp = new("ViewportFrame", { Position = pos, Size = size, BackgroundTransparency = 1, Ambient = rgb(150, 150, 170), LightColor = rgb(255, 240, 220), LightDirection = Vector3.new(-1, -1.2, -1) }, parent)
		vp.ZIndex = 5
		local m = Instance.new("Model")
		local c = src:Clone()
		c.Parent = m
		if D.Weapons[id] and D.Weapons[id].twin then
			local c2 = src:Clone()
			for _, p in c2:GetDescendants() do
				if p:IsA("BasePart") then
					p.CFrame = CFrame.new(1.7, -0.8, -0.6) * p.CFrame
				end
			end
			c2.CFrame = CFrame.new(1.7, -0.8, -0.6) * c2.CFrame
			c2.Parent = m
		end
		m.Parent = vp
		local cf, sz = m:GetBoundingBox()
		local pivot = CFrame.new(cf.Position)
		local rel = pivot:ToObjectSpace(m:GetPivot())
		local reach = math.max(sz.X, sz.Y) * 0.5
		local tilt = CFrame.Angles(0, 0, math.rad(-38))
		m:PivotTo(tilt * CFrame.Angles(0, math.rad(-16), 0) * rel)
		vp.CurrentCamera = new("Camera", { FieldOfView = 24, CFrame = CFrame.new(0, 0, reach * 0.94 / math.tan(math.rad(12))) }, vp)
		if not still then
			task.spawn(function()
				local t0 = os.clock()
				while vp:IsDescendantOf(game) do
					m:PivotTo(tilt * CFrame.Angles(0, math.rad(-16) + math.sin((os.clock() - t0) * 0.7) * 0.55, 0) * rel)
					RunService.PreRender:Wait()
				end
			end)
		end
		return vp
	end
	function S.lines(str, per)
		local n, run = 1, 0
		for w in str:gmatch("%S+") do
			if run + #w > per then
				n += 1
				run = 0
			end
			run += #w + 1
		end
		return n
	end
	-- a small diamond and a sentence; hands back where the next one goes
	function S.point(parent, x, y, w, str, color, px, tint)
		px = px or 18
		local n = S.lines(str, math.floor(w / (px * 0.395)))
		local d = frame(parent, UDim2.fromOffset(x + 5, y + px * 0.62), UDim2.fromOffset(6, 6), color, 0, V2(0.5, 0.5))
		d.Rotation = 45
		local t = text(parent, str, UDim2.fromOffset(x + 18, y), UDim2.fromOffset(w - 18, n * px * 1.12 + 4), px, tint or PALE, nil, L)
		t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
		return y + n * px * 1.12 + 7
	end
	function S.cap(str)
		return str:sub(1, 1):upper() .. str:sub(2)
	end

	----------------------------------------------------------------- reading what the server published
	function S.bag(str)
		local out = {}
		for i, s in string.split(str or me:GetAttribute("Bag") or "", ";") do
			local ty, r, el, marks = s:match("^(%w+)|(%d)|(%a*)|(.*)$")
			if ty and D.Weapons[ty] then
				out[i] = { type = ty, rarity = tonumber(r), element = el, marks = marks }
			end
		end
		return out, me:GetAttribute("Slot") or 1
	end
	function S.pouch()
		local out = {}
		for i, s in string.split(me:GetAttribute("Pouch") or "", ";") do
			local id, n = s:match("^(%a+):(%d+)$")
			if id and D.Items[id] then
				out[i] = { id = id, n = tonumber(n) }
			end
		end
		return out
	end
	function S.relics(str)
		local out = {}
		for _, s in string.split(str or me:GetAttribute("Relics") or "", ";") do
			local id, r = s:match("^(%a+):(%d)$")
			if id and D.RelicById[id] then
				table.insert(out, { r = D.RelicById[id], rank = tonumber(r) })
			end
		end
		return out
	end
	local function power(w)
		return D.power(me:GetAttribute("Hero") or "Blade", me:GetAttribute("Level") or 1, w.type, w.rarity)
	end

	----------------------------------------------------------------- the choice
	local pick
	function H.clearCards()
		H.reroll, H.relicChoice, pick = nil, nil, nil
		if H.modal == "reward" then
			S.close()
			H.modal = nil
		end
	end
	function H.later() -- step away without choosing
		if pick then
			H.clearCards()
			H.act("later")
			H.note("The echo will wait for you", C.gold)
		end
	end
	local W, HH, GAP = 344, 448, 34
	local function armCard(b, g)
		local w = g.w
		local def, rar = D.Weapons[w.type], D.Rarity[w.rarity]
		S.arm(b, UDim2.fromOffset(22, 8), UDim2.fromOffset(300, 196), w.type)
		local el = if w.element ~= "" then D.Elements[w.element] else nil
		text(b, rar.name:upper() .. "   " .. D.FamName[def.fam]:upper() .. (if el then "   " .. w.element:upper() else ""), UDim2.fromOffset(24, 206), UDim2.fromOffset(300, 20), 16, rar.color, nil, L)
		local n = text(b, w.name, UDim2.fromOffset(24, 224), UDim2.fromOffset(300, 34), if #w.name > 24 then 24 else 28, C.bone, nil, L)
		n.TextTruncate = Enum.TextTruncate.AtEnd
		local bag, slot = S.bag()
		local now_, was = power(w), if bag[slot] then power(bag[slot]) else 0
		local diff = math.floor(now_ - was + 0.5)
		text(b, ("%d"):format(now_), UDim2.fromOffset(24, 260), UDim2.fromOffset(90, 40), 34, C.bone, nil, L)
		text(b, "damage", UDim2.fromOffset(24 + #("%d"):format(now_) * 17 + 8, 272), UDim2.fromOffset(80, 22), 18, DIM, nil, L)
		text(b, if diff == 0 then "same as yours" elseif diff > 0 then "+" .. diff .. " over yours" else diff .. " to yours", UDim2.fromOffset(180, 272), UDim2.fromOffset(140, 22), 18, if diff > 0 then rgb(143, 224, 138) elseif diff < 0 then rgb(224, 122, 114) else DIM, nil, R)
		frame(b, UDim2.fromOffset(24, 304), UDim2.fromOffset(296, 1), rar.color, 0.7)
		local y = 312
		y = S.point(b, 24, y, 300, def.own[3], C.gold, 18, C.bone)
		for _, m in D.readMarks(w.marks) do
			if y < HH - 62 then
				y = S.point(b, 24, y, 300, D.markText(m.id, m.r), D.RankColor[m.r])
			end
		end
		if y < HH - 56 then
			S.point(b, 24, y, 300, def.art.name .. ", " .. D.artCost(me:GetAttribute("Hero") or "Blade", w.type) .. " mana", rgb(120, 158, 246), 18, rgb(168, 190, 250))
		end
		local fit = H.suits(w.type)
		text(b, fit, UDim2.fromOffset(24, HH - 30), UDim2.fromOffset(300, 20), 16, if fit:find("well") then rgb(143, 224, 138) elseif fit:find("Hard") then rgb(224, 122, 114) else DIM, nil, L)
		return w.name
	end
	local function relicCard(b, g)
		local r = D.RelicById[g.id]
		local col = D.RankColor[g.rank]
		S.halo(b, UDim2.fromOffset(W / 2, 108), 92, col)
		S.icon(b, UDim2.fromOffset(W / 2, 108), S.relicPic(r), col:Lerp(C.bone, 0.45), 3, col:Lerp(rgb(14, 14, 20), 0.8))
		text(b, if r.hero then "RELIC   ONLY FOR " .. D.Folk[r.hero].name:upper() elseif r.one then "RELIC" else "RELIC   " .. D.Ranks[g.rank].name:upper(), UDim2.fromOffset(24, 206), UDim2.fromOffset(300, 20), 16, col, nil, L)
		text(b, r.name, UDim2.fromOffset(24, 224), UDim2.fromOffset(300, 34), 28, C.bone, nil, L)
		frame(b, UDim2.fromOffset(24, 268), UDim2.fromOffset(296, 1), col, 0.7)
		local t = text(b, D.relicText(r, g.rank), UDim2.fromOffset(24, 278), UDim2.fromOffset(296, 120), 20, PALE, nil, L)
		t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
		text(b, if g.up then "Takes the place of your weaker one" else "Yours until the run ends", UDim2.fromOffset(24, HH - 30), UDim2.fromOffset(300, 20), 16, if g.up then rgb(143, 224, 138) else DIM, nil, L)
		return r.name
	end
	local function boonCard(b, g)
		local q = D.BoonById[g.id]
		local col = D.Gifts.boon.color
		S.halo(b, UDim2.fromOffset(W / 2, 108), 92, col)
		S.icon(b, UDim2.fromOffset(W / 2, 108), q.icon, col:Lerp(C.bone, 0.45), 3, col:Lerp(rgb(14, 14, 20), 0.8))
		text(b, "STRENGTH", UDim2.fromOffset(24, 206), UDim2.fromOffset(300, 20), 16, col, nil, L)
		text(b, q.name, UDim2.fromOffset(24, 224), UDim2.fromOffset(300, 34), 28, C.bone, nil, L)
		frame(b, UDim2.fromOffset(24, 268), UDim2.fromOffset(296, 1), col, 0.7)
		local t = text(b, D.boonText(q, g.rank), UDim2.fromOffset(24, 278), UDim2.fromOffset(296, 120), 20, PALE, nil, L)
		t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
		text(b, if q.level or q.tolls then "At once" else "Yours until the run ends", UDim2.fromOffset(24, HH - 30), UDim2.fromOffset(300, 20), 16, DIM, nil, L)
		return q.name
	end
	function S.tint(g)
		return if g.k == "arm" then D.Rarity[g.w.rarity].color elseif g.k == "relic" then D.RankColor[g.rank] else D.Gifts.boon.color
	end
	function H.reward(title, cards, rerolls, waiting)
		local again = pick ~= nil
		local floor = S.open("reward", S.tint(cards[1]))
		pick = {}
		S.title(floor, (title or "An echo"):upper() .. (if (waiting or 1) > 1 then "   " .. waiting - 1 .. " MORE WAITING" else ""), "Choose one", 640, 26, Enum.TextXAlignment.Center)
		local slabs, done = {}, false
		local x0 = 640 - (#cards * W + (#cards - 1) * GAP) / 2
		local touch, pad = UIS.PreferredInput == Enum.PreferredInput.Touch, UIS.PreferredInput == Enum.PreferredInput.Gamepad
		local function lean(i) -- the one looked at steps forward, the others step back
			for k, s in slabs do
				tween(s.b, 0.14, { Position = UDim2.fromOffset(s.x, if k == i then 128 else 142), BackgroundTransparency = if k == i or i == 0 then 0.02 else 0.22 })
				tween(s.line, 0.14, { Size = UDim2.new(1, 0, 0, if k == i then 6 else 3) })
			end
		end
		H.relicChoice = function(i)
			if done or not slabs[i] then
				return
			end
			done = true
			H.relicChoice, H.reroll = nil, nil
			for k, s in slabs do
				if k ~= i then
					tween(s.b, 0.2, { Position = UDim2.fromOffset(s.x, 190), BackgroundTransparency = 1 })
					for _, q in s.b:GetDescendants() do
						if q:IsA("TextLabel") then
							tween(q, 0.12, { TextTransparency = 1 })
						elseif q:IsA("Frame") then
							tween(q, 0.12, { BackgroundTransparency = 1 })
						elseif q:IsA("ViewportFrame") then
							tween(q, 0.12, { ImageTransparency = 1 })
						end
					end
				else
					tween(s.b, 0.22, { Position = UDim2.fromOffset(s.x, 116) }, Enum.EasingStyle.Back)
					tween(s.line, 0.22, { Size = UDim2.new(1, 0, 0, 10) })
				end
			end
			Audio.play("shimmer")
			Audio.play("bell", nil, 1.5, 0.5)
			local mine = pick
			task.delay(0.32, function()
				if pick == mine then
					H.clearCards()
				end
				H.act("relic", i)
			end)
		end
		for i, g in cards do
			local x = x0 + (i - 1) * (W + GAP)
			local b, line = S.slab(floor, x, 142, W, HH, S.tint(g))
			slabs[i] = { b = b, line = line, x = x }
			local _ = if g.k == "arm" then armCard(b, g) elseif g.k == "relic" then relicCard(b, g) else boonCard(b, g)
			if not touch then
				text(b, if pad then ({ "Left", "Up", "Right" })[i] else tostring(i), UDim2.new(1, -16, 0, 12), UDim2.fromOffset(60, 24), 20, S.tint(g), nil, R, V2(1, 0))
			end
			b.MouseEnter:Connect(function()
				if not done then
					lean(i)
				end
			end)
			b.SelectionGained:Connect(function()
				if not done then
					lean(i)
				end
			end)
			b.Activated:Connect(function()
				if H.relicChoice then
					H.relicChoice(i)
				end
			end)
			if not again then -- they arrive one after another
				b.Position = UDim2.fromOffset(x, 210)
				tween(b, 0.24 + i * 0.09, { Position = UDim2.fromOffset(x, 142) }, Enum.EasingStyle.Back)
			end
			if i == math.ceil(#cards / 2) and pad then
				focus(b)
			end
		end
		H.reroll = nil
		if (rerolls or 0) > 0 then
			H.reroll = function()
				H.reroll = nil
				H.act("reroll")
			end
			button(floor, (if touch then "" elseif pad then "Down   " else "4   ") .. "Draw again   (" .. rerolls .. " left)", UDim2.fromOffset(630, 628), UDim2.fromOffset(250, 42), 20, function()
				if H.reroll then
					H.reroll()
				end
			end, V2(1, 0))
		end
		button(floor, (if touch then "" elseif pad then "B   " else "Q   ") .. "Decide later", UDim2.fromOffset(if (rerolls or 0) > 0 then 650 else 640, 628), UDim2.fromOffset(250, 42), 20, H.later, V2(if (rerolls or 0) > 0 then 0 else 0.5, 0))
	end

	----------------------------------------------------------------- the belt and the pouch, bottom right
	local belt = frame(kit.hud, UDim2.new(1, -36, 1, -66), UDim2.fromOffset(150, 66), nil, 1, V2(1, 1))
	local spare = frame(kit.hud, UDim2.new(0.5, 495, 1, -164), UDim2.fromOffset(94, 40), nil, 1, V2(1, 1)) -- the other weapons, over the one in hand
	local last = ""
	function S.stepBelt(show)
		belt.Visible = show and UIS.PreferredInput ~= Enum.PreferredInput.Touch
		spare.Visible = belt.Visible
		local key = (me:GetAttribute("Bag") or "") .. "/" .. (me:GetAttribute("Slot") or 1) .. "/" .. (me:GetAttribute("Pouch") or "") .. "/" .. tostring(UIS.PreferredInput)
		if key == last or not belt.Visible then
			return
		end
		last = key
		belt:ClearAllChildren()
		spare:ClearAllChildren()
		local bag, slot = S.bag()
		local x = 150
		local pouch = S.pouch()
		for i = D.Pouch.slots, 1, -1 do -- things to use: a round place each, only while there is something in it
			local s = pouch[i]
			if s then
				local f = frame(belt, UDim2.fromOffset(x - 22, 22), UDim2.fromOffset(42, 42), rgb(8, 8, 12), 0.3, V2(0.5, 0.5))
				round(f)
				local it = D.Items[s.id]
				stroke(f, it.color, 2, 0.2)
				S.icon(f, UDim2.fromScale(0.5, 0.5), it.icon, it.color:Lerp(C.bone, 0.35), 0.86, rgb(14, 14, 20))
				text(belt, tostring(s.n), UDim2.fromOffset(x - 6, 38), UDim2.fromOffset(20, 18), 18, C.bone, nil, nil, V2(0.5, 0.5)).ZIndex = 12
				text(belt, H.key(tostring(i), if i == 1 then "Down" else ""), UDim2.fromOffset(x - 22, 55), UDim2.fromOffset(46, 16), 16, rgb(200, 190, 170), nil, nil, V2(0.5, 0.5))
				x -= 50
			end
		end
		x = 94
		for i = #bag, 1, -1 do
			local w = bag[i]
			if not w or i == slot then
				continue
			end
			local f = frame(spare, UDim2.fromOffset(x - 22, 20), UDim2.fromOffset(44, 38), rgb(8, 8, 12), 0.35, V2(0.5, 0.5))
			round(f, UDim.new(0, 5))
			stroke(f, D.Rarity[w.rarity].color, 1.5, 0.4)
			local vp = S.arm(f, UDim2.fromOffset(4, 2), UDim2.fromOffset(36, 34), w.type, true)
			if vp then
				vp.ImageTransparency = 0.2
			end
			x -= 50
		end
		if x < 94 then
			text(spare, H.key("Z", "Left"), UDim2.fromOffset(x - 4, 20), UDim2.fromOffset(40, 18), 18, C.bone, nil, R, V2(1, 0.5))
		end
	end
	-- something went into the pouch: show it for a moment, above the belt
	local gotN = 0
	function H.gotItem(id)
		local it = D.Items[id]
		gotN += 1
		local f = frame(kit.hud, UDim2.new(1, -40, 1, -238 - (gotN % 3) * 34), UDim2.fromOffset(280, 28), nil, 1, V2(1, 1))
		local ic = S.icon(f, UDim2.new(1, -12, 0.5, 0), it.icon, it.color, 0.7, rgb(14, 14, 20))
		local t = text(f, it.name, UDim2.new(1, -34, 0, 0), UDim2.new(1, -34, 1, 0), 20, C.bone, nil, R, V2(1, 0))
		tween(f, 0.3, { Position = f.Position - UDim2.fromOffset(0, 10) })
		task.delay(2.2, function()
			tween(t, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
			ic:Destroy()
			task.wait(0.55)
			f:Destroy()
		end)
	end

	----------------------------------------------------------------- who you are
	local function foot(floor, list) -- quiet buttons along the bottom right
		local x = 1240
		for _, b in list do
			local w = 40 + #b[1] * 10
			local k = button(floor, b[1], UDim2.fromOffset(x, 660), UDim2.fromOffset(w, 40), 20, b[2], V2(1, 0))
			if b[3] then
				focus(k)
				k.TextColor3 = C.gold
			end
			x -= w + 14
		end
	end
	S.foot = foot
	local function stand(floor, hero, weapon) -- the hero, as tall as the screen
		local src = RS.Assets.Heroes[hero]
		local vp = kit.figure(floor, UDim2.fromOffset(-150, 76), UDim2.fromOffset(620, 620), src, -24)
		vp.BackgroundTransparency = 1
		local _ = weapon
		return vp
	end
	function S.stats(floor, hero, level, x, y, w)
		local now_, last_ = D.statsAt(hero, level), D.statsAt(hero, D.Run.maxLevel)
		for i, id in D.StatOrder do
			local yy = y + (i - 1) * 35
			local g = D.grade(last_[id])
			local col = D.GradeColor[g]
			local strong = g == "S" or g == "A"
			text(floor, D.Stats[id].name, UDim2.fromOffset(x, yy), UDim2.fromOffset(120, 26), if strong then 24 else 20, if strong then C.bone else DIM, nil, L)
			text(floor, tostring(now_[id]), UDim2.fromOffset(x + 124, yy), UDim2.fromOffset(34, 26), if strong then 24 else 20, if strong then C.bone else DIM, nil, R)
			local bg = frame(floor, UDim2.fromOffset(x + 172, yy + 11), UDim2.fromOffset(w - 214, if strong then 6 else 3), rgb(38, 36, 46))
			frame(bg, UDim2.new(), UDim2.fromScale(math.clamp(last_[id] / 72, 0, 1), 1), col:Lerp(rgb(20, 18, 24), 0.66))
			frame(bg, UDim2.new(), UDim2.fromScale(math.clamp(now_[id] / 72, 0, 1), 1), col)
			text(floor, g, UDim2.fromOffset(x + w - 30, yy - 2), UDim2.fromOffset(30, 30), if strong then 28 else 20, col, nil, R)
		end
	end
	function H.sheet()
		local hero, lv = me:GetAttribute("Hero") or "Blade", me:GetAttribute("Level") or 1
		local h = D.Heroes[hero]
		local floor = S.open("panel", h.color, H.closePanel)
		kit.host(stage)
		stand(floor, hero)
		S.title(floor, h.role:upper() .. "   LEVEL " .. lv, D.Folk[hero].name, 40, 24)
		S.stats(floor, hero, lv, 452, 136, 356)
		local y = 440
		for _, r in { { h.skill, h.skillDesc, C.sea, "blades" }, { h.ult, h.ultDesc, C.gold, "bell" }, { "Your gift", h.passive, C.bone, "star" } } do
			S.icon(floor, UDim2.fromOffset(470, y + 20), r[4], r[3], 0.95)
			text(floor, r[1], UDim2.fromOffset(502, y - 2), UDim2.fromOffset(300, 24), 20, r[3], nil, L)
			local t = text(floor, r[2], UDim2.fromOffset(502, y + 20), UDim2.fromOffset(306, 40), 18, PALE, nil, L)
			t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
			y += 68
		end
		-- the belt
		local bag, slot = S.bag()
		text(floor, "ON YOUR BELT", UDim2.fromOffset(864, 100), UDim2.fromOffset(300, 20), 16, C.gold, nil, L)
		for i = 1, D.Belt do
			local w = bag[i]
			local yy = 126 + (i - 1) * 118
			if not w then
				frame(floor, UDim2.fromOffset(864, yy + 106), UDim2.fromOffset(376, 1), DIM, 0.8)
				text(floor, "Room for one more", UDim2.fromOffset(864, yy + 40), UDim2.fromOffset(376, 24), 18, rgb(104, 100, 94), nil, L)
				continue
			end
			local def, rar = D.Weapons[w.type], D.Rarity[w.rarity]
			local f = frame(floor, UDim2.fromOffset(864, yy), UDim2.fromOffset(376, 108), rar.color, if i == slot then 0.86 else 1)
			frame(f, UDim2.fromScale(0, 0), UDim2.new(0, if i == slot then 3 else 1, 1, 0), rar.color, if i == slot then 0 else 0.5)
			S.arm(f, UDim2.fromOffset(8, 10), UDim2.fromOffset(92, 88), w.type, i ~= slot)
			text(f, def.name, UDim2.fromOffset(110, 6), UDim2.fromOffset(262, 26), 24, rar.color:Lerp(C.bone, 0.35), nil, L).TextTruncate = Enum.TextTruncate.AtEnd
			local first = text(f, ("%d damage   "):format(power(w)) .. def.art.name .. (if w.element ~= "" then "   " .. w.element else ""), UDim2.fromOffset(110, 31), UDim2.fromOffset(262, 20), 16, DIM, nil, L)
			first.TextTruncate = Enum.TextTruncate.AtEnd
			local my = 52
			local rows = { { def.own[3], C.gold } }
			for _, m in D.readMarks(w.marks) do
				table.insert(rows, { D.markText(m.id, m.r), D.RankColor[m.r] })
			end
			for k, row in rows do
				if k > 3 then
					break
				end
				local t = text(f, row[1], UDim2.fromOffset(124, my), UDim2.fromOffset(250, 18), 16, if k == 1 and i ~= slot then rgb(120, 114, 104) else PALE, nil, L)
				t.TextTruncate = Enum.TextTruncate.AtEnd
				local d = frame(f, UDim2.fromOffset(114, my + 10), UDim2.fromOffset(5, 5), row[2], 0, V2(0.5, 0.5))
				d.Rotation = 45
				my += 18
			end
		end
		-- what the dream has given so far
		local own = S.relics()
		text(floor, "RELICS", UDim2.fromOffset(864, 492), UDim2.fromOffset(300, 20), 16, C.gold, nil, L)
		local tell = text(floor, if #own == 0 then "None yet. Captains, rites and night guardians leave them behind" else own[1].r.name .. ".  " .. D.relicText(own[1].r, own[1].rank), UDim2.fromOffset(864, 604), UDim2.fromOffset(376, 44), 18, PALE, nil, L)
		tell.TextWrapped, tell.TextYAlignment = true, Enum.TextYAlignment.Top
		for i, o in own do
			if i > 16 then
				break
			end
			local col = D.RankColor[o.rank]
			local b = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(884 + ((i - 1) % 8) * 47, 534 + math.floor((i - 1) / 8) * 44), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = col:Lerp(rgb(14, 14, 20), 0.72), BorderSizePixel = 0 }, floor)
			round(b)
			S.icon(b, UDim2.fromScale(0.5, 0.5), S.relicPic(o.r), col:Lerp(C.bone, 0.4), 0.78, col:Lerp(rgb(14, 14, 20), 0.72))
			local function say()
				tell.Text = o.r.name .. ".  " .. D.relicText(o.r, o.rank)
			end
			b.MouseEnter:Connect(say)
			b.SelectionGained:Connect(say)
			b.Activated:Connect(say)
		end
		foot(floor, { { "Close", H.closePanel, true }, { "Settings", H.settings } })
	end
	-- the same screen for an oath you have not sworn yet
	function H.oath(id)
		local h = D.Heroes[id]
		local w = D.Weapons[h.weapon]
		local live = H.fit and H.fit.meet(id) -- in the hall you are standing in front of them already
		local floor = S.open("panel", h.color, H.closePanel, if live then 0.33 else nil)
		kit.host(stage)
		if live then
			floor.Destroying:Connect(H.fit.part)
		else
			stand(floor, id)
		end
		S.title(floor, h.role:upper(), D.Folk[id].name, if live then 452 else 40, if live then 4 else 24)
		text(floor, h.blurb, UDim2.fromOffset(452, 92), UDim2.fromOffset(780, 30), 24, h.color:Lerp(C.bone, 0.4), nil, L)
		S.stats(floor, id, 1, 452, 150, 356)
		local hp, sta, mana = D.vitals(D.statsAt(id, 1))
		for i, q in { { hp, "health", rgb(224, 96, 96) }, { sta, "stamina", rgb(130, 204, 136) }, { mana, "mana", rgb(130, 164, 246) } } do
			text(floor, tostring(q[1]), UDim2.fromOffset(452 + (i - 1) * 122, 452), UDim2.fromOffset(110, 40), 34, q[3], nil, L)
			text(floor, q[2], UDim2.fromOffset(452 + (i - 1) * 122, 488), UDim2.fromOffset(110, 22), 18, DIM, nil, L)
		end
		S.arm(floor, UDim2.fromOffset(870, 136), UDim2.fromOffset(170, 130), h.weapon)
		text(floor, "STARTS WITH", UDim2.fromOffset(1052, 160), UDim2.fromOffset(200, 20), 16, C.gold, nil, L)
		local nm = text(floor, w.name, UDim2.fromOffset(1052, 180), UDim2.fromOffset(200, 60), 24, C.bone, nil, L)
		nm.TextWrapped, nm.TextYAlignment = true, Enum.TextYAlignment.Top
		local y = 290
		for _, r in { { w.art.name, w.art.desc, rgb(140, 174, 250), "drop" }, { h.skill, h.skillDesc, C.sea, "blades" }, { h.ult, h.ultDesc, C.gold, "bell" }, { "Gift", h.passive, C.bone, "star" } } do
			S.icon(floor, UDim2.fromOffset(884, y + 22), r[4], r[3], 1)
			text(floor, r[1], UDim2.fromOffset(920, y), UDim2.fromOffset(320, 26), 24, r[3], nil, L)
			local t = text(floor, r[2], UDim2.fromOffset(920, y + 26), UDim2.fromOffset(320, 44), 18, PALE, nil, L)
			t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
			y += 84
		end
		local mine = me:GetAttribute("Hero") == id
		foot(floor, { { if mine then "Your oath" else "Swear this oath", function()
			H.closePanel()
			if not mine and not me:GetAttribute("Ready") then
				H.act("oath", id)
				Audio.play("bell", nil, 1.2)
				H.note("You are sworn to " .. h.title:sub(1, 1) .. h.title:sub(2):lower(), h.color)
			end
		end, true }, { "Not now", H.closePanel } })
	end

	----------------------------------------------------------------- the round table: who, how high the tide, and the bell
	function H.table()
		local floor = S.open("panel", C.violet, H.closePanel)
		kit.host(stage)
		S.title(floor, "THE ROUND TABLE", "Who guards the bell?", 88, 22)
		local picks = { "", table.unpack(D.Finals) }
		local n = #picks
		local w = (1104 - (n - 1) * GAP) / n
		local slabs = {}
		for i, id in picks do
			local e = if id ~= "" then D.Enemies[id] else nil
			local col = if e then e.color else rgb(150, 142, 160)
			local b, line = S.slab(floor, 88 + (i - 1) * (w + GAP), 122, w, 356, col)
			slabs[id] = { b = b, line = line }
			if e then
				local a, c = e.name:match("^(.-), (.+)$")
				local vp = kit.figure(b, UDim2.fromOffset(0, 6), UDim2.new(1, 0, 1, -76), RS.Assets.Rigs[id])
				vp.BackgroundTransparency = 1
				text(b, a or e.name, UDim2.new(0, 22, 1, -72), UDim2.new(1, -30, 0, 34), 28, C.bone, nil, L)
				text(b, (c or "") .. ".  Cannot stand " .. D.Weak[id]:lower(), UDim2.new(0, 22, 1, -38), UDim2.new(1, -30, 0, 22), 18, col:Lerp(C.bone, 0.3), nil, L)
			else
				S.halo(b, UDim2.new(0.5, 0, 0, 150), 104, col)
				S.icon(b, UDim2.new(0.5, 0, 0, 150), "moon", col:Lerp(C.bone, 0.4), 3.4, col:Lerp(rgb(14, 14, 20), 0.82))
				text(b, "Whatever comes", UDim2.new(0, 22, 1, -72), UDim2.new(1, -30, 0, 34), 28, C.bone, nil, L)
				text(b, "Leave it to the dream", UDim2.new(0, 22, 1, -38), UDim2.new(1, -30, 0, 22), 18, PALE, nil, L)
			end
			b.Activated:Connect(function()
				H.act("vote", id)
				Audio.play("coin", nil, 0.9)
			end)
		end
		-- the tide: five marks on one line
		text(floor, "THE TIDE", UDim2.fromOffset(88, 506), UDim2.fromOffset(200, 20), 16, C.gold, nil, L)
		frame(floor, UDim2.fromOffset(98, 552), UDim2.fromOffset(4 * 118, 2), rgb(80, 76, 90))
		local tideN = text(floor, "", UDim2.fromOffset(88, 576), UDim2.fromOffset(560, 32), 28, C.sea, nil, L)
		local tideD = text(floor, "", UDim2.fromOffset(88, 608), UDim2.fromOffset(560, 44), 18, PALE, nil, L)
		tideD.TextWrapped, tideD.TextYAlignment = true, Enum.TextYAlignment.Top
		local marks = {}
		for i in D.Tides do
			local b = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromOffset(98 + (i - 1) * 118, 553), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1, BorderSizePixel = 0 }, floor)
			local d = frame(b, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(14, 14), C.sea, 0, V2(0.5, 0.5))
			d.Rotation = 45
			marks[i] = d
			b.Activated:Connect(function()
				H.act("tide", i)
				Audio.play("coin", nil, 0.8 + i * 0.08)
			end)
		end
		-- the one thing this screen is for
		local go = new("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(1192, 510), AnchorPoint = V2(1, 0), Size = UDim2.fromOffset(430, 108), BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0 }, floor)
		new("UIGradient", { Rotation = 0, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(74, 54, 26)), ColorSequenceKeypoint.new(0.5, rgb(156, 116, 52)), ColorSequenceKeypoint.new(1, rgb(74, 54, 26)) }) }, go)
		S.icon(go, UDim2.new(0, 62, 0.5, 0), "bell", rgb(255, 232, 178), 1.7)
		local goT = text(go, "", UDim2.new(0, 118, 0, 20), UDim2.new(1, -130, 0, 42), 34, rgb(255, 244, 218), nil, L)
		local goS = text(go, "", UDim2.new(0, 118, 0, 62), UDim2.new(1, -130, 0, 24), 18, rgb(240, 220, 180), nil, L)
		go.Activated:Connect(function()
			if me:GetAttribute("Ready") then
				H.act("unready")
			else
				H.act("ready", me:GetAttribute("Hero") or "Blade")
				Audio.play("bell")
				task.delay(0.3, H.closePanel)
			end
		end)
		go.MouseEnter:Connect(function()
			tween(go, 0.12, { Size = UDim2.fromOffset(446, 112) })
		end)
		go.MouseLeave:Connect(function()
			tween(go, 0.12, { Size = UDim2.fromOffset(430, 108) })
		end)
		focus(go)
		local isle = text(floor, "", UDim2.fromOffset(1192, 626), UDim2.fromOffset(430, 24), 18, C.sea, nil, R, V2(1, 0))
		foot(floor, { { "Close", H.closePanel }, { "Change the island", function()
			H.closePanel()
			H.mood()
		end } })
		local function all()
			local s = D.Realm.Shifts[kit.state:GetAttribute("Shift") or ""]
			isle.Text = if kit.state:GetAttribute("Moving") then "The island is moving" elseif s then "Tonight: " .. s.dream:sub(1, 1) .. s.dream:sub(2):lower() else "Tonight: the quiet isle"
			isle.TextColor3 = if s then s.color else PALE
			local v = me:GetAttribute("Vote") or ""
			for id, q in slabs do
				q.line.Size = UDim2.new(1, 0, 0, if v == id then 8 else 2)
				q.b.BackgroundTransparency = if v == id then 0 else 0.35
			end
			local top, cur = (me:GetAttribute("P_tide") or 0) + 1, me:GetAttribute("Tide") or 1
			for i, d in marks do
				d.Size = UDim2.fromOffset(if i == cur then 24 else 13, if i == cur then 24 else 13)
				d.BackgroundColor3 = if i == cur then C.sea elseif i <= top then PALE else rgb(66, 62, 74)
			end
			tideN.Text = D.Tides[cur].name
			tideD.Text = D.Tides[cur].desc .. (if top < #D.Tides then ".  Ring the Great Bell on your highest tide to raise the next" else "")
			goT.Text = if me:GetAttribute("Ready") then "Step back" elseif kit.state:GetAttribute("Phase") == "lobby" then "Ring the bell" else "Join the dream"
			local r, c = 0, 0
			for _, p in Players:GetPlayers() do
				c += 1
				r += if p:GetAttribute("Ready") then 1 else 0
			end
			goS.Text = D.Folk[me:GetAttribute("Hero") or "Blade"].name .. (if c > 1 then ",  " .. r .. " of " .. c .. " ready" else " will dream alone")
		end
		task.spawn(function()
			while floor:IsDescendantOf(game) do
				all()
				task.wait(0.15)
			end
		end)
	end

	----------------------------------------------------------------- the books: a list down the left, one thing large on the right
	-- it = { name, sub, text, color, model | arm | pic, points = { { words, color } }, act = { label, fn } }
	function H.book(title, sub, list)
		local floor = S.open("panel", list[1].color or C.gold, H.closePanel)
		kit.host(stage)
		S.title(floor, sub:upper(), title, 40, 22)
		local names = new("ScrollingFrame", { Position = UDim2.fromOffset(40, 124), Size = UDim2.fromOffset(330, 520), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = rgb(150, 124, 78), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, floor)
		new("UIListLayout", { Padding = UDim.new(0, 2) }, names)
		local page
		local rows = {}
		local function show(i)
			local it = list[i]
			for k, r in rows do
				r.t.TextColor3 = if k == i then C.bone else DIM
				r.l.BackgroundTransparency = if k == i then 0 else 1
				r.b.BackgroundTransparency = if k == i then 0.86 else 1
			end
			if page then
				page:Destroy()
			end
			page = frame(floor, UDim2.fromOffset(410, 100), UDim2.fromOffset(830, 560), nil, 1)
			local col = it.color or C.gold
			if it.model then
				kit.figure(page, UDim2.fromOffset(330, -80), UDim2.fromOffset(560, 640), it.model, it.yaw).BackgroundTransparency = 1
			elseif it.arm then
				S.halo(page, UDim2.fromOffset(620, 200), 190, col)
				S.arm(page, UDim2.fromOffset(400, 0), UDim2.fromOffset(440, 400), it.arm)
			elseif it.pic then
				S.halo(page, UDim2.fromOffset(620, 200), 150, col)
				S.icon(page, UDim2.fromOffset(620, 200), it.pic, col:Lerp(C.bone, 0.4), 5, col:Lerp(rgb(8, 8, 14), 0.84))
			end
			text(page, it.sub or "", UDim2.fromOffset(0, 40), UDim2.fromOffset(440, 22), 18, col, nil, L)
			local nm = text(page, it.name, UDim2.fromOffset(0, 60), UDim2.fromOffset(430, 104), 50, C.bone, nil, L)
			nm.TextWrapped, nm.TextYAlignment = true, Enum.TextYAlignment.Top
			local y = 74 + 52 * S.lines(it.name, 20)
			local tl = S.lines(it.text, 50)
			local t = text(page, it.text, UDim2.fromOffset(0, y), UDim2.fromOffset(410, tl * 24 + 10), 20, PALE, nil, L)
			t.TextWrapped, t.TextYAlignment = true, Enum.TextYAlignment.Top
			y += tl * 24 + 16
			for _, q in it.points or {} do
				y = S.point(page, 0, y, 410, q[1], q[2], 20)
			end
			if it.act then
				button(page, it.act[1], UDim2.fromOffset(0, math.max(y + 12, 440)), UDim2.fromOffset(220, 44), 22, it.act[2]).TextColor3 = C.gold
			end
		end
		for i, it in list do
			local b = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, -10, 0, if it.head then 34 else 32), BackgroundColor3 = it.color or C.gold, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = i }, names)
			local l = frame(b, UDim2.fromScale(0, 0), UDim2.new(0, 3, 1, 0), it.color or C.gold, 1)
			local t = text(b, it.name, UDim2.fromOffset(16, 0), UDim2.new(1, -20, 1, 0), 20, DIM, nil, L)
			t.TextTruncate = Enum.TextTruncate.AtEnd
			rows[i] = { b = b, l = l, t = t }
			b.Activated:Connect(function()
				show(i)
				Audio.play("coin", nil, 1.1, 0.5)
			end)
			b.SelectionGained:Connect(function()
				show(i)
			end)
			if i == 1 then
				focus(b)
			end
		end
		show(1)
		foot(floor, { { "Close", H.closePanel } })
	end
	function H.arms()
		local list = {}
		local hero = me:GetAttribute("Hero") or "Blade"
		for _, fam in D.Families do
			for _, id in D.Arms do
				local w = D.Weapons[id]
				if w.fam == fam then
					local grow = {}
					for _, s in D.StatOrder do
						if w.scale[s] then
							table.insert(grow, D.Stats[s].name .. " " .. D.scaleGrade(w.scale[s]))
						end
					end
					table.insert(list, { name = w.name, sub = D.FamName[fam] .. (if w.el then ",  " .. w.el:lower() else "") .. (if w.rare >= 3 then ",  only ever epic or finer" else ""), text = w.trait .. ".", arm = id, color = if w.el then D.Elements[w.el].color elseif w.rare >= 3 then D.Rarity[3].color else rgb(170, 176, 196), points = {
						{ w.own[3], C.gold }, { w.art.name .. ".  " .. w.art.desc, rgb(120, 158, 246) }, { "Grows with " .. table.concat(grow, " and ") .. ".  " .. H.suits(id), rgb(143, 224, 138) } },
						act = if me:GetAttribute("Hall") then { "Try it in the yard", function()
							H.act("try", id)
							H.closePanel()
							Audio.play("metal", nil, 0.8, 0.6)
							H.note(w.name .. ".  The straw men are out through the south door", C.gold)
						end } else nil })
				end
			end
		end
		local _ = hero
		H.book("Salt and Steel", #list .. " weapons the dream has given back", list)
	end
	function H.relicBook()
		local list = {}
		for _, r in D.Relics do
			local pts = {}
			if not r.one then
				for k = 2, 3 do
					table.insert(pts, { D.Ranks[k].name .. ": " .. D.relicText(r, k), D.RankColor[k] })
				end
			end
			table.insert(list, { name = r.name, sub = if r.hero then "Only " .. D.Folk[r.hero].name .. " is ever offered this" else "Relic", text = D.relicText(r, 1) .. ".", pic = S.relicPic(r), color = if r.hero then D.Heroes[r.hero].color else D.RankColor[2], points = pts })
		end
		H.book("On Relics", "What they took to sleep with them", list)
	end
	function H.foes()
		local list, order = {}, {}
		for _, pool in D.NightBoss do
			for _, id in pool do
				table.insert(order, id)
			end
		end
		for _, id in D.Finals do
			table.insert(order, id)
		end
		for _, id in { "Tocsin", "Bellhound", "Warden", "Mourner", "Waystone" } do
			if not D.Off[id] then
				table.insert(order, id)
			end
		end
		for _, id in order do
			local e = D.Enemies[id]
			local a, b = e.name:match("^(.-), (.+)$")
			if id == "Bellhound" then
				b = "Hunts in packs"
			elseif id == "Warden" then
				b = "Still on watch"
			elseif id == "Mourner" then
				b = "Never went home"
			elseif id == "Waystone" then
				b = "Looking for travellers"
			end
			table.insert(list, { name = a or e.name, sub = b or "Guardian of the night", text = D.Codex[id] or "Nobody has come back to describe it.", color = e.color, points = if D.Weak[id] then { { "Cannot stand " .. D.Weak[id]:lower() .. ". A blade that carries it cuts deeper" .. (if D.Weak[id] == "Storm" then "" elseif D.Weak[id] == "Ember" then ", and burns twice as hot" else ", and fills its measure twice as fast"), D.Elements[D.Weak[id]].color } } else nil, model = RS.Assets.Rigs[e.outfit or id] })
		end
		H.book("The Book of Sovereigns", "In the words of those they beat", list)
	end
	return S
end
