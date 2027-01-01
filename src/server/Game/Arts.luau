-- What each weapon art does, and everything that can come out of the pouch. Hero hands over the tools it fights with.
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local now, flat = Ctx.now, Ctx.flat

return function(Hero, kit, Art)
	local swing, shoot, later, aimDir, aimPoint, nearest, eachFoe = kit.swing, kit.shoot, kit.later, kit.aimDir, kit.aimPoint, kit.nearest, kit.eachFoe
	local function facing(p)
		return flat(p.root.CFrame.LookVector).Unit
	end
	local function hit(p, e, mult, poise, o) -- a blow that is part of an art
		o = o or {}
		o.art = true
		Ctx.Foes_.hurt(e, Hero.damageFor(p, mult * (1 + Hero.relic(p, "art")), e), poise * (1 + Hero.relic(p, "poise")), p, o)
	end
	local function friends(p, r)
		local out = {}
		for _, q in Hero.living() do
			if (q.root.Position - p.root.Position).Magnitude < r then
				table.insert(out, q)
			end
		end
		return out
	end
	local function drag(e, to, dur) -- small foes only: the great ones stay where they are
		if e.big or e.def.boss or e.def.dummy or e.hp <= 0 then
			return
		end
		local from = e.root.Position
		local goal = to + (if flat(from - to).Magnitude > 0.5 then flat(from - to).Unit * (4 + e.rad) else Vector3.zero)
		if to.Y - Ctx.floor(goal).Y > 11 then -- no ground out there: right up to the one who pulls
			goal = to
		end
		local mine = {} -- the last one to pull has it
		e.pull = mine
		task.spawn(function()
			local n = math.max(3, math.floor(dur / 0.035))
			for i = 1, n do
				if e.hp <= 0 or not e.root.Parent or e.pull ~= mine then
					return
				end
				local at = Ctx.ground(from:Lerp(goal, (i / n) ^ 0.6) + Vector3.new(0, 2, 0))
				e.model:PivotTo(CFrame.new(at + Vector3.new(0, e.foot, 0)) * e.root.CFrame.Rotation)
				task.wait(0.035)
			end
		end)
	end
	Hero.drag = drag
	local function lightning(p, e, mult, poise)
		Ctx.fx("zap", e.root.Position + Vector3.new(0, 34, 0), e.root.Position)
		Ctx.fx("burst", e.root.Position, "Storm", e.def.scale)
		hit(p, e, mult, poise, { heavy = true })
	end

	function Art.Needle(p, _, on, tok)
		on(1, function()
			for i = 0, 6 do
				later(p, tok, i * 0.085, function()
					swing(p, 0.62, 9, 13, 50, {}, false, {})
					Ctx.fx("poke", p.root, 12)
				end)
			end
		end)
	end
	function Art.Wall(p, _, on)
		on(1, function()
			p.wardUntil = now() + 5
			Ctx.fx("ward", p.root, 5)
			local at = Ctx.ground(p.root.Position)
			Ctx.fx("boom", at, 15, D.Colors.sea, "ground")
			eachFoe(at, 15, function(e)
				hit(p, e, 1.3, 70, { heavy = true })
			end)
		end)
	end
	function Art.Step(p, aim, on)
		local e = nearest(if typeof(aim) == "Vector3" and aim == aim then aim else p.root.Position + facing(p) * 12, 26)
		p.iUntil = math.max(p.iUntil, now() + 0.55)
		p.grace = math.max(p.grace or 0, now() + 1.5)
		if e and (e.root.Position - p.root.Position).Magnitude < 60 then
			local to = flat(e.root.Position - p.root.Position)
			local dir = if to.Magnitude > 0.5 then to.Unit else facing(p)
			local at = Ctx.ground(e.root.Position + dir * (e.rad + 4) + Vector3.new(0, 3, 0))
			if math.abs(at.Y - (p.root.Position.Y - 3)) < 14 then
				Ctx.fx("vanish", p.char, 0.18, D.Colors.violet)
				p.char:PivotTo(CFrame.lookAt(at + Vector3.new(0, 3.2, 0), Vector3.new(e.root.Position.X, at.Y + 3.2, e.root.Position.Z)))
				p.safePos, p.safeT = p.root.Position, now()
				Ctx.fxTo(p.plr, "turn2", e.root.Position)
			end
		end
		on(1, function()
			swing(p, 3.3, 46, 11, 220, {}, true, {})
		end)
	end
	function Art.Undertow(p, _, on)
		p.armorUntil = now() + 0.9
		on(0, function()
			local at = p.root.Position
			Ctx.fx("tide", Ctx.ground(at), 30)
			eachFoe(at, 30, function(e)
				drag(e, at + facing(p) * 5, 0.24)
				hit(p, e, 0.3, 5, { chain = true })
			end)
		end)
		on(1, function()
			local at = Ctx.ground(p.root.Position + facing(p) * 5)
			Ctx.fx("boom", at, 13, D.Heroes[p.hero].color, "ground")
			eachFoe(at, 13, function(e)
				hit(p, e, 2.7, 60, { heavy = true })
			end)
		end)
	end
	function Art.Petals(p, _, on, tok)
		on(0, function()
			for i = 0, 9 do
				later(p, tok, i * 0.075, function()
					swing(p, 0.52, 6, 12, 360, {}, false, {})
					Ctx.fx("petal", p.root, 9, i)
				end)
			end
		end)
	end
	function Art.Bloom(p, _, on)
		on(1, function()
			local at = Ctx.ground(p.root.Position)
			Ctx.fx("boom", at, 18, D.Colors.frost, "ground")
			for i = 1, 6 do
				local a = i * 1.047
				Ctx.fx("geyser", Ctx.ground(at + Vector3.new(math.cos(a) * 11, 0, math.sin(a) * 11)), 5, D.Colors.frost)
			end
			eachFoe(at, 18, function(e)
				e.slowUntil = math.max(e.slowUntil, now() + 5)
				Ctx.Foes_.gather(e, "Frost", 4, p)
				hit(p, e, 2.2, 42, { heavy = true })
			end)
		end)
	end
	function Art.Whirl(p, _, on, tok)
		p.armorUntil = now() + 1.2
		for i = 1, 3 do
			on(i, function()
				swing(p, 0.7 + 0.22 * i, 30, 14, 360, {}, false, {})
			end)
		end
	end
	function Art.Grave(p, _, on)
		on(1, function()
			local at = Ctx.ground(p.root.Position)
			Ctx.fx("toll2", at, 22, D.Colors.violet)
			eachFoe(at, 22, function(e)
				e.graveUntil, e.slowUntil = now() + 7, math.max(e.slowUntil, now() + 7)
				Ctx.fx("grave", e.model, 7)
				hit(p, e, 1.5, 60, { heavy = true })
			end)
		end)
	end
	function Art.Thunder(p, aim, on)
		on(1, function()
			local at = if typeof(aim) == "Vector3" and aim == aim then aim else p.root.Position + facing(p) * 20
			if (at - p.root.Position).Magnitude > 90 then
				at = p.root.Position + facing(p) * 30
			end
			local first = nearest(at, 24) or nearest(p.root.Position, 40)
			if not first then
				Ctx.fx("zap", at + Vector3.new(0, 34, 0), at)
				return
			end
			lightning(p, first, 2.9, 40)
			local n = 0
			for _, e in table.clone(Ctx.Foes) do
				if e ~= first and n < 4 and e.hp > 0 and (e.root.Position - first.root.Position).Magnitude < 30 then
					n += 1
					task.delay(n * 0.09, function()
						if e.hp > 0 and p.root then
							lightning(p, e, 1.6, 22)
						end
					end)
				end
			end
		end)
	end
	function Art.Cry(p, _, on)
		on(1, function()
			Ctx.fx("boom", Ctx.ground(p.root.Position), 16, D.Colors.ember, "arrive")
			for _, q in friends(p, 45) do
				q.cryUntil = now() + 12
				q.sta = q.maxSta
				Ctx.fx("glowUp", q.root, D.Colors.ember)
				Ctx.fxTo(q.plr, "note", "Doom Cry. Everyone hits harder", D.Colors.ember)
			end
			eachFoe(p.root.Position, 16, function(e)
				hit(p, e, 0.8, 45, { heavy = true })
			end)
		end)
	end
	function Art.Anchor(p, aim, on)
		on(1, function()
			local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
			local home, from = p.root.Position, p.root
			shoot(p, "arrow", dir, 2.9, 44, { speed = 170, radius = 2.8, pierce = true, art = true, life = 0.7, also = function(e)
				Ctx.fx("chain", from, e.root.Position)
				task.delay(0.16, drag, e, home + flat(dir) * 5, 0.32)
			end })
		end)
	end
	function Art.Peal(p, _, on)
		on(1, function()
			local at = Ctx.ground(p.root.Position)
			Ctx.fx("toll2", at, 24, D.Colors.gold)
			for _, q in friends(p, 40) do
				Hero.heal(q, q.max * (0.14 + 0.0016 * p.st.fai))
			end
			eachFoe(at, 22, function(e)
				hit(p, e, 1.7, 40, { heavy = true })
			end)
		end)
	end
	function Art.Orb(p, aim, on)
		on(1, function()
			local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
			dir = (flat(dir) + Vector3.new(0, math.clamp(dir.Y, -0.15, 0.15), 0)).Unit
			local life = 3.6
			shoot(p, "orb", dir, 0.95, 12, { speed = 19, radius = 6.5, pierce = true, art = true, life = life, rehit = 0.3, blast = 13 })
		end)
	end
	function Art.Volley(p, aim, on)
		p.grace = math.max(p.grace or 0, now() + 1)
		p.iUntil = math.max(p.iUntil, now() + 0.45)
		on(1, function()
			local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
			for i = -3, 3 do
				shoot(p, "arrow", CFrame.Angles(0, math.rad(i * 6), 0):VectorToWorldSpace(dir), 0.95, 13, { speed = 180, life = 0.28, art = true })
			end
			Ctx.fxTo(p.plr, "recoil", -flat(dir))
		end)
	end
	function Art.Thousand(p, _, on, tok)
		on(0, function()
			for i = 0, 7 do
				later(p, tok, i * 0.085, function()
					swing(p, 0.62, 8, 10, 170, {}, false, { each = function()
						p.hp = math.min(p.max, p.hp + p.max * 0.008)
					end })
				end)
			end
		end)
	end
	function Art.Reap(p, _, on)
		on(1, function()
			swing(p, 3, 40, 16, 230, {}, false, { each = function(e)
				Ctx.Foes_.gather(e, "Blood", 5, p)
			end })
		end)
	end
	function Art.Draw(p, _, on, tok)
		p.iUntil = math.max(p.iUntil, now() + 0.3)
		p.grace = math.max(p.grace or 0, now() + 1)
		local k = math.clamp((now() - math.max(p.lastHurt, p.born or 0)) / 20, 0, 1) -- calm is worth something
		local seen = {}
		on(0, function()
			for i = 0, 4 do
				later(p, tok, i * 0.04, function()
					swing(p, 2.7 + 1.7 * k, 40, 12, 200, seen, false, {})
				end)
			end
		end)
	end
	function Art.Rain(p, _, on, tok)
		on(1, function()
			for i = 0, 2 do
				later(p, tok, i * 0.14, function()
					local dir = CFrame.Angles(0, math.rad((i - 1) * 9), 0):VectorToWorldSpace(facing(p))
					shoot(p, "wave", dir, 1.35, 18, { speed = 88, radius = 5, life = 0.9, pierce = true, hug = true, art = true })
				end)
			end
			swing(p, 1.2, 18, 11, 150, {}, false, {})
		end)
	end
	function Art.Hour(p, _, on)
		on(1, function()
			local at = Ctx.ground(p.root.Position)
			Ctx.fx("toll2", at, 34, D.Colors.frost)
			Ctx.fx("hour", at, 34, 4)
			eachFoe(at, 34, function(e)
				e.stillUntil = now() + (if e.def.boss then 2.2 else 4)
				e.slowUntil = math.max(e.slowUntil, now() + 5)
				hit(p, e, 1.1, 30, { heavy = true })
			end)
		end)
	end

	----------------------------------------------------------------- the pouch
	local Use = {}
	-- jars hit as hard as the hero has grown, whatever is in their hands
	local function burst(p, at, mult, poise, r, each)
		eachFoe(at, r, function(e)
			Ctx.Foes_.hurt(e, Hero.damageFor(p, mult * p.itemK, e, true), poise, p, { heavy = true, chain = true, art = true })
			if e.hp > 0 and each then
				each(e)
			end
		end)
	end
	local function throw(p, aim, id, land)
		local item = D.Items[id]
		local from = p.root.Position + Vector3.new(0, 1.6, 0)
		local at = aimPoint(p, aim, 60)
		local dir = (at + Vector3.new(0, 1, 0) - from)
		Ctx.Proj.fire({ kind = "jar", owner = p, team = "hero", pos = from + dir.Unit * 2, vel = dir.Unit * 95, radius = 2, life = math.clamp(dir.Magnitude / 95, 0.12, 0.7), blast = 0, color = item.color, hit = function() end, done = function(where)
			local spot = Ctx.ground(where + Vector3.new(0, 1.5, 0))
			Ctx.fx("boom", spot, 11, item.color, "ground")
			land(spot)
		end })
	end
	function Use.ember(p, aim)
		throw(p, aim, "ember", function(at)
			burst(p, at, 2.6, 30, 11, function(e)
				e.burnUntil, e.burn, e.burnBy = now() + 5, math.max(e.burn, Hero.damageFor(p, 0.35 * p.itemK, e, true)), p
			end)
		end)
	end
	function Use.rime(p, aim)
		throw(p, aim, "rime", function(at)
			burst(p, at, 1.9, 40, 12, function(e)
				e.slowUntil = math.max(e.slowUntil, now() + 6)
				Ctx.Foes_.gather(e, "Frost", 5 * p.itemK, p)
			end)
		end)
	end
	function Use.storm(p, aim)
		throw(p, aim, "storm", function(at)
			local last
			burst(p, at, 2.3, 26, 15, function(e)
				Ctx.fx("zap", (if last then last.root.Position else at + Vector3.new(0, 34, 0)), e.root.Position)
				last = e
			end)
		end)
	end
	function Use.powder(p)
		local at = Ctx.ground(p.root.Position)
		Ctx.fx("toll2", at, 16, D.Colors.gold)
		burst(p, at, 1.4, 170 * p.itemK, 16)
	end
	function Use.salve(p)
		p.honeyUntil, p.honey = now() + 6, 0.5 * p.itemK / 6
		Ctx.fx("glowUp", p.root, D.Items.salve.color)
	end
	function Use.draught(p)
		p.mana = p.maxMana
		Ctx.fx("glowUp", p.root, D.Items.draught.color)
	end
	local function oil(id)
		return function(p)
			p.oil, p.oilUntil = D.Items[id].oil, now() + 45 * p.itemK
			Hero.paint(p, p.char)
			Ctx.fx("glowUp", p.root, D.Items[id].color)
		end
	end
	Use.oilfire, Use.oilblood = oil("oilfire"), oil("oilblood")
	function Use.feather(p)
		p.featherUntil = now() + 15 * p.itemK
		Ctx.fx("glowUp", p.root, D.Items.feather.color)
	end
	function Use.ward(p)
		p.paperUntil = now() + 20 * p.itemK
		Ctx.fx("ward", p.root, 1.2)
	end
	return Use
end
