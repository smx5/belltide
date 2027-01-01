-- The big ones: attacks that change the whole fight. Each runs inside Foes.perform's thread and must clean up after itself.
local RunService = game:GetService("RunService")
local Ctx = require(script.Parent.Ctx)
local D, now, flat = Ctx.D, Ctx.now, Ctx.flat
local W = {}

local function arena(e)
	if e.home.Z < -3000 then
		return D.Arena, D.ArenaRadius
	end
	return e.home, 120
end
local function living(e)
	return Ctx.Hero.living(e.root.Position)
end
local function inside(e, pos, keep)
	local c, r = arena(e)
	local off = flat(pos - c)
	return if off.Magnitude > r - keep then c + off.Unit * (r - keep) else pos
end
local function there(q)
	return q and q.root and q.root.Parent and q.alive and not q.downed
end

------------------------------------------------------------------- out of sight, a shadow on the sand, and down
function W.skyfall(e, a, p, x)
	local F = Ctx.Foes_
	F.faceTo(e, x.track())
	Ctx.fx("anim", e.model, a.clip or "Ascend", 1, 0.35)
	task.wait(0.8)
	if not x.ok() then return end
	e.invuln = true
	local function back()
		e.invuln = false
		if e.root.Parent then
			e.root.Anchored = false
			e.model:SetAttribute("Gone", nil)
			e.hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end
	Ctx.fx("skyup", e.model, x.color)
	e.model:SetAttribute("Gone", true)
	e.hum:ChangeState(Enum.HumanoidStateType.Physics)
	e.root.AssemblyLinearVelocity = Vector3.new(0, 420, 0)
	task.wait(0.55)
	if not x.ok() then back() return end
	e.root.Anchored = true
	local n = if e.phase == 2 then (a.count or 1) else 1
	local c
	for i = 1, n do
		local all = living(e)
		local q = if i == 1 and there(p) then p else all[math.random(math.max(#all, 1))]
		local hunt = if i == 1 then 1.7 else 0.9
		if q then
			Ctx.fx("hunt", q.char, hunt, a.radius, x.color)
		end
		task.wait(hunt)
		if not x.ok() then back() return end
		c = Ctx.ground(inside(e, if there(q) then q.root.Position else e.home, 24))
		local last = i == n
		Ctx.fx("tele", "circle", c, a.radius, 1, x.color, nil)
		task.wait(0.55)
		if not x.ok() then back() return end
		if last then
			e.model:PivotTo(CFrame.new(c + Vector3.new(0, e.foot + 190, 0)) * e.ao.CFrame.Rotation)
			e.root.Anchored = false
			e.root.AssemblyLinearVelocity = Vector3.new(0, -400, 0)
		end
		Ctx.fx("skydown", if last then e.model else nil, c, a.radius, 0.45, x.color)
		task.wait(0.45)
		if not x.ok() then back() return end
		Ctx.fx("boom", c, a.radius, x.color, "ult")
		F.strike(e, c, a.radius, x.mult, { heavy = true })
	end
	e.root.AssemblyLinearVelocity = Vector3.zero
	e.model:PivotTo(CFrame.new(c + Vector3.new(0, e.foot + 0.3, 0)) * e.ao.CFrame.Rotation)
	back()
	Ctx.fx("anim", e.model, "Touchdown", 0.8, 0)
	e.openUntil = now() + 2
	task.wait(2)
end

------------------------------------------------------------------- walls that cross the whole arena: find the gap, or roll through
local GAP, FAST = 30, 60
function W.walls(e, a, _, x)
	local c, r = arena(e)
	Ctx.fx("anim", e.model, a.clip or "Part", 0.9, 0.5)
	Ctx.fx("charge", e.model, 1.1, x.color)
	e.hum:Move(Vector3.zero)
	task.wait(1.1)
	if not x.ok() then return end
	local yaw = math.random(0, 7) * math.pi / 4
	local side = if math.random() < 0.5 then 1 else -1
	local last = 0
	for i = 1, a.count do
		local dir = Vector3.new(math.cos(yaw), 0, math.sin(yaw))
		local lat = Vector3.new(-dir.Z, 0, dir.X)
		local all = living(e)
		local q = all[(i - 1) % math.max(#all, 1) + 1]
		-- the first gap opens near somebody; each one after sits a run away from the last
		local at = if i == 1 or not q then (if q then lat:Dot(flat(q.root.Position - c)) else 0) + side * math.random(12, 34) else last + (if last > 0 then -1 else 1) * math.random(34, 52)
		at = math.clamp(at, -r * 0.7, r * 0.7)
		last = at
		local gaps = { at, at + (if at > 0 then -1 else 1) * math.random(120, 150) }
		Ctx.fx("walls", c, dir, r, FAST, gaps, GAP, x.color)
		task.spawn(function()
			local t0, seen = now(), {}
			local front = -r
			while front < r and e.hp > 0 and e.root.Parent do
				front = -r + (now() - t0) * FAST
				for _, h in living(e) do
					local off = flat(h.root.Position - c)
					if not seen[h] and math.abs(off:Dot(dir) - front) < 3.4 and h.root.Position.Y < c.Y + 20 then
						seen[h] = true
						local l, safe = lat:Dot(off), false
						for _, g in gaps do
							safe = safe or math.abs(l - g) < GAP / 2 + 1
						end
						if not safe then
							Ctx.Hero.hurt(h, e.dmg * x.mult, { from = h.root.Position - dir * 4, foe = e, heavy = true, unblockable = true })
						end
					end
				end
				RunService.Heartbeat:Wait()
			end
		end)
		task.wait(1.7)
		if not x.ok() then return end
	end
end

------------------------------------------------------------------- seized: friends can knock you loose, or you can fight free
function W.grab(e, a, p, x)
	local F = Ctx.Foes_
	local wind = 1.05
	Ctx.fx("anim", e.model, a.clip or "Snatch", 1, wind - 0.24)
	F.tell(e, wind, "grab", true)
	local t0 = now()
	while now() - t0 < wind do
		if not x.ok() then return end
		if now() - t0 < wind - 0.14 then
			F.faceTo(e, x.track())
		end
		RunService.Heartbeat:Wait()
	end
	local got
	t0 = now()
	local look = flat(e.root.CFrame.LookVector).Unit
	while now() - t0 < 0.42 and not got do
		if not x.ok() then return end
		e.hum.WalkSpeed = a.speed or 78
		e.hum:Move(look)
		for _, q in living(e) do
			local off = flat(q.root.Position - e.root.Position)
			if not got and off.Magnitude < e.rad + 6 and math.abs(q.root.Position.Y - e.root.Position.Y) < 14 and (off.Magnitude < e.rad + 1 or look:Dot(off.Unit) > 0.3) then
				if Ctx.Hero.hurt(q, e.dmg * 0.3, { from = e.root.Position, foe = e, light = true, unblockable = true }) and there(q) then
					got = q
				end
			end
		end
		RunService.Heartbeat:Wait()
	end
	e.hum:Move(Vector3.zero)
	if not got then
		e.openUntil = now() + 1.3
		Ctx.fx("anim", e.model, "Spent", 0.9, 0)
		task.wait(1.3)
		return
	end
	local q, held = got, { mash = 0, at = 0 }
	q.token += 1
	q.held, q.guard = held, false
	q.nextAct, q.iUntil, q.grace = now() + 4, now() + 3.4, now() + 5
	q.plr:SetAttribute("Held", true)
	e.hold = { who = q, n = 0 }
	Ctx.fx("held", q.char, e.model, 2.8, x.color)
	Ctx.fx("anim", e.model, "CastBig", 0.5, 1.6)
	t0 = now()
	local bite, free = 0.5, false
	while now() - t0 < 2.8 and x.ok() and there(q) and not free do
		if now() - t0 > bite then
			bite += 0.55
			Ctx.Hero.hurt(q, q.max * 0.045, { pure = true })
			Ctx.fx("squeeze", q.char)
		end
		free = e.hold.n >= 60 or held.mash >= 11
		RunService.Heartbeat:Wait()
	end
	e.hold, q.held = nil, nil
	q.plr:SetAttribute("Held", nil)
	if q.root and q.root.Parent then
		q.nextAct, q.grace = now() + 0.25, now() + 2.5
		local away = look
		if free or not x.ok() then
			q.iUntil = now() + 1
			Ctx.fx("freed", q.char, away * 26 + Vector3.new(0, 24, 0), true)
		elseif there(q) then
			q.iUntil = 0
			Ctx.fx("freed", q.char, away * 60 + Vector3.new(0, 34, 0), false)
			Ctx.Hero.hurt(q, e.dmg * 0.75, { from = e.root.Position, foe = e, heavy = true, unblockable = true })
		end
	end
	if free and x.ok() then
		F.stagger(e, 2.6, "Stagger", true)
	elseif x.ok() then
		task.wait(0.8)
	end
end

------------------------------------------------------------------- the great one: break it, hide from it, or roll at the last instant
local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Include
local function covered(from, q)
	local arenaProps = workspace.World:FindFirstChild("Arena")
	sight.FilterDescendantsInstances = { arenaProps or workspace.World, workspace.Terrain }
	local to = q.root.Position
	local side = flat(to - from)
	side = if side.Magnitude > 1 then Vector3.new(-side.Z, 0, side.X).Unit * 1.5 else Vector3.xAxis
	for k = -1, 1 do
		local goal = to + side * k
		if not workspace:Raycast(from, (goal - from) * 0.985, sight) then
			return false
		end
	end
	return true
end
W.covered = covered
function W.hush(e, _, _, x)
	local F = Ctx.Foes_
	local c, r = arena(e)
	Ctx.fx("vanish", e.model, 0.9, x.color)
	task.wait(0.6)
	if not x.ok() then return end
	local at = Ctx.ground(c)
	e.root.AssemblyLinearVelocity = Vector3.zero
	e.model:PivotTo(CFrame.new(at + Vector3.new(0, e.foot + 0.3, 0)) * e.ao.CFrame.Rotation)
	F.faceTo(e, x.track())
	task.wait(0.4)
	if not x.ok() then return end
	local n = math.max(#living(e), 1)
	local dur = 9
	e.hush = { n = 0, need = 215 * (0.45 + 0.55 * n) }
	e.model:SetAttribute("Hush", 0)
	Ctx.fx("hush", e.model, at, dur, x.color, e.def.hush, r)
	Ctx.fx("anim", e.model, "CastBig", 0.8, dur - 0.9)
	local t0 = now()
	while now() - t0 < dur and x.ok() and e.hush.n < e.hush.need do
		e.model:SetAttribute("Hush", math.floor(e.hush.n / e.hush.need * 50) / 50)
		task.wait(0.05)
	end
	local broke = e.hush.n >= e.hush.need
	e.hush = nil
	if e.root.Parent then
		e.model:SetAttribute("Hush", nil)
	end
	Ctx.fx("hushEnd", e.model, broke, at, r, x.color)
	if not x.ok() then return end
	if broke then
		F.stagger(e, 5, "Stagger", true)
		return
	end
	task.wait(0.12) -- the light needs a moment to cross the sand; a roll timed on the flash is enough
	local from = at + Vector3.new(0, 14, 0)
	for _, q in living(e) do
		if flat(q.root.Position - c).Magnitude < r + 40 and not covered(from, q) then
			Ctx.Hero.hurt(q, q.max * 0.72, { from = from, foe = e, heavy = true, unblockable = true })
		end
	end
	e.openUntil = now() + 1.8
	Ctx.fx("anim", e.model, "Spent", 0.63, 0)
	task.wait(1.8)
end

return W
