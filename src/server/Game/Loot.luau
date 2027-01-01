-- Rewards. A fallen captain or guardian leaves an echo for each hero: a light only they can see, holding three gifts to choose from.
-- Also what each place gives, the chests that are worth opening, and what comes out of them.
local Ctx = require(script.Parent.Ctx)
local CS = game:GetService("CollectionService")
local D, now, flat = Ctx.D, Ctx.now, Ctx.flat
local state = game:GetService("ReplicatedStorage"):WaitForChild("RunState")
local Loot = {}
Ctx.Loot = Loot

local function pickOf(list)
	return list[math.random(#list)]
end
local function shuffle(t)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

------------------------------------------------------------------- rolling
local ELS = { "Ember", "Frost", "Storm", "Blood" }
local COLD = { Ember = "Cindered ", Frost = "Rimebound ", Storm = "Stormcalled ", Blood = "Bleeding " }
-- tier: 1 a camp, 2 a captain, 3 a great place or the first night, 4 the second night
function Loot.weapon(tier, o)
	o = o or {}
	local day = state:GetAttribute("Day") or 1
	local luck = math.random() + (tier - 1) * 0.17 + (day - 1) * 0.12 + (o.luck or 0)
	local rarity = if luck > 1.14 then 4 elseif luck > 0.8 then 3 elseif luck > 0.32 then 2 else 1
	rarity = math.max(rarity, o.least or 1)
	local id = o.id
	if not id then
		-- the pool: every weapon that can be found this fine; ones the hero can really use come up far more often
		local pool, sum = {}, 0
		for _, k in D.Arms do
			local w = D.Weapons[k]
			if w.rare <= rarity and not (o.not_ and o.not_[k]) then
				local fit = if o.hero then D.fits(o.hero, k) else 0.8
				local n = if o.suits then (if fit > 0.86 then 1 else 0) elseif fit > 0.9 then 2.4 elseif fit > 0.72 then 1 else 0.35
				n *= if w.rare >= 3 then 1.7 else 1 -- a famous blade should not be a rumour
				if n > 0 then
					sum += n
					table.insert(pool, { k, n })
				end
			end
		end
		local at = math.random() * sum
		for _, x in pool do
			at -= x[2]
			id = x[1]
			if at <= 0 then
				break
			end
		end
	end
	local def = D.Weapons[id]
	local w = { type = id, rarity = rarity, name = def.name, marks = {} }
	w.element = def.el or o.el or (if rarity >= 3 and math.random() < 0.5 or rarity == 2 and math.random() < 0.2 then pickOf(ELS) else nil)
	if w.element and not def.el then
		w.name = COLD[w.element] .. w.name
	end
	-- marks: one on a rare weapon, two on an epic, three on a legendary
	local bag = shuffle(table.clone(D.MarkList))
	for i = 1, rarity - 1 do
		table.insert(w.marks, { id = bag[i], r = math.clamp(rarity - 1 - (if math.random() < 0.4 then 1 else 0), 1, 3) })
	end
	return w
end
local function rankFor(tier, luck) -- how strongly a relic rings
	local x = math.random() + (tier - 1) * 0.18 + ((state:GetAttribute("Day") or 1) - 1) * 0.12 + luck
	return if x > 1.16 then 3 elseif x > 0.72 then 2 else 1
end
-- a relic the hero does not have yet, or a stronger one of a kind they do
function Loot.relic(p, tier, taken)
	local mine = {}
	for _, r in p.relics do
		mine[r.id] = math.max(mine[r.id] or 0, r.rank or 1)
	end
	local luck = Ctx.Hero.relic(p, "luck")
	local pool, sum = {}, 0
	local rank = rankFor(tier, luck)
	for _, r in D.Relics do
		if taken[r.id] or r.hero and r.hero ~= p.hero or mine[r.id] and (r.one or mine[r.id] >= rank) then
			continue
		end
		local n = if r.hero then (if tier >= 2 then 3 else 0.6) elseif r.fit and table.find(r.fit, p.hero) then 2 elseif r.fit then 0.7 else 1
		sum += n
		table.insert(pool, { r, n })
	end
	if #pool == 0 then
		return nil
	end
	local at, got = math.random() * sum, nil
	for _, x in pool do
		at -= x[2]
		got = x[1]
		if at <= 0 then
			break
		end
	end
	taken[got.id] = true
	return { k = "relic", id = got.id, rank = if got.one then 2 else rank, up = mine[got.id] ~= nil }
end
function Loot.boon(p, tier, taken)
	local pool = {}
	for _, b in D.Boons do
		if not taken["b" .. b.id] and not (b.id == "level" and p.level >= D.Run.maxLevel) then
			table.insert(pool, b)
		end
	end
	local b = pickOf(pool)
	taken["b" .. b.id] = true
	return { k = "boon", id = b.id, rank = rankFor(tier, Ctx.Hero.relic(p, "luck")) }
end
-- three gifts for this hero
function Loot.roll(p, kind, tier, el, avoid)
	local out, taken = {}, {}
	for _, o in avoid or {} do
		taken[if o.k == "boon" then "b" .. o.id else o.id] = true
	end
	local luck = Ctx.Hero.relic(p, "luck")
	local function arm(suits)
		local w = Loot.weapon(tier, { hero = p.hero, suits = suits, el = if math.random() < 0.7 then el else nil, not_ = taken, least = math.min(3, tier - 1), luck = luck })
		taken[w.type] = true
		return { k = "arm", w = w }
	end
	local plan = if kind == "arms" then { "arm!", "arm", "arm" } elseif kind == "relic" then { "relic", "relic", "relic" } elseif kind == "boon" then { "boon", "boon", "boon" } else { "arm!", "relic", if math.random() < 0.5 then "boon" else "relic" }
	for _, what in plan do
		table.insert(out, if what == "arm!" then arm(true) elseif what == "arm" then arm(false) elseif what == "relic" then Loot.relic(p, tier, taken) or Loot.boon(p, tier, taken) else Loot.boon(p, tier, taken))
	end
	return out
end

------------------------------------------------------------------- choosing
local echoes = {} -- [part] = { p, offer }
local function pack(w)
	local marks = {}
	for _, m in w.marks or {} do
		table.insert(marks, m.id .. m.r)
	end
	return { type = w.type, rarity = w.rarity, element = w.element or "", name = w.name, marks = table.concat(marks, ",") }
end
function Loot.show(p)
	local o = p.offers and p.offers[1]
	if not o then
		return
	end
	if p.dream then -- still in the air: not now
		if not p.showing then
			p.showing = true
			task.delay(1, function()
				p.showing = false
				Loot.show(p)
			end)
		end
		return
	end
	local cards = {}
	for i, g in o.opts do
		cards[i] = if g.k == "arm" then { k = "arm", w = pack(g.w) } else { k = g.k, id = g.id, rank = g.rank, up = g.up }
	end
	Ctx.fxTo(p.plr, "reward", o.title, cards, p.rerolls, #p.offers)
end
-- put a choice in front of a hero now
function Loot.offer(p, kind, tier, title, el)
	p.offers = p.offers or {}
	table.insert(p.offers, { kind = kind, tier = tier, el = el, title = title, opts = Loot.roll(p, kind, tier, el) })
	if #p.offers == 1 then
		Loot.show(p)
	end
end
function Ctx.Hero.offer(p, title)
	Loot.offer(p, "relic", 2, title or "Relics")
end
local Act = Ctx.Hero.Act
function Act.relic(p, i)
	local o = p.offers and p.offers[1]
	local g = o and type(i) == "number" and o.opts[i]
	if not g or not p.alive then
		return
	end
	table.remove(p.offers, 1)
	if o.inst then
		Loot.gone(o.inst)
	end
	local Hero = Ctx.Hero
	if g.k == "arm" then
		local old = Hero.take(p, g.w)
		Ctx.fx("pickup", p.root, g.w.rarity, g.w.name)
		if old and old.rarity > 1 and not p.hall then
			Ctx.World.drop(p.root.Position + p.root.CFrame.LookVector * 4, old)
		end
	elseif g.k == "relic" then
		local r = D.RelicById[g.id]
		for k = #p.relics, 1, -1 do -- a stronger one takes the place of the weaker
			if p.relics[k].id == g.id then
				table.remove(p.relics, k)
			end
		end
		table.insert(p.relics, { id = r.id, stat = r.stat, v = D.relicAmount(r, g.rank), rank = g.rank })
		Hero.recalc(p, true)
		if r.stat == "flasks" then
			p.flasks += 1
		end
		Ctx.fxTo(p.plr, "relicGot", r.id)
	else
		local b = D.BoonById[g.id]
		if b.level then
			p.level = math.min(D.Run.maxLevel, p.level + 1)
			Hero.recalc(p, true)
			Ctx.fx("levelup", p.root, p.level)
		elseif b.tolls then
			Ctx.fxTo(p.plr, "tolls", Hero.gain(p, b.tolls[g.rank]))
		else
			table.insert(p.relics, { id = "boon_" .. b.id, stat = b.stat, v = b.v[g.rank] })
			Hero.recalc(p, true)
			if b.stat == "flasks" then
				p.flasks += 1
			elseif b.stat == "pool" then
				p.mana = p.maxMana
			end
			Ctx.fx("levelup", p.root, 0)
		end
		Ctx.fxTo(p.plr, "note", b.name .. ".  " .. D.boonText(b, g.rank), D.Gifts.boon.color)
	end
	if o.inst then
		Ctx.count(p, "echoes")
	end
	Hero.push(p)
	if p.offers[1] then
		task.delay(0.5, function()
			if p.offers and p.offers[1] then
				Loot.show(p)
			end
		end)
	end
end
function Act.reroll(p)
	local o = p.offers and p.offers[1]
	if o and p.rerolls > 0 then
		p.rerolls -= 1
		o.opts = Loot.roll(p, o.kind, o.tier, o.el, o.opts)
		Ctx.Hero.push(p)
		Loot.show(p)
	end
end
local lay
function Act.later(p) -- closed without choosing: the echo waits where it is, and anything else becomes one
	for _, o in p.offers or {} do
		if not (o.inst and o.inst.Parent) and p.root then
			lay(p, p.root.Position + p.root.CFrame.LookVector * 5, o)
		end
	end
	p.offers = {}
end

------------------------------------------------------------------- echoes in the world
function Loot.gone(inst)
	if echoes[inst] then
		echoes[inst] = nil
		inst:Destroy()
	end
end
-- one light for one hero. e = { kind, tier, el, title }, and `opts` once it has been listened to
function lay(p, pos, e)
	local at = Ctx.ground(pos + Vector3.new(0, 3, 0))
	local s = Instance.new("Part")
	s.Name = "Echo"
	s.Size, s.Transparency = Vector3.new(3, 4, 3), 1
	s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch = true, false, false, false
	s.Position = at + Vector3.new(0, 3, 0)
	s:SetAttribute("Kind", "echo")
	s:SetAttribute("For", p.plr.UserId)
	s:SetAttribute("Gift", e.kind)
	s:SetAttribute("Tier", e.tier)
	s:SetAttribute("Label", "Listen to the echo")
	s:SetAttribute("Info", D.Gifts[e.kind].desc)
	s.Parent = Ctx.Live
	echoes[s] = { p = p, kind = e.kind, tier = e.tier, el = e.el, title = e.title, offer = if e.opts then e else nil }
	e.inst = s
	s:AddTag("Interact")
end
function Loot.echo(pos, tier, kind, el, title)
	local near = {}
	for _, p in Ctx.Players do
		if p.root and not p.hall and not p.test and (p.root.Position - pos).Magnitude < 700 then
			table.insert(near, p)
		end
	end
	for i, p in near do
		local a = 6.28 * i / #near
		lay(p, pos + (if #near > 1 then Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4) else Vector3.zero), { kind = kind, tier = tier, el = el, title = title or D.Gifts[kind].name })
	end
end
function Loot.listen(p, inst)
	local e = echoes[inst]
	if not e or e.p ~= p then
		return
	end
	if p.offers and p.offers[1] then
		Loot.show(p)
		return
	end
	e.offer = e.offer or { kind = e.kind, tier = e.tier, el = e.el, title = e.title, inst = inst, opts = Loot.roll(p, e.kind, e.tier, e.el) }
	p.offers = p.offers or {}
	table.insert(p.offers, e.offer)
	Ctx.Hero.anim(p, "Interact", 1, 0, true)
	Loot.show(p)
end
-- nothing is ever lost: what was left lying about is offered when the day ends
function Loot.sweep(keep)
	for inst, e in table.clone(echoes) do
		echoes[inst] = nil
		inst:Destroy()
		if keep and e.p.plr.Parent and e.p.alive then
			local o = e.offer
			if o then
				o.inst = nil
				if not (e.p.offers and table.find(e.p.offers, o)) then
					e.p.offers = e.p.offers or {}
					table.insert(e.p.offers, o)
					if #e.p.offers == 1 then
						Loot.show(e.p)
					end
				end
			else
				Loot.offer(e.p, e.kind, e.tier, e.title, e.el)
			end
		end
	end
end

------------------------------------------------------------------- what each place gives
-- drawn once a run and shown on the map, so a route can be planned
function Loot.deal()
	Loot.gifts = {}
	local out = {}
	local ids = {}
	for id, poi in Ctx.World.places do
		if poi.big or poi.kind == "field" or poi.kind == "rise" or poi.kind == "ruin" then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	shuffle(ids)
	local wheel = { "arms", "relic", "boon", "arms", "relic" }
	local n = 0
	for _, id in ids do
		local poi = Ctx.World.places[id]
		local g
		if poi.kind == "field" or poi.kind == "castle" then
			g = { "mixed" }
		else
			n += 1
			g = { wheel[(n - 1) % #wheel + 1] }
			if g[1] == "arms" then
				g[2] = pickOf(ELS)
			end
		end
		Loot.gifts[id] = g
		table.insert(out, id .. ":" .. g[1] .. ":" .. (g[2] or ""))
	end
	state:SetAttribute("Gifts", table.concat(out, ";"))
end

------------------------------------------------------------------- chests: a few each day, and worth the walk
local homes = {} -- [chest part] = the model it belongs to and where that lived
function Loot.chests()
	local all = {}
	for c, h in homes do
		if h.parent.Parent then
			h.model.Parent = h.parent
		end
		homes[c] = nil
	end
	for _, c in CS:GetTagged("Chest") do
		if c:IsDescendantOf(workspace) then
			table.insert(all, c)
		end
	end
	shuffle(all)
	table.sort(all, function(a, b) -- the finer ones stay
		return (a:GetAttribute("Tier") or 1) + (a:GetAttribute("Luck") or 0) > (b:GetAttribute("Tier") or 1) + (b:GetAttribute("Luck") or 0)
	end)
	for i, c in all do
		if i > D.ChestsPerDay then
			local m = c.Parent
			if m and m:IsA("Model") and m.PrimaryPart == c then
				homes[c] = { model = m, parent = m.Parent }
				m.Parent = nil
			end
		end
	end
end
function Loot.item(p, n, pos)
	for _ = 1, n or 1 do
		local id = pickOf(D.ItemOrder)
		for _ = 1, 6 do -- prefer something there is room for
			local room = #p.pouch < D.Pouch.slots
			for _, s in p.pouch do
				room = if s.id == id then s.n < D.Pouch.stack else room
			end
			if room then
				break
			end
			id = if #p.pouch > 0 and math.random() < 0.7 then pickOf(p.pouch).id else pickOf(D.ItemOrder)
		end
		if Ctx.Hero.pocket(p, id) then
			Ctx.fxTo(p.plr, "item", id, pos)
		else
			Ctx.fxTo(p.plr, "tolls", Ctx.Hero.gain(p, 30), pos)
		end
	end
end
function Loot.chest(inst)
	local tier = inst:GetAttribute("Tier") or 1
	local at = inst.Position + inst.CFrame.LookVector * -5
	for _, q in Ctx.Players do
		if q.root and not q.hall and (q.root.Position - inst.Position).Magnitude < 200 then
			Ctx.fxTo(q.plr, "tolls", Ctx.Hero.gain(q, 60 * tier), inst.Position)
			Loot.item(q, 2, inst.Position)
		end
	end
	if tier >= 2 or math.random() < 0.5 then
		Ctx.World.dropWeapons(at, tier)
	end
end

return Loot
