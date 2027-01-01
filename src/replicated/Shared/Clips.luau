--!strict
-- Hand-authored animation clips. Angles are degrees in a canonical frame:
--   arms/legs hang straight down, character faces -Z.  X+ raises a limb forward, Y+ turns left, Z+ rolls.
-- Keys: { time, pose, ease }.  Joints absent from a pose return to the locomotion/stance layer.
-- wind = time of the held anticipation pose; hits = times the weapon is live.
export type Pose = { [string]: { number } }
export type Key = { any }
export type Clip = {
	dur: number, keys: { Key }, wind: number?, hits: { number }?, upper: boolean?, free: boolean?, loop: boolean?,
	bury: boolean?, -- the weapon is meant to go into the ground
	step: { { number } }?, trail: { number }?, hold: boolean?, big: Pose?, ground: boolean?,
	lead: Pose?, hands: string?, bigLead: Pose?, -- what comes straight after the wind-up, for a player and for a foe
}

local Clips: { [string]: Clip } = {}

-- lunge stance helpers (left leg leads / right leg leads / deep crouch)
local function legs(p: Pose, rh: number, rk: number, lh: number, lk: number): Pose
	p.RH, p.RK, p.LH, p.LK = { rh, 0, 4 }, { rk }, { lh, 0, -4 }, { lk }
	return p
end
local function LL(p: Pose, n: number?): Pose
	local k = n or 1
	return legs(p, -30 * k, -22 * k, 42 * k, -46 * k)
end
local function RL(p: Pose, n: number?): Pose
	local k = n or 1
	return legs(p, 42 * k, -46 * k, -30 * k, -22 * k)
end
local function CR(p: Pose, n: number?): Pose
	local k = n or 1
	return legs(p, 50 * k, -92 * k, 40 * k, -84 * k)
end

-- A blow is thrown from the ground up. The hips go first, the chest follows, and the arm is still behind when they are
-- already round; the weapon is at its fastest where it meets the foe, and runs on past it. Clips are written as wind-up,
-- end of the cut and settle; whip() puts the turn of the hips and the moment of contact in between.
local FIRST = { R = 0.72, W = 0.44, RH = 0.5, RK = 0.5, LH = 0.5, LK = 0.5 }
local function blend(a: Pose, b: Pose, f: (string) -> number): Pose
	local out: Pose = {}
	for j, v in a do
		local w, k = b[j], f(j)
		if w then
			local q = {}
			for i = 1, math.max(#v, #w) do
				q[i] = (v[i] or 0) + ((w[i] or 0) - (v[i] or 0)) * k
			end
			out[j] = q
		else
			out[j] = v
		end
	end
	local eyes, chest, hips = out.N, out.W, out.R
	if eyes and chest then -- the eyes stay on the foe whatever the chest does
		eyes[2] = math.clamp(-((chest[2] or 0) + (if hips then hips[2] or 0 else 0)) * 0.9, -88, 88)
	end
	return out
end
local function first(wind: Pose, cut: Pose, hands: string?): Pose
	return blend(wind, cut, function(j)
		local side = j:sub(1, 1)
		local arm = #j == 2 and (j:sub(2) == "S" or j:sub(2) == "E" or j:sub(2) == "W")
		if arm and (hands == "both" or side == (hands or "R")) then
			return if j:sub(2) == "S" then -0.05 else 0
		end
		return if arm then 0.55 else FIRST[j] or 0.4
	end)
end
type Whip = { meet: number?, both: boolean?, left: boolean?, wind: Pose?, cut: Pose?, go: number?, from: number?, keep: boolean? }
local function whip(clip: Clip, o: Whip)
	local keys, tw, th = clip.keys, clip.wind :: number, (clip.hits :: { number })[1]
	local i = 1
	for n, k in keys do
		if math.abs(k[1] - tw) < math.abs(keys[i][1] - tw) then
			i = n
		end
	end
	local a: Pose, b: Pose = table.clone(keys[i][2]), table.clone(keys[i + 1][2])
	for j, v in o.wind or {} do
		a[j] = v
	end
	for j, v in o.cut or {} do
		b[j] = v
	end
	keys[i] = { tw, blend(a, a, function() return 0 end), keys[i][3] }
	local arm = o.meet or 0.62
	local hands = if o.both then "both" elseif o.left then "L" else "R"
	local meet = blend(a, b, function(j)
		local side, bit = j:sub(1, 1), j:sub(2)
		return if (bit == "S" or bit == "E" or bit == "W") and (o.both or side == (if o.left then "L" else "R")) then arm elseif j == "W" then 0.86 else 1
	end)
	local rest = keys[i + 2]
	keys[i + 1] = { th + math.max(0.045, (rest[1] - th) * 0.36), b, "o" }
	table.insert(keys, i + 1, { th, meet, "i" })
	table.insert(keys, i + 1, { tw + (th - tw) * 0.45, first(a, b, hands), "l" })
	clip.lead, clip.hands = b, hands
	-- the step ends where the foot comes down, and that is where the blow lands
	local s = clip.step and clip.step[1]
	if s and clip.step and not o.keep then
		local go, from = o.go or s[3] * (s[2] - s[1]), o.from or tw - 0.025
		clip.step[1] = { from, th, go / (th - from) }
	end
end

----------------------------------------------------------------- one-handed blades
Clips.Sword1 = { dur = 0.6, wind = 0.13, hits = { 0.2 }, trail = { 0.13, 0.36 }, step = { { 0.08, 0.24, 15 } }, keys = {
	{ 0.13, RL({ W = { 6, -52, 0 }, R = { 0, -14, 0 }, RS = { 88, -78, 0 }, RE = { 62 }, RW = { -45 }, LS = { 46, 34, 0 }, LE = { 48 }, N = { 0, 40, 0 } }, 0.5), "o" },
	{ 0.22, LL({ W = { -12, 34, -4 }, R = { -4, 12, 0 }, RS = { 82, 34, 0 }, RE = { 6 }, RW = { -78 }, LS = { -24, -20, -22 }, LE = { 36 }, N = { 4, -26, 0 } }, 0.9), "x" },
	{ 0.36, LL({ W = { -14, 58, -6 }, R = { -4, 18, 0 }, RS = { 70, 72, 0 }, RE = { 26 }, RW = { -82 }, LS = { -30, -24, -26 }, LE = { 40 }, N = { 4, -44, 0 } }, 1), "o" },
	{ 0.6, {}, "io" },
} }
Clips.Sword2 = { dur = 0.58, wind = 0.12, hits = { 0.19 }, trail = { 0.12, 0.34 }, step = { { 0.06, 0.22, 14 } }, keys = {
	{ 0.12, LL({ W = { -6, 62, 0 }, R = { 0, 16, 0 }, RS = { 86, 88, 0 }, RE = { 74 }, RW = { -60 }, LS = { -10, -30, -14 }, LE = { 50 }, N = { 0, -48, 0 } }, 0.7), "o" },
	{ 0.21, RL({ W = { -10, -26, 4 }, R = { -4, -10, 0 }, RS = { 84, -30, 0 }, RE = { 4 }, RW = { -80 }, LS = { 34, 30, -18 }, LE = { 44 }, N = { 4, 22, 0 } }, 0.9), "x" },
	{ 0.34, RL({ W = { -10, -54, 6 }, R = { -4, -16, 0 }, RS = { 74, -76, 0 }, RE = { 16 }, RW = { -84 }, LS = { 44, 34, -20 }, LE = { 52 }, N = { 4, 44, 0 } }, 1), "o" },
	{ 0.58, {}, "io" },
} }
Clips.Sword3 = { dur = 0.82, wind = 0.22, hits = { 0.32 }, trail = { 0.22, 0.46 }, step = { { 0.14, 0.34, 20 } }, keys = {
	{ 0.22, LL({ W = { 20, -22, 0 }, R = { 6, -8, 0 }, RS = { 176, -12, 14 }, RE = { 72 }, RW = { -20 }, LS = { 104, 14, 0 }, LE = { 30 }, N = { -6, 14, 0 } }, 0.35), "o" },
	{ 0.34, LL({ W = { -38, 12, 0 }, R = { -14, 6, 0 }, RS = { 46, 10, 0 }, RE = { 4 }, RW = { -72 }, LS = { -34, -20, -26 }, LE = { 30 }, N = { 24, -8, 0 } }, 1.25), "x" },
	{ 0.52, LL({ W = { -42, 14, 0 }, R = { -14, 6, 0 }, RS = { 34, 12, 0 }, RE = { 10 }, RW = { -78 }, LS = { -36, -22, -28 }, LE = { 34 }, N = { 26, -8, 0 } }, 1.3), "o" },
	{ 0.82, {}, "io" },
} }
-- charged spinning cleave
Clips.SwordH = { dur = 1.05, wind = 0.34, hits = { 0.46, 0.6 }, trail = { 0.32, 0.72 }, step = { { 0.32, 0.58, 20 } }, keys = {
	{ 0.34, CR({ W = { -14, -64, 0 }, R = { -6, -50, 0 }, RS = { 52, -96, 0 }, RE = { 30 }, RW = { -66 }, LS = { 60, 44, 0 }, LE = { 58 }, N = { 6, 66, 0 } }, 0.6), "o" },
	{ 0.46, LL({ W = { -10, 0, 0 }, R = { -6, 16, 0 }, RS = { 86, -10, 0 }, RE = { 2 }, RW = { -82 }, LS = { -20, -50, -40 }, LE = { 16 } }, 0.8), "i" },
	{ 0.66, LL({ W = { -14, 46, 0 }, R = { -8, 372, 0 }, RS = { 84, 46, 0 }, RE = { 4 }, RW = { -84 }, LS = { -30, -40, -40 }, LE = { 20 } }, 1.1), "o" },
	{ 0.8, LL({ W = { -16, 56, 0 }, R = { -8, 378, 0 }, RS = { 72, 70, 0 }, RE = { 18 }, RW = { -84 }, LS = { -30, -40, -40 }, LE = { 24 } }, 1.1), "o" },
	{ 1.05, { R = { 0, 360, 0 } }, "io" },
} }

----------------------------------------------------------------- colossal two-handers
Clips.Great1 = { dur = 1.02, wind = 0.36, hits = { 0.47 }, trail = { 0.34, 0.66 }, step = { { 0.3, 0.5, 18 } }, keys = {
	{ 0.36, RL({ W = { 8, -68, 6 }, R = { 2, -24, 0 }, RS = { 98, -84, 0 }, RE = { 66 }, RW = { -30 }, LS = { 92, -36, 0 }, LE = { 44 }, N = { 0, 62, 0 } }, 0.7), "o" },
	{ 0.48, LL({ W = { -16, 24, -6 }, R = { -8, 14, 0 }, RS = { 78, 20, 0 }, RE = { 8 }, RW = { -82 }, LS = { 74, 26, 0 }, LE = { 18 }, N = { 6, -20, 0 } }, 1.1), "x" },
	{ 0.66, LL({ W = { -20, 72, -8 }, R = { -8, 26, 0 }, RS = { 58, 74, 0 }, RE = { 20 }, RW = { -84 }, LS = { 40, 60, -20 }, LE = { 40 }, N = { 6, -50, 0 } }, 1.2), "o" },
	{ 1.02, {}, "io" },
} }
Clips.Great2 = { dur = 1.0, wind = 0.32, hits = { 0.43 }, trail = { 0.3, 0.62 }, step = { { 0.26, 0.46, 18 } }, keys = {
	{ 0.32, LL({ W = { -8, 76, 0 }, R = { -2, 24, 0 }, RS = { 74, 88, 0 }, RE = { 54 }, RW = { -60 }, LS = { 60, 60, -10 }, LE = { 70 }, N = { 0, -56, 0 } }, 1), "o" },
	{ 0.44, RL({ W = { -12, -20, 6 }, R = { -6, -12, 0 }, RS = { 86, -22, 0 }, RE = { 6 }, RW = { -82 }, LS = { 82, -6, 0 }, LE = { 26 }, N = { 6, 18, 0 } }, 1.1), "x" },
	{ 0.62, RL({ W = { -10, -66, 8 }, R = { -6, -24, 0 }, RS = { 84, -80, 0 }, RE = { 18 }, RW = { -80 }, LS = { 84, -34, 0 }, LE = { 40 }, N = { 6, 54, 0 } }, 1.2), "o" },
	{ 1.0, {}, "io" },
} }
Clips.Great3 = { dur = 1.3, wind = 0.48, hits = { 0.6 }, trail = { 0.46, 0.76 }, step = { { 0.38, 0.6, 22 } }, keys = {
	{ 0.48, LL({ W = { 28, -10, 0 }, R = { 10, -4, 0 }, RS = { 192, -8, 6 }, RE = { 58 }, RW = { 0 }, LS = { 188, 8, -6 }, LE = { 58 }, N = { -14, 6, 0 } }, 0.4), "o" },
	{ 0.6, LL({ W = { -48, 4, 0 }, R = { -22, 2, 0 }, RS = { 52, 8, 0 }, RE = { 4 }, RW = { -66 }, LS = { 52, -8, 0 }, LE = { 6 }, N = { 34, -4, 0 } }, 1.5), "x" },
	{ 0.86, LL({ W = { -52, 4, 0 }, R = { -22, 2, 0 }, RS = { 46, 8, 0 }, RE = { 8 }, RW = { -68 }, LS = { 46, -8, 0 }, LE = { 10 }, N = { 36, -4, 0 } }, 1.55), "o" },
	{ 1.3, {}, "io" },
} }
Clips.GreatH = { dur = 1.7, wind = 0.7, hits = { 0.98 }, trail = { 0.66, 1.1 }, free = true, step = { { 0.68, 0.98, 30 } }, keys = {
	{ 0.5, CR({ W = { 20, -20, 0 }, R = { 4, -10, 0, 0, -0.75 }, RS = { 176, -20, 10 }, RE = { 80 }, RW = { 0 }, LS = { 170, 0, 0 }, LE = { 80 }, N = { -8, 10, 0 } }, 0.8), "o" },
	{ 0.76, CR({ W = { 30, -8, 0 }, R = { 14, -4, 0, 0, 2.6 }, RS = { 200, -8, 6 }, RE = { 40 }, RW = { 10 }, LS = { 196, 8, -6 }, LE = { 44 }, N = { -14, 4, 0 } }, 0.9), "o" },
	{ 0.98, CR({ W = { -56, 0, 0 }, R = { -26, 0, 0, 0, -1.25 }, RS = { 50, 8, 0 }, RE = { 2 }, RW = { -62 }, LS = { 50, -8, 0 }, LE = { 4 }, N = { 36, 0, 0 } }, 1.05), "i" },
	{ 1.28, CR({ W = { -58, 0, 0 }, R = { -26, 0, 0, 0, -1.3 }, RS = { 46, 8, 0 }, RE = { 6 }, RW = { -64 }, LS = { 46, -8, 0 }, LE = { 8 }, N = { 38, 0, 0 } }, 1.05), "o" },
	{ 1.7, {}, "io" },
} }

----------------------------------------------------------------- polearm
Clips.Spear1 = { dur = 0.66, wind = 0.18, hits = { 0.26 }, trail = { 0.18, 0.36 }, step = { { 0.14, 0.28, 20 } }, keys = {
	{ 0.18, RL({ W = { 0, -56, 0 }, R = { 0, -20, 0 }, RS = { 24, -40, 26 }, RE = { 104 }, RW = { -36 }, LS = { 78, -8, 0 }, LE = { 30 }, N = { 0, 56, 0 } }, 0.6), "o" },
	{ 0.27, LL({ W = { -20, 34, 0 }, R = { -8, 14, 0 }, RS = { 92, -20, 0 }, RE = { 2 }, RW = { -88 }, LS = { 16, 20, -30 }, LE = { 60 }, N = { 12, -30, 0 } }, 1.2), "x" },
	{ 0.4, LL({ W = { -22, 38, 0 }, R = { -8, 14, 0 }, RS = { 90, -20, 0 }, RE = { 6 }, RW = { -88 }, LS = { 10, 20, -30 }, LE = { 60 }, N = { 12, -30, 0 } }, 1.2), "o" },
	{ 0.66, {}, "io" },
} }
Clips.Spear2 = Clips.Spear1
Clips.Spear3 = Clips.Great1

----------------------------------------------------------------- caster / bow
Clips.Cast1 = { dur = 0.62, wind = 0.16, hits = { 0.24 }, keys = {
	{ 0.16, RL({ W = { 6, -34, 0 }, RS = { 120, -34, 0 }, RE = { 76 }, RW = { -20 }, LS = { 60, 20, 0 }, LE = { 70 }, N = { 0, 28, 0 } }, 0.5), "o" },
	{ 0.26, LL({ W = { -16, 26, 0 }, R = { -5, 8, 0 }, RS = { 92, 8, 0 }, RE = { 4 }, RW = { -52 }, LS = { -26, -10, -26 }, LE = { 24 }, N = { 8, -20, 0 } }, 0.9), "x" },
	{ 0.4, LL({ W = { -16, 28, 0 }, R = { -5, 8, 0 }, RS = { 88, 8, 0 }, RE = { 8 }, RW = { -54 }, LS = { -26, -10, -26 }, LE = { 24 }, N = { 8, -20, 0 } }, 0.9), "o" },
	{ 0.62, {}, "io" },
} }
Clips.Cast2 = { dur = 0.62, wind = 0.16, hits = { 0.24 }, keys = {
	{ 0.16, LL({ W = { 0, 44, 0 }, RS = { 90, 70, 0 }, RE = { 80 }, RW = { -30 }, LS = { 20, 0, -20 }, LE = { 50 }, N = { 0, -36, 0 } }, 0.5), "o" },
	{ 0.26, RL({ W = { -12, -24, 0 }, R = { -5, -8, 0 }, RS = { 94, -20, 0 }, RE = { 4 }, RW = { -56 }, LS = { 70, 20, 0 }, LE = { 40 }, N = { 8, 20, 0 } }, 0.9), "x" },
	{ 0.4, RL({ W = { -12, -28, 0 }, R = { -5, -8, 0 }, RS = { 90, -26, 0 }, RE = { 8 }, RW = { -56 }, LS = { 70, 20, 0 }, LE = { 40 }, N = { 8, 22, 0 } }, 0.9), "o" },
	{ 0.62, {}, "io" },
} }
Clips.CastBig = { dur = 1.5, wind = 0.6, hits = { 0.82 }, keys = {
	{ 0.6, LL({ W = { 16, 0, 0 }, R = { 4, 0, 0 }, RS = { 178, -8, 12 }, RE = { 14 }, RW = { 0 }, LS = { 160, 10, -30 }, LE = { 20 }, N = { -22, 0, 0 } }, 0.3), "o" },
	{ 0.84, LL({ W = { -26, 0, 0 }, R = { -10, 0, 0 }, RS = { 66, 0, 6 }, RE = { 10 }, RW = { -10 }, LS = { 70, 0, -40 }, LE = { 10 }, N = { 16, 0, 0 } }, 1.1), "x" },
	{ 1.1, LL({ W = { -26, 0, 0 }, R = { -10, 0, 0 }, RS = { 62, 0, 6 }, RE = { 14 }, RW = { -10 }, LS = { 66, 0, -40 }, LE = { 14 }, N = { 16, 0, 0 } }, 1.1), "o" },
	{ 1.5, {}, "io" },
} }
Clips.Bow1 = { dur = 0.62, wind = 0.26, hits = { 0.32 }, keys = {
	{ 0.1, LL({ W = { 0, -30, 0 }, LS = { 74, 24, 0 }, LE = { 20 }, RS = { 70, 40, 0 }, RE = { 60 }, N = { 0, 30, 0 } }, 0.4), "o" },
	{ 0.26, LL({ W = { 0, -74, 0 }, R = { 0, -12, 0 }, LS = { 90, 84, 0 }, LE = { 2 }, RS = { 100, -44, 0 }, RE = { 138 }, RW = { 0 }, N = { 0, 78, 0 } }, 0.8), "io" },
	{ 0.34, LL({ W = { 2, -78, 0 }, R = { 0, -12, 0 }, LS = { 92, 88, 0 }, LE = { 2 }, RS = { 84, -86, 0 }, RE = { 70 }, RW = { 0 }, N = { 0, 80, 0 } }, 0.8), "x" },
	{ 0.62, {}, "io" },
} }
Clips.BowUp = { dur = 1.1, wind = 0.5, hits = { 0.58 }, keys = {
	{ 0.5, LL({ W = { 26, -70, 0 }, R = { 8, -12, 0 }, LS = { 124, 78, 0 }, LE = { 2 }, RS = { 112, -44, 0 }, RE = { 138 }, N = { -16, 74, 0 } }, 1), "io" },
	{ 0.6, LL({ W = { 28, -74, 0 }, R = { 8, -12, 0 }, LS = { 128, 84, 0 }, LE = { 2 }, RS = { 100, -86, 0 }, RE = { 60 }, N = { -16, 76, 0 } }, 1), "x" },
	{ 0.8, LL({ W = { 24, -70, 0 }, R = { 8, -12, 0 }, LS = { 120, 80, 0 }, LE = { 4 }, RS = { 90, -80, 0 }, RE = { 60 }, N = { -16, 72, 0 } }, 1), "o" },
	{ 1.1, {}, "io" },
} }

----------------------------------------------------------------- hero skills
Clips.DashSlash = { dur = 0.86, wind = 0.24, hits = { 0.34, 0.42 }, trail = { 0.22, 0.56 }, step = { { 0.24, 0.44, 78 } }, keys = {
	{ 0.24, CR({ W = { -30, -60, 0 }, R = { -14, -20, 0 }, RS = { 30, -90, 0 }, RE = { 24 }, RW = { -70 }, LS = { 70, 50, 0 }, LE = { 80 }, N = { 24, 60, 0 } }, 0.95), "o" },
	{ 0.36, LL({ W = { -26, 40, 0 }, R = { -16, 16, 0 }, RS = { 90, 50, 0 }, RE = { 2 }, RW = { -84 }, LS = { -50, -10, -20 }, LE = { 10 }, N = { 20, -30, 0 } }, 1.5), "x" },
	{ 0.6, LL({ W = { -28, 56, 0 }, R = { -16, 22, 0 }, RS = { 84, 78, 0 }, RE = { 12 }, RW = { -84 }, LS = { -50, -10, -20 }, LE = { 14 }, N = { 20, -40, 0 } }, 1.5), "o" },
	{ 0.86, {}, "io" },
} }
Clips.LeapSlam = { dur = 1.9, wind = 0.4, hits = { 1.05 }, trail = { 0.7, 1.2 }, free = true, step = { { 0.42, 1.0, 34 } }, keys = {
	{ 0.4, CR({ W = { -34, -20, 0 }, R = { -10, 0, 0, 0, -1.05 }, RS = { -40, -20, 20 }, RE = { 20 }, RW = { -20 }, LS = { -40, 20, -20 }, LE = { 20 }, N = { 26, 0, 0 } }, 1.05), "o" },
	{ 0.78, CR({ W = { 34, 0, 0 }, R = { 18, 0, 0, 0, 9.5 }, RS = { 196, -6, 6 }, RE = { 50 }, RW = { 6 }, LS = { 192, 6, -6 }, LE = { 54 }, N = { -20, 0, 0 } }, 0.9), "o" },
	{ 1.05, CR({ W = { -58, 0, 0 }, R = { -28, 0, 0, 0, -1.3 }, RS = { 44, 6, 0 }, RE = { 2 }, RW = { -62 }, LS = { 44, -6, 0 }, LE = { 4 }, N = { 40, 0, 0 } }, 1.1), "i" },
	{ 1.45, CR({ W = { -60, 0, 0 }, R = { -28, 0, 0, 0, -1.35 }, RS = { 40, 6, 0 }, RE = { 6 }, RW = { -64 }, LS = { 40, -6, 0 }, LE = { 8 }, N = { 42, 0, 0 } }, 1.1), "o" },
	{ 1.9, {}, "io" },
} }
Clips.Bulwark = { dur = 0.9, wind = 0.28, hits = { 0.36 }, keys = {
	{ 0.28, LL({ W = { 14, 0, 0 }, RS = { 160, 0, 10 }, RE = { 40 }, RW = { 0 }, LS = { 150, 0, -10 }, LE = { 40 }, N = { -10, 0, 0 } }, 0.3), "o" },
	{ 0.38, CR({ W = { -20, 0, 0 }, R = { -8, 0, 0 }, RS = { 60, 14, 0 }, RE = { 50 }, RW = { 30 }, LS = { 60, -14, 0 }, LE = { 50 }, N = { 14, 0, 0 } }, 0.7), "x" },
	{ 0.6, CR({ W = { -20, 0, 0 }, R = { -8, 0, 0 }, RS = { 60, 14, 0 }, RE = { 52 }, RW = { 30 }, LS = { 60, -14, 0 }, LE = { 52 }, N = { 14, 0, 0 } }, 0.7), "o" },
	{ 0.9, {}, "io" },
} }

----------------------------------------------------------------- how each of them is wound up and where it bites
local function RL2(n: number): Pose -- the foot that will step is still behind
	return RL({}, n)
end
local function wound(p: Pose, feet: Pose): Pose
	for j, v in feet do
		p[j] = v
	end
	return p
end
whip(Clips.Sword1, { meet = 0.6, go = 2.1, wind = { W = { 4, -52, 0 }, R = { 2, -30, 0 }, RS = { 76, -84, 0 }, RE = { 18 }, RW = { -74 }, LS = { 62, 30, 0 }, LE = { 44 } } })
whip(Clips.Sword2, { meet = 0.4, go = 2, wind = { W = { -6, 62, 0 }, R = { 0, 32, 0 }, RS = { 50, 34, 57 }, RE = { 44 }, RW = { -35, 48 }, LS = { -24, -20, -30 }, LE = { 30 } } })
whip(Clips.Sword3, { meet = 0.62, go = 2.9, wind = wound({ W = { 24, -26, 0 }, R = { 8, -14, 0 }, RS = { 192, -10, 8 }, RE = { 34 }, RW = { -20 }, LS = { 104, 14, 0 }, LE = { 24 } }, RL2(0.6)) })
whip(Clips.Great1, { meet = 0.6, both = true, go = 2.2, wind = { W = { 6, -66, 4 }, R = { 4, -36, 0 }, RS = { 80, -78, 0 }, RE = { 14 }, RW = { -74 }, LS = { 84, 10, 0 }, LE = { 70 } } })
whip(Clips.Great2, { meet = 0.4, both = true, go = 2.2, wind = { W = { -8, 66, 0 }, R = { -2, 36, 0 }, RS = { 60, 34, 52 }, RE = { 46 }, RW = { -50, 36 }, LS = { 50, 60, -20 }, LE = { 50 } } })
whip(Clips.Great3, { meet = 0.64, both = true, go = 3, wind = wound({ W = { 30, -10, 0 }, R = { 12, -4, 0 }, RS = { 198, -8, 6 }, RE = { 40 }, RW = { 14 }, LS = { 194, 8, -6 }, LE = { 42 } }, RL2(0.55)) })
whip(Clips.Spear1, { meet = 0.75, go = 2.4, wind = { W = { 0, -52, 0 }, R = { 0, -26, 0 }, RS = { -11, 34, 57 }, RE = { 96 }, RW = { -42, 28 }, LS = { 88, 22, 0 }, LE = { 6 } },
	cut = { W = { -20, 36, 0 }, R = { -8, 16, 0 }, RS = { 124, -48, 6 }, RE = { 2 }, RW = { -108, 3 } } })
whip(Clips.DashSlash, { meet = 0.6, keep = true, wind = { W = { -26, -50, 0 }, R = { -14, -32, 0 }, RS = { 50, -80, 0 }, RE = { 14 }, RW = { -78 }, LS = { 74, 40, 0 }, LE = { 60 } } })

----------------------------------------------------------------- attacks out of a roll and out of a sprint
-- the same hand-set poses at another pace and reach: up out of a crouch, or thrown forward by the run
local function remake(from: Clip, pace: number, step: { number }, first: Pose?, run: boolean?): Clip
	local keys: { Key } = {}
	for i, k in from.keys do
		local pose: Pose = table.clone(k[2])
		if i == 1 and first then
			for j, a in first do
				pose[j] = a
			end
		end
		if run and k[1] < (from.hits :: { number })[1] - 0.001 then -- the legs go on running until the blow
			pose.RH, pose.RK, pose.LH, pose.LK = nil, nil, nil, nil
		end
		keys[i] = { k[1] / pace, pose, k[3] }
	end
	local function at(t: { number }?): { number }?
		local out: { number } = {}
		for i, v in t or {} do
			out[i] = v / pace
		end
		return if t then out else nil
	end
	return { dur = from.dur / pace, wind = if from.wind then from.wind / pace else nil, hits = at(from.hits), trail = at(from.trail), step = { step }, keys = keys, free = from.free, upper = from.upper }
end
Clips.RollCut = remake(Clips.Sword2, 1.15, { 0.02, 0.165, 26 }, CR({ R = { -10, 16, 0 } }, 0.85))
Clips.RunCut = remake(Clips.Sword3, 1.05, { 0.03, 0.305, 32 }, nil, true)
Clips.RollGreat = remake(Clips.Great2, 1.18, { 0.12, 0.364, 24 }, CR({ R = { -10, 24, 0 } }, 0.8))
Clips.RunGreat = remake(Clips.Great1, 1.02, { 0.06, 0.46, 32 }, nil, true)
Clips.RollSpear = remake(Clips.Spear1, 1.2, { 0.04, 0.217, 26 }, CR({ R = { -8, -20, 0 } }, 0.8))
Clips.RunSpear = remake(Clips.Spear1, 0.92, { 0.03, 0.283, 40 }, nil, true)
Clips.RollCast = remake(Clips.Cast1, 1.3, { 0.02, 0.14, 12 }, CR({}, 0.7))
Clips.RollBow = remake(Clips.Bow1, 1.45, { 0.02, 0.14, 10 }, CR({}, 0.6))

----------------------------------------------------------------- movement / utility
-- down behind the lead hand and gone; over the shoulder, folded small; out on a bent knee with a hand to the ground, and up
Clips.Roll = { dur = 0.66, free = true, ground = true, keys = {
	{ 0.07, { W = { -46, 16, 0 }, R = { -34, 6, 0, 0, -0.95 }, N = { -14, 0, 0 }, RS = { 60, 0, 16 }, RE = { 60 }, LS = { 128, 0, -10 }, LE = { 24 }, RH = { 92, 0, 6 }, RK = { -112 }, LH = { 6, 0, -6 }, LK = { -44 } }, "o" },
	{ 0.2, CR({ W = { -64, 10, 0 }, R = { -168, 0, 8, 0, -1.72 }, N = { -44, 0, 0 }, RS = { 84, 0, 22 }, RE = { 104 }, LS = { 96, 0, -20 }, LE = { 96 } }, 1.45), "l" },
	{ 0.34, CR({ W = { -58, 0, 0 }, R = { -304, 0, 4, 0, -1.6 }, N = { -30, 0, 0 }, RS = { 62, 0, 24 }, RE = { 92 }, LS = { 66, 0, -24 }, LE = { 84 } }, 1.35), "l" },
	{ 0.45, { W = { -44, -10, 0 }, R = { -376, 0, 0, 0, -1.05 }, N = { 34, 0, 0 }, RS = { -30, 0, 26 }, RE = { 30 }, LS = { 74, 0, -14 }, LE = { 10 }, RH = { 26, 0, 6 }, RK = { -104 }, LH = { 104, 0, -8 }, LK = { -98 } }, "o" },
	{ 0.66, { R = { -360, 0, 0 } }, "io" },
} }
-- with the eyes on a foe: a low spring backwards, landing deep
Clips.RollBack = { dur = 0.66, free = true, keys = {
	{ 0.06, { W = { -26, 0, 0 }, R = { -8, 0, 0, 0, -0.6 }, N = { 26, 0, 0 }, RS = { 50, 0, 14 }, RE = { 60 }, LS = { 56, 0, -14 }, LE = { 60 }, RH = { 62, 0, 6 }, RK = { -96 }, LH = { 40, 0, -6 }, LK = { -80 } }, "o" },
	{ 0.2, { W = { -34, 6, 0 }, R = { 6, 0, 0, 0, 0.55 }, N = { 22, 0, 0 }, RS = { 60, 0, 40 }, RE = { 30 }, LS = { 74, 0, -40 }, LE = { 24 }, RH = { 78, 0, 8 }, RK = { -66 }, LH = { 34, 0, -8 }, LK = { -84 } }, "o" },
	{ 0.36, { W = { -38, 10, 0 }, R = { -16, 0, 0, 0, -0.7 }, N = { 40, 0, 0 }, RS = { -26, 0, 34 }, RE = { 34 }, LS = { 64, 0, -26 }, LE = { 22 }, RH = { 10, 0, 8 }, RK = { -58 }, LH = { 84, 0, -8 }, LK = { -84 } }, "i" },
	{ 0.46, { W = { -44, 12, 0 }, R = { -20, 0, 0, 0, -1 }, N = { 48, 0, 0 }, RS = { -30, 0, 30 }, RE = { 30 }, LS = { 66, 0, -20 }, LE = { 14 }, RH = { 8, 0, 8 }, RK = { -84 }, LH = { 100, 0, -8 }, LK = { -98 } }, "o" },
	{ 0.66, {}, "io" },
} }
-- and to either side: over the shoulder without turning away. s: 1 left, -1 right
local function side(s: number): Clip
	local near, far = if s > 0 then "L" else "R", if s > 0 then "R" else "L"
	local function p(o: Pose, a: { number }, b: { number }): Pose
		o[near .. "S"], o[near .. "E"], o[far .. "S"], o[far .. "E"] = { a[1], 0, a[2] * -s }, { a[3] }, { b[1], 0, b[2] * s }, { b[3] }
		return o
	end
	local out: Pose = p({ W = { -36, 0, 6 * s }, R = { -14, 0, 372 * s, 0, -1 }, N = { 34, 0, 0 } }, { 60, 22, 14 }, { 20, 40, 40 })
	out[near .. "H"], out[near .. "K"], out[far .. "H"], out[far .. "K"] = { 86, 0, -14 * s }, { -100 }, { 24, 0, 34 * s }, { -40 }
	return { dur = 0.66, free = true, ground = true, keys = {
		{ 0.07, CR(p({ W = { -30, 0, 22 * s }, R = { -12, 0, 30 * s, 0, -0.9 }, N = { 10, 0, 0 } }, { 60, 40, 20 }, { 50, 10, 70 }), 1.1), "o" },
		{ 0.2, CR(p({ W = { -58, 0, 10 * s }, R = { -20, 0, 168 * s, 0, -1.7 }, N = { -34, 0, 0 } }, { 84, 16, 100 }, { 84, 16, 100 }), 1.45), "l" },
		{ 0.34, CR(p({ W = { -56, 0, 0 }, R = { -20, 0, 304 * s, 0, -1.55 }, N = { -20, 0, 0 } }, { 64, 20, 88 }, { 60, 24, 88 }), 1.35), "l" },
		{ 0.45, out, "o" },
		{ 0.66, { R = { 0, 0, 360 * s } }, "io" },
	} }
end
Clips.RollLeft, Clips.RollRight = side(1), side(-1)

----------------------------------------------------------------- each oath's own dodge and backstep, see Shared.Moves
-- the Bastion goes over like a boulder: slower, closer to the ground, and has to push itself up off a knee
Clips.BastionRoll = { dur = 0.92, free = true, ground = true, keys = {
	{ 0.12, { W = { -52, 10, 0 }, R = { -30, 4, 0, 0, -1.05 }, N = { -10, 0, 0 }, RS = { 74, 0, 20 }, RE = { 96 }, RW = { 4 }, LS = { 110, 0, -16 }, LE = { 40 }, RH = { 88, 0, 14 }, RK = { -116 }, LH = { 20, 0, -14 }, LK = { -60 } }, "o" },
	{ 0.28, CR({ W = { -60, 6, 0 }, R = { -160, 0, 10, 0, -1.7 }, N = { -44, 0, 0 }, RS = { 70, 0, 26 }, RE = { 118 }, RW = { 4 }, LS = { 84, 0, -30 }, LE = { 110 } }, 1.35), "l" },
	{ 0.46, CR({ W = { -58, 0, 0 }, R = { -300, 0, 6, 0, -1.6 }, N = { -30, 0, 0 }, RS = { 60, 0, 28 }, RE = { 112 }, RW = { 4 }, LS = { 66, 0, -30 }, LE = { 96 } }, 1.3), "l" },
	{ 0.58, { W = { -48, -6, 0 }, R = { -378, 0, 0, 0, -1.3 }, N = { 30, 0, 0 }, RS = { 30, 0, 26 }, RE = { 90 }, RW = { 4 }, LS = { 70, 0, -22 }, LE = { 8 }, RH = { 6, 0, 14 }, RK = { -112 }, LH = { 104, 0, -14 }, LK = { -104 } }, "o" },
	{ 0.7, { W = { -40, -4, 0 }, R = { -374, 0, 0, 0, -1.15 }, N = { 28, 0, 0 }, RS = { 26, 0, 24 }, RE = { 96 }, RW = { 4 }, LS = { 62, 0, -20 }, LE = { 20 }, RH = { 6, 0, 14 }, RK = { -104 }, LH = { 96, 0, -14 }, LK = { -98 } }, "io" },
	{ 0.92, { R = { -360, 0, 0 } }, "io" },
} }
Clips.BastionStep = { dur = 0.66, free = true, keys = {
	{ 0.1, CR({ W = { -30, 0, 0 }, R = { -10, 0, 0, 0, -0.75 }, N = { 26, 0, 0 }, RS = { 34, 0, 14 }, RE = { 122 }, RW = { 2 }, LS = { 50, 0, -30 }, LE = { 60 } }, 0.8), "o" },
	{ 0.22, { W = { -22, 0, 0 }, R = { 4, 0, 0, 0, 0.12 }, N = { 18, 0, 0 }, RS = { 34, 0, 14 }, RE = { 122 }, RW = { 2 }, LS = { 60, 0, -50 }, LE = { 30 }, RH = { 40, 0, 14 }, RK = { -36 }, LH = { 34, 0, -14 }, LK = { -44 } }, "o" },
	{ 0.36, CR({ W = { -38, 0, 0 }, R = { -16, 0, 0, 0, -1.05 }, N = { 38, 0, 0 }, RS = { 34, 0, 14 }, RE = { 122 }, RW = { 2 }, LS = { 40, 0, -44 }, LE = { 40 } }, 1), "i" },
	{ 0.44, CR({ W = { -36, 0, 0 }, R = { -14, 0, 0, 0, -0.98 }, N = { 36, 0, 0 }, RS = { 34, 0, 14 }, RE = { 122 }, RW = { 2 }, LS = { 40, 0, -40 }, LE = { 44 } }, 0.96), "l" },
	{ 0.66, {}, "io" },
} }
-- the Oracle does not roll. She lets go of the ground, turns once like a leaf, and sets her feet down again
Clips.OracleDrift = { dur = 0.7, free = true, keys = {
	{ 0.08, CR({ W = { -16, 24, 0 }, R = { -14, 26, 0, 0, -0.42 }, N = { 8, -20, 0 }, RS = { 26, 0, 40 }, RE = { 76 }, RW = { -10 }, LS = { 30, 0, -24 }, LE = { 50 } }, 0.42), "o" },
	{ 0.24, { W = { -8, 14, 0 }, R = { -30, 138, 0, 0, 0.42 }, N = { 12, -14, 0 }, RS = { 26, 0, 40 }, RE = { 76 }, RW = { -10 }, LS = { 8, 0, -74 }, LE = { 16 }, RH = { -4, 0, 3 }, RK = { -30 }, LH = { -20, 0, -3 }, LK = { -52 } }, "io" },
	{ 0.42, { W = { -4, 8, 0 }, R = { -24, 286, 0, 0, 0.36 }, N = { 10, -8, 0 }, RS = { 26, 0, 40 }, RE = { 76 }, RW = { -10 }, LS = { 0, 0, -70 }, LE = { 16 }, RH = { 6, 0, 3 }, RK = { -24 }, LH = { -22, 0, -3 }, LK = { -46 } }, "l" },
	{ 0.54, LL({ W = { -10, 0, 0 }, R = { -6, 356, 0, 0, -0.2 }, N = { 8, 0, 0 }, RS = { 26, 0, 40 }, RE = { 76 }, RW = { -10 }, LS = { 6, 0, -40 }, LE = { 26 } }, 0.42), "o" },
	{ 0.7, { R = { 0, 360, 0 } }, "io" },
} }
Clips.OracleStep = { dur = 0.6, free = true, keys = {
	{ 0.07, CR({ W = { -12, 0, 0 }, R = { -4, 0, 0, 0, -0.34 }, N = { 10, 0, 0 }, RS = { 24, 0, 18 }, RE = { 72 }, RW = { -4 }, LS = { 40, 0, -12 }, LE = { 50 } }, 0.38), "o" },
	{ 0.24, { W = { -10, 0, 0 }, R = { 12, 0, 0, 0, 0.36 }, N = { 0, 0, 0 }, RS = { 24, 0, 18 }, RE = { 72 }, RW = { -4 }, LS = { 66, 0, -26 }, LE = { 14 }, RH = { 26, 0, 3 }, RK = { -20 }, LH = { 12, 0, -3 }, LK = { -34 } }, "io" },
	{ 0.4, { W = { -8, 0, 0 }, R = { 6, 0, 0, 0, 0.04 }, N = { 4, 0, 0 }, RS = { 24, 0, 18 }, RE = { 72 }, RW = { -4 }, LS = { 54, 0, -24 }, LE = { 20 }, RH = { 20, 0, 3 }, RK = { -22 }, LH = { -10, 0, -3 }, LK = { -26 } }, "io" },
	{ 0.6, {}, "io" },
} }
-- the Ranger goes over one shoulder and comes out already running
Clips.RangerRoll = { dur = 0.54, free = true, ground = true, keys = {
	{ 0.05, { W = { -50, 22, 0 }, R = { -40, 12, 0, 0, -1.05 }, N = { -14, 0, 0 }, RS = { 118, 0, 10 }, RE = { 30 }, LS = { -20, 0, -30 }, LE = { 30 }, RH = { 96, 0, 6 }, RK = { -116 }, LH = { 0, 0, -6 }, LK = { -40 } }, "o" },
	{ 0.16, CR({ W = { -66, 14, 0 }, R = { -172, 26, 26, 0, -1.75 }, N = { -46, 0, 0 }, RS = { 92, 0, 20 }, RE = { 104 }, LS = { 20, 0, -40 }, LE = { 70 } }, 1.48), "l" },
	{ 0.27, CR({ W = { -60, 4, 0 }, R = { -306, 14, 14, 0, -1.6 }, N = { -30, 0, 0 }, RS = { 60, 0, 22 }, RE = { 96 }, LS = { 0, 0, -40 }, LE = { 60 } }, 1.38), "l" },
	{ 0.36, { W = { -40, -12, 0 }, R = { -384, 0, 0, 0, -0.85 }, N = { 40, 0, 0 }, RS = { 40, 0, 16 }, RE = { 84 }, LS = { -40, 0, -26 }, LE = { 30 }, RH = { -30, 0, 6 }, RK = { -50 }, LH = { 92, 0, -6 }, LK = { -88 } }, "o" },
	{ 0.54, { R = { -360, 0, 0 } }, "io" },
} }
Clips.RangerStep = { dur = 0.56, free = true, keys = {
	{ 0.05, CR({ W = { -28, 0, 0 }, R = { -8, 0, 0, 0, -0.62 }, N = { 26, 0, 0 }, RS = { 40, 0, 14 }, RE = { 70 } }, 0.7), "o" },
	{ 0.17, { W = { -30, 8, 0 }, R = { 8, 0, 0, 0, 0.5 }, N = { 20, 0, 0 }, RS = { 30, 0, 50 }, RE = { 24 }, LS = { 40, 0, -40 }, LE = { 30 }, RH = { 82, 0, 8 }, RK = { -70 }, LH = { 30, 0, -8 }, LK = { -90 } }, "o" },
	{ 0.31, { W = { -46, 14, 0 }, R = { -22, 0, 0, 0, -1.12 }, N = { 52, 0, 0 }, RS = { 70, 0, 14 }, RE = { 8 }, LS = { -30, 0, -34 }, LE = { 30 }, RH = { 6, 0, 8 }, RK = { -88 }, LH = { 104, 0, -8 }, LK = { -102 } }, "i" },
	{ 0.4, { W = { -42, 12, 0 }, R = { -20, 0, 0, 0, -1.02 }, N = { 48, 0, 0 }, RS = { 60, 0, 14 }, RE = { 14 }, LS = { -30, 0, -30 }, LE = { 34 }, RH = { 6, 0, 8 }, RK = { -82 }, LH = { 98, 0, -8 }, LK = { -96 } }, "l" },
	{ 0.56, {}, "io" },
} }
-- the Blade: one light hop back, sword still between it and the foe
Clips.BladeStep = { dur = 0.52, free = true, keys = {
	{ 0.05, CR({ W = { -20, -8, 0 }, R = { -6, 0, 0, 0, -0.5 }, N = { 18, 6, 0 }, RS = { 40, -10, 12 }, RE = { 60 }, RW = { -40 }, LS = { 40, 0, -14 }, LE = { 50 } }, 0.55), "o" },
	{ 0.17, { W = { -20, -14, 0 }, R = { 4, 0, 0, 0, 0.28 }, N = { 14, 12, 0 }, RS = { 52, -10, 16 }, RE = { 40 }, RW = { -50 }, LS = { 30, 0, -46 }, LE = { 24 }, RH = { 48, 0, 5 }, RK = { -40 }, LH = { 14, 0, -5 }, LK = { -62 } }, "o" },
	{ 0.3, RL({ W = { -26, -16, 0 }, R = { -10, 0, 0, 0, -0.62 }, N = { 26, 14, 0 }, RS = { 40, -8, 14 }, RE = { 50 }, RW = { -48 }, LS = { 24, 0, -36 }, LE = { 34 } }, 1.05), "i" },
	{ 0.52, {}, "io" },
} }

----------------------------------------------------------------- twin blades: one hand answers the other
Clips.Twin1 = { dur = 0.5, wind = 0.1, hits = { 0.16 }, trail = { 0.1, 0.3 }, step = { { 0.05, 0.18, 14 } }, keys = {
	{ 0.1, RL({ W = { 4, -44, 0 }, R = { 0, -12, 0 }, RS = { 96, -62, 0 }, RE = { 64 }, RW = { -40 }, LS = { 34, 26, 0 }, LE = { 70 }, LW = { -40 }, N = { 0, 40, 0 } }, 0.7), "o" },
	{ 0.18, LL({ W = { -14, 34, -4 }, R = { -4, 12, 0 }, RS = { 74, 30, 0 }, RE = { 6 }, RW = { -80 }, LS = { 70, 58, 0 }, LE = { 66 }, LW = { -46 }, N = { 4, -30, 0 } }, 0.95), "x" },
	{ 0.3, LL({ W = { -14, 48, -4 }, R = { -4, 16, 0 }, RS = { 60, 50, 0 }, RE = { 20 }, RW = { -82 }, LS = { 84, 66, 0 }, LE = { 70 }, LW = { -46 }, N = { 4, -40, 0 } }, 0.95), "o" },
	{ 0.5, {}, "io" },
} }
Clips.Twin2 = { dur = 0.48, wind = 0.09, hits = { 0.15 }, trail = { 0.09, 0.28 }, step = { { 0.04, 0.17, 14 } }, keys = {
	{ 0.09, LL({ W = { 2, 46, 0 }, R = { 0, 12, 0 }, LS = { 96, 62, 0 }, LE = { 64 }, LW = { -40 }, RS = { 40, 10, 0 }, RE = { 60 }, RW = { -50 }, N = { 0, -40, 0 } }, 0.8), "o" },
	{ 0.17, RL({ W = { -14, -34, 4 }, R = { -4, -12, 0 }, LS = { 74, -30, 0 }, LE = { 6 }, LW = { -80 }, RS = { 66, -56, 0 }, RE = { 66 }, RW = { -46 }, N = { 4, 30, 0 } }, 0.95), "x" },
	{ 0.28, RL({ W = { -14, -46, 4 }, R = { -4, -16, 0 }, LS = { 60, -48, 0 }, LE = { 20 }, LW = { -82 }, RS = { 82, -64, 0 }, RE = { 68 }, RW = { -46 }, N = { 4, 40, 0 } }, 0.95), "o" },
	{ 0.48, {}, "io" },
} }
-- both hands high, crossed on the way down
Clips.Twin3 = { dur = 0.78, wind = 0.2, hits = { 0.28 }, trail = { 0.18, 0.42 }, step = { { 0.12, 0.3, 26 } }, keys = {
	{ 0.2, CR({ W = { 22, 0, 0 }, R = { 8, 0, 0, 0, 0.5 }, RS = { 176, -10, 18 }, RE = { 48 }, RW = { -10 }, LS = { 176, 10, -18 }, LE = { 48 }, LW = { -10 }, N = { -14, 0, 0 } }, 0.55), "o" },
	{ 0.3, LL({ W = { -40, 0, 0 }, R = { -16, 0, 0 }, RS = { 48, 14, 0 }, RE = { 6 }, RW = { -78 }, LS = { 48, -14, 0 }, LE = { 6 }, LW = { -78 }, N = { 26, 0, 0 } }, 1.25), "x" },
	{ 0.48, LL({ W = { -44, 0, 0 }, R = { -16, 0, 0 }, RS = { 30, 14, 4 }, RE = { 14 }, RW = { -80 }, LS = { 30, -14, -4 }, LE = { 14 }, LW = { -80 }, N = { 28, 0, 0 } }, 1.25), "o" },
	{ 0.78, {}, "io" },
} }
-- a turn with both arms wide: two passes
Clips.Twin4 = { dur = 1.0, wind = 0.28, hits = { 0.38, 0.5, 0.62 }, trail = { 0.28, 0.72 }, step = { { 0.26, 0.6, 26 } }, keys = {
	{ 0.28, CR({ W = { -16, -50, 0 }, R = { -8, -50, 0 }, RS = { 70, -84, 0 }, RE = { 18 }, RW = { -74 }, LS = { 74, 40, 0 }, LE = { 66 }, LW = { -60 }, N = { 6, 60, 0 } }, 0.75), "o" },
	{ 0.42, LL({ W = { -12, 6, 0 }, R = { -8, 130, 0 }, RS = { 84, -34, 0 }, RE = { 2 }, RW = { -84 }, LS = { 84, 34, 0 }, LE = { 2 }, LW = { -84 }, N = { 0, 20, 0 } }, 0.9), "i" },
	{ 0.64, RL({ W = { -12, 30, 0 }, R = { -8, 380, 0 }, RS = { 80, 24, 0 }, RE = { 4 }, RW = { -84 }, LS = { 80, 0, 0 }, LE = { 6 }, LW = { -84 }, N = { 0, -10, 0 } }, 0.9), "l" },
	{ 0.78, RL({ W = { -14, 36, 0 }, R = { -8, 372, 0 }, RS = { 66, 40, 0 }, RE = { 16 }, RW = { -84 }, LS = { 60, 20, 0 }, LE = { 30 }, LW = { -70 }, N = { 2, -20, 0 } }, 0.8), "o" },
	{ 1.0, { R = { 0, 360, 0 } }, "io" },
} }
whip(Clips.Twin1, { meet = 0.6, go = 1.7, wind = { W = { 4, -44, 0 }, R = { 0, -28, 0 }, RS = { 80, -80, 0 }, RE = { 20 }, RW = { -72 } } })
whip(Clips.Twin2, { meet = 0.6, go = 1.7, left = true, wind = { W = { 2, 44, 0 }, R = { 0, 28, 0 }, LS = { 80, 80, 0 }, LE = { 20 }, LW = { -72 } } })
whip(Clips.Twin3, { meet = 0.6, go = 3, both = true, wind = wound({ W = { 24, 0, 0 }, R = { 8, 0, 0, 0, 0.3 }, RS = { 190, -12, 14 }, RE = { 34 }, RW = { -20 }, LS = { 190, 12, -14 }, LE = { 34 }, LW = { -20 } }, RL2(0.6)) })
Clips.TwinRoll = remake(Clips.Twin3, 1.25, { 0.03, 0.224, 21 }, CR({ R = { -10, 0, 0 } }, 0.85))

----------------------------------------------------------------- halberd: both hands, the whole body behind it
Clips.Hal1 = { dur = 0.96, wind = 0.3, hits = { 0.42 }, trail = { 0.28, 0.62 }, step = { { 0.24, 0.44, 18 } }, keys = {
	{ 0.3, RL({ W = { -4, -74, 0 }, R = { -2, -26, 0 }, RS = { 60, -76, 0 }, RE = { 40 }, RW = { -64 }, LS = { 78, -14, 0 }, LE = { 56 }, N = { 2, 74, 0 } }, 1), "o" },
	{ 0.44, LL({ W = { -20, 18, 0 }, R = { -8, 16, 0 }, RS = { 74, 10, 0 }, RE = { 8 }, RW = { -84 }, LS = { 58, -30, 0 }, LE = { 30 }, N = { 6, -16, 0 } }, 1.2), "x" },
	{ 0.62, LL({ W = { -22, 66, 0 }, R = { -8, 28, 0 }, RS = { 66, 66, 0 }, RE = { 14 }, RW = { -84 }, LS = { 40, 0, -20 }, LE = { 40 }, N = { 6, -58, 0 } }, 1.2), "o" },
	{ 0.96, {}, "io" },
} }
Clips.Hal2 = { dur = 1.02, wind = 0.34, hits = { 0.46 }, trail = { 0.32, 0.66 }, step = { { 0.28, 0.48, 20 } }, keys = {
	{ 0.34, LL({ W = { 12, 70, 0 }, R = { 4, 26, 0 }, RS = { 128, 66, 0 }, RE = { 60 }, RW = { -50 }, LS = { 120, 40, 0 }, LE = { 70 }, N = { -6, -64, 0 } }, 0.9), "o" },
	{ 0.48, RL({ W = { -26, -14, 0 }, R = { -12, -10, 0 }, RS = { 70, -20, 0 }, RE = { 6 }, RW = { -80 }, LS = { 66, -34, 0 }, LE = { 20 }, N = { 14, 16, 0 } }, 1.2), "x" },
	{ 0.66, RL({ W = { -28, -56, 0 }, R = { -12, -24, 0 }, RS = { 48, -70, 0 }, RE = { 18 }, RW = { -82 }, LS = { 64, -40, 0 }, LE = { 40 }, N = { 14, 50, 0 } }, 1.2), "o" },
	{ 1.02, {}, "io" },
} }
whip(Clips.Hal1, { meet = 0.6, both = true, go = 2.2, wind = { W = { -4, -66, 0 }, R = { -2, -36, 0 }, RS = { 66, -76, 0 }, RE = { 20 }, RW = { -74 }, LS = { 78, 6, 0 }, LE = { 66 } } })
whip(Clips.Hal2, { meet = 0.4, both = true, go = 2.3, wind = { W = { 6, 76, 0 }, R = { 4, 44, 0 }, RS = { 84, 34, 50 }, RE = { 50 }, RW = { -70, 30 } } })
Clips.Whirl = { dur = 1.45, wind = 0.42, hits = { 0.56, 0.78, 1.0 }, trail = { 0.42, 1.1 }, step = { { 0.42, 1.0, 16 } }, keys = {
	{ 0.42, CR({ W = { -10, -66, 0 }, R = { -4, -56, 0 }, RS = { 66, -80, 0 }, RE = { 24 }, RW = { -74 }, LS = { 70, -10, 0 }, LE = { 60 }, N = { 4, 74, 0 } }, 0.8), "o" },
	{ 0.6, LL({ W = { -8, -6, 0 }, R = { -6, 160, 0 }, RS = { 84, -20, 0 }, RE = { 2 }, RW = { -86 }, LS = { 74, 40, 0 }, LE = { 30 }, N = { 0, 14, 0 } }, 0.85), "i" },
	{ 0.82, RL({ W = { -8, 4, 0 }, R = { -6, 430, 0 }, RS = { 84, -10, 0 }, RE = { 2 }, RW = { -86 }, LS = { 74, 40, 0 }, LE = { 30 }, N = { 0, 0, 0 } }, 0.85), "l" },
	{ 1.04, LL({ W = { -10, 34, 0 }, R = { -8, 716, 0 }, RS = { 82, 34, 0 }, RE = { 4 }, RW = { -86 }, LS = { 60, 30, 0 }, LE = { 40 }, N = { 0, -24, 0 } }, 1), "l" },
	{ 1.18, LL({ W = { -14, 52, 0 }, R = { -8, 738, 0 }, RS = { 70, 60, 0 }, RE = { 16 }, RW = { -84 }, LS = { 40, 10, -10 }, LE = { 40 }, N = { 2, -40, 0 } }, 1.05), "o" },
	{ 1.45, { R = { 0, 720, 0 } }, "io" },
} }

----------------------------------------------------------------- moonblade: long, thin arcs, and one drawn from the hip
Clips.Moon1 = { dur = 0.64, wind = 0.16, hits = { 0.23 }, trail = { 0.15, 0.38 }, step = { { 0.1, 0.25, 20 } }, keys = {
	{ 0.16, CR({ W = { -18, 46, 0 }, R = { -8, 16, 0 }, RS = { 34, 74, 0 }, RE = { 70 }, RW = { -78 }, LS = { 24, 20, -4 }, LE = { 64 }, N = { 8, -44, 0 } }, 0.65), "o" },
	{ 0.25, RL({ W = { 4, -26, 0 }, R = { 2, -10, 0 }, RS = { 112, -24, 0 }, RE = { 4 }, RW = { -76 }, LS = { 10, 0, -26 }, LE = { 30 }, N = { -2, 26, 0 } }, 1), "x" },
	{ 0.4, RL({ W = { 10, -46, 0 }, R = { 4, -16, 0 }, RS = { 148, -44, 0 }, RE = { 12 }, RW = { -70 }, LS = { 6, 0, -28 }, LE = { 30 }, N = { -6, 40, 0 } }, 1), "o" },
	{ 0.64, {}, "io" },
} }
Clips.Moon2 = { dur = 0.68, wind = 0.18, hits = { 0.26 }, trail = { 0.17, 0.4 }, step = { { 0.12, 0.28, 20 } }, keys = {
	{ 0.18, RL({ W = { 14, -42, 0 }, R = { 4, -14, 0 }, RS = { 168, -44, 6 }, RE = { 46 }, RW = { -36 }, LS = { 120, -6, 0 }, LE = { 70 }, N = { -8, 40, 0 } }, 0.55), "o" },
	{ 0.28, LL({ W = { -26, 26, 0 }, R = { -10, 10, 0 }, RS = { 58, 24, 0 }, RE = { 4 }, RW = { -80 }, LS = { 50, -14, 0 }, LE = { 40 }, N = { 14, -22, 0 } }, 1.15), "x" },
	{ 0.44, LL({ W = { -30, 42, 0 }, R = { -10, 14, 0 }, RS = { 34, 44, 0 }, RE = { 16 }, RW = { -84 }, LS = { 30, 0, -14 }, LE = { 40 }, N = { 16, -34, 0 } }, 1.15), "o" },
	{ 0.68, {}, "io" },
} }
whip(Clips.Moon1, { meet = 0.4, go = 1.9, wind = { W = { -18, 66, 0 }, R = { -8, 38, 0 }, RS = { 40, 34, 50 }, RE = { 40 }, RW = { -56, 40 }, RH = { -26, 0, 4 }, RK = { -34 }, LH = { 46, 0, -4 }, LK = { -58 } } })
whip(Clips.Moon2, { meet = 0.62, go = 2.4, wind = { W = { 14, -46, 0 }, R = { 4, -28, 0 }, RS = { 150, -60, 6 }, RE = { 26 }, RW = { -50 } } })
Clips.Moon3 = remake(Clips.Spear1, 0.95, { 0.1, 0.274, 40 }, nil, true)
-- the hand goes to the hip and everything goes quiet
Clips.MoonH = { dur = 1.1, wind = 0.42, hits = { 0.52 }, trail = { 0.42, 0.66 }, step = { { 0.42, 0.56, 90 } }, keys = {
	{ 0.3, CR({ W = { -28, 58, 0 }, R = { -12, 28, 0, 0, -0.5 }, RS = { 40, 66, 0 }, RE = { 84 }, RW = { -94 }, LS = { 30, 34, 0 }, LE = { 74 }, N = { 20, -76, 0 } }, 1.05), "o" },
	{ 0.42, CR({ W = { -30, 66, 0 }, R = { -14, 32, 0, 0, -0.6 }, RS = { 38, 70, 0 }, RE = { 90 }, RW = { -98 }, LS = { 30, 36, 0 }, LE = { 78 }, N = { 20, -84, 0 } }, 1.15), "io" },
	{ 0.54, RL({ W = { -14, -44, 0 }, R = { -14, -22, 0, 0, -0.4 }, RS = { 88, -50, 0 }, RE = { 0 }, RW = { -86 }, LS = { -20, 0, -36 }, LE = { 10 }, N = { 10, 56, 0 } }, 1.5), "x" },
	{ 0.8, RL({ W = { -14, -56, 0 }, R = { -14, -28, 0, 0, -0.4 }, RS = { 84, -72, 0 }, RE = { 4 }, RW = { -88 }, LS = { -20, 0, -36 }, LE = { 14 }, N = { 10, 66, 0 } }, 1.5), "o" },
	{ 1.1, {}, "io" },
} }

whip(Clips.MoonH, { meet = 0.36, keep = true, wind = { RS = { 44, 24, 50 }, RE = { 40 }, RW = { -56, 46 } } })

----------------------------------------------------------------- handbell: swung, not cut
Clips.Bell1 = { dur = 0.62, wind = 0.17, hits = { 0.25 }, step = { { 0.1, 0.24, 10 } }, keys = {
	{ 0.17, RL({ W = { 6, -38, 0 }, R = { 0, -10, 0 }, RS = { 60, -60, 10 }, RE = { 70 }, RW = { 30 }, LS = { 30, 10, -10 }, LE = { 50 }, N = { 0, 34, 0 } }, 0.5), "o" },
	{ 0.27, LL({ W = { -12, 22, 0 }, R = { -4, 8, 0 }, RS = { 92, 16, 0 }, RE = { 10 }, RW = { -30 }, LS = { -14, 0, -24 }, LE = { 30 }, N = { 6, -16, 0 } }, 0.85), "x" },
	{ 0.4, LL({ W = { -10, 26, 0 }, R = { -4, 8, 0 }, RS = { 98, 24, 0 }, RE = { 14 }, RW = { 20 }, LS = { -14, 0, -24 }, LE = { 30 }, N = { 4, -20, 0 } }, 0.85), "b" },
	{ 0.62, {}, "io" },
} }
Clips.Bell2 = { dur = 0.62, wind = 0.16, hits = { 0.24 }, step = { { 0.1, 0.24, 10 } }, keys = {
	{ 0.16, LL({ W = { 2, 40, 0 }, R = { 0, 10, 0 }, RS = { 78, 66, 0 }, RE = { 70 }, RW = { 20 }, LS = { 20, 10, -14 }, LE = { 40 }, N = { 0, -34, 0 } }, 0.6), "o" },
	{ 0.26, RL({ W = { -10, -22, 0 }, R = { -4, -8, 0 }, RS = { 90, -24, 0 }, RE = { 8 }, RW = { -40 }, LS = { 40, 20, 0 }, LE = { 50 }, N = { 6, 18, 0 } }, 0.85), "x" },
	{ 0.4, RL({ W = { -8, -28, 0 }, R = { -4, -8, 0 }, RS = { 94, -36, 0 }, RE = { 14 }, RW = { 14 }, LS = { 40, 20, 0 }, LE = { 50 }, N = { 4, 24, 0 } }, 0.85), "b" },
	{ 0.62, {}, "io" },
} }
whip(Clips.Bell1, { meet = 0.6, go = 1.4, wind = { W = { 6, -44, 0 }, R = { 0, -26, 0 }, RS = { 66, -74, 0 }, RE = { 24 }, RW = { -40 } } })
whip(Clips.Bell2, { meet = 0.4, go = 1.4, wind = { W = { 2, 68, 0 }, R = { 0, 44, 0 }, RS = { 56, 34, 56 }, RE = { 44 }, RW = { -44, 46 } } })
-- raised high, then let ring
Clips.Peal = { dur = 1.25, wind = 0.45, hits = { 0.58 }, keys = {
	{ 0.45, LL({ W = { 14, -10, 0 }, R = { 6, 0, 0, 0, 0.15 }, RS = { 182, -10, 10 }, RE = { 10 }, RW = { 40 }, LS = { 40, 10, -30 }, LE = { 40 }, N = { -22, 8, 0 } }, 0.25), "o" },
	{ 0.6, LL({ W = { -12, 6, 0 }, R = { -4, 0, 0 }, RS = { 150, 6, 4 }, RE = { 30 }, RW = { -40 }, LS = { 30, 0, -46 }, LE = { 10 }, N = { -6, 0, 0 } }, 0.8), "x" },
	{ 0.9, LL({ W = { -6, 4, 0 }, R = { -2, 0, 0 }, RS = { 160, 0, 6 }, RE = { 24 }, RW = { 24 }, LS = { 26, 0, -50 }, LE = { 10 }, N = { -12, 0, 0 } }, 0.7), "b" },
	{ 1.25, {}, "io" },
} }
-- something small thrown overarm with the left hand
Clips.Throw = { dur = 0.6, wind = 0.18, hits = { 0.26 }, keys = {
	{ 0.18, LL({ W = { 12, 40, 0 }, R = { 4, 10, 0 }, LS = { 168, 30, -10 }, LE = { 70 }, RS = { 40, -20, 10 }, RE = { 50 }, N = { -8, -34, 0 } }, 0.6), "o" },
	{ 0.28, RL({ W = { -22, -26, 0 }, R = { -8, -8, 0 }, LS = { 66, -14, 0 }, LE = { 6 }, RS = { 10, 0, 20 }, RE = { 40 }, N = { 10, 20, 0 } }, 1), "x" },
	{ 0.6, {}, "io" },
} }
Clips.Swap = { dur = 0.34, upper = true, hits = { 0.14 }, keys = {
	{ 0.14, { W = { 0, 24, 0 }, RS = { -34, 20, 14 }, RE = { 96 }, RW = { -40 }, N = { 6, -14, 0 } }, "o" },
	{ 0.34, {}, "io" },
} }
Clips.Backstep = { dur = 0.42, keys = {
	{ 0.12, CR({ W = { -18, 0, 0 }, R = { 12, 0, 0 }, RS = { 40, -40, 0 }, RE = { 40 }, LS = { 40, 40, 0 }, LE = { 40 }, N = { 6, 0, 0 } }, 0.6), "o" },
	{ 0.42, {}, "io" },
} }
Clips.Guard = { dur = 0.16, upper = true, hold = true, keys = {
	{ 0.1, { W = { -8, -16, 0 }, RS = { 78, 30, 0 }, RE = { 74 }, RW = { 40 }, LS = { 74, -20, 0 }, LE = { 70 }, N = { 8, 14, 0 } }, "o" },
	{ 0.16, { W = { -8, -16, 0 }, RS = { 78, 30, 0 }, RE = { 74 }, RW = { 40 }, LS = { 74, -20, 0 }, LE = { 70 }, N = { 8, 14, 0 } }, "o" },
} }
Clips.Brace = { dur = 0.26, upper = true, hold = true, keys = { -- low behind the weapon, both hands on it, the shoulder in
	{ 0.12, { W = { 4, -10, 0 }, RS = { 96, 34, 0 }, RE = { 60 }, RW = { 46 }, LS = { 92, -26, 0 }, LE = { 56 }, N = { 2, 8, 0 } }, "o" },
	{ 0.26, { W = { -26, -22, 0 }, RS = { 84, 38, 0 }, RE = { 88 }, RW = { 40 }, LS = { 84, -30, 0 }, LE = { 84 }, N = { 24, 20, 0 } }, "o" },
} }
Clips.Parry = { dur = 0.44, keys = {
	{ 0.07, LL({ W = { -6, 40, 0 }, RS = { 84, 60, 0 }, RE = { 60 }, RW = { 20 }, LS = { 20, 0, -20 }, LE = { 40 }, N = { 0, -30, 0 } }, 0.5), "x" },
	{ 0.18, RL({ W = { -4, -46, 0 }, RS = { 92, -56, 0 }, RE = { 30 }, RW = { 10 }, LS = { 40, 30, 0 }, LE = { 40 }, N = { 0, 38, 0 } }, 0.7), "x" },
	{ 0.44, {}, "io" },
} }
Clips.Drink = { dur = 1.15, upper = true, hits = { 0.6 }, keys = {
	{ 0.3, { W = { 3, -6, 0 }, LS = { 104, -34, 0 }, LE = { 118 }, LW = { 10 }, N = { 6, 0, 0 } }, "io" },
	{ 0.8, { W = { 6, -6, 0 }, LS = { 118, -34, 0 }, LE = { 122 }, LW = { 24 }, N = { 14, 0, 0 } }, "io" },
	{ 1.15, {}, "io" },
} }
Clips.Interact = { dur = 0.8, keys = {
	{ 0.3, CR({ W = { -30, 0, 0 }, RS = { 60, 0, 0 }, RE = { 20 }, N = { 20, 0, 0 } }, 0.6), "io" },
	{ 0.5, CR({ W = { -30, 0, 0 }, RS = { 64, 0, 0 }, RE = { 14 }, N = { 20, 0, 0 } }, 0.6), "io" },
	{ 0.8, {}, "io" },
} }
Clips.Rest = { dur = 0.7, hold = true, keys = {
	{ 0.7, legs({ W = { -16, 0, 0 }, RS = { 40, 10, 0 }, RE = { 60 }, LS = { 30, -10, 0 }, LE = { 60 }, N = { 14, 0, 0 } }, 4, -94, 84, -88), "io" },
} }
Clips.Cheer = { dur = 2.4, keys = {
	{ 0.5, { W = { 12, 0, 0 }, RS = { 176, -6, 8 }, RE = { 8 }, RW = { 0 }, LS = { 10, 0, -16 }, LE = { 20 }, N = { -18, 0, 0 } }, "b" },
	{ 1.9, { W = { 14, 0, 0 }, RS = { 178, -6, 8 }, RE = { 4 }, RW = { 0 }, LS = { 10, 0, -16 }, LE = { 24 }, N = { -20, 0, 0 } }, "io" },
	{ 2.4, {}, "io" },
} }

----------------------------------------------------------------- reactions: small ones, because the bend itself comes from React and knows where the blow came from
Clips.Hit = { dur = 0.36, keys = {
	{ 0.07, CR({ W = { 10, 12, -5 }, R = { 4, 0, 0 }, N = { -10, -6, 0 }, RS = { 20, -20, 30 }, RE = { 40 }, LS = { 20, 20, -30 }, LE = { 40 } }, 0.35), "x" },
	{ 0.36, {}, "io" },
} }
Clips.HitL = { dur = 0.36, keys = {
	{ 0.07, CR({ W = { 2, -20, 9 }, R = { 0, -8, 0 }, N = { -4, 14, 0 }, RS = { 30, 10, 20 }, RE = { 50 }, LS = { 0, 20, -30 }, LE = { 40 } }, 0.4), "x" },
	{ 0.36, {}, "io" },
} }
Clips.HitB = { dur = 0.4, keys = { -- struck from behind: the back arches and a foot goes out
	{ 0.08, LL({ W = { 14, -6, 0 }, R = { 5, 0, 0, 0, 0 }, N = { 12, 0, 0 }, RS = { -30, -20, 34 }, RE = { 50 }, LS = { -30, 20, -34 }, LE = { 50 } }, 0.7), "x" },
	{ 0.4, {}, "io" },
} }
----------------------------------------------------------------- how the great ones arrive
Clips.EnterKneel = { dur = 3.3, free = true, keys = { -- under a fallen star: down on one knee, then up, slowly, all the way
	{ 0.01, CR({ W = { -40, 0, 0 }, R = { -8, 0, 0, 0, -1.5 }, N = { -34, 0, 0 }, RS = { 46, 10, 0 }, RE = { 30 }, RW = { -80 }, LS = { 20, 0, -20 }, LE = { 20 } }, 1.1), "l" },
	{ 1.1, CR({ W = { -36, 0, 0 }, R = { -8, 0, 0, 0, -1.45 }, N = { -30, 0, 0 }, RS = { 46, 10, 0 }, RE = { 26 }, RW = { -80 }, LS = { 20, 0, -20 }, LE = { 24 } }, 1.1), "io" },
	{ 1.45, CR({ W = { -30, 0, 0 }, R = { -6, 0, 0, 0, -1.4 }, N = { 20, 0, 0 }, RS = { 46, 10, 0 }, RE = { 26 }, RW = { -80 }, LS = { 20, 0, -20 }, LE = { 24 } }, 1.05), "x" },
	{ 2.3, LL({ W = { 4, 0, 0 }, R = { 0, 0, 0, 0, 0 }, N = { 4, 0, 0 }, RS = { 20, -40, 30 }, RE = { 12 }, RW = { -50 }, LS = { 0, 20, -26 }, LE = { 16 } }, 0.3), "io" },
	{ 2.9, LL({ W = { 10, -10, 0 }, R = { 0, 0, 0, 0, 0 }, N = { 2, 8, 0 }, RS = { 24, -60, 44 }, RE = { 6 }, RW = { -50 }, LS = { 0, 20, -30 }, LE = { 16 } }, 0.35), "o" },
	{ 3.3, {}, "io" },
} }
Clips.EnterClimb = { dur = 3.3, free = true, keys = { -- hauled up out of the ground, one arm at a time
	{ 0.01, { W = { -10, 0, 0 }, R = { 0, 0, 0, 0, -7.4 }, N = { -20, 0, 0 }, RS = { 150, 0, 10 }, RE = { 20 }, LS = { 120, 0, -10 }, LE = { 60 } }, "l" },
	{ 0.6, { W = { -26, -14, 0 }, R = { -8, 0, 4, 0, -4.8 }, N = { -10, 0, 0 }, RS = { 96, -10, 20 }, RE = { 10 }, LS = { 150, 0, -10 }, LE = { 30 } }, "o" },
	{ 0.85, { W = { -26, -14, 0 }, R = { -8, 0, 4, 0, -4.9 }, N = { -10, 0, 0 }, RS = { 90, -10, 20 }, RE = { 10 }, LS = { 150, 0, -10 }, LE = { 30 } }, "io" },
	{ 1.4, CR({ W = { -40, 16, 0 }, R = { -14, 0, -4, 0, -2.4 }, N = { 10, 0, 0 }, RS = { 60, -10, 20 }, RE = { 30 }, LS = { 70, 10, -20 }, LE = { 30 } }, 0.8), "o" },
	{ 1.9, CR({ W = { -34, 0, 0 }, R = { -8, 0, 0, 0, -1.2 }, N = { 6, 0, 0 }, RS = { 30, -20, 20 }, RE = { 50 }, LS = { 30, 20, -20 }, LE = { 50 } }, 1), "io" },
	{ 2.4, LL({ W = { 30, 0, 0 }, R = { 8, 0, 0, 0, 0 }, N = { 26, 0, 0 }, RS = { 10, -50, 74 }, RE = { 30 }, LS = { 10, 50, -74 }, LE = { 30 } }, 0.7), "x" },
	{ 2.9, LL({ W = { 34, 0, 0 }, R = { 8, 0, 0, 0, 0 }, N = { 30, 0, 0 }, RS = { 14, -54, 80 }, RE = { 26 }, LS = { 14, 54, -80 }, LE = { 26 } }, 0.75), "io" },
	{ 3.3, {}, "io" },
} }
Clips.EnterFloat = { dur = 3.3, free = true, keys = { -- let down out of the dark, arms open, feet together
	{ 0.01, { W = { 16, 0, 0 }, R = { 6, 0, 0, 0, 8 }, N = { 20, 0, 0 }, RS = { 20, -30, 80 }, RE = { 16 }, LS = { 20, 30, -80 }, LE = { 16 }, RH = { -6 }, RK = { -14 }, LH = { -2 }, LK = { -8 } }, "l" },
	{ 1.9, { W = { 8, 0, 0 }, R = { 2, 0, 0, 0, 0.5 }, N = { 8, 0, 0 }, RS = { 20, -30, 66 }, RE = { 20 }, LS = { 20, 30, -66 }, LE = { 20 }, RH = { -4 }, RK = { -8 }, LH = { 0 }, LK = { -4 } }, "o" },
	{ 2.3, LL({ W = { -10, 0, 0 }, R = { -2, 0, 0, 0, -0.1 }, N = { -14, 0, 0 }, RS = { 40, 10, 10 }, RE = { 60 }, LS = { 40, -10, -10 }, LE = { 60 } }, 0.25), "io" },
	{ 2.8, LL({ W = { -14, 0, 0 }, R = { -2, 0, 0, 0, -0.1 }, N = { -22, 0, 0 }, RS = { 44, 14, 6 }, RE = { 74 }, LS = { 44, -14, -6 }, LE = { 74 } }, 0.25), "io" },
	{ 3.3, {}, "io" },
} }
Clips.EnterGale = { dur = 3.3, free = true, keys = { -- the wind sets her down turning
	{ 0.01, { W = { 6, 0, 0 }, R = { 0, 0, 0, 0, 6 }, N = { 6, 0, 0 }, RS = { 60, -40, 60 }, RE = { 10 }, LS = { 40, 40, -70 }, LE = { 20 }, RH = { 10 }, RK = { -30 }, LH = { -6 }, LK = { -10 } }, "l" },
	{ 1.5, { W = { 0, 0, 0 }, R = { 0, 900, 0, 0, 0.6 }, N = { 0, 0, 0 }, RS = { 60, -40, 60 }, RE = { 10 }, LS = { 40, 40, -70 }, LE = { 20 }, RH = { 10 }, RK = { -30 }, LH = { -6 }, LK = { -10 } }, "o" },
	{ 1.9, LL({ W = { -20, -30, 0 }, R = { -6, 1080, 0, 0, -0.5 }, N = { 10, 30, 0 }, RS = { 60, -60, 30 }, RE = { 20 }, LS = { 70, 20, 0 }, LE = { 30 } }, 0.8), "x" },
	{ 2.7, LL({ W = { -16, -34, 0 }, R = { -6, 1080, 0, 0, -0.4 }, N = { 10, 34, 0 }, RS = { 60, -64, 30 }, RE = { 20 }, LS = { 74, 20, 0 }, LE = { 26 } }, 0.8), "io" },
	{ 3.3, { R = { 0, 1080, 0 } }, "io" },
} }
Clips.EnterBloom = { dur = 3.3, free = true, keys = { -- closed like a bud, then open
	{ 0.01, CR({ W = { -54, 0, 0 }, R = { -10, 0, 0, 0, -1.6 }, N = { -40, 0, 0 }, RS = { 70, 30, 0 }, RE = { 110 }, LS = { 70, -30, 0 }, LE = { 110 } }, 1.2), "l" },
	{ 0.9, CR({ W = { -56, 0, 0 }, R = { -10, 0, 0, 0, -1.6 }, N = { -42, 0, 0 }, RS = { 70, 30, 0 }, RE = { 114 }, LS = { 70, -30, 0 }, LE = { 114 } }, 1.2), "io" },
	{ 1.9, LL({ W = { 18, 0, 0 }, R = { 4, 0, 0, 0, 0 }, N = { 20, 0, 0 }, RS = { 60, -50, 70 }, RE = { 20 }, LS = { 60, 50, -70 }, LE = { 20 } }, 0.35), "io" },
	{ 2.7, LL({ W = { 20, 0, 0 }, R = { 4, 0, 0, 0, 0 }, N = { 14, 0, 0 }, RS = { 40, -56, 84 }, RE = { 8 }, LS = { 40, 56, -84 }, LE = { 8 } }, 0.4), "io" },
	{ 3.3, {}, "io" },
} }
-- a great one has thrown everything it had: the weapon sinks, the shoulders heave, twice. This is the time to hit it
Clips.Rally = { dur = 1.0, keys = { -- one of a camp has seen you: the weapon goes up, and it calls the others
	{ 0.18, LL({ W = { -24, -10, 0 }, R = { -4, 0, 0 }, N = { -10, 6, 0 }, RS = { 30, -20, 14 }, RE = { 60 }, RW = { -40 }, LS = { 30, 10, -16 }, LE = { 60 } }, 0.5), "o" },
	{ 0.4, LL({ W = { 22, 8, 0 }, R = { 6, 0, 0, 0, 0.1 }, N = { 26, -6, 0 }, RS = { 176, -10, 16 }, RE = { 4 }, RW = { -78 }, LS = { 20, 40, -50 }, LE = { 30 } }, 0.35), "x" },
	{ 0.74, LL({ W = { 26, 8, 0 }, R = { 6, 0, 0, 0, 0.1 }, N = { 30, -6, 0 }, RS = { 182, -10, 16 }, RE = { 0 }, RW = { -78 }, LS = { 20, 44, -56 }, LE = { 26 } }, 0.35), "io" },
	{ 1.0, {}, "io" },
} }
Clips.Spent = { dur = 1.2, keys = {
	{ 0.2, LL({ W = { -34, 6, 0 }, R = { -8, 0, 0 }, N = { -18, -4, 0 }, RS = { 34, -8, 14 }, RE = { 6 }, RW = { -30 }, LS = { 40, 10, -12 }, LE = { 16 } }, 0.8), "io" },
	{ 0.44, LL({ W = { -20, 6, 0 }, R = { -6, 0, 0 }, N = { -4, -4, 0 }, RS = { 22, -8, 26 }, RE = { 14 }, RW = { -30 }, LS = { 26, 10, -26 }, LE = { 26 } }, 0.72), "io" },
	{ 0.7, LL({ W = { -36, 6, 0 }, R = { -8, 0, 0 }, N = { -22, -4, 0 }, RS = { 36, -8, 12 }, RE = { 6 }, RW = { -30 }, LS = { 42, 10, -10 }, LE = { 16 } }, 0.84), "io" },
	{ 0.96, LL({ W = { -18, 6, 0 }, R = { -5, 0, 0 }, N = { 0, -4, 0 }, RS = { 20, -8, 26 }, RE = { 16 }, RW = { -34 }, LS = { 24, 10, -26 }, LE = { 28 } }, 0.7), "io" },
	{ 1.2, {}, "io" },
} }
Clips.Stagger = { dur = 2.2, keys = {
	{ 0.14, LL({ W = { 34, 10, 0 }, R = { 14, 0, 0 }, N = { -30, 0, 0 }, RS = { -20, -30, 50 }, RE = { 20 }, LS = { -20, 30, -50 }, LE = { 20 } }, 0.7), "x" },
	{ 0.6, legs({ W = { -40, 0, 0 }, R = { -10, 0, 0 }, N = { -20, 0, 0 }, RS = { 40, 0, 10 }, RE = { 10 }, LS = { 40, 0, -10 }, LE = { 10 } }, 6, -98, 80, -86), "io" },
	{ 1.7, legs({ W = { -46, 0, 4 }, R = { -10, 0, 0 }, N = { -26, 0, 0 }, RS = { 44, 0, 10 }, RE = { 10 }, LS = { 44, 0, -10 }, LE = { 10 } }, 6, -98, 80, -86), "io" },
	{ 2.2, {}, "io" },
} }
Clips.Knockdown = { dur = 1.5, free = true, keys = {
	{ 0.2, { W = { 20, 0, 0 }, R = { 50, 0, 0, 0, 0.3 }, RS = { 60, -30, 40 }, LS = { 60, 30, -40 }, RH = { 40 }, RK = { -40 }, LH = { 30 }, LK = { -20 }, N = { 20, 0, 0 } }, "o" },
	{ 0.42, { W = { 4, 0, 0 }, R = { 88, 0, 0, 0, -2.6 }, RS = { 20, 0, 70 }, LS = { 20, 0, -70 }, RH = { 20 }, RK = { -40 }, LH = { 10 }, LK = { -10 }, N = { 0, 0, 0 } }, "i" },
	{ 0.9, { W = { 0, 0, 0 }, R = { 88, 0, 0, 0, -2.65 }, RS = { 16, 0, 74 }, LS = { 16, 0, -74 }, RH = { 6 }, RK = { -10 }, LH = { 4 }, LK = { -6 }, N = { 0, 0, 0 } }, "o" },
	{ 1.2, CR({ W = { -30, 0, 0 }, R = { 10, 0, 0, 0, -1.2 }, RS = { -20, 0, 30 }, RE = { 30 }, LS = { 40, 0, 0 }, LE = { 30 } }, 1.1), "io" },
	{ 1.5, {}, "io" },
} }
Clips.Death = { dur = 1.3, free = true, hold = true, keys = {
	{ 0.35, legs({ W = { -20, 0, 0 }, R = { -6, 0, 0, 0, -1.35 }, N = { -30, 0, 0 }, RS = { 20, 0, 20 }, RE = { 20 }, LS = { 20, 0, -20 }, LE = { 20 } }, 6, -100, 10, -104), "i" },
	{ 0.7, legs({ W = { 16, 0, 0 }, R = { 6, 0, 4, 0, -1.4 }, N = { -40, 0, 10 }, RS = { 4, 0, 24 }, RE = { 10 }, LS = { 4, 0, -24 }, LE = { 10 } }, 2, -98, 6, -100), "io" },
	{ 1.12, { W = { -8, 14, 0 }, R = { -86, 6, 8, 0, -2.55 }, N = { -10, 50, 0 }, RS = { 130, 0, 40 }, RE = { 30 }, LS = { 30, 0, -40 }, LE = { 30 }, RH = { 6 }, RK = { -12 }, LH = { -2 }, LK = { -30 } }, "i" },
	{ 1.3, { W = { -4, 14, 0 }, R = { -88, 6, 8, 0, -2.65 }, N = { -10, 54, 0 }, RS = { 134, 0, 46 }, RE = { 30 }, LS = { 26, 0, -46 }, LE = { 30 }, RH = { 4 }, RK = { -8 }, LH = { -2 }, LK = { -26 } }, "o" },
} }
Clips.Downed = { dur = 1.0, free = true, hold = true, keys = {
	{ 0.4, legs({ W = { -20, 0, 0 }, R = { -10, 0, 0, 0, -1.4 }, N = { -30, 0, 0 }, RS = { 40, 0, 10 }, RE = { 10 }, LS = { 40, 0, -10 }, LE = { 10 } }, 6, -100, 10, -104), "i" },
	{ 1.0, legs({ W = { -34, 0, 0 }, R = { -30, 0, 0, 0, -1.55 }, N = { -20, 0, 0 }, RS = { 86, 0, 8 }, RE = { 8 }, RW = { 60 }, LS = { 86, 0, -8 }, LE = { 8 }, LW = { 60 } }, 44, -110, 40, -108), "io" },
} }

----------------------------------------------------------------- enemy / boss specials
Clips.Claw1 = { dur = 0.95, wind = 0.36, hits = { 0.48 }, step = { { 0.36, 0.54, 22 } }, keys = {
	{ 0.36, RL({ W = { 10, -50, 0 }, R = { 0, -16, 0 }, RS = { 130, -60, 0 }, RE = { 70 }, LS = { 50, 0, 0 }, LE = { 40 }, N = { -10, 40, 0 } }, 0.5), "o" },
	{ 0.5, LL({ W = { -36, 40, 0 }, R = { -14, 10, 0 }, RS = { 60, 40, 0 }, RE = { 10 }, LS = { -20, 0, -20 }, LE = { 20 }, N = { 20, -20, 0 } }, 1.2), "x" },
	{ 0.68, LL({ W = { -38, 46, 0 }, R = { -14, 12, 0 }, RS = { 46, 50, 0 }, RE = { 16 }, LS = { -20, 0, -20 }, LE = { 20 }, N = { 20, -20, 0 } }, 1.2), "o" },
	{ 0.95, {}, "io" },
} }
Clips.Claw2 = { dur = 1.15, wind = 0.5, hits = { 0.64 }, step = { { 0.48, 0.68, 34 } }, keys = {
	{ 0.5, CR({ W = { -20, 0, 0 }, R = { 6, 0, 0 }, RS = { -30, -20, 40 }, RE = { 50 }, LS = { -30, 20, -40 }, LE = { 50 }, N = { 20, 0, 0 } }, 0.8), "o" },
	{ 0.66, LL({ W = { -40, 0, 0 }, R = { -24, 0, 0 }, RS = { 110, 16, 0 }, RE = { 10 }, LS = { 110, -16, 0 }, LE = { 10 }, N = { 40, 0, 0 } }, 1.3), "x" },
	{ 0.84, LL({ W = { -46, 0, 0 }, R = { -24, 0, 0 }, RS = { 80, 24, 0 }, RE = { 20 }, LS = { 80, -24, 0 }, LE = { 20 }, N = { 40, 0, 0 } }, 1.3), "o" },
	{ 1.15, {}, "io" },
} }
whip(Clips.Claw1, { meet = 0.6, go = 3, wind = { W = { 10, -52, 0 }, R = { 0, -26, 0 }, RS = { 130, -66, 0 }, RE = { 44 } } })
Clips.Roar = { dur = 2.4, hits = { 0.8 }, keys = {
	{ 0.5, CR({ W = { -44, 0, 0 }, R = { -8, 0, 0 }, N = { -10, 0, 0 }, RS = { 50, 20, 0 }, RE = { 90 }, LS = { 50, -20, 0 }, LE = { 90 } }, 0.7), "io" },
	{ 0.8, LL({ W = { 30, 0, 0 }, R = { 10, 0, 0 }, N = { 26, 0, 0 }, RS = { 10, -50, 74 }, RE = { 30 }, LS = { 10, 50, -74 }, LE = { 30 } }, 0.8), "x" },
	{ 1.8, LL({ W = { 34, 0, 0 }, R = { 10, 0, 0 }, N = { 30, 0, 0 }, RS = { 14, -54, 80 }, RE = { 26 }, LS = { 14, 54, -80 }, LE = { 26 } }, 0.85), "io" },
	{ 2.4, {}, "io" },
} }
Clips.Plant = { bury = true, dur = 1.6, wind = 0.6, hits = { 0.76 }, keys = {
	{ 0.6, LL({ W = { 20, 0, 0 }, RS = { 150, 6, 0 }, RE = { 60 }, RW = { -110 }, LS = { 150, -6, 0 }, LE = { 60 }, N = { -10, 0, 0 } }, 0.3), "o" },
	{ 0.78, CR({ W = { -36, 0, 0 }, R = { -10, 0, 0 }, RS = { 60, 10, 0 }, RE = { 30 }, RW = { -150 }, LS = { 60, -10, 0 }, LE = { 30 }, N = { 20, 0, 0 } }, 0.85), "x" },
	{ 1.2, CR({ W = { -36, 0, 0 }, R = { -10, 0, 0 }, RS = { 60, 10, 0 }, RE = { 32 }, RW = { -150 }, LS = { 60, -10, 0 }, LE = { 32 }, N = { 20, 0, 0 } }, 0.85), "o" },
	{ 1.6, {}, "io" },
} }

----------------------------------------------------------------- the long sleep: lying down, waking, gliding in, landing
local LIE = { W = { 0, 0, 0 }, R = { 88, 0, 0, 0, -2.6 }, N = { -6, 0, 0 }, RS = { 34, 0, -16 }, RE = { 96 }, LS = { 34, 0, 16 }, LE = { 96 }, RH = { 2, 0, 3 }, RK = { -4 }, LH = { 2, 0, -3 }, LK = { -4 } }
Clips.Asleep = { dur = 0.1, free = true, hold = true, keys = { { 0, LIE }, { 0.1, LIE } } }
local BED = { W = { 0, 0, 0 }, R = { 88, 0, 0, 0, -2.6 }, N = { -6, 0, 0 }, RS = { 0, 0, 5 }, RE = { 2 }, LS = { 0, 0, -5 }, LE = { 2 }, RH = { 2, 0, 3 }, RK = { -4 }, LH = { 2, 0, -3 }, LK = { -4 } }
Clips.Abed = { dur = 0.1, free = true, hold = true, keys = { { 0, BED }, { 0.1, BED } } }
Clips.LieDown = { dur = 1.5, free = true, hold = true, keys = {
	{ 0.6, CR({ W = { -20, 0, 0 }, R = { 14, 0, 0, 0, -1.3 }, N = { -24, 0, 0 }, RS = { -30, 0, 24 }, RE = { 20 }, LS = { -30, 0, -24 }, LE = { 20 } }, 1.15), "io" },
	{ 1.5, LIE, "io" },
} }
Clips.Wake = { dur = 2.7, free = true, keys = {
	{ 0, LIE }, { 0.7, LIE },
	{ 1.4, { W = { -36, 0, 0 }, R = { 34, 0, 0, 0, -2.3 }, N = { -8, 14, 0 }, RS = { -40, 0, 30 }, RE = { 16 }, LS = { 30, 0, -10 }, LE = { 50 }, RH = { 50, 0, 6 }, RK = { -30 }, LH = { 70, 0, -6 }, LK = { -84 } }, "io" },
	{ 2.1, CR({ W = { -30, 0, 0 }, R = { -8, 0, 0, 0, -1.2 }, N = { 24, 0, 0 }, RS = { 20, 0, 14 }, RE = { 30 }, LS = { 40, 0, -8 }, LE = { 60 } }, 1), "io" },
	{ 2.7, {}, "io" },
} }
Clips.Glide = { dur = 0.45, free = true, hold = true, keys = {
	{ 0.45, { W = { 12, 0, 0 }, R = { -64, 0, 0 }, N = { 44, 0, 0 }, RS = { -14, 0, 74 }, RE = { 14 }, LS = { -14, 0, -74 }, LE = { 14 }, RH = { -8, 0, 7 }, RK = { -16 }, LH = { -14, 0, -7 }, LK = { -26 } }, "o" },
} }
Clips.ClimbR = { dur = 0.4, hold = true, free = true, keys = {
	{ 0.2, { W = { 4, 0, 7 }, R = { -6, 0, 0 }, N = { 22, 0, 0 }, RS = { 168, 0, 8 }, RE = { 12 }, LS = { 74, 0, -12 }, LE = { 74 }, RH = { 14, 0, 8 }, RK = { -26 }, LH = { 84, 0, -12 }, LK = { -104 } }, "o" },
	{ 0.4, { W = { 4, 0, 5 }, R = { -6, 0, 0 }, N = { 22, 0, 0 }, RS = { 156, 0, 8 }, RE = { 22 }, LS = { 84, 0, -12 }, LE = { 70 }, RH = { 20, 0, 8 }, RK = { -34 }, LH = { 76, 0, -12 }, LK = { -96 } }, "io" },
} }
Clips.ClimbL = { dur = 0.4, hold = true, free = true, keys = {
	{ 0.2, { W = { 4, 0, -7 }, R = { -6, 0, 0 }, N = { 22, 0, 0 }, LS = { 168, 0, -8 }, LE = { 12 }, RS = { 74, 0, 12 }, RE = { 74 }, LH = { 14, 0, -8 }, LK = { -26 }, RH = { 84, 0, 12 }, RK = { -104 } }, "o" },
	{ 0.4, { W = { 4, 0, -5 }, R = { -6, 0, 0 }, N = { 22, 0, 0 }, LS = { 156, 0, -8 }, LE = { 22 }, RS = { 84, 0, 12 }, RE = { 70 }, LH = { 20, 0, -8 }, LK = { -34 }, RH = { 76, 0, 12 }, RK = { -96 } }, "io" },
} }
Clips.WallLeap = { dur = 0.5, free = true, keys = {
	{ 0.08, CR({ W = { -18, 0, 0 }, R = { -4, 0, 0 }, RS = { 70, 0, 14 }, RE = { 70 }, LS = { 70, 0, -14 }, LE = { 70 }, N = { 26, 0, 0 } }, 1), "o" },
	{ 0.24, { W = { 14, 0, 0 }, R = { -4, 0, 0 }, RS = { 176, 0, 10 }, RE = { 4 }, LS = { 176, 0, -10 }, LE = { 4 }, N = { 30, 0, 0 }, RH = { -22, 0, 6 }, RK = { -20 }, LH = { -8, 0, -6 }, LK = { -40 } }, "o" },
	{ 0.5, {}, "io" },
} }
-- fingers on the lip, a dead hang, the pull, a knee over
Clips.Mantle = { dur = 0.72, free = true, keys = {
	{ 0.07, { W = { 10, 0, 0 }, R = { 6, 0, 0 }, N = { 26, 0, 0 }, RS = { 172, 0, 10 }, RE = { 6 }, LS = { 172, 0, -10 }, LE = { 6 }, RH = { 26, 0, 6 }, RK = { -30 }, LH = { 40, 0, -6 }, LK = { -58 } }, "o" },
	{ 0.17, { W = { 6, 0, 0 }, R = { -8, 0, 0 }, N = { 30, 0, 0 }, RS = { 166, 0, 12 }, RE = { 18 }, LS = { 166, 0, -12 }, LE = { 18 }, RH = { -8, 0, 6 }, RK = { -14 }, LH = { 10, 0, -6 }, LK = { -34 } }, "io" },
	{ 0.38, { W = { -26, 0, 0 }, R = { -18, 0, 0 }, N = { 30, 0, 0 }, RS = { 52, 0, 26 }, RE = { 84 }, LS = { 52, 0, -26 }, LE = { 84 }, RH = { 96, 0, 10 }, RK = { -112 }, LH = { 6, 0, -6 }, LK = { -28 } }, "io" },
	{ 0.54, { W = { -34, 8, 0 }, R = { -24, 0, 0 }, N = { 34, 0, 0 }, RS = { -6, 0, 24 }, RE = { 14 }, LS = { 34, 0, -26 }, LE = { 40 }, RH = { 88, 0, 8 }, RK = { -84 }, LH = { -16, 0, -6 }, LK = { -52 } }, "io" },
	{ 0.72, {}, "io" },
} }
Clips.Vault = { dur = 0.55, free = true, keys = {
	{ 0.12, CR({ W = { -30, 0, 0 }, R = { -12, 0, 0 }, RS = { 96, 0, 10 }, RE = { 30 }, LS = { 96, 0, -10 }, LE = { 30 }, N = { 12, 0, 0 } }, 0.9), "o" },
	{ 0.32, CR({ W = { -42, 10, 0 }, R = { -26, 0, 0 }, RS = { 10, 0, 16 }, RE = { 8 }, LS = { 60, 0, -20 }, LE = { 30 }, N = { 26, 0, 0 } }, 1.15), "io" },
	{ 0.55, {}, "io" },
} }
Clips.Touchdown = { dur = 1.05, keys = {
	{ 0.1, CR({ W = { -34, 0, 0 }, R = { -10, 0, 0 }, N = { 6, 0, 0 }, RS = { -30, 0, 50 }, RE = { 20 }, LS = { 56, 0, 0 }, LE = { 6 } }, 1.1), "x" },
	{ 0.5, CR({ W = { -36, 0, 0 }, R = { -10, 0, 0 }, N = { 26, 0, 0 }, RS = { -34, 0, 54 }, RE = { 20 }, LS = { 58, 0, 0 }, LE = { 6 } }, 1.12), "io" },
	{ 1.05, {}, "io" },
} }

----------------------------------------------------------------- how the great ones wind up
-- a foe takes its anticipation pose from here instead: far bigger than a player's, and each with an outline of its own,
-- so what is coming can be read from across the field. Low and wide is a sweep, tall is a blow from above, narrow and
-- pointed is a thrust, folded to the ground is a leap, back turned is a wave.
local BIG: { [string]: Pose } = {
	Great1 = RL({ W = { 6, -32, 4 }, R = { 4, -14, 0, 0, -0.35 }, RS = { 100, -44, 0 }, RE = { 4 }, RW = { -86 }, LS = { 74, -22, 0 }, LE = { 66 }, N = { 4, 42, 0 } }, 1.25),
	Great2 = LL({ W = { -4, 62, 0 }, R = { 0, 34, 0, 0, -0.3 }, RS = { 92, 34, 0 }, RE = { 84 }, RW = { -70 }, LS = { 30, 70, -34 }, LE = { 30 }, N = { 4, -78, 0 } }, 1.2),
	Great3 = LL({ W = { 18, -4, 0 }, R = { 8, 0, 0, 0, 0.15 }, RS = { 184, -6, 10 }, RE = { 4 }, RW = { -58 }, LS = { 182, 6, -10 }, LE = { 6 }, N = { -18, 0, 0 } }, 0.22),
	LeapSlam = CR({ W = { -48, 10, 0 }, R = { -22, 0, 0, 0, -1.6 }, RS = { -6, -44, 30 }, RE = { 0 }, RW = { -84 }, LS = { -40, 40, -40 }, LE = { 0 }, N = { 54, -8, 0 } }, 1.45),
	DashSlash = RL({ W = { -14, -30, -22 }, R = { -20, -30, -14, 0, -0.55 }, RS = { 10, -50, 40 }, RE = { 0 }, RW = { -88 }, LS = { 92, 28, 0 }, LE = { 6 }, N = { 22, 56, 14 } }, 1.35),
	SwordH = CR({ W = { -8, -66, 0 }, R = { -4, -98, 0, 0, -0.4 }, RS = { 84, -66, 0 }, RE = { 20 }, RW = { -70 }, LS = { 60, 50, 0 }, LE = { 70 }, N = { 6, 88, 0 } }, 0.62),
	Plant = { W = { 12, 0, 0 }, R = { 4, 0, 0, 0, 0.1 }, RS = { 168, 10, 0 }, RE = { 40 }, RW = { 62 }, LS = { 168, -10, 0 }, LE = { 46 }, RH = { 94, 0, 44 }, RK = { -80 }, LH = { -4, 0, -10 }, LK = { -4 }, N = { -18, 0, 0 } },
	CastBig = LL({ W = { 24, 0, 0 }, R = { 8, 0, 0, 0, 0.1 }, RS = { 96, -84, 0 }, RE = { 14 }, RW = { -10 }, LS = { 96, 84, 0 }, LE = { 14 }, N = { -34, 0, 0 } }, 0.18),
	Cast2 = RL({ W = { 2, -46, 0 }, R = { 0, -18, 0 }, RS = { -30, -30, 38 }, RE = { 40 }, RW = { -30 }, LS = { 96, 10, 0 }, LE = { 0 }, LW = { 60 }, N = { 0, 62, 0 } }, 0.9),
	Cast1 = RL({ W = { 14, -56, 0 }, R = { 4, -20, 0 }, RS = { 168, -50, 10 }, RE = { 40 }, RW = { -30 }, LS = { 88, 20, 0 }, LE = { 6 }, N = { -6, 66, 0 } }, 0.9),
	Spear1 = RL({ W = { -4, -72, 0 }, R = { -6, -26, 0, 0, -0.45 }, RS = { -24, -8, 22 }, RE = { 98 }, RW = { -96 }, LS = { 94, 40, 0 }, LE = { 2 }, N = { 4, 92, 0 } }, 1.35),
	Sword1 = RL({ W = { 8, -34, 0 }, R = { 2, -14, 0, 0, -0.3 }, RS = { 100, -44, 0 }, RE = { 4 }, RW = { -84 }, LS = { 64, 20, 0 }, LE = { 60 }, N = { 0, 56, 0 } }, 1.1),
	Sword2 = LL({ W = { -4, 60, 0 }, R = { 0, 28, 0, 0, -0.25 }, RS = { 90, 34, 0 }, RE = { 88 }, RW = { -66 }, LS = { 10, 40, -36 }, LE = { 30 }, N = { 2, -74, 0 } }, 1.1),
	Sword3 = LL({ W = { 18, -14, 0 }, R = { 8, -6, 0, 0, 0.1 }, RS = { 184, -8, 6 }, RE = { 4 }, RW = { -58 }, LS = { 98, 12, 0 }, LE = { 6 }, N = { -14, 18, 0 } }, 0.3),
	Claw1 = CR({ W = { 12, -62, 0 }, R = { 4, -20, 0, 0, -0.3 }, RS = { 158, -54, 24 }, RE = { 44 }, RW = { -30 }, LS = { 66, 10, 0 }, LE = { 20 }, N = { 0, 72, 0 } }, 0.55),
	Claw2 = LL({ W = { 28, 0, 0 }, R = { 10, 0, 0, 0, 0.1 }, RS = { 172, -34, 24 }, RE = { 34 }, RW = { 0 }, LS = { 172, 34, -24 }, LE = { 34 }, N = { -24, 0, 0 } }, 0.35),
}
for name, pose in BIG do
	local clip = Clips[name]
	clip.big = pose
	clip.bigLead = if clip.lead then first(pose, clip.lead, clip.hands) else nil
end

-- every great attack is wound up in a pose of its own, the same one whoever throws it, so a still picture is enough to know what
-- is coming. They are drawn for somebody standing in front: arms, weapon and legs go out sideways or up, where they can be seen
local function vary(name: string, from: Clip, wind: Pose, hold: number?)
	local keys: { Key }, tw: number = {}, from.wind or hold or 0.5
	local i = 1
	for n, k in from.keys do
		keys[n] = k
		if math.abs(k[1] - tw) < math.abs(from.keys[i][1] - tw) then
			i = n
		end
	end
	keys[i] = { tw, wind, "io" }
	local clip = table.clone(from)
	clip.keys, clip.wind, clip.big, clip.bigLead = keys, tw, nil, nil
	Clips[name] = clip
end
-- a line of blows through the ground: one knee down, one hand on the earth, the weapon straight up
vary("Rift", Clips.Plant, { W = { -30, 0, 34 }, R = { -4, 0, 6, 0, -0.2 }, RS = { 204, 0, -8 }, RE = { 0 }, RW = { -86 }, LS = { 50, 30, -10 }, LE = { 4 }, RH = { 6, 0, 14 }, RK = { -96 }, LH = { 86, 0, -34 }, LK = { -92 }, N = { 26, 0, -20 } })
-- up out of sight: feet together, chin up, both arms down and away like folded wings
vary("Ascend", Clips.LeapSlam, { W = { 16, 0, 0 }, R = { 4, 0, 0, 0, 0.2 }, RS = { 42, -88, 0 }, RE = { 0 }, RW = { -88 }, LS = { 42, 88, 0 }, LE = { 0 }, RH = { 2, 0, -2 }, RK = { -4 }, LH = { 2, 0, 2 }, LK = { -4 }, N = { 40, 0, 0 } })
-- walls of water: the arms thrown up and apart
vary("Part", Clips.CastBig, { W = { 10, 0, 0 }, R = { 4, 0, 0 }, RS = { 146, -84, 0 }, RE = { 0 }, RW = { -88 }, LS = { 146, 84, 0 }, LE = { 0 }, RH = { 4, 0, 16 }, RK = { -8 }, LH = { 4, 0, -16 }, LK = { -8 }, N = { 14, 0, 0 } })
-- out on every side at once: shut like a bud, thin as a post
vary("Nova", Clips.Cast2, { W = { 4, 0, 0 }, R = { 0, 0, 0, 0, 0.1 }, RS = { 96, 30, 0 }, RE = { 112 }, RW = { -72 }, LS = { 92, -30, 0 }, LE = { 124 }, RH = { 40, 0, -4 }, RK = { -74 }, LH = { -2, 0, 3 }, LK = { -4 }, N = { -22, 0, 0 } })
vary("Bloom", Clips.SwordH, { W = { 4, 0, 0 }, R = { 0, -30, 0, 0, 0.1 }, RS = { 96, 30, 0 }, RE = { 112 }, RW = { -72 }, LS = { 92, -30, 0 }, LE = { 124 }, RH = { 40, 0, -4 }, RK = { -74 }, LH = { -2, 0, 3 }, LK = { -4 }, N = { -22, 26, 0 } })
-- others are called: down on both knees, hands open at the sides
vary("Call", Clips.Roar, { W = { -10, 0, 0 }, R = { -4, 0, 0, 0, -1.2 }, RS = { 50, -80, 0 }, RE = { 24 }, RW = { -70 }, LS = { 50, 80, 0 }, LE = { 24 }, RH = { 8, 0, 16 }, RK = { -104 }, LH = { 8, 0, -16 }, LK = { -104 }, N = { 34, 0, 0 } })
-- the sea is lifted: elbows out, forearms and weapon up
vary("Drown", Clips.Roar, { W = { 12, 0, 0 }, R = { 4, 0, 0 }, RS = { 92, -88, 0 }, RE = { 92 }, RW = { -86 }, LS = { 92, 88, 0 }, LE = { 92 }, RH = { 2, 0, 10 }, RK = { -4 }, LH = { 2, 0, -10 }, LK = { -4 }, N = { 20, 0, 0 } })
-- the long fall of a great blade: side on, the weapon far behind the shoulder, the free hand pointing at the one it is meant for
do
	local wind = RL({ W = { 16, -58, 0 }, R = { 6, -26, 0, 0, -0.5 }, RS = { 116, -72, 0 }, RE = { 0 }, RW = { -84 }, LS = { 96, 62, 0 }, LE = { 2 }, N = { -6, 76, 0 } }, 1.15)
	vary("GreatFall", Clips.Great3, wind)
	Clips.GreatFall.keys[2] = { Clips.Great3.keys[2][1], first(wind, Clips.Great3.lead :: Pose, "both"), "l" }
end
-- hands that mean to catch: low, legs wide, both arms open
vary("Snatch", Clips.DashSlash, { W = { -40, 0, 26 }, R = { -10, 0, 8 }, RS = { 86, -72, 0 }, RE = { 44 }, RW = { 20 }, LS = { 104, 84, 0 }, LE = { 0 }, RH = { 50, 0, 44 }, RK = { -84 }, LH = { 50, 0, -44 }, LK = { -84 }, N = { 52, 0, 0 } })
-- chains: weapon stood in the ground, the whole body hung off the other arm
vary("Haul", Clips.Cast2, { W = { 0, 0, -30 }, R = { 0, 0, -10 }, RS = { 10, -20, 40 }, RE = { 0 }, RW = { -88 }, LS = { 104, 88, 0 }, LE = { 0 }, RH = { 6, 0, 26 }, RK = { -10 }, LH = { 30, 0, -20 }, LK = { -60 }, N = { 0, 0, 24 } })
-- a storm is let go: one arm to the sky, one along the horizon
vary("Gyre", Clips.CastBig, { W = { 6, 0, 16 }, R = { 2, 0, 6 }, RS = { 176, 0, -8 }, RE = { 0 }, RW = { -88 }, LS = { 88, 88, 0 }, LE = { 0 }, RH = { 4, 0, 6 }, RK = { -4 }, LH = { 62, 0, -10 }, LK = { -96 }, N = { 0, 0, -14 } })
-- thorns are sown: bent over sideways, weapon to the ground, the other hand high
vary("Sow", Clips.Plant, { W = { -12, 0, -38 }, R = { 0, 0, -10 }, RS = { 46, -74, 0 }, RE = { 0 }, RW = { -84 }, LS = { 150, 80, 0 }, LE = { 0 }, RH = { 44, 0, 24 }, RK = { -84 }, LH = { 2, 0, -30 }, LK = { -6 }, N = { 0, 0, 26 } })
-- out of nowhere, from above: the point over the shoulder
vary("Pierce", Clips.Spear1, { W = { 14, -40, 12 }, R = { 6, -20, 0 }, RS = { 150, -70, 0 }, RE = { 60 }, RW = { -100, 0 }, LS = { 100, 60, 0 }, LE = { 0 }, RH = { -20, 0, 10 }, RK = { -10 }, LH = { 74, 0, -10 }, LK = { -80 }, N = { -10, 56, 0 } })

-- a shield driven forward with the whole body behind it
Clips.Bash = { dur = 1.1, wind = 0.42, hits = { 0.54 }, step = { { 0.42, 0.58, 30 } }, keys = {
	{ 0.42, RL({ W = { -4, 46, 0 }, R = { -2, 22, 0, 0, -0.35 }, RS = { -20, 0, 30 }, RE = { 50 }, LS = { 30, 30, -20 }, LE = { 104 }, N = { 0, -60, 0 } }, 0.7), "io" },
	{ 0.54, LL({ W = { -22, -44, 0 }, R = { -12, -16, 0 }, RS = { -30, 0, 40 }, RE = { 40 }, LS = { 84, 16, 0 }, LE = { 20 }, N = { 14, 50, 0 } }, 1.2), "x" },
	{ 0.74, LL({ W = { -24, -48, 0 }, R = { -12, -18, 0 }, RS = { -30, 0, 40 }, RE = { 40 }, LS = { 80, 14, 0 }, LE = { 26 }, N = { 14, 54, 0 } }, 1.2), "o" },
	{ 1.1, {}, "io" },
} }
-- both long arms opened wide, held, and shut on whoever came too near
Clips.Clasp = { dur = 1.6, wind = 0.6, hits = { 0.76 }, keys = {
	{ 0.6, CR({ W = { 16, 0, 0 }, R = { 6, 0, 0 }, RS = { 70, -74, 0 }, RE = { 30 }, LS = { 70, 74, 0 }, LE = { 30 }, N = { -18, 0, 0 } }, 0.35), "o" },
	{ 0.78, LL({ W = { -24, 0, 0 }, R = { -8, 0, 0 }, RS = { 76, 40, 0 }, RE = { 74 }, LS = { 76, -40, 0 }, LE = { 74 }, N = { 24, 0, 0 } }, 0.7), "x" },
	{ 1.1, LL({ W = { -30, 0, 0 }, R = { -8, 0, 0 }, RS = { 70, 44, 0 }, RE = { 88 }, LS = { 70, -44, 0 }, LE = { 88 }, N = { 30, 0, 0 } }, 0.7), "o" },
	{ 1.6, {}, "io" },
} }
-- a long arm swept flat across everything in front
Clips.Reap = { dur = 1.3, wind = 0.5, hits = { 0.64 }, step = { { 0.5, 0.66, 14 } }, keys = {
	{ 0.5, RL({ W = { 4, -54, 0 }, R = { 0, -22, 0 }, RS = { 92, -66, 20 }, RE = { 26 }, LS = { 40, 0, -10 }, LE = { 96 }, N = { -4, 62, 0 } }, 0.5), "o" },
	{ 0.64, LL({ W = { -12, 6, 0 }, R = { -5, 6, 0 }, RS = { 96, 6, 0 }, RE = { 2 }, LS = { -10, 0, -30 }, LE = { 80 }, N = { 8, -6, 0 } }, 0.9), "x" },
	{ 0.76, LL({ W = { -16, 48, 0 }, R = { -6, 16, 0 }, RS = { 92, 52, 0 }, RE = { 10 }, LS = { -20, 0, -34 }, LE = { 70 }, N = { 10, -44, 0 } }, 1), "o" },
	{ 0.96, LL({ W = { -18, 54, 0 }, R = { -6, 18, 0 }, RS = { 84, 58, 0 }, RE = { 22 }, LS = { -20, 0, -34 }, LE = { 70 }, N = { 10, -48, 0 } }, 1), "o" },
	{ 1.3, {}, "io" },
} }
-- one arm thrown far out and raked down
Clips.Rake = { dur = 1.45, wind = 0.58, hits = { 0.72 }, step = { { 0.58, 0.73, 22 } }, keys = {
	{ 0.58, RL({ W = { 14, -36, 0 }, R = { 4, -12, 0 }, RS = { 176, -10, 10 }, RE = { 50 }, LS = { 30, 0, -24 }, LE = { 30 }, N = { -14, 30, 0 } }, 0.5), "o" },
	{ 0.74, LL({ W = { -38, 26, 0 }, R = { -12, 8, 0 }, RS = { 92, 8, 0 }, RE = { 4 }, LS = { -24, 0, -24 }, LE = { 20 }, N = { 24, -18, 0 } }, 1.1), "x" },
	{ 1.02, LL({ W = { -42, 30, 0 }, R = { -12, 10, 0 }, RS = { 74, 10, 0 }, RE = { 12 }, LS = { -24, 0, -24 }, LE = { 20 }, N = { 26, -18, 0 } }, 1.1), "o" },
	{ 1.45, {}, "io" },
} }
Clips.Pound = { dur = 1.7, wind = 0.66, hits = { 0.8 }, keys = {
	{ 0.66, LL({ W = { 22, 0, 0 }, R = { 8, 0, 0 }, RS = { 176, -12, 10 }, RE = { 26 }, LS = { 176, 12, -10 }, LE = { 26 }, N = { -12, 0, 0 } }, 0.3), "o" },
	{ 0.82, LL({ W = { -44, 0, 0 }, R = { -14, 0, 0 }, RS = { 78, 10, 0 }, RE = { 8 }, LS = { 78, -10, 0 }, LE = { 8 }, N = { 34, 0, 0 } }, 0.8), "x" },
	{ 1.2, LL({ W = { -48, 0, 0 }, R = { -14, 0, 0 }, RS = { 70, 12, 0 }, RE = { 14 }, LS = { 70, -12, 0 }, LE = { 14 }, N = { 36, 0, 0 } }, 0.8), "o" },
	{ 1.7, {}, "io" },
} }
Clips.Stomp = { dur = 1.6, wind = 0.64, hits = { 0.78 }, keys = {
	{ 0.64, legs({ W = { 12, 0, -6 }, R = { 8, 0, -9 }, RS = { -10, 0, 52 }, RE = { 40 }, LS = { 30, 0, -50 }, LE = { 40 }, N = { 14, 0, 0 } }, 92, -84, 0, -8), "o" },
	{ 0.78, legs({ W = { -26, 0, 4 }, R = { -8, 0, 3 }, RS = { 20, 0, 34 }, RE = { 30 }, LS = { 24, 0, -34 }, LE = { 30 }, N = { 22, 0, 0 } }, 52, -62, -6, -34), "x" },
	{ 1.1, legs({ W = { -28, 0, 4 }, R = { -8, 0, 3 }, RS = { 20, 0, 34 }, RE = { 30 }, LS = { 24, 0, -34 }, LE = { 30 }, N = { 22, 0, 0 } }, 52, -62, -6, -34), "o" },
	{ 1.6, {}, "io" },
} }
-- four legs: only the times live here, for the server. The body of a beast is moved by Shared.Beast
Clips.Bite = { dur = 0.9, wind = 0.3, hits = { 0.42 }, step = { { 0.3, 0.46, 30 } }, keys = { { 0.9, {}, "io" } } }
Clips.Rend = { dur = 1, wind = 0.28, hits = { 0.4 }, step = { { 0.28, 0.42, 16 } }, keys = { { 1, {}, "io" } } }
Clips.Howl = { dur = 1.5, wind = 0.9, hits = { 0.95 }, keys = { { 1.5, {}, "io" } } }

return Clips
