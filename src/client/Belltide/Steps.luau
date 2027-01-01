-- What the ground says underfoot, and what it throws up: footfalls by surface, cloth and armour moving with the body,
-- dust where a foot digs in, spray in the shallows, leaves out of the grass.
local V3 = Vector3.new
local Audio = require(script.Parent:WaitForChild("Audio"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local Cover = require(script.Parent:WaitForChild("Cover"))
local me = game:GetService("Players").LocalPlayer
local M = {}
local rgb = Color3.fromRGB
local STEP, THUD = "rbxasset://sounds/action_footsteps_plastic.mp3", "rbxasset://sounds/action_jump_land.mp3"
local WET, IRON, ROCK, ROCK2, WOOD, AIR = 9120585530, 9119747138, 9125869504, 9125869797, 9120957493, 9120718279

-- every footfall is one or two short cuts of a longer sound: { sound, pitch, volume, seconds, bass, middle, treble }
local FLOOR = {
	stone = { { STEP, 0.98, 0.2, 0.17, -2, 0, 3 }, { ROCK, 2.5, 0.05, 0.08, -24, -4, 2 }, dust = rgb(188, 182, 172), land = { ROCK, 1.25, 0.2 } },
	wood = { { WOOD, 1.7, 0.13, 0.13, 3, 0, -12 }, { STEP, 0.7, 0.12, 0.16, 5, -2, -14 }, dust = rgb(176, 156, 128), land = { WOOD, 0.95, 0.34 } },
	grass = { { AIR, 2.5, 0.07, 0.12, -30, -8, 4 }, { STEP, 0.66, 0.13, 0.15, 2, -8, -36 }, dust = rgb(150, 148, 112), leaves = true, land = { AIR, 1.5, 0.16 } },
	gravel = { { ROCK2, 2, 0.12, 0.13, -14, 0, 6 }, { STEP, 0.8, 0.1, 0.15, 2, -3, -16 }, dust = rgb(176, 156, 126), land = { ROCK2, 1.3, 0.24 } },
	mud = { { WET, 0.85, 0.13, 0.15, 6, -3, -24 }, { STEP, 0.6, 0.1, 0.16, 5, -8, -40 }, dust = rgb(112, 96, 74), land = { WET, 0.7, 0.24 } },
	water = { { WET, 1.5, 0.24, 0.3, -6, 0, 2 }, { "rbxasset://sounds/impact_water.mp3", 1.7, 0.09, 0.22, -4, 0, 0 }, wet = true, land = { WET, 1, 0.6 } },
	metal = { { IRON, 0.78, 0.09, 0.16, -12, 2, 2 }, { STEP, 1.2, 0.16, 0.14, -8, 3, 5 }, land = { IRON, 0.55, 0.2 } },
	sand = { { ROCK2, 2.9, 0.06, 0.12, -40, -12, -2 }, { STEP, 0.6, 0.13, 0.17, 0, -12, -46 }, dust = rgb(208, 190, 152), land = { ROCK2, 1.7, 0.12 } },
	snow = { { ROCK, 1.5, 0.12, 0.17, -26, -4, -18 }, { AIR, 1.9, 0.04, 0.12, -40, -10, -2 }, dust = rgb(236, 240, 246), land = { ROCK, 1, 0.14 } },
	cloth = { { STEP, 0.62, 0.15, 0.16, 3, -14, -55 }, land = { AIR, 0.9, 0.14 } },
}
M.FLOOR = FLOOR
local KIND = {
	Grass = "grass", LeafyGrass = "grass", Ground = "gravel", Pebble = "gravel", Asphalt = "gravel", CrackedLava = "gravel", Mud = "mud", Water = "water",
	Sand = "sand", Salt = "sand", Snow = "snow", Glacier = "snow", Wood = "wood", WoodPlanks = "wood", Metal = "metal", CorrodedMetal = "metal", DiamondPlate = "metal", Foil = "metal", Fabric = "cloth", Carpet = "cloth", Leather = "cloth",
	SmoothPlastic = "", Plastic = "",
}
local NAMED = { Runner = "cloth", Carpet = "cloth", Rug = "cloth", Bed = "cloth", Plank = "wood", Deck = "wood", Board = "wood", Crate = "wood", Boards = "wood", Pier = "wood", Raft = "wood", Lane = "sand", Grate = "metal", Chain = "metal", Anchor = "metal", Rubble = "gravel" }
-- plain painted parts carry no material worth the name, so their name and their colour have to say
local function painted(p)
	local n = NAMED[p.Name]
	if n then
		return n
	end
	local h, s, v = p.Color:ToHSV()
	if s > 0.55 and (h < 0.03 or h > 0.45) and v < 0.7 then
		return "cloth"
	elseif s > 0.3 and h > 0.03 and h < 0.14 and v < 0.75 then
		return "wood"
	elseif s > 0.22 and h > 0.17 and h < 0.42 then
		return "grass"
	end
	return "stone"
end
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.IgnoreWater = false
local seenAt = 0
local dry = RaycastParams.new() -- the same without water
dry.FilterType = Enum.RaycastFilterType.Exclude
dry.IgnoreWater = true
local seenBy
local function sift()
	local t = os.clock()
	if t - seenAt > 1 or seenBy ~= me.Character then
		seenAt, seenBy = t, me.Character
		local out = {}
		for _, n in { "Live", "Vfx", "Scenery", "Cover" } do
			table.insert(out, workspace:FindFirstChild(n))
		end
		table.insert(out, me.Character)
		ray.FilterDescendantsInstances, dry.FilterDescendantsInstances = out, out
	end
end
-- what is under this point, and how high it is
function M.under(at, char)
	sift()
	local h = workspace:Raycast(at + V3(0, 1.6, 0), V3(0, -4.4, 0), ray)
	if not h then
		return "stone", nil
	end
	local k = KIND[h.Material.Name] or "stone"
	if h.Instance ~= workspace.Terrain and k == "" then
		k = painted(h.Instance)
	end
	return if k == "" then "stone" else k, h.Position, h
end

-- the height of the solid ground under a point, for feet on stairs and slopes
function M.floor(at)
	sift()
	local h = workspace:Raycast(at + V3(0, 1.5, 0), V3(0, -3.2, 0), dry)
	return h and h.Position.Y
end

-- each body keeps its own few sounds and plays them over and over; nothing is made while running
local kept = setmetatable({}, { __mode = "k" })
local function cut(part, slot, layer, pitch, vol, far)
	local set = kept[part]
	if not set then
		set = {}
		kept[part] = set
	end
	local key = slot .. tostring(layer[1])
	local q = set[key]
	if not q then
		local s = Instance.new("Sound")
		s.Name = "Step"
		s.SoundId = if type(layer[1]) == "number" then "rbxassetid://" .. layer[1] else layer[1]
		s.SoundGroup = Audio.group
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance = 9
		local e = Instance.new("EqualizerSoundEffect")
		e.Parent = s
		s.Parent = part
		q = { s = s, e = e, n = 0 }
		set[key] = q
	end
	local s, e = q.s, q.e
	if layer[5] then
		e.LowGain, e.MidGain, e.HighGain = layer[5], layer[6], layer[7]
	end
	s.RollOffMaxDistance = far
	s.PlaybackSpeed, s.Volume = layer[2] * pitch, layer[3] * vol
	s.TimePosition = 0
	s:Play()
	q.n += 1
	local n = q.n
	task.delay(layer[4] / pitch ^ 0.5, function() -- only the first footfall of the recording is wanted
		if q.n == n and s.Parent then
			s:Stop()
		end
	end)
end
local CLOTH, MAIL, PLATE = { AIR, 1.9, 0.035, 0.14, -30, -6, -2 }, { IRON, 1.9, 0.02, 0.07, -40, -8, 0 }, { IRON, 1.25, 0.05, 0.12, -30, -2, 0 }
local WEARS = { Blade = MAIL, Bastion = PLATE, Oracle = CLOTH, Ranger = CLOTH }
local function rustle(part, char, k)
	local w = WEARS[char:GetAttribute("Hero") or ""]
	if w then
		cut(part, "worn", w, 0.92 + math.random() * 0.16, k, 60)
	end
	if w ~= CLOTH and w then
		cut(part, "cloth", CLOTH, 0.9 + math.random() * 0.2, k * 0.8, 50)
	end
end

local bits
local function spray(at, n, color, up, drop)
	if not bits then
		bits = {}
		for i = 1, 6 do
			local a = Instance.new("Attachment")
			a.Parent = workspace.Terrain
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/smoke_main.dds"
			e.Rate, e.Drag, e.SpreadAngle, e.EmissionDirection = 0, 1.2, Vector2.new(48, 48), Enum.NormalId.Top
			e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-260, 260)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) })
			e.Parent = a
			bits[i] = { a = a, e = e }
		end
		bits.i = 0
	end
	bits.i = bits.i % 6 + 1
	local b = bits[bits.i]
	b.a.WorldPosition = at
	local e = b.e
	e.Color = ColorSequence.new(color)
	e.Lifetime = if drop then NumberRange.new(0.25, 0.5) else NumberRange.new(0.5, 1.1)
	e.Speed = NumberRange.new(up * 0.5, up)
	e.Acceleration = V3(0, if drop then -60 else -16, 0)
	e.Size = if drop then NumberSequence.new(0.26, 0.1) else NumberSequence.new(0.2, 0.14)
	e.LightEmission = if drop then 0.3 else 0
	e:Emit(n)
end
-- a burst where a foot digs in: k is how hard
function M.dig(at, back, k, kind)
	local f = FLOOR[kind or "stone"]
	if f.wet then
		spray(at, math.floor(8 + 12 * k), rgb(196, 220, 226), 9 + 9 * k, true)
	elseif f.dust then
		Vfx.emit("smoke", at + back * 0.6 + V3(0, 0.25, 0), math.floor(3 + 6 * k), f.dust, 0.22 + 0.24 * k)
	end
	if f.leaves then
		spray(at + back * 0.4 + V3(0, 0.2, 0), math.floor(4 + 8 * k), rgb(112, 124, 66), 7 + 6 * k, false)
	end
end

local cam = workspace.CurrentCamera
local function near(r, far)
	cam = workspace.CurrentCamera
	local d = (r.Position - cam.CFrame.Position).Magnitude
	return if d < far then d else nil
end
M.last = {} -- what the player's own feet last touched
-- a foot comes down. side: 1 right, -1 left. pace: studs a second. hard: it was put there to stop on
function M.step(char, r, side, at, pace, hard, mine)
	if not near(r, if mine then 200 else 70) then
		return
	end
	local kind, top = M.under(at, char)
	local f = FLOOR[kind]
	local part = char:FindFirstChild(if side > 0 then "RightFoot" else "LeftFoot") or r
	local s = char:GetScale()
	local k = math.clamp(pace / 14.5, 0, 1)
	local rush = math.clamp((pace - 16) / 14, 0, 1)
	local vol = (0.3 + 0.55 * k + 0.5 * rush) * (if hard then 1.25 else 1) * (if mine then 1 else 0.55)
	local pitch = (1.02 - 0.04 * side + (math.random() - 0.5) * 0.11) * (1 + 0.07 * (1 - k) - 0.1 * rush) / math.sqrt(s)
	for i, layer in { f[1], f[2] } do
		cut(part, i, layer, pitch * (0.97 + math.random() * 0.06), vol * (0.88 + math.random() * 0.24), if mine then 120 else 75)
	end
	rustle(r, char, (0.35 + 0.5 * k + 0.6 * rush) * (if mine then 1 else 0.5))
	if mine then
		M.last.kind, M.last.at = kind, os.clock()
	end
	if kind == "water" and pace > 5 then
		spray(top or at, math.floor(4 + 6 * k + 6 * rush), rgb(196, 220, 226), 7 + 8 * rush, true)
	elseif kind == "grass" and rush > 0.4 then
		spray(at, 2, rgb(112, 124, 66), 7, false)
	end
	return kind
end
-- off the ground, and back on it. v: speed of the fall
function M.hop(char, r, pace, mine)
	if near(r, 70) then
		local at = r.Position - V3(0, 2.9 * char:GetScale(), 0)
		local kind = M.under(at, char)
		cut(r, "hop", { AIR, 1.45, 0.14, 0.3, -14, -2, 0 }, 0.95 + math.random() * 0.1, if mine then 1 else 0.5, 70)
		cut(r, 1, FLOOR[kind][1], 0.9, (if mine then 1 else 0.5) * 0.8, 90)
		rustle(r, char, if mine then 1 else 0.5)
		M.dig(at, Vector3.zero, if pace > 12 then 0.4 else 0.15, kind)
	end
end
function M.fall(char, r, v, mine)
	if not near(r, 90) then
		return 0
	end
	local s = char:GetScale()
	local at = r.Position - V3(0, 2.9 * s, 0)
	local kind = M.under(at, char)
	local f = FLOOR[kind]
	local soft, hard = math.clamp(v / 66, 0.35, 1), math.clamp((v - 70) / 62, 0, 1)
	local vol = (if mine then 1 else 0.6) * (0.7 * soft + 0.7 * hard)
	cut(r, "land", { THUD, 1.05 - 0.3 * hard, 0.3, 0.6, 2 + 4 * hard, 0, -4 }, 1 / math.sqrt(s), vol, 110)
	cut(r, "land2", { f.land[1], f.land[2], f.land[3], 0.4 + 0.3 * hard }, (1.05 - 0.2 * hard) / math.sqrt(s), vol, 110)
	rustle(r, char, 1 + hard)
	M.dig(at, Vector3.zero, 0.25 * soft + 0.75 * hard, kind)
	return hard
end

-- the player's own starts and stops, watched frame by frame
local was, cool = { rush = false, brake = false }, 0
function M.watch(dt, char, r, rig, rushing)
	local t = os.clock()
	local g = rig.gait
	if not g then
		return
	end
	g.floorAt = M.floor
	local v = r.AssemblyLinearVelocity
	local speed = V3(v.X, 0, v.Z).Magnitude
	Cover.brush(dt, r.Position, v)
	if rig.hop then
		was.rush, was.brake = rushing, false
		return
	end
	local at = r.Position + V3(0, g.floor, 0)
	local back = if speed > 1 then -V3(v.X, 0, v.Z).Unit else -V3(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
	if rushing and not was.rush and t > cool and speed > 6 then -- the push into a sprint
		cool = t + 0.5
		local kind = M.under(at, char)
		M.dig(at, back * 1.4, 1, kind)
		cut(r, "push", FLOOR[kind][1], 0.72, 1.5, 90)
		rustle(r, char, 1.6)
	end
	was.rush = rushing
	if g.brake and not was.brake and speed > 12 and t > cool then -- heels in
		cool = t + 0.35
		local kind = M.under(at, char)
		M.dig(at, -back * 1.1, math.clamp((speed - 10) / 18, 0.25, 1), kind)
		cut(r, "skid", FLOOR[kind][1], 0.6, 1.1 + 0.6 * math.clamp((speed - 14) / 16, 0, 1), 90)
		rustle(r, char, 1.3)
	end
	was.brake = g.brake
end
return M
