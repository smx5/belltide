-- The test zone's plates: travel pads, a weapon in your hands, a foe woken and put back to sleep.
-- Where they lie is in Shared.ZoneMap. What a plate does is decided here, from where the server sees the player stand.
local RS = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Z = require(RS.Shared.ZoneMap)
local TestGen = require(game:GetService("ServerStorage").TestGen)
local D = Ctx.D
local Hero, Foes = Ctx.Hero, Ctx.Foes_
local Zone = { awake = {} }

local place = workspace:WaitForChild("Proving", 10)
if not place or place:GetAttribute("Sig") ~= TestGen.sign() then -- there are more weapons or foes than when it was built
	TestGen.build()
	place = workspace.Proving
end
local bays = table.clone(Z.foes)
table.insert(bays, Z.spar)
Zone.bays = bays

-- every plate as { x, z, half its width, what it does }
local plates = {}
local function plate(at, r, act)
	table.insert(plates, { x = at.X, z = at.Z, r = r, act = act })
end

local function sleep(i)
	local e = Zone.awake[i]
	if e then
		if e.model.Parent and e.hp > 0 then
			Foes.remove(e)
		end
		Zone.awake[i] = nil
	end
	place:SetAttribute("Awake" .. i, nil)
end
Zone.sleep = sleep
function Zone.wake(i)
	local b = bays[i]
	if Zone.awake[i] then
		return
	end
	if b.group == "boss" then -- one great one at a time
		for k in table.clone(Zone.awake) do
			if bays[k].group == "boss" then
				sleep(k)
			end
		end
	end
	local cf = CFrame.new(D.Test) * b.cf
	local _, yaw = cf:ToEulerAnglesYXZ()
	local spar = b.group == "spar"
	local was = { hp = Foes.scale.hp, dmg = Foes.scale.dmg }
	if spar then
		Foes.scale.hp, Foes.scale.dmg = 1.5, 0.12
	end
	local e = Foes.spawn(b.id, cf.Position, { yaw = yaw, plain = true })
	Foes.scale.hp, Foes.scale.dmg = was.hp, was.dmg
	e.home = D.Test + b.home
	if spar then
		e.slowUntil = math.huge
	end
	Zone.awake[i] = e
	place:SetAttribute("Awake" .. i, true)
	Ctx.fx("anim", e.model, "Roar", 1.2, 0)
	e.nextAtk = Ctx.now() + 1.4
	return e
end

for _, q in Z.pads do
	plate(q.at, 3.2, function(p)
		Hero.teleport(p, CFrame.lookAlong(D.Test + q.to, q.look))
		Ctx.fxTo(p.plr, "plate", "pad")
	end)
end
for _, q in Z.weapons do
	plate(q.at, 3.2, function(p)
		if p.weapon.type ~= q.id then
			Hero.Act.try(p, q.id)
			Ctx.fxTo(p.plr, "plate", "arm", D.Weapons[q.id].names[1], D.FamName[q.fam])
		end
	end)
end
for i, b in bays do
	plate(b.fight.Position, 2.7, function(p)
		if b.group == "boss" and not p.plr:GetAttribute("Dev") then
			Ctx.fxTo(p.plr, "note", "The great ones only wake here for testers")
		elseif Zone.wake(i) then
			Ctx.fxTo(p.plr, "plate", "wake", b.name)
		end
	end)
	plate(b.rest.Position, 2.7, function(p)
		if Zone.awake[i] then
			sleep(i)
			Ctx.fxTo(p.plr, "plate", "rest", b.name)
		end
	end)
end

for _, k in Z.moves.kinds do
	plate(k.at, 3.1, function(p)
		place:SetAttribute("Moves", k.id)
		Ctx.fxTo(p.plr, "plate", "moves", k.name, k.say)
	end)
end
for _, r in Z.moves.rows do
	plate(r.try, 3.1, function(p) -- walk in their shoes, with their weapon
		local w = D.Heroes[r.id].weapon
		if p.weapon.type ~= w then
			Hero.Act.try(p, w)
		end
		if p.char then
			p.char:SetAttribute("Style", r.id)
		end
		Ctx.fxTo(p.plr, "plate", "style", D.Heroes[r.id].title)
	end)
end
plate(Z.moves.rest, 3.1, function(p)
	if p.char and p.char:GetAttribute("Style") ~= p.hero then
		p.char:SetAttribute("Style", p.hero)
		Ctx.fxTo(p.plr, "plate", "style")
	end
end)

local function under(pos) -- the plate somebody stands on
	if pos.Y > 6.5 or pos.Y < 0 then
		return nil
	end
	for _, q in plates do
		if math.abs(pos.X - q.x) < q.r and math.abs(pos.Z - q.z) < q.r then
			return q
		end
	end
	return nil
end

local function step()
	local here = {}
	for _, p in Ctx.Players do
		if p.test and p.alive and p.root and p.root.Parent then
			local pos = p.root.Position - D.Test
			if pos.Magnitude < 760 and math.abs(pos.Y) < 260 then
				if not p.downed then
					table.insert(here, pos)
				end
				local on = if p.downed or p.lesson then nil else under(pos)
				if on ~= p.plate then -- once for each step onto it
					p.plate = on
					if on then
						on.act(p)
					end
				end
			end
		else
			p.plate = nil
			if not p.test and p.char and p.char:GetAttribute("Style") ~= p.hero then -- another oath's way is only tried on here
				p.char:SetAttribute("Style", p.hero)
			end
		end
	end
	for i, e in table.clone(Zone.awake) do
		if not e.model.Parent then -- fallen and gone, or cleared away from the debug menu
			sleep(i)
		elseif e.hp > 0 then
			local near = false
			local b = bays[i]
			for _, pos in here do
				near = near or (pos - b.home).Magnitude < b.far
			end
			if not near then
				sleep(i)
			end
		end
	end
end

local Safe = require(RS.Shared.Safe)
task.spawn(function()
	while true do
		task.wait(0.1)
		Safe.step("the test zone", step)
	end
end)
return Zone
