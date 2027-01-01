--!strict
-- Feet that stay where they are put. Each foot is either down, held to one spot of the world while the body passes
-- over it, or on its way to the next spot. The knees are solved from that, so nothing slides at any speed.
-- Speeds here are those of a hero sized body; lengths scale with the legs.
local Gait = {}
Gait.__index = Gait

local V3, V0 = Vector3.new, Vector3.zero
local sqrt, acos, asin, atan2, deg, rad = math.sqrt, math.acos, math.asin, math.atan2, math.deg, math.rad
local clamp, min, max, sin, cos, exp, abs = math.clamp, math.min, math.max, math.sin, math.cos, math.exp, math.abs

-- speed, then: length of a whole stride, how much of it a foot spends on the ground, how far the hips sink, how much
-- they bob, how high the foot is carried, how far the heel peels off
local ROWS = {
	{ 0, 2.4, 1.35, 0.03, 0, 0.2, 12 },
	{ 3, 3.1, 1.6, 0.05, 0, 0.24, 18 },
	{ 7, 5, 2, 0.1, 0.02, 0.42, 28 },
	{ 14.5, 9.8, 2.3, 0.13, 0.08, 0.7, 42 },
	{ 23.5, 14.8, 2.35, 0.18, 0.1, 0.92, 52 },
	{ 31, 18.6, 2.3, 0.2, 0.1, 0.95, 56 },
	{ 48, 25, 2.4, 0.24, 0.09, 1, 56 },
}
local row
function row(v: number, i: number, mul: any): number
	if mul and mul[i] then
		return row(v, i) * mul[i]
	end
	for k = 2, #ROWS do
		local b = ROWS[k]
		if v <= b[1] or k == #ROWS then
			local a = ROWS[k - 1]
			local t = clamp((v - a[1]) / (b[1] - a[1]), 0, 1)
			return a[i] + (b[i] - a[i]) * t
		end
	end
	return ROWS[1][i]
end
local function smooth(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
Gait.smooth = smooth

local function frames(j: any): (CFrame, CFrame)
	if j:IsA("Motor6D") then
		return j.C0, j.C1
	end
	return j.Attachment0.CFrame, j.Attachment1.CFrame
end

function Gait.new(model: Model, J: any, l1: number, l2: number): any
	if not (J.R and J.RH and J.LH and J.RA and J.LA) then
		return nil
	end
	local a0, a1 = frames(J.R)
	local g: any = { l1 = l1, l2 = l2, leg = l1 + l2, k = (l1 + l2) / 1.93, base = a0.Position, hip = {}, high = {}, long = {}, feet = {}, phase = 0, y = 0, mode = "stand", modeT = 0, sink = 0, cad = 0, quiet = 0 }
	for s, side in { R = 1, L = -1 } do
		local h0 = frames(J[s .. "H"])
		local _, f1 = frames(J[s .. "A"])
		local foot = model:FindFirstChild(if s == "R" then "RightFoot" else "LeftFoot") :: BasePart?
		g.hip[s] = (a1:Inverse() * h0).Position
		g.high[s] = f1.Position.Y + (if foot then foot.Size.Y / 2 else 0.15)
		g.long[s] = if foot then foot.Size.Z / 2 else 0.5
		g.feet[s] = { side = side, down = true, p = V0, rel = V0, from = V0, t = 0, dur = 0, u0 = 0, pitch = 0, off = if s == "R" then 0 else 0.5, set = false }
	end
	g.floor = g.base.Y + g.hip.R.Y - g.leg - g.high.R -- the ground, seen from the root
	return setmetatable(g, Gait)
end

-- where a foot rests when nobody is going anywhere. Armed, one foot stands ahead of the other
local function home(g: any, f: any, face: CFrame): Vector3
	return face:VectorToWorldSpace(V3(f.side * (g.wide or 0.58), 0, if f.side > 0 then g.stag else -g.stag) * g.k)
end
-- puts both feet under the body at once: after a jump through space, or the first time
function Gait.reset(g: any, root: CFrame)
	for _, f in g.feet do
		f.down, f.p, f.pitch, f.dur = true, root.Position + home(g, f, root.Rotation) + V3(0, g.floor, 0), 0, 0
		f.rel = f.p - root.Position
	end
	g.mode, g.modeT, g.y, g.set = "stand", 0, 0, true
end

local function lift(g: any, f: any, u: number, dur: number)
	f.down, f.from, f.t, f.dur, f.u0, f.p0, f.s, f.u = false, f.rel, 0, dur, u, f.pitch, 0, u
end
-- the height a foot comes down to, and whether the ground itself said so
local function ground(g: any, root: CFrame, rel: Vector3): (number, boolean)
	local y = root.Position.Y + g.floor
	local at = g.floorAt and g.floorAt(V3(root.Position.X + rel.X, y, root.Position.Z + rel.Z))
	if at and abs(at - y) < 1.6 * g.k then
		return at, true
	end
	return y, false
end
local function plant(g: any, f: any, root: CFrame, hard: boolean?)
	f.down, f.dur, f.since = true, 0, 0
	local y
	y, f.sure = ground(g, root, f.rel)
	f.p = V3(root.Position.X + f.rel.X, y, root.Position.Z + f.rel.Z)
	if g.onPlant then
		g.onPlant(f.side, g.v, f.p, hard == true)
	end
end

-- vel: how the body really moves. want: where the player asks to go, or nil when that is not known
function Gait.step(g: any, dt: number, root: CFrame, moved: Vector3, vel: Vector3, want: Vector3?, ang: number)
	local k = g.k
	if not g.set or moved.Magnitude > 9 * k then
		Gait.reset(g, root)
	end
	local v = V3(vel.X, 0, vel.Z) / k
	local speed = v.Magnitude
	g.v = speed
	g.modeT += dt
	local asks = if want then want.Magnitude / k else -1
	local dir = if speed > 0.3 and not (want and speed < 3 and asks > 0.8 and want:Dot(v) <= 0) then v / speed elseif asks > 0.3 then (want :: Vector3).Unit else root.LookVector
	dir = V3(dir.X, 0, dir.Z)
	dir = if dir.Magnitude > 1e-3 then dir.Unit else V3(0, 0, -1)
	-- to brake is to have a foot out in front: asked to stop, or to go the other way
	local slow = g.slow or speed
	slow += (speed - slow) * (1 - exp(-dt * 8))
	g.slow = slow
	local brake = if want then speed > 3 and (want:Dot(dir) / k < speed * (if asks < 1 then 0.5 else -0.1)) else slow - speed > 2.2 and speed < 16 and speed > 0.8
	local was = g.mode
	local mode
	if brake then
		mode = "brake"
	elseif (if want then asks > 0.8 else speed > (if was == "go" then 1.2 else 2)) or was ~= "stand" and speed > 5 then
		mode = "go"
	else
		mode = "stand"
	end
	g.brake = mode == "brake"
	if mode ~= was then
		g.mode, g.modeT = mode, 0
	end
	local R, L = g.feet.R, g.feet.L
	local len = row(speed, 2, g.mul)
	local span = row(speed, 3, g.mul)
	local duty = min(span / len, 0.62)
	local turn = CFrame.fromAxisAngle(Vector3.yAxis, rad(ang))
	local across = (root.Rotation * turn).RightVector
	across = V3(across.X, 0, across.Z)
	local pos = root.Position
	g.dir = dir
	for _, f in g.feet do
		if f.down then
			if not f.sure then -- put down by guess, as the body was still sinking: it goes down with the body
				f.p = V3(f.p.X, f.p.Y + (pos.Y + g.floor - f.p.Y) * (1 - exp(-dt * 24)), f.p.Z)
			end
			f.rel = f.p - pos
			f.since = (f.since or 0) + dt
		end
	end

	if mode == "go" then
		if was ~= "go" then
			-- the foot that is further behind goes first; if one is in the air already it simply carries on
			local first = if R.down and not L.down then L elseif L.down and not R.down then R elseif R.rel:Dot(dir) <= L.rel:Dot(dir) + 0.05 then R else L
			local u = duty
			if not first.down then
				u = duty + (1 - duty) * clamp(first.t / max(first.dur, 0.05), 0, 0.8)
			end
			g.phase = u - first.off
			lift(g, first, u, 0)
			local second = if first == R then L else R
			if not second.down then -- both in the air: the other carries on from where it is, in time with the new stride
				lift(g, second, clamp((g.phase + second.off) % 1, 0.05, 0.75), 0)
			end
			g.cad = 2.1
		end
		g.cad = max(0, g.cad - dt * 3) -- the first step is quick, whatever the speed
		local ahead = moved:Dot(dir) / k
		g.phase += max(ahead / len, g.cad * dt * (if asks < 0 then 0.5 else 1))
		for _, f in g.feet do
			local u = (g.phase + f.off) % 1
			if f.down then
				local at = f.rel:Dot(dir) / k
				local side = abs((f.rel - dir * f.rel:Dot(dir)):Dot(across)) / k
				if u >= duty and at < -0.25 * span and u < 0.9 or at < -0.68 * span or at > span * 0.8 or side > 1.3 or (f.short or 0) > 0.35 * k and (f.since or 0) > 0.06 and (f == R and L or R).down then
					lift(g, f, min(u, 0.75), 0)
				end
			else
				local s = clamp((u - f.u0) / (1 - f.u0), 0, 1)
				if u < f.u0 - 0.02 or u < f.u - 0.4 then -- a new stride has begun: this one is over
					s = 1
				end
				f.u = u
				f.s = s
				local to = (dir * (0.37 * span) + across * (f.side * 0.52)) * k
				local fly = (1 - f.u0) * len * k -- how far the ground runs by under it on the way
				if s >= 1 then
					to -= dir * (if u < 0.5 then u else 0) * len * k
				end
				-- the leg trails on a little, reaches past its mark, and is drawn back so that it meets the ground at the ground's own speed
				local hang = min(0.05, 0.42 * k / fly)
				local e = smooth((s - 0.06) / (0.94 - hang))
				local flat = V3(f.from.X, 0, f.from.Z):Lerp(to, e)
				flat += dir * (if s > 1 - hang then (1 - s) * fly else hang * fly * smooth((s - 0.4) / (0.6 - hang)))
				flat -= dir * 0.22 * span * k * sin(math.pi * clamp(s / 0.45, 0, 1))
				local run = clamp((speed - 5) / 14, 0, 1)
				local q = min(s / (1 - hang), 1)
				local rise = row(speed, 6, g.mul) * k * sin(math.pi * q ^ (0.62 + 0.2 * (1 - run))) + 0.15 * k * (if s > 1 - hang then (1 - s) / hang else smooth(q))
				f.rel = V3(flat.X, (f.from.Y - g.floor) * (1 - s) ^ 2 + g.floor + rise, flat.Z)
				-- toe trails, then comes up for the ground
				local peel = -row(speed, 7, g.mul) * (0.5 + 0.9 * run)
				f.pitch = if s < 0.3 then f.p0 + (peel - f.p0) * smooth(s / 0.3) else peel + ((8 + 8 * run) - peel) * smooth((s - 0.3) / 0.55)
				if s >= 1 then
					plant(g, f, root)
				end
			end
		end
	else
		-- standing, or coming to a stand: one foot at a time, and only when it is somewhere it cannot stay
		local hard = mode == "brake"
		for _, f in g.feet do
			local other = if f == R then L else R
			local rest = home(g, f, root.Rotation * turn)
			local to = rest
			if hard and f.brace then
				to = dir * (0.95 + 0.012 * speed) * k + across * f.side * 0.6 * k
			end
			if f.down then
				local off = f.rel - V3(rest.X, f.rel.Y, rest.Z)
				local fore = root.Rotation * turn
				local z, x = abs(off:Dot(fore.LookVector)) / k, abs(off:Dot(fore.RightVector)) / k
				local far = V3(f.rel.X, 0, f.rel.Z).Magnitude / k
				local loose = if hard then far > 1.55 else (z > (if g.modeT > 1.6 then 0.34 else 0.62) or x > 0.3 or far > 1.2)
				if loose and other.down and (other.since or 0) > (if hard then 0 else 0.05) and ((f.since or 1) > 0.13 or far > 1.7) then
					lift(g, f, 0, if hard then 0.12 elseif far > 1.3 then 0.17 else 0.24)
					f.brace = false
				end
			else
				if was == "go" or f.dur == 0 then -- caught in the air: get it down
					local s = f.s or 0.5 -- how far it had come
					local both = not other.down
					-- the one nearer the ground becomes the brace
					f.brace = hard and (not both or s >= (other.s or 0.5) and not other.brace)
					lift(g, f, 0, if f.brace then 0.085 else 0.15)
				end
				f.t += dt
				local s = clamp(f.t / f.dur, 0, 1)
				f.s = s
				local e = smooth(s)
				local up = max(0, f.from.Y - g.floor)
				local flat = V3(f.from.X, 0, f.from.Z):Lerp(V3(to.X, 0, to.Z), e)
				local rise = (if up > 0.3 * k then 0 else 0.2 * k + 0.12 * (V3(to.X, 0, to.Z) - V3(f.from.X, 0, f.from.Z)).Magnitude) * sin(math.pi * s)
				f.rel = V3(flat.X, g.floor + up * (1 - e) + rise, flat.Z)
				f.pitch = f.p0 * (1 - smooth(s * 1.6)) + (if f.brace then 14 else 4) * sin(math.pi * clamp(s, 0, 1)) + (if f.brace then 10 * s else 0)
				if s >= 1 then
					f.brace = false
					plant(g, f, root, hard)
				end
			end
		end
	end
	-- a foot on the ground: flat, then up on its toes as the body leaves it behind
	for _, f in g.feet do
		if f.down then
			local at = f.rel:Dot(dir) / k
			local fwd = dir:Dot(root.LookVector) > -0.2
			local peel = if mode == "go" and fwd then -row(speed, 7, g.mul) * smooth((-at - 0.05 * span) / (0.55 * span)) else 0
			f.pitch += (peel - f.pitch) * (1 - exp(-dt * (if peel < f.pitch then 60 else 32)))
		end
	end
	-- how low the hips ride
	local bob = row(speed, 5, g.mul)
	local mid = (g.phase - duty / 2) % 0.5 * 2 -- 0 when a foot is right under the body
	local moving = if mode == "go" then 1 else 0
	g.live = (g.live or 0) + (moving - (g.live or 0)) * (1 - exp(-dt * 14))
	local y = -row(speed, 4, g.mul) * (0.35 + 0.65 * g.live) - bob * cos(mid * 2 * math.pi) * g.live
	g.want = y * k
end

-- the ankle of a foot, in the space of the root, when the sole's ball is at rel and the foot is tipped by pitch
local function ankle(g: any, s: string, inv: CFrame, yaw: number, pitch: number): Vector3
	local f = g.feet[s]
	local b = inv:VectorToObjectSpace(f.rel)
	local long, high = g.long[s], g.high[s]
	local p = rad(pitch)
	-- the ball is half way from the middle of the foot to its tip. Tipping forward turns about the tip, back about the heel
	local z, y
	if pitch < 0 then
		local dz, dy = long, high -- from the tip back to the ankle
		z = -long * 0.5 + dz * cos(-p) - dy * sin(-p)
		y = dz * sin(-p) + dy * cos(-p)
	else
		local dz, dy = -long, high -- from the heel forward to the ankle
		z = long * 1.5 + dz * cos(p) + dy * sin(p)
		y = -dz * sin(p) + dy * cos(p)
	end
	local a = rad(yaw)
	-- each leg keeps to its own side of the hips: when the body swings round, no foot passes through the other leg
	local lat = (b.X * cos(a) - b.Z * sin(a)) * f.side
	local short = 0.53 * g.k - lat
	f.short = short
	if short > 0 then
		b += V3(cos(a), 0, -sin(a)) * (short * f.side)
	end
	return V3(b.X + sin(a) * z, b.Y + y, b.Z + cos(a) * z)
end

-- how far the hips must come down so that every planted foot can still be reached
function Gait.drop(g: any, dt: number, root: CFrame, rot: CFrame, shift: Vector3, yaw: number, sink: number): number
	local want = g.want - sink
	local reach = g.leg * 0.994
	for s, f in g.feet do
		if f.down or g.mode == "go" and (f.s or 0) > 0.86 then -- one that is about to land counts already
			local h = g.base + shift + rot * g.hip[s]
			for _ = 1, 4 do
				local a = ankle(g, s, root.Rotation, yaw, f.pitch)
				local d = V3(a.X - h.X, 0, a.Z - h.Z).Magnitude
				local top = if d < reach then a.Y + sqrt(reach * reach - d * d) - h.Y else -9
				if top >= want - 0.3 * g.k or f.pitch < -62 or not f.down then
					if f.down and g.mode == "go" and top < want - 0.1 * g.k and f.rel:Dot(g.dir) < 0 then -- it has given all it can: let it go rather than sit down on it
						lift(g, f, clamp((g.phase + f.off) % 1, 0.05, 0.75), 0)
						break
					end
					want = min(want, max(top, want - 0.55 * g.k))
					break
				end
				f.pitch -= 14 -- up on the toes before the hips fall any further
			end
		end
	end
	g.y = if want < g.y then g.y + (want - g.y) * (1 - exp(-dt * 90)) else g.y + (want - g.y) * (1 - exp(-dt * 16))
	return g.y
end

-- hip, knee and ankle angles that put a foot where it belongs
function Gait.leg(g: any, s: string, root: CFrame, rot: CFrame, pos: Vector3, yaw: number, tip: Vector3): (Vector3, Vector3, Vector3)
	local f = g.feet[s]
	local h = g.base + pos + rot * g.hip[s]
	local a = ankle(g, s, root.Rotation, yaw, f.pitch)
	local t = rot:VectorToObjectSpace(a - h)
	local l1, l2 = g.l1, g.l2
	local d = clamp(t.Magnitude, 0.42 * g.leg, 0.9985 * g.leg)
	t = if t.Magnitude > 1e-3 then t.Unit * d else V3(0, -d, 0)
	local bend = acos(clamp((d * d - l1 * l1 - l2 * l2) / (2 * l1 * l2), -1, 1))
	local py, pz = -(l1 + l2 * cos(bend)), l2 * sin(bend)
	local z = asin(clamp(t.X / -py, -0.75, 0.75))
	local x = atan2(t.Z, t.Y) - atan2(pz, py * cos(z))
	x = (x + math.pi) % (2 * math.pi) - math.pi
	return V3(deg(x), 0, deg(z)), V3(-deg(bend), 0, 0), V3(clamp(f.pitch - (tip.X + deg(x) - deg(bend)), -75, 75), 0, clamp(-(tip.Z + deg(z)), -30, 30))
end

-- back on the ground: the feet start from where the fall left them. rel: ball of each foot, in the space of the root
function Gait.land(g: any, root: CFrame, at: { [string]: Vector3 }, front: string, speed: number)
	for s, f in g.feet do
		local w = root:VectorToWorldSpace(at[s])
		local y
		y, f.sure = ground(g, root, w) -- the fall ends a little above the ground
		f.rel = V3(w.X, y - root.Position.Y, w.Z)
		f.pitch, f.brace = 0, false
		f.down, f.p, f.dur, f.since = true, root.Position + f.rel, 0, 0
	end
	g.set = true
	if speed > 4 then
		local f = g.feet[if front == "R" then "L" else "R"]
		g.mode, g.modeT, g.cad = "go", 0, 1
		g.phase = -g.feet[front].off
		lift(g, f, 0.5, 0)
	else
		g.mode, g.modeT = "stand", 0
	end
end
-- the ball of a foot for given joint angles, in the space of the root
function Gait.ball(g: any, s: string, rot: CFrame, pos: Vector3, hip: Vector3, knee: Vector3): Vector3
	local r = CFrame.fromEulerAnglesYXZ(rad(hip.X), rad(hip.Y), rad(hip.Z))
	local b = rad(knee.X)
	local a = g.base + pos + rot * (g.hip[s] + r * V3(0, -g.l1 - g.l2 * cos(b), -g.l2 * sin(b)))
	return a - V3(0, g.high[s], g.long[s] * 0.5)
end

return Gait
