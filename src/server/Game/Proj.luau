-- Server-simulated projectiles. Clients get one launch message and render the same path.
local Ctx = require(script.Parent.Ctx)
local now, flat = Ctx.now, Ctx.flat
local Proj = {}
Ctx.Proj = Proj
local live, nextId = {}, 0

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.CollisionGroup = "Default"

function Proj.fire(b)
	nextId += 1
	b.id, b.t0, b.seen = nextId, now(), {}
	if #live > 160 then
		return
	end
	table.insert(live, b)
	local tgt = b.target and (b.target.model or b.target.char)
	Ctx.fx("proj", b.id, b.kind, b.pos, b.vel, b.life, b.color, tgt, b.homing or 0, b.hug == true)
end

local function finish(b, at)
	Ctx.fx("projEnd", b.id, at, b.blast or 0)
	if b.done then
		b.done(at)
	end
	if b.blast then
		for _, e in table.clone(Ctx.Foes) do
			if not b.seen[e] and e.hp > 0 and (e.root.Position - at).Magnitude < b.blast + e.rad then
				b.seen[e] = true
				b.hit(e, at)
			end
		end
	end
end

function Proj.step(dt)
	if #live == 0 then
		return
	end
	local ex = { Ctx.Live }
	for _, p in Ctx.Players do
		if p.char then
			table.insert(ex, p.char)
		end
	end
	params.FilterDescendantsInstances = ex
	for i = #live, 1, -1 do
		local b = live[i]
		local dead
		if b.homing and b.homing > 0 and b.target and b.target.root and b.target.root.Parent then
			local want = (b.target.root.Position - b.pos)
			if want.Magnitude > 4 then
				b.vel = b.vel:Lerp(want.Unit * b.vel.Magnitude, math.min(1, b.homing * dt)).Unit * b.vel.Magnitude
			end
		end
		if b.rehit and now() > (b.again or 0) then
			b.again = now() + b.rehit
			table.clear(b.seen)
		end
		local step = b.vel * dt
		local nxt = b.pos + step
		if b.hug then
			local g = Ctx.ground(nxt)
			if math.abs(g.Y - nxt.Y) > 14 then
				dead = true
			end
			nxt = Vector3.new(nxt.X, g.Y + 2.4, nxt.Z)
		else
			local hit = not b.ghost and workspace:Raycast(b.pos, step, params)
			if hit then
				nxt, dead = hit.Position, true
			end
		end
		-- swept check against targets
		local function near(c, r)
			local seg = nxt - b.pos
			local k = if seg.Magnitude > 0.01 then math.clamp((c - b.pos):Dot(seg) / seg:Dot(seg), 0, 1) else 0
			return (b.pos + seg * k - c).Magnitude < r
		end
		if b.raise then
			for _, q in Ctx.Players do
				if q.downed and q.root and not b.seen[q] and near(q.root.Position, b.radius + 4) then
					b.seen[q] = true
					b.raise(q)
				end
			end
		end
		if b.team == "hero" then
			for _, e in table.clone(Ctx.Foes) do
				if e.hp > 0 and not b.seen[e] and near(e.root.Position, b.radius + e.rad * 1.35) then
					b.seen[e] = true
					b.hit(e, nxt)
					if not b.pierce then
						dead = true
						break
					end
				end
			end
		else
			for _, p in Ctx.Hero.living() do
				if not b.seen[p] and near(p.root.Position, b.radius + 1.7) then
					b.seen[p] = true
					b.hit(p, nxt)
					if not b.pierce then
						dead = true
						break
					end
				end
			end
		end
		b.pos = nxt
		if dead or now() - b.t0 > b.life then
			table.remove(live, i)
			finish(b, nxt)
		end
	end
end

return Proj
