-- The proving ground (open to everyone) and the debug menu (owner and testers only).
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local Hero, Foes, World, Run, Hall = Ctx.Hero, Ctx.Foes_, Ctx.World, Ctx.Run, Ctx.Hall
local state = RS:WaitForChild("RunState")
local Act = Hero.Act
local Debug = {}

function Debug.join(plr) -- who may open the menu
	if RunService:IsStudio() or game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId or table.find(D.Testers, plr.UserId) then
		plr:SetAttribute("Dev", true)
	end
end

local function near(pos)
	return (pos - D.Test).Magnitude < 700
end
local function reset(p) -- out of any run, with nothing carried over
	p.ready = false
	p.plr:SetAttribute("Ready", false)
	Run.fresh(p)
	local w = D.Heroes[p.hero].weapon
	p.weapon = { type = w, rarity = 1, name = D.Weapons[w].names[1] }
end
local function once(p, fn)
	if p.moving or not p.loaded then
		return
	end
	p.moving = true
	local ok, err = pcall(fn)
	p.moving = false
	if not ok then
		warn("[Belltide] travel failed:", err)
	end
end
-- free roaming, outside any run: the proving ground, or anywhere on the island
local function roam(p, cf)
	once(p, function()
		reset(p)
		Hero.spawn(p, cf, "test")
		Ctx.fxTo(p.plr, "arrive", cf)
	end)
end
function Act.proving(p)
	if p.hall and not p.ready then
		roam(p, CFrame.new(D.Test + Vector3.new(math.random(-8, 8), 0, 146)))
	end
end
function Act.leave(p)
	if p.test then
		once(p, function()
			reset(p)
			Hall.arrive(p)
		end)
	end
end

------------------------------------------------------------------- the training: one step at a time, each one checked here
local seats = {}
local function lessonFoe(L, kind)
	if L.foe and L.foe.root and L.foe.root.Parent then
		Foes.remove(L.foe)
	end
	L.foe = nil
	if not kind then
		return
	end
	local p = L.p
	local at = L.at + Vector3.new(0, 0, -14)
	local was = { hp = Foes.scale.hp, dmg = Foes.scale.dmg }
	Foes.scale.hp, Foes.scale.dmg = if kind == "Knight" then 0.42 else 0.7, if kind == "Knight" then 0.5 else 0.25
	L.foe = Foes.spawn(kind, Ctx.floor(at), { rise = kind ~= "Dummy", hp = if kind == "Husk" then 30 else nil, yaw = math.pi })
	Foes.scale.hp, Foes.scale.dmg = was.hp, was.dmg
	if kind == "Dummy" then
		L.foe.root.Anchored = true
	end
	L.kind = kind
	return p
end
local function lessonEnd(p, finished)
	local L = p.lesson
	if not L then
		return
	end
	p.lesson = nil
	seats[L.seat] = nil
	lessonFoe(L, nil)
	Ctx.fxTo(p.plr, "lesson")
	if finished then
		p.profile.taught = math.max(1, p.profile.taught)
		Run.publish(p)
		Run.saveSoon(p)
		Ctx.fxTo(p.plr, "taught")
	end
end
local function lessonStep(p, i)
	local L = p.lesson
	local def = D.Lessons[i]
	if not def then
		lessonEnd(p, true)
		task.delay(3.4, function()
			if p.test and p.plr.Parent then
				Act.leave(p)
			end
		end)
		return
	end
	L.i, L.n, L.did, L.t, L.busy = i, 0, {}, Ctx.now(), false
	if def.foe ~= L.kind or def.foe and not (L.foe and L.foe.hp > 0) then
		L.kind = nil
		lessonFoe(L, def.foe)
	end
	if def.hurt then
		p.hp = p.max * def.hurt
		p.flasks = math.max(1, p.flasks)
	end
	if def.full then
		p.mana, p.ult, p.skillAt = p.maxMana, 1, 0
		p.plr:SetAttribute("SkillAt", 0)
	end
	Hero.push(p)
	Ctx.fxTo(p.plr, "lesson", i, 0)
end
function Ctx.did(p, what, x)
	Ctx.tale(p, if what == "power" then x else what, 1)
	local L = p.lesson
	local def = L and D.Lessons[L.i]
	if not def or L.busy or def.on ~= what then
		return
	end
	if what == "kill" and x ~= L.foe then
		return
	end
	if what == "power" then
		if L.did[x] then
			return
		end
		L.did[x] = true
	end
	L.n += 1
	Ctx.fxTo(p.plr, "lesson", L.i, L.n)
	if L.n >= def.need then
		L.busy = true
		local i = L.i
		task.delay(1.5, function()
			if p.lesson == L and L.i == i then
				lessonStep(p, i + 1)
			end
		end)
	end
end
function Act.lesson(p)
	if not p.hall or p.ready or p.lesson then
		return
	end
	local seat = 1
	while seats[seat] do
		seat += 1
	end
	local at = D.Test + Vector3.new(-60 + ((seat - 1) % 4) * 40, 0, 40 - 50 * ((seat - 1) // 4 % 2))
	roam(p, CFrame.new(at + Vector3.new(0, 0, 8)))
	if not p.test or not p.root then
		return
	end
	local L = { p = p, seat = seat, at = at, i = 0 }
	seats[seat], p.lesson = p, L
	task.delay(1.2, function()
		if p.lesson == L then
			lessonStep(p, 1)
		end
	end)
	task.spawn(function() -- keeps the partner alive, close, and leaves nothing behind when the player goes
		while p.lesson == L do
			if not p.test or not p.plr.Parent or not p.alive then
				lessonEnd(p, false)
				break
			end
			local def = D.Lessons[L.i]
			if def and def.foe and not L.busy and L.kind == def.foe and (not L.foe or L.foe.hp <= 0) and def.on ~= "kill" then
				L.kind = nil
				lessonFoe(L, def.foe)
			end
			if L.foe and L.kind == "Husk" then -- a patient teacher, but not a slow one
				L.foe.nextAtk = math.min(L.foe.nextAtk, Ctx.now() + 1.3)
			end
			if def and def.full and not L.busy then -- never stuck waiting for a bar to fill
				p.mana = p.maxMana
				if not L.did.ult then
					p.ult = 1
				end
				if not L.did.skill then
					p.skillAt = 0
					p.plr:SetAttribute("SkillAt", 0)
				end
			end
			if def and def.on == "flask" and p.flasks < 1 then
				p.flasks = 1
			end
			if def and def.on == "flask" and p.hp > p.max * 0.9 then
				p.hp = p.max * def.hurt
			end
			task.wait(0.4)
		end
	end)
end
function Act.lessonSkip(p)
	local L = p.lesson
	if L and L.i > 0 and not L.busy and Ctx.now() - L.t > 0.5 then
		lessonStep(p, L.i + 1)
	end
end

------------------------------------------------------------------- the four stories: progress, rewards, and the last part, which is played
function Ctx.tale(p, what, n)
	local tale = D.Tales[p.hero]
	if not tale or p.hall or p.test or not p.ready then
		return
	end
	local key = "n_" .. p.hero
	local k, begun, all = D.taleAt(p.profile["t_" .. p.hero])
	local goal = tale.chapters[k].goal
	if all or not begun or goal.on ~= what or p.profile[key] >= goal.need then
		return
	end
	p.profile[key] = math.min(goal.need, p.profile[key] + n)
	p.plr:SetAttribute("P_" .. key, p.profile[key])
	if p.profile[key] >= goal.need then
		Ctx.fxTo(p.plr, "taleReady", p.hero)
		Run.saveSoon(p)
	end
end
local memories = {}
local V = Vector3.new
local function stage(seat) -- a small place in the sky, built when it is needed and gone afterwards
	local at = D.Test + V(0, 300, 900 * seat)
	local f = Instance.new("Folder")
	f.Name = "Memory"
	local s = { at = at, folder = f }
	function s.part(size, cf, color, o)
		local b = Instance.new("Part")
		b.Anchored, b.Size, b.CFrame, b.Color = true, size, CFrame.new(at) * cf, color
		b.Material = Enum.Material.Slate
		b.TopSurface, b.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		for k, v in o or {} do
			b[k] = v
		end
		b.Parent = f
		return b
	end
	function s.prop(name, cf, height)
		local m = RS.Assets.Props[name]:Clone()
		if m:IsA("Model") then
			m:ScaleTo(m:GetScale() * height / math.max(1, m:GetExtentsSize().Y))
		end
		m:PivotTo(CFrame.new(at) * cf)
		m.Parent = f
		return m
	end
	function s.lamp(cf, color)
		s.part(V(0.7, 6, 0.7), cf * CFrame.new(0, 3, 0), Color3.fromRGB(46, 42, 50))
		local b = s.part(V(1.5, 1.8, 1.5), cf * CFrame.new(0, 6.8, 0), color, { Material = Enum.Material.Neon, CanCollide = false })
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = color, 30, 1.6
		l.Parent = b
	end
	function s.ground(w, d, color) -- a floor nobody can walk off
		s.part(V(w, 6, d), CFrame.new(0, -3, 0), color)
		for _, q in { { 0, d / 2, w, 2 }, { 0, -d / 2, w, 2 }, { w / 2, 0, 2, d }, { -w / 2, 0, 2, d } } do
			s.part(V(q[3], 2.4, q[4]), CFrame.new(q[1], 0.6, q[2]), color:Lerp(Color3.new(), 0.35))
			s.part(V(q[3], 60, q[4]), CFrame.new(q[1], 30, q[2]), color, { Transparency = 1, CastShadow = false })
		end
	end
	f.Parent = workspace:FindFirstChild("Proving") or workspace
	return s
end
local function say(M, str)
	Ctx.fxTo(M.p.plr, "memory", "say", str)
end
local function alive(M)
	return M.p.memory == M and M.p.test and M.p.alive and M.p.plr.Parent ~= nil and M.p.root ~= nil and M.p.root.Parent ~= nil
end
local function foe(M, kind, at, hp, dmg)
	local was = { Foes.scale.hp, Foes.scale.dmg }
	Foes.scale.hp, Foes.scale.dmg = hp, dmg
	local e = Foes.spawn(kind, at, { rise = true, plain = true })
	Foes.scale.hp, Foes.scale.dmg = was[1], was[2]
	table.insert(M.foes, e)
	return e
end
local Memory = {}
function Memory.Blade(M)
	local s, p = M.stage, M.p
	s.ground(96, 96, Color3.fromRGB(120, 104, 92))
	s.prop("DeadTree", CFrame.new(30, 0, -30), 26)
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		s.lamp(CFrame.new(math.cos(a) * 42, 0, math.sin(a) * 42), Color3.fromRGB(255, 170, 96))
	end
	M.enter(CFrame.new(0, 0, 26))
	say(M, "Lio is waiting. Fight well")
	local e = foe(M, "Lio", s.at + V(0, 0, -14), 1, 0.85)
	while alive(M) and e.hp > 0 do
		if p.downed then -- Lio lets you get up
			task.wait(1.6)
			if alive(M) and e.hp > 0 then
				Hero.revive(p)
				p.hp, p.flasks, p.mana = p.max, p.maxFlasks, p.maxMana
				Hero.push(p)
				e.hp = math.min(e.max, e.hp + e.max * 0.2)
				e.model:SetAttribute("HP", e.hp)
				say(M, "\"Get up. We are not done.\"")
			end
		end
		task.wait(0.2)
	end
	return alive(M)
end
function Memory.Bastion(M)
	local s, p = M.stage, M.p
	s.ground(84, 120, Color3.fromRGB(86, 92, 104))
	s.prop("Arch", CFrame.new(0, 0, 44), 30)
	s.part(V(20, 26, 3), CFrame.new(0, 13, 46), Color3.fromRGB(70, 50, 40), { Material = Enum.Material.Wood })
	for _, x in { -30, 30 } do
		s.lamp(CFrame.new(x, 0, 40), Color3.fromRGB(150, 200, 255))
	end
	M.enter(CFrame.new(0, 0, 30))
	local gate = 100
	say(M, "Nothing gets past you. Keep them away from the gate")
	task.wait(2.5)
	for wave, list in { { "Husk", "Husk", "Husk" }, { "Husk", "Archer", "Husk", "Knight" }, { "Knight", "Husk", "Brute" } } do
		if not alive(M) then
			return false
		end
		say(M, ({ "They are coming", "More of them. Hold", "The last of them. Do not move" })[wave])
		local mine = {}
		for i, kind in list do
			table.insert(mine, foe(M, kind, s.at + V((i - (#list + 1) / 2) * 13, 0, -44), 0.9, 0.7))
			task.wait(0.35)
		end
		local left
		repeat
			task.wait(0.25)
			left = 0
			for _, e in mine do
				if e.hp > 0 and e.root and e.root.Parent then
					left += 1
					if e.root.Position.Z > s.at.Z + 38 then
						gate -= 1.5
					end
				end
			end
			if p.downed or gate <= 0 then
				task.wait(1.4)
				if alive(M) then
					if p.downed then
						Hero.revive(p)
					end
					p.hp, p.flasks, p.mana, gate = p.max, p.maxFlasks, p.maxMana, 100
					Hero.push(p)
					Hero.teleport(p, CFrame.new(s.at + V(0, 0, 30)))
					say(M, "\"Still here. Still standing.\"")
				end
			end
			Ctx.fxTo(p.plr, "memory", "gate", gate)
		until left == 0 or not alive(M)
		p.flasks = math.min(p.maxFlasks, p.flasks + 1)
		task.wait(1.2)
	end
	if not alive(M) then
		return false
	end
	say(M, "It is quiet. Somebody is knocking, from the other side")
	task.wait(3.2)
	return alive(M)
end
function Memory.Oracle(M)
	local s, p = M.stage, M.p
	s.ground(84, 84, Color3.fromRGB(58, 84, 96))
	s.prop("Bell", CFrame.new(0, 0, -26), 16)
	local tone = { 0.8, 1, 1.2, 1.5 }
	local hue = { Color3.fromRGB(110, 200, 255), Color3.fromRGB(150, 236, 180), Color3.fromRGB(255, 214, 120), Color3.fromRGB(236, 150, 220) }
	local bells = {}
	for i = 1, 4 do
		local a = math.rad(200 + (i - 1) * 46.6)
		local cf = CFrame.new(math.cos(a) * 20, 0, math.sin(a) * 20)
		s.part(V(3.4, 5, 3.4), cf * CFrame.new(0, 2.5, 0), Color3.fromRGB(74, 80, 92))
		local b = s.part(V(2.6, 2.6, 2.6), cf * CFrame.new(0, 6.6, 0), hue[i]:Lerp(Color3.new(), 0.5), { Material = Enum.Material.Neon, Shape = Enum.PartType.Ball, CanCollide = false })
		b:SetAttribute("Kind", "chime")
		b:SetAttribute("Label", "Ring this bell")
		b:SetAttribute("Info", "")
		b:AddTag("Interact")
		bells[i] = b
	end
	local function ring(i)
		Ctx.fxTo(p.plr, "seal", "chime", bells[i].Position, tone[i])
		bells[i].Color = hue[i]:Lerp(Color3.new(1, 1, 1), 0.35)
		task.delay(0.35, function()
			bells[i].Color = hue[i]:Lerp(Color3.new(), 0.5)
		end)
	end
	M.enter(CFrame.new(0, 0, 10))
	local heard = {}
	function M.touch(inst)
		local i = table.find(bells, inst)
		if i and M.listen and (inst.Position - p.root.Position).Magnitude < 16 and Ctx.now() > (M.touchAt or 0) then
			M.touchAt = Ctx.now() + 0.25
			table.insert(heard, i)
			ring(i)
		end
	end
	for verse = 1, 3 do
		local song = {}
		for i = 1, verse + 2 do
			local n
			repeat
				n = math.random(4)
			until n ~= song[i - 1]
			song[i] = n
		end
		local done = false
		while not done do
			if not alive(M) then
				return false
			end
			M.listen = false
			say(M, "Verse " .. ({ "one", "two", "three" })[verse] .. ". Listen")
			task.wait(1.5)
			for _, n in song do
				ring(n)
				task.wait(0.62)
			end
			table.clear(heard)
			M.listen = true
			say(M, "Now you. Ring the bells in the same order")
			local t0 = Ctx.now()
			local ok = true
			while ok and #heard < #song and alive(M) and Ctx.now() - t0 < 40 do
				task.wait(0.05)
				for i, n in heard do
					ok = ok and song[i] == n
				end
			end
			M.listen = false
			done = ok and #heard == #song
			if not done and alive(M) then
				say(M, "Not quite. Listen again")
				task.wait(1.6)
			end
		end
		say(M, ({ "That is the first verse", "That is the second verse", "That is the third verse. She always stopped here" })[verse])
		task.wait(2.2)
	end
	table.clear(heard)
	say(M, "The fourth verse")
	task.wait(3.5)
	say(M, "...Nothing. The bells are waiting for you. Play anything you like")
	M.listen = true
	while #heard < 5 and alive(M) do
		task.wait(0.1)
	end
	M.listen = false
	task.wait(1)
	for _, n in heard do -- and the bells answer with your own tune
		ring(n)
		task.wait(0.4)
	end
	task.wait(1.4)
	return alive(M)
end
function Memory.Ranger(M)
	local s, p = M.stage, M.p
	s.ground(230, 230, Color3.fromRGB(58, 78, 60))
	local R = 78
	for i = 1, 26 do -- a wood in the middle and all round, and one path through it
		local a, r = i * 2.4, if i % 2 == 0 then 18 + (i % 5) * 7 else 100 + (i % 3) * 4
		s.prop(if i % 3 == 0 then "PineB" else "PineA", CFrame.new(math.cos(a) * r, 0, math.sin(a) * r), 24 + (i % 4) * 5)
	end
	local pip = RS.Assets.Folk.Peddler:Clone()
	pip.Name = "Pip"
	Ctx.dye(pip, D.Tales.Ranger.B.tint, 0.55)
	pip:ScaleTo(0.72)
	pip.Humanoid.EvaluateStateMachine = false
	pip.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	pip.HumanoidRootPart.Anchored = true
	pip:SetAttribute("Rigged", true)
	local fish = Instance.new("PointLight")
	fish.Color, fish.Range, fish.Brightness = Color3.fromRGB(255, 170, 80), 34, 3
	fish.Parent = pip.HumanoidRootPart
	local glow = Instance.new("Highlight")
	glow.FillColor, glow.FillTransparency, glow.OutlineColor = Color3.fromRGB(255, 180, 96), 0.6, Color3.fromRGB(255, 200, 130)
	glow.Parent = pip
	local high = pip.Humanoid.HipHeight + pip.HumanoidRootPart.Size.Y / 2
	local function place(a, back)
		local pos = s.at + V(math.cos(a) * R, high, math.sin(a) * R)
		local ahead = V(-math.sin(a), 0, math.cos(a)) * (if back then -1 else 1)
		pip:PivotTo(CFrame.lookAlong(pos, ahead))
	end
	local ang = 0.55
	place(ang)
	pip.Parent = s.folder
	pip:AddTag("Rig")
	M.enter(CFrame.new(R, 0, 0) * CFrame.Angles(0, math.pi, 0))
	say(M, "There is the light. Catch her")
	local t0, still, last, told = Ctx.now(), 0, p.root.Position, 0
	while alive(M) do
		local dt = task.wait(1 / 20)
		if not alive(M) then
			return false
		end
		local rel = p.root.Position - s.at
		local mine = math.atan2(rel.Z, rel.X)
		local gap = (ang - mine) % (2 * math.pi) -- how far ahead of you she is, along the path
		local moved = Ctx.flat(p.root.Position - last).Magnitude / math.max(dt, 0.01)
		last = p.root.Position
		still = if moved < 3 then still + dt else 0
		if still > 1.2 then -- you stopped, so she turns round
			local near = 6 / R
			if gap > near + 0.01 and gap < 5 then
				ang -= math.min(gap - near, (if still > 3 then 11 else 6) / R * dt)
				place(ang, true)
			elseif still > 2.5 then
				say(M, "She stopped too")
				task.wait(1.8)
				return alive(M)
			end
		elseif gap < 34 / R or gap > 5 then
			ang += 38 / R * dt -- always a little faster than you
			place(ang)
		end
		local t = Ctx.now() - t0
		if told == 0 and t > 12 then
			told = 1
			say(M, "The faster you run, the faster she runs")
		elseif told == 1 and t > 26 then
			told = 2
			say(M, "You could always run. What if you stopped?")
		elseif told == 2 and t > 44 then
			told = 3
			say(M, "Stand still, and wait for her")
		end
	end
	return false
end
local function forget(M)
	if M.p.memory == M then
		M.p.memory = nil
	end
	memories[M.seat] = nil
	for _, e in M.foes do
		if e.root and e.root.Parent and e.hp > 0 then
			Foes.remove(e)
		end
	end
	Ctx.fxTo(M.p.plr, "memory", "end")
	task.delay(6, function()
		M.stage.folder:Destroy()
	end)
end
local function remember(p, id)
	if p.memory or p.lesson or not p.hall or p.ready then
		return
	end
	local seat = 1
	while memories[seat] do
		seat += 1
	end
	local M = { p = p, seat = seat, foes = {}, stage = stage(seat) }
	memories[seat] = M
	function M.enter(cf)
		local to = CFrame.new(M.stage.at) * cf
		roam(p, to)
		p.memory = M
		-- a hero at their best, whatever the last run was like
		p.level = 9
		local w = D.Heroes[id].weapon
		p.weapon = { type = w, rarity = 3, name = D.Weapons[w].names[3] }
		if p.char then
			Hero.giveWeapon(p, p.weapon)
		end
		Hero.recalc(p)
		p.hp, p.mana, p.flasks = p.max, p.maxMana, p.maxFlasks
		Hero.push(p)
	end
	task.spawn(function() -- falling off the edge of a memory only puts you back in it
		while memories[seat] == M do
			if p.memory == M and p.root and p.root.Position.Y < M.stage.at.Y - 14 and p.root.Position.Y > 60 then
				Hero.teleport(p, CFrame.new(M.stage.at + V(0, 1, 20)))
			end
			task.wait(0.4)
		end
	end)
	task.spawn(function()
		local ok, won = pcall(Memory[id], M)
		if not ok then
			warn("[Belltide] memory failed:", won)
		end
		if ok and won then
			p.profile["n_" .. id] = 1
			Run.publish(p)
			p.god = true
			Ctx.fxTo(p.plr, "memory", "won", id)
			task.wait(1)
			p.god = p.plr:GetAttribute("God") == true
		end
		forget(M)
		if not (ok and won) and p.test then
			Act.leave(p)
		end
	end)
end
-- start: hear the beginning of a part. finish: hear the end of it and be paid. play: step into the last one
function Act.tale(p, id, what)
	local tale = type(id) == "string" and D.Tales[id]
	if not tale or p.hero ~= id or not p.loaded or p.ready then
		return
	end
	local tk, nk = "t_" .. id, "n_" .. id
	local k, begun, all = D.taleAt(p.profile[tk])
	if all then
		return
	end
	local c = tale.chapters[k]
	if what == "start" and p.hall and not begun then
		p.profile[tk] += 1
		p.profile[nk] = 0
	elseif what == "play" and begun and c.goal.on == "play" and p.profile[nk] < 1 then
		remember(p, id)
		return
	elseif what == "finish" and begun and p.profile[nk] >= c.goal.need then
		p.profile[tk] += 1
		p.profile[nk] = 0
		p.profile.marks += c.pay.marks or 0
		if c.pay.dye then
			p.owned[c.pay.dye] = true
		end
		Ctx.fxTo(p.plr, "talePaid", id, k)
	else
		return
	end
	Run.publish(p)
	Run.saveSoon(p)
end

local Do = {}
function Do.start(p)
	if p.test then
		reset(p)
	end
	Run.ready(p, p.hero)
end
function Do.skip()
	Run.skip = Run.active
end
function Do.seals(_, ...)
	local list = { ... }
	Ctx.World.Seals.reset(if #list > 0 then list else nil)
end
function Do.hall(p)
	once(p, function()
		reset(p)
		Hall.arrive(p)
	end)
end
function Do.test(p)
	roam(p, CFrame.new(D.Test + Vector3.new(0, 0, 146)))
end
function Do.god(p)
	p.god = not p.god
	p.plr:SetAttribute("God", p.god)
end
function Do.fast(p)
	p.fast = not p.fast
	p.grace = Ctx.now() + 2
	p.plr:SetAttribute("Fast", p.fast)
end
function Do.heal(p)
	if p.downed then
		Hero.revive(p)
	end
	p.hp, p.sta, p.mana, p.flasks = p.max, p.maxSta, p.maxMana, p.maxFlasks
	Hero.push(p)
end
function Do.ult(p)
	p.ult, p.skillAt, p.mana = 1, 0, p.maxMana
	p.plr:SetAttribute("SkillAt", 0)
	Hero.push(p)
end
function Do.tolls(p, n)
	p.tolls += n
	Hero.push(p)
end
function Do.level(p, n)
	p.level = math.clamp(p.level + n, 1, D.Run.maxLevel)
	Hero.recalc(p, true)
	Ctx.fx("levelup", p.root, p.level)
	Hero.push(p)
end
function Do.marks(p, n)
	p.profile.marks += n
	Run.publish(p)
end
function Do.tides(p)
	p.profile.tide = #D.Tides - 1
	Run.publish(p)
end
function Do.wake(p, n) -- pretend the bell has rung n more times
	p.profile.wins = math.clamp(p.profile.wins + n, 0, D.Rings)
	Run.publish(p)
end
function Do.dial(p, key, step) -- tune the whole game's difficulty while it runs; the next foes to appear follow it
	if type(key) ~= "string" or not D.Balance[key] or type(step) ~= "number" or step ~= step then
		return
	end
	D.Balance[key] = math.clamp(math.round((D.Balance[key] + math.clamp(step, -1, 1)) * 10) / 10, 0.2, 5)
	state:SetAttribute("Dial_" .. key, D.Balance[key])
end
function Do.tale(p, step) -- jump to any point in the story of the oath you carry
	if type(step) == "number" and step % 1 == 0 and step >= 0 and step <= 8 then
		p.profile["t_" .. p.hero], p.profile["n_" .. p.hero] = step, 0
		Run.publish(p)
	end
end
function Do.taleGoal(p) -- the task of this part counts as done
	local k, begun, all = D.taleAt(p.profile["t_" .. p.hero])
	if begun and not all then
		p.profile["n_" .. p.hero] = D.Tales[p.hero].chapters[k].goal.need
		Run.publish(p)
	end
end
function Do.offer(p)
	Hero.offer(p)
end
function Do.relics(p, n)
	for _ = 1, n do
		local g = Ctx.Loot.relic(p, 2, {})
		local r = g and D.RelicById[g.id]
		if r then
			table.insert(p.relics, { id = r.id, stat = r.stat, v = D.relicAmount(r, g.rank), rank = g.rank })
			Ctx.fxTo(p.plr, "relicGot", r.id)
		end
	end
	Hero.recalc(p, true)
	Hero.push(p)
end
function Do.flask(p)
	table.insert(p.relics, { id = "font", stat = "flasks", v = 1 })
	Hero.recalc(p)
	p.flasks += 1
	Hero.push(p)
end
function Do.weapon(p, kind, r)
	local w = D.Weapons[kind]
	if w and w.names[r] then
		local got = Ctx.Loot.weapon(r, { id = kind, least = r })
		got.rarity = r
		Hero.giveWeapon(p, got)
	end
end
function Do.spawn(p, kind)
	local def = D.Enemies[kind]
	if not def or def.dummy or not Ctx.mayWake(p, kind) then
		return
	end
	local n = 0
	for _, e in Ctx.Foes do
		n += if not e.def.dummy and near(e.home) then 1 else 0
	end
	local here = near(p.root.Position)
	if here and n >= 10 then
		Ctx.fxTo(p.plr, "note", "Ten at once is plenty. Clear some first")
		return
	end
	local at = if here and def.boss then D.Test + Vector3.new(0, 0, -70) else p.root.Position + p.root.CFrame.LookVector * (if def.boss then 34 else 20) + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))
	Foes.spawn(kind, Ctx.floor(at), { rise = true, plain = here })
end
local function mine(p) -- which foes this player's buttons reach
	local here = near(p.root.Position)
	local t = {}
	for _, e in Ctx.Foes do
		if not e.def.dummy and near(e.home) == here then
			table.insert(t, e)
		end
	end
	return t
end
function Do.clear(p)
	for _, e in mine(p) do
		if p.test then
			Foes.remove(e)
		elseif e.root and (e.root.Position - p.root.Position).Magnitude < 260 then
			Foes.hurt(e, 1e9, 0, p, {}) -- in a run they fall properly, so places count as cleared
		end
	end
end
function Do.move(p, kind) -- make the nearest boss use one attack now
	for _, e in Ctx.Foes do
		if e.def.boss or e.def.elite then
			if kind == "half" then
				e.hp = math.min(e.hp, e.max * 0.53)
			else
				e.force = kind
			end
		end
	end
end
function Do.freeze(p)
	Ctx.frozen = not Ctx.frozen
	state:SetAttribute("Frozen", Ctx.frozen)
	for _, e in Ctx.Foes do
		if not e.def.dummy and e.root then
			e.root.Anchored = Ctx.frozen
		end
	end
end
function Do.mood(p, id)
	if id ~= "" and not D.Realm.Shifts[id] then
		return
	end
	if Run.active then
		Run.nextMood = id
		state:SetAttribute("NextShift", id)
	else
		Ctx.fxTo(p.plr, "note", "The sea is moving the island. A few seconds")
		task.spawn(Run.mood, id)
	end
end
state:GetAttributeChangedSignal("Shift"):Connect(function()
	state:SetAttribute("NextShift", nil)
end)
function Do.tp(p, what, key)
	local pos, look
	if what == "arena" then
		pos, look = D.Arena + Vector3.new(0, 0, 105), D.Arena
	elseif what == "land" and D.Realm.Landings[key] then
		local l = D.Realm.Landings[key]
		pos, look = Ctx.terrain(l[2], l[3]), Vector3.zero
	elseif what == "place" and World.places[key] then
		local q = World.places[key]
		local x, z = q.x, q.z + q.r * 1.05
		pos, look = Ctx.terrain(x, z), Vector3.new(q.x, 0, q.z)
	else
		return
	end
	local cf = CFrame.lookAt(pos, Vector3.new(look.X, pos.Y, look.Z))
	if p.hall or not p.alive then
		roam(p, cf)
	else
		Hero.teleport(p, cf)
	end
end

local anyone = { spawn = true, clear = true, heal = true }
function Act.debug(p, cmd, a, b)
	local fn = type(cmd) == "string" and Do[cmd]
	local dev = p.plr:GetAttribute("Dev") == true
	if not fn or not p.root or not (dev or anyone[cmd] and p.test and near(p.root.Position)) then
		return
	end
	if (cmd == "tolls" or cmd == "level" or cmd == "marks" or cmd == "wake" or cmd == "relics") and (type(a) ~= "number" or a ~= a or math.abs(a) > 1e5) then
		return
	end
	fn(p, a, b)
end

-- the proving ground keeps its own straw men and a merchant
function Debug.start()
	local place = workspace:WaitForChild("Proving", 10)
	if not place then
		return
	end
	local Z = require(RS.Shared.ZoneMap)
	for _, q in Z.straw do
		local e = Foes.spawn("Dummy", D.Test + q.at, { yaw = q.yaw })
		e.root.Anchored = true
	end
	local e = Foes.spawn("Dummy", D.Test + Z.stamina + Vector3.new(-18, 0, 8), { yaw = math.pi })
	e.root.Anchored = true
	World.trader(CFrame.new(D.Test + Z.finds + Vector3.new(-64, 1, -4)) * CFrame.Angles(0, math.rad(-90), 0), place)
end
return Debug
