-- Everything the eye, the ear and the hand get from a blow, given and taken. The numbers are in Shared.Weight.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local box = script.Parent
local Audio = require(box:WaitForChild("Audio"))
local Vfx = require(box:WaitForChild("Vfx"))
local Rigs = require(box:WaitForChild("Rigs"))
local Marks = require(box:WaitForChild("Marks"))
local D = require(RS.Shared.Data)
local W = require(RS.Shared:WaitForChild("Weight"))
local me = Players.LocalPlayer
local V3 = Vector3.new
local WHITE = Color3.new(1, 1, 1)

local Blow = { W = W, seen = nil } -- seen: the tests listen here
local H -- what the controller lends: push(dir, amount), buzz(big, small, seconds), kick(n)
function Blow.start(h)
	H = h
end

local function flat(v)
	return V3(v.X, 0, v.Z)
end
local function unit(v, other)
	return if v.Magnitude > 1e-3 then v.Unit else other or Vector3.zAxis
end
local function local_(v)
	return workspace.CurrentCamera.CFrame:VectorToObjectSpace(v)
end
local function layers(list, at, k)
	for _, s in list do
		if s[4] then
			task.delay(s[4], Audio.play, s[1], at, s[2], s[3] * k)
		else
			Audio.play(s[1], at, s[2], s[3] * k)
		end
	end
end

local RANK = { light = 1, heavy = 2, crit = 3 }
-- m, r: who was struck. by: the character who struck. at: where it met them. again: shown already, and it turned out to be more
function Blow.land(m, r, kind, by, weapon, at, mine, color, again)
	local i = RANK[kind] or 1
	local fam = W.get(D, weapon)
	local foe = m:GetAttribute("Foe")
	local size = W.size(D.Enemies[foe or ""])
	local s = m:GetScale()
	local root = by and by:FindFirstChild("HumanoidRootPart")
	local e = by and Rigs.live[by]
	local clip = e and e.rig.name
	local near = root and flat(r.Position - root.Position).Magnitude < 24 * math.max(1, s ^ 0.5)
	-- a hand that is far away, or not swinging, threw something: it goes in straight
	local cut = if fam.far or not near then (if fam.shape == "motes" then "burst" else "thrust") else W.cut[clip or ""] or "left"
	local away = unit(flat(r.Position - (if root then root.Position else at)))
	local look = if near and root and not fam.far then unit(unit(flat(root.CFrame.LookVector)) + away) else away
	local drive = W.drive(cut, look)
	local bend = W.bend[size][i] * fam.bend * (if i > 1 and size == "small" then 1 else 1)
	local stop = fam.stop[i]
	Rigs.nudge(m, drive, bend, { cut = cut, rise = fam.rise, stop = stop, rest = fam.rest * (0.85 + 0.2 * i) })
	Rigs.shake(m, stop + 0.05)
	-- a great one keeps its time: what a still moment costs it, it makes up at once
	Rigs.freeze(m, stop * (if size == "boss" then 0.35 elseif size == "elite" then 0.5 else 1))
	if again then
		Audio.play("boom", at, 1.1, 0.5)
		return
	end
	local stuff = W.stuff[W.of[foe or ""] or "ink"]
	local loud = if mine then 1 else 0.55
	layers(fam.sound, at, loud)
	if i > 1 then
		layers(fam.heavy, at, loud * (if i == 3 then 1.25 else 1))
	end
	if D.Plate[foe or ""] then -- metal under the blade
		Audio.play("metal", at, (if i > 1 then 0.6 else 0.85) * (1.15 - 0.25 * fam.bend), (if i > 1 then 0.6 else 0.34) * loud)
	end
	local fly = unit(drive + V3(0, if cut == "rise" then 0.9 elseif cut == "down" then -0.15 else 0.28, 0))
	if fam.far then
		Vfx.hit(at, drive, color or WHITE, kind, fam, cut)
		Vfx.spray(at, fly, fam.spray, stuff.bright, fam.shape, (if i > 1 then 1.35 else 1) * s ^ 0.4)
	else
		local side = drive - look * drive:Dot(look)
		Vfx.contact(at - side * 1.3 * s ^ 0.5 + V3(0, 0.4, 0), fly, i, fam.bend * s ^ 0.3, D.Plate[foe or ""] or stuff.kind == "chip" and W.of[foe or ""] == "stone", stuff)
		if i > 1 then -- a heavy one is carried by the ground: dust under the front foot, and under whoever took it
			local a, b = by and by:FindFirstChild("LeftFoot"), by and by:FindFirstChild("RightFoot")
			if a and b and root then
				local l = root.CFrame.LookVector
				Vfx.kick((if (a.Position - b.Position):Dot(l) > 0 then a else b).Position, -l, 0.8)
			end
			Vfx.kick(r.Position, drive, 1.15 * s ^ 0.5)
		end
	end
	Vfx.flash(m, WHITE, if i > 1 then 0.09 else 0.06)
	Marks.throw(r.Position, drive, stuff, fam.mark, if i == 3 then 1.7 elseif i == 2 then 1.4 else 1, s)
	if mine then
		if not fam.far then
			Rigs.freeze(by, stop)
		end
		local h = math.min(i, 2)
		H.push(local_(drive), fam.push[h] * (if i == 3 then 1.3 else 1))
		H.buzz(math.min(1, fam.buzz[1] * (if i > 1 then 1.5 else 1)), math.min(1, fam.buzz[2] * (if i > 1 then 1.3 else 1)), fam.buzz[3] + stop)
		Vfx.shake(fam.shake[h] * (if i == 3 then 1.35 else 1), 0.1 + stop)
		H.kick(fam.kick[h])
	end
	if Blow.seen then
		Blow.seen({ kind = kind, fam = fam, cut = cut, drive = drive, bend = bend, foe = foe })
	end
end

------------------------------------------------------------------- the player is struck
local gui
local function edge(dir, k) -- a dark wash at the side of the picture the blow came from. The middle stays clear
	if not gui or not gui.Parent then
		gui = Instance.new("ScreenGui")
		gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "BelltideStruck", true, 3, false
		gui.Parent = me:WaitForChild("PlayerGui")
	end
	local a = math.atan2(dir.X, -dir.Z) -- 0 from ahead, a quarter turn from the right
	for i = 1, 3 do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5 + 0.485 * math.sin(a), 0.5 - 0.47 * math.cos(a))
		f.Size = UDim2.new(0.2 + 0.13 * i, 0, 0.05 + 0.04 * k, 26 * i)
		f.Rotation = math.deg(a)
		f.BackgroundColor3, f.BorderSizePixel = Color3.fromRGB(150 - 20 * i, 20, 48), 0
		f.BackgroundTransparency = 0.45 - 0.25 * k
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.35, 0.5), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
		f.Parent = gui
		TweenService:Create(f, TweenInfo.new(0.35 + 0.35 * k, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
		Debris:AddItem(f, 0.36 + 0.35 * k)
	end
end

-- drive: the way it drove you, longer for a heavier blow. frac: how much of your health it took. clip: the fall or flinch it caused, if any
function Blow.struck(char, root, drive, frac, clip)
	local k = math.clamp(frac / 0.3, 0, 1)
	local heavy = clip == "Knockdown" or frac > 0.18
	local dir = flat(drive)
	local has = dir.Magnitude > 0.5
	dir = unit(dir)
	if clip ~= "Knockdown" then
		local behind = root.CFrame:VectorToObjectSpace(dir).Z < -0.7 -- struck in the back: the belly goes out and the head stays
		Rigs.nudge(char, dir, (if clip then 13 else 11) + 15 * k, { cut = if not has then "down" elseif behind then "thrust" else "burst", rise = 0.04, stop = 0.03 + 0.06 * k, rest = 0.36 + 0.24 * k })
	end
	Rigs.freeze(char, 0.04 + 0.07 * k)
	Rigs.shake(char, 0.1 + 0.1 * k)
	local from = root.Position - dir * 7 -- heard from the side it came from
	Audio.play(if heavy then "hitBig" else "hit", from, if heavy then 0.8 else 0.92, 1.1)
	Audio.play("splash", root, 0.8 - 0.2 * k, 0.3 + 0.3 * k)
	if heavy then
		Audio.play("boom", from, 0.9, 0.55)
		Audio.play("bell2", root, 0.45, 0.35 + 0.35 * k) -- the ears ring
	end
	Vfx.shake(0.22 + 0.75 * k, 0.2 + 0.2 * k)
	H.push(local_(dir), 0.35 + 1.2 * k)
	H.buzz(0.35 + 0.65 * k, 0.6, 0.12 + 0.24 * k)
	H.kick(-2 - 4 * k)
	Vfx.spray(root.Position + V3(0, 0.6, 0), unit(dir + V3(0, 0.3, 0)), { 8 + math.floor(12 * k), 26, 1, 0.8 }, W.stuff.ink.bright, "arc", 1)
	Marks.throw(root.Position, dir, W.stuff.ink, { 3, 0.6, 5 }, 1 + 0.6 * k, 1)
	if has then
		local l = workspace.CurrentCamera.CFrame:VectorToObjectSpace(-dir)
		edge(V3(l.X, 0, l.Z), k)
	end
	if Blow.seen then
		Blow.seen({ kind = "struck", k = k, dir = dir })
	end
end

------------------------------------------------------------------- the two answers. One is breath and water, the other is iron and gold
local ghosts = {} -- one body's worth of parts, used again
function Blow.perfect(char, root)
	local n = 0
	for _, p in char:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.9 and n < 16 then
			n += 1
			local g = ghosts[n]
			if not g then
				g = Instance.new("Part")
				g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow = true, false, false, false, false
				g.Material, g.Color = Enum.Material.Neon, D.Colors.sea
				ghosts[n] = g
			end
			g.Size, g.CFrame, g.Transparency = p.Size, p.CFrame, 0.35
			g.Parent = workspace
			TweenService:Create(g, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1, Size = p.Size * 1.12 }):Play()
		end
	end
	Blow.ghostN = (Blow.ghostN or 0) + 1
	local mine = Blow.ghostN
	task.delay(0.6, function()
		if Blow.ghostN == mine then
			for _, g in ghosts do
				g.Parent = nil
			end
		end
	end)
	H.kick(8)
	H.buzz(0, 0.8, 0.09)
	Vfx.emit("glow", root.Position, 18, D.Colors.sea, 1)
	Audio.play("shimmer", nil, 1.7, 1)
	Audio.play("swingBig", nil, 0.42, 0.9) -- the blow going by, slowly
	Audio.play("bell2", nil, 2.2, 0.4)
end
function Blow.parry(pos, char, mine)
	local r = char and char:FindFirstChild("HumanoidRootPart")
	local look = r and unit(flat(r.CFrame.LookVector)) or Vector3.zAxis
	Vfx.emit("flash", pos, 3, D.Colors.gold, 1.5)
	Vfx.spray(pos, look, { 26, 60, 1.6, 0.8 }, D.Colors.gold, "line", 1.2)
	Vfx.spray(pos, V3(0, 1, 0), { 14, 50, 1.2, 0.7 }, D.Colors.gold, "needle", 1)
	Vfx.light(pos, D.Colors.gold, 30, 0.35)
	Audio.play("parry", pos)
	Audio.play("metal", pos, 0.55, 0.9)
	Audio.play("boom", pos, 1.9, 0.45)
	Rigs.play(char, "Parry", 1, 0)
	Rigs.freeze(char, 0.12)
	-- whoever swung is stopped in the middle of it
	for m, e in Rigs.live do
		if m:GetAttribute("Foe") and (e.root.Position - pos).Magnitude < 9 + 5 * m:GetScale() and look:Dot(unit(flat(e.root.Position - pos))) > 0.2 then
			local size = W.size(D.Enemies[m:GetAttribute("Foe")])
			Rigs.nudge(m, look, W.bend[size][2], { cut = "burst", rise = 0.04, stop = 0.12, rest = 0.6 })
			Rigs.freeze(m, 0.12)
			Rigs.shake(m, 0.2)
		end
	end
	if mine then
		H.kick(9)
		H.push(local_(-look), 0.5)
		H.buzz(1, 1, 0.14)
		Vfx.shake(0.6, 0.3)
	end
end
function Blow.block(pos, char, mine)
	local r = char and char:FindFirstChild("HumanoidRootPart")
	Vfx.emit("spark", pos, 14, Color3.fromRGB(255, 226, 170), 0.9)
	Audio.play("metal", pos)
	Audio.play("wood", pos, 0.6, 0.5)
	if r then
		Rigs.nudge(char, -unit(flat(r.CFrame.LookVector)), 13, { cut = "burst", rise = 0.04, stop = 0.05, rest = 0.34 })
	end
	if mine then
		Vfx.shake(0.3, 0.2)
		H.buzz(0.5, 0.2, 0.1)
	end
end
-- one of a camp has seen you, lifts its weapon and shouts for the rest
-- the dead at the graves weep and creak, the stones grind. Every attack has its own sound, from the moment it begins
local VOICE = {
	Warden = { Bash = { "metal", 0.55, "grind", 1.35 }, Rally = { "metal", 0.45, "grind", 0.9 }, Stagger = { "metal", 0.7, "wood", 0.7 }, Death = { "metal", 0.5, "grind", 0.7 } },
	Mourner = { Reap = { "creak", 1.15 }, Rake = { "creak", 0.75, "weep", 1.25 }, Clasp = { "weep", 0.9, "creak", 0.6 }, Rally = { "weep", 1.05 }, Death = { "weep", 0.72, "wood", 0.7 }, Stagger = { "wood", 0.8 } },
	Waystone = { Claw1 = { "grind", 1.2 }, Pound = { "grind", 0.85, "growl", 0.5 }, Stomp = { "grind", 0.65 }, Rally = { "grind", 0.75, "bell2", 0.7 }, Death = { "rock", 0.7, "grind", 0.6 }, Stagger = { "rock", 1.1 } },
}
function Blow.voice(m, clip)
	local v = VOICE[m:GetAttribute("Foe") or ""]
	v = v and v[clip]
	local head = v and m:FindFirstChild("Head")
	if not head or (head.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 150 then
		return
	end
	for i = 1, #v, 2 do
		Audio.play(v[i], head, v[i + 1] * (0.96 + math.random() * 0.08))
	end
end
-- a beast is heard before it is seen: a snarl for the teeth, a low growl for the leap, a howl for the others, and the cracked bell
function Blow.beast(m, clip)
	local head = m:FindFirstChild("Head")
	if not head or (head.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 190 then
		return
	end
	local low = 1 / m:GetScale() ^ 0.45
	if clip == "Bite" or clip == "Rend" then
		Audio.play("snarl", head, (if clip == "Bite" then 1.15 else 0.95) * low)
	elseif clip == "LeapSlam" then
		Audio.play("growl", head, 1.25 * low, 1.3)
		task.delay(0.5, function()
			if head.Parent and not m:GetAttribute("Dead") then
				Audio.play("bell2", head, 1.9 * low, 0.35)
			end
		end)
	elseif clip == "Howl" or clip == "Rally" or clip == "Roar" then
		Audio.play("howl", head, low)
		Audio.play("bell2", head, 1.6 * low, 0.3)
	elseif clip == "Death" then
		Audio.play("snarl", head, 1.5 * low, 0.8)
		Audio.play("bell2", head, 1.3 * low, 0.6)
	elseif clip:sub(1, 3) == "Hit" or clip == "Stumble" then
		Audio.play("snarl", head, 1.7 * low, 0.5)
	end
end
function Blow.rally(m)
	local head = m:FindFirstChild("Head")
	if not head or (head.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 160 then
		return
	end
	task.delay(0.3, function()
		if head.Parent and not m:GetAttribute("Dead") then
			Audio.play("roar", head, 1.35, 0.75)
			Audio.play("bell2", head, 1.25, 0.5)
			Vfx.glint(m, Color3.fromRGB(255, 236, 190), 0.9)
		end
	end)
end
-- out of breath: heard and seen, so the opening needs no words
function Blow.spent(m)
	local head = m:FindFirstChild("Head")
	if not head or (head.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 150 then
		return
	end
	local s = m:GetScale()
	for i = 0, 1 do
		task.delay(0.16 + i * 0.5, function()
			if head.Parent and not m:GetAttribute("Dead") then
				Audio.play("growl", head, 0.62 / s ^ 0.3, 0.45)
				Vfx.emit("smoke", head.Position + head.CFrame.LookVector * s, 3, Color3.fromRGB(196, 210, 216), 0.28 * s)
			end
		end)
	end
end
return Blow
