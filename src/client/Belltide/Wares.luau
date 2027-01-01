-- Shops with pictures. Every item is shown as a small still in a grid and as a large turning model beside it, before a single mark is spent.
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Assets = RS:WaitForChild("Assets")
local rgb, V3, CF, ANG = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local MAT = Enum.Material
local W = {}

------------------------------------------------------------------- the pictures
local function part(m, size, cf, col, shape, mat, tr)
	local p = Instance.new("Part")
	p.Anchored, p.Size, p.CFrame, p.Color, p.Material, p.Transparency = true, size, cf, col, mat or MAT.SmoothPlastic, tr or 0
	p.Shape = shape or Enum.PartType.Block
	p.Parent = m
	return p
end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local UP = ANG(0, 0, math.pi / 2)
local GOLD, CORK = rgb(232, 186, 92), rgb(150, 108, 70)
local function disc(m, r, h, cf, col, mat, tr)
	return part(m, V3(h, r * 2, r * 2), cf * UP, col, CYL, mat, tr)
end
local function coin(m, cf)
	disc(m, 0.62, 0.16, cf, GOLD)
	disc(m, 0.42, 0.2, cf, rgb(196, 140, 58))
end
local function weapon(m, kind, cf)
	local w = Assets.Weapons[kind]:Clone()
	w.Anchored = true
	for _, p in w:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = false
		end
	end
	local box = Instance.new("Model")
	w.Parent = box
	box.PrimaryPart = w
	box:PivotTo(cf)
	box.Parent = m
	return box
end
local function hero(m, id, dye, D, cf)
	local h = Assets.Heroes[id]:Clone()
	h.HumanoidRootPart.Anchored = true
	if dye then
		D.dye(h, id, dye)
	end
	h:PivotTo((cf or CF()) * ANG(0, math.pi, 0))
	h.Parent = m
	return h
end
local function flask(m, liquid)
	part(m, V3(2.2, 2.2, 2.2), CF(0, 0, 0), liquid, BALL, MAT.SmoothPlastic)
	part(m, V3(2.5, 2.5, 2.5), CF(0, 0, 0), rgb(210, 236, 240), BALL, MAT.Glass, 0.72)
	disc(m, 0.46, 1.3, CF(0, 1.6, 0), rgb(190, 220, 226), MAT.Glass, 0.45)
	disc(m, 0.62, 0.22, CF(0, 1.25, 0), GOLD)
	disc(m, 0.62, 0.22, CF(0, 2.2, 0), GOLD)
	disc(m, 0.44, 0.6, CF(0, 2.5, 0), CORK)
	disc(m, 0.8, 0.3, CF(0, -1.2, 0), rgb(120, 92, 56))
	for i = 0, 3 do
		part(m, V3(0.14, 2, 0.14), ANG(0, i * math.pi / 2 + 0.4, 0) * CF(0, 0, 1.2) * ANG(0.05, 0, 0), GOLD)
	end
end
local function bell(m, col, dark)
	for i = 0, 27 do -- turned like a real bell: flared lip, straight waist, round shoulder
		local f = i / 27
		local r = 0.94 + 0.66 * (1 - f) ^ 4 - 0.5 * f ^ 7
		disc(m, r, 0.11, CF(0, -1.3 + f * 2.6, 0), if i < 2 or i == 9 or i == 21 then dark else col)
	end
	part(m, V3(0.7, 0.7, 0.7), CF(0, -1.55, 0), dark, BALL)
	for _, x in { -0.28, 0.28 } do
		part(m, V3(0.18, 0.7, 0.24), CF(x, 1.6, 0), dark)
	end
	part(m, V3(0.74, 0.2, 0.24), CF(0, 1.95, 0), dark)
end
local function chest(m, cf)
	local c = Assets.Props.Coffer:Clone()
	c:ScaleTo(c:GetScale() * 3.6 / c:GetExtentsSize().X)
	c:PivotTo(cf or CF())
	c.Parent = m
end
local P = {}
function P.trail(m, it, me)
	local kind = "Sword"
	weapon(m, kind, ANG(0, 0, math.rad(-52)))
	for i = 1, 22 do -- the cut hangs in the air behind the blade: thick at the edge, thin at the tail
		local f = i / 22
		local a = math.rad(38 + f * 118)
		local w = 1.7 * (1 - f) ^ 0.7 + 0.1
		local r = 5 - w / 2
		part(m, V3(w, 0.62, 0.05), CF(math.cos(a) * r, math.sin(a) * r, -0.3) * ANG(0, 0, a), it.color, nil, MAT.Neon, 0.05 + f * 0.55)
		part(m, V3(0.12, 0.62, 0.07), CF(math.cos(a) * 4.95, math.sin(a) * 4.95, -0.3) * ANG(0, 0, a), it.color:Lerp(rgb(255, 255, 255), 0.65), nil, MAT.Neon, f * 0.6)
	end
end
function P.aura(m, it, me, D)
	hero(m, me:GetAttribute("Hero") or "Blade", me:GetAttribute("P_dye"), D)
	local rng, bits = Random.new(5), {}
	local soft = it.tex == "smoke"
	for i = 1, if soft then 46 else 34 do
		local s = if soft then rng:NextNumber(0.14, 0.34) else rng:NextNumber(0.1, 0.26)
		local p = part(m, V3(s, s, s), CF(), it.color, nil, if soft then MAT.SmoothPlastic else MAT.Neon, if soft then 0.35 else 0)
		if soft then
			p.Size = V3(s, s * 0.25, s * rng:NextNumber(0.5, 1.2))
		end
		p.Name = "Mote"
		bits[i] = { p, rng:NextNumber(0, 6.28), rng:NextNumber(1.5, 2.5), rng:NextNumber(), rng:NextNumber(0.12, 0.3) }
	end
	local function live(t)
		for _, b in bits do
			local y = (b[4] + t * b[5]) % 1
			b[1].CFrame = CF(math.cos(b[2] + t * 0.5) * b[3], y * (if soft then 4.6 else 7) - 3.2, math.sin(b[2] + t * 0.5) * b[3]) * ANG(0.7, t + b[2], 0.7)
			b[1].Transparency = math.max(if soft then 0.35 else 0, y * 1.4 - 0.4)
		end
	end
	live(0)
	return live
end
function P.dye(m, it, me, D)
	hero(m, me:GetAttribute("Hero") or "Blade", it.id, D)
end
function P.purse(m)
	part(m, V3(2.8, 2.4, 2.4), CF(0, -0.3, 0), rgb(122, 78, 54), BALL)
	part(m, V3(2.3, 2.3, 2.3), CF(0.5, -0.45, 0.1), rgb(136, 88, 60), BALL)
	disc(m, 0.6, 0.5, CF(0.1, 0.95, 0), rgb(122, 78, 54))
	disc(m, 0.7, 0.2, CF(0.1, 0.82, 0), GOLD)
	disc(m, 0.95, 0.3, CF(0.1, 1.3, 0), rgb(146, 98, 68))
	for i, c in { CF(-1.5, -1.45, 0.9), CF(-1.1, -1.28, 1.1) * ANG(0.2, 0, 0.2), CF(1.7, -1.45, 0.9), CF(0.4, -1.2, 1.5) * ANG(1.2, 0, 0.1) } do
		coin(m, c)
	end
end
function P.dice(m)
	for k, c in { CF(-1.3, 0, -0.3) * ANG(0, 0.5, 0), CF(1.1, 0, 0.7) * ANG(0, -0.25, 0) } do
		part(m, V3(1.5, 1.5, 1.5), c, rgb(236, 226, 204))
		local dots = { { V3(0, 0, 1), { { 0, 0 }, { 0.4, 0.4 }, { -0.4, -0.4 } } }, { V3(1, 0, 0), { { 0.4, 0.4 }, { -0.4, -0.4 }, { 0.4, -0.4 }, { -0.4, 0.4 }, { 0, 0 } } }, { V3(0, 1, 0), { { 0.35, 0.35 }, { -0.35, -0.35 } } }, { V3(0, 0, -1), { { 0.4, 0 }, { -0.4, 0 } } }, { V3(-1, 0, 0), { { 0, 0 } } } }
		for _, f in dots do
			local face = c * CFrame.lookAt(Vector3.zero, f[1], if f[1].Y ~= 0 then V3(0, 0, 1) else V3(0, 1, 0))
			for _, d in f[2] do
				part(m, V3(0.28, 0.28, 0.28), face * CF(d[1], d[2], -0.66), rgb(46, 34, 48), BALL)
			end
		end
	end
end
function P.flask(m)
	flask(m, rgb(255, 168, 60))
end
function P.salve(m)
	disc(m, 1.35, 1.6, CF(0, -0.3, 0), rgb(92, 122, 104))
	disc(m, 1.42, 0.2, CF(0, 0.35, 0), GOLD)
	disc(m, 1.42, 0.2, CF(0, -0.95, 0), GOLD)
	disc(m, 1.18, 0.5, CF(0, 0.68, 0), rgb(222, 206, 172))
	disc(m, 1.3, 0.12, CF(0, 0.52, 0), rgb(146, 60, 56))
	part(m, V3(0.9, 0.24, 0.06), CF(0, -0.3, 1.36), rgb(238, 226, 196))
	part(m, V3(0.24, 0.9, 0.06), CF(0, -0.3, 1.36), rgb(238, 226, 196))
end
function P.knell(m)
	bell(m, rgb(178, 132, 70), rgb(116, 80, 44))
end
function P.stone(m)
	part(m, V3(4, 0.7, 1.5), CF(0, -1.1, 0), rgb(132, 142, 158), nil, MAT.Slate)
	part(m, V3(4.4, 0.4, 1.9), CF(0, -1.6, 0), rgb(104, 72, 48), nil, MAT.WoodPlanks)
	weapon(m, "Sword", CF(-1.5, -0.2, 0) * ANG(0, 0, math.rad(-68)))
	for i = 1, 5 do
		part(m, V3(0.12, 0.5, 0.12), CF(0.4, -0.4, 0.4) * ANG(0, 0, i * 0.5 - 1.5) * CF(0, 0.7, 0), rgb(255, 214, 130), nil, MAT.Neon)
	end
end
function P.casket(m)
	chest(m)
end
function P.relic(m)
	part(m, V3(1.7, 1.7, 1.7), ANG(math.rad(45), 0, math.rad(35)), rgb(150, 96, 236), nil, MAT.Neon, 0.1)
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		part(m, V3(0.98, 0.26, 0.3), CF(math.cos(a) * 1.75, math.sin(a) * 1.75, 0) * ANG(0, 0, a + math.pi / 2), GOLD)
	end
	for i = 0, 3 do
		part(m, V3(0.42, 0.42, 0.42), ANG(0, 0, i * math.pi / 2) * CF(0, 2.1, 0) * ANG(0, 0, math.pi / 4), rgb(250, 222, 150))
	end
end
function P.blade(m)
	-- a long bundle in sackcloth, tied with cord: only the hilt shows
	local tilt = ANG(0, 0, math.rad(-38))
	weapon(m, "Sword", tilt * CF(0, -2.2, 0))
	for i = 0, 9 do
		local r = 0.62 + 0.14 * math.sin(i * 1.7) + (if i == 9 then -0.24 else 0)
		part(m, V3(r * 2.2, 0.56, r * 1.5), tilt * CF(0, -0.7 + i * 0.5, 0) * ANG(0.05 * (i % 3 - 1), i * 0.35, 0.07 * (i % 2)), if i % 2 == 0 then rgb(166, 144, 112) else rgb(148, 126, 98))
	end
	for _, y in { -0.4, 1.3, 3 } do
		part(m, V3(1.62, 0.16, 1.3), tilt * CF(0, y, 0) * ANG(0, 0.2, 0.12), rgb(124, 50, 48))
	end
end
function P.marks300(m)
	local rng = Random.new(2)
	for i = 1, 15 do
		local r = if i < 9 then 1.3 else 0.6
		local a = i * 2.4
		coin(m, CF(math.cos(a) * r, (i // 5) * 0.24 - 0.6, math.sin(a) * r) * ANG(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.2, 0.2)))
	end
	coin(m, CF(0.2, 0.75, 0.3) * ANG(1.3, 0.3, 0))
end
function P.marks1000(m)
	chest(m)
	for i = 1, 12 do
		coin(m, CF((i - 6.5) * 0.42, 0.1 + (i % 3) * 0.2, 1.7 + (i % 2) * 0.6) * ANG(0.2, 0, (i % 3 - 1) * 0.2))
	end
end
function P.supporter(m)
	bell(m, GOLD, rgb(176, 112, 40))
	for i = 0, 11 do
		part(m, V3(0.16, 0.9, 0.1), ANG(0, 0, i * math.pi / 6) * CF(0, 2.7, -0.4), rgb(255, 224, 150), nil, MAT.Neon)
	end
end
function P.wardrobe(m, _, me, D)
	local id = me:GetAttribute("Hero") or "Blade"
	hero(m, id, "blood", D, CF(-2, 0, 0) * ANG(0, 0.25, 0))
	hero(m, id, "gild", D, CF(2, 0, 0) * ANG(0, -0.25, 0))
end
function P.skins(m, _, me, D)
	for i, id in { "Blade", "Bastion", "Oracle", "Ranger" } do
		hero(m, id, nil, D, CF((i - 2.5) * 3.4, 0, if i == 2 or i == 3 then 1 else 0))
	end
	for _, p in m:GetDescendants() do -- not made yet, so only their shapes are shown
		if p:IsA("BasePart") then
			p.Color, p.Material = rgb(38, 74, 84), MAT.SmoothPlastic
			if p:IsA("MeshPart") then
				p.TextureID = ""
			end
		elseif p:IsA("Decal") or p:IsA("SurfaceAppearance") then
			p:Destroy()
		end
	end
end
W.pictures = P

local BACK = rgb(38, 34, 52)
local function view(k, parent, pos, size, it, big)
	local vp = k.new("ViewportFrame", { Position = pos, Size = size, BackgroundColor3 = BACK, BorderSizePixel = 0, Ambient = rgb(150, 146, 170), LightColor = rgb(255, 238, 214), LightDirection = V3(-0.7, -1, -1.3) }, parent)
	k.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(170, 160, 190)) }, vp)
	local world = k.new("WorldModel", {}, vp)
	local m = Instance.new("Model")
	local live = (P[it.pic] or P.relic)(m, it, k.me, k.D)
	m.Parent = world
	-- frame it by its true bounds, without the drifting motes
	local lo, hi = V3(1, 1, 1) * 1e5, V3(1, 1, 1) * -1e5
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "Mote" and p.Transparency < 0.95 then
			local c, s = p.Position, p.ExtentsSize / 2
			lo, hi = lo:Min(c - s), hi:Max(c + s)
		end
	end
	local mid, sz = (lo + hi) / 2, hi - lo
	local room = size.X.Offset / size.Y.Offset
	local reach = math.max(sz.Y, math.max(sz.X, if big then sz.Z * 0.9 else 0) / room) / 2 * 1.12
	local far = reach / math.tan(math.rad(14)) + sz.Z / 2
	local cam = k.new("Camera", { FieldOfView = 28 }, vp)
	local function look(yaw)
		cam.CFrame = CF(mid) * ANG(0, yaw, 0) * ANG(math.rad(-9), 0, 0) * CF(0, 0, far)
	end
	look(math.rad(18))
	vp.CurrentCamera = cam
	return vp, look, live
end

------------------------------------------------------------------- the shop
local function tier(cost)
	if not cost or cost == 0 then
		return "Plain", rgb(150, 144, 134)
	elseif cost < 120 then
		return "Common", rgb(176, 190, 200)
	elseif cost < 200 then
		return "Fine", rgb(112, 200, 150)
	elseif cost < 300 then
		return "Rare", rgb(120, 160, 255)
	end
	return "Grand", rgb(255, 196, 92)
end
-- tabs = { { name, items() } }   item = { id, name, desc, cost, pic, color, coin, state() -> { label, color, sign, verb, can }, cb }
function W.open(k, title, sub, tabs, at, purse)
	local text, frame, stroke, C = k.text, k.frame, k.stroke, k.C
	local SERIF, LEFT = Enum.Font.Garamond, Enum.TextXAlignment.Left
	-- in front of the mirror the shelf moves to one side, and you are the picture
	local fit = k.fit and k.fit.begin() and k.fit or nil
	local visit = fit and fit.visit
	local pan, floor
	if fit then
		pan, floor = k.side(title, if type(sub) == "table" then " " else sub)
	else
		pan = k.panel(1180, 716, title, if type(sub) == "table" then " " else sub)
	end
	local heading = nil
	for _, l in pan:GetChildren() do
		if type(sub) == "table" and l:IsA("TextLabel") and l.Text == " " then
			heading = l
		end
	end
	local wallet = text(pan, "", if fit then UDim2.new(1, -20, 0, 14) else UDim2.new(1, -34, 0, 22), UDim2.fromOffset(300, 34), 28, C.gold, SERIF, Enum.TextXAlignment.Right, Vector2.new(1, 0))
	local grid
	local page = if fit then frame(pan, UDim2.fromOffset(0, 496), UDim2.fromOffset(520, 158), rgb(20, 18, 28), 0.4) else frame(pan, UDim2.new(1, -30, 0, 166), UDim2.fromOffset(376, 480), rgb(20, 18, 28), 0.4, Vector2.new(1, 0))
	local cards, heads, chosen, drag, yaw, spin, animate = {}, {}, nil, nil, 0, nil, nil
	local pic
	local up = if fit then 278 else 0 -- there is no picture on this page then, so the words move up
	local name = text(page, "", UDim2.fromOffset(18, 286 - up), UDim2.new(1, -36, 0, 36), 32, C.gold, SERIF, LEFT)
	local grade = text(page, "", UDim2.fromOffset(18, 320 - up), UDim2.new(1, -36, 0, 22), 18, C.bone, SERIF, LEFT)
	local desc = text(page, "", UDim2.fromOffset(18, 344 - up), UDim2.new(1, -36, 0, 46), 18, rgb(214, 206, 188), SERIF, LEFT)
	desc.TextWrapped, desc.TextYAlignment = true, Enum.TextYAlignment.Top
	local tell = text(page, "", if fit then UDim2.fromOffset(18, 122) else UDim2.fromOffset(18, 394), UDim2.new(1, -36, 0, 22), 19, C.bone, SERIF, LEFT)
	local buy = k.button(page, "", if fit then UDim2.new(1, -112, 1, -14) else UDim2.new(0.5, 0, 1, -14), if fit then UDim2.fromOffset(196, 42) else UDim2.new(1, -36, 0, 46), if fit then 21 else 25, function()
		if chosen then
			local s = chosen.state()
			if s.can then
				chosen.cb()
			elseif s.why then
				k.H.note(s.why)
			end
		end
	end, Vector2.new(0.5, 1))
	local function pick(it)
		if chosen == it then
			return
		end
		chosen = it
		if pic then
			pic:Destroy()
		end
		local g2, col = tier(it.grade or it.cost)
		name.Text, desc.Text, grade.Text, grade.TextColor3 = it.name, it.desc or "", g2 .. (if it.kind then "  ·  " .. it.kind else ""), col
		if fit then
			fit.try(it.slot, it.id)
			return
		end
		pic, spin, animate = view(k, page, UDim2.fromOffset(2, 2), UDim2.fromOffset(372, 276), it, true)
		pic.Active = true
		yaw = 0
		pic.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				drag = i.Position.X
			end
		end)
		pic.InputChanged:Connect(function(i)
			if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				yaw -= (i.Position.X - drag) * 0.012
				drag = i.Position.X
			end
		end)
		pic.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement then
				drag = nil
			end
		end)
	end
	local function show(n)
		if grid then
			grid:Destroy()
		end
		table.clear(cards)
		chosen = nil
		if heading then
			heading.Text = sub[n]:upper()
		end
		for j, b in heads do
			b.TextColor3 = if j == n then C.gold else C.bone
			b.Mark.Visible = j == n
			b.Visible = #tabs > 1
		end
		grid = k.new("ScrollingFrame", { Position = if fit then UDim2.fromOffset(-3, 154) else UDim2.fromOffset(30, 164), Size = if fit then UDim2.fromOffset(534, 334) else UDim2.fromOffset(736, 484), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = rgb(150, 124, 78), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pan)
		k.new("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, grid)
		k.new("UIGridLayout", { CellSize = if fit then UDim2.fromOffset(166, 158) else UDim2.fromOffset(229, 232), CellPadding = if fit then UDim2.fromOffset(9, 9) else UDim2.fromOffset(13, 13), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local items = tabs[n][2]()
		for j, it in items do
			local b = k.new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(26, 24, 32), BorderSizePixel = 0, LayoutOrder = j }, grid)
			local s = stroke(b, rgb(96, 82, 60), 1)
			local wide, high = if fit then 164 else 227, if fit then 98 else 158
			view(k, b, UDim2.fromOffset(1, 1), UDim2.fromOffset(wide, high), it)
			local g, col = tier(it.grade or it.cost)
			frame(b, UDim2.fromOffset(1, high + 1), UDim2.new(1, -2, 0, 3), col)
			text(b, it.name, UDim2.fromOffset(if fit then 9 else 12, high + (if fit then 5 else 10)), UDim2.new(1, -20, 0, 28), if #it.name > 22 then 18 elseif fit then 20 else 23, C.bone, SERIF, LEFT).TextTruncate = Enum.TextTruncate.AtEnd
			local st = text(b, "", UDim2.fromOffset(if fit then 9 else 12, high + (if fit then 31 else 40)), UDim2.new(1, -24, 0, 24), if fit then 17 else 18, C.gold, SERIF, LEFT)
			local badge = frame(b, UDim2.new(1, -9, 0, 9), UDim2.fromOffset(30, 30), rgb(18, 40, 40), 0, Vector2.new(1, 0))
			stroke(badge, C.sea, 1.5)
			text(badge, "✓", UDim2.new(), UDim2.fromScale(1, 1), 22, C.sea, Enum.Font.GothamBold)
			table.insert(cards, { it = it, s = s, st = st, badge = badge })
			b.Activated:Connect(function()
				k.Audio.play("coin", nil, 1.2)
				pick(it)
			end)
			b.MouseEnter:Connect(function()
				k.tween(b, 0.12, { BackgroundColor3 = rgb(52, 44, 46) })
			end)
			b.MouseLeave:Connect(function()
				k.tween(b, 0.2, { BackgroundColor3 = rgb(26, 24, 32) })
			end)
			if j == 1 then
				k.focus(b)
			end
		end
		-- open on what is being worn, so a first look is never a surprise
		local first = items[1]
		for _, it in items do
			if it.state().on and it.state().can then
				first = it
			end
		end
		if first then
			pick(first)
		end
	end
	local w = if fit then 526 / #tabs else math.min(180, 1110 / #tabs)
	for j, t in tabs do
		heads[j] = k.button(pan, t[1], if fit then UDim2.fromOffset((j - 1) * w, 104) else UDim2.fromOffset(32 + (j - 1) * w, 114), UDim2.fromOffset(w - (if fit then 6 else 10), 38), if fit then 17 else 21, function()
			show(j)
		end)
		local mark = frame(heads[j], UDim2.new(0, 0, 1, 0), UDim2.new(1, 0, 0, 3), C.gold)
		mark.Name, mark.Visible = "Mark", false
	end
	k.button(pan, "Close", if fit then UDim2.new(1, -20, 1, -14) else UDim2.new(1, -30, 1, -12), UDim2.fromOffset(160, 40), 21, k.H.closePanel, Vector2.new(1, 1))
	if fit then -- your own side of the screen: drag to turn round
		local hand = frame(floor, UDim2.new(), UDim2.fromOffset(700, 720), nil, 1)
		hand.Active = true
		hand.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				fit.drag = i.Position.X
			end
		end)
		hand.InputChanged:Connect(function(i)
			if fit.drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				fit.turn += (i.Position.X - fit.drag) * 0.012
				fit.drag = i.Position.X
			end
		end)
		hand.InputEnded:Connect(function()
			fit.drag = nil
		end)
		text(floor, "Drag to turn", UDim2.fromOffset(280, 676), UDim2.fromOffset(300, 24), 18, rgb(190, 182, 164), SERIF, nil, Vector2.new(0.5, 0))
	end
	show(at or 1)
	local t, tick, sway = 0, 1, 0
	local con
	con = Run.RenderStepped:Connect(function(dt)
		if not pan:IsDescendantOf(game) then
			con:Disconnect()
			if fit and fit.visit == visit then
				fit.finish()
			end
			return
		end
		t += dt
		tick += dt
		if fit then
			if not k.me:GetAttribute("Hall") then -- the dream has started without you
				k.H.closePanel()
				return
			end
			fit.step(dt)
		end
		if spin then
			if not drag then
				sway += dt * 0.7
			end
			spin(yaw + math.sin(sway) * 0.8) -- it turns to and fro, so the front is never away for long
		end
		if animate then
			animate(t)
		end
		if tick < 0.12 then
			return
		end
		tick = 0
		wallet.Text = purse()
		for _, c in cards do
			local s = c.it.state()
			c.st.Text, c.st.TextColor3, c.badge.Visible = s.label, s.color, s.on == true
			local sel = c.it == chosen
			c.s.Color, c.s.Thickness, c.s.Transparency = if sel then C.gold else C.sea, if sel then 3 else 2, if sel or s.on then 0 else 1
		end
		if chosen then
			local s = chosen.state()
			tell.Text, tell.TextColor3 = s.long or s.label, s.color
			buy.Text, buy.TextColor3 = s.verb, if s.can then C.gold else rgb(130, 122, 108)
		end
	end)
end
return W
