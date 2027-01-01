-- Boot order matters: each service attaches itself to Ctx.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")

for _, g in { "Heroes", "Foes", "Dead", "Fence" } do
	PhysicsService:RegisterCollisionGroup(g)
end
for _, pair in { { "Heroes", "Heroes" }, { "Foes", "Foes" }, { "Heroes", "Foes" }, { "Dead", "Dead" }, { "Dead", "Heroes" }, { "Dead", "Foes" }, { "Fence", "Foes" }, { "Fence", "Dead" } } do
	PhysicsService:CollisionGroupSetCollidable(pair[1], pair[2], false)
end

local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local Safe = require(game:GetService("ReplicatedStorage").Shared.Safe)
require(script.Parent.Proj)
local Foes = require(script.Parent.Foes)
local World = require(script.Parent.World)
local Hero = require(script.Parent.Hero)
local Loot = require(script.Parent.Loot)
Ctx.Chimes = Safe.part(script.Parent, "Chimes", { "load", "publish", "setOut", "earn" })
local Run = require(script.Parent.Run)
Safe.part(script.Parent, "Bounty")
Safe.part(script.Parent, "Market")
local Hall = require(script.Parent.Hall)
Hall.start()
local Debug = Safe.part(script.Parent, "Debug", { "start", "join" })
Debug.start()
Safe.part(script.Parent, "Zone")

local function join(plr)
	if Ctx.Players[plr] then
		return
	end
	local p = Hero.newState(plr)
	Debug.join(plr)
	task.spawn(Run.load, p)
	local t0 = os.clock()
	while not p.loaded and os.clock() - t0 < 2.5 do -- a slow save must not keep anyone outside the hall
		task.wait(0.05)
	end
	if Ctx.Players[plr] == p and not p.ready and not Run.back(p) then
		Hall.arrive(p)
	end
end
Players.PlayerAdded:Connect(join)
for _, plr in Players:GetPlayers() do
	task.spawn(join, plr)
end
Players.PlayerRemoving:Connect(function(plr)
	local p = Ctx.Players[plr]
	if p then
		Run.left(p)
		p.pending, p.leaving = false, true
		task.spawn(Run.save, p)
		Ctx.Players[plr] = nil
		p.alive = false
		if p.char then
			p.char:Destroy()
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	Safe.step("the players", Hero.step, dt)
	Safe.step("the foes", Foes.step, dt)
	Safe.step("things in the air", Ctx.Proj.step, dt)
	Safe.step("the world", World.step, dt)
end)

-- Studio-only shortcuts for testing
if RunService:IsStudio() then
	local b = Instance.new("BindableFunction")
	b.Name = "BelltideDebug"
	b.OnInvoke = function(cmd, arg)
		local _, p = next(Ctx.Players)
		if cmd == "skip" then
			Run.skip = true
		elseif cmd == "god" then
			p.iUntil = Ctx.now() + (arg or 1e6)
		elseif cmd == "spawn" then
			Foes.spawn(arg, Ctx.ground(p.root.Position + p.root.CFrame.LookVector * 22), {})
		elseif cmd == "tp" then
			Hero.teleport(p, CFrame.new(arg))
		elseif cmd == "set" then
			for k, v in arg do
				p[k] = v
			end
			Hero.recalc(p)
			Hero.push(p)
		elseif cmd == "weapon" then
			Hero.giveWeapon(p, arg)
		elseif cmd == "rite" then
			for _, c in game:GetService("CollectionService"):GetTagged("Rite") do
				if c:GetAttribute("Rite") == arg and c:HasTag("Interact") then
					Hero.teleport(p, CFrame.new(c.Position + Vector3.new(0, -2, 10)))
					World.startRite(p, c)
					return c
				end
			end
			return false
		elseif cmd == "relics" then -- n random ones
			for _ = 1, arg do
				local g = Loot.relic(p, 2, {})
				local r = g and D.RelicById[g.id]
				if r then
					table.insert(p.relics, { id = r.id, stat = r.stat, v = D.relicAmount(r, g.rank), rank = g.rank })
				end
			end
			Hero.recalc(p, true)
		elseif cmd == "relic" then
			for _, r in Ctx.D.Relics do
				if r.id == arg then
					table.insert(p.relics, r)
				end
			end
			Hero.recalc(p, true)
		elseif cmd == "drop" then -- leave and come straight back
			Run.left(p)
			p.ready, p.alive, p.relics, p.level = false, false, {}, 1
			return Run.back(p)
		elseif cmd == "marks" then
			p.profile.marks += arg
			p.profile.tide = 4
			Run.publish(p)
		elseif cmd == "nights" then
			Run.nights = arg
		elseif cmd == "offer" then
			Hero.offer(p)
		elseif cmd == "info" then
			local n = 0
			for _ in Ctx.Foes do
				n += 1
			end
			return { downs = p.stats.downs, relics = p.relics, flasks = p.flasks, hp = p.hp, max = p.max, sta = p.sta, foes = n, level = p.level, tolls = p.tolls, dmg = p.stats.dmg, alive = p.alive, downed = p.downed, pos = p.root and p.root.Position }
		end
		return true
	end
	b.Parent = game:GetService("ServerStorage")
end

Run.loop()
