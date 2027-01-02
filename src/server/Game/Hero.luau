-- Player characters: the player's own avatar on a standard R15 rig, stats, combat actions, downed/revive, levelling.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local Ctx = require(script.Parent.Ctx)
local D, Clips, Rig = Ctx.D, Ctx.Clips, Ctx.Rig
local now, flat = Ctx.now, Ctx.flat

local Hero = {}
Ctx.Hero = Hero

local function finite(v)
	return typeof(v) == "Vector3" and v.X == v.X and v.Y == v.Y and v.Z == v.Z and v.Magnitude < 1e5
end

function Hero.get(plr)
	return Ctx.Players[plr]
end
-- everyone on their feet. from: only those in the same place as this point (the island, the arena, a memory and the
-- training yard all run at once, and a boss in one must never reach a player in another)
function Hero.living(from)
	local out = {}
	for _, p in Ctx.Players do
		if p.root and p.alive and not p.downed and not p.hall and (not from or (p.root.Position - from).Magnitude < 700) then
			table.insert(out, p)
		end
	end
	return out
end

------------------------------------------------------------------- stats
-- everything a hero has gathered, added up by the rule it feeds: relics, the marks on all carried weapons, the gift of the one in hand
local function tally(p)
	local sum = {}
	local function add(stat, v)
		sum[stat] = (sum[stat] or 0) + v
	end
	for _, r in p.relics do
		add(r.stat, r.v)
	end
	for _, w in p.bag do
		for _, m in w.marks or {} do
			add(D.Marks[m.id].stat, D.Marks[m.id].v[m.r])
		end
	end
	local own = D.Weapons[p.weapon.type].own
	if own then
		add(own[1], own[2])
	end
	p.sum, p.sumR, p.sumN, p.sumW, p.sumB = sum, p.relics, #p.relics, p.weapon, p.bagN
end
function Hero.relic(p, stat)
	if p.bag[p.slot] ~= p.weapon then -- the weapon was swapped from outside: that is all there is on the belt now
		p.bag, p.slot, p.bagN = { p.weapon }, 1, p.bagN + 1
	end
	if p.sumR ~= p.relics or p.sumN ~= #p.relics or p.sumW ~= p.weapon or p.sumB ~= p.bagN then
		tally(p)
	end
	return p.sum[stat] or 0
end
function Hero.element(p)
	return if p.oil and now() < p.oilUntil then p.oil else p.weapon.element
end
-- what is on the belt and in the pouch, as short strings the interface reads
function Hero.pack(p)
	local bag, pouch, relics = {}, {}, {}
	for i, w in p.bag do
		local marks = {}
		for _, m in w.marks or {} do
			table.insert(marks, m.id .. m.r)
		end
		bag[i] = ("%s|%d|%s|%s"):format(w.type, w.rarity, w.element or "", table.concat(marks, ","))
	end
	for i, s in p.pouch do
		pouch[i] = s.id .. ":" .. s.n
	end
	for _, r in p.relics do
		if D.RelicById[r.id] then
			table.insert(relics, r.id .. ":" .. (r.rank or 1))
		end
	end
	local A = p.plr
	A:SetAttribute("Bag", table.concat(bag, ";"))
	A:SetAttribute("Slot", p.slot)
	A:SetAttribute("Pouch", table.concat(pouch, ";"))
	A:SetAttribute("Relics", table.concat(relics, ";"))
end

function Hero.push(p)
	local plr = p.plr
	local A = plr
	A:SetAttribute("HP", math.ceil(p.hp))
	A:SetAttribute("MaxHP", p.max)
	A:SetAttribute("Stamina", math.floor(p.sta))
	A:SetAttribute("MaxStamina", p.maxSta)
	A:SetAttribute("Mana", math.floor(p.mana))
	A:SetAttribute("MaxMana", p.maxMana)
	A:SetAttribute("Flasks", p.flasks)
	A:SetAttribute("MaxFlasks", p.maxFlasks)
	A:SetAttribute("Level", p.level)
	A:SetAttribute("Tolls", p.tolls)
	A:SetAttribute("Hero", p.hero)
	A:SetAttribute("Ult", math.floor(p.ult * 100) / 100)
	A:SetAttribute("Weapon", p.weapon.type)
	A:SetAttribute("WeaponName", p.weapon.name)
	A:SetAttribute("Rarity", p.weapon.rarity)
	A:SetAttribute("Element", Hero.element(p) or "")
	A:SetAttribute("Fleet", p.fleet or 1)
	A:SetAttribute("Rerolls", p.rerolls)
	A:SetAttribute("Alive", p.alive)
	A:SetAttribute("Downed", if p.downed then math.max(0.01, p.downHP) else 0)
	A:SetAttribute("Falls", p.falls or 0)
end
-- what was lost lies where they fell until they fetch it, or fall again
function Hero.lose(p, n, pos)
	p.lost = if n and n > 0 then { n = n, pos = Ctx.floor(pos) + Vector3.new(0, 1.6, 0) } else nil
	Ctx.fxTo(p.plr, "lost", p.lost and p.lost.pos, p.lost and p.lost.n)
end

function Hero.recalc(p, healDelta)
	p.bagN += 1
	local old = p.max or 0
	p.st = D.statsAt(p.hero, p.level)
	local hp, sta, mana = D.vitals(p.st)
	p.max = math.floor(hp * (1 + Hero.relic(p, "hp") + 0.01 * math.min(p.profile.wins, D.Rings))) -- every time the Great Bell has rung lends a little
	p.maxSta, p.maxMana = math.floor(sta * (1 + Hero.relic(p, "sta"))), math.floor(mana * (1 + Hero.relic(p, "pool")))
	p.mana = math.min(p.mana, p.maxMana)
	p.maxFlasks = 3 + Hero.relic(p, "flasks")
	if healDelta and p.max > old then
		p.hp += p.max - old
	end
	p.hp = math.min(p.hp or p.max, p.max)
	Hero.pack(p)
end

-- how strongly an element answers to this hero
function Hero.affinity(p, el)
	return (0.7 + p.st[D.Elements[el].stat] / 50) * (1 + Hero.relic(p, "elem"))
end
local FRENZY = { Scimitar = true, Twins = true }
function Hero.damageFor(p, mult, foe, oath) -- oath: a skill of the hero's own, as strong with any weapon in hand
	local t = now()
	local m = D.power(p.hero, p.level, if oath then D.Heroes[p.hero].weapon else p.weapon.type, p.weapon.rarity) * mult
	local R = Hero.relic
	-- relic bonuses add up instead of multiplying, and are capped
	local b = R(p, "glass") + R(p, "might")
	if p.hp < p.max * 0.4 then
		b += R(p, "last")
	end
	if t < p.afterUntil then
		b += R(p, "after")
	end
	if t < p.brewUntil then
		b += R(p, "brew")
	end
	if t - p.flowT < 3 then
		b += math.min(p.flow, 6) * (R(p, "flow") + (if FRENZY[D.Weapons[p.weapon.type].fam] then 0.03 else 0))
	end
	if p.hp > p.max * 0.98 then
		b += R(p, "full")
	end
	if t < (p.surgeUntil or 0) then
		b += R(p, "surge")
	end
	if t < (p.cryUntil or 0) then
		b += 0.25
	end
	if foe then
		if foe.def.boss or foe.def.elite then
			b += R(p, "slayer")
		end
		if t < (foe.graveUntil or 0) then
			b += 0.25
		end
		if t < foe.slowUntil then
			b += R(p, "chill")
		end
		if foe.hp < foe.max * 0.25 then
			b += R(p, "finish")
		end
		if t < foe.markUntil then
			b += 0.12
		end
	end
	m *= 1 + math.min(b, D.BonusCap)
	if foe and t < foe.staggerUntil then
		m *= D.Blows.broken + R(p, "exec")
	elseif foe and t < foe.openUntil then
		m *= 1.2 -- caught recovering from a missed blow
	end
	return m * (0.94 + math.random() * 0.12)
end

------------------------------------------------------------------- spawning
function Hero.newState(plr)
	local p = {
		plr = plr, hero = "Blade", ready = false, alive = false, downed = false, downHP = 0, downUntil = 0,
		level = 1, tolls = 0, relics = {}, weapon = { type = "Sword", rarity = 1, name = "Tidewatch Longsword" }, bag = {}, slot = 1, bagN = 0, pouch = {}, itemAt = 0, itemK = 1,
		hp = 1, max = 1, sta = 100, maxSta = 100, mana = 0, maxMana = 0, flasks = 3, maxFlasks = 3, ult = 0, skillAt = 0, wardUntil = 0, afterUntil = 0, regenUntil = 0, brewUntil = 0, pactUntil = 0, armorUntil = 0, flow = 0, flowT = -9, hitN = 0, shotN = 0, rerolls = 1,
		nextAct = 0, iUntil = 0, perfectUntil = 0, guard = false, guardAt = 0, staAt = 0, token = 0, sprint = false, lastHurt = -99,
		stats = { kills = 0, dmg = 0, revives = 0, downs = 0 }, profile = { runs = 0, wins = 0, kills = 0, best = 0, marks = 0, tide = 0, taught = 0, oMark = 0, oCue = 0, oFx = 0, oMusic = 0, oShake = 0, oSway = 0, oGoal = 0, oLook = 0, t_Blade = 0, n_Blade = 0, t_Bastion = 0, n_Bastion = 0, t_Oracle = 0, n_Oracle = 0, t_Ranger = 0, n_Ranger = 0 }, owned = {}, chimes = {}, hung = {}, keep = "", dye = "sworn", aura = "", trail = "", meal = "", fonts = {}, bought = {}, tide = 1,
	}
	Ctx.Players[plr] = p
	Hero.push(p)
	return p
end

local Kit = require(game:GetService("ServerStorage").Kit)
local descCache = {}
local function buildAvatar(plr)
	-- always a stock R15 rig wearing the player's own avatar
	local desc = descCache[plr]
	if not desc then
		local ok, r = pcall(function()
			return Players:GetHumanoidDescriptionFromUserIdAsync(math.max(plr.UserId, 1))
		end)
		desc = if ok and r then r else Instance.new("HumanoidDescription")
		descCache[plr] = desc
	end
	local ok, m = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not m then
		m = Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	end
	return m
end

-- a cosmetic glow drifting off the shoulders
function Hero.adorn(p, m)
	D.adorn(m, p.aura)
end

function Hero.spawn(p, cf, hall)
	local plr = p.plr
	local m = buildAvatar(plr)
	if not plr.Parent or hall and Ctx.Run.active and p.ready then
		m:Destroy()
		return
	end
	local anim = m:FindFirstChild("Animate")
	if anim then
		anim:Destroy() -- replaced by our own animator
	end
	m.Name = plr.Name
	local hum, root = m:WaitForChild("Humanoid"), m:WaitForChild("HumanoidRootPart")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.BreakJointsOnDeath = false
	hum.RequiresNeck = false
	hum.MaxHealth, hum.Health = 1e6, 1e6
	hum.WalkSpeed, hum.JumpHeight, hum.UseJumpPower = D.Move.walk, 7.5, false
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
	Kit.wear(m, p.hero) -- the oath's armour over the player's own avatar
	m:SetAttribute("Visor", if p.hero == "Bastion" then true else nil) -- a flask stops at the front of a closed helmet
	D.dye(m, p.hero, p.dye)
	Hero.adorn(p, m)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "Heroes"
		end
	end
	m:SetAttribute("Rigged", true)
	m:SetAttribute("Hero", p.hero)
	m:SetAttribute("Style", p.hero) -- each oath carries itself its own way, see Shared.Moves
	local glow = Instance.new("PointLight")
	glow.Name, glow.Color, glow.Range, glow.Brightness = "Lantern", Color3.fromRGB(255, 232, 200), 20, 0.55
	glow.Parent = root
	Ctx.equip(m, p.weapon.type, 1)
	Hero.paint(p, m)
	m:PivotTo(cf + Vector3.new(0, 3.2, 0))
	local old = plr.Character
	plr.Character = m
	m.Parent = workspace
	m:AddTag("Rig")
	if old and old ~= m then
		old:Destroy()
	end
	pcall(root.SetNetworkOwner, root, plr)
	p.char, p.hum, p.root = m, hum, root
	p.alive, p.downed, p.hall, p.test = true, false, hall == true, hall == "test"
	p.falls, p.lastStand, p.planted = 0, false, false
	Hero.carry(p, {})
	if hall then
		Hero.lose(p)
	end
	plr:SetAttribute("Hall", p.hall)
	plr:SetAttribute("Test", p.test)
	Hero.recalc(p)
	p.hp, p.sta, p.mana, p.flasks = p.max, p.maxSta, p.maxMana, p.maxFlasks
	p.charge, p.held = nil, nil
	Hero.rested(p)
	p.iUntil = now() + 2.5
	p.safePos, p.safeT, p.grace = m:GetPivot().Position, now(), now() + 3
	p.dry = p.safePos
	Hero.dreaming(p, nil)
	m:SetAttribute("Downed", false)
	Hero.push(p)
end

-- rarity glow / elemental particles on the weapon
function Hero.paint(p, m)
	local w = m and m:FindFirstChild("Weapon")
	if w then
		w:SetAttribute("Rarity", p.weapon.rarity)
		w:SetAttribute("Element", Hero.element(p) or "")
		w:SetAttribute("Hero", true)
		w:SetAttribute("Trail", p.trail or "")
	end
end

-- carry one more weapon. With a full belt it takes the place of the one in hand, which is handed back
function Hero.take(p, w)
	Hero.relic(p, "hp") -- makes sure the belt is in order
	local old
	if #p.bag < D.Belt then
		table.insert(p.bag, w)
	else
		old = p.weapon
		p.bag[p.slot] = w
	end
	p.slot = table.find(p.bag, w)
	Hero.hold(p)
	return old
end
-- draw whatever is in the current slot
function Hero.hold(p)
	p.weapon = p.bag[p.slot]
	Hero.giveWeapon(p, p.weapon)
end
function Hero.giveWeapon(p, w)
	Hero.relic(p, "hp")
	p.bag[p.slot], p.weapon = w, w
	p.bagN += 1
	Hero.recalc(p)
	if p.char then
		Ctx.equip(p.char, w.type, 1)
		Hero.paint(p, p.char)
	end
	Hero.push(p)
end

-- the way in: from the bridge in the sky until the ground. `shore` is where they are set down if they miss the island
function Hero.dreaming(p, shore)
	p.dream = shore and { shore = shore, t = now() } or nil
	p.plr:SetAttribute("Dream", if shore then true else nil)
end
local landRay = RaycastParams.new()
landRay.FilterType = Enum.RaycastFilterType.Include
local function descend(p, t)
	local pos = p.root.Position
	p.iUntil = t + 1.5
	local age = t - p.dream.t
	if pos.Y < 3 or age > 75 then -- the sea, or a player who never jumped
		local shore = p.dream.shore
		Hero.dreaming(p, nil)
		Hero.teleport(p, CFrame.new(shore))
		Ctx.fx("landed", p.char, shore, true)
		return
	end
	if flat(pos - p.safePos).Magnitude / math.max(t - p.safeT, 0.2) > 190 and t - p.safeT > 1 and age > 4 then
		p.char:PivotTo(CFrame.new(p.safePos))
	end
	if t - p.safeT > 1 then
		p.safePos, p.safeT = p.root.Position, t
	end
	if pos.Y < 470 then
		landRay.FilterDescendantsInstances = { workspace.Terrain, workspace.World }
		local hit = workspace:Raycast(pos, Vector3.new(0, -6.5, 0), landRay)
		if hit and hit.Material ~= Enum.Material.Water then
			Hero.dreaming(p, nil)
			p.safePos, p.safeT, p.grace, p.dry = pos, t, t + 3, pos
			Ctx.fx("landed", p.char, hit.Position)
		end
	end
end
function Hero.teleport(p, cf)
	if p.char then
		p.grace = now() + 3
		p.safePos = cf.Position
		local under = Ctx.ground(cf.Position) -- only solid land above the waterline counts as dry
		if under.Y > 0.3 then
			p.dry = cf.Position
		end
		pcall(function()
			p.plr:RequestStreamAroundAsync(cf.Position, 4)
		end)
		if p.char then
			p.char:PivotTo(cf + Vector3.new(0, 3.2, 0))
			Ctx.fxTo(p.plr, "snap", cf)
		end
	end
end

------------------------------------------------------------------- healing and harm
function Hero.heal(p, amt, quiet)
	if p.alive and not p.downed then
		local b = p.hp
		if p.outside then
			amt *= 0.5 -- the tide drinks half of any mending
		end
		p.hp = math.min(p.max, p.hp + amt)
		if p.hp - b >= 1 and not quiet then
			Ctx.fx("heal", p.root, math.floor(p.hp - b))
		end
	end
end

function Hero.gainMana(p, n)
	if p.alive and not p.downed then
		p.mana = math.min(p.maxMana, p.mana + n * (1 + Hero.relic(p, "mana")))
	end
end

function Hero.anim(p, clip, rate, hold, everyone)
	for plr in Ctx.Players do
		if everyone or plr ~= p.plr then
			Ctx.Net.Fx:FireClient(plr, "anim", p.char, clip, rate, hold)
		end
	end
end

function Hero.down(p)
	p.token += 1
	p.hp, p.downed, p.downHP, p.planted = 0, true, 1, false
	p.stats.downs += 1
	p.falls, p.fallAt = math.min(D.Falls.most, (p.falls or 0) + 1), now()
	p.fellTonight = true
	p.guard = false
	p.downUntil = now() + 28
	p.hum.WalkSpeed = 0
	p.char:SetAttribute("Downed", true)
	Hero.anim(p, "Downed", 1, 0, true)
	Ctx.fx("downed", p.char, p.plr.DisplayName)
	Hero.push(p)
end

function Hero.revive(p, by)
	p.downed, p.downHP = false, 0
	p.hp = p.max * 0.45
	p.iUntil = now() + 1.6
	p.char:SetAttribute("Downed", false)
	if by then
		by.stats.revives += 1
		Ctx.count(by, "revives")
	end
	Ctx.fx("revive", p.char)
	Hero.push(p)
end

local function ping(p)
	local ok, v = pcall(p.plr.GetNetworkPing, p.plr)
	return if ok and v == v then math.clamp(v, 0, 0.2) else 0
end
-- a swing or a slam. What the player saw is a moment old, and so is the roll they answered it with, so the blow waits for that answer
function Hero.incoming(p, amt, o)
	local lag = ping(p)
	if lag < 0.03 then
		Hero.hurt(p, amt, o)
		return
	end
	task.delay(lag, function()
		if p.alive and p.root and p.root.Parent and not (o.foe and o.foe.hp <= 0) then
			Hero.hurt(p, amt, o)
		end
	end)
end

-- returns true when the blow landed
local function blow(p, from) -- the clip for a hit from that side
	if not from then
		return "Hit"
	end
	local l = p.root.CFrame:PointToObjectSpace(from)
	return if l.Z > math.abs(l.X) * 0.8 then "HitB" elseif l.X > 0 then "HitL" else "Hit"
end
local St0 = D.Stamina
local drainNow -- filled in further down
local function guardCost(p, amt, heavy)
	return math.min(amt * (if heavy then 0.55 else 0.32) * (if p.hero == "Bastion" then 0.6 else 1), p.maxSta * 0.9)
end
function Hero.hurt(p, amt, o)
	if not p.alive or p.downed or not p.root or p.hall then
		return false
	end
	local t = now()
	o = o or {}
	if p.god then -- cannot be hurt, but a block still costs breath
		if p.guard and t - p.guardAt >= 0.3 and t >= p.iUntil and o.from and not o.unblockable and not o.pure then
			drainNow(p, guardCost(p, amt, o.heavy))
			Ctx.fx("block", p.root.Position + flat(p.root.CFrame.LookVector) * 2.2 + Vector3.new(0, 1, 0), p.char)
		end
		return false
	end
	if not o.pure and t < (p.refugeUntil or 0) then
		Ctx.fx("block", p.root.Position + Vector3.new(0, 1, 0), p.char)
		return false
	end
	if not o.pure and t < (p.paperUntil or 0) and t >= p.iUntil then
		p.paperUntil, p.iUntil = 0, t + 0.6
		Ctx.fx("boom", p.root.Position, 7, D.Items.ward.color, "arrive")
		Ctx.fxTo(p.plr, "note", "The paper ward tears, and the blow is gone", D.Items.ward.color)
		return false
	end
	if not o.pure then
		if t < p.iUntil then
			if t - (p.rolled or -9) < 0.6 then
				Ctx.did(p, "dodge")
			end
			if t < p.perfectUntil then
				p.perfectUntil = 0
				p.afterUntil, p.moonUntil = t + 3, t + 3
				if p.hero == "Blade" then
					p.sta = math.min(p.maxSta, p.sta + 35)
				end
				p.ult = math.min(1, p.ult + 0.04)
				Hero.gainMana(p, D.Mana.perfect)
				Ctx.did(p, "perfect")
				Ctx.fxTo(p.plr, "perfect", p.char)
				if Hero.relic(p, "dodgeHeal") > 0 and t > (p.echoAt or 0) then
					p.echoAt = t + 3
					Hero.heal(p, p.max * Hero.relic(p, "dodgeHeal"))
				end
				if Hero.relic(p, "dodgeSkill") > 0 and p.skillAt > t then
					p.skillAt -= Hero.relic(p, "dodgeSkill")
					p.plr:SetAttribute("SkillAt", workspace:GetServerTimeNow() + p.skillAt - t)
				end
				if Hero.relic(p, "chill") > 0 then
					Hero.eachFoe(p.root.Position, 16, function(e)
						e.slowUntil = t + 5
						Ctx.fx("burst", e.root.Position, "Frost", 0.8)
					end)
				end
			end
			return false
		end
		if (p.guard or t - p.guardAt < 0.3) and o.from and not o.unblockable then -- a quick tap still counts as a parry after the finger is up
			local to = flat(o.from - p.root.Position)
			local look = flat(p.root.CFrame.LookVector)
			if to.Magnitude < 1 or look:Dot(to.Unit) > 0.1 then
				local early = t - p.guardAt
				if early < 0.3 and o.foe and o.melee then
					Ctx.fx("parry", p.root.Position + look * 2.4 + Vector3.new(0, 1, 0), p.char)
					p.ult = math.min(1, p.ult + 0.06)
					p.sta = math.min(p.maxSta, p.sta + 25)
					Hero.gainMana(p, D.Mana.parry)
					local rip = Hero.relic(p, "riposte")
					Ctx.Foes_.hurt(o.foe, Hero.damageFor(p, if rip > 0 then 2.4 else 0.6, o.foe), 30, p, { parry = true, heavy = rip > 0 })
					Ctx.Foes_.parried(o.foe, p)
					Ctx.did(p, "parry")
					if rip > 0 then
						Hero.heal(p, p.max * rip)
					end
					return false
				end
				if early < 0.75 and o.foe and o.melee then
					Ctx.fxTo(p.plr, "timing", "early") -- a near miss at a parry should say so
				end
				local firm = p.guard and p.planted
				drainNow(p, guardCost(p, amt, o.heavy) * (if firm then D.Plant.cost else 1))
				Ctx.fx("block", p.root.Position + look * 2.2 + Vector3.new(0, 1, 0), p.char)
				Ctx.did(p, "block")
				if firm and p.sta > 0 then
					p.counterUntil = t + 1.1
					Ctx.fxTo(p.plr, "ready2")
					amt *= if o.heavy then D.Plant.heavy else D.Plant.light
					if amt <= 0 then
						return false
					end
					o.light = true
				elseif p.sta > 0 then
					p.counterUntil = t + 1.1
					Ctx.fxTo(p.plr, "ready2")
					amt *= if o.heavy then 0.3 else 0.18
					o.light = true
				else
					amt *= 0.7
					o.reel = true
				end
			end
		end
	end
	if p.hero == "Bastion" then
		amt *= 0.85
	end
	if t < p.wardUntil then
		amt *= 0.5
	end
	if not o.pure then
		if Hero.relic(p, "glass") > 0 then
			amt *= 1.2
		end
		if t < p.pactUntil then
			amt *= 1.2
		end
		local aura = 0
		for _, q in Ctx.Players do
			if q.root and q.alive and not q.downed and (q.root.Position - p.root.Position).Magnitude < 30 then
				aura = math.max(aura, Hero.relic(q, "aura") + (if q ~= p and q.hero == "Bastion" then 0.08 else 0))
			end
		end
		amt *= 1 - aura
		if t < p.armorUntil then -- mid greatsword heavy: the blow lands but does not stop you
			o.light = true
			amt *= 0.8
		end
		p.flow = 0
		amt *= 1 - math.min(0.45, Hero.relic(p, "res"))
	end
	p.hp -= amt
	if p.hp <= 0 and p.hero == "Blade" and D.NewKit.Blade and not p.lastStand and not o.pure then
		p.lastStand = true -- forgiven one mistake
		p.hp = math.max(1, p.max * 0.08)
		p.iUntil = t + 1.2
		Ctx.fxTo(p.plr, "note", "That should have ended you. Not twice", D.Colors.gold)
	end
	if p.hp <= 0 and Hero.relic(p, "stand") > 0 and not p.standUsed then
		p.standUsed = true
		p.hp = math.max(1, p.max * 0.12)
		p.iUntil = t + 2
		o.light = true
		Ctx.fx("boom", Ctx.ground(p.root.Position), 14, D.Colors.gold, "arrive")
		Ctx.fxTo(p.plr, "note", "The second bell holds you up", D.Colors.gold)
	end
	p.lastHurt = t
	if not o.pure then
		local kb = if o.from then flat(p.root.Position - o.from) else Vector3.zero
		kb = if kb.Magnitude > 0.1 then kb.Unit else Vector3.zero
		if not o.light and t > p.wardUntil then
			-- out of breath, the first blow drives them to their knees. Only the first: after it they can be hit, not held
			local reel = (o.reel or p.spent and not o.heavy) and not p.reeled
			p.reeled = p.reeled or p.spent
			local clip = if reel then "Stagger" elseif o.heavy then "Knockdown" else blow(p, o.from)
			if p.hp > 0 then
				local len = if reel then St0.reel elseif o.heavy then 1.15 else 0.32
				p.token += 1
				p.nextAct = t + len
				if reel then
					p.iUntil = math.max(p.iUntil, t + len + 0.35)
				elseif o.heavy then
					p.iUntil = t + 1.25
				else
					p.iUntil = math.max(p.iUntil, t + 0.25)
				end
				Hero.anim(p, clip, if reel then 1.9 elseif o.heavy then 1.25 else 1, 0)
				Ctx.fxTo(p.plr, "struck", clip, len, kb * (if o.heavy and not reel then 46 else 16), amt / p.max)
			end
		else
			Ctx.fxTo(p.plr, "struck", nil, 0, kb * 8, amt / p.max)
		end
		Ctx.fx("hurt", p.root, math.floor(amt))
		p.hitsN, p.hitsD = (p.hitsN or 0) + 1, (p.hitsD or 0) + amt / p.max
	end
	if p.lesson then
		p.hp = math.max(p.hp, p.max * 0.2) -- nobody falls while they are still learning
	end
	if p.hp <= 0 then
		Hero.down(p)
	end
	return true
end

------------------------------------------------------------------- targeting helpers
local function eachFoe(center, radius, fn)
	for _, e in Ctx.Foes do
		if e.hp > 0 and (flat(e.root.Position - center)).Magnitude <= radius + e.rad and math.abs(e.root.Position.Y - center.Y) < 18 + e.rad * 2 then
			fn(e)
		end
	end
end
Hero.eachFoe = eachFoe

-- allies strike the downed to raise them
local function helpDowned(p, center, radius)
	-- slow weapons raise in three blows, quick ones in five, so no class is bad at it
	local lift = if D.Weapons[p.weapon.type].stance == "great" then 0.34 else 0.2
	for _, q in Ctx.Players do
		if q ~= p and q.downed and not q.waking and q.root and (q.root.Position - center).Magnitude < radius + 4 then
			q.downHP -= lift / math.max(1, q.falls or 1)
			Ctx.fx("block", q.root.Position + Vector3.new(0, 1, 0), q.char)
			if q.downHP < 0.01 then -- five fifths are not quite one
				Hero.revive(q, p)
			else
				Hero.push(q)
			end
		end
	end
end

-- a broken stance gives one critical: the next heavy blow, from any weapon
local function fam(p)
	return D.Weapons[p.weapon.type].fam
end
local function crit(p, e, mult)
	if e.crit and now() < e.staggerUntil then
		e.crit = false
		p.ult = math.min(1, p.ult + 0.12)
		Ctx.fx("reckon", e.model, p.char)
		Hero.gainMana(p, D.Mana.crit)
		return D.Blows.crit * (1 + Hero.relic(p, "crit"))
	end
	return mult
end
local function swing(p, mult, poise, reach, arc, seen, hard, o)
	if not p.root or p.downed or not p.alive then
		return
	end
	local cf = p.root.CFrame
	local look = flat(cf.LookVector).Unit
	local cosA = math.cos(math.rad(arc / 2))
	local landed = 0
	if o and not o.oath then
		mult *= 1 + Hero.relic(p, "art")
	end
	eachFoe(cf.Position, reach, function(e)
		if seen[e] then
			return
		end
		local to = flat(e.root.Position - cf.Position)
		if to.Magnitude < e.rad + 2.5 or look:Dot(to.Unit) >= cosA then
			seen[e] = true
			local tip = fam(p) == "Spear" and to.Magnitude - e.rad > reach * 0.55
			local mult = if hard then crit(p, e, mult) else mult
			Ctx.Foes_.hurt(e, Hero.damageFor(p, mult * (if tip then 1.25 else 1), e, o and o.oath), poise * (1 + Hero.relic(p, "poise")), p, { heavy = mult > 1.5, tip = tip, art = o ~= nil, hard = hard })
			landed += 1
			if o and o.each and e.hp > 0 then
				o.each(e)
			end
			if not o and p.weapon.type == "Rosehook" then
				Hero.drag(e, p.root.Position, 0.14)
			end
		end
	end)
	if landed > 0 and not o and fam(p) == "Handbell" then -- a bell is for everybody
		for _, q in Hero.living() do
			if (q.root.Position - p.root.Position).Magnitude < 32 then
				Hero.heal(q, q.max * (if q == p then 0.006 else 0.014), true)
			end
		end
	end
	helpDowned(p, cf.Position + look * 4, 6)
	Ctx.World.smash(cf.Position + look * 4, reach * 0.7)
end

local St = D.Stamina
-- every loss of breath goes through here. At nothing or less the hero is spent until enough of it is back
local function drain(p, n, wait)
	local t = now()
	p.sta = math.max(St.floor, p.sta - n)
	p.staAt = math.max(p.staAt, t + (wait or St.wait))
	if p.sta <= 0 and not p.spent then
		p.spent, p.reeled = true, false
		if p.guard then
			p.guard, p.guardOff = false, t
		end
		p.plr:SetAttribute("Spent", true)
		p.plr:SetAttribute("Stamina", 0)
		if p.char then
			p.char:SetAttribute("Spent", true) -- everyone sees them bent over
		end
	end
	if p.spent then
		p.staAt = math.max(p.staAt, t + St.spent)
	end
end
drainNow = drain
function Hero.rested(p) -- enough of it is back
	p.spent = false
	p.plr:SetAttribute("Spent", nil)
	if p.char then
		p.char:SetAttribute("Spent", nil)
	end
end
local function spend(p, n)
	if p.spent or p.sta <= 0 then
		return false
	end
	drain(p, n)
	p.paid = true -- nothing comes back before the move it paid for is over
	return true
end

local function begin(p, dur)
	p.token += 1
	p.nextAct = now() + dur
	if p.paid then
		p.paid = nil
		p.staAt = math.max(p.staAt, p.nextAct)
	end
	p.guard, p.charge, p.guardAt = false, nil, -9
	return p.token
end
local function later(p, token, delay_, fn)
	task.delay(math.max(0, delay_), function()
		if p.token == token and p.alive and not p.downed and p.root and p.root.Parent then
			fn()
		end
	end)
end

local function can(p)
	return p.alive and not p.downed and p.root and now() >= p.nextAct - 0.14
end

local function aimDir(p, aim, from)
	if finite(aim) then
		local d = aim - from
		if d.Magnitude > 1 then
			return d.Unit
		end
	end
	return p.root.CFrame.LookVector
end
local function aimPoint(p, aim, range)
	local o = p.root.Position
	local t = if finite(aim) then aim else o + p.root.CFrame.LookVector * range * 0.6
	local d = flat(t - o)
	if d.Magnitude > range then
		d = d.Unit * range
	end
	return Ctx.ground(o + d)
end

local function shoot(p, kind, dir, mult, poise, o)
	o = o or {}
	local hero = D.Heroes[p.hero]
	local el = Hero.element(p)
	if o.art then
		mult *= 1 + Hero.relic(p, "art")
	end
	Ctx.Proj.fire({
		kind = kind, owner = p, team = "hero", pos = (if o.hug then Ctx.ground(p.root.Position) + Vector3.new(0, 2.4, 0) else p.root.Position + Vector3.new(0, 1.2, 0)) + dir * (if o.hug then 5 else 2.5), vel = dir * (o.speed or 130),
		radius = o.radius or 1.6, life = o.life or 1.4, hug = o.hug, blast = o.blast, homing = o.homing, target = o.target, pierce = o.pierce, rehit = o.rehit, ghost = o.ghost, raise = o.raise,
		color = if el then D.Elements[el].color else (if kind == "arrow" then D.Colors.bone else hero.color),
		hit = function(e)
			local far = kind == "arrow" and p.root and (e.root.Position - p.root.Position).Magnitude > 55
			local mult = if o.hard then crit(p, e, mult) else mult
			if far then
				Ctx.did(p, "far")
			end
			Ctx.Foes_.hurt(e, Hero.damageFor(p, mult * (if far then 1.25 else 1), e, o.oath), poise * (1 + Hero.relic(p, "poise")), p, { heavy = mult > 1.5, ranged = true, tip = far, art = o.art, trace = if kind == "star" or kind == "orb" then "Salt" else nil })
			if o.mark then
				e.markUntil = now() + 6
			end
			if o.also and e.hp > 0 then
				o.also(e)
			end
		end,
	})
end

local function nearestFoe(pos, r)
	local best, bd = nil, r
	for _, e in Ctx.Foes do
		local d = (e.root.Position - pos).Magnitude - e.rad
		if e.hp > 0 and d < bd then
			best, bd = e, d
		end
	end
	return best
end

------------------------------------------------------------------- actions sent by the client
local Act = {}

local function struggle(p)
	if p.held then
		if now() - p.held.at > 0.07 then
			p.held.at = now()
			p.held.mash += 1
		end
		return true
	end
	return false
end
local function airborne(p)
	return p.root.Position.Y - Ctx.floor(p.root.Position, 1).Y > 4
end
-- a staff with no mana behind it is a stick: it hits what is close, and each blow that lands wins some mana back
local function knock(p)
	if not spend(p, 10) then
		return
	end
	local tok = begin(p, Clips.Sword1.dur * 0.72)
	Hero.anim(p, "Sword1", 1, 0)
	Ctx.fxTo(p.plr, "noMana")
	for _, h in Rig.hitTimes("Sword1", 1, 0) do
		later(p, tok, h - ping(p), function()
			local was = p.mana
			swing(p, 0.55, D.Weapons[p.weapon.type].poise, 8.5, 120, {})
			if p.mana > was then
				Hero.gainMana(p, D.Mana.knock)
			end
		end)
	end
end
function Act.light(p, aim, idx, how)
	if struggle(p) then
		return
	end
	if not can(p) then
		return
	end
	local w = D.Weapons[p.weapon.type]
	if w.kind == "cast" and p.mana < D.Mana.cast then
		return knock(p)
	end
	if not spend(p, w.sta) then
		return
	end
	if w.kind == "cast" then
		p.mana -= D.Mana.cast
		p.castAt = now()
	end
	idx = if type(idx) == "number" and idx == idx then math.clamp(math.floor(idx), 1, #w.light) else 1
	if idx > 1 and now() - (p.lastLight or -9) > 1.6 then
		idx = 1
	end
	p.lastLight = now()
	-- the client says how it was thrown; the server looks for itself
	how = if how == "roll" and now() - (p.rolled or -9) < 0.95 then "roll" elseif how == "run" and p.sprint and w.kind == "melee" then "run" elseif how == "jump" and w.kind == "melee" and airborne(p) then "jump" else nil
	local clip = if how == "roll" then w.roll elseif how == "run" then w.run elseif how == "jump" then w.light[1] else w.light[idx]
	if how then
		idx = 1
	end
	local tok = begin(p, Clips[clip].dur * 0.72 / w.rate)
	Hero.anim(p, clip, w.rate, 0)
	local special = how and D.Blows[how]
	local mult = if special then special[1] * (1 + (if how == "roll" then Hero.relic(p, "roll") elseif how == "jump" then Hero.relic(p, "jump") else 0)) else 1 + 0.12 * (idx - 1) + (if idx == #w.light and #w.light > 2 then 0.25 else 0)
	local lag = ping(p)
	local seen = {}
	p.shotN += 1
	local last = if w.kind == "melee" then idx == #w.light else p.shotN % 3 == 0
	local poise = w.poise * (if special then special[2] else mult * (if last and fam(p) == "Sword" then 2 else 1))
	local hits = Rig.hitTimes(clip, w.rate, 0)
	if last and Hero.relic(p, "echo") > 0 then
		later(p, tok, (hits[#hits] or 0.3) - lag + 0.16, function()
			Ctx.fx("echo", p.root, w.range)
			if w.kind == "melee" then
				swing(p, mult * 0.5, w.poise * 0.5, w.range + 2, w.arc, {})
			else
				shoot(p, if w.kind == "cast" then "star" else "arrow", aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0)), mult * 0.5, w.poise * 0.5, { speed = 190 })
			end
		end)
	end
	for _, h in hits do
		later(p, tok, h - lag, function()
			if w.kind == "melee" then
				swing(p, mult / (if #hits > 1 then #hits * 0.62 else 1), poise, w.range, w.arc, if #hits > 1 then {} else seen)
				if w.id == "RainDawn" and not how then
					shoot(p, "wave", flat(p.root.CFrame.LookVector).Unit, 0.3, 4, { speed = 80, radius = 3.4, life = 0.45, pierce = true, hug = true })
				end
			else
				local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
				if w.kind == "cast" then
					local tgt = if finite(aim) then nearestFoe(aim, 14) else nil
					shoot(p, if last then "orb" else "star", dir, mult * (if last then 1.45 else 1), w.poise * (if last then 2 else 1), { speed = 95, homing = 3, target = tgt, blast = if last then 11 else 5 })
				else
					shoot(p, "arrow", dir, mult, w.poise, { speed = 190 })
				end
				helpDowned(p, p.root.Position + dir * 5, 5)
			end
		end)
	end
end

-- the blow at the end of any heavy: `times` are seconds from now
local function bring(p, tok, clip, times, dmg, weight, aim)
	local w = D.Weapons[p.weapon.type]
	for _, h in times do
		later(p, tok, h, function()
			if w.kind == "melee" then
				swing(p, dmg / #times * (if w.stance == "great" then 1.12 else 1), w.poise * weight / #times, w.range + 1.5, w.arc, {}, true)
				if clip == "GreatH" then
					local at = Ctx.ground(p.root.Position + flat(p.root.CFrame.LookVector).Unit * 6)
					local maul = w.fam == "Maul"
					Ctx.fx("boom", at, if maul then 14 else 9, D.Heroes[p.hero].color, "ground")
					if maul then
						eachFoe(at, 14, function(e)
							Ctx.Foes_.hurt(e, Hero.damageFor(p, 0.4, e), w.poise * 0.8 * (1 + Hero.relic(p, "poise")), p, { chain = true })
						end)
					end
				end
			elseif w.kind == "cast" then
				local at = aimPoint(p, aim, w.range)
				local r = if weight > 4 then 13 else 10
				Ctx.fx("comet", at, r, D.Heroes[p.hero].color, 0.35)
				task.delay(0.35, function()
					eachFoe(at, r, function(e)
						Ctx.Foes_.hurt(e, Hero.damageFor(p, crit(p, e, dmg * 1.15), e), w.poise * weight * 1.4, p, { heavy = true, ranged = true, trace = "Star" })
					end)
				end)
			else
				local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
				shoot(p, "arrow", dir, dmg, w.poise * weight * 1.3, { speed = 240, radius = 2.4, pierce = true, hard = true })
			end
		end)
	end
end

function Act.heavy(p, aim, air)
	if struggle(p) or not can(p) then
		return
	end
	local w = D.Weapons[p.weapon.type]
	if w.kind == "cast" and p.mana < D.Mana.great then
		return knock(p)
	end
	if not spend(p, w.sta * 1.8) then
		return
	end
	air = air == true and w.kind == "melee"
	local clip = if air then w.light[#w.light] else w.heavy
	local tok = begin(p, Clips[clip].dur * 0.8 / w.rate)
	Hero.anim(p, clip, w.rate, 0)
	local lag = ping(p)
	local hits = Rig.hitTimes(clip, w.rate, 0)
	-- a heavy straight out of a block hits back harder; one from the air comes down with your weight behind it
	local kind = if air and airborne(p) then D.Blows.plunge else D.Blows.heavy
	local boost, weight = 1, 1
	if kind == D.Blows.plunge then
		boost = 1 + Hero.relic(p, "jump")
	end
	if w.fam == "Moonblade" and now() < (p.moonUntil or 0) and not air then
		kind, p.moonUntil = D.Blows.charged, 0
		boost = 1 + Hero.relic(p, "charge")
		Ctx.fx("hold", p.char, false, 1)
	end
	local counter = now() < (p.counterUntil or 0)
	if counter then
		p.counterUntil = 0
		boost, weight = math.max(boost, 1) * D.Blows.counter[1] * (1 + Hero.relic(p, "counter")), D.Blows.counter[2]
		Ctx.fx("counter", p.char)
	end
	if w.kind == "cast" then
		p.mana -= D.Mana.great
		p.castAt = now()
	end
	if fam(p) == "Greatsword" then
		p.armorUntil = now() + (hits[#hits] or 0.6) + 0.1
	end
	local times = {}
	for i, h in hits do
		times[i] = h - lag
	end
	bring(p, tok, clip, times, kind[1] * boost, kind[2] * weight, aim)
	p.swung = { t = now(), tok = tok, clip = clip, boost = boost, weight = weight, can = not air and not counter }
end

-- still holding the button: the blow waits, and grows
function Act.hold(p)
	local s = p.swung
	if not s or not s.can or p.token ~= s.tok or now() - s.t > 0.5 or not p.alive or p.downed then
		return
	end
	p.paid = true
	begin(p, 2.4)
	p.charge = { t = now(), from = s.t, clip = s.clip, boost = s.boost, weight = s.weight, tok = p.token }
	p.swung = nil
	Ctx.fx("hold", p.char, true)
end
function Act.release(p, aim)
	local c = p.charge
	if not c or c.tok ~= p.token or not p.alive or p.downed or not p.root then
		p.charge = nil
		return
	end
	local w = D.Weapons[p.weapon.type]
	local clip = Clips[c.clip]
	local k = math.clamp((now() - c.t) / 0.75, 0, 1)
	local wind = (clip.wind or 0) / w.rate
	local rest = math.max(0, wind - (now() - c.from)) -- let go before the weapon was even back
	local tok = begin(p, rest + (clip.dur * 0.8 - (clip.wind or 0)) / w.rate)
	p.staAt = math.max(p.nextAct, now() + (if p.spent then St.spent else St.wait))
	local lag = ping(p)
	local times = {}
	for i, h in Rig.hitTimes(c.clip, w.rate, 0) do
		times[i] = math.max(0.02, rest + h - wind - lag)
	end
	if fam(p) == "Greatsword" then
		p.armorUntil = now() + times[#times] + 0.15
	end
	local a, b = D.Blows.heavy, D.Blows.charged
	Ctx.fx("hold", p.char, false, k)
	if k > 0.6 then
		Ctx.did(p, "charge")
	end
	bring(p, tok, c.clip, times, (a[1] + (b[1] - a[1]) * k) * (1 + Hero.relic(p, "charge") * k) * c.boost, (a[2] + (b[2] - a[2]) * k) * c.weight, aim)
end

------------------------------------------------------------------- weapon arts, paid for in mana
local Art = {}
function Art.Sword(p, aim, on)
	on(1, function()
		swing(p, 1.5, 20, 11, 200, {}, false, {})
	end)
	on(2, function()
		shoot(p, "wave", flat(p.root.CFrame.LookVector).Unit, 2.1, 26, { speed = 74, radius = 5, life = 1.1, pierce = true, hug = true, art = true })
	end)
end
function Art.Scimitar(p, _, on, tok)
	on(1, function()
		for i = 0, 3 do
			later(p, tok, i * 0.075, function()
				swing(p, 0.95, 9, 11, 360, {}, false, { each = function(e)
					Ctx.Foes_.gather(e, "Blood", 1, p)
				end })
			end)
		end
	end)
end
function Art.Greatsword(p, _, on)
	p.armorUntil = now() + 1
	on(1, function()
		local look, from, n = flat(p.root.CFrame.LookVector).Unit, p.root.Position, {}
		swing(p, 1.6, 40, 12, 100, {}, false, {})
		for i = 1, 5 do
			task.delay(i * 0.07, function()
				local at = Ctx.ground(from + look * (4 + i * 6.5))
				Ctx.fx("geyser", at, 6, D.Heroes[p.hero].color)
				eachFoe(at, 6, function(e)
					n[e] = (n[e] or 0) + 1
					if n[e] <= 2 then -- a giant can stand on several at once
						Ctx.Foes_.hurt(e, Hero.damageFor(p, 0.95 * (1 + Hero.relic(p, "art")), e), 30, p, { heavy = true, art = true })
					end
				end)
			end)
		end
	end)
end
function Art.Maul(p, _, on)
	p.armorUntil = now() + 0.8
	on(1, function()
		local at = Ctx.ground(p.root.Position)
		Ctx.fx("toll2", at, 20, D.Heroes[p.hero].color)
		eachFoe(at, 20, function(e)
			Ctx.Foes_.hurt(e, Hero.damageFor(p, 2 * (1 + Hero.relic(p, "art")), e), 150 * (1 + Hero.relic(p, "poise")), p, { heavy = true, art = true })
		end)
	end)
end
function Art.Spear(p, _, on, tok)
	p.iUntil = math.max(p.iUntil, now() + 0.3)
	p.grace = math.max(p.grace or 0, now() + 1)
	local seen = {}
	on(0, function()
		for i = 0, 4 do
			later(p, tok, i * 0.045, function()
				swing(p, 3, 48, 12, 90, seen, false, {})
			end)
		end
	end)
end
function Art.Staff(p, aim, on)
	on(1, function()
		for i = 1, 9 do
			task.delay(i * 0.07, function()
				if p.root and p.alive then
					local tgt = nearestFoe(if finite(aim) then aim else p.root.Position + p.root.CFrame.LookVector * 30, 40)
					local up = CFrame.Angles(0, math.rad((i - 5) * 22), 0):VectorToWorldSpace(flat(p.root.CFrame.LookVector).Unit) + Vector3.new(0, 0.75, 0)
					shoot(p, "star", up.Unit, 0.62, 7, { speed = 56, homing = 11, target = tgt, life = 2.8, art = true })
				end
			end)
		end
	end)
end
function Art.Bow(p, aim, on)
	on(1, function()
		local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
		shoot(p, "arrow", dir, 3.4, 45, { speed = 270, radius = 3.4, pierce = true, art = true })
		Ctx.fx("gale", p.root.Position + dir * 3, dir)
	end)
end
local Use = require(script.Parent.Arts)(Hero, { swing = swing, shoot = shoot, later = later, aimDir = aimDir, aimPoint = aimPoint, nearest = nearestFoe, eachFoe = eachFoe }, Art)
-- the next weapon on the belt, or the one asked for
function Act.swap(p, i)
	if not can(p) or p.lesson or #p.bag < 2 then
		return
	end
	i = if type(i) == "number" and p.bag[i] then i else p.slot % #p.bag + 1
	if i == p.slot then
		return
	end
	p.slot = i
	p.weapon = p.bag[i]
	begin(p, 0.22)
	Hero.hold(p)
	Hero.anim(p, "Swap", 1, 0, true)
end
-- something out of the pouch
function Hero.pocket(p, id, n)
	for _, s in p.pouch do
		if s.id == id then
			local was = s.n
			s.n = math.min(D.Pouch.stack, s.n + (n or 1))
			Hero.pack(p)
			return s.n > was
		end
	end
	if #p.pouch >= D.Pouch.slots then
		return false
	end
	table.insert(p.pouch, { id = id, n = math.min(D.Pouch.stack, n or 1) })
	Hero.pack(p)
	return true
end
function Act.item(p, i, aim)
	local s = type(i) == "number" and p.pouch[i]
	if not s or not can(p) or p.hall or now() < p.itemAt then
		return
	end
	local item = D.Items[s.id]
	p.itemAt = now() + 0.8
	p.itemK = if Hero.relic(p, "pouch") > 0 then 1.5 else 1
	s.n -= 1
	if s.n <= 0 then
		table.remove(p.pouch, i)
	end
	local clip = if item.throw then "Throw" else "Drink"
	local tok = begin(p, if item.throw then 0.42 else 0.6)
	Hero.anim(p, clip, if item.throw then 1 else 1.7, 0, true)
	later(p, tok, if item.throw then 0.24 else 0.3, function()
		Use[s.id](p, aim)
		Hero.push(p)
	end)
	Hero.pack(p)
end
function Act.art(p, aim)
	if struggle(p) or not can(p) or p.spent then
		return
	end
	local w = D.Weapons[p.weapon.type]
	local a = w.art
	local cost = D.artCost(p.hero, p.weapon.type)
	if p.mana < cost then
		Ctx.fxTo(p.plr, "noMana")
		return
	end
	p.mana -= cost
	local tok = begin(p, a.busy)
	Hero.anim(p, a.clip, a.rate, 0)
	Ctx.fx("art", p.char, a.id)
	Ctx.did(p, "art")
	local hits, lag = Rig.hitTimes(a.clip, a.rate, 0), ping(p)
	Art[a.id](p, aim, function(i, fn) -- 0 is a breath before the first hit of the clip, for dashes
		later(p, tok, (if i == 0 then (Clips[a.clip].wind or 0) / a.rate else hits[math.min(i, #hits)] or 0.3) - lag, fn)
	end, tok)
	Hero.push(p)
end

local Moves = require(game:GetService("ReplicatedStorage").Shared.Moves)
local OVER = { Back = "RollBack", Left = "RollLeft", Right = "RollRight" } -- only how it looks to the others
local function footed(p, t)
	local pos, up = p.root.Position, p.root.AssemblyLinearVelocity.Y
	Ctx.ground(pos) -- refreshes what counts as solid
	local hit = workspace:Spherecast(pos, 1.3, Vector3.new(0, -9, 0), Ctx.solid)
	local gap = if hit then pos.Y - hit.Position.Y - (p.hum.HipHeight + p.root.Size.Y / 2) else 99
	if gap < 1.6 then
		return true
	elseif up > 6 then -- on the way up: that is a jump
		return false
	end
	return gap < 4.4 + math.max(0, -up) * 0.1 or t - (p.footT or 0) < 0.35 -- about to land, or only just over the edge
end
function Act.roll(p, how, again)
	if not p.alive or p.downed or not p.root then
		return
	end
	local t = now()
	if t < (p.rollAt or 0) or t < p.nextAct - 0.75 and p.lastHurt > t - 0.3 then
		return
	end
	if not footed(p, t) then -- nobody rolls on air. But the body arrives here a moment late, so one that has just landed is looked at once more
		if again ~= 1 then
			task.delay(0.1, Act.roll, p, how, 1)
		end
		return
	end
	if not spend(p, St.roll * (1 - Hero.relic(p, "lung"))) then
		return
	end
	-- the times come from the style this server put on the body, never from the message
	local way = Moves.Styles[p.char:GetAttribute("Style") or ""]
	local mine = way and (if p.planted and way.short then way.short elseif how == way.back.clip then way.back else way.dodge)
	local dur = if mine then mine.dur else 0.4
	local safe = math.min(0.44, dur + 0.04)
	p.rollAt, p.rolled = t + (if mine then dur + mine.rest - 0.08 else 0.4), t -- a little early, for messages that arrive bunched up
	begin(p, dur)
	p.iUntil = t + safe
	p.perfectUntil = t + math.min(0.26, safe)
	if mine and how == mine.clip then
		Hero.anim(p, how, mine.rate, 0)
	else
		Hero.anim(p, OVER[how] or "Roll", 1.1, 0)
	end
end

function Act.plant(p) -- a dodge asked for from behind a raised guard
	if not D.NewKit.Bastion or p.hero ~= "Bastion" or not p.alive or p.downed or p.spent or not (p.guard or can(p)) then
		return
	end
	p.guard, p.planted = true, true
	p.guardAt = now() - 1 -- this one never parries
	Hero.anim(p, "Brace", 1, 0)
	Ctx.fx("plant", p.root)
end
function Act.guard(p, on)
	p.planted = false
	if on == true and p.alive and not p.downed and not p.spent then
		if not p.guard and can(p) then
			-- repeated tapping cannot keep the parry window open
			local t = now()
			p.guardAt = if t - (p.guardOff or -9) > 0.45 then t else t - 1
			p.guard = true
			Hero.anim(p, "Guard", 1, 0)
			if t - p.lastHurt < 0.22 then
				Ctx.fxTo(p.plr, "timing", "late")
			end
		end
	elseif p.guard then
		p.guard = false
		p.guardOff = now()
		Hero.anim(p, "", 1, 0)
	end
end

function Act.sprint(p, on)
	on = on == true
	local t = now()
	if on and not p.sprint and p.alive and not p.downed and not p.hall and p.fight and not p.spent and t - (p.rushAt or -9) > 0.4 then
		drain(p, D.Move.push, 0.35) -- in a fight the push off costs a little
		p.rushAt = t
	end
	p.sprint = on
end

function Act.flask(p)
	local full = p.hp >= p.max
	local free = full and p.test and p.root ~= nil and (p.root.Position - D.Test).Magnitude < 700 -- to look at it, in the test zone
	if not can(p) or not free and (full or p.flasks <= 0) then
		return
	end
	local tok = begin(p, 0.95)
	p.drank = now() -- some of them watch for this
	Hero.anim(p, "Drink", 1.15, 0)
	later(p, tok, 0.5, function()
		if free then
			return
		end
		p.flasks -= 1
		Ctx.did(p, "flask")
		local amt = p.max * 0.48 * (1 + Hero.relic(p, "sip"))
		if Hero.relic(p, "brew") > 0 then
			p.brewUntil = now() + 8
			Ctx.fx("glowUp", p.root, D.Colors.ember)
		end
		Hero.heal(p, amt)
		if p.hero == "Oracle" then
			for _, q in Hero.living() do
				if q ~= p and (q.root.Position - p.root.Position).Magnitude < 36 then
					Hero.heal(q, amt * 0.6)
				end
			end
		end
	end)
end

local Skill, Ult = {}, {}

local HOOK = 62 -- studs the chain reaches
local function missed(p, wait_) -- caught nothing: soon ready again
	p.skillAt = math.min(p.skillAt, now() + wait_)
	local left = math.max(0, p.skillAt - now())
	p.plr:SetAttribute("SkillAt", workspace:GetServerTimeNow() + left)
	p.plr:SetAttribute("SkillCd", math.max(left, 0.1))
end
local function hook(p, aim)
	local tok = begin(p, 0.5)
	Hero.anim(p, "Throw", 1, 0)
	later(p, tok, 0.16, function()
		local o = p.root.Position
		local way = (if finite(aim) then aim else o + p.root.CFrame.LookVector * HOOK) - o
		way = if way.Magnitude > 0.5 then way.Unit else p.root.CFrame.LookVector
		Ctx.ground(o) -- refreshes what counts as solid
		local best, bd
		for _, e in Ctx.Foes do
			if e.hp > 0 and e.root then
				local to = e.root.Position - o
				local along = to:Dot(way)
				local off = (to - way * along).Magnitude - e.rad
				if along > 2 and along < HOOK + e.rad and off < 3.5 and (not bd or along < bd) and not workspace:Raycast(o, to, Ctx.solid) then
					best, bd = e, along
				end
			end
		end
		if Hero.relic(p, "h_wake") > 0 then
			shoot(p, "wave", flat(way).Magnitude > 0.1 and flat(way).Unit or flat(p.root.CFrame.LookVector).Unit, 1.8, 24, { speed = 80, radius = 5.5, life = 1, pierce = true, hug = true, oath = true })
		end
		if best then
			local e = best
			Ctx.fx("chain", p.root, e.root.Position)
			local size = Ctx.Foes_.sizeOf(e)
			Ctx.Foes_.hurt(e, Hero.damageFor(p, 0.8, e, true), 12, p, { light = true })
			if e.hp <= 0 then
				return
			end
			if (size == "small" or size == "knight") and not e.def.dummy then
				local back = flat(e.root.Position - o)
				if back.Magnitude > 7 then
					Ctx.Foes_.unfoot(e, 1.05)
					Hero.drag(e, o, 0.28)
				end
				return
			end
			p.grace = now() + 1.5
			Ctx.fxTo(p.plr, "yank", e.root.Position, e.rad + 4)
			return
		end
		local wall = workspace:Raycast(o, way * HOOK, Ctx.solid)
		if wall and math.abs(wall.Normal.Y) < 0.5 and wall.Material ~= Enum.Material.Water and flat(wall.Position - o).Magnitude > 10 then
			Ctx.fx("chain", p.root, wall.Position)
			p.grace = now() + 1.5
			Ctx.fxTo(p.plr, "yank", wall.Position, 3)
			return
		end
		Ctx.fx("chain", p.root, if wall then wall.Position else o + way * HOOK * 0.6)
		if Hero.relic(p, "h_wake") <= 0 then -- with that relic the wave has gone out all the same
			missed(p, 2)
		end
	end)
end
function Skill.Blade(p, aim)
	if D.NewKit.Blade then
		hook(p, aim)
		return
	end
	local tok = begin(p, 0.6)
	p.iUntil = now() + 0.4
	if Hero.relic(p, "h_wake") > 0 then
		later(p, tok, 0.34, function()
			shoot(p, "wave", flat(p.root.CFrame.LookVector).Unit, 1.8, 24, { speed = 80, radius = 5.5, life = 1, pierce = true, hug = true, oath = true })
		end)
	end
	Hero.anim(p, "DashSlash", 1.1, 0)
	local seen = {}
	for i = 0, 5 do
		later(p, tok, 0.2 + i * 0.05, function()
			swing(p, 2.4, 40, 11, 220, seen, false, { oath = true })
		end)
	end
end
local function undertow(p)
	local rate = 1.25
	local tok = begin(p, 1.45 / rate)
	Hero.anim(p, "Whirl", rate, 0)
	p.armorUntil = now() + 1.1
	later(p, tok, 0.34, function()
		local long = Hero.relic(p, "h_long") > 0
		local reach = if long then 36 else 24
		Ctx.fx("undertow", p.root, reach)
		eachFoe(p.root.Position, reach, function(e)
			local o = p.root.Position
			if not e.big and not e.def.boss and not e.def.dummy and not workspace:Raycast(o, e.root.Position - o, Ctx.solid) then
				Ctx.Foes_.unfoot(e, 1.2)
				Hero.drag(e, o, if long then 0.2 else 0.3)
			end
		end)
		if Hero.relic(p, "h_warm") > 0 then
			for _, q in Hero.living() do
				if (q.root.Position - p.root.Position).Magnitude < 42 then
					Hero.heal(q, q.max * 0.22)
				end
			end
		end
	end)
	for i, t in Clips.Whirl.hits do
		later(p, tok, t / rate + 0.06, function() -- just after the blade, so that the dragged are there
			eachFoe(p.root.Position, 12, function(e)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 0.45 + 0.15 * i, e, true), if i == 3 then 50 else 20, p, { heavy = i == 3 })
			end)
		end)
	end
end
function Skill.Bastion(p)
	if D.NewKit.Bastion then
		undertow(p)
		return
	end
	local tok = begin(p, 0.75)
	Hero.anim(p, "Bulwark", 1, 0)
	local long = if Hero.relic(p, "h_long") > 0 then 11 else 6
	later(p, tok, 0.32, function()
		Ctx.fx("ward", p.root, long)
		Ctx.fx("boom", Ctx.ground(p.root.Position), 15, D.Colors.ember, "ground")
		for _, q in Hero.living() do
			if (q.root.Position - p.root.Position).Magnitude < 42 then
				q.wardUntil = now() + long
				q.sta = q.maxSta
				if Hero.relic(p, "h_warm") > 0 then
					Hero.heal(q, q.max * 0.22)
				end
				if q ~= p then
					Ctx.fx("ward", q.root, long)
				end
			end
		end
		eachFoe(p.root.Position, 15, function(e)
			Ctx.Foes_.hurt(e, Hero.damageFor(p, 1.1, e, true), 60, p, { heavy = true })
		end)
	end)
end
function Hero.trace(e, id)
	if not id then
		return
	end
	local sung
	for _, q in Ctx.Players do
		sung = sung or q.hero == "Oracle"
	end
	if not sung then
		return
	end
	local till = now() + D.Trace.last
	e.trace, e.traceUntil = id, till
	if e.model:GetAttribute("Trace") ~= id then
		e.model:SetAttribute("Trace", id)
	end
	task.delay(D.Trace.last, function()
		if e.trace and e.traceUntil == till then
			e.trace = nil
			e.model:SetAttribute("Trace", nil)
		end
	end)
end
function Hero.carry(p, list) -- the traces an Oracle holds
	p.mix = list
	p.plr:SetAttribute("Mix", table.concat(list, ","))
end
local mend
local Verse = {}
function Verse.ring(p, at) -- two of salt and a star: water bursts up in a ring, then in the middle
	Ctx.fx("swell", at, 3, 15, 2.8, 0.1, 0.05, 0.5)
	for i = 0, 6 do
		task.delay(if i == 6 then 0.42 else i * 0.05, function()
			local a = i * 1.047
			local c = if i == 6 then at else Ctx.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 9)
			Ctx.fx("geyser", c, 6, D.Colors.sea)
			eachFoe(c, 6, function(e)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, if i == 6 then 4.2 else 2, e, true), if i == 6 then 70 else 30, p, { heavy = true, chain = true })
			end)
		end)
	end
end
function Verse.stars(p, at) -- two stars and salt: five fall one after the other, each after the nearest foe
	for i = 1, 5 do
		task.delay(i * 0.16, function()
			local tgt = nearestFoe(at, 26)
			local c = Ctx.ground(if tgt then tgt.root.Position else at)
			Ctx.fx("comet", c, 8, D.Colors.gold, 0.35)
			task.wait(0.35)
			eachFoe(c, 8, function(e)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 1.15, e, true), 18, p, { heavy = true, chain = true })
			end)
		end)
	end
end
function Verse.sun(p, at) -- three stars: one great one
	Ctx.fx("comet", at, 17, D.Colors.gold, 0.8)
	task.delay(0.8, function()
		Ctx.fx("boom", at, 17, D.Colors.gold)
		eachFoe(at, 17, function(e)
			Ctx.Foes_.hurt(e, Hero.damageFor(p, 5.6, e, true), 150, p, { heavy = true, chain = true })
		end)
	end)
end
function Verse.curse(p, at, el, n) -- an element among them: it bursts, and every foe there is full of it
	if el ~= "Storm" then
		Ctx.fx("comet", at, 13, D.Elements[el].color, 0.4)
	end
	task.delay(0.4, function()
		if el == "Storm" then
			Ctx.fx("strike", at, 46)
		end
		eachFoe(at, 13, function(e)
			Ctx.Foes_.hurt(e, Hero.damageFor(p, 1.8 + 0.6 * n, e, true), 40, p, { heavy = true, chain = true })
			if e.hp <= 0 then
				return
			end
			if el == "Ember" then
				e.burnUntil, e.burn, e.burnBy = now() + 4 + 2 * n, math.max(e.burn, Hero.damageFor(p, 0.3, e, true)), p
			elseif el == "Storm" then
				Ctx.fx("zap", at + Vector3.new(0, 14, 0), e.root.Position)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 0.5 * n, e, true), 20 * n, p, { chain = true })
			else
				Ctx.Foes_.gather(e, el, 2 + 2 * n, p)
			end
		end)
	end)
end
local function take(p, aim)
	local best, bd = nil, math.huge
	for _, e in Ctx.Foes do
		if e.hp > 0 and e.trace and (e.root.Position - p.root.Position).Magnitude < D.Trace.reach + e.rad then
			local d = (e.root.Position - (if finite(aim) then aim else p.root.Position)).Magnitude
			if d < bd then
				best, bd = e, d
			end
		end
	end
	if not best then
		missed(p, 0.3)
		Ctx.fxTo(p.plr, "note", "No trace near you. Hit a foe with a spell first", D.Colors.sea)
		return false
	end
	local list = table.clone(p.mix or {})
	table.insert(list, best.trace)
	Ctx.fx("take", best.root.Position, p.root, D.traceColor(best.trace))
	best.trace = nil
	best.model:SetAttribute("Trace", nil)
	Hero.carry(p, list)
	p.mana = math.min(p.maxMana, p.mana + D.Trace.mana)
	missed(p, 0.35)
	Hero.push(p)
	return true
end
local function sing(p, aim)
	local n, el = { Salt = 0, Star = 0 }, nil
	for _, id in p.mix do
		n[id] = (n[id] or 0) + 1
		if D.Elements[id] and (not el or n[id] > n[el]) then
			el = id
		end
	end
	Hero.carry(p, {})
	if n.Salt == 3 then
		mend(p)
		return
	end
	local tok = begin(p, 0.75)
	p.iUntil = math.max(p.iUntil, now() + 0.3)
	Hero.anim(p, "CastBig", 1.8, 0)
	local at = aimPoint(p, aim, 70)
	later(p, tok, 0.82 / 1.8, function()
		if el then
			Verse.curse(p, at, el, n[el])
		else
			Verse[if n.Star == 3 then "sun" elseif n.Star == 2 then "stars" else "ring"](p, at)
		end
	end)
end
function Skill.Oracle(p, aim)
	if not D.NewKit.Oracle then
		mend(p)
	elseif #(p.mix or {}) < 3 then
		return take(p, aim)
	else
		sing(p, aim)
	end
end
function mend(p)
	local tok = begin(p, 0.9)
	Hero.anim(p, "Plant", 1.6, 0)
	later(p, tok, 0.48, function()
		Ctx.fx("tide", Ctx.ground(p.root.Position), 34)
		if Hero.relic(p, "h_scald") > 0 then
			eachFoe(p.root.Position, 34, function(e)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 2, e, true), 30, p, { heavy = true })
				if e.hp > 0 then
					e.burnUntil, e.burn, e.burnBy = now() + 5, math.max(e.burn, Hero.damageFor(p, 0.3, e, true)), p
				end
			end)
		end
		for _, q in Ctx.Players do
			if q.root and q.alive and not q.waking and (q.root.Position - p.root.Position).Magnitude < 40 then
				if q.downed then
					q.downHP -= 0.6 / math.max(1, q.falls or 1)
					if q.downHP < 0.01 then
						Hero.revive(q, p)
					end
				else
					Hero.heal(q, q.max * (0.2 + 0.0035 * p.st.fai)) -- faith mends
					q.regenUntil = now() + 6
					if Hero.relic(p, "h_hum") > 0 then
						q.mana, q.sta = math.min(q.maxMana, q.mana + q.maxMana * 0.4), q.maxSta
					end
				end
			end
		end
	end)
end
local function thornmark(p, aim)
	local tok = begin(p, 0.5)
	p.iUntil, p.grace = math.max(p.iUntil, now() + 0.6), math.max(p.grace, now() + 1)
	Hero.anim(p, "DashSlash", 1.25, 0)
	local seen = {}
	for i = 0, 10 do -- runs on past the dash: the server sees the player arrive late
		later(p, tok, 0.18 + i * 0.045, function()
			eachFoe(p.root.Position, 6, function(e)
				if seen[e] then
					return
				end
				seen[e] = true
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 1, e, true), 14, p, { heavy = true })
				if e.hp <= 0 or e.invuln then
					return
				end
				if Hero.relic(p, "h_cold") > 0 then
					Ctx.Foes_.gather(e, "Frost", 3, p)
					if e.hp <= 0 or e.invuln then
						return
					end
				end
				if now() >= e.markUntil then
					e.spot = nil
				end
				if not e.spot and now() >= (e.spotRest or 0) then
					e.spot = e.max * (if e.def.boss then D.Mark.boss elseif e.def.elite then D.Mark.elite else D.Mark.foe)
				end
				e.markUntil = now() + D.Mark.last
				Ctx.fx("marked", e.model, D.Mark.last)
			end)
		end)
	end
	if Hero.relic(p, "h_more") <= 0 then -- with that relic the arrows have flown all the same
		task.delay(0.7, function()
			if not next(seen) and p.plr.Parent then
				missed(p, 5) -- longer than the hook: this one cannot be hurt on the way
			end
		end)
	else
		later(p, tok, 0.45, function()
			local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
			for i = -4, 4 do
				shoot(p, "arrow", CFrame.Angles(0, math.rad(i * 5), 0):VectorToWorldSpace(dir), 0.8, 8, { speed = 190, pierce = true, oath = true })
			end
		end)
	end
end
function Skill.Ranger(p, aim)
	if D.NewKit.Ranger then
		thornmark(p, aim)
		return
	end
	local tok = begin(p, 0.55)
	Hero.anim(p, "Bow1", 1.2, 0)
	later(p, tok, 0.26, function()
		local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
		local n = if Hero.relic(p, "h_more") > 0 then 4 else 2
		local cold = Hero.relic(p, "h_cold") > 0
		for i = -n, n do
			shoot(p, "arrow", CFrame.Angles(0, math.rad(i * (if n > 2 then 5 else 7)), 0):VectorToWorldSpace(dir), 1.05, 12, { speed = 190, pierce = true, mark = true, oath = true, also = if cold then function(e)
				Ctx.Foes_.gather(e, "Frost", 2, p)
			end else nil })
		end
	end)
end

local function raise(p, q)
	if q ~= p and q.downed and not q.waking then
		Hero.revive(q, p)
	end
end
function Ult.Blade(p)
	if D.NewKit.Blade then -- let go of in Act.loose
		local tok = begin(p, 2.6)
		p.iUntil = now() + 2.5
		p.blast = { t = now(), tok = tok }
		Hero.anim(p, "Bash", 1, 9)
		later(p, tok, 2.1, function()
			Act.loose(p)
		end)
		return
	end
	local tok = begin(p, 1.5)
	p.iUntil = now() + 1.2
	p.grace = now() + 2
	Hero.anim(p, "LeapSlam", 1.1, 0)
	later(p, tok, 1.05 / 1.1, function()
		local at = Ctx.ground(p.root.Position + flat(p.root.CFrame.LookVector).Unit * 4)
		local function land(k)
			Ctx.fx("boom", at, 20, D.Colors.gold, "ult")
			eachFoe(at, 20, function(e)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 6 * k, e, true), 160 * k, p, { heavy = true })
			end)
		end
		land(1)
		if Hero.relic(p, "h_again") > 0 then
			task.delay(0.7, land, 0.55)
		end
	end)
end
function Act.loose(p, aim)
	local c = p.blast
	p.blast = nil
	if not c or c.tok ~= p.token or not p.alive or p.downed or not p.root then
		return
	end
	local wind, held = Clips.Bash.wind, now() - c.t
	local k = math.clamp((held - wind) / D.Blast.full, 0, 1)
	local rest = math.max(0, wind - held)
	local tok = begin(p, rest + 0.68)
	p.iUntil = now() + rest + 0.5
	Ctx.fx("hold", p.char, false, k)
	later(p, tok, rest + 0.1, function()
		local way = flat(aimDir(p, aim, p.root.Position))
		way = if way.Magnitude > 0.1 then way.Unit else flat(p.root.CFrame.LookVector).Unit
		local a, b, from, v = D.Blast.weak, D.Blast.strong, p.root.Position, {}
		for i = 1, 4 do
			v[i] = a[i] + (b[i] - a[i]) * k
		end
		local function go(part_)
			Ctx.fx("blast", from, way, v[3], k)
			eachFoe(from + way * v[3] / 2, v[3] / 2 + v[4], function(e)
				local d = flat(e.root.Position - from)
				local along = d:Dot(way)
				if along > -3 and along < v[3] + e.rad and (d - way * along).Magnitude < v[4] + e.rad then
					Ctx.Foes_.hurt(e, Hero.damageFor(p, v[1] * part_, e, true), v[2] * part_, p, { heavy = true })
				end
			end)
		end
		go(1)
		if Hero.relic(p, "h_again") > 0 then
			task.delay(0.5, go, 0.55)
		end
	end)
end
local function bellfall(p)
	local tok = begin(p, 1.5)
	p.iUntil = now() + 1.6
	Hero.anim(p, "LeapSlam", 1.1, 0)
	later(p, tok, 1.05 / 1.1, function()
		local at = Ctx.ground(p.root.Position + flat(p.root.CFrame.LookVector).Unit * 3)
		local function land(k)
			Ctx.fx("boom", at, 18, D.Colors.ember)
			eachFoe(at, 18, function(e)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 3.6 * k, e, true), 240 * k, p, { heavy = true })
			end)
		end
		land(1)
		if Hero.relic(p, "h_again") > 0 then
			task.delay(0.8, land, 0.55)
		end
		local r, last = D.Refuge.reach, D.Refuge.last
		Ctx.fx("refuge", at, r, last)
		local function near(q)
			return q.root and (q.root.Position - at).Magnitude < r
		end
		for _, q in Ctx.Players do
			if near(q) then
				raise(p, q)
			end
		end
		local ends = now() + last
		while now() < ends do
			for _, q in Ctx.Players do
				if near(q) and q.alive then
					q.refugeUntil = math.min(ends, now() + 0.2)
				end
			end
			task.wait(0.1)
		end
	end)
end
function Ult.Bastion(p, aim)
	if D.NewKit.Bastion then
		bellfall(p)
		return
	end
	local tok = begin(p, 1.1)
	p.iUntil = now() + 0.9
	Hero.anim(p, "Roar", 1.6, 0)
	local at = aimPoint(p, aim, 48)
	later(p, tok, 0.35, function()
		local function fall(k)
			Ctx.fx("bell", at, 0.8)
			task.delay(0.8, function()
				Ctx.fx("boom", at, 24, D.Colors.ember, "ult")
				eachFoe(at, 24, function(e)
					Ctx.Foes_.hurt(e, Hero.damageFor(p, 3.2 * k, e, true), 280 * k, p, { heavy = true })
				end)
			end)
		end
		fall(1)
		if Hero.relic(p, "h_again") > 0 then
			task.delay(1.3, fall, 0.6)
		end
	end)
end
function Ult.Oracle(p, aim)
	local tok = begin(p, 1.3)
	p.iUntil = now() + 0.9
	Hero.anim(p, "CastBig", 1.15, 0)
	if D.NewKit.Oracle then
		later(p, tok, 0.7, function()
			local last = D.Song.last * (if Hero.relic(p, "h_more") > 0 then 1.5 else 1)
			Ctx.fx("song", p.root.Position, D.Song.reach)
			eachFoe(p.root.Position, D.Song.reach, function(e)
				local till = now() + last
				e.songUntil = till
				e.model:SetAttribute("Song", true)
				task.delay(last, function()
					if e.songUntil == till then
						e.model:SetAttribute("Song", nil)
					end
				end)
				Ctx.Foes_.hurt(e, Hero.damageFor(p, 1.5, e, true), 40, p, { heavy = true, chain = true })
			end)
		end)
		return
	end
	local at = aimPoint(p, aim, 80)
	later(p, tok, 0.7, function()
		for i = 1, if Hero.relic(p, "h_more") > 0 then 15 else 10 do
			task.delay(i * 0.17, function()
				local a, r = math.random() * 6.28, math.sqrt(math.random()) * 15
				local tgt = nearestFoe(at, 26)
				local c = Ctx.ground((if tgt and i % 2 == 0 then tgt.root.Position else at) + Vector3.new(math.cos(a) * r * 0.6, 0, math.sin(a) * r * 0.6))
				Ctx.fx("comet", c, 11, D.Colors.sea, 0.4)
				task.wait(0.4)
				eachFoe(c, 11, function(e)
					Ctx.Foes_.hurt(e, Hero.damageFor(p, 1.25, e, true), 14, p, { heavy = true, ranged = true })
				end)
			end)
		end
	end)
end
function Ult.Ranger(p, aim)
	local tok = begin(p, 1)
	p.iUntil = now() + 0.7
	Hero.anim(p, "BowUp", 1.2, 0)
	if D.NewKit.Ranger then
		later(p, tok, 0.48, function()
			local function loose()
				if not p.root then
					return
				end
				local dir = aimDir(p, aim, p.root.Position + Vector3.new(0, 1.2, 0))
				shoot(p, "great", dir, 7, 120, { speed = 240, radius = 3.5, life = 1, pierce = true, ghost = true, oath = true, raise = function(q)
					raise(p, q)
				end })
				Ctx.fxTo(p.plr, "recoil", -flat(dir) * 0.6)
			end
			loose()
			if Hero.relic(p, "h_long") > 0 then
				task.delay(0.45, loose)
			end
		end)
		return
	end
	local at = aimPoint(p, aim, 95)
	later(p, tok, 0.48, function()
		local n = if Hero.relic(p, "h_long") > 0 then 24 else 12
		Ctx.fx("arrows", at, 22, 0.4 + n * 0.25)
		for i = 1, n do
			task.delay(0.45 + i * 0.25, function()
				eachFoe(at, 22, function(e)
					Ctx.Foes_.hurt(e, Hero.damageFor(p, 0.72, e, true), 9, p, { ranged = true })
				end)
			end)
		end
	end)
end

function Act.skill(p, aim)
	if not can(p) or p.spent or now() < p.skillAt then
		return
	end
	local cd = D.Heroes[p.hero].skillCd * (1 - math.min(0.5, Hero.relic(p, "skill")))
	if p.hero == "Blade" and Hero.relic(p, "h_step") > 0 and now() > (p.stepAt or 0) then
		p.stepAt = now() + cd -- the first of two: ready again almost at once
		cd = 0.7
	end
	p.skillAt = now() + cd
	p.plr:SetAttribute("SkillAt", workspace:GetServerTimeNow() + cd)
	p.plr:SetAttribute("SkillCd", cd)
	if Skill[p.hero](p, aim) ~= false then
		Ctx.did(p, "power", "skill")
	end
end
function Act.ult(p, aim)
	if not can(p) or p.spent or p.ult < 1 then
		return
	end
	p.ult = 0
	Ctx.fx("ultcast", p.root, D.Heroes[p.hero].color)
	Ult[p.hero](p, aim)
	Ctx.did(p, "power", "ult")
	Hero.push(p)
end

function Act.interact(p, inst)
	if p.memory and typeof(inst) == "Instance" then
		if p.memory.touch then
			p.memory.touch(inst)
		end
		return
	end
	if can(p) and typeof(inst) == "Instance" then
		Ctx.World.interact(p, inst)
	end
end

function Act.climb(p, on)
	if p.char then
		Ctx.fx("climb", p.char, on == true)
	end
end

function Act.leap(p) -- off the edge
	if p.dream and not p.dream.leapt then
		p.dream.leapt = true
		Ctx.fx("leap", p.char)
	end
end

function Act.level(p, many)
	many = if type(many) == "number" and many == many then math.clamp(math.floor(many), 1, D.Run.maxLevel) else 1
	if not p.alive or p.downed or p.level >= D.Run.maxLevel or not Ctx.World.nearShrine(p) then
		return
	end
	local n = 0
	while n < many and p.level < D.Run.maxLevel and p.tolls >= D.levelCost(p.level) do
		p.tolls -= D.levelCost(p.level)
		p.level += 1
		n += 1
	end
	if n > 0 then
		Hero.recalc(p, true)
		Ctx.fx("levelup", p.root, p.level)
		Hero.push(p)
	end
end

function Act.ready(p, hero)
	Ctx.Run.ready(p, hero)
end
-- spending marks, in the belfry only. A second press on something owned carries it or sets it down
local function shop(p, list, id, slot, none)
	if p.alive and not p.hall or not p.loaded or type(id) ~= "string" then
		return
	end
	for _, it in list do
		if it.id == id then
			if it.tale and not p.owned[id] then
				Ctx.fxTo(p.plr, "note", "This one is not for sale. It waits at the end of a story", D.Colors.gold)
				return
			end
			if it.cost > 0 and not p.owned[id] then
				if p.profile.marks < it.cost then
					return
				end
				p.profile.marks -= it.cost
				p.owned[id] = true
				p[slot] = id
			else
				p[slot] = if p[slot] == id then none else id
			end
			Ctx.Run.publish(p)
			Ctx.Run.saveSoon(p)
			return
		end
	end
end
function Act.keep(p, id)
	shop(p, D.Keeps, id, "keep", "")
end
function Act.dye(p, id)
	shop(p, D.Dyes, id, "dye", "sworn")
	if p.hall and p.char then
		D.dye(p.char, p.hero, p.dye)
	end
end
function Act.aura(p, id)
	shop(p, D.Auras, id, "aura", "")
	Hero.adorn(p, p.char)
end
function Act.trail(p, id)
	shop(p, D.Trails, id, "trail", "")
	if p.hall and p.char then
		Ctx.equip(p.char, p.weapon.type, 1) -- a fresh weapon picks up the new colour
		Hero.paint(p, p.char)
	end
end
function Act.meal(p, id)
	for _, m in D.Meals do
		if m.id == id and p.hall then
			p.meal = if p.meal == id then "" else id
			p.plr:SetAttribute("Meal", p.meal)
		end
	end
end
-- the armoury racks: try any weapon at the straw, free
function Act.try(p, kind)
	if (p.hall or p.test) and type(kind) == "string" and D.Weapons[kind] then
		Hero.giveWeapon(p, { type = kind, rarity = 1, name = D.Weapons[kind].names[1] })
	end
end
function Act.buy(p, inst, i)
	Ctx.World.buy(p, inst, i)
end
function Act.tide(p, n)
	if type(n) == "number" and n % 1 == 0 and n >= 1 and n <= p.profile.tide + 1 and n <= #D.Tides and (p.hall or not p.alive) then
		p.tide = n
		p.plr:SetAttribute("Tide", n)
	end
end
-- swear a different oath, on the spot
function Act.oath(p, id)
	if not p.hall or p.ready or type(id) ~= "string" or not D.Heroes[id] or id == p.hero or not p.root or now() < (p.oathAt or 0) then
		return
	end
	p.oathAt = now() + 1.2
	p.hero = id
	local w = D.Heroes[id].weapon
	p.weapon = { type = w, rarity = 1, name = D.Weapons[w].names[1] }
	Hero.spawn(p, p.root.CFrame - Vector3.new(0, 3, 0), true)
	Ctx.fx("levelup", p.root, 0)
end
-- how this player likes the game shown and heard
function Act.option(p, id)
	for _, o in D.Options do
		if o.id == id and p.loaded then
			p.profile[id] = (p.profile[id] + 1) % #o.values
			Ctx.Run.publish(p)
			Ctx.Run.saveSoon(p)
		end
	end
end
function Act.unready(p)
	if p.hall and not Ctx.Run.active then
		p.ready = false
		p.plr:SetAttribute("Ready", false)
	end
end
function Act.gather(p) -- a second touch steps back
	if p.hall and p.ready then
		Act.unready(p)
	else
		Ctx.Run.ready(p, p.hero)
	end
end
function Act.vote(p, id)
	p.vote = if type(id) == "string" and table.find(D.Finals, id) then id else nil
	p.plr:SetAttribute("Vote", p.vote or "")
end
-- which island to wake on. "calm" is the island as it always was
function Act.dream(p, id)
	p.dreamVote = if type(id) == "string" and (id == "calm" or table.find(D.Realm.ShiftOrder, id)) and p.dreamVote ~= id then id else nil
	p.plr:SetAttribute("DreamVote", p.dreamVote or "")
end
-- one button to talk to the party: a foe, a find, a place, or a call for help
function Act.mark(p, pos, inst)
	local t = now()
	if not p.ready or not p.alive or not p.root or t < (p.markAt or 0) then
		return
	end
	local kind, label, at, target = nil, nil, nil, nil
	if p.downed then
		kind, label, at, target = "help", "Raise me", p.root.Position, p.root
	elseif typeof(inst) == "Instance" and Ctx.Foes[inst] then
		kind, label, target = "foe", Ctx.Foes[inst].def.name, Ctx.Foes[inst].root
		at = target.Position
	elseif typeof(inst) == "Instance" and inst:IsA("BasePart") and inst:HasTag("Interact") then
		kind, label, at = "find", inst:GetAttribute("Label") or "A find", inst.Position
	elseif finite(pos) then
		kind, label, at = "go", "Go here", pos
	end
	if not at or (at - p.root.Position).Magnitude > 1200 then
		return
	end
	p.markAt = t + 0.6
	Ctx.fx("mark", p.plr, kind, label, at, target)
end
function Act.giveup(p)
	if p.downed then
		p.downUntil = 0
	end
end

function Hero.gain(p, tolls)
	tolls = math.floor(tolls * (1 + Hero.relic(p, "tolls")))
	p.tolls += tolls
	return tolls
end

------------------------------------------------------------------- network entry: rate limited, every argument checked in the handlers
local budget = {}
Ctx.Net.Act.OnServerEvent:Connect(function(plr, kind, ...)
	local p = Ctx.Players[plr]
	local fn = type(kind) == "string" and Act[kind]
	if not p or not fn then
		return
	end
	local b = budget[plr] or { n = 40, t = now() }
	budget[plr] = b
	b.n = math.min(40, b.n + (now() - b.t) * 22)
	b.t = now()
	if b.n < 1 then
		return
	end
	b.n -= 1
	if p.hall and (kind == "light" or kind == "heavy" or kind == "skill" or kind == "ult" or kind == "art") and not Ctx.Hall.inYard(p) then
		return -- blades stay sheathed indoors
	end
	fn(p, ...)
end)
Players.PlayerRemoving:Connect(function(plr)
	budget[plr] = nil
	descCache[plr] = nil
end)

------------------------------------------------------------------- per-frame upkeep
local acc = 0
local function walled(pos) -- something to hold on to within reach
	for i = 0, 7 do
		if workspace:Raycast(pos, Vector3.new(math.cos(i * 0.785) * 9, 0, math.sin(i * 0.785) * 9), Ctx.solid) then
			return true
		end
	end
	return false
end
function Hero.step(dt)
	local t = now()
	acc += dt
	local push = acc > 0.1
	if push then
		acc = 0
	end
	for _, p in Ctx.Players do
		if p.alive and p.root and p.root.Parent then
			if p.downed then
				p.hum.WalkSpeed = 0
				if t > p.downUntil then
					Ctx.Run.bledOut(p)
				end
			else
				if push then
					local pos = p.root.Position
					if (p.falls or 0) > 0 and t - p.fallAt > D.Falls.fade then
						p.falls, p.fallAt = p.falls - 1, t
						Hero.push(p)
					end
					if p.lost and (p.lost.pos - pos).Magnitude < 7 then
						local n = p.lost.n
						p.tolls += n
						Hero.lose(p)
						Hero.push(p)
						Ctx.fxTo(p.plr, "tolls", n, pos)
						Ctx.fxTo(p.plr, "note", "You have your tolls back", D.Colors.gold)
					end
					if pos.Y - Ctx.floor(pos, 1).Y < p.hum.HipHeight + p.root.Size.Y / 2 + 1.6 then
						p.footT = t -- when the ground was last under them
					end
					p.fight = false
					for _, e in Ctx.Foes do
						if e.target == p and not e.def.dummy and e.root and (e.root.Position - p.root.Position).Magnitude < 75 then
							p.fight = true
							break
						end
					end
				end
				-- far from any fight the legs never tire. With something after you, every stride of a sprint is paid for
				if p.fight and p.sprint and not p.spent and p.root and flat(p.root.AssemblyLinearVelocity).Magnitude > 16 and t > p.nextAct then
					drain(p, D.Move.tire * dt, 0.35)
				end
				if p.spent and p.sta >= p.maxSta * St.back then
					Hero.rested(p)
				end
				if t > p.staAt then
					p.sta = math.min(p.maxSta, p.sta + dt * St.refill * (1 + Hero.relic(p, "staRegen")) * (if p.guard then St.guard else 1))
				end
				p.mana = math.min(p.maxMana, p.mana + dt * (if (p.hall or p.test) and now() - (p.castAt or -9) > 2.5 then 9 else D.Mana.regen) * (1 + Hero.relic(p, "mana")))
				if t < p.regenUntil then
					p.hp = math.min(p.max, p.hp + p.max * 0.03 * dt)
				end
				p.ult = math.min(1, p.ult + dt * (if p.hall then 0.15 else 0.0045) * (1 + Hero.relic(p, "ult")))
				if t < (p.honeyUntil or 0) then
					p.hp = math.min(p.max, p.hp + p.max * p.honey * dt)
				end
				if p.oil and t > p.oilUntil then
					p.oil = nil
					Hero.paint(p, p.char)
				end
				local quick = t < (p.featherUntil or 0)
				if quick then
					p.sta = p.maxSta
				end
				p.fleet = 1 + Hero.relic(p, "fleet") + (if quick then 0.35 else 0)
				local spd = (if p.hero == "Ranger" then 1.08 else 1) * p.fleet
				local busy = t < p.nextAct
				p.hum.WalkSpeed = (if p.guard then D.Move.guard elseif busy then D.Move.busy elseif p.spent then D.Move.walk * St.slow elseif p.sprint then D.Move.sprint else D.Move.walk) * spd * (if p.fast then 4 else 1)
			end
			-- movement sanity: generous budget, snaps back only blatant teleports
			if p.dream then
				descend(p, t)
			elseif t - p.safeT > 1 then
				local pos = p.root.Position
				local moved = flat(pos - p.safePos).Magnitude / (t - p.safeT)
				local open = t > p.grace and not p.fast
				-- a lunge may be quick, but nobody runs faster than a full surge for long
				p.drift = if open then math.max(0, (p.drift or 0) + moved - 46 * math.max(1, p.fleet or 1)) else 0
				-- and nobody hangs in the open air: no floor below, no wall beside, not falling
				local aloft = open and p.root.AssemblyLinearVelocity.Y > -8 and pos.Y - Ctx.floor(pos).Y > 16 and not walled(pos)
				p.aloft = if aloft then (p.aloft or 0) + 1 else 0
				if open and (moved > 95 or p.drift > 130) then
					p.drift = 0
					p.char:PivotTo(CFrame.new(p.safePos + Vector3.new(0, 2, 0)))
				elseif p.aloft > 4 then
					p.aloft, p.grace = 0, t + 2
					p.char:PivotTo(CFrame.new(Ctx.floor(pos) + Vector3.new(0, 4, 0)))
					p.root.AssemblyLinearVelocity = Vector3.zero
				elseif p.hall and pos.Y < D.Hall.origin.Y - 53.5 then
					local home = Ctx.Hall.home()
					p.grace = t + 3
					p.char:PivotTo(home + Vector3.new(0, 4, 0))
					p.safePos = home.Position
				elseif pos.Y < -1 then -- the open sea is no place to swim: it throws you back where you last stood dry
					local back = p.dry or p.safePos
					p.grace = t + 3
					p.char:PivotTo(CFrame.new(back + Vector3.new(0, 3, 0)))
					p.root.AssemblyLinearVelocity = Vector3.zero
					p.safePos = back
					Hero.hurt(p, p.max * 0.12, { pure = true })
					Ctx.fxTo(p.plr, "note", "The sea throws you back", D.Colors.sea)
				else
					p.safePos = pos
					if pos.Y > 5 and pos.Y - Ctx.floor(pos).Y < 6 then
						p.dry = pos
					end
				end
				p.safeT = t
			end
			if push then
				Hero.push(p)
			end
		end
	end
end

Hero.Act = Act
return Hero
