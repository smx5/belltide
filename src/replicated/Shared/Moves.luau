-- How each oath carries itself. A style is laid over the one shared way of moving in Shared.Rig and Shared.Gait: a model
-- with the attribute Style = "Blade" moves like the Blade. Without the attribute nothing changes.
-- Every hero wears their own (Hero.spawn). In the test zone (Shared.ZoneMap "moves") anybody can try on the others.
local S = Vector3.new
local M = {}
-- gait: what the stride is multiplied by. 2 its length, 3 ground covered on one foot, 4 how far the hips sink, 5 how much they bob, 6 how high the foot is carried, 7 how far the heel peels
-- wide: feet further apart. lean, bend: degrees more from the hips and the waist. twist: the shoulders. arm: how far the arms swing. out: elbows away from the ribs
-- hold: the weapon at rest. carry: at a jog. rush: at a sprint. tuck, float: the knees and the hang of a jump. land: how deep a landing goes
M.Plain = { gait = {}, wide = 0, lean = 0, bend = 0, twist = 1, hips = 1, arm = 1, out = 0, elbow = 0, bank = 1, tuck = 1, float = 0, land = 1, hold = {}, carry = {}, rush = {} }
M.Styles = {
	-- a trained swordsman: tall, even, the blade low behind the hip and ready
	Blade = { gait = { [5] = 0.9, [6] = 1.05 }, wide = 0, lean = 2, bend = -1, twist = 0.9, hips = 1, arm = 1.08, out = 0, elbow = 6, bank = 1.15, tuck = 1, float = 0, land = 0.85,
		hold = { sword = { W = S(-2, -24, 0), N = S(1, 22, 0), RS = S(-6, -4, 14), RE = S(30, 0, 0), RW = S(-54, 0, 0), LS = S(26, 6, -8), LE = S(52, 0, 0) } },
		carry = { sword = { RS = S(-42, -6, 22), RE = S(14, 0, 0), RW = S(-90, 0, 0), keep = 0.24 } },
		dodge = { clip = "Roll", rate = 1.1 }, back = { clip = "BladeStep", rate = 0.95 } },
	-- a wall that walks: wide, low, short heavy steps, the maul across the shoulder until it has to run
	Bastion = { gait = { [2] = 0.86, [3] = 0.95, [4] = 2, [5] = 2.1, [6] = 0.8, [7] = 0.8 }, wide = 0.17, lean = 3, bend = 4, twist = 1.5, hips = 1.5, arm = 0.62, out = 15, elbow = -8, bank = 0.6, tuck = 0.72, float = 0, land = 1.75,
		hold = { great = { W = S(-9, -12, 0), N = S(8, 10, 0), RS = S(30, -4, 10), RE = S(122, 0, 0), RW = S(2, 0, 0), LS = S(14, 6, -20), LE = S(34, 0, 0) } },
		carry = { great = { RS = S(30, -4, 10), RE = S(122, 0, 0), RW = S(2, 0, 0), keep = 0.12 } },
		rush = { great = { RS = S(-44, -6, 36), RE = S(10, 0, 0), RW = S(-78, 0, 0), keep = 0.14 } },
		dodge = { clip = "BastionRoll", rate = 1.25 }, back = { clip = "BastionStep", rate = 0.95 }, short = { clip = "BastionStep", rate = 1, dur = 0.26, speed = 32, rest = 0.2 } }, -- short: out of the planted guard
	-- she hardly touches the ground: small quiet steps under a still back, the staff upright like a candle
	Oracle = { gait = { [2] = 0.92, [4] = 0.5, [5] = 0.12, [6] = 0.5, [7] = 0.62 }, wide = -0.05, lean = -5, bend = -4, twist = 0.28, hips = 0.5, arm = 0.3, out = 3, elbow = -14, bank = 0.8, tuck = 0.5, float = 1, land = 0.4,
		hold = { staff = { W = S(2, -4, 0), N = S(-3, 4, 0), RS = S(22, -10, 16), RE = S(68, 0, 0), RW = S(-2, 0, 0), LS = S(30, -26, -4), LE = S(72, 0, 0) } },
		carry = { staff = { RS = S(24, -8, 18), RE = S(84, 0, 0), RW = S(-8, 0, 0), LS = S(-26, 0, -20), LE = S(20, 0, 0), keep = 0.1 } },
		rush = { staff = { RS = S(-14, -8, 26), RE = S(58, 0, 0), RW = S(-150, 0, 0), LS = S(-46, 0, -26), LE = S(12, 0, 0), keep = 0.1 } },
		dodge = { clip = "OracleDrift", rate = 1.15 }, back = { clip = "OracleStep", rate = 1.3 } },
	-- a hunter: folded low, long light strides, the head still, the bow kept out of the way
	Ranger = { gait = { [2] = 1.08, [3] = 1.04, [4] = 1.9, [5] = 0.55, [6] = 1.12, [7] = 1.1 }, wide = 0.02, lean = 7, bend = 8, twist = 0.7, hips = 0.9, arm = 0.85, out = -2, elbow = 18, bank = 1.45, tuck = 1.22, float = 0, land = 1.1,
		hold = { bow = { W = S(-14, 20, 0), N = S(12, -18, 0), LS = S(18, 6, -12), LE = S(58, 0, 0), LW = S(0, 0, 0), RS = S(-10, -4, 8), RE = S(58, 0, 0) } },
		carry = { bow = { LS = S(-16, 6, -20), LE = S(44, 0, 0), LW = S(0, 0, 0), keep = 0.24 } },
		rush = { bow = { LS = S(-44, 6, -22), LE = S(22, 0, 0), LW = S(0, 0, 0), keep = 0.2 } },
		dodge = { clip = "RangerRoll", rate = 0.92 }, back = { clip = "RangerStep", rate = 1.05 } },
}
M.Roll = { dodge = { dur = 0.4, speed = 47, rest = 0.06 }, back = { dur = 0.28, speed = 38, rest = 0.12 } } -- seconds, studs a second, seconds before the next
for _, y in M.Styles do
	for kind, same in M.Roll do
		for k, v in same do
			y[kind][k] = v
		end
	end
	for k, v in M.Plain do
		if y[k] == nil then
			y[k] = v
		end
	end
end
-- the clips the others may be shown for a dodge
M.Clips = {}
for _, y in M.Styles do
	M.Clips[y.dodge.clip], M.Clips[y.back.clip] = true, true
end
M.Order = { "Blade", "Bastion", "Oracle", "Ranger" }
M.Kinds = {
	{ id = "Stand", name = "STAND", say = "Standing still, armed" },
	{ id = "Run", name = "RUN", say = "One whole stride, both feet" },
	{ id = "Sprint", name = "SPRINT", say = "One whole stride at full speed" },
	{ id = "Weave", name = "LEFT RIGHT", say = "Running one way, then straight back the other" },
	{ id = "Locked", name = "LOCKED ON", say = "Side to side with the eyes on a foe" },
	{ id = "Jump", name = "JUMP", say = "From the push off to the landing" },
	{ id = "Dodge", name = "DODGE", say = "From the first dip to the way up" },
	{ id = "Back", name = "BACKSTEP", say = "Dodge without a direction: a step back" },
}
M.Words = {
	Blade = { "The steady duelist", "Tall and even. The sword trails low behind the hip. A clean, quick roll." },
	Bastion = { "The walking wall", "Wide, low, short heavy steps. The maul rides the shoulder. A roll that ends on a knee." },
	Oracle = { "The quiet voice", "A still back over small quiet steps. No roll: a turning drift just off the ground." },
	Ranger = { "The low hunter", "Folded low, long light strides, head still. A tight roll over the shoulder." },
}
return M
