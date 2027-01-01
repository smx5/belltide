-- What a body does when it is struck. It bends over whatever clip is playing and never stops it: the waist folds the way the
-- blow travels, the head and arms are thrown after it a beat later, the feet brace, and it all swings back.
-- Rig calls React.step with the pose it is about to show; the pose it keeps for itself stays clean.
local React = {}
local rad, deg, sin, clamp, abs, max, min = math.rad, math.deg, math.sin, math.clamp, math.abs, math.max, math.min
local V0 = Vector3.zero
local S = Vector3.new
local LIMIT = 66 -- the furthest a body folds, whatever it was doing

local function smooth(t)
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
-- how much of the bend there is at a time after the blow
local function curve(b, t)
	if t <= 0 then
		return 0, true
	elseif t < b.rise then
		return sin(t / b.rise * 1.5708), true
	end
	t -= b.rise + b.stop
	if t <= 0 then
		return 1
	end
	local u = t / b.rest
	local back = sin(clamp((u - 0.75) / 0.8, 0, 1) * math.pi) -- a little past upright, and home
	return 1 - smooth(u) - 0.1 * back * back, false
end

-- dir: the way the blow drives, in the world. amount: degrees at the furthest. how = { cut, rise, stop, rest }
function React.hit(rig, dir, amount, how)
	how = how or {}
	local l = rig.root.CFrame:VectorToObjectSpace(dir)
	l = S(l.X, 0, l.Z)
	l = if l.Magnitude > 0.01 then l.Unit else S(0, 0, 1)
	local cut = how.cut or "left"
	local b = { t = (how.rise or 0.05) * 0.45, amount = amount, dir = l, cut = cut, rise = how.rise or 0.05, stop = how.stop or 0.03, rest = how.rest or 0.42 }
	-- which way the chest goes, and which way the hips do
	local over -- the chest's way, in the body's own frame
	b.sink, b.hips = 0, V0
	if cut == "down" then -- an overhead blow folds it up where it stands
		over, b.sink = S(l.X * 0.35, 0, -1), 1
	elseif cut == "thrust" then -- a point drives the belly out from under the chest
		over, b.hips = S(-l.X, 0, -l.Z), l
	elseif cut == "rise" then
		over = S(l.X * 0.6, 0, if l.Z > 0 then 1 else -0.6)
	elseif cut == "burst" then
		over = l
	else -- a cut from the side carries it along, and it folds over the blade
		over = S(l.X, 0, if l.Z > 0.2 then -0.32 else l.Z)
	end
	b.over = over.Unit
	b.twist = if cut == "left" or cut == "right" then -clamp(l.X, -1, 1) * 0.5 else 0
	-- a second blow starts from wherever the first has left the body
	local r = rig.blow
	b.tilt0, b.hips0, b.arm0, b.leg0 = r and r.tilt or V0, r and r.hipsNow or V0, r and r.armNow or 0, r and r.legNow or 0
	b.lastArm = r and r.arms
	b.tilt, b.hipsNow, b.armNow, b.legNow = b.tilt0, b.hips0, b.arm0, b.leg0
	rig.blow = b
end

local scratch = setmetatable({}, { __mode = "k" }) -- [rig] = the pose with the bend in it
local function euler(v)
	return CFrame.fromEulerAnglesYXZ(rad(v.X), rad(v.Y), rad(v.Z))
end
local function back(cf)
	local x, y, z = cf:ToEulerAnglesYXZ()
	return S(deg(x), deg(y), deg(z))
end
-- turn a frame by v: an axis with a length in degrees
local function lean(cf, v)
	local a = v.Magnitude
	return if a > 0.01 then CFrame.fromAxisAngle(v.Unit, rad(a)) * cf else cf
end

function React.step(rig, dt, out, pos, free)
	local b = rig.blow
	if not b then
		return out, pos
	end
	b.t += dt
	local n = b.rise + b.stop + b.rest
	if b.t > n * 1.62 + 0.1 then
		rig.blow = nil
		return out, pos
	end
	local k, going = curve(b, b.t)
	local lag, first = curve(b, b.t - 0.028)
	local from = if going then 1 - k else 0
	local add = scratch[rig]
	if not add then
		add = {}
		scratch[rig] = add
	end
	for j, v in out do
		add[j] = v
	end
	local clip = rig.clip ~= nil
	-- the chest: up is carried towards b.over. Measured in the frame of the hips, which may themselves be turned
	local axis = S(b.over.Z, 0, -b.over.X) -- up crossed with the way it goes
	local tilt = axis * b.amount * k + b.tilt0 * from
	b.tilt = tilt
	local hips = euler(out.R)
	local chest = hips * euler(out.W)
	local want = lean(chest, tilt)
	local bent = deg(math.acos(clamp(want.UpVector.Y, -1, 1)))
	local was = deg(math.acos(clamp(chest.UpVector.Y, -1, 1)))
	if bent > max(LIMIT, was) then -- already folded that far: go no further
		local lo, hi = 0, 1
		for _ = 1, 6 do
			local m = (lo + hi) / 2
			if deg(math.acos(clamp(lean(chest, tilt * m).UpVector.Y, -1, 1))) > max(LIMIT, was) then
				hi = m
			else
				lo = m
			end
		end
		want = lean(chest, tilt * lo)
	end
	want *= CFrame.Angles(0, rad(b.twist * b.amount * k), 0)
	add.W = back(hips:Inverse() * want)
	-- the head is thrown a beat after the chest, and further
	local nod = axis * b.amount * 0.62 * lag
	local head = want:VectorToObjectSpace(nod)
	add.N = S(clamp(add.N.X + head.X, -62, 48), clamp(add.N.Y - b.twist * b.amount * k * 0.6, -92, 92), clamp(add.N.Z + head.Z, -34, 34))
	-- the arms: they hang from a folded chest, fly out from a thrown one, and trail across a cut
	local q = b.amount / 34
	local hang = b.over.Z < 0
	local arm = min(1.25, q) * (if clip and not (rig.clip.clip.upper) then 0.5 else 1) * (if rig.l1 + rig.l2 > 3.4 then 0.35 else 1) -- a great one's arms are thick: they have less room to swing
	b.armNow = arm * lag
	local a = b.armNow + b.arm0 * (if first then max(0, 1 - lag) else 0)
	local side = b.over.X
	local lift = if hang then 44 * -b.over.Z else 30 * b.over.Z
	add.RS = add.RS + S(lift + 14 * abs(side), 0, 30 + 22 * max(0, side)) * a
	add.LS = add.LS + S(lift + 14 * abs(side), 0, -30 + 22 * min(0, side)) * a
	add.RE = S(clamp(add.RE.X + (if hang then -10 else 24) * a, 0, 138), add.RE.Y, add.RE.Z)
	add.LE = S(clamp(add.LE.X + (if hang then -10 else 24) * a, 0, 138), add.LE.Y, add.LE.Z)
	-- the legs: one goes out to catch the weight. The hips drop onto them, because Rig keeps the lower foot on the ground
	if not free and rig.air < 0.4 then
		local leg = min(1.3, q) * (if clip then 0.6 else 1)
		b.legNow = leg * k
		local g = b.legNow + b.leg0 * from
		local d = b.dir
		local size = (rig.l1 + rig.l2) / 2.6
		if b.sink > 0 then
			add.RH, add.RK = add.RH + S(30 * g, 0, 3 * g), add.RK + S(-58 * g, 0, 0)
			add.LH, add.LK = add.LH + S(22 * g, 0, -3 * g), add.LK + S(-46 * g, 0, 0)
		else
			local away = d.Z -- 1 straight back
			local lead = if d.X > 0 then 1 else -1 -- the foot on the far side steps
			local step, stay = S(-26 * away * g, 0, 0), S(13 * away * g, 0, 0)
			local wide = 15 * abs(d.X) * g
			if lead > 0 then
				add.RH, add.RK = add.RH + step + S(0, 0, wide), add.RK + S(-16 * g, 0, 0)
				add.LH, add.LK = add.LH + stay, add.LK + S(-24 * g, 0, 0)
			else
				add.LH, add.LK = add.LH + step - S(0, 0, wide), add.LK + S(-16 * g, 0, 0)
				add.RH, add.RK = add.RH + stay, add.RK + S(-24 * g, 0, 0)
			end
		end
		local h = b.hips * 0.42 * size * min(1.2, q) * k + b.hips0 * from
		b.hipsNow = h
		if h.Magnitude > 0.01 then -- the belly goes back, the feet stay: the legs slant to reach them
			local x, z = deg(math.asin(clamp(h.Z / (rig.l1 + rig.l2), -0.5, 0.5))), deg(math.asin(clamp(h.X / (rig.l1 + rig.l2), -0.5, 0.5)))
			add.RH += S(x, 0, -z)
			add.LH += S(x, 0, -z)
			pos += h
		end
	end
	return add, pos
end

return React
