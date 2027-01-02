-- The expedition: lobby, two closing days, two night bosses, one sovereign.
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Ctx = require(script.Parent.Ctx)
local Saves = require(script.Parent.Saves)
local D = Ctx.D
local now = Ctx.now
local Hero, Foes, World = Ctx.Hero, Ctx.Foes_, Ctx.World

local Run = { active = false, skip = false, id = 0, returning = 0, tide = 1 }
Ctx.Run = Run
local state = RS:WaitForChild("RunState")
local T = D.Run
local fresh, setOut

local function set(k, v)
	state:SetAttribute(k, v)
end
local function clock(sec) -- countdown shown by every client
	set("EndsAt", workspace:GetServerTimeNow() + sec)
end
local function banner(title, sub, style)
	Ctx.fx("banner", title, sub or "", style or "gold")
end

------------------------------------------------------------------- saves
local store
do
	local ok, s = pcall(DataStoreService.GetDataStore, DataStoreService, "BelltideProfiles_v2")
	store = if ok and game.PlaceId > 0 then s else nil
end
local function key(p)
	return "u" .. p.plr.UserId
end
local function known(id)
	for _, l in { D.Keeps, D.Dyes, D.Auras, D.Trails } do
		for _, it in l do
			if it.id == id then
				return true
			end
		end
	end
	return false
end
-- what the client may see of a profile
function Run.publish(p)
	for k, v in p.profile do
		p.plr:SetAttribute("P_" .. k, v)
	end
	local own = {}
	for id in p.owned do
		table.insert(own, id)
	end
	p.plr:SetAttribute("P_owned", table.concat(own, ","))
	p.plr:SetAttribute("P_keep", p.keep)
	p.plr:SetAttribute("P_dye", p.dye)
	p.plr:SetAttribute("P_aura", p.aura)
	p.plr:SetAttribute("P_trail", p.trail)
	p.plr:SetAttribute("Tide", p.tide)
end
function Run.load(p)
	local prof
	if store then
		p.visit = HttpService:GenerateGUID(false)
		local ok, r = Saves.claim(store, key(p), p.visit, function()
			Ctx.fxTo(p.plr, "note", "Your last visit is still being written down. One moment", D.Colors.sea)
		end)
		if p.leaving then
			Saves.release(store, key(p), p.visit)
			return
		end
		p.canSave = ok -- never overwrite a profile we failed to read
		prof = r
		if not ok then
			Ctx.fxTo(p.plr, "note", "Your saved progress could not be read, so this visit will not be kept. Leave and come back to try again", D.Colors.sea)
		end
	end
	p.base = {}
	if type(prof) == "table" then
		for k in p.profile do
			local v = prof[k]
			if type(v) == "number" and v == v then
				p.profile[k] += v
				p.base[k] = v
			end
		end
		if type(prof.owned) == "table" then
			for id in prof.owned do
				if known(id) then
					p.owned[id] = true
				end
			end
		end
		p.keep = if p.owned[prof.keep] then prof.keep else ""
		p.dye = if p.owned[prof.dye] then prof.dye else "sworn"
		p.aura = if p.owned[prof.aura] then prof.aura else ""
		p.trail = if p.owned[prof.trail] then prof.trail else ""
		p.receipts = if type(prof.receipts) == "table" then prof.receipts else {}
	end
	p.tide = 1
	Ctx.Chimes.load(p, prof)
	Ctx.Chimes.publish(p)
	if Ctx.Bounty then
		Ctx.Bounty.load(p, prof)
	end
	p.loaded = true
	Run.publish(p)
	if p.hall and p.char then
		D.dye(p.char, p.hero, p.dye)
	end
end
local function pack(p)
	local whole = { keep = p.keep, dye = p.dye, aura = p.aura, trail = p.trail, daily = p.daily and table.clone(p.daily) }
	if p.chimes and p.hung then -- a part that did not start this time leaves what it saved before
		whole.chimes, whole.hung = table.clone(p.chimes), table.clone(p.hung)
	end
	return {
		visit = p.visit, leaving = p.leaving, stamp = HttpService:GenerateGUID(false),
		now = table.clone(p.profile), base = p.base, least = { best = true }, most = { tide = true },
		sets = { owned = table.clone(p.owned), receipts = table.clone(p.receipts or {}) }, whole = whole,
	}
end
local writing = 0
function Run.save(p)
	Run.publish(p)
	if not store or not p.canSave or not p.loaded or p.saving then -- never write over a save that has not been read
		p.again = p.saving
		return
	end
	p.saving = true
	writing += 1
	repeat
		p.again = false
		p.saved = Saves.send(store, key(p), p, function()
			return pack(p)
		end)
	until not p.again
	writing -= 1
	p.saving = false
end
task.spawn(function() -- also keeps the claim on each profile fresh, see Saves.hold
	while true do
		task.wait(60)
		for _, p in Ctx.Players do
			if p.loaded then
				task.spawn(Run.save, p)
			end
		end
	end
end)
function Run.saveSoon(p)
	if p.pending then
		return
	end
	p.pending = true
	task.delay(5, function()
		if p.pending then
			p.pending = false
			Run.save(p)
		end
	end)
end
local function newStats()
	return { kills = 0, dmg = 0, revives = 0, downs = 0 }
end
-- every run pays once, won or lost. Returns the marks and the chimes
local function pay(p, final, pals)
	if p.paidRun == Run.id then
		return 0
	end
	p.paidRun = Run.id
	p.profile.runs += 1
	p.profile.kills += p.stats.kills
	if p.stats.dmg <= 0 then
		return 0
	end
	local beaten = table.clone(Run.beaten)
	local m = 10 + math.min(20, p.stats.kills // 4) + 25 * #beaten + (if final then 60 else 0) + math.min(10, p.stats.revives * 2)
	m = math.floor(m * (1 + 0.25 * (Run.tide - 1)) * (1 + 0.1 * math.min(3, pals))) -- sailing with friends pays a little more
	p.profile.marks += m
	if final then
		table.insert(beaten, final)
	end
	return m, Ctx.Chimes.earn(p, beaten, Run.tide)
end
game:BindToClose(function()
	for _, p in Ctx.Players do
		if Run.active and p.ready then -- the server goes down in the middle of a run
			pay(p, nil, 0)
		end
		p.leaving = true
		task.spawn(Run.save, p)
	end
	local t = now()
	while writing > 0 and now() - t < 25 do
		task.wait(0.1)
	end
end)

------------------------------------------------------------------- lobby
function Run.ready(p, hero)
	if type(hero) ~= "string" or not D.Heroes[hero] then
		return
	end
	if Run.active and not p.hall then -- in the dream already, standing or fallen: nobody walks back in while their friends are still fighting
		return
	end
	if Run.active and not Run.joinable then
		Ctx.fxTo(p.plr, "note", "The others are facing the sovereign. Wait for the bell")
		return
	end
	p.hero = hero
	local w = D.Heroes[hero].weapon
	p.weapon = { type = w, rarity = 1, name = D.Weapons[w].names[1] }
	p.ready = true
	p.plr:SetAttribute("Ready", true)
	Hero.push(p)
	if Run.active and Run.joinable then
		-- fall into a run in progress at the party's pace
		fresh(p)
		local lv = 1
		for _, q in Ctx.Players do
			lv = math.max(lv, q.level - 1)
		end
		p.level = lv
		local c = World.tide()
		local ground = Ctx.terrain(c.X, c.Z)
		Hero.spawn(p, CFrame.new(ground + Vector3.new(0, 330, 0)))
		if not p.root then
			return
		end
		setOut(p)
		Hero.dreaming(p, ground)
		Ctx.fxTo(p.plr, "begin")
	end
end

local function spot(center, i, n, r)
	local a = 6.28 * i / n + 0.6
	local x, z = center.X + math.cos(a) * r, center.Z + math.sin(a) * r
	local pos = if center.Y > 0 and center.Z < -3000 then Vector3.new(x, center.Y, z) else Ctx.stand(x, z)
	return CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
end

local function party()
	local t = {}
	for _, p in Ctx.Players do
		if p.alive and not p.hall and not p.test then
			table.insert(t, p)
		end
	end
	return t
end
function Run.scaleFor(n, day, tide) -- health and harm of everything, for a party of n on a day
	local up = tide - 1
	Foes.scale.hp = (({ 0.72, 1.4 })[n] or (1 + 0.6 * (n - 1))) * ({ 1, 2.05, 1.75 })[day] * (1 + 0.14 * up) * (if day == 3 and tide >= 5 then 1.2 else 1)
	Foes.scale.dmg = (if n == 1 then 0.85 else 1) * ({ 1, 1.25, 1.3 })[day] * (1 + 0.1 * up)
end
local function setScale(day)
	Run.scaleFor(math.max(1, #party()), day, Run.tide)
end

-- a player's downed timer ran out
function Run.bledOut(p)
	if not p.downed or p.waking then -- the new body takes seconds to arrive, and one death was paid for again in every frame of them
		return
	end
	if p.test then
		Hero.revive(p)
		p.hp = p.max
		return
	end
	if state:GetAttribute("BossUp") then
		if not p.graceUsed then
			p.graceUsed = true -- one second chance per night
			Hero.revive(p)
			p.hp = p.max * 0.6
			Ctx.fxTo(p.plr, "note", "The bell calls you back once")
		else
			p.alive = false
			p.char:SetAttribute("Spirit", true)
			Hero.push(p)
			Ctx.fxTo(p.plr, "spectate")
		end
	else
		-- out in the field: lose a level, wake at the last shrine inside the circle
		local level, lost, where = p.level, p.tolls, p.root.Position
		p.level = math.max(1, level - 1)
		p.tolls = 0
		local c, r = World.tide()
		local at = p.shrine
		if not at or (Vector3.new(at.X, 0, at.Z) - c).Magnitude > r - 20 then
			at = c
		end
		p.waking = true
		local ok, err = pcall(Hero.spawn, p, spot(at, math.random(8), 8, 9))
		p.waking = false
		if not ok then -- nothing is paid for a body that never came. Try again in a moment
			warn("[Belltide] waking failed:", err)
			p.level, p.tolls, p.downUntil = level, lost, now() + 1
			return
		end
		local old = p.lost and p.lost.n or 0
		Hero.lose(p, lost, where)
		Ctx.fxTo(p.plr, "fallen", lost, old)
	end
end

local function wiped()
	local any = false
	for _, p in Ctx.Players do
		if p.alive and not p.hall and not p.test then
			any = true
			if not p.downed then
				return false
			end
			if not p.graceUsed then
				return false
			end
		end
	end
	return true, any
end

-- nobody standing: spend second chances early rather than wait out the timer
local function hurryDowned()
	for _, p in Hero.living() do
		if not p.test then -- somebody in training is no help out here
			return
		end
	end
	do
		for _, p in Ctx.Players do
			if p.downed and p.alive and not p.test then
				p.downUntil = math.min(p.downUntil, now() + 2.5)
			end
		end
	end
end

local function waitUntil(sec, stop)
	local t = now() + sec
	while now() < t do
		if Run.skip then
			Run.skip = false
			return
		end
		if next(Ctx.Players) == nil or #party() == 0 and Run.returning == 0 then
			return "empty"
		end
		if stop and stop() then
			return "stop"
		end
		hurryDowned()
		task.wait(0.2)
	end
	return nil
end

local function facing(pos) -- towards whoever is there to see it
	local sum, n = Vector3.zero, 0
	for _, p in party() do
		if p.root then
			sum += p.root.Position - pos
			n += 1
		end
	end
	return if n > 0 and Ctx.flat(sum).Magnitude > 1 then math.atan2(-sum.X, -sum.Z) else 0
end
-- before a guardian, its own people. Two waves, short, and you know from them who is coming
local function vanguard(kind, pos)
	local kin = D.Kin[kind]
	if not kin then
		return nil
	end
	Foes.clear()
	set("Vanguard", true)
	banner("SOMETHING IS COMING", kin.say, "tide")
	local how
	for wave = 1, 2 do
		local n, mine = math.max(1, #party()), {}
		local lead = if wave == 1 then 0 else math.min(2, n)
		local few = if wave == 1 then 2 + n else 1 + n
		local turn = math.random() * 6.28
		for i = 1, lead + few do
			local a = turn + i / (lead + few) * 6.28
			local at = pos + Vector3.new(math.cos(a), 0, math.sin(a)) * (24 + 6 * (i % 2))
			at = Ctx.terrain(at.X, at.Z)
			local e = Foes.spawn(if i <= lead then kin.lead else kin.few[1 + i % #kin.few], at, { rise = true, yaw = -a })
			e.engaged = now()
			table.insert(mine, e)
		end
		Ctx.fx("horn", pos, wave)
		how = waitUntil(if wave == 1 then 16 else 26, function()
			for _, e in mine do
				if e.hp > 0 and Ctx.Foes[e.model] then
					return false
				end
			end
			return true
		end)
		if how == "empty" then
			break
		end
	end
	set("Vanguard", nil)
	return how
end

local function bossFight(kind, pos)
	local def = D.Enemies[kind]
	for _, p in Ctx.Players do
		p.graceUsed = false
	end
	Foes.clear()
	if def.enter then -- the sign of it, a breath before the thing itself
		Ctx.fx("omen", kind, pos)
		task.wait(D.Omen)
	end
	set("BossUp", true)
	set("Music", def.music)
	set("EndsAt", 0)
	local dead = false
	local e = Foes.spawn(kind, pos, { intro = def.enter or true, yaw = facing(pos), onDeath = function()
		dead = true
	end })
	set("BossName", def.name)
	local ref = RS:FindFirstChild("BossRef") or Instance.new("ObjectValue")
	ref.Name, ref.Value, ref.Parent = "BossRef", e.model, RS
	Ctx.fx("bossIntro", e.model, def.name, def.color)
	if Run.tide >= 4 and not def.final then
		task.delay(3.4, function()
			if e.hp > 0 and e.phase == 1 then
				e.phase = 2
				Ctx.fx("phase", e.model, def.color)
			end
		end)
	end
	local lost = false
	while not dead do
		hurryDowned()
		if Run.skip then
			Run.skip = false
			Foes.hurt(e, 1e9, 0, nil, {})
			if not dead then
				e.invuln = false
			end
		end
		if next(Ctx.Players) == nil or Run.returning == 0 and (#party() == 0 or wiped()) then
			lost = true
			break
		end
		task.wait(0.2)
	end
	set("BossUp", false)
	set("BossName", "")
	ref.Value = nil
	if not lost then
		set("Music", "victory")
		Ctx.fx("slain", def.name, def.final == true)
		Foes.clear()
	end
	return not lost
end

-- the bridge in the sky, turned so it points from beyond the shore to the middle of the island
local function bridge(land)
	local out = Vector3.new(land[2], 0, land[3])
	local at = out.Unit * (out.Magnitude + 330) + Vector3.new(0, 610, 0)
	local cf = CFrame.lookAt(at, Vector3.new(0, at.Y, 0))
	workspace.Dream:PivotTo(cf)
	return cf
end
local restore
-- everyone says when they are ready; the clock is only there so nobody waits for ever
local function gather(inst, limit)
	for k in inst:GetAttributes() do
		if k:sub(1, 2) == "R_" then
			inst:SetAttribute(k, nil)
		end
	end
	inst:AddTag("Interact")
	clock(limit)
	local how = waitUntil(limit, function()
		local ps = party()
		for _, p in ps do
			if not inst:GetAttribute("R_" .. p.plr.UserId) then
				return false
			end
		end
		return #ps > 0
	end)
	inst:RemoveTag("Interact")
	return how
end
-- what a fallen guardian leaves behind: a pool of the dream itself
local function pool(at, info)
	local m = Instance.new("Model")
	m.Name = "DreamPool"
	local core
	for i, q in { { 0, 0, 13, 4.4 }, { 5, 2, 8, 3 }, { -4, 4, 9, 3.4 }, { 2, -5, 8, 2.8 }, { -5, -3, 7, 2.6 }, { 1, 1, 7, 7.4 } } do
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size, p.Position = Vector3.new(q[3], q[4], q[3]), at + Vector3.new(q[1], 0.3, q[2])
		p.Color, p.Material, p.Transparency = Color3.fromRGB(150, 92, 226), Enum.Material.Glass, 0.12
		p.Reflectance = 0
		local s = Instance.new("SpecialMesh")
		s.MeshType, s.Parent = Enum.MeshType.Sphere, p
		p.Parent = m
		core = core or p
	end
	local glow = core:Clone()
	glow.Size, glow.Material, glow.Color, glow.Transparency, glow.Parent = Vector3.new(5, 5.4, 5), Enum.Material.Neon, Color3.fromRGB(255, 210, 130), 0.1, m
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = Color3.fromRGB(210, 150, 255), 44, 2.2, core
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color, e.LightEmission = "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(Color3.fromRGB(255, 214, 140), Color3.fromRGB(190, 120, 255)), 1
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = 30, NumberRange.new(2, 4), NumberRange.new(4, 9), Vector2.new(16, 16)
	e.Size, e.Parent = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.6), NumberSequenceKeypoint.new(1, 0) }), core
	local i = Instance.new("Part")
	i.Anchored, i.CanCollide, i.CanQuery, i.CanTouch, i.Transparency = true, false, false, false, 1
	i.Name, i.Size, i.Position = "Touch", Vector3.new(6, 6, 6), at + Vector3.new(0, 3, 0)
	i:SetAttribute("Kind", "ready") i:SetAttribute("Label", "Touch the dream") i:SetAttribute("Info", info)
	i.Parent = m
	m.Parent = workspace
	return m, i
end
local function lamps(on)
	for _, b in game:GetService("CollectionService"):GetTagged("ArenaLamp") do
		b.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		b.Color = if on then Color3.fromRGB(150, 196, 255) else Color3.fromRGB(52, 50, 62)
		local l = b:FindFirstChildOfClass("PointLight")
		if l then
			l.Enabled, l.Color = on, Color3.fromRGB(140, 190, 255)
		end
	end
end
-- the boss is down: the Great Bell comes loose, and somebody has to ring it
local function greatBell()
	local at = D.Arena
	task.wait(4)
	restore()
	Ctx.fx("bellDown", at)
	task.wait(3.4)
	local i = Instance.new("Part")
	i.Anchored, i.CanCollide, i.CanQuery, i.CanTouch, i.Transparency = true, false, false, false, 1
	i.Size, i.Position = Vector3.one, at + Vector3.new(0, 4, 0)
	i:SetAttribute("Kind", "bell")
	i:SetAttribute("Label", "Ring the Great Bell")
	i:SetAttribute("Info", "Wake someone up")
	i.Name, i.Parent = "GreatBellRope", workspace
	i:AddTag("Interact")
	set("BellFree", true)
	banner("THE BELL IS FREE", "Walk to it and ring it", "gold")
	waitUntil(60, function()
		return i:GetAttribute("Rung") ~= nil
	end)
	i:Destroy()
	set("BellFree", nil)
	task.wait(0.45)
	set("Woke", true)
	Ctx.fx("toll", at)
	waitUntil(16) -- a while to stand there and enjoy it
end

function restore()
	for _, p in Ctx.Players do
		if p.ready and p.char and (p.downed or not p.alive) and p.root then
			if p.alive then
				Hero.revive(p)
			else
				Hero.spawn(p, CFrame.new(p.root.Position - Vector3.new(0, 3, 0)))
			end
		end
		if p.alive then
			Hero.recalc(p)
			p.hp, p.flasks, p.mana = p.max, p.maxFlasks, p.maxMana
			Hero.push(p)
		end
	end
end

function fresh(p)
	p.level, p.tolls, p.relics, p.offers, p.ult, p.skillAt, p.shrine = 1, 0, {}, nil, 0, 0, nil
	p.rerolls, p.standUsed, p.outside, p.brewUntil, p.pactUntil, p.flow = 1, false, false, 0, 0, 0
	p.stats = newStats()
	p.fonts, p.bought = {}, {}
	p.falls = 0
	Hero.lose(p)
	p.bag, p.slot, p.pouch, p.oil = { p.weapon }, 1, {}, nil
	p.bagN += 1
	Hero.pocket(p, "ember", 2)
	Hero.pocket(p, "salve", 1)
	p.plr:SetAttribute("SkillAt", 0)
end

-- keepsakes and the tide's price, once, as a hero sets out
function setOut(p)
	local flask = (if p.keep == "flask" then 1 else 0) - (if Run.tide >= 3 then 1 else 0)
	if flask ~= 0 then
		table.insert(p.relics, { id = "keep", stat = "flasks", v = flask }) -- kept with the relics so a rejoin restores it
		Hero.recalc(p)
		p.flasks = p.maxFlasks
	end
	for k = 2, 4, 2 do -- what the hero's own story has given them
		local c = D.Tales[p.hero].chapters[k]
		if p.profile["t_" .. p.hero] >= k * 2 then
			table.insert(p.relics, { id = "tale" .. k, stat = c.pay.gift.stat, v = c.pay.gift.v })
			Hero.recalc(p, true)
		end
	end
	Ctx.Chimes.setOut(p)
	Hero.recalc(p, true)
	p.hp = p.max
	for _, m in D.Meals do -- the cook's pot
		if m.id == p.meal then
			table.insert(p.relics, { id = "meal", stat = m.stat, v = m.v })
			Hero.recalc(p, true)
			p.hp = p.max
		end
	end
	p.meal = ""
	p.plr:SetAttribute("Meal", "")
	if Run.tide >= 5 then
		p.rerolls = 0
	end
	if p.keep == "purse" then
		p.tolls += 120
	elseif p.keep == "dice" then
		p.rerolls += 2
	elseif p.keep == "knell" then
		p.ult = 1
	elseif p.keep == "stone" then
		World.refine(p, 2)
	elseif p.keep == "casket" then
		task.delay(5, function()
			if p.alive then
				Hero.offer(p, "Sealed casket")
			end
		end)
	end
	Hero.push(p)
end

-- dropping out keeps your place: the run remembers you until it ends
local away = {}
function Run.left(p)
	if Run.active and p.ready and state:GetAttribute("Phase") ~= "results" then
		away[p.plr.UserId] = {
			run = Run.id, hero = p.hero, level = p.level, tolls = p.tolls, relics = p.relics, offers = p.offers, weapon = p.weapon, bag = p.bag, slot = p.slot, pouch = p.pouch, stats = p.stats,
			rerolls = p.rerolls, standUsed = p.standUsed, graceUsed = p.graceUsed or p.downed, lost = p.lost, flasks = p.flasks, hp = p.hp / p.max, out = not p.alive, ult = p.ult,
		}
	end
end
function Run.back(p)
	local a = away[p.plr.UserId]
	away[p.plr.UserId] = nil
	if not a or a.run ~= Run.id or not Run.active or state:GetAttribute("Phase") == "results" then
		return false
	end
	fresh(p)
	for _, k in { "hero", "level", "tolls", "relics", "offers", "weapon", "bag", "slot", "pouch", "stats", "rerolls", "standUsed", "graceUsed", "ult" } do
		p[k] = a[k]
	end
	if a.lost and state:GetAttribute("Phase") ~= "final" then
		Hero.lose(p, a.lost.n, a.lost.pos)
	end
	p.ready = true
	p.plr:SetAttribute("Ready", true)
	Run.returning += 1 -- the avatar takes a moment to load; do not call the party lost meanwhile
	local at
	if state:GetAttribute("Phase") == "final" then
		at = if state:GetAttribute("Spire") then CFrame.new(D.Spire + Vector3.new(0, 0, 26)) else spot(D.Arena + Vector3.new(0, 0, 105), 1, 1, 8)
	else
		local c = World.tide()
		at = CFrame.new(Ctx.stand(c.X, c.Z))
	end
	local ok, err = pcall(Hero.spawn, p, at)
	Run.returning -= 1
	if not ok then
		warn("[Belltide] return failed:", err)
	end
	if not p.root then
		return false
	end
	Ctx.fxTo(p.plr, "begin")
	p.flasks = math.min(a.flasks, p.maxFlasks)
	p.hp = p.max * math.clamp(a.hp, 0.35, 1) -- leaving is never a free heal
	for _, r in p.relics do
		Ctx.fxTo(p.plr, "relicGot", r.id, true)
	end
	if a.out and state:GetAttribute("BossUp") then
		p.alive = false
		p.char:SetAttribute("Spirit", true)
		Ctx.fxTo(p.plr, "spectate")
	end
	Hero.push(p)
	if p.offers and p.offers[1] then
		Ctx.Loot.show(p)
	end
	Ctx.fx("note", p.plr.DisplayName .. " has returned", D.Colors.gold)
	return true
end

-- the party votes for the sovereign; a tie or no votes leaves it to chance
local function chooseFinal()
	local n, top, picks = {}, 0, {}
	for _, p in Ctx.Players do
		if p.ready and p.vote then
			n[p.vote] = (n[p.vote] or 0) + 1
			top = math.max(top, n[p.vote])
		end
	end
	for _, id in D.Finals do
		if top == 0 or n[id] == top then
			table.insert(picks, id)
		end
	end
	return picks[math.random(#picks)]
end

local lastNight = {}
function Run.expedition()
	while World.busy do
		task.wait(0.1)
	end
	Run.active, Run.joinable = true, true
	Run.id += 1
	table.clear(away)
	local started = now()
	set("Day", 1)
	set("Stage", -1)
	set("Woke", false)
	set("Spire", nil)
	lamps(false)
	set("Phase", "day")
	set("BossUp", false)
	local land = D.Realm.Landings[math.random(#D.Realm.Landings)] -- the ship puts in somewhere new each time
	local start = Vector3.new(land[2], 34, land[3])
	World.landing = start
	local ready = {}
	for _, p in Ctx.Players do
		if p.ready then
			p.stats = newStats()
			table.insert(ready, p)
		end
	end
	Ctx.Loot.deal()
	World.setTide(0, 0, T.r0, 0, 0, T.r0, 0, 1)
	-- the party sails on the lowest tide anyone asked for
	Run.tide = #D.Tides
	for _, p in ready do
		Run.tide = math.min(Run.tide, p.tide)
	end
	set("TideLevel", Run.tide)
	Run.beaten = {}
	-- in the old hall they lie down, in the new one the leaves close round them, and they wake above the island
	local first, leaves = false, false
	for _, p in ready do
		first = first or p.profile.runs == 0
	end
	for i, p in ready do
		local at, far = Ctx.Hall.gather(p, i, #ready)
		if at then
			leaves = true
			Ctx.fxTo(p.plr, "gather", at, first, far)
		else
			Ctx.fxTo(p.plr, "sleep", first)
		end
	end
	local sky = bridge(land)
	task.wait((if first then 6.4 else 3.6) + (if leaves then 1.2 else 0))
	local shore = Ctx.terrain(land[2], land[3])
	for i, p in ready do
		if not p.plr.Parent then
			continue
		end
		fresh(p)
		local n = #ready
		Hero.spawn(p, sky * CFrame.new((i - (n + 1) / 2) * 6, 0, 3))
		if not p.root then
			continue
		end
		setOut(p)
		Hero.dreaming(p, shore)
		Ctx.fxTo(p.plr, "begin")
		Ctx.fxTo(p.plr, "wake", first, leaves)
	end

	local reached, won = "DAY I", false
	local prev
	local final = chooseFinal()
	set("Final", D.Enemies[final].name)
	Run.final = final
	local nights = {}
	for i, pool in D.NightBoss do
		-- never the same guardian two runs in a row
		local k = math.random(#pool)
		if pool[k] == lastNight[i] then
			k = k % #pool + 1
		end
		nights[i], lastNight[i] = pool[k], pool[k]
	end
	if Run.nights then -- studio testing
		nights = Run.nights
	end
	local alive = true
	for day = 1, 2 do
		reached = if day == 1 then "DAY I" else "DAY II"
		set("Day", day)
		set("Phase", "day")
		set("Stage", -1)
		set("Music", "explore" .. day)
		setScale(day)
		local pick
		repeat
			pick = D.NightSites[math.random(#D.NightSites)]
		until pick ~= prev and World.places[pick]
		prev = pick
		World.resetLoot()
		World.buildCamps(day, pick)
		World.buildRites()
		World.merchants(4)
		for _, p in Ctx.Players do
			p.standUsed = false
		end
		do -- the clock waits for the last of them to touch the ground
			if waitUntil(80, function()
				for _, p in party() do
					if p.dream then
						return false
					end
				end
				return true
			end) == "empty" then alive = false break end
			task.wait(1.6)
			set("Stage", 0)
		end
		banner(reached, if day == 1 then "Grow strong before the dream closes in" else "The dream knows you now", "day")
		if day == 1 and D.Realm.Shifts[World.shift] then
			local s = D.Realm.Shifts[World.shift]
			task.delay(5, banner, s.dream, s.line, "tide")
		end
		local poi = World.places[pick] 
		local t0 = workspace:GetServerTimeNow()
		-- the first ring keeps the last one inside it
		local a, off = math.random() * 6.28, math.random() * (T.r1 - T.r2) * 0.7
		local mx, mz = poi.x + math.cos(a) * off, poi.z + math.sin(a) * off
		set("NX", mx) set("NZ", mz) set("NR", T.r1)
		World.setTide(0, 0, T.r0, 0, 0, T.r0, t0, t0 + 1)
		clock(T.dayFree)
		if waitUntil(T.dayFree) == "empty" then alive = false break end
		set("Stage", 1)
		banner("THE TIDE IS RISING", "The dream is closing. Get inside the ring", "tide")
		t0 = workspace:GetServerTimeNow()
		World.setTide(0, 0, T.r0 * 0.78, mx, mz, T.r1, t0, t0 + T.shrink1)
		clock(T.shrink1)
		if waitUntil(T.shrink1) == "empty" then alive = false break end
		set("Stage", 2)
		set("NX", poi.x) set("NZ", poi.z) set("NR", T.r2)
		clock(T.hold)
		if waitUntil(T.hold) == "empty" then alive = false break end
		set("Stage", 3)
		banner("NIGHT IS FALLING", poi.title, "tide")
		t0 = workspace:GetServerTimeNow()
		World.setTide(mx, mz, T.r1, poi.x, poi.z, T.r2, t0, t0 + T.shrink2)
		clock(T.shrink2)
		if waitUntil(T.shrink2) == "empty" then alive = false break end
		set("Stage", 4)
		local center = Ctx.terrain(poi.x, poi.z)
		-- stragglers are carried in by the tide
		for i, p in party() do
			if p.root and (Vector3.new(p.root.Position.X, 0, p.root.Position.Z) - Vector3.new(poi.x, 0, poi.z)).Magnitude > T.r2 then
				Hero.teleport(p, spot(center, i, 4, 34))
			end
		end
		setScale(day)
		for _, p in party() do
			p.fellTonight = false
		end
		if vanguard(nights[day], center) == "empty" then alive = false break end
		if not bossFight(nights[day], center) then alive = false break end
		restore()
		table.insert(Run.beaten, nights[day])
		for _, p in party() do
			Ctx.count(p, "nights")
			if not p.fellTonight then
				Ctx.count(p, "steady")
			end
		end
		Ctx.Loot.sweep(true)
		Ctx.Loot.echo(center + Vector3.new(0, 0, 24), 2 + day, "mixed", nil, if day == 1 then "The first night" else "The second night")
		set("Stage", 5)
		task.wait(2.2)
		local goo, touch = pool(center, if day == 1 then "Sleep on, into the second day" else "It leads up, to somewhere white")
		banner("THE NIGHT IS OVER", "Take your time. Touch the dream when you are ready", "gold")
		local how = gather(touch, T.bossRest)
		if how == "empty" then goo:Destroy() alive = false break end
		if day == 1 then -- back over the island, to choose again
			land = D.Realm.Landings[math.random(#D.Realm.Landings)]
			World.landing = Vector3.new(land[2], 34, land[3])
			local ps = party()
			for _, p in ps do
				Ctx.fxTo(p.plr, "sleep", false)
			end
			sky = bridge(land)
			task.wait(3.6)
			shore = Ctx.terrain(land[2], land[3])
			for i, p in ps do
				if p.plr.Parent and p.root then
					Hero.teleport(p, sky * CFrame.new((i - (#ps + 1) / 2) * 6, 0, 3))
					p.safeT = now()
					Hero.dreaming(p, shore)
					Ctx.fxTo(p.plr, "wake", false)
				end
			end
		end
		goo:Destroy()
	end

	World.clearRites()
	Ctx.Loot.sweep(alive)
	if alive then
		reached = "DAY III"
		for _, p in Ctx.Players do
			p.standUsed, p.outside = false, false
			Hero.lose(p) -- nobody comes back to the island from here
		end
		Run.joinable = false
		set("Day", 3)
		set("Phase", "final")
		set("Stage", 0)
		set("Music", "")
		Foes.clear()
		-- first the white spire: a rest, an anvil, a trader, and a door
		local tower = workspace.Spire
		Ctx.fx("fade", 2.2)
		task.wait(0.9)
		set("Spire", true)
		local trader = World.trader(tower.TraderSpot.CFrame, tower)
		local ps = party()
		for i, p in ps do
			Hero.teleport(p, CFrame.new(D.Spire + Vector3.new((i - (#ps + 1) / 2) * 6, 0, 26)))
		end
		task.delay(1.4, banner, "THE WHITE SPIRE", "Nothing sleeps here. Rest, then find the door", "day")
		local how = gather(tower.LastDoor, T.finalPrep)
		if how ~= "empty" then
			Ctx.fx("fade", 2.4)
			task.wait(1)
			set("Spire", nil)
			set("Music", "dread")
			set("EndsAt", 0)
			ps = party()
			for i, p in ps do
				Hero.teleport(p, CFrame.new(D.Arena + Vector3.new((i - (#ps + 1) / 2) * 6, 0, 214)))
			end
			task.delay(1.6, banner, "THE DROWNED SANDS", "Something is asleep in the middle", "day")
			-- nothing happens until somebody walks in between the lamps
			how = waitUntil(900, function()
				for _, p in party() do
					if p.root and Ctx.flat(p.root.Position - D.Arena).Magnitude < 90 then
						return true
					end
				end
				return false
			end)
		end
		trader:Destroy()
		if how ~= "empty" then
			lamps(true)
			Ctx.fx("stir", D.Arena)
			task.wait(2.6)
			setScale(3)
			won = bossFight(final, D.Arena)
			if won then
				greatBell()
			else
				task.wait(2.5)
			end
		end
	end

	-- results
	set("Phase", "results")
	set("Music", if won then "victory" else "defeat")
	local rows = {}
	for _, p in Ctx.Players do
		if p.ready then
			table.insert(rows, { name = p.plr.DisplayName, hero = p.hero, level = p.level, kills = p.stats.kills, dmg = math.floor(p.stats.dmg), revives = p.stats.revives, downs = p.stats.downs, me = p.plr.UserId })
			rows[#rows].bag, rows[#rows].relics = p.plr:GetAttribute("Bag"), p.plr:GetAttribute("Relics") -- the hall takes them off you before the reckoning
			rows[#rows].marks, rows[#rows].got = pay(p, if won then final else nil, Ctx.Market and Ctx.Market.friends(p) or 0)
			if won and Run.tide == p.profile.tide + 1 and p.profile.tide < #D.Tides - 1 then
				p.profile.tide += 1
				rows[#rows].tide = p.profile.tide + 1
			end
			if won then
				p.profile.wins += 1
				p.woke = if p.profile.wins == D.Sleepers[1].need then 1 else nil -- the one in the bed opens their eyes
				rows[#rows].woke, rows[#rows].wins = p.woke, p.profile.wins
				Ctx.count(p, "wins")
				local secs = math.floor(now() - started)
				if p.profile.best == 0 or secs < p.profile.best then
					p.profile.best = secs
				end
			end
			task.spawn(Run.save, p)
		end
	end
	-- black, then home, and only there the reckoning
	local secs = math.floor(now() - started)
	Ctx.fx("fade", 2.6)
	task.wait(1.1)
	Foes.clear()
	Run.active, Run.joinable = false, false
	set("Woke", false)
	Run.home()
	task.wait(3.4)
	Ctx.fx("results", won, reached, secs, rows, D.Enemies[final].name)
end

Run.fresh = fresh

-- everyone who was out on the island wakes in the hall
function Run.home()
	for _, p in Ctx.Players do
		p.ready = false
		p.plr:SetAttribute("Ready", false)
		if not p.hall and not p.test then
			p.alive, p.downed, p.offers = false, false, nil
			fresh(p)
			if p.char then
				p.char:Destroy()
				p.char, p.root, p.hum = nil, nil, nil
			end
			local w = D.Heroes[p.hero].weapon
			p.weapon = { type = w, rarity = 1, name = D.Weapons[w].names[1] }
			task.spawn(Ctx.Hall.arrive, p)
		end
	end
end

-- between runs the sea may change a part of the island. Never the same twice in a row
function Run.mood(id)
	if not id then
		local pool = { "" }
		for _, s in D.Realm.ShiftOrder do
			table.insert(pool, s)
			table.insert(pool, s)
		end
		repeat
			id = pool[math.random(#pool)]
		until id ~= Run.lastMood
	end
	Run.lastMood = id
	World.use(id)
end

-- the island most people asked for, or nil when nobody has
local function chosen()
	local n, best, top = {}, nil, 0
	for _, p in Ctx.Players do
		if p.dreamVote then
			n[p.dreamVote] = (n[p.dreamVote] or 0) + 1
			if n[p.dreamVote] > top then
				best, top = p.dreamVote, n[p.dreamVote]
			end
		end
	end
	return if best == "calm" then "" else best
end

function Run.loop()
	while true do
		Run.mood(Run.nextMood)
		Run.nextMood = nil
		set("Phase", "lobby")
		set("Day", 0)
		set("EndsAt", 0)
		set("Music", "menu")
		World.setTide(0, 0, T.r0, 0, 0, T.r0, 0, 1)
		local deadline
		local asked, since = nil, 0
		while true do
			task.wait(0.25)
			-- the island is moved while people are still in the hall, so nobody waits for it
			local want = chosen()
			if want ~= asked then
				asked, since = want, now()
			end
			if want and want ~= World.shift and now() - since > 1.2 then
				set("Moving", true)
				Run.mood(want)
				set("Moving", nil)
			end
			local n, r = 0, 0
			for _, p in Ctx.Players do
				n += 1
				r += if p.ready then 1 else 0
			end
			if r == 0 then
				deadline = nil
				set("EndsAt", 0)
			elseif not deadline then
				deadline = now() + (if n == 1 then 1.2 else T.lobbyWait)
				clock(deadline - now())
			elseif r == n and deadline - now() > 1.5 then
				deadline = now() + 1.5
				clock(1.5)
			elseif now() >= deadline then
				if Run.nextMood and Run.nextMood ~= World.shift then -- asked for from the debug menu
					Run.mood(Run.nextMood)
				end
				Run.nextMood = nil
				want = chosen()
				if want and want ~= World.shift then
					Run.mood(want)
				end
				local still = false -- moving the island takes a while, somebody may have stepped back
				for _, p in Ctx.Players do
					still = still or p.ready
				end
				if still then
					for _, p in Ctx.Players do
						p.dreamVote, p.boon = nil, nil
						p.plr:SetAttribute("DreamVote", "")
					end
					break
				end
			end
		end
		local ok, err = xpcall(Run.expedition, debug.traceback)
		if not ok then
			warn("[Belltide] expedition error:", err)
			Run.active = false
			Foes.clear()
			Run.home()
			task.wait(2)
		end
	end
end

return Run
