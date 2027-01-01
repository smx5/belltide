-- Builds the test zone, workspace.Proving, from Shared.ZoneMap. Run TestGen.build() in Studio to see it; when the lists in
-- Shared.Data have grown since, the server builds it again by itself as it starts.
local RS = game:GetService("ReplicatedStorage")
local G = {}
local V3, CF, R, rgb, M = Vector3.new, CFrame.new, math.rad, Color3.fromRGB, Enum.Material
local STONE, PALE, DARK, WOOD, BOARD = rgb(122, 120, 122), rgb(158, 150, 136), rgb(64, 64, 76), rgb(96, 74, 56), rgb(46, 38, 36)
local GOLD, BONE, SEA, RED = rgb(226, 188, 112), rgb(240, 226, 196), rgb(120, 226, 216), rgb(176, 58, 54)
local TITLE = Font.new("rbxasset://fonts/families/GrenzeGotisch.json", Enum.FontWeight.Medium)
local BODY = Font.fromEnum(Enum.Font.Garamond)
local VERSION = "2"

function G.sign() -- what the zone was built from
	local D, Z = require(RS.Shared.Data), require(RS.Shared.ZoneMap)
	local t = { VERSION, #RS.Assets.Props:GetChildren(), #RS.Assets.Folk:GetChildren() }
	for _, w in Z.weapons do
		table.insert(t, w.id)
	end
	for _, e in Z.foes do
		table.insert(t, e.id)
	end
	return table.concat(t, ",") .. #D.Families
end

function G.build()
	local D, Z = require(RS.Shared.Data), require(RS.Shared.ZoneMap)
	local old = workspace:FindFirstChild("Proving")
	local top = Instance.new("Folder")
	top.Name = "Proving"
	top:SetAttribute("Sig", G.sign())
	local f = top -- where parts go now
	local function area(name)
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = top
	end
	local function t(x, y, z, yaw)
		return CF(D.Test + V3(x, y, z)) * CFrame.Angles(0, R(yaw or 0), 0)
	end
	local function p(sx, sy, sz, cf, col, mat, o)
		o = o or {}
		local q = Instance.new(if o.wedge then "WedgePart" else "Part")
		q.Anchored, q.CanTouch, q.TopSurface, q.BottomSurface = true, false, 0, 0
		q.Size, q.CFrame, q.Color, q.Material = V3(sx, sy, sz), cf, col, mat
		if o.disc then
			q.Shape = Enum.PartType.Cylinder
		end
		if o.ghost then
			q.CanCollide, q.CanQuery = false, false
		end
		q.Transparency, q.CastShadow, q.Name = o.t or 0, not (o.ghost or o.noshadow), o.name or "Part"
		q.Parent = f
		return q
	end
	local GHOST = { ghost = true }
	local layer = 0
	local function floor(x, z, w, d, col, mat) -- a thin covering. Each one lies a hair above the last, so they never flicker
		layer = layer % 9 + 1
		return p(w, 0.1, d, t(x, layer * 0.012, z), col, mat, { ghost = true, name = "Floor" })
	end
	local function disc(x, z, r, col, mat, y)
		return p(0.1, r * 2, r * 2, t(x, y or 0.13, z) * CFrame.Angles(0, 0, R(90)), col, mat, { ghost = true, disc = true, name = "Floor" })
	end
	local function words(q, face, lines, px)
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, px or 40, 0.15, 260
		local y, sum = 0, 0
		for _, l in lines do
			sum += l[2] or 1
		end
		for _, l in lines do
			local h = (l[2] or 1) / sum
			local a = Instance.new("TextLabel")
			a.BackgroundTransparency, a.TextScaled, a.Text, a.FontFace, a.TextColor3 = 1, true, l[1], if l[3] then BODY else TITLE, if l[3] then BONE else GOLD
			a.Position, a.Size = UDim2.fromScale(0.04, y + h * 0.08), UDim2.fromScale(0.92, h * 0.84)
			a.TextWrapped = true
			a.Parent = g
			y += h
		end
		g.Parent = q
		return g
	end
	-- a board that reads the same from both sides
	local function board(cf, w, h, lines, legs)
		local q = p(w, h, 0.5, cf, BOARD, M.WoodPlanks, { name = "Sign" })
		words(q, Enum.NormalId.Front, lines)
		words(q, Enum.NormalId.Back, lines)
		p(w + 0.5, 0.35, 0.8, cf * CF(0, h / 2 + 0.17, 0), WOOD, M.Wood)
		p(w + 0.5, 0.35, 0.8, cf * CF(0, -h / 2 - 0.17, 0), WOOD, M.Wood)
		if legs ~= false then
			local down = cf.Y - D.Test.Y + h / 2 + 0.6
			for k = -1, 1, 2 do
				p(0.7, down, 0.7, cf * CF(k * (w / 2 + 0.3), h / 2 + 0.6 - down / 2, 0), WOOD, M.Wood, { name = "Post" })
			end
		end
		return q
	end
	local function gate(x, z, yaw, name, about) -- over a path, high enough to walk under
		board(t(x, 13.5, z, yaw), 22, 6, { { name, 1.5 }, { about, 0.8, true } })
	end
	local function lamp(x, z)
		p(0.8, 9, 0.8, t(x, 4.5, z), DARK, M.Metal, { name = "Lamp" })
		local l = p(1.5, 1.8, 1.5, t(x, 9.6, z), rgb(255, 214, 150), M.Neon, GHOST)
		local g = Instance.new("PointLight")
		g.Range, g.Brightness, g.Color, g.Parent = 44, 0.8, rgb(255, 214, 170), l
	end
	local function plate(cf, w, col, text, name) -- something to step on
		p(w + 0.8, 0.24, w + 0.8, cf * CF(0, 0.12, 0), DARK, M.Metal, { noshadow = true, name = "Rim" })
		local a = p(w, 0.16, w, cf * CF(0, 0.3, 0), col, M.Slate, { noshadow = true, name = name or "Plate" })
		if text then
			local l = words(a, Enum.NormalId.Top, { { text, 1, true } }, 30):FindFirstChildOfClass("TextLabel")
			l.TextScaled, l.TextWrapped, l.TextSize, l.Rotation = false, false, 46, 90 -- one word across, read from in front
		end
		return a
	end

	------------------------------------------------------------------- the ground everything stands on
	area("Ground")
	local x0, x1, z0, z1 = math.min(Z.arms.x1 - 66, -300), 374, Z.north, 610
	local w, d, cx, cz = x1 - x0, z1 - z0, (x0 + x1) / 2, (z0 + z1) / 2
	p(2040, 2, 2040, t(cx, -44, cz), rgb(38, 88, 108), M.SmoothPlastic, { ghost = true, name = "Sea" })
	p(w, 40, d, t(cx, -20, cz), rgb(148, 160, 118), M.Grass, { name = "Ground" })
	for _, q in { { cx, z0, w, 4 }, { cx, z1, w, 4 }, { x0, cz, 4, d }, { x1, cz, 4, d } } do
		p(q[3], 7, q[4], t(q[1], 3.5, q[2]), STONE, M.Cobblestone, { name = "Rim" })
		p(q[3] + 1.4, 1, q[4] + 1.4, t(q[1], 7.4, q[2]), DARK, M.Slate, { name = "Rim" })
		p(math.max(2, q[3] - 2), 150, math.max(2, q[4] - 2), t(q[1], 75, q[2]), DARK, M.SmoothPlastic, { t = 1, noshadow = true, name = "Edge" })
	end
	local PATH = rgb(150, 142, 126)
	local function path(ax, az, bx, bz, wide)
		if ax == bx then
			floor(ax, (az + bz) / 2, wide or 12, math.abs(bz - az), PATH, M.Cobblestone)
		else
			floor((ax + bx) / 2, az, math.abs(bx - ax), wide or 12, PATH, M.Cobblestone)
		end
	end

	------------------------------------------------------------------- the open ring: whatever the debug menu calls stands here, and so do the lessons
	area("Ring")
	floor(0, -25, 178, 246, rgb(132, 118, 94), M.Sand)
	disc(0, -70, 62, rgb(96, 50, 48), M.Slate, 0.14)
	disc(0, -70, 60, rgb(140, 126, 102), M.Sand, 0.16)
	local C = D.Stations.Call.pos
	p(5, 7, 3, t(C.X, 3.5, C.Z - 4), rgb(84, 62, 120), M.Slate, { name = "Caller" })
	p(3.4, 4, 3.2, t(C.X, 4, C.Z - 4), rgb(190, 130, 255), M.Neon, GHOST)
	board(t(C.X, 10.5, C.Z - 6), 14, 4, { { "Call a foe", 1.3 }, { "Any enemy or boss, right here", 0.8, true } })

	-- the paths
	area("Paths")
	path(0, 104, 0, Z.ring.Z + Z.ringR - 2) -- north, through the open ring to the foes
	path(0, 190, 0, z1 - 8) -- south, to the models
	path(44, 146, 100, 146) -- east, to the course
	path(-86, -60, 0, -60) -- to the finds
	path(0, 250, 208, 250) -- to the empty floor
	path(214, 244, 214, 268)
	path(108, 146, 108, 190)
	path(108, 184, 128, 184)

	------------------------------------------------------------------- where you arrive
	area("Plaza")
	disc(0, 146, Z.plazaR + 5, DARK, M.Slate, 0.12)
	disc(0, 146, Z.plazaR + 3, rgb(142, 136, 128), M.Cobblestone, 0.15)
	disc(0, 146, 14, DARK, M.Slate, 0.17)
	disc(0, 146, 13, rgb(168, 158, 140), M.Marble, 0.19)
	for i = 0, 5 do
		local a = R(15 + i * 60)
		lamp(math.cos(a) * 50, 146 + math.sin(a) * 50)
	end
	board(t(0, 18, 94), 44, 9, { { "The Proving Ground", 1.6 }, { "Step on a pad to go there, or follow the paths", 0.8, true } })
	for _, q in Z.pads do
		local back = q.name:sub(1, 4) == "BACK"
		local at = t(q.at.X, 0, q.at.Z)
		p(0.5, 7.4, 7.4, at * CF(0, 0.1, 0) * CFrame.Angles(0, 0, R(90)), DARK, M.Slate, { disc = true, noshadow = true, name = "Pad" })
		p(0.12, 6.4, 6.4, at * CF(0, 0.36, 0) * CFrame.Angles(0, 0, R(90)), if back then GOLD else SEA, M.Neon, { disc = true, ghost = true, t = 0.15 })
		p(0.12, 5.2, 5.2, at * CF(0, 0.4, 0) * CFrame.Angles(0, 0, R(90)), DARK, M.Slate, { disc = true, ghost = true })
		local a = p(1, 1, 1, at * CF(0, 6.4, 0), DARK, M.Slate, { ghost = true, t = 1, name = "Label" })
		local b = Instance.new("BillboardGui")
		b.Size, b.MaxDistance, b.LightInfluence = UDim2.fromScale(if back then 13 else 8, 2.4), 110, 0
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency, l.TextScaled, l.FontFace = UDim2.fromScale(1, 1), 1, true, TITLE
		l.Text = if back then "Back to the plaza" elseif q.name == "VFX" then "Effects" else q.name:sub(1, 1) .. q.name:sub(2):lower()
		l.TextColor3, l.TextStrokeTransparency = if back then GOLD else BONE, 0.4
		l.Parent = b
		b.Parent = a
	end
	-- the way home
	local LV = D.Stations.Leave.pos
	for k = -1, 1, 2 do
		p(2, 12, 2, t(LV.X + 4.4 * k, 6, LV.Z + 3), STONE, M.Slate)
	end
	p(12.4, 2.2, 3, t(LV.X, 13, LV.Z + 3), DARK, M.Slate)
	p(6.8, 11.6, 0.4, t(LV.X, 5.9, LV.Z + 3), rgb(255, 214, 140), M.Neon, { ghost = true, t = 0.45 })
	board(t(LV.X, 16, LV.Z + 3), 14, 3, { { "Back to the hall" } }, false)

	------------------------------------------------------------------- weapons
	area("Weapons")
	local A = Z.arms
	floor((A.x + A.x1) / 2, 146, A.x - A.x1 + 34, 184, rgb(120, 96, 74), M.WoodPlanks)
	path(-44, 146, A.x1 - 30, 146)
	gate(-88, 146, 90, "Weapons", "Step on a plate and it is in your hands")
	for _, q in Z.families do
		board(t(q.at.X, 11, q.at.Z), 15, 3.4, { { q.name } })
	end
	for _, q in Z.weapons do
		local a = plate(t(q.at.X, 0, q.at.Z), 6, rgb(142, 126, 100), nil, "Take")
		a:SetAttribute("Weapon", q.id)
		board(t(q.at.X, 2.3, q.at.Z + q.side * 5), 9, 2.8, { { D.Weapons[q.id].names[1], 1.25 }, { D.FamName[q.fam] .. (if q.id == q.fam then ", the plain one" else ""), 0.75, true } })
	end
	for _, q in Z.straw do
		disc(q.at.X, q.at.Z, 4, rgb(150, 126, 82), M.Sand, 0.15)
	end
	local RG = Z.range
	floor(RG.X, RG.Z - 58, 30, 150, rgb(132, 118, 94), M.Sand)
	board(t(RG.X, 7, RG.Z + 8), 16, 4, { { "The range", 1.3 }, { "Shoot north: 40, 80 and 120 studs", 0.8, true } })
	for _, k in { 40, 80, 120 } do
		p(28, 0.1, 0.6, t(RG.X, 0.17, RG.Z - k), BONE, M.Marble, GHOST)
		board(t(RG.X - 12, 2, RG.Z - k), 4, 2, { { tostring(k) } })
	end

	------------------------------------------------------------------- the course: one thing after another
	area("Movement")
	floor(230, 146, 264, 28, rgb(108, 100, 88), M.Slate)
	floor(200, 146, 200, 14, rgb(168, 146, 106), M.Sand)
	gate(88, 146, 90, "Movement", "Sprint, jump, climb, fly. Follow the lane")
	for i = 0, 10 do
		p(0.6, 0.1, 14, t(100 + i * 20, 0.17, 146), BONE, M.Marble, GHOST)
		if i > 0 then
			board(t(100 + i * 20, 1.8, 137.4), 4.4, 2, { { tostring(i * 20) } })
		end
	end
	board(t(112, 8, 135), 15, 4, { { "1. Sprint", 1.3 }, { "Two hundred studs, marked every twenty", 0.8, true } })
	-- gaps, going north
	board(t(344, 8, 146, 90), 15, 4, { { "2. Jump", 1.3 }, { "Gaps of 8, 12, 16 and 20 studs", 0.8, true } })
	p(12, 3, 10, t(330, 1.5, 137), STONE, M.Brick)
	local z = 132
	for _, g in { 0, 8, 12, 16, 20 } do
		z -= g
		p(12, 6, 10, t(330, 3, z - 5), PALE, M.Brick)
		p(12.4, 0.4, 10.4, t(330, 5.95, z - 5), DARK, M.Slate, { name = "Lip" })
		if g > 0 then
			board(t(338.6, 7.4, z + g / 2, 90), 5, 2.4, { { tostring(g) } })
		end
		z -= 10
	end
	-- steps, up and over, going west
	path(330, 28, 330, -6)
	path(330, 0, 126, 0)
	board(t(312, 8, 10), 13, 4, { { "3. Steps", 1.3 }, { "Your feet should find each one", 0.8, true } })
	for i, h in { 1.6, 3.2, 4.8, 6.4, 8, 6.4, 4.8, 3.2, 1.6 } do
		p(7, h, 12, t(308 - i * 7, h / 2, 0), if i % 2 == 0 then PALE else STONE, M.Brick)
	end
	-- ramps, climbed from the south
	board(t(232, 8, 10), 13, 4, { { "4. Ramps", 1.3 }, { "Twenty to fifty degrees", 0.8, true } })
	for i, a in { 20, 30, 40, 50 } do
		local rise, run = 34 * math.sin(R(a)), 34 * math.cos(R(a))
		local x = 238 - i * 20
		p(12, rise, run, t(x, rise / 2, -9 - run / 2, 180), rgb(150, 134, 110), M.Limestone, { wedge = true, name = "Ramp" })
		p(12, rise, 9, t(x, rise / 2, -9 - run - 4.5), STONE, M.Brick)
		board(t(x + 8.4, 2, -8), 4, 2.4, { { a .. "°" } })
	end
	-- the dodge lane, going east
	path(126, 6, 126, -74)
	floor(186, -66, 116, 16, rgb(168, 146, 106), M.Sand)
	board(t(150, 8, -78), 16, 4, { { "5. Dodge", 1.3 }, { "Roll from stripe to stripe, left and right of the posts", 0.8, true } })
	for i = 0, 8 do
		p(0.6, 0.1, 16, t(132 + i * 13, 0.17, -66), BONE, M.Marble, GHOST)
		if i > 0 and i < 8 then
			p(1.2, 7, 1.2, t(138.5 + i * 13, 3.5, -66 + (if i % 2 == 0 then 3.6 else -3.6)), WOOD, M.Wood, { name = "Post" })
		end
	end
	-- walls
	floor(300, -52, 116, 46, rgb(108, 100, 88), M.Slate)
	board(t(252, 9, -36), 19, 5, { { "6. Catch and climb", 1.3 }, { "The first two: jump and catch the edge. The tall two: only beside their gravestone", 0.9, true } })
	for i, h in { 7, 14, 26, 44 } do
		local x = 246 + i * 20
		p(12, h, 16, t(x, h / 2, -74), rgb(136, 130, 128), M.Rock, { name = "Cliff" })
		p(12.6, 0.8, 16.6, t(x, h - 0.35, -74), DARK, M.Slate, { name = "Lip" })
		board(t(x + 8, 1.8, -58), 3.4, 2, { { tostring(h) } })
	end
	-- the big cliff: a gravestone on its south face, a wind lift to the west, a drop to the east
	p(60, 46, 30, t(270, 23, -140), rgb(126, 120, 120), M.Rock, { name = "Cliff" })
	p(60.6, 0.8, 30.6, t(270, 45.7, -140), rgb(148, 160, 118), M.Grass, { name = "Lip" })
	floor(270, -108, 60, 34, rgb(108, 100, 88), M.Slate)
	local grave = workspace:FindFirstChild("World") and workspace.World:FindFirstChild("Graves")
	grave = grave and grave:FindFirstChildWhichIsA("Model")
	if grave then
		for _, at in { { 262, -121.6 }, { 302, -62.6 }, { 322, -62.6 } } do -- the cliff, and the two tall walls
			local g = grave:Clone()
			local slab = g:FindFirstChild("Slab")
			local rel = slab.CFrame:ToObjectSpace(g:GetPivot())
			g:PivotTo(t(at[1], 3.24, at[2], 180) * rel)
			g.Parent = f
		end
	end
	board(t(247, 8, -112), 16, 4, { { "7. Gravestone", 1.3 }, { "Climb the cliff beside the stone and never tire", 0.8, true } })
	local up = p(1, 13, 13, t(228, 0.2, -140) * CFrame.Angles(0, 0, math.pi / 2), rgb(120, 236, 220), M.Neon, { ghost = true, t = 0.55, disc = true, name = "Updraft" })
	up:SetAttribute("Power", math.sqrt(2 * 196.2 * 64))
	up:SetAttribute("Push", V3(34, 0, 0))
	up:AddTag("Updraft")
	board(t(226, 8, -126), 15, 4, { { "8. Wind lift", 1.3 }, { "Step in and it throws you up", 0.8, true } })
	disc(322, -140, 13, rgb(176, 150, 104), M.Sand, 0.14)
	board(t(322, 8, -120), 15, 4, { { "9. The drop", 1.3 }, { "Forty-six studs down. It is safe", 0.8, true } })
	-- the stamina corner
	local S = Z.stamina
	floor(S.X, S.Z, 70, 40, rgb(140, 120, 88), M.Sand)
	board(t(S.X - 14, 8.5, S.Z + 19), 30, 8, { { "Stamina", 1.2 }, { "Swings, rolls and blocks spend the green bar. Stop, and it comes back.", 0.9, true }, { "Empty it and you are out of breath: no blows and no rolls until a third is back.", 0.9, true } })
	board(t(S.X + 20, 6, S.Z + 19), 16, 3.4, { { "A slow, gentle guard to practise on", 1, true } })

	------------------------------------------------------------------- foes
	area("Foes")
	local function row(q, b, col, name, about)
		local n = 0
		for _, e in Z.foes do
			if e.group == q then
				n = math.max(n, math.abs(e.cf.X) + e.wide / 2)
			end
		end
		floor(0, (b.from + b.to) / 2 + 2, n * 2 + 8, b.from - b.to - 6, col, M.Sand)
		path(0, b.from + 6, 0, b.to - 6)
		gate(0, b.from - 1, 0, name, about)
	end
	row("common", Z.common, rgb(130, 116, 92), "Foes", "They sleep until you step on Fight")
	row("captain", Z.captains, rgb(122, 104, 90), "Captains", "The ones who lead")
	disc(Z.ring.X, Z.ring.Z, Z.ringR + 2, rgb(104, 52, 50), M.Slate, 0.14)
	disc(Z.ring.X, Z.ring.Z, Z.ringR, rgb(118, 112, 106), M.Cobblestone, 0.16)
	disc(Z.ring.X, Z.ring.Z, 16, DARK, M.Slate, 0.18)
	gate(0, Z.ring.Z + Z.ringR + 5, 0, "Bosses", "Choose one. It comes to the middle of the ring")
	local bays = table.clone(Z.foes)
	table.insert(bays, Z.spar)
	for i, e in bays do
		local def = D.Enemies[e.id]
		local boss = e.group == "boss"
		local at, flat = CF(D.Test) * e.cf, e.cf.Position
		disc(flat.X, flat.Z, e.r + 0.6, DARK, M.Slate, 0.17)
		disc(flat.X, flat.Z, e.r, if boss then rgb(122, 84, 78) elseif e.group == "captain" then rgb(142, 118, 84) else rgb(140, 134, 124), M.Slate, 0.19)
		if e.group ~= "spar" then
			board(at * CF(0, 6.4 * def.scale + 4, e.r + 3), if boss then 26 else 17, if boss then 5 else 3.8, { { def.name, 1.4 }, { if boss then "Boss" elseif e.group == "captain" then "Captain" else "Common", 0.7, true } })
		end
		local a = plate(CF(D.Test) * e.fight * CFrame.Angles(0, math.pi, 0), 5, RED, "FIGHT", "Fight")
		local b = plate(CF(D.Test) * e.rest * CFrame.Angles(0, math.pi, 0), 5, rgb(74, 100, 122), "RESET", "Reset")
		a:SetAttribute("Bay", i)
		b:SetAttribute("Bay", i)
	end
	for _, q in { { -60, -208 }, { 60, -208 }, { -70, -290 }, { 70, -290 }, { -60, Z.ring.Z + 56 }, { 60, Z.ring.Z + 56 }, { -46, Z.ring.Z - 70 }, { 46, Z.ring.Z - 70 }, { 110, 110 }, { -100, 110 }, { 206, 210 }, { 300, 170 }, { 350, 60 }, { 236, 30 }, { 140, -40 }, { 236, -92 }, { 350, -90 }, { -245, 156 }, { -106, 184 } } do
		lamp(q[1], q[2])
	end

	------------------------------------------------------------------- everything the game is dressed with
	area("Models")
	gate(0, 226, 0, "Models", "People, props and buildings, small to large")
	local list = {}
	for _, m in RS.Assets.Props:GetChildren() do
		local c = m:Clone()
		if c:IsA("BasePart") then -- the loose rocks and plants are kept tiny
			local big = math.max(c.Size.X, c.Size.Y, c.Size.Z)
			c.Size *= if big < 2 then 8 / big else 1
			local h = Instance.new("Model")
			h.Name = c.Name
			c.Parent, h.PrimaryPart = h, c
			c = h
		end
		for _, b in c:GetDescendants() do
			if b:IsA("BasePart") then
				b.Anchored = true
			end
		end
		local _, size = c:GetBoundingBox()
		table.insert(list, { m = c, size = size, name = m.Name })
	end
	table.sort(list, function(a, b)
		local i, j = a.size.X * a.size.Z, b.size.X * b.size.Z
		return if i == j then a.name < b.name else i < j
	end)
	local zz, i = Z.models.z + 26, 1
	while i <= #list do
		local sides, deep, from = { 9, 9 }, 0, i
		while i <= #list do -- both sides of the path fill up evenly
			local q = list[i]
			local wide = math.max(q.size.X, 11) + 7
			local k = if sides[1] <= sides[2] then 1 else 2
			if sides[k] + wide > Z.models.half and sides[k] > 9 then
				break
			end
			q.x = (sides[k] + wide / 2) * (if k == 1 then -1 else 1)
			sides[k] += wide
			deep = math.max(deep, q.size.Z)
			i += 1
		end
		for j = from, i - 1 do
			local q = list[j]
			local rel = q.m:GetBoundingBox():ToObjectSpace(q.m:GetPivot())
			q.m:PivotTo(t(q.x, q.size.Y / 2 - 0.05, zz + 4 + q.size.Z / 2) * rel)
			q.m.Parent = f
			local name = q.name:gsub("(%l)(%u)", "%1 %2")
			board(t(q.x, 2.4, zz), 10, 2.4, { { name } })
		end
		zz += deep + 22
	end
	top:SetAttribute("ModelsEnd", zz)
	for _, q in Z.folk do
		disc(q.cf.X, q.cf.Z, 3.4, DARK, M.Slate, 0.17)
		board(CF(D.Test) * q.cf * CF(0, 10, 4), 10, 3, { { q.name, 1.3 }, { q.about, 0.8, true } })
	end

	------------------------------------------------------------------- the empty floor, kept for the effects to come
	area("Effects")
	floor(Z.vfx.X, Z.vfx.Z, 142, 112, DARK, M.Slate)
	floor(Z.vfx.X, Z.vfx.Z, 134, 104, rgb(104, 104, 112), M.Slate)
	gate(196, 250, 90, "Effects", "Empty for now. The effects will be shown here")

	------------------------------------------------------------------- how each oath moves
	area("Moves")
	local Mv, W = require(RS.Shared.Moves), Z.moves
	floor(W.at.X, W.at.Z, 196, 220, rgb(112, 108, 104), M.Slate)
	board(t(272, 13, 401), 40, 7, { { "How they move", 1.4 }, { "Step on a plate to choose a movement. Every row shows it at once", 0.8, true } })
	for _, k in W.kinds do
		plate(t(k.at.X, 0, k.at.Z, 180), 5.4, rgb(126, 116, 92), nil, "Kind")
		board(t(k.at.X, 2.2, k.at.Z + 5, 0), 12, 2.6, { { k.name } }, false)
	end
	for _, r in W.rows do
		local far = W.x.first - (W.frames - 1) * W.x.apart
		floor((W.x.now + far) / 2, r.z, W.x.now - far + 14, 11, rgb(150, 142, 126), M.Marble)
		disc(W.x.now, r.z, 5, DARK, M.Slate, 0.15)
		disc(W.x.new, r.z, 5, rgb(150, 120, 70), M.Slate, 0.15)
		board(t(W.x.now, 11, r.z + 7), 13, 2.6, { { "Today" } })
		board(t(W.x.new, 11, r.z + 7), 13, 2.6, { { "New" } })
		for i = 1, W.frames do
			local x = W.x.first - (i - 1) * W.x.apart
			p(9, 0.1, 0.4, t(x, 0.2, r.z - 4.6), GOLD, M.Metal, GHOST)
			local q = board(t(x, 1.3, r.z - 5.4), 4.6, 1.6, { { tostring(i) } }, false)
			q.CanCollide = false
		end
		local say = Mv.Words[r.id]
		board(t((W.x.first + far) / 2, 13.5, r.z + 8), 62, 6.5, { { D.Heroes[r.id].title .. "   " .. say[1], 1.2 }, { say[2], 0.9, true } })
		plate(t(r.try.X, 0, r.try.Z, 180), 5.4, D.Heroes[r.id].color, nil, "Try")
		board(t(r.try.X - 9, 2, r.try.Z), 11, 2.8, { { "Try it yourself", 1, true } }, false)
	end
	plate(t(W.rest.X, 0, W.rest.Z, 180), 5.4, DARK, nil, "Rest")
	board(t(W.rest.X + 8, 2, W.rest.Z), 9, 2.8, { { "Back to today's", 1, true } }, false)

	------------------------------------------------------------------- things found in the field
	area("Finds")
	local N = Z.finds
	floor(N.X, N.Z, 148, 108, rgb(118, 110, 90), M.Ground)
	gate(-90, -60, 90, "Finds", "Chests, a shrine, a font, a trader and five fires")
	local function find(parent, size, cf, kind, name, info, tags)
		local c = p(size.X, size.Y, size.Z, cf, DARK, M.SmoothPlastic, { t = 1, noshadow = true })
		c.CanCollide, c.CanQuery = kind == "chest", kind == "chest"
		c.Name = if kind == "chest" then "Chest" elseif kind == "shrine" then "Shrine" else kind
		c:SetAttribute("Kind", kind)
		c:SetAttribute("Label", name)
		c:SetAttribute("Info", info or "")
		for _, g in tags do
			c:AddTag(g)
		end
		c.Parent = parent
		return c
	end
	local function prop(name, cf)
		local m = RS.Assets.Props[name]:Clone()
		m:PivotTo(cf)
		m.Parent = f
		return m
	end
	for k = 0, 2 do
		local m = prop("Coffer", t(N.X - 50 + k * 13, 0, N.Z - 40, 180))
		local c = find(m, V3(5, 4, 3.6), m:GetPivot() * CF(0, 2, 0), "chest", "Open chest", "", { "Chest", "Interact" })
		m.PrimaryPart = c
		c:SetAttribute("Tier", k + 1)
	end
	local sh = prop("Shrine", t(N.X + 4, 0, N.Z - 40, 180))
	sh.PrimaryPart = find(sh, V3(6, 6, 4), sh:GetPivot() * CF(0, 5, 0), "shrine", "Ring the shrine bell", "", { "Shrine", "Interact" })
	p(2, 7, 7, t(N.X + 26, 1, N.Z - 40) * CFrame.Angles(0, 0, R(90)), DARK, M.Slate, { disc = true })
	p(0.2, 6, 6, t(N.X + 26, 2.1, N.Z - 40) * CFrame.Angles(0, 0, R(90)), rgb(110, 236, 224), M.Neon, { disc = true, ghost = true })
	find(f, V3(5, 6, 5), t(N.X + 26, 3, N.Z - 40), "font", "Drink from the font", "One more flask for this run", { "Font", "Interact" })
	board(t(N.X - 26, 9, N.Z + 42), 22, 4, { { "Which fire?", 1.3 }, { "Press E, and it burns that way everywhere", 0.8, true } })
	for k, q in { { "A", "Painted flame" }, { "B", "Living fire" }, { "C", "Classic Roblox" }, { "D", "Rolling blaze" }, { "E", "Ghost fire" } } do
		local x, zf = N.X - 68 + k * 14, N.Z + 34
		p(4.6, 1, 4.6, t(x, 0.5, zf), DARK, M.Slate, { name = "Plinth" })
		p(1.6, 2.4, 1.6, t(x, 2.2, zf), STONE, M.Slate)
		p(4, 0.9, 4, t(x, 3.8, zf, 45), rgb(52, 48, 56), M.Metal)
		p(3, 0.2, 3, t(x, 4.3, zf, 45), rgb(180, 84, 40), M.CrackedLava, GHOST)
		local fire = p(1, 0.2, 1, t(x, 4.4, zf), GOLD, M.SmoothPlastic, { t = 1, ghost = true, name = "Flame" })
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Parent = 22, 1.8, rgb(255, 196, 142), fire
		fire:SetAttribute("Size", 3.4)
		fire:SetAttribute("Style", q[1])
		fire:AddTag("Fire")
		board(t(x, 1.5, zf - 3.4), 9, 1.8, { { q[1] .. ". " .. q[2] } }, false)
		local c = find(f, V3(6, 6, 6), t(x, 3, zf - 2), "fire", q[1] .. ". " .. q[2], "Burn this one everywhere", { "Interact" })
		c:SetAttribute("Style", q[1])
	end
	for k = 0, 7 do
		p(2.8, 2.8, 2.8, t(N.X + 42 + (k % 4) * 3.4, 1.4 + (k // 4) * 2.8, N.Z + 34), rgb(116, 88, 64), M.WoodPlanks, { name = "Crate" }):AddTag("Smash")
	end
	if old then
		old:Destroy()
	end
	top.Parent = workspace
	return #top:GetDescendants()
end
return G
