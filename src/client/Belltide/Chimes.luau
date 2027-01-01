-- Two screens for chimes: what came back with you, and your own small bell with three of them hanging on it.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local me = Players.LocalPlayer
local rgb, V2 = Color3.fromRGB, Vector2.new
local C = D.Colors
local L, MID = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center

return function(H, kit, S)
	local new, tween, frame, text, round, stroke, button, focus, Audio = kit.new, kit.tween, kit.frame, kit.text, kit.round, kit.stroke, kit.button, kit.focus, kit.Audio
	local DIM, PALE, DARK = rgb(150, 144, 134), rgb(212, 204, 188), rgb(14, 14, 20)

	local function mine()
		local out = {}
		for s in string.gmatch(me:GetAttribute("Chimes") or "", "[^;]+") do
			table.insert(out, D.chime(s))
		end
		return out
	end
	local function hung()
		return D.hung(me:GetAttribute("Hung"), me:GetAttribute("Hero") or "Blade")
	end
	-- a chime: a round face with the sign of its first mark, a short tongue under it
	local function face(parent, at, px, c, dim)
		local col = c.color
		local f = frame(parent, at, UDim2.fromOffset(px, px), col:Lerp(DARK, if dim then 0.86 else 0.68), 0, V2(0.5, 0.5))
		round(f)
		stroke(f, col, if c.boss then 2.5 else 1.5, if dim then 0.6 else 0.15)
		S.icon(f, UDim2.fromScale(0.5, 0.5), S.relicPic({ stat = c.marks[1].id }), col:Lerp(C.bone, if dim then 0.05 else 0.45), px / 52, col:Lerp(DARK, 0.7))
		if c.boss then -- a guardian's wears a small point at the top
			local d = frame(f, UDim2.fromScale(0.5, 0), UDim2.fromOffset(px * 0.17, px * 0.17), col, 0, V2(0.5, 0.5))
			d.Rotation = 45
		end
		return f
	end
	local function marks(parent, c, x, y, w, px)
		for _, m in c.marks do
			y = S.point(parent, x, y, w, D.markText(m.id, m.r), D.RankColor[m.r], px)
		end
		return y
	end

	-- after the reckoning
	function H.kept(list)
		local got = {}
		for _, s in list do
			local c = D.chime(s)
			if c then
				table.insert(got, c)
			end
		end
		if #got == 0 then
			return
		end
		local lead = got[#got]
		for _, c in got do
			lead = if c.boss then c else lead
		end
		local floor = S.open("panel", lead.color)
		kit.host(S.root())
		S.title(floor, "THIS CAME BACK WITH YOU", if #got == 1 then "A chime" else #got .. " chimes", 640, 56, MID)
		local w, gap = 268, 26
		local x0 = 640 - (#got * w + (#got - 1) * gap) / 2
		for i, c in got do
			local x = x0 + (i - 1) * (w + gap)
			local b, line = S.slab(floor, x, 240, w, 372, c.color)
			S.halo(b, UDim2.fromOffset(w / 2, 100), 76, c.color)
			face(b, UDim2.fromOffset(w / 2, 100), 88, c)
			text(b, if c.boss then "A GUARDIAN'S OWN" else "CHIME", UDim2.fromOffset(20, 184), UDim2.fromOffset(w - 30, 20), 16, c.color, nil, L)
			local n = text(b, c.name, UDim2.fromOffset(20, 202), UDim2.fromOffset(w - 30, 34), 26, C.bone, nil, L)
			n.TextTruncate = Enum.TextTruncate.AtEnd
			frame(b, UDim2.fromOffset(20, 242), UDim2.fromOffset(w - 40, 1), c.color, 0.7)
			marks(b, c, 20, 252, w - 34, 18)
			if c.boss then
				line.Size = UDim2.new(1, 0, 0, 7)
			end
			local to = b.Position
			b.Position = to + UDim2.fromOffset(0, 90)
			tween(b, 0.3 + i * 0.12, { Position = UDim2.fromOffset(x, 180) }, Enum.EasingStyle.Back)
			task.delay(0.15 + i * 0.12, function()
				if b.Parent then
					Audio.play("bell2", nil, 1 + i * 0.14, if c.boss then 1.2 else 0.7)
				end
			end)
		end
		S.deed(floor, UDim2.fromOffset(640, 590), UDim2.fromOffset(380, 82), "bell", "Hang them", "Three go with you into the next dream", H.chimes, V2(0.5, 0))
		S.foot(floor, { { "Later", H.closePanel } })
	end

	-- the bell itself
	function H.chimes(at)
		local hero = me:GetAttribute("Hero") or "Blade"
		local h = D.Heroes[hero]
		local floor = S.open("panel", C.gold, H.closePanel)
		kit.host(S.root())
		S.title(floor, "THE SMALL BELL", D.Folk[hero].name .. "'s chimes", 40, 22)
		local left, right, card
		local sel = at or 1
		local draw
		local function all()
			local list, up = mine(), hung()
			local left_ = table.clone(up)
			local on = {}
			for i, c in list do -- which of the ones you own are the ones hanging
				local k = table.find(left_, c.key)
				if k then
					table.remove(left_, k)
					on[i] = true
				end
			end
			return list, up, on
		end
		draw = function()
			for _, o in { left, right, card } do
				o:Destroy()
			end
			local list, up, on = all()
			sel = math.clamp(sel, 1, math.max(1, #list))
			-- left: the bell, and three cords
			left = frame(floor, UDim2.fromOffset(40, 120), UDim2.fromOffset(430, 520), nil, 1)
			S.halo(left, UDim2.fromOffset(200, 120), 170, C.gold)
			S.icon(left, UDim2.fromOffset(200, 120), "bell", rgb(255, 224, 160), 6, rgb(40, 32, 20))
			for i = 1, D.ChimeSlots do
				local x, y = 200 + (i - 2) * 134, if i == 2 then 372 else 340
				frame(left, UDim2.fromOffset(200 + (i - 2) * 40, 196), UDim2.fromOffset(2, 2), C.gold, 1)
				local x1, y1 = 200 + (i - 2) * 44, 200
				local dx, dy = x - x1, y - 40 - y1
				local cord = frame(left, UDim2.fromOffset((x + x1) / 2, (y - 40 + y1) / 2), UDim2.fromOffset(2, math.sqrt(dx * dx + dy * dy)), rgb(190, 160, 100), 0.3, V2(0.5, 0.5))
				cord.Rotation = -math.deg(math.atan2(dx, dy))
				local c = up[i] and D.chime(up[i])
				if c then
					face(left, UDim2.fromOffset(x, y), 78, c)
					local n = text(left, c.name, UDim2.fromOffset(x, y + 48), UDim2.fromOffset(132, 40), 17, C.bone, nil, MID, V2(0.5, 0))
					n.TextWrapped, n.TextYAlignment = true, Enum.TextYAlignment.Top
				else
					local f = frame(left, UDim2.fromOffset(x, y), UDim2.fromOffset(78, 78), rgb(8, 8, 12), 0.5, V2(0.5, 0.5))
					round(f)
					stroke(f, rgb(150, 124, 78), 1.2, 0.5)
					text(left, "Empty", UDim2.fromOffset(x, y + 48), UDim2.fromOffset(120, 22), 17, DIM, nil, MID, V2(0.5, 0))
				end
			end
			local tell = text(left, "These go into every dream with " .. D.Folk[hero].name .. ". Each oath has its own three", UDim2.fromOffset(200, 474), UDim2.fromOffset(380, 44), 18, DIM, nil, MID, V2(0.5, 0))
			tell.TextWrapped = true
			-- middle: everything that has come back
			right = new("ScrollingFrame", { Position = UDim2.fromOffset(500, 130), Size = UDim2.fromOffset(370, 510), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = rgb(150, 124, 78), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, floor)
			new("UIGridLayout", { CellSize = UDim2.fromOffset(80, 80), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, right)
			if #list == 0 then
				local n = text(floor, "Nothing yet. Every dream leaves you a chime, won or lost", UDim2.fromOffset(500, 150), UDim2.fromOffset(340, 60), 20, PALE, nil, L)
				n.TextWrapped, n.Parent = true, left
				n.Position = UDim2.fromOffset(460, 20)
			end
			for i, c in list do
				local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = c.color, BackgroundTransparency = if i == sel then 0.82 else 1, BorderSizePixel = 0, LayoutOrder = i }, right)
				face(b, UDim2.fromScale(0.5, 0.5), 58, c, not on[i] and i ~= sel)
				if on[i] then
					frame(b, UDim2.fromScale(0.5, 1), UDim2.new(0.6, 0, 0, 3), C.gold, 0, V2(0.5, 1))
				end
				b.Activated:Connect(function()
					Audio.play("bell2", nil, 1.1 + (i % 5) * 0.12, 0.5)
					if sel == i then
						H.act("hang", i)
					else
						sel = i
						draw()
					end
				end)
				if i == sel then
					focus(b)
				end
			end
			-- right: the one looked at
			card = frame(floor, UDim2.fromOffset(910, 120), UDim2.fromOffset(330, 520), nil, 1)
			local c = list[sel]
			if c then
				S.halo(card, UDim2.fromOffset(165, 100), 96, c.color)
				face(card, UDim2.fromOffset(165, 100), 108, c)
				text(card, if c.boss then "FROM " .. (D.Enemies[c.boss].name:match("^(.-),") or D.Enemies[c.boss].name):upper() else #c.marks .. (if #c.marks == 1 then " MARK" else " MARKS"), UDim2.fromOffset(0, 208), UDim2.fromOffset(330, 20), 16, c.color, nil, L)
				local n = text(card, c.name, UDim2.fromOffset(0, 226), UDim2.fromOffset(330, 40), 32, C.bone, nil, L)
				n.TextTruncate = Enum.TextTruncate.AtEnd
				local y = marks(card, c, 0, 274, 330, 20)
				if c.say then
					local s = text(card, c.say, UDim2.fromOffset(0, y + 4), UDim2.fromOffset(330, 44), 18, DIM, nil, L)
					s.TextWrapped, s.TextYAlignment = true, Enum.TextYAlignment.Top
				end
				local go = button(card, if on[sel] then "Take it down" else "Hang it", UDim2.fromOffset(0, 440), UDim2.fromOffset(200, 48), 24, function()
					H.act("hang", sel)
				end)
				go.TextColor3 = C.gold
				if not c.boss and not on[sel] then
					button(card, "Melt, +" .. c.melt, UDim2.fromOffset(212, 440), UDim2.fromOffset(118, 48), 18, function()
						H.act("melt", sel, c.key)
					end)
				end
			end
		end
		local none = UDim2.new()
		left, right, card = frame(floor, none, none), frame(floor, none, none), frame(floor, none, none)
		draw()
		local cons = {}
		for _, k in { "Chimes", "Hung" } do
			table.insert(cons, me:GetAttributeChangedSignal(k):Connect(function()
				if floor:IsDescendantOf(game) then
					draw()
				end
			end))
		end
		floor.Destroying:Connect(function()
			for _, c in cons do
				c:Disconnect()
			end
		end)
		S.foot(floor, { { "Close", H.closePanel }, { "What it has counted", H.record } })
		local _ = h
	end
end
