-- Interactables, enemy camps, loot, breakable props, the closing tide.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local now, flat = Ctx.now, Ctx.flat

local World = { places = D.POI, shift = "" }
Ctx.World = World
local Dress = require(game:GetService("ServerStorage").Dresser)
local state = RS:WaitForChild("RunState")
local Seals = require(script.Parent.Seals)
World.Seals = Seals

------------------------------------------------------------------- tide circle (clients compute the same value)
function World.setTide(x0, z0, r0, x1, z1, r1, t0, t1)
	for k, v in { TX0 = x0, TZ0 = z0, TR0 = r0, TX1 = x1, TZ1 = z1, TR1 = r1, TT0 = t0, TT1 = t1 } do
		state:SetAttribute(k, v)
	end
end
function World.tide()
	local g = function(k) return state:GetAttribute(k) or 0 end
	local a = math.clamp((workspace:GetServerTimeNow() - g("TT0")) / math.max(g("TT1") - g("TT0"), 0.01), 0, 1)
	return Vector3.new(g("TX0") + (g("TX1") - g("TX0")) * a, 0, g("TZ0") + (g("TZ1") - g("TZ0")) * a), g("TR0") + (g("TR1") - g("TR0")) * a
end

------------------------------------------------------------------- the island's mood: which part of it the sea has changed
function World.use(id)
	while World.busy do
		task.wait(0.1)
	end
	World.busy = true
	local ok, err = xpcall(Dress.shift, debug.traceback, if id ~= "" then id else nil)
	if not ok then
		warn("[Belltide] shift failed:", err)
		id = Dress.live or ""
	end
	World.busy = false
	World.shift, World.places = id, D.Realm.active(id)
	state:SetAttribute("Shift", id)
end

------------------------------------------------------------------- loot
local drops = {}
function World.drop(pos, w)
	local p = Instance.new("Part")
	p.Name = "Drop"
	p.Size = Vector3.new(2, 1, 2)
	p.Transparency = 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Position = Ctx.ground(pos) + Vector3.new(0, 2.6, 0)
	p:SetAttribute("Kind", "weapon")
	p:SetAttribute("Weapon", w.type)
	p:SetAttribute("Label", w.name)
	p:SetAttribute("Rarity", w.rarity)
	p:SetAttribute("Element", w.element or "")
	local marks = {}
	for _, m in w.marks or {} do
		table.insert(marks, m.id .. m.r)
	end
	p:SetAttribute("Marks", table.concat(marks, ","))
	p.Parent = Ctx.Live
	p:AddTag("Interact")
	drops[p] = w
	task.delay(180, function()
		drops[p] = nil
		p:Destroy()
	end)
end

function World.dropWeapons(pos, tier)
	-- one roll per player, leaning towards what each of them already wields
	local i, n = 0, 0
	local function near(p)
		return not p.hall and p.root and (p.root.Position - pos).Magnitude < 700
	end
	for _, p in Ctx.Players do
		n += if near(p) then 1 else 0
	end
	for _, p in Ctx.Players do
		if not near(p) then
			continue
		end
		i += 1
		local a = 6.28 * i / math.max(n, 1)
		World.drop(pos + Vector3.new(math.cos(a) * 3.4, 0, math.sin(a) * 3.4), Ctx.Loot.weapon(tier, { hero = p.hero }))
	end
end

-- the same weapon, one grade finer, with one more mark cut into it
function World.refine(p, to)
	local w = p.weapon
	local r = to or math.min(4, w.rarity + 1)
	local marks = table.clone(w.marks or {})
	while #marks < r - 1 do
		local id = D.MarkList[math.random(#D.MarkList)]
		local have = false
		for _, m in marks do
			have = have or m.id == id
		end
		if not have then
			table.insert(marks, { id = id, r = math.clamp(r - 1, 1, 3) })
		end
	end
	Ctx.Hero.giveWeapon(p, { type = w.type, rarity = r, element = w.element, name = w.name, marks = marks })
end

------------------------------------------------------------------- interactions
function World.nearShrine(p)
	if not p.root then
		return nil
	end
	for _, s in CS:GetTagged("Shrine") do
		if (s.Position - p.root.Position).Magnitude < 24 then
			return s
		end
	end
	return nil
end

local opened = {}
local traders = {}
function World.interact(p, inst)
	if not inst:HasTag("Interact") or not inst:IsA("BasePart") or (inst.Position - p.root.Position).Magnitude > 16 then
		return
	end
	local kind = inst:GetAttribute("Kind")
	if kind == "shrine" then
		if now() - p.lastHurt < 4 then
			Ctx.fxTo(p.plr, "note", "The bell will not ring while you bleed")
			return
		end
		Ctx.Hero.anim(p, "Interact", 1, 0, true)
		p.flasks, p.mana = p.maxFlasks, p.maxMana
		Ctx.Hero.heal(p, p.max)
		p.shrine = inst.Position
		p.falls, p.lastStand = 0, false
		Ctx.fx("shrine", inst)
		Ctx.fxTo(p.plr, "openShrine", inst)
		Ctx.Hero.push(p)
	elseif kind == "chest" and not opened[inst] then
		opened[inst] = true
		Ctx.count(p, "chests")
		inst:SetAttribute("Open", true)
		inst:RemoveTag("Interact")
		Ctx.Hero.anim(p, "Interact", 1, 0, true)
		Ctx.fx("chest", inst)
		task.delay(0.5, function()
			Ctx.Loot.chest(inst)
		end)
	elseif kind == "echo" then
		Ctx.Loot.listen(p, inst)
	elseif kind == "fire" then -- the proving ground: try a flame on every torch in the game
		workspace:SetAttribute("FireStyle", inst:GetAttribute("Style"))
		Ctx.fxTo(p.plr, "note", inst:GetAttribute("Label") .. " now burns everywhere", D.Colors.gold)
	elseif kind == "font" then
		if p.fonts[inst] then
			Ctx.fxTo(p.plr, "note", "You have already drunk here")
			return
		end
		p.fonts[inst] = true
		Ctx.Hero.anim(p, "Interact", 1, 0, true)
		table.insert(p.relics, { id = "font", stat = "flasks", v = 1 })
		Ctx.Hero.recalc(p)
		p.flasks, p.mana = p.maxFlasks, p.maxMana
		Ctx.Hero.heal(p, p.max)
		Ctx.Hero.push(p)
		Ctx.count(p, "fonts")
		Ctx.fx("shrine", inst)
		Ctx.fxTo(p.plr, "note", "One more flask for this run", D.Colors.sea)
	elseif kind == "seal" then
		Seals.use(p, inst)
	elseif kind == "ready" then
		local key = "R_" .. p.plr.UserId
		if not inst:GetAttribute(key) then
			inst:SetAttribute(key, true)
			Ctx.Hero.anim(p, "Interact", 1, 0, true)
			Ctx.fx("shrine", inst)
			local n, of = 0, 0
			for _, q in Ctx.Players do
				if q.alive and not q.hall and not q.test then
					of += 1
					n += if inst:GetAttribute("R_" .. q.plr.UserId) then 1 else 0
				end
			end
			if of > 1 and n < of then
				for _, q in Ctx.Players do
					Ctx.fxTo(q.plr, "note", ("%s is ready. %d of %d"):format(p.plr.DisplayName, n, of), D.Colors.gold)
				end
			end
		end
	elseif kind == "anvil" then
		local w = p.weapon
		if p.bought[inst] then
			Ctx.fxTo(p.plr, "note", "The anvil has given you all it has")
		elseif w.rarity >= 4 then
			Ctx.fxTo(p.plr, "note", "There is nothing left to improve", D.Colors.gold)
		else
			p.bought[inst] = true
			Ctx.Hero.anim(p, "GreatH", 1, 0, true)
			task.delay(0.55, function()
				local r = w.rarity + 1
				World.refine(p)
				Ctx.fx("smash", inst.Position, D.Colors.gold)
				Ctx.fx("pickup", p.root, r, p.weapon.name)
			end)
		end
	elseif kind == "bell" then
		if not inst:GetAttribute("Rung") then
			inst:SetAttribute("Rung", p.plr.Name)
			Ctx.Hero.anim(p, "GreatH", 1, 0, true)
		end
	elseif kind == "merchant" and traders[inst] then
		Ctx.fxTo(p.plr, "merchant", inst, traders[inst], p.bought[inst] or {})
	elseif kind == "rite" then
		World.startRite(p, inst)
	elseif kind == "weapon" and drops[inst] then
		local w = drops[inst]
		drops[inst] = nil
		local pos = inst.Position
		inst:Destroy()
		local old = Ctx.Hero.take(p, w)
		Ctx.fx("pickup", p.root, w.rarity, w.name)
		if old and old.rarity > 1 then
			World.drop(pos, old)
		end
	end
end

------------------------------------------------------------------- merchants on the road, paid in tolls
function World.buy(p, inst, i)
	local stock = typeof(inst) == "Instance" and traders[inst]
	local id = stock and type(i) == "number" and stock[i]
	if not id or not p.root or not p.alive or p.downed or (inst.Position - p.root.Position).Magnitude > 20 then
		return
	end
	local mine = p.bought[inst] or {}
	p.bought[inst] = mine
	for _, g in D.Goods do
		if g.id == id and not mine[id] and p.tolls >= g.cost then
			if id == "stone" then
				if p.weapon.rarity >= 4 then
					Ctx.fxTo(p.plr, "note", "This blade can be made no finer")
					return
				end
				World.refine(p)
			elseif id == "blade" then
				World.drop(p.root.Position + p.root.CFrame.LookVector * 5, Ctx.Loot.weapon(3, { hero = p.hero, suits = true, el = if math.random() < 0.6 then D.Weak[Ctx.Run.final] else nil }))
			elseif id == "relic" then
				Ctx.Hero.offer(p)
			elseif id == "jars" then
				Ctx.Loot.item(p, 2)
			elseif id == "flask" then
				table.insert(p.relics, { id = "font", stat = "flasks", v = 1 })
				Ctx.Hero.recalc(p)
				p.flasks += 1
			else
				p.flasks, p.mana = p.maxFlasks, p.maxMana
				Ctx.Hero.heal(p, p.max)
			end
			p.tolls -= g.cost
			mine[id] = true
			Ctx.Hero.push(p)
			Ctx.fx("pickup", p.root, 2, g.name)
			Ctx.fxTo(p.plr, "merchant", inst, stock, mine)
			return
		end
	end
end
function World.trader(cf, parent) -- one merchant, anywhere
	local m = RS.Assets.Folk.Peddler:Clone()
	local hum, root = m.Humanoid, m.HumanoidRootPart
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.EvaluateStateMachine = false
	root.Anchored = true
	local at = Ctx.floor(cf.Position)
	m:PivotTo(CFrame.new(at + Vector3.new(0, hum.HipHeight + root.Size.Y / 2, 0)) * cf.Rotation)
	m:SetAttribute("Rigged", true)
	m:SetAttribute("Folk", "Peddler")
	local c = Instance.new("Part")
	c.Name, c.Size, c.Transparency = "Merchant", Vector3.new(4, 6, 4), 1
	c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch = true, false, false, false
	c.CFrame = root.CFrame * CFrame.new(0, 0, -2)
	c:SetAttribute("Kind", "merchant")
	c:SetAttribute("Label", "Trade with the drifter")
	c:SetAttribute("Info", "Takes tolls, asks nothing")
	c.Parent = m
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 206, 120), 26, 1.6
	l.Parent = root
	m.Parent = parent or Ctx.Live
	m:AddTag("Rig")
	c:AddTag("Interact")
	c:AddTag("Merchant")
	local deck, stock = { "blade", "stone", "relic", "flask" }, { "jars" }
	for _ = 1, 3 do
		table.insert(stock, table.remove(deck, math.random(#deck)))
	end
	table.insert(stock, "salve")
	traders[c] = stock
	return m, c
end
local caravan = {}
function World.merchants(n)
	for _, m in caravan do
		m:Destroy()
	end
	table.clear(caravan)
	local spots = {}
	for _, s in CS:GetTagged("MerchantSpot") do
		if s:IsDescendantOf(workspace.World) then
			table.insert(spots, s)
		end
	end
	for _ = 1, math.min(n, #spots) do
		local s = table.remove(spots, math.random(#spots))
		table.insert(caravan, (World.trader(s.CFrame)))
	end
end

------------------------------------------------------------------- rites: optional fights with a known prize
local rites, riteGen = {}, 0
local PARTS = {
	trial = function(add, c)
		add(Vector3.new(0.9, 9, 0.9), CFrame.new(-3.4, 4.5, 0), "wood") add(Vector3.new(0.9, 9, 0.9), CFrame.new(3.4, 4.5, 0), "wood")
		add(Vector3.new(9, 0.9, 1.2), CFrame.new(0, 9.2, 0), "wood")
		add(Vector3.new(2.6, 2.4, 2.6), CFrame.new(0, 6.8, 0), "gold") add(Vector3.new(3.4, 0.6, 3.4), CFrame.new(0, 5.4, 0), "gold")
		add(Vector3.new(0.8, 0.9, 0.8), CFrame.new(0, 4.8, 0), c)
	end,
	pact = function(add, c)
		add(Vector3.new(5, 2.6, 3), CFrame.new(0, 1.3, 0), "dark") add(Vector3.new(5.8, 0.5, 3.8), CFrame.new(0, 2.8, 0), "stone")
		add(Vector3.new(3, 0.3, 1.6), CFrame.new(0, 3.1, 0), c)
		for s = -1, 1, 2 do
			add(Vector3.new(0.8, 6.5, 0.8), CFrame.new(s * 4.2, 3.2, 0) * CFrame.Angles(0, 0, s * -0.22), "dark")
			add(Vector3.new(0.6, 0.9, 0.6), CFrame.new(s * 3.5, 6.8, 0), c)
		end
	end,
	grave = function(add, c)
		add(Vector3.new(6.5, 1.4, 9), CFrame.new(0, 0.7, 0), "stone") add(Vector3.new(5.4, 0.8, 7.8), CFrame.new(0, 1.8, 0) * CFrame.Angles(0, 0.08, 0), "dark")
		add(Vector3.new(4.6, 7, 1), CFrame.new(0, 3.5, -5) * CFrame.Angles(-0.08, 0, 0), "stone")
		add(Vector3.new(0.5, 3.4, 0.3), CFrame.new(0, 4.4, -4.35), c) add(Vector3.new(1.9, 0.5, 0.3), CFrame.new(0, 5, -4.35), c)
	end,
	light = function(add, c)
		add(Vector3.new(4.4, 1, 4.4), CFrame.new(0, 0.5, 0), "stone") add(Vector3.new(2, 4.4, 2), CFrame.new(0, 3, 0), "stone")
		add(Vector3.new(3.4, 0.6, 3.4), CFrame.new(0, 5.4, 0), "gold") add(Vector3.new(1.7, 1.7, 1.7), CFrame.new(0, 6.8, 0) * CFrame.Angles(0.6, 0.78, 0.6), c)
	end,
	thief = function(add, c)
		add(Vector3.new(3.2, 2.6, 2.8), CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0.4, 0), "wood") add(Vector3.new(1.4, 0.8, 1.4), CFrame.new(0, 3, 0) * CFrame.Angles(0, 0.4, 0), "wood")
		for i = 1, 7 do
			add(Vector3.new(0.7, 0.35, 0.7), CFrame.new(math.cos(i) * 2.6, 0.3, math.sin(i) * 2.3) * CFrame.Angles(0.3 * i, i, 0), c)
		end
	end,
}
local TONE = { wood = Color3.fromRGB(98, 70, 52), gold = Color3.fromRGB(236, 188, 96), stone = Color3.fromRGB(134, 138, 152), dark = Color3.fromRGB(52, 50, 66) }
local function buildRite(id, pos)
	local def = D.Rites[id]
	local m = Instance.new("Model")
	m.Name = "Rite"
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.random() * 6.28, 0)
	local function add(size, off, color, tr, solid)
		local p = Instance.new("Part")
		local neon = typeof(color) == "Color3"
		p.Size, p.CFrame = size, cf * off
		p.Color = if neon then color:Lerp(Color3.new(), 0.3) else TONE[color]
		p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		p.Anchored, p.CanTouch, p.CanCollide, p.Transparency = true, false, solid ~= false, tr or 0
		p.CanQuery = p.CanCollide
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = m
		return p
	end
	local base = add(Vector3.new(0.9, 21, 21), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2), "stone")
	base.Shape = Enum.PartType.Cylinder
	local edge = add(Vector3.new(0.7, 21.8, 21.8), CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2), def.color, 0, false)
	edge.Shape = Enum.PartType.Cylinder
	PARTS[id](add, def.color)
	local beam = add(Vector3.new(150, 1.6, 1.6), CFrame.new(0, 82, 0) * CFrame.Angles(0, 0, math.pi / 2), def.color, 0.6, false)
	beam.Shape, beam.CastShadow, beam.Name = Enum.PartType.Cylinder, false, "Beam"
	local core = add(Vector3.new(4, 4, 4), CFrame.new(0, 3, 0), "stone", 1, false)
	core.Name = "Core"
	core:SetAttribute("Kind", "rite")
	core:SetAttribute("Rite", id)
	core:SetAttribute("Label", def.label)
	core:SetAttribute("Info", def.info)
	core:SetAttribute("Status", "")
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness = def.color, 26, 1.4
	l.Parent = core
	m.Parent = Ctx.Live
	core:AddTag("Interact")
	core:AddTag("Rite")
	return { id = id, def = def, model = m, core = core, beam = beam, pos = pos, gen = riteGen }
end

function World.buildRites()
	World.clearRites()
	local deck = { "trial", "pact", "grave", "light", "thief", "trial", "grave", "light", "pact" }
	local from = World.landing or Vector3.zero
	local rng = Random.new()
	local over = OverlapParams.new()
	over.FilterType = Enum.RaycastFilterType.Include
	over.FilterDescendantsInstances = { workspace.World }
	for i = 1, #deck do
		local id = table.remove(deck, rng:NextInteger(1, #deck))
		for try = 1, 260 do
			-- two of them always wait within easy reach of the start
			local a, d = rng:NextNumber(0, 6.28), if i <= 2 then rng:NextNumber(150, 420) else rng:NextNumber(300, 1550)
			local x, z = math.cos(a) * d + (if i <= 2 then from.X else 0), math.sin(a) * d + (if i <= 2 then from.Z else 0)
			local g = Ctx.terrain(x, z)
			local fine = g.Y > 4
			for k = 0, 3 do
				local q = Ctx.terrain(x + math.cos(k * 1.57) * 10, z + math.sin(k * 1.57) * 10)
				fine = fine and math.abs(q.Y - g.Y) < 2.6
			end
			for _, poi in World.places do
				fine = fine and (Vector3.new(poi.x, 0, poi.z) - Vector3.new(x, 0, z)).Magnitude > poi.r + 28
			end
			for _, r in rites do
				fine = fine and flat(r.pos - g).Magnitude > (if try > 180 then 120 else 380)
			end
			if fine then
				for _, p in workspace:GetPartBoundsInRadius(g + Vector3.new(0, 7, 0), 13, over) do
					if p.Position.Y + p.Size.Y / 2 > g.Y + 1.4 then
						fine = false
						break
					end
				end
			end
			if fine then
				table.insert(rites, buildRite(id, g))
				break
			end
		end
	end
	return #rites
end

function World.clearRites()
	riteGen += 1
	for _, r in rites do
		r.model:Destroy()
	end
	rites = {}
end

local WAVES = {
	trial = { { "Husk", "Husk", "Husk" }, { "Harpooner", "Husk", "Husk", "Cantor" }, { "Knight", "Knight", "Husk" } },
	pact = { { "Harpooner", "Harpooner", "Knight" }, { "Knight", "Knight", "Cantor" }, { "Brute", "Knight", "Cantor" } },
	light = { { "Husk", "Husk" }, { "Husk", "Husk", "Harpooner" }, { "Husk", "Knight" }, { "Husk", "Husk" }, { "Cantor", "Husk" } },
}
local function around(pos, r)
	local out = {}
	for _, p in Ctx.Hero.living() do
		if flat(p.root.Position - pos).Magnitude < r then
			table.insert(out, p)
		end
	end
	return out
end
function World.startRite(p, core)
	local r
	for _, q in rites do
		if q.core == core then
			r = q
		end
	end
	if not r or r.live or r.done or (state:GetAttribute("Stage") or 0) >= 4 then
		return
	end
	r.live = true
	core:RemoveTag("Interact")
	r.beam.Transparency = 0.25
	Ctx.Hero.anim(p, "Interact", 1, 0, true)
	Ctx.fx("riteStart", r.id, r.pos)
	local camp = { alive = 0 }
	local mine = {}
	local function status(str)
		core:SetAttribute("Status", str)
	end
	local function spawnSet(set, hp)
		local extra = math.max(0, #around(r.pos, 120) - 1)
		for i = 1, #set + extra do
			local a = 6.28 * i / (#set + extra) + math.random() * 0.4
			local at = Ctx.terrain(r.pos.X + math.cos(a) * 19, r.pos.Z + math.sin(a) * 19)
			camp.alive += 1
			local e = Ctx.Foes_.spawn(set[(i - 1) % #set + 1], at, { camp = camp, rise = true, hp = hp })
			e.engaged = now() + 20
			table.insert(mine, e)
			task.wait(0.12)
		end
	end
	local idle = 0
	local function ok()
		if #around(r.pos, 130) == 0 then
			idle += 0.25
		else
			idle = 0
		end
		return r.gen == riteGen and idle < 7 and (state:GetAttribute("Stage") or 0) < 4 and state:GetAttribute("Phase") == "day"
	end
	local function clearWave()
		while camp.alive > 0 do
			if not ok() then
				return false
			end
			task.wait(0.25)
		end
		return true
	end
	task.spawn(function()
		task.wait(0.8)
		local won = true
		if r.id == "trial" or r.id == "pact" then
			for i, set in WAVES[r.id] do
				status(("Wave %d of 3"):format(i))
				if r.id == "pact" then
					for _, q in around(r.pos, 130) do
						q.pactUntil = math.huge
					end
				end
				spawnSet(set)
				won = clearWave()
				if not won then break end
				task.wait(0.7)
			end
		elseif r.id == "grave" then
			status("Slay the Sealkeeper")
			spawnSet({ "Sealkeeper" }, 1.1)
			won = clearWave()
		elseif r.id == "light" then
			local held, wave, nextW = 0, 0, 0
			while held < 25 do
				if not ok() then won = false break end
				if held >= nextW and wave < 5 then
					wave += 1
					nextW = wave * 5
					task.spawn(spawnSet, WAVES.light[wave], 0.8)
				end
				local inside = #around(r.pos, 15) > 0
				if inside then
					held += 0.25
				end
				status(if inside then ("Hold the light  %d"):format(math.ceil(25 - held)) else "Return to the light")
				task.wait(0.25)
			end
		else
			local e = Ctx.Foes_.spawn("Thief", Ctx.ground(r.pos + Vector3.new(6, 0, 0)), { camp = camp, rise = true })
			camp.alive = 1
			table.insert(mine, e)
			local t0 = now()
			while camp.alive > 0 do
				status(("Catch the thief  %d"):format(math.ceil(40 - (now() - t0))))
				if now() - t0 > 40 or r.gen ~= riteGen or (state:GetAttribute("Stage") or 0) >= 4 then
					won = false
					break
				end
				task.wait(0.25)
			end
		end
		local sworn = r.id ~= "pact"
		for _, x in rites do
			sworn = sworn or x ~= r and x.live and x.id == "pact"
		end
		for _, q in if sworn then {} else Ctx.Players do
			q.pactUntil = 0
		end
		if r.gen ~= riteGen then
			return
		end
		r.live, r.done = false, true
		status("")
		core:RemoveTag("Rite")
		r.beam:Destroy()
		-- the light rite scatters what is left; a failed rite takes its foes with it
		for _, e in mine do
			if e.hp > 0 then
				if r.id == "light" and won then
					Ctx.Foes_.hurt(e, 1e6, 0, nil, {})
				else
					Ctx.Foes_.remove(e)
				end
			end
		end
		if not won then
			Ctx.fx("riteLost", r.def.title, r.pos)
			return
		end
		Ctx.fx("riteWon", r.id, r.pos)
		local near = around(r.pos, 170)
		local tolls = ({ trial = 80, pact = 200, grave = 150, light = 60, thief = 60 })[r.id]
		for _, q in near do
			Ctx.count(q, "rites")
			Ctx.fxTo(q.plr, "tolls", Ctx.Hero.gain(q, tolls))
			if r.id == "light" and q.level < D.Run.maxLevel then
				q.level += 1
				Ctx.Hero.recalc(q, true)
				Ctx.fx("levelup", q.root, q.level)
			end
		end
		if r.id == "trial" or r.id == "pact" then
			local title = r.def.title:sub(1, 1) .. r.def.title:sub(2):lower()
			Ctx.Loot.echo(r.pos + Vector3.new(0, 0, 9), if r.id == "pact" then 3 else 2, "relic", nil, title)
			if r.id == "pact" then
				Ctx.Loot.echo(r.pos + Vector3.new(0, 0, -9), 3, "arms", nil, title)
			end
		end
		if r.id == "thief" then
			World.dropWeapons((if r.id == "thief" and mine[1].root.Parent then mine[1].root.Position else r.pos + Vector3.new(0, 0, 13)), 3)
		end
	end)
end

-- crates and jars burst when swung at
function World.smash(center, r)
	for _, c in CS:GetTagged("Smash") do
		if c.CanCollide and (c.Position - center).Magnitude < r + 2 then
			c.CanCollide = false
			c.CanQuery = false
			c:SetAttribute("Broken", true)
			Ctx.fx("smash", c.Position, c.Color)
			c.Transparency = 1
		end
	end
end

------------------------------------------------------------------- camps: only awake when someone is near
local camps = {}
-- night: the field tonight's guardian will use, left empty
function World.buildCamps(day, night)
	camps = {}
	local bosses = table.clone(D.FieldBosses)
	for id, poi in World.places do
		local pack = D.Packs[poi.kind]
		local mobs = table.clone(if pack then pack[math.random(#pack)] else poi.mobs)
		if poi.kind == "field" and id ~= night then
			if #bosses == 0 then
				bosses = table.clone(D.FieldBosses)
			end
			mobs = { table.remove(bosses, math.random(#bosses)) }
			if day == 2 then
				table.insert(mobs, "Husk") table.insert(mobs, "Husk")
			end
		end
		if #mobs > 0 then
			if day == 2 and poi.big then
				table.insert(mobs, if poi.tier >= 2 then "Brute" else "Knight")
			end
			if poi.elite then
				table.insert(mobs, 1, poi.elite)
			end
			local gift = Ctx.Loot.gifts[id]
			local ground = if poi.h then poi.h else Ctx.terrain(poi.x, poi.z).Y
			table.insert(camps, { id = id, pos = Vector3.new(poi.x, 0, poi.z), r = poi.r * 0.62, mobs = mobs, wake = poi.r + 120, alive = 0, gift = gift and gift[1], el = gift and gift[2], tier = poi.tier, lord = poi.elite ~= nil or poi.kind == "field", spots = poi.spots, lair = poi.lair, y = ground })
		end
	end
	-- wanderers between the landmarks
	local rng = Random.new()
	local tries = 0
	local n = 0
	while n < 42 and tries < 900 do
		tries += 1
		local a, d = rng:NextNumber(0, 6.28), rng:NextNumber(230, 1720)
		local pos = Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
		local g = Ctx.terrain(pos.X, pos.Z)
		local clear = g.Y > 4 and (not World.landing or flat(World.landing - pos).Magnitude > 170)
		for _, c in camps do
			if (c.pos - pos).Magnitude < c.r + 90 then
				clear = false
			end
		end
		if clear then
			n += 1
			local set = D.Packs.roam[rng:NextInteger(1, #D.Packs.roam)]
			table.insert(camps, { pos = pos, r = 14, mobs = table.clone(set), wake = 150, alive = 0 })
		end
	end
end

function World.resetLoot()
	table.clear(opened)
	Seals.reset()
	for d in table.clone(drops) do
		drops[d] = nil
		d:Destroy()
	end
	Ctx.Loot.sweep(true)
	Ctx.Loot.chests()
	for _, c in CS:GetTagged("Chest") do
		c:SetAttribute("Open", false)
		c:AddTag("Interact")
	end
	for _, c in CS:GetTagged("Smash") do
		c.CanCollide, c.CanQuery, c.Transparency = true, true, 0
		c:SetAttribute("Broken", false)
	end
end

local function wake(c)
	c.awake = true
	for i, kind in c.mobs do
		local a, d = 6.28 * i / #c.mobs + math.random(), c.r * (0.35 + 0.6 * math.random())
		local pos
		if D.Enemies[kind].elite and c.lair then
			pos = Ctx.floor(Vector3.new(c.pos.X, c.y, c.pos.Z) + c.lair)
		elseif c.spots and not D.Enemies[kind].elite then
			local s = c.spots[(i - 1) % #c.spots + 1]
			pos = Ctx.floor(Vector3.new(c.pos.X + math.random(-3, 3), c.y, c.pos.Z + math.random(-3, 3)) + s)
		else
			d = if D.Enemies[kind].elite then 5 else d
			pos = Ctx.terrain(c.pos.X + math.cos(a) * d, c.pos.Z + math.sin(a) * d)
		end
		if pos.Y > -1 then
			c.alive += 1
			Ctx.Foes_.spawn(kind, pos, { camp = c })
		end
		task.wait()
	end
end

-- whoever breaks the heart of a dream takes something out of it
function World.boon(who, pos)
	local s = D.Realm.Shifts[World.shift]
	local b = s and s.boon
	for _, p in if b then who else {} do
		if p.boon or not p.root or flat(p.root.Position - pos).Magnitude > 320 then
			continue
		end
		p.boon = true
		if b.forge then
			World.refine(p, 4)
		else
			table.insert(p.relics, { id = "boon", stat = b.stat, v = b.v })
			Ctx.Hero.recalc(p, true)
		end
		Ctx.Hero.push(p)
		Ctx.fx("levelup", p.root, p.level)
		task.delay(3.6, Ctx.fxTo, p.plr, "banner", b.name:upper(), b.desc, "gold")
	end
end

local acc, tick_ = 0, 0
function World.step(dt)
	acc += dt
	if acc < 0.5 then
		return
	end
	acc = 0
	tick_ += 1
	if state:GetAttribute("Phase") ~= "day" then
		return
	end
	-- the tide burns anyone outside it
	local c, r = World.tide()
	local bite = if (state:GetAttribute("Stage") or 0) >= 3 then D.Run.tideNight else D.Run.tideDamage
	for _, p in Ctx.Hero.living() do
		p.outside = not p.test and flat(p.root.Position - c).Magnitude > r
		if p.outside then
			Ctx.Hero.hurt(p, p.max * bite * 0.5, { pure = true })
		end
	end
	if state:GetAttribute("BossUp") or (state:GetAttribute("Stage") or 0) >= 4 then
		return
	end
	local living = Ctx.Hero.living()
	for _, camp in camps do
		local near = math.huge
		for _, p in living do
			near = math.min(near, flat(p.root.Position - camp.pos).Magnitude)
		end
		if not camp.awake and not camp.done and near < camp.wake then
			task.spawn(wake, camp)
		elseif camp.awake and near > camp.wake + 110 and not camp.done then
			-- fold the survivors away; they come back if someone returns
			local left = {}
			for _, e in table.clone(Ctx.Foes) do
				if e.camp == camp then
					table.insert(left, e.kind)
					Ctx.Foes_.remove(e)
				end
			end
			camp.mobs, camp.alive, camp.awake = left, 0, false
			camp.done = #left == 0
		elseif camp.awake and camp.alive <= 0 and not camp.done and tick_ > 4 then
			camp.done = true
			if camp.id then
				local pl = World.places[camp.id]
				if pl and (pl.big or pl.kind == "field") then
					Ctx.fx("cleared", pl.title, camp.pos)
				end
				if camp.gift and not camp.lord then -- no captain held it: the place itself gives something up
					Ctx.Loot.echo(Ctx.floor(Vector3.new(camp.pos.X, camp.y + 4, camp.pos.Z)), pl.tier, camp.gift, camp.el, D.Gifts[camp.gift].name)
				end
				if pl and pl.boon then
					World.boon(living, camp.pos)
				end
				for _, q in living do
					if flat(q.root.Position - camp.pos).Magnitude < 220 then
						local pay = if pl and (pl.big or pl.kind == "field") then 120 * pl.tier else 50
						Ctx.count(q, "places")
						Ctx.fxTo(q.plr, "tolls", Ctx.Hero.gain(q, pay), q.root.Position)
						if pl and not pl.big and pl.kind ~= "field" and pl.kind ~= "font" then
							Ctx.Loot.item(q, 1, q.root.Position)
						end
					end
				end
			end
		end
	end
end

return World
