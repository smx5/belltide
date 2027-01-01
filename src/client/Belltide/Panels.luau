-- The other full screens: lists, questions, the wayside bell, what the small bell counted, how a run ended.
-- They use the same stage and the same shapes as Screens.
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local me = Players.LocalPlayer
local rgb = Color3.fromRGB
local C = D.Colors
local V2 = Vector2.new
local L, R, MID = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
local TOP = Enum.TextYAlignment.Top

return function(H, kit, S)
	local new, tween, frame, text, round, button, focus, Audio = kit.new, kit.tween, kit.frame, kit.text, kit.round, kit.button, kit.focus, kit.Audio
	local GOTH, menu = kit.GOTH, kit.menu
	local DIM, PALE, DARK = rgb(150, 144, 134), rgb(212, 204, 188), rgb(14, 14, 20)

	local function para(parent, str, at, size, px, color, align)
		local t = text(parent, str, at, size, px, color or PALE, nil, align or L)
		t.TextWrapped, t.TextYAlignment = true, TOP
		return t
	end
	-- the one gold thing a screen is for
	local function deed(parent, at, size, icon, label, small, cb, anchor)
		local b = new("TextButton", { Text = "", AutoButtonColor = false, Position = at, AnchorPoint = anchor or V2(1, 0), Size = size, BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0 }, parent)
		new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(74, 54, 26)), ColorSequenceKeypoint.new(0.5, rgb(156, 116, 52)), ColorSequenceKeypoint.new(1, rgb(74, 54, 26)) }) }, b)
		S.icon(b, UDim2.new(0, 48, 0.5, 0), icon, rgb(255, 232, 178), 1.25)
		local t = text(b, label, UDim2.new(0, 92, 0.5, if small then -34 else -20), UDim2.new(1, -100, 0, 40), 30, rgb(255, 244, 218), nil, L)
		local s = text(b, small or "", UDim2.new(0, 92, 0.5, 8), UDim2.new(1, -100, 0, 22), 18, rgb(240, 220, 180), nil, L)
		local big = size + UDim2.fromOffset(12, 4)
		b.MouseEnter:Connect(function()
			tween(b, 0.12, { Size = big })
		end)
		b.MouseLeave:Connect(function()
			tween(b, 0.12, { Size = size })
		end)
		b.Activated:Connect(cb)
		return b, t, s
	end
	S.deed = deed

	----------------------------------------------------------------- an empty stage with a name on it, for anything that lays itself out
	function H.panel(w, h, title, sub, color)
		local floor = S.open("panel", color or rgb(96, 104, 168), H.closePanel)
		kit.host(S.root())
		local pan = frame(floor, UDim2.new(0.5, 0, 0.5, 14), UDim2.fromOffset(w, h), nil, 1, V2(0.5, 0.5))
		pan.Active = true
		tween(pan, 0.24, { Position = UDim2.fromScale(0.5, 0.5) })
		S.title(pan, sub or "", title, 30, 8)
		return pan
	end

	-- the same, on the right side only, with the world still showing on the left
	function H.side(title, sub, color)
		local floor = S.open("panel", color or rgb(96, 104, 168), H.closePanel, 0.53)
		kit.host(S.root())
		local pan = frame(floor, UDim2.fromOffset(740, 0), UDim2.fromOffset(540, 720), nil, 1)
		pan.Active = true
		tween(pan, 0.24, { Position = UDim2.fromOffset(716, 0) })
		S.title(pan, sub or "", title, 0, 14)
		return pan, floor
	end

	----------------------------------------------------------------- lists. One column gets a page beside it that says what the row does
	-- tabs = { { title, columns, rows() } }   row = { name, desc?, color?, swatch?, icon?, state() -> text, color, lit, cb }
	function H.tabs(title, sub, tabs, at, _tall, icon)
		local floor = S.open("panel", rgb(96, 104, 168), H.closePanel)
		kit.host(S.root())
		S.title(floor, sub:upper(), title, 40, 22)
		local many = #tabs > 1
		local box, page
		local live, heads = {}, {}
		local function about(r) -- the page beside the list
			if page then
				page:Destroy()
			end
			page = frame(floor, UDim2.fromOffset(820, 130), UDim2.fromOffset(420, 510), nil, 1)
			local col = r.color or C.gold
			S.halo(page, UDim2.fromOffset(210, 150), 130, col)
			S.icon(page, UDim2.fromOffset(210, 150), r.icon or icon or "bell", col:Lerp(C.bone, 0.4), 4.2, col:Lerp(rgb(8, 8, 14), 0.84))
			local n = para(page, r.name, UDim2.fromOffset(0, 306), UDim2.fromOffset(420, 76), 34, C.bone, MID)
			n.FontFace = GOTH
			para(page, r.desc or "", UDim2.fromOffset(30, 312 + 36 * S.lines(r.name, 26)), UDim2.fromOffset(360, 90), 20, PALE, MID)
		end
		local function show(i)
			if box then
				box:Destroy()
			end
			table.clear(live)
			for k, b in heads do
				b.TextColor3 = if k == i then C.gold else DIM
			end
			local cols, rows = tabs[i][2], tabs[i][3]()
			local solo = cols == 1 and not many
			local deep = false
			for _, r in rows do
				deep = deep or r.desc ~= nil and not solo
			end
			local touch = UIS.PreferredInput == Enum.PreferredInput.Touch
			local rh = if solo then (if touch then 68 else 60) elseif deep then 62 else 42
			box = new("ScrollingFrame", { Position = UDim2.fromOffset(40, if many then 172 else 130), Size = UDim2.fromOffset(if solo then 730 else 1200, if many then 470 else 512), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = rgb(150, 124, 78), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, floor)
			new("UIGridLayout", { CellSize = UDim2.new(1 / cols, -10, 0, rh), CellPadding = UDim2.fromOffset(8, if solo then 4 else 6), SortOrder = Enum.SortOrder.LayoutOrder }, box)
			for k, r in rows do
				local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = r.color or C.gold, BackgroundTransparency = if solo then 1 else 0.94, BorderSizePixel = 0, LayoutOrder = k }, box)
				local edge = frame(b, UDim2.fromScale(0, 0), UDim2.new(0, 3, 1, 0), r.color or C.gold, 1)
				if solo then
					frame(b, UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 1), rgb(120, 114, 104), 0.75, V2(0, 1))
				end
				local left = 18
				if r.swatch then
					frame(b, UDim2.new(0, 16, 0.5, 0), UDim2.fromOffset(24, 24), r.swatch, 0, V2(0, 0.5))
					left = 52
				end
				local px = if solo then 26 elseif deep then 22 else 19
				local n = text(b, r.name, UDim2.fromOffset(left, if deep and r.desc then 7 else 0), UDim2.new(1, -left - (if r.state then 150 else 10), if deep and r.desc then 0 else 1, if deep and r.desc then 26 else 0), px, r.color or (if solo then PALE else C.bone), nil, L)
				n.TextTruncate = Enum.TextTruncate.AtEnd
				if deep and r.desc then
					text(b, r.desc, UDim2.fromOffset(left, 33), UDim2.new(1, -left - 130, 0, 20), 16, DIM, nil, L).TextTruncate = Enum.TextTruncate.AtEnd
				end
				if r.state then
					table.insert(live, { r = r, edge = edge, t = text(b, "", UDim2.new(1, -18, 0, 0), UDim2.new(0, 180, 1, 0), if solo then 24 else 18, C.gold, nil, R, V2(1, 0)) })
				end
				local function on()
					tween(b, 0.1, { BackgroundTransparency = 0.86 })
					if solo then
						n.TextColor3 = C.bone
						about(r)
					end
				end
				local function off()
					tween(b, 0.2, { BackgroundTransparency = if solo then 1 else 0.94 })
					if solo then
						n.TextColor3 = r.color or PALE
					end
				end
				b.MouseEnter:Connect(on)
				b.MouseLeave:Connect(off)
				b.SelectionGained:Connect(on)
				b.SelectionLost:Connect(off)
				b.Activated:Connect(function()
					if solo then
						about(r)
					end
					if r.cb then
						Audio.play("coin", nil, 1.1)
						r.cb()
					end
				end)
				if k == 1 then
					focus(b)
					if solo then
						about(r)
					end
				end
			end
		end
		if many then
			local w = math.min(170, 1200 / #tabs)
			for i, t in tabs do
				heads[i] = button(floor, t[1], UDim2.fromOffset(40 + (i - 1) * w, 122), UDim2.fromOffset(w - 8, 38), 20, function()
					show(i)
				end)
			end
		end
		show(at or 1)
		S.foot(floor, { { "Close", H.closePanel } })
		task.spawn(function()
			while floor:IsDescendantOf(game) do
				for _, l in live do
					if l.t.Parent then
						local str, col, lit = l.r.state()
						l.t.Text, l.t.TextColor3 = str or "", col or C.gold
						l.edge.BackgroundColor3, l.edge.BackgroundTransparency = C.sea, if lit then 0 else 1
					end
				end
				task.wait(0.12)
			end
		end)
	end

	----------------------------------------------------------------- a question with two or three big answers: { label, small print, what happens, icon }
	function H.choice(title, opts, over)
		local floor = S.open("panel", C.gold)
		kit.host(S.root())
		S.title(floor, over or "", title, 640, 92, MID)
		local w, gap = 380, 36
		local x0 = 640 - (#opts * w + (#opts - 1) * gap) / 2
		for i, o in opts do
			local col = if i == 1 then C.gold else rgb(140, 150, 178)
			local x = x0 + (i - 1) * (w + gap)
			local b, line = S.slab(floor, x, 230, w, 340, col)
			S.halo(b, UDim2.fromOffset(w / 2, 114), 88, col)
			S.icon(b, UDim2.fromOffset(w / 2, 114), o[4] or (if i == 1 then "blades" else "bell"), col:Lerp(C.bone, 0.45), 2.9, col:Lerp(DARK, 0.8))
			text(b, o[1], UDim2.fromOffset(20, 222), UDim2.new(1, -40, 0, 38), 32, C.bone)
			para(b, o[2], UDim2.fromOffset(40, 264), UDim2.new(1, -80, 0, 60), 20, PALE, MID)
			local function lean(on)
				tween(b, 0.14, { Position = UDim2.fromOffset(x, if on then 218 else 230) })
				tween(line, 0.14, { Size = UDim2.new(1, 0, 0, if on then 7 else 3) })
			end
			b.MouseEnter:Connect(function()
				lean(true)
			end)
			b.MouseLeave:Connect(function()
				lean(false)
			end)
			b.SelectionGained:Connect(function()
				lean(true)
			end)
			b.SelectionLost:Connect(function()
				lean(false)
			end)
			b.Activated:Connect(function()
				H.closePanel()
				Audio.play("coin", nil, 0.8)
				o[3]()
			end)
			if i == 1 then
				focus(b)
			end
		end
	end

	----------------------------------------------------------------- the wayside bell: it takes the right side only, so you still see what walks up on you
	local shr
	function H.closeShrine()
		if shr then
			shr:Destroy()
			shr = nil
			H.modal = nil
		end
	end
	function H.shrine()
		H.closeShrine()
		H.modal = "shrine"
		shr = frame(menu, UDim2.fromScale(1, 0.5), UDim2.new(0, 760, 3, 0), rgb(5, 5, 9), 0, V2(1, 0.5))
		shr.Active = true
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.34, 0.16), NumberSequenceKeypoint.new(1, 0.04) }) }, shr)
		local floor = frame(shr, UDim2.new(1, -40, 0.5, 0), UDim2.fromOffset(440, 700), nil, 1, V2(1, 0.5))
		text(floor, "WAYSIDE BELL", UDim2.fromOffset(0, 18), UDim2.fromOffset(440, 22), 18, C.gold, nil, L)
		local head = text(floor, "", UDim2.fromOffset(0, 36), UDim2.fromOffset(440, 66), 60, C.bone, nil, L)
		head.FontFace, head.RichText = GOTH, true
		local purse = text(floor, "", UDim2.fromOffset(0, 104), UDim2.fromOffset(440, 26), 20, PALE, nil, L)
		local rows = {}
		local function row(key, label, y, px)
			local n = text(floor, label, UDim2.fromOffset(0, y), UDim2.fromOffset(200, 28), px, DIM, nil, L)
			local a = text(floor, "", UDim2.fromOffset(200, y), UDim2.fromOffset(80, 28), px, DIM, nil, R)
			local b = text(floor, "", UDim2.fromOffset(310, y), UDim2.fromOffset(130, 28), px, C.sea, nil, R)
			rows[key] = { n = n, a = a, b = b }
		end
		for i, q in { { "hp", "Health" }, { "sta", "Stamina" }, { "mana", "Mana" }, { "dmg", "Your weapon" } } do
			row(q[1], q[2], 150 + (i - 1) * 32, 24)
		end
		frame(floor, UDim2.fromOffset(0, 290), UDim2.fromOffset(440, 1), rgb(150, 124, 78), 0.6)
		for i, id in D.StatOrder do
			row(id, D.Stats[id].name, 302 + (i - 1) * 29, 20)
		end
		local many = 1
		local go, goT, goS = deed(floor, UDim2.fromOffset(0, 556), UDim2.fromOffset(440, 82), "bell", "", " ", function()
			H.act("level", many)
		end, V2(0, 0))
		button(floor, "Leave", UDim2.fromOffset(440, 652), UDim2.fromOffset(120, 38), 20, H.closeShrine, V2(1, 0))
		local function put(key, was, will)
			local r = rows[key]
			local up = will > was
			r.a.Text, r.b.Text = tostring(was), if up then tostring(will) .. "  +" .. will - was else ""
			r.n.TextColor3, r.a.TextColor3 = if up then C.bone else DIM, if up then PALE else DIM
		end
		local function refresh()
			local lv, tolls = me:GetAttribute("Level") or 1, me:GetAttribute("Tolls") or 0
			local hero = me:GetAttribute("Hero") or "Blade"
			local sum, n = 0, 0 -- as many levels as the tolls stretch to
			while lv + n < D.Run.maxLevel and sum + D.levelCost(lv + n) <= tolls do
				sum += D.levelCost(lv + n)
				n += 1
			end
			many = math.max(n, 1)
			local full = lv >= D.Run.maxLevel
			local to = if full then lv else lv + many
			head.Text = "Level " .. lv .. (if full then "" else " <font color='#7ee8dc'>to " .. to .. "</font>")
			purse.Text = "You carry " .. tolls .. " tolls"
			local a, b = D.statsAt(hero, lv), D.statsAt(hero, to)
			for _, id in D.StatOrder do
				put(id, a[id], b[id])
			end
			local h1, s1, m1 = D.vitals(a)
			local h2, s2, m2 = D.vitals(b)
			put("hp", math.floor(h1), math.floor(h2))
			put("sta", math.floor(s1), math.floor(s2))
			put("mana", math.floor(m1), math.floor(m2))
			local bag, slot = S.bag()
			local w = bag[slot]
			put("dmg", if w then math.floor(D.power(hero, lv, w.type, w.rarity) + 0.5) else 0, if w then math.floor(D.power(hero, to, w.type, w.rarity) + 0.5) else 0)
			go.BackgroundTransparency = if full or n == 0 then 0.55 else 0
			goT.Text = if full then "Nothing higher" elseif n == 0 then "Not enough tolls" else "Grow stronger"
			goS.Text = if full then "You have reached the last note" elseif n == 0 then D.levelCost(lv) - tolls .. " more for the next level" else sum .. " tolls for " .. n .. (if n == 1 then " level" else " levels")
		end
		refresh()
		focus(go)
		local cons = {}
		for _, k in { "Tolls", "Level", "Bag" } do
			table.insert(cons, me:GetAttributeChangedSignal(k):Connect(refresh))
		end
		shr.Destroying:Connect(function()
			for _, c in cons do
				c:Disconnect()
			end
		end)
	end

	----------------------------------------------------------------- what the small bell has counted
	function H.record()
		local floor = S.open("panel", C.gold, H.closePanel)
		kit.host(S.root())
		S.title(floor, "IT HAS BEEN COUNTING", "The Small Bell", 40, 22)
		local best = me:GetAttribute("P_best") or 0
		for i, r in { { "Dreams walked", me:GetAttribute("P_runs") or 0, "moon", rgb(150, 142, 190) }, { "Times the Great Bell rang", me:GetAttribute("P_wins") or 0, "bell", C.gold }, { "Nightmares ended", me:GetAttribute("P_kills") or 0, "blades", rgb(214, 96, 90) }, { "Fastest victory", if best > 0 then ("%d:%02d"):format(best // 60, best % 60) else "None", "star", rgb(130, 164, 246) }, { "Highest tide", D.Tides[(me:GetAttribute("P_tide") or 0) + 1].name:gsub(" [Tt]ide$", ""), "wave", C.sea } } do
			local b = S.slab(floor, 40 + (i - 1) * 244, 180, 224, 340, r[4])
			S.halo(b, UDim2.fromOffset(112, 100), 70, r[4])
			S.icon(b, UDim2.fromOffset(112, 100), r[3], r[4]:Lerp(C.bone, 0.4), 2.2, r[4]:Lerp(DARK, 0.8))
			text(b, tostring(r[2]), UDim2.fromOffset(0, 196), UDim2.new(1, 0, 0, 54), if #tostring(r[2]) > 6 then 36 else 52, C.bone).FontFace = GOTH
			para(b, r[1], UDim2.fromOffset(20, 262), UDim2.new(1, -40, 0, 50), 20, PALE, MID)
		end
		S.foot(floor, { { "Close", H.closePanel, true } })
	end

	----------------------------------------------------------------- how the run ended
	function H.results(won, reached, secs, rows, final)
		H.closeAll()
		H.clearCards()
		H.closeShrine()
		local mine
		for _, r in rows do
			if r.me == me.UserId then
				mine = r
			end
		end
		local tint = if won then C.gold else rgb(196, 62, 62)
		local bag, relics = S.bag(mine and mine.bag or ""), S.relics(mine and mine.relics or "")
		local floor = S.open("panel", tint)
		kit.host(S.root())
		if mine then
			kit.figure(floor, UDim2.fromOffset(-150, 86), UDim2.fromOffset(620, 620), RS.Assets.Heroes[mine.hero], -24).BackgroundTransparency = 1
		end
		text(floor, ("TIME  %d:%02d"):format(secs // 60, secs % 60), UDim2.fromOffset(452, 20), UDim2.fromOffset(780, 24), 18, C.gold, nil, L)
		local t = text(floor, if won then "The Bell Rang" else "They Sleep On", UDim2.fromOffset(450, 38), UDim2.fromOffset(800, 88), 84, if won then rgb(255, 226, 160) else rgb(224, 86, 80), nil, L)
		t.FontFace = GOTH
		text(floor, if won then (final:match("^(.-),") or final) .. " can rest now" else "You reached " .. reached:gsub("DAY", "day") .. ". You will wake them next time", UDim2.fromOffset(452, 124), UDim2.fromOffset(780, 30), 24, PALE, nil, L)
		local cols = { { "Level", 850 }, { "Slain", 930 }, { "Damage", 1030 }, { "Raised", 1130 }, { "Fallen", 1230 } }
		for _, c in cols do
			text(floor, c[1], UDim2.fromOffset(c[2], 172), UDim2.fromOffset(100, 20), 16, DIM, nil, R, V2(1, 0))
		end
		for i, r in rows do
			local y = 196 + (i - 1) * 46
			local col = D.Heroes[r.hero].color
			local f = frame(floor, UDim2.fromOffset(452, y), UDim2.fromOffset(788, 42), col, if r.me == me.UserId then 0.86 else 0.95)
			frame(f, UDim2.fromScale(0, 0), UDim2.new(0, 3, 1, 0), col)
			text(f, r.name, UDim2.fromOffset(18, 0), UDim2.new(0, 190, 1, 0), 24, C.bone, nil, L).TextTruncate = Enum.TextTruncate.AtEnd
			text(f, D.Folk[r.hero].name, UDim2.fromOffset(214, 0), UDim2.new(0, 120, 1, 0), 20, col:Lerp(C.bone, 0.2), nil, L)
			for k, v in { r.level, r.kills, r.dmg, r.revives, r.downs } do
				text(f, tostring(v), UDim2.fromOffset(cols[k][2] - 452, 0), UDim2.new(0, 100, 1, 0), 22, C.bone, nil, R, V2(1, 0))
			end
		end
		-- what this run turned into
		local y = 196 + math.max(#rows, 1) * 46 + 22
		if #bag > 0 then
			text(floor, "WHAT YOU CARRIED", UDim2.fromOffset(452, y), UDim2.fromOffset(300, 20), 16, C.gold, nil, L)
			for i, w in bag do
				local col = D.Rarity[w.rarity].color
				local f = frame(floor, UDim2.fromOffset(452 + (i - 1) * 266, y + 26), UDim2.fromOffset(256, 72), col, 0.92)
				frame(f, UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 2), col, 0, V2(0, 1))
				S.arm(f, UDim2.fromOffset(4, 4), UDim2.fromOffset(72, 62), w.type, true)
				para(f, D.Weapons[w.type].name, UDim2.fromOffset(82, 14), UDim2.fromOffset(168, 50), 20, col:Lerp(C.bone, 0.4))
			end
			y += 110
		end
		for i, o in relics do
			if i <= 17 then
				local col = D.RankColor[o.rank]
				local q = frame(floor, UDim2.fromOffset(472 + (i - 1) * 46, y + 20), UDim2.fromOffset(38, 38), col:Lerp(DARK, 0.72), 0, V2(0.5, 0.5))
				round(q)
				S.icon(q, UDim2.fromScale(0.5, 0.5), S.relicPic(o.r), col:Lerp(C.bone, 0.4), 0.78, col:Lerp(DARK, 0.72))
			end
		end
		if mine and (mine.marks or 0) > 0 then
			local m = text(floor, "+" .. mine.marks .. " marks", UDim2.fromOffset(452, 590), UDim2.fromOffset(300, 50), 44, C.gold, nil, L)
			m.FontFace = GOTH
			new("UIScale", { Scale = 0.6 }, m)
			tween(m.UIScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
			local k, begun, all = D.taleAt(me:GetAttribute("P_t_" .. mine.hero) or 0)
			local goal = D.Tales[mine.hero].chapters[k].goal
			local n = me:GetAttribute("P_n_" .. mine.hero) or 0
			local under = if mine.tide then D.Tides[mine.tide].name .. " unlocked" elseif begun and not all and goal.on ~= "play" then D.Folk[mine.hero].name .. "'s story: " .. goal.text .. ", " .. (if n >= goal.need then "done" else n .. " of " .. goal.need) else ""
			para(floor, under, UDim2.fromOffset(452, 640), UDim2.fromOffset(440, 46), 20, PALE)
		end
		focus((deed(floor, UDim2.fromOffset(1240, 600), UDim2.fromOffset(320, 84), "moon", "Wake up", if mine and mine.got and #mine.got > 0 then "Something came back with you" else "Back to the hall", function()
			if mine and mine.got and #mine.got > 0 then
				H.kept(mine.got)
			else
				H.closePanel()
			end
		end)))
	end
end
