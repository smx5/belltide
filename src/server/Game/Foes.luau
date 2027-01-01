-- Enemies and bosses: stock R15 rigs, telegraphed attacks, stance breaking, phases.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Ctx = require(script.Parent.Ctx)
local D, Clips, Rig = Ctx.D, Ctx.Clips, Ctx.Rig
local now, flat = Ctx.now, Ctx.flat

local Foes = {}
Ctx.Foes_ = Foes
Foes.sizeOf = function(e) -- small, knight, big, elite, boss
	return require(RS.Shared:WaitForChild("Weight")).size(e.def)
end
Ctx.Wild = require(script.Parent.Wild)
Foes.scale = { hp = 1, dmg = 1 }
local TELL = D.Tell
local Weight = require(RS.Shared:WaitForChild("Weight"))

------------------------------------------------------------------- spawning
function Foes.spawn(kind, pos, o)
	o = o or {}
	local def = D.Enemies[kind]
	local src = RS.Assets.Rigs:FindFirstChild(def.outfit or kind) or RS.Assets.Rigs:FindFirstChild("Husk")
	local m = src:Clone()
	m.Name = def.name
	local hum, root = m.Humanoid, m.HumanoidRootPart
	m:ScaleTo(def.scale)
	root.Anchored = false -- one of the models is kept pinned, and pinned it could never walk
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.BreakJointsOnDeath, hum.RequiresNeck, hum.AutoRotate = false, false, false
	hum.MaxHealth, hum.Health = 1e6, 1e6
	for _, s in { "FallingDown", "Ragdoll", "Climbing", "Swimming", "Seated", "Dead" } do
		hum:SetStateEnabled(Enum.HumanoidStateType[s], false)
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "Foes"
			d.CanTouch = false
		end
	end
	if def.weapon then
		local w = Ctx.equip(m, def.weapon, def.scale)
		if w then
			w.CollisionGroup = "Foes"
		end
	end
	m:SetAttribute("Stance", def.stance)
	m:SetAttribute("Rigged", true)
	m:SetAttribute("Foe", kind)
	m:SetAttribute("Boss", def.boss == true)
	m:SetAttribute("Elite", def.elite == true)
	if def.boss then
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness = Color3.fromRGB(236, 230, 255), 30, 0.45
		glow.Parent = m:FindFirstChild("Head") or root
	end
	if def.tone then -- captains wear their own colour over the common armour
		Ctx.dye(m, def.tone, 0.45)
	end
	local look = not def.boss and not o.plain and Ctx.World and D.Realm.Shifts[Ctx.World.shift]
	if look then -- the dream stains everybody who lives in it
		Ctx.dye(m, look.look.foe, 0.42)
	end
	if def.glow then
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = def.glow, 14, 0.8
		l.Parent = root
		local h = Instance.new("Highlight")
		h.FillColor, h.FillTransparency, h.OutlineColor = def.glow, 0.45, def.glow
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = m
	end
	local at = Instance.new("Attachment")
	at.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = at
	ao.MaxTorque, ao.Responsiveness = 1e9, if def.boss then 14 else 20
	ao.RigidityEnabled = false
	ao.CFrame = CFrame.Angles(0, o.yaw or math.random() * 6.28, 0)
	ao.Parent = root

	local B, grand = D.Balance, def.boss or def.elite
	local hp = math.floor(def.hp * Foes.scale.hp * (o.hp or 1) * (if def.dummy then 1 elseif grand then B.bossHp else B.foeHp))
	local foot = hum.HipHeight + root.Size.Y / 2
	m:PivotTo(CFrame.new(pos + Vector3.new(0, foot + 0.3, 0)) * ao.CFrame.Rotation)
	m.Parent = Ctx.Live
	m:AddTag("Rig")
	pcall(root.SetNetworkOwner, root, nil)
	local e = {
		model = m, root = root, hum = hum, def = def, kind = kind, hp = hp, max = hp, poise = def.poise, dmg = def.dmg * Foes.scale.dmg * (if grand then B.bossDmg else B.foeDmg),
		ao = ao, home = pos, foot = foot, rad = 1.6 * def.scale, nextAtk = now() + 0.6 + math.random(), cds = {}, busy = false, staggerUntil = 0,
		token = 0, phase = 1, strafe = if math.random() < 0.5 then 1 else -1, build = {}, slowUntil = 0, markUntil = 0, openUntil = 0, burnUntil = 0, burn = 0, camp = o.camp, poiseAt = 0, born = now(),
		onDeath = o.onDeath, plain = o.plain, face = nil, parries = 0, parryT = 0,
		big = grand or def.poise >= 120, -- these break into a critical; the rest only stumble
	}
	m:SetAttribute("MaxHP", hp)
	m:SetAttribute("HP", hp)
	Ctx.Foes[m] = e
	if o.intro then
		e.busy = true
		local how = if type(o.intro) == "string" then o.intro else nil
		Ctx.fx("anim", m, how or "Roar", 1, 0)
		if not how then
			Ctx.fx("boom", pos, 16 * def.scale / 2, def.color or D.Colors.sea, "arrive")
		end
		e.invuln = how ~= nil
		task.delay(if how then 3.3 else 2.4, function()
			e.busy = false
			if how then
				e.invuln = false
			end
		end)
	elseif o.rise then
		Ctx.fx("rise", pos, def.scale)
	end
	return e
end

function Foes.remove(e)
	Ctx.Foes[e.model] = nil
	e.token += 1
	e.hp = 0
	e.model:Destroy()
end
function Foes.clear() -- the island and the arena only: lessons and memories look after their own
	for _, e in table.clone(Ctx.Foes) do
		if not e.def.dummy and flat(e.home - D.Test).Magnitude > 700 and not e.plain then
			Foes.remove(e)
		end
	end
end

local function die(e, p)
	Ctx.Foes[e.model] = nil
	e.token += 1
	e.model:SetAttribute("HP", 0)
	e.model:SetAttribute("Dead", true)
	e.hum:Move(Vector3.zero)
	e.hum.WalkSpeed = 0
	e.ao.Enabled = true
	for _, d in e.model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "Dead"
		end
	end
	Ctx.fx("anim", e.model, "Death", if e.def.boss then 0.6 else 1.1, 0)
	Ctx.fx("death", e.model, e.def.boss == true, e.def.color or D.Colors.sea)
	local tolls = e.def.tolls
	if e.big and e.began then
		local s = now() - e.began
		for q, b in e.before do
			if q.plr:GetAttribute("Dev") and q.root then
				Ctx.fxTo(q.plr, "note", ("%s fell in %d:%02d. You were hit %d times, for %d%% of your health"):format(e.def.name:match("^(.-),") or e.def.name, s // 60, s % 60, (q.hitsN or 0) - b[1], math.floor(100 * ((q.hitsD or 0) - b[2]))))
			end
		end
	end
	for _, q in Ctx.Players do
		if q.root and q.alive and not q.hall and (q.root.Position - e.root.Position).Magnitude < (if e.def.boss then 700 else 260) then
			Ctx.fxTo(q.plr, "tolls", Ctx.Hero.gain(q, tolls), e.root.Position)
		end
	end
	if p then
		p.stats.kills += 1
		Ctx.count(p, "kills")
		Ctx.did(p, "kill", e)
		p.ult = math.min(1, p.ult + 0.05 * (1 + Ctx.Hero.relic(p, "ult")))
		Ctx.Hero.gainMana(p, if e.def.elite or e.def.boss then D.Mana.elite else D.Mana.kill)
		if Ctx.Hero.relic(p, "killHeal") > 0 then
			Ctx.Hero.heal(p, p.max * math.min(0.3, Ctx.Hero.relic(p, "killHeal") * (if e.def.elite or e.def.boss then 6 else 1)))
		end
		p.surgeUntil = now() + 5
		if Ctx.Hero.relic(p, "cinder") > 0 then
			local at = Ctx.ground(e.root.Position)
			task.delay(0.12, function()
				Ctx.fx("boom", at, 11, D.Colors.ember, "ground")
				Ctx.Hero.eachFoe(at, 11, function(f)
					Foes.hurt(f, Ctx.Hero.damageFor(p, 1.3, f), 20, p, { chain = true, heavy = true })
				end)
			end)
		end
	end
	local m, pos = e.model, e.root.Position - Vector3.new(0, e.foot, 0)
	task.delay(if e.def.boss then 6 else 2.6, function()
		m:Destroy()
	end)
	if e.camp then
		e.camp.alive -= 1
	end
	if e.def.elite and not e.plain then -- a memory has no spoils
		for _, q in Ctx.Players do
			if q.root and (q.root.Position - pos).Magnitude < 300 then
				Ctx.count(q, "elites")
			end
		end
		if not e.def.story then
			Ctx.Loot.echo(pos, e.def.drop or 2, e.camp and e.camp.gift or "mixed", e.camp and e.camp.el)
		end
	end
	if e.onDeath then
		task.spawn(e.onDeath, e)
	end
end

-- a small one is driven back a step by the blow, further by a heavier weapon. How the body folds is the client's to show
local function shove(e, p, heavy)
	local k = Weight.give[Weight.size(e.def)]
	local away = p and p.root and flat(e.root.Position - p.root.Position)
	if k <= 0 or not away or away.Magnitude < 0.1 then
		return
	end
	local stop = now() + 0.15
	e.shoveUntil = stop
	e.hum.WalkSpeed = Weight.get(D, p.weapon.type).shove[if heavy then 2 else 1] * k / 0.15
	e.hum:Move(away.Unit)
	task.delay(0.15, function()
		if e.shoveUntil == stop and not e.busy and e.hp > 0 then
			e.hum:Move(Vector3.zero)
		end
	end)
end
local function stagger(e, dur, clip, open)
	e.token += 1
	e.busy = false
	e.staggerUntil = now() + dur
	e.nextAtk = now() + dur + 0.4
	e.poise = e.def.poise
	e.hum:Move(Vector3.zero)
	e.hum:ChangeState(Enum.HumanoidStateType.Running)
	Ctx.fx("cancel", e.model)
	Ctx.fx("anim", e.model, clip, (if clip:sub(1, 3) == "Hit" then 1 else Clips[clip].dur / dur), 0)
	e.crit = open == true -- one heavy blow may now land as a critical
	if open then
		Ctx.fx("open", e.model, dur)
	end
end
Foes.stagger = stagger
function Foes.unfoot(e, dur) -- off its feet for a moment. One that already stands open stays open
	local crit, till = e.crit, e.staggerUntil
	dur = math.max(dur, till - now())
	stagger(e, dur, "Stagger", false)
	if till > now() then
		e.crit, e.staggerUntil = crit, math.max(till, e.staggerUntil)
		e.nextAtk = math.max(e.nextAtk, till + 0.4)
	end
end

------------------------------------------------------------------- taking damage
-- a full frost or blood gauge bursts
local function bleed(e, amt, p, el)
	e.build[el] = 0
	local burst = math.min(e.max * (if e.def.boss then 0.03 elseif e.def.elite then 0.08 else 0.22), amt * 6)
	if el == "Blood" then
		burst *= 1 + Ctx.Hero.relic(p, "wound")
	end
	Ctx.fx("burst", e.root.Position, el, e.def.scale)
	if el == "Frost" then
		e.slowUntil = now() + 5
	end
	Foes.hurt(e, burst, 25, p, { chain = true, heavy = true })
end

local function fill(e, el) -- how fast an element works on this one
	return if D.Weak[e.kind] == el then D.WeakFill else 1
end
function Foes.gather(e, el, n, p) -- fill a gauge without an element on the blade
	if e.hp <= 0 or e.invuln then
		return
	end
	e.build[el] = (e.build[el] or 0) + n * Ctx.Hero.affinity(p, el) * fill(e, el)
	if e.build[el] >= (if e.def.boss then 14 else 6) then
		bleed(e, Ctx.Hero.damageFor(p, 1), p, el)
	end
end

function Foes.hurt(e, amt, poise, p, o)
	o = o or {}
	if e.hp <= 0 or e.invuln then
		return
	end
	local t = now()
	local broken = t < e.staggerUntil and e.big
	if e.def.guard and p and p.root and e.target and (not e.busy or t < (e.bareAt or 0)) and not o.dot and not o.chain and not o.parry and t >= e.staggerUntil then
		local to = flat(p.root.Position - e.root.Position)
		if to.Magnitude > 0.1 and flat(e.root.CFrame.LookVector).Unit:Dot(to.Unit) > 0.35 then -- it lands on the shield
			if t - (e.wardT or 0) > 6 then
				e.ward = e.def.guard
			end
			e.ward -= (poise or 0) * (if o.heavy then 2 else 1)
			e.wardT, e.engaged = t, t
			local at = e.root.Position + to.Unit * 2 * e.def.scale
			Ctx.fx("block", at, e.model)
			if e.ward <= 0 then
				e.ward = e.def.guard
				Ctx.did(p, "break")
				stagger(e, 2.6, "Stagger", true)
				Ctx.fx("broken", e.model)
				return
			end
			e.nextAtk = math.min(e.nextAtk, t + 0.45) -- and he answers it
			amt, poise = amt * 0.1, 0
			o = table.clone(o)
			o.blocked = true
		end
	end
	local lit = false
	if e.def.crack and p and p.root and not o.dot and not o.chain then
		local to = flat(p.root.Position - e.root.Position)
		lit = to.Magnitude > 0.1 and flat(e.root.CFrame.LookVector).Unit:Dot(to.Unit) < -0.2
		amt, poise = amt * (if lit then 1.6 else 0.75), (poise or 0) * (if lit then 1.8 else 0.8)
	end
	if p and not o.dot and not o.chain and D.Weak[e.kind] and D.Weak[e.kind] == Ctx.Hero.element(p) then
		amt *= D.WeakHit
	end
	amt = math.max(1, math.floor(amt))
	if e.def.dummy then
		e.hp = 1e9
	end
	e.hp -= amt
	e.engaged = t
	if p and not e.began then -- for the testers' fight report
		e.began, e.before = t, {}
		for _, q in Ctx.Players do
			e.before[q] = { q.hitsN or 0, q.hitsD or 0 }
		end
	end
	if p then
		p.stats.dmg += amt
		e.threat = e.threat or {}
		e.threat[p] = (e.threat[p] or 0) + amt
		if not o.dot and not o.chain then
			Ctx.did(p, "hit")
			p.flow, p.flowT = (if t - p.flowT < 3 then math.min(p.flow + 1, 6) else 1), t
		end
		if not o.dot then
			p.ult = math.min(1, p.ult + (if o.heavy then 0.022 else 0.014) * (1 + Ctx.Hero.relic(p, "ult")))
			if not o.chain and not o.art and not o.parry then -- arts spend mana, they never earn it
				Ctx.Hero.gainMana(p, if o.ranged then D.Mana.shot else D.Mana.hit)
			end
			local l = Ctx.Hero.relic(p, "leech")
			if l > 0 then
				p.hp = math.min(p.max, p.hp + math.min(amt * l, p.max * 0.03))
			end
			if t < (e.songUntil or 0) and not o.chain then
				p.hp = math.min(p.max, p.hp + p.max * D.Song.heal)
				Ctx.Hero.gainMana(p, D.Song.mana)
			end
		end
	end
	e.model:SetAttribute("HP", if e.def.dummy then e.max else math.max(0, e.hp))
	Ctx.fx("hit", e.model, amt, if o.dot then "dot" elseif o.blocked then "blocked" elseif broken or lit or t < e.openUntil then "crit" elseif o.heavy or o.tip or o.hard then "heavy" else "light", p and p.plr, o.color)
	if e.hp <= 0 then
		die(e, p)
		return
	end
	if o.dot then
		return
	end
	-- elements
	local el = p and Ctx.Hero.element(p)
	if p and not o.chain and D.NewKit.Oracle then
		Ctx.Hero.trace(e, el or o.trace)
	end
	if el and not o.chain then
		if el == "Ember" then
			e.burnUntil, e.burn, e.burnBy = t + 4, math.max(e.burn, amt * 0.14 * Ctx.Hero.affinity(p, el) * (if fill(e, el) > 1 then fill(e, el) / D.WeakHit else 1)), p
		elseif el == "Storm" then
			local n = 0
			for _, f in table.clone(Ctx.Foes) do
				if f ~= e and n < 2 and f.hp > 0 and (f.root.Position - e.root.Position).Magnitude < 20 then
					n += 1
					Ctx.fx("zap", e.root.Position, f.root.Position)
					Foes.hurt(f, amt * 0.4 * Ctx.Hero.affinity(p, el), 5, p, { chain = true })
				end
			end
		else
			e.build[el] = (e.build[el] or 0) + (if o.heavy then 2 else 1) * Ctx.Hero.affinity(p, el) * fill(e, el)
			if e.build[el] >= (if e.def.boss then 14 else 6) then
				bleed(e, amt, p, el)
				if e.hp <= 0 then
					return
				end
			end
		end
	end
	if p and not o.chain and not o.parry then
		if o.heavy and el ~= "Blood" and Ctx.Hero.relic(p, "wound") > 0 then
			e.build.Blood = (e.build.Blood or 0) + 2
			if e.build.Blood >= (if e.def.boss then 14 else 6) then
				bleed(e, amt, p, "Blood")
			end
		end
		if Ctx.Hero.relic(p, "jar") > 0 then
			p.hitN += 1
			if p.hitN % 5 == 0 then
				local n = 0
				Ctx.fx("zap", e.root.Position + Vector3.new(0, 30, 0), e.root.Position)
				local dmg = Ctx.Hero.damageFor(p, 0.8)
				for _, f in table.clone(Ctx.Foes) do
					if f ~= e and n < 3 and f.hp > 0 and (f.root.Position - e.root.Position).Magnitude < 26 then
						n += 1
						Ctx.fx("zap", e.root.Position, f.root.Position)
						Foes.hurt(f, dmg * 0.7, 8, p, { chain = true })
					end
				end
				Foes.hurt(e, dmg, 8, p, { chain = true })
			end
		end
		if e.hp <= 0 then
			return
		end
	end
	if e.spot and not e.hush and not e.shifting then -- the Ranger's mark: enough harm while it lasts, from anybody, and it gives
		if t >= e.markUntil then
			e.spot = nil
		else
			e.spot -= amt
			if e.spot <= 0 then
				e.spot, e.markUntil = nil, 0
				e.spotRest = if e.def.boss then t + D.Mark.rest else 0
				Ctx.fx("unmarked", e.model, true)
				local poise = e.poise
				Foes.unfoot(e, if e.big then 2 else 1.3)
				e.poise = poise -- what was chipped off its stance stays off
			end
		end
	end
	if e.hold and e.hold.who ~= p then
		e.hold.n += (poise or 0) * (if o.heavy then 1.5 else 1)
	end
	if e.hush then -- gathering: every blow chips at it instead of his stance
		e.hush.n += math.max(poise or 0, if o.chain then 0 else 11) * (if o.heavy then 1.4 else 1)
		return
	end
	-- stance
	if t >= e.staggerUntil then
		e.poise -= poise or 0
		e.poiseAt = t + 6
		if e.poise <= 0 and not e.shifting then
			local big = e.big
			if big and p then
				Ctx.did(p, "break")
			end
			stagger(e, if big then 4 elseif o.parry then 2 else 0.95, "Stagger", big)
			if big or o.parry then
				Ctx.fx("broken", e.model)
			end
			if p and not o.shock and Ctx.Hero.relic(p, "poise") > 0 then
				local at = Ctx.ground(e.root.Position)
				Ctx.fx("boom", at, 15, D.Colors.gold, "ground")
				Ctx.Hero.eachFoe(at, 15, function(f)
					if f ~= e then
						Foes.hurt(f, Ctx.Hero.damageFor(p, 1.5, f), 40, p, { chain = true, heavy = true, shock = true })
					end
				end)
			end
		elseif not e.busy and not e.def.boss and not e.def.elite then
			if not o.chain then
				shove(e, p, o.heavy)
			end
			e.nextAtk = math.max(e.nextAtk, t + 0.35)
		end
	end
	-- second phase
	if e.def.boss and e.phase == 1 and e.hp < e.max * 0.52 and t >= e.staggerUntil then
		e.phase, e.shifting = 2, true
		e.token += 1
		e.busy, e.invuln = true, true
		e.hum:Move(Vector3.zero)
		e.model:SetAttribute("Phase", 2)
		Ctx.fx("cancel", e.model)
		Ctx.fx("anim", e.model, "Roar", 0.95, 0)
		Ctx.fx("phase", e.model, e.def.color)
		task.delay(0.9, function()
			Foes.strike(e, e.root.Position, 24, 0.5, { heavy = true })
			Ctx.fx("boom", Ctx.ground(e.root.Position), 24, e.def.color, "ult")
		end)
		e.hushAt = t + 20
		if e.def.final then
			Ctx.fx("turn", e.def.turn, e.def.color, e.home.Z < -3000)
		end
		task.delay(if e.def.final then 4.2 else 2.5, function()
			e.busy, e.invuln, e.shifting = false, false, false
			if e.def.final then
				e.force = "skyfall" -- the second half opens from the sky
			elseif e.def.opener then
				e.force = e.def.opener
			end
		end)
	end
end

-- a clean parry. The small ones fall open at once; the great ones only lose their swing, until enough of them add up
function Foes.parried(e, p)
	if e.hp <= 0 or e.invuln or e.def.dummy or e.hold or e.hush or e.shifting then
		return
	end
	local t = now()
	local need = if e.def.boss then D.Parries.boss elseif e.big then D.Parries.elite else D.Parries.foe
	e.parries = (if t - e.parryT > 25 then 0 else e.parries) + 1
	e.parryT = t
	if t < e.staggerUntil then
		return
	end
	if e.parries >= need then
		e.parries = 0
		stagger(e, if e.big then 4 else 2.2, "Stagger", true)
		if e.big then
			Ctx.did(p, "break")
		end
		Ctx.fx("broken", e.model)
	else
		e.token += 1
		e.busy = false
		e.hum:Move(Vector3.zero)
		e.nextAtk = t + 1.25
		e.openUntil = t + 1.1
		Ctx.fx("cancel", e.model)
		Ctx.fx("anim", e.model, "Hit", 0.5, 0)
		Ctx.fx("pips", e.model, e.parries, need)
	end
end

------------------------------------------------------------------- dealing damage
function Foes.strike(e, center, radius, mult, o)
	o = o or {}
	for _, p in Ctx.Hero.living(center) do
		local d = p.root.Position - center
		if flat(d).Magnitude < radius + 1 and math.abs(d.Y) < 14 then
			Ctx.Hero.incoming(p, e.dmg * (mult or 1), { from = center, foe = e, heavy = o.heavy, unblockable = o.unblockable })
		end
	end
end
local function sweep(e, reach, arc, mult, heavy, seen, unblock, inner)
	local cf = e.root.CFrame
	local look = flat(cf.LookVector).Unit
	local c = math.cos(math.rad(arc / 2))
	for _, p in Ctx.Hero.living(cf.Position) do
		if not seen[p] then
			local d = p.root.Position - cf.Position
			local f = flat(d)
			if f.Magnitude < reach + 1 and f.Magnitude >= (inner or 0) and math.abs(d.Y) < 7 + 4 * e.def.scale and (f.Magnitude < e.rad + 1 or look:Dot(f.Unit) > c) then
				seen[p] = true
				Ctx.Hero.incoming(p, e.dmg * mult, { from = cf.Position, foe = e, heavy = heavy, melee = not unblock, unblockable = unblock })
			end
		end
	end
end

local function faceTo(e, pos)
	local d = flat(pos - e.root.Position)
	if d.Magnitude > 0.5 then
		e.ao.CFrame = CFrame.lookAlong(Vector3.zero, d.Unit)
	end
end
Foes.faceTo = faceTo

-- say what is coming and exactly when: the client lights the weapon, sounds the warning and closes the ring on this moment
local function tell(e, lead, kind, first)
	Ctx.fx("tell", e.model, lead, kind, first)
end
Foes.tell = tell

------------------------------------------------------------------- attack runner (one thread per attack; a token change aborts it)
local function perform(e, a, p)
	e.token += 1
	local tok = e.token
	e.busy = true
	local function ok()
		return e.token == tok and e.hp > 0 and e.root.Parent
	end
	local rush = if e.phase == 2 then 1.14 else 1
	local seq = { a.clip, a.next, a.then_ }
	local mult = a.dmg or 1
	local color = e.def.color or D.Colors.blood
	local function track()
		return if p.root and p.alive then p.root.Position else e.root.Position + e.root.CFrame.LookVector * 10
	end

	if a.vanish then -- gone in a gust, back behind you: a swirl marks the spot first
		Ctx.fx("vanish", e.model, 0.95, color)
		e.hum:Move(Vector3.zero)
		task.wait(0.55)
		if not ok() then return end
		local look = if p.root then flat(p.root.CFrame.LookVector) else Vector3.zAxis
		local to = track() - (if look.Magnitude > 0.1 then look.Unit else Vector3.zAxis) * (13 + e.rad)
		local at = Ctx.ground(to)
		if math.abs(at.Y - track().Y) > 16 then
			at = Ctx.ground(e.root.Position)
		end
		Ctx.fx("rise", at, 2.4)
		task.wait(0.35)
		if not ok() then return end
		e.root.AssemblyLinearVelocity = Vector3.zero
		e.model:PivotTo(CFrame.new(at + Vector3.new(0, e.foot + 0.3, 0)) * CFrame.lookAlong(Vector3.zero, (flat(track() - at) + Vector3.new(0, 0, 0.01)).Unit).Rotation)
		faceTo(e, track())
	end
	-- a great one is spent after everything it throws. The rest is taken out of the wait before the next blow, so the fight
	-- keeps its pace and only says out loud when it is safe
	local grand = e.def.boss or e.def.elite
	local over, tail = nil, 0 -- when the last blow fell, and how long the body would have taken to come out of it
	local wild = Ctx.Wild[a.kind]
	if wild then
		wild(e, a, p, { ok = ok, mult = mult, color = color, track = track })
	elseif a.kind == "leap" then
		local hold = a.hold
		faceTo(e, track())
		Ctx.fx("anim", e.model, "LeapSlam", 1, hold)
		tell(e, 0.42 + hold + 0.62, a.tell or "area", true)
		task.wait(0.42 + hold)
		if not ok() then return end
		local t0 = track()
		local dir = flat(t0 - e.root.Position)
		local dist = math.clamp(dir.Magnitude - 3 * e.def.scale, 4, 110)
		local dest = Ctx.ground(e.root.Position + (if dir.Magnitude > 1 then dir.Unit else e.root.CFrame.LookVector) * dist)
		local T = 0.62
		Ctx.fx("tele", "shadow", dest, a.radius, T, color, e.model)
		local from = e.root.Position
		local rise = dest.Y + e.foot - from.Y
		e.hum:ChangeState(Enum.HumanoidStateType.Physics)
		e.root.AssemblyLinearVelocity = flat(dest - from) / T + Vector3.new(0, workspace.Gravity * T / 2 + rise / T, 0)
		task.wait(T)
		e.hum:ChangeState(Enum.HumanoidStateType.Running)
		if not ok() then return end
		e.root.AssemblyLinearVelocity = Vector3.zero
		Ctx.fx("boom", dest, a.radius, color, a.fx or "slam")
		Foes.strike(e, dest, a.radius, mult, { heavy = a.heavy })
		if grand then
			e.openUntil = now() + 1.4
		end
		if grand then
			if a.land then -- it stays down where it fell a moment, before the breath goes out of it
				task.wait(a.land)
				if not ok() then return end
			end
			over = now()
		else
			task.wait(0.95)
		end
	else
		-- every blow falls when its body says it will, each time the same, so that it can be learned
		for i, clip in seq do
			local def = Clips[clip]
			local rate = rush * (if e.def.boss then 0.86 elseif e.def.scale > 1.3 then 0.82 else 0.88)
			local hold = (if i == 1 then a.hold or 0 else (a.hold or 0) * 0.35) / rush
			-- nobody is ever hit sooner than they could have seen it coming
			local least = (if i > 1 then TELL.follow elseif e.def.boss then TELL.boss elseif e.def.elite then TELL.elite else TELL.foe) / (if e.phase == 2 then 1.08 else 1)
			hold += math.max(0, least - (Rig.hitTimes(clip, rate, hold)[1] or 0.5))
			if i == 1 and e.def.guard then -- the shield covers him until his own arm goes out
				e.bareAt = now() + (Rig.hitTimes(clip, rate, hold)[1] or 0.5) - 0.12
			end
			local hits = Rig.hitTimes(clip, rate, hold)
			local first = hits[1] or 0.5
			faceTo(e, track())
			Ctx.fx("anim", e.model, clip, rate, hold)
			if a.kind == "melee" or a.kind == "dash" then
				tell(e, first, if a.unblock then "red" elseif a.heavy or i == 3 then "heavy" else "swing", i == 1)
			else
				tell(e, first, a.tell or "area", i == 1)
			end
			local ahead
			local lock = a.lock or 0.16 -- how long before the blow it stops turning after you
			if a.kind == "slam" and not a.lock then
				local d = flat(track() - e.root.Position)
				ahead = Ctx.ground(e.root.Position + (if d.Magnitude > 1 then d.Unit else e.root.CFrame.LookVector) * a.ahead)
				Ctx.fx("tele", "slam", ahead, a.radius, first, color, e.model)
			end
			if a.kind == "rain" or a.kind == "line" or a.kind == "ring" or a.kind == "proj" or a.kind == "wave" or a.kind == "briar" or a.kind == "chains" or a.kind == "cyclone" then
				Ctx.fx("charge", e.model, first, color)
			end
			-- windup: keep tracking, then commit
			local t0 = now()
			local lunge = def.step and def.step[1]
			local sFrom = lunge and lunge[1] / rate + (if def.wind and lunge[2] > def.wind then hold else 0) or 0
			local sTo = lunge and lunge[2] / rate + hold or 0
			local seen, nextHit = {}, 1
			local total = def.dur / rate + hold
			over, tail = t0 + hits[#hits], total - hits[#hits]
			local cut = if seq[i + 1] then hits[#hits] + 0.22 elseif grand then math.min(total, hits[#hits] + 0.3) else total
			while true do
				local t = now() - t0
				if not ok() then return end
				if t < first - lock and not ahead then
					faceTo(e, track())
				elseif a.kind == "slam" and not ahead then -- committed: it falls where you stood at this moment, and the body comes round to it
					faceTo(e, track())
					local d = flat(track() - e.root.Position)
					ahead = Ctx.ground(e.root.Position + (if d.Magnitude > 1 then d.Unit else flat(e.root.CFrame.LookVector).Unit) * a.ahead)
					Ctx.fx("tele", "slam", ahead, a.radius, math.max(0.05, first - t), color, e.model)
				end
				if lunge and t > sFrom and t < sTo then
					local gap = flat(track() - e.root.Position).Magnitude
					local s = lunge[3] * (if a.kind == "dash" then 1.15 else 1) * math.sqrt(e.def.scale)
					e.hum.WalkSpeed = if a.kind ~= "dash" and gap < 5 + e.rad then 0 else s
					e.hum:Move(flat(e.root.CFrame.LookVector).Unit)
				else
					e.hum:Move(Vector3.zero)
				end
				if a.kind == "dash" and t > sFrom and t < sTo + 0.05 then
					sweep(e, a.reach * 0.7, a.arc, mult, a.heavy, seen, a.unblock)
				end
				if hits[nextHit] and t >= hits[nextHit] then
					local n = nextHit
					nextHit += 1
					if a.kind == "melee" or a.kind == "dash" then
						sweep(e, a.reach, a.arc, mult * (if i == 3 then 1.25 else 1), a.heavy or i == 3, seen, a.unblock, a.inner)
						if i == 3 or (a.heavy and n == 1) then
							Ctx.fx("boom", Ctx.ground(e.root.Position + e.root.CFrame.LookVector * a.reach * 0.6), 5 * e.def.scale, color, "dust")
						end
					elseif a.kind == "slam" and n == 1 then
						Ctx.fx("boom", ahead, a.radius, color, a.fx or "slam")
						Foes.strike(e, ahead, a.radius, mult, { heavy = a.heavy })
					elseif n == 1 then
						Foes.cast(e, a, p, mult, color)
					end
				end
				if t >= cut then
					break
				end
				RunService.Heartbeat:Wait()
			end
			-- drop the combo when the target has fled
			if seq[i + 1] and a.kind == "melee" and flat(track() - e.root.Position).Magnitude > a.reach + 9 then
				break
			end
		end
	end
	local wait_ = a.after or a.cd * (0.55 + math.random() * 0.5) / rush * (if e.def.boss then 0.6 else 1)
	-- a committed blow leaves it open to more than a scratch for as long as it breathes
	if ok() and grand and (over or a.kind == "walls") then
		over = over or now()
		local hard = a.heavy or a.unblock or a.then_ or a.kind == "leap"
		local rest = a.rest or if hard then 1.15 else 0.92
		wait_ = math.max(0.12, tail + (if hard then 1.15 else 0) + wait_ - (now() - over) - rest)
		if hard then
			e.openUntil = now() + rest
			Ctx.fx("spent", e.model, rest)
		end
		e.restUntil = now() + rest
		e.hum:Move(Vector3.zero)
		Ctx.fx("anim", e.model, "Spent", Clips.Spent.dur / (rest + 0.1), 0)
		task.wait(rest)
	end
	if ok() then
		e.busy = false
		e.nextAtk = now() + wait_
	end
end

-- ranged and area attacks
function Foes.cast(e, a, p, mult, color)
	local function hurt(q, from, heavy)
		Ctx.Hero.hurt(q, e.dmg * mult, { from = from, foe = e, heavy = heavy })
	end
	local tip = e.root.Position + e.root.CFrame.LookVector * 3 * e.def.scale + Vector3.new(0, e.def.scale, 0)
	local look = flat(e.root.CFrame.LookVector).Unit
	local target = if p.root then p.root.Position else tip + look * 20
	local n = (a.count or 1) + (if e.phase == 2 and a.count and a.kind ~= "summon" and a.count < 8 then 1 else 0)
	if a.kind == "proj" or a.kind == "wave" then
		local spread = a.spread or (if a.kind == "wave" then 44 else 0)
		for i = 1, n do
			local ang = if n == 1 then 0 elseif spread == 360 then 360 * i / n else spread * ((i - 1) / (n - 1) - 0.5)
			local dir = if a.kind == "wave" then look else (target + Vector3.new(0, 0.5, 0) - tip).Unit
			dir = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(dir)
			Ctx.Proj.fire({
				kind = if a.kind == "wave" then "wave" else a.proj, team = "foe", pos = if a.kind == "wave" then Ctx.ground(e.root.Position) + Vector3.new(0, 2.4, 0) + dir * 5 else tip,
				vel = dir * (a.speed or 62), radius = if a.kind == "wave" then 5 else 2, life = if a.kind == "wave" then 1.7 else 3.4, homing = a.homing, target = p, hug = a.kind == "wave", pierce = a.kind == "wave",
				color = if a.proj == "harpoon" then D.Colors.bone else color, hit = function(q, at)
					hurt(q, at - dir * 4)
				end,
			})
		end
	elseif a.kind == "cyclone" then
		-- slow storms that wander after their target
		local living = Ctx.Hero.living(e.root.Position)
		for i = 1, n do
			local ang = if n == 1 then 0 else (a.spread or 90) * ((i - 1) / (n - 1) - 0.5)
			local dir = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(look)
			Ctx.Proj.fire({ kind = "cyclone", team = "foe", pos = Ctx.ground(e.root.Position) + Vector3.new(0, 2.4, 0) + dir * 8, vel = dir * 15, radius = 3.6, life = 8,
				homing = 0.7, target = living[(i - 1) % math.max(#living, 1) + 1], hug = true, pierce = true, rehit = 1.4, color = color, hit = function(q, at)
					hurt(q, at, true)
				end })
		end
	elseif a.kind == "chains" then
		-- a chain for every hero: step off the mark or be dragged to his feet
		for _, q in Ctx.Hero.living(e.root.Position) do
			local c = Ctx.ground(q.root.Position + flat(q.root.AssemblyLinearVelocity) * 0.3)
			Ctx.fx("tele", "circle", c, a.radius, 0.7, color, nil)
			task.delay(0.7, function()
				if e.hp <= 0 or not e.root.Parent then return end
				Ctx.fx("chain", e.root, c)
				for _, h in Ctx.Hero.living(e.root.Position) do
					if flat(h.root.Position - c).Magnitude < a.radius + 1 and math.abs(h.root.Position.Y - c.Y) < 9 and Ctx.Hero.hurt(h, e.dmg * mult, { from = c, foe = e, light = true, unblockable = true }) and h.alive and not h.downed then
						h.grace = now() + 1.5
						Ctx.fxTo(h.plr, "yank", e.root.Position, e.rad + 5)
						e.nextAtk = math.min(e.nextAtk, now() + 0.45)
					end
				end
			end)
		end
	elseif a.kind == "rain" then
		local living = Ctx.Hero.living(e.root.Position)
		for i = 1, n do
			task.delay((i - 1) * 0.24, function()
				local q = living[(i - 1) % math.max(#living, 1) + 1]
				local c = if q and q.root then q.root.Position + flat(q.root.AssemblyLinearVelocity) * 0.25 else target
				if i > #living then
					local r, s = math.random() * 6.28, 6 + math.random() * 16
					c += Vector3.new(math.cos(r) * s, 0, math.sin(r) * s)
				end
				c = Ctx.ground(c)
				Ctx.fx("tele", "circle", c, a.radius, 0.95, color, nil)
				task.wait(0.55)
				Ctx.fx("comet", c, a.radius, color, 0.4)
				task.wait(0.4)
				if e.hp > 0 then
					Foes.strike(e, c, a.radius, mult)
				end
			end)
		end
	elseif a.kind == "ring" then
		-- expanding shockwave: jump or roll through it
		local c = Ctx.ground(e.root.Position)
		if a.fx then -- the sword goes into the ground first
			Ctx.fx("boom", c, 9, color, a.fx)
		end
		for i = 1, n do
			task.delay((i - 1) * 0.85, function()
				if e.hp <= 0 then return end
				local speed, maxR = 46, 78
				Ctx.fx("ring", c, maxR, maxR / speed, color)
				local t0, seen = now(), {}
				while now() - t0 < maxR / speed do
					local r = (now() - t0) * speed
					for _, q in Ctx.Hero.living(e.root.Position) do
						local d = flat(q.root.Position - c).Magnitude
						if not seen[q] and math.abs(d - r) < 2.6 then
							seen[q] = true
							if q.root.Position.Y - Ctx.ground(q.root.Position).Y < 5.2 then
								hurt(q, c, true)
							end
						end
					end
					RunService.Heartbeat:Wait()
				end
			end)
		end
	elseif a.kind == "line" then
		for k = 1, n do
			local ang = if n == 1 then 0 else (k - (n + 1) / 2) * 24
			local dir = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(flat(target - e.root.Position).Unit)
			local o = e.root.Position
			for i = 1, 7 do
				local c = Ctx.ground(o + dir * (6 + i * a.radius * 1.35))
				task.delay(i * 0.11, function()
					Ctx.fx("tele", "circle", c, a.radius, 0.6, color, nil)
					task.wait(0.6)
					if e.hp > 0 then
						Ctx.fx("geyser", c, a.radius, color)
						Foes.strike(e, c, a.radius, mult)
					end
				end)
			end
		end
	elseif a.kind == "briar" then
		-- thorn beds that stay on the ground and take away room
		local living = Ctx.Hero.living(e.root.Position)
		for i = 1, n do
			local q = living[(i - 1) % math.max(#living, 1) + 1]
			local r, sp = math.random() * 6.28, if i <= #living then 0 else 14 + math.random() * 10
			local c = Ctx.ground((if q then q.root.Position else target) + Vector3.new(math.cos(r) * sp, 0, math.sin(r) * sp))
			Ctx.fx("tele", "circle", c, a.radius, 0.9, color, nil)
			task.delay(0.9, function()
				if e.hp <= 0 then return end
				Ctx.fx("briar", c, a.radius, 7, color)
				for _ = 1, 14 do
					Foes.strike(e, c, a.radius - 1, mult)
					task.wait(0.5)
					if e.hp <= 0 then return end
				end
			end)
		end
	elseif a.kind == "flood" then
		-- the whole arena drowns except two lit circles
		local living = Ctx.Hero.living(e.root.Position)
		local c, spots = if e.home.Z < -3000 then D.Arena else e.home, {}
		for i = 1, 2 do
			local q = living[(i - 1) % math.max(#living, 1) + 1]
			local r = math.random() * 6.28
			local at = (if q then q.root.Position else c) + Vector3.new(math.cos(r), 0, math.sin(r)) * (26 + math.random() * 14)
			local off = flat(at - c)
			if off.Magnitude > 105 then
				at = c + off.Unit * 105
			end
			spots[i] = Ctx.ground(at)
		end
		Ctx.fx("flood", c, D.ArenaRadius, spots, 14, 3.2, color)
		task.delay(3.2, function()
			if e.hp <= 0 then return end
			for _, q in Ctx.Hero.living(e.root.Position) do
				local safe = false
				for _, at in spots do
					safe = safe or flat(q.root.Position - at).Magnitude < 15
				end
				if not safe then
					Ctx.Hero.hurt(q, q.max * 0.6, { from = q.root.Position - Vector3.zAxis, foe = e, heavy = true, unblockable = true })
				end
			end
		end)
	elseif a.kind == "summon" then
		local alive = 0
		for _, f in Ctx.Foes do
			if f.def == D.Enemies[a.summon] and f.hp > 0 and (f.root.Position - e.root.Position).Magnitude < 150 then
				alive += 1
			end
		end
		for i = 1, math.min(n, n + 1 - alive) do -- never more than one over the call
			local r = 6.28 * i / n
			local s = Foes.spawn(a.summon, Ctx.ground(e.root.Position + Vector3.new(math.cos(r) * 16, 0, math.sin(r) * 16)), { rise = true, hp = 0.6 })
			if a.life then
				s.engaged = now()
				task.delay(a.life, function()
					if s.hp > 0 and s.root.Parent then
						Ctx.fx("rise", s.root.Position - Vector3.new(0, s.foot, 0), 2)
						Foes.remove(s)
					end
				end)
			end
		end
	end
end

------------------------------------------------------------------- decisions, ten times a second
local function choose(e, dist)
	local opts, sum = {}, 0
	local t = now()
	for i, a in e.def.attacks do
		if dist <= a.range + e.rad and dist >= (a.min or 0) and e.phase >= (a.phase or 1) and t >= (e.cds[i] or 0) then
			local w = (a.w or 1) * (if e.last == i then 0.35 else 1)
			sum += w
			table.insert(opts, { i, a, w })
		end
	end
	local r = math.random() * sum
	for _, o in opts do
		r -= o[3]
		if r <= 0 then
			e.last = o[1]
			e.cds[o[1]] = t + o[2].cd * 1.6
			return o[2]
		end
	end
	return nil
end

-- asked for only when a wall is in the way
local Paths = game:GetService("PathfindingService")
local function findWay(e, goal)
	e.finding = true
	task.spawn(function()
		local path = Paths:CreatePath({ AgentRadius = 2 * e.def.scale, AgentHeight = 5 * e.def.scale, AgentCanJump = true })
		local ok = pcall(path.ComputeAsync, path, e.root.Position, goal)
		if ok and path.Status == Enum.PathStatus.Success and e.hp > 0 then
			local pts = {}
			for _, w in path:GetWaypoints() do
				table.insert(pts, w.Position)
			end
			e.way, e.wayAt, e.wayEnd, e.wayFor = pts, 2, now() + 7, goal
		end
		task.wait(1.5)
		e.finding = false
	end)
end
-- How a crowd fights. Never more than two of them have a blow in the air at one person, a beat apart, a great one
-- among them counted; the rest keep their distance and wait to be let in
local CROWD, BEAT = 2, 0.55
local function mayStrike(e, p, t)
	if e.def.boss then
		return true
	end
	local n = 0
	for _, f in Ctx.Foes do
		if f ~= e and f.hp > 0 and f.busy and f.prey == p then
			n += 1
			if t - (f.preyAt or 0) < BEAT then
				return false
			end
		end
	end
	return n < CROWD
end
-- Nor do they all come at once. In a camp one sees you, lifts its weapon and calls; then it comes. Another follows, and the
-- others stand and watch until one of those two falls, or you hit them, walk up to them, or take too long
local function mayCome(e, p, t)
	local c = e.camp
	if e.def.elite or not c then
		return true
	end
	if flat(p.root.Position - e.root.Position).Magnitude < 13 then
		return true
	end
	local out = 0
	for _, f in Ctx.Foes do
		if f.camp == c and f ~= e and f.hp > 0 and f.target and not f.def.elite then
			out += 1
		end
	end
	local since = t - (c.called or -99)
	return if out < CROWD then since > 2.4 else out < CROWD + 2 and since > 7
end
local function rally(e, p)
	if e.camp then
		e.camp.called = now()
	end
	e.token += 1
	local tok = e.token
	e.busy = true
	e.hum:Move(Vector3.zero)
	faceTo(e, p.root.Position)
	Ctx.fx("alert", e.model)
	Ctx.fx("anim", e.model, "Rally", 1, 0)
	task.delay(0.95, function()
		if e.token == tok and e.hp > 0 then
			e.busy = false
			e.nextAtk = math.max(e.nextAtk, now() + 0.35)
		end
	end)
end
local function think(e, living)
	local t = now()
	if t < e.burnUntil then
		if t > (e.burnTick or 0) then
			e.burnTick = t + 0.5
			Foes.hurt(e, e.burn, 0, e.burnBy, { dot = true, color = D.Colors.ember })
			if e.hp <= 0 then return end
		end
	else
		e.burn = 0
	end
	if t > e.poiseAt then
		e.poise = math.min(e.def.poise, e.poise + e.def.poise * 0.02)
	end
	if e.busy or t < e.staggerUntil or t < (e.shoveUntil or 0) then
		return
	end
	local pos = e.root.Position
	if e.def.flee then
		-- the thief only ever runs, weaving away from whoever is closest
		local near, nd = nil, 1e9
		for _, p in living do
			local d = flat(p.root.Position - pos).Magnitude
			if d < nd then
				near, nd = p, d
			end
		end
		if near then
			local away = flat(pos - near.root.Position)
			local out = flat(pos - e.home)
			away = (if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis) - (if out.Magnitude > 90 then out.Unit * 1.4 else Vector3.zero)
			away += Vector3.new(-away.Z, 0, away.X) * math.sin(t * 2.2) * 0.7
			if flat(e.root.AssemblyLinearVelocity).Magnitude < 5 then
				e.hum.Jump = true
				away = Vector3.new(away.Z, 0, -away.X)
			end
			faceTo(e, pos + away * 10)
			e.hum.WalkSpeed = if nd < 60 then e.def.speed * (if t < (e.stillUntil or 0) then 0.12 elseif t < e.slowUntil then 0.6 else 1) else 0
			e.hum:Move(away.Unit)
		end
		return
	end
	if pos.Y < -30 then
		e.model:PivotTo(CFrame.new(Ctx.ground(e.home) + Vector3.new(0, e.foot + 1, 0)))
	end
	if e.def.boss and #living > 1 and t > (e.grudgeAt or 0) then -- nobody gets to stand at the back forever
		e.grudge = if e.grudge then nil else living[math.random(#living)]
		e.grudgeAt = t + (if e.grudge then 6 else 9)
	end
	local best, score = nil, math.huge
	local see = if e.def.boss then 900 elseif e.engaged and t - e.engaged < 8 then 95 else 58
	for _, p in living do
		local d = (p.root.Position - pos).Magnitude
		if d < see then
			local s = d - math.min(30, (e.threat and e.threat[p] or 0) / e.max * 60) - (if e.target == p then 8 else 0) - (if e.grudge == p then 70 else 0)
			if s < score then
				best, score = p, s
			end
		end
	end
	local slow = if t < (e.stillUntil or 0) then 0.12 elseif t < e.slowUntil then 0.6 else 1
	if not best or (not e.def.boss and flat(pos - e.home).Magnitude > 150) then
		e.target = nil
		if e.engaged and t - e.engaged > 14 then
			e.engaged = nil -- it has forgotten you: next time it will call out again
		end
		local d = flat(e.home - pos)
		if d.Magnitude > 7 then
			e.hum.WalkSpeed = e.def.speed * 0.8
			faceTo(e, e.home)
			e.hum:Move(d.Unit)
		else
			e.hum:Move(Vector3.zero)
		end
		return
	end
	if e.target ~= best then
		if not e.target and not e.def.boss and not e.engaged then
			if not mayCome(e, best, t) then
				faceTo(e, best.root.Position)
				e.hum:Move(Vector3.zero)
				return
			end
			e.target, e.engaged = best, t
			rally(e, best)
			return
		end
		e.target = best
		e.engaged = t
	end
	if e.way then -- walking round a building
		local w = e.way[e.wayAt]
		if not w or t > e.wayEnd or (best.root.Position - e.wayFor).Magnitude > 30 then
			e.way, e.walls = nil, 0
		else
			local d = flat(w - pos)
			if d.Magnitude < 3 + e.rad then
				e.wayAt += 1
			else
				if w.Y - pos.Y > 1.5 then
					e.hum.Jump = true
				end
				faceTo(e, w)
				e.hum.WalkSpeed = e.def.speed * slow * 1.2
				e.hum:Move(d.Unit)
			end
			return
		end
	end
	local to = flat(best.root.Position - pos)
	local dist = to.Magnitude - e.rad
	faceTo(e, best.root.Position)
	if e.force or (e.def.hush and e.phase == 2 and t >= (e.hushAt or 0) and t >= e.nextAtk) then
		local kind = e.force or "hush"
		e.force = nil
		if kind == "hush" then
			e.hushAt = t + 58
		end
		local a = { kind = kind, cd = 1.6, radius = 26, count = 3, dmg = 1.3 }
		for _, o in e.def.attacks do
			if o.kind == kind then
				a = o
			end
		end
		e.hum:Move(Vector3.zero)
		task.spawn(perform, e, a, best)
		return
	end
	if t < (e.stillUntil or 0) then
		e.nextAtk = math.max(e.nextAtk, e.stillUntil)
	end
	-- the great ones punish a drink taken in the open, once each time, and not always
	if (e.def.boss and (e.phase == 2 or e.def.final)) and best.drank and best.drank ~= e.sawDrink then
		e.sawDrink = best.drank
		if t - best.drank < 0.4 and dist > 9 and math.random() < 0.5 then
			e.nextAtk = math.min(e.nextAtk, t)
		end
	end
	local held = false
	if t >= e.nextAtk then
		held = not mayStrike(e, best, t)
		local a = not held and choose(e, dist)
		if a then
			e.prey, e.preyAt = best, t
			e.hum:Move(Vector3.zero)
			task.spawn(perform, e, a, best)
			return
		end
	end
	-- spacing: close in, circle while waiting, casters keep away
	local dir = if to.Magnitude > 0.1 then to.Unit else Vector3.zAxis
	local side = Vector3.new(-dir.Z, 0, dir.X) * e.strafe
	if math.random() < 0.02 then
		e.strafe = -e.strafe
	end
	local want = e.def.keep or (e.def.attacks[1].reach or 8) * 0.68
	if held and not e.def.keep then -- not its turn: a step back, and round
		want = math.max(want, 11)
	end
	local prowl = e.def.prowl and (held or t < e.nextAtk - 0.5)
	if prowl then -- an animal does not stand in front of you and wait
		want = e.def.prowl
	end
	local move
	local speed = e.def.speed * slow * (if e.phase == 2 then 1.15 else 1)
	if dist > want + 3 then
		move = dir + side * 0.15
		if dist > 34 then
			speed *= if e.def.boss then 1.7 else 1.35
		end
	elseif dist < want * (if prowl then 0.85 elseif e.def.keep or held then 0.6 else 0.35) then
		move, speed = -dir + side * (if prowl then 0.9 else 0.4), speed * (if prowl then 0.8 else 0.6)
	else
		move, speed = side, speed * (if prowl then 0.55 else 0.4)
	end
	if prowl and dist > 5 then -- it trots the way it is looking, and looks at you again before it comes
		faceTo(e, pos + move * 10)
	end
	-- keep the pack from stacking up
	for _, f in Ctx.Foes do
		if f ~= e then
			local d = flat(pos - f.root.Position)
			if d.Magnitude > 0.1 and d.Magnitude < e.rad + f.rad + 1.5 then
				move += d.Unit * 0.7
			end
		end
	end
	e.hum.WalkSpeed = speed
	e.hum:Move(if move.Magnitude > 0.05 then move.Unit else Vector3.zero)
	-- blocked by a rock or a wall: hop
	if dist > want + 6 and flat(e.root.AssemblyLinearVelocity).Magnitude < speed * 0.25 then
		e.stuck = (e.stuck or 0) + 1
		if e.stuck > 6 then
			e.stuck = 0
			e.strafe = -e.strafe
			e.hum.Jump = true
			e.walls = (e.walls or 0) + 1
			if e.walls >= 2 and not e.finding and dist < 130 then
				findWay(e, best.root.Position)
			end
		end
	else
		e.stuck = 0
	end
end

local acc = 0
function Foes.step(dt)
	acc += dt
	if acc < 0.1 then
		return
	end
	acc = 0
	for _, e in table.clone(Ctx.Foes) do
		if e.def.dummy then
			if now() > e.poiseAt then
				e.poise = e.def.poise
			end
		elseif e.hp > 0 and not Ctx.frozen then
			if e.def.guard then -- everybody can see whether the shield is closed, so a blow on it never shows as a wound
				local up = e.hp > 0 and now() >= e.staggerUntil and (not e.busy or now() < (e.bareAt or 0))
				if up ~= e.upShown then
					e.upShown = up
					e.model:SetAttribute("Guarding", up)
				end
			end
			think(e, Ctx.Hero.living(e.root.Position))
		end
	end
end

return Foes
