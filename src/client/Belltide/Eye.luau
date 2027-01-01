-- The eye behind the hero: how far back it rides, how it leans ahead of a run and settles when the run ends, and how it
-- keeps out of the walls. Where it looks is the player's business.
local V3, V0 = Vector3.new, Vector3.zero
local exp, max, clamp = math.exp, math.max, math.clamp
local me = game:GetService("Players").LocalPlayer
local M = { focus = V3(0, 60, 0), dist = 11.2, off = V0, offV = V0, ahead = V0, run = 0, jog = 0, vel = V0 }

-- v: flat speed of the hero. rush: 0 to 1, how much of a full sprint is in the legs. Returns extra distance and extra width of view
function M.pace(dt, v, rush)
	local pace = clamp((v - 15) / 16, 0, 1) * (if rush > 0 then 1 else 0)
	M.run += (max(pace, 0) - M.run) * (1 - exp(-dt * (if pace > M.run then 2.6 else 3.4)))
	M.jog += (clamp(v / 14, 0, 1) - M.jog) * (1 - exp(-dt * 3))
	return 1.35 * M.jog + 0.9 * M.run, 4 * M.run
end

-- the point the eye turns about. head: where it should be. v: velocity of the hero
function M.follow(dt, head, v, still)
	local f = M.focus
	if (head - f).Magnitude > 60 then
		f, M.off, M.offV, M.ahead, M.vel = head, V0, V0, V0, v
	end
	local flat = V3(v.X, 0, v.Z)
	local kx, ky = 1 - exp(-dt * 15), 1 - exp(-dt * 9)
	f = V3(f.X + (head.X - f.X) * kx, f.Y + (head.Y - f.Y) * ky, f.Z + (head.Z - f.Z) * kx)
	M.focus = f
	local on = not still and (me:GetAttribute("P_oSway") or 0) == 0
	-- a little ahead of a steady run, so there is more to see where the hero is going
	local lead = if on then flat * 0.105 else flat / 15
	if lead.Magnitude > 3.2 then
		lead = lead.Unit * 3.2
	end
	M.ahead += (lead - M.ahead) * (1 - exp(-dt * (if on then 3.2 else 15)))
	-- and a soft spring: left behind by a start, carried on a little by a stop
	local jolt = flat - M.vel
	M.vel = flat
	if on and jolt.Magnitude < 40 then
		M.offV += jolt * 0.16
	end
	local n = max(1, math.ceil(dt * 90))
	for _ = 1, n do
		local h = dt / n
		M.offV += (-M.off * 78 - M.offV * 9.5) * h
		M.off += M.offV * h
	end
	if not on then
		M.off, M.offV = V0, V0
	elseif M.off.Magnitude > 0.8 then
		M.off = M.off.Unit * 0.8
	end
	return if on then f + M.ahead - M.off else f + M.ahead
end

-- slides the turning point back towards the hero when a wall stands between the two
function M.clear(head, pivot, ray)
	local d = pivot - head
	if d.Magnitude < 0.05 then
		return pivot
	end
	local h = workspace:Spherecast(head, 0.6, d, ray)
	return if h then head + d.Unit * max(0, h.Distance - 0.1) else pivot
end
-- how far back the eye may go. In at once, out again at leisure
function M.room(dt, pivot, back, want, ray)
	local h = workspace:Spherecast(pivot, 0.7, back * want, ray)
	local room = if h then max(1.5, h.Distance - 0.2) else want
	M.dist = if room < M.dist then room else M.dist + (room - M.dist) * (1 - exp(-dt * 5))
	return M.dist
end
return M
