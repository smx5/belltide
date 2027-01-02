-- Player controller: input, predicted actions, movement, camera, and routing server effects to the view modules.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CS = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")

local box = script.Parent
local Audio = require(box:WaitForChild("Audio"))
local Vfx = require(box:WaitForChild("Vfx"))
local Rigs = require(box:WaitForChild("Rigs"))
local Hud = require(box:WaitForChild("Hud"))
local Scenery = require(box:WaitForChild("Scenery"))
local Dream = require(box:WaitForChild("Dream"))
local D = require(RS.Shared.Data)
local Clips = require(RS.Shared.Clips)
local Rig = require(RS.Shared.Rig)
local Net = RS:WaitForChild("Net")
local state = RS:WaitForChild("RunState")
local me = Players.LocalPlayer
local cam = workspace.CurrentCamera
local V3, UP = Vector3.new, Vector3.yAxis
local clock = os.clock
local Safe = require(RS.Shared:WaitForChild("Safe"))
Safe.part(script.Parent, "Fire") -- draws every flame
Hud.fit = Safe.part(script.Parent, "Fitting", { "begin", "meet", "part", "finish", "view", "try", "step" })

local function flat(v)
	return V3(v.X, 0, v.Z)
end
local function unit(v)
	return if v.Magnitude > 1e-3 then v.Unit else Vector3.zero
end
local function send(...)
	Net.Act:FireServer(...)
end
Hud.act = send

task.spawn(function()
	for _, t in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu } do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, false)
	end
end)

------------------------------------------------------------------- character handle
local char, root, hum, align, drive
local function bind(c)
	char, root, hum = nil, nil, nil
	local r, h = c:WaitForChild("HumanoidRootPart", 10), c:WaitForChild("Humanoid", 10)
	if not r or not h or me.Character ~= c then
		return
	end
	local at = Instance.new("Attachment")
	at.Name = "Control"
	at.Parent = r
	align = Instance.new("AlignOrientation")
	align.Mode, align.Attachment0 = Enum.OrientationAlignmentMode.OneAttachment, at
	align.MaxTorque, align.Responsiveness = 1e9, 32
	align.CFrame = r.CFrame.Rotation
	align.Parent = r
	drive = Instance.new("LinearVelocity")
	drive.Attachment0, drive.RelativeTo = at, Enum.ActuatorRelativeTo.World
	drive.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	drive.PrimaryTangentAxis, drive.SecondaryTangentAxis = Vector3.xAxis, Vector3.zAxis
	drive.ForceLimitsEnabled = false
	drive.Enabled = false
	drive.Parent = r
	h.AutoRotate = false
	for _, s in { "FallingDown", "Ragdoll", "Climbing", "Seated", "Swimming" } do
		h:SetStateEnabled(Enum.HumanoidStateType[s], false)
	end
	char, root, hum = c, r, h
end
me.CharacterAdded:Connect(bind)
if me.Character then
	task.spawn(bind, me.Character)
end
local function able()
	return root ~= nil and root.Parent ~= nil and me:GetAttribute("Alive") == true and (me:GetAttribute("Downed") or 0) == 0
end

------------------------------------------------------------------- camera state
local yaw, pitch, dist, zoom = 0, -0.22, 11.2, 11.2
local focus = V3(0, 60, 0)
local fov, kick = 70, 0
local shakeAmt, shakeEnd, shakeLen = 0, 0, 1
local lock -- locked foe model
local cine -- { model, untilT, color }
local spectating = false
Vfx.shake = function(a, t)
	a *= ({ 1, 0.5, 0 })[(me:GetAttribute("P_oShake") or 0) + 1] or 1
	if a > 0.02 and a >= shakeAmt * math.clamp((shakeEnd - clock()) / shakeLen, 0, 1) then
		shakeAmt, shakeLen, shakeEnd = a, t, clock() + t
	end
end

Vfx.hide = Rigs.hide

local function foes()
	local live = workspace:FindFirstChild("Live")
	return if live then live:GetChildren() else {}
end
local function aliveFoe(m)
	return m and m.Parent and m:GetAttribute("Foe") and not m:GetAttribute("Gone") and (m:GetAttribute("HP") or 0) > 0 and m:FindFirstChild("HumanoidRootPart")
end
local function acquire(skip, near)
	local best, bs = nil, math.huge
	local cf = cam.CFrame
	for _, m in foes() do
		local r = m ~= skip and aliveFoe(m)
		if r and root then
			local d = (r.Position - root.Position).Magnitude
			local to = (r.Position - cf.Position).Unit
			local ang = math.deg(math.acos(math.clamp(to:Dot(cf.LookVector), -1, 1)))
			local limit = if m:GetAttribute("Boss") then 200 else (near or 95)
			if d < limit and (ang < 50 or near) then
				local s = ang * 1.6 + d * 0.8 - (if m:GetAttribute("Boss") then 30 else 0)
				if s < bs then
					best, bs = m, s
				end
			end
		end
	end
	return best
end
-- the next foe to one side of the one that is held. side: 1 right, -1 left
local function beside(side)
	local held = aliveFoe(lock)
	if not held or not root then
		return nil
	end
	local cf = cam.CFrame
	local function bearing(p)
		local v = cf:PointToObjectSpace(p)
		return math.atan2(v.X, -v.Z)
	end
	local from, best, bs = bearing(held.Position), nil, math.huge
	for _, m in foes() do
		local r = m ~= lock and aliveFoe(m)
		if r then
			local d = (r.Position - root.Position).Magnitude
			local off = (bearing(r.Position) - from) * side
			if d < (if m:GetAttribute("Boss") then 200 else 95) and off > 0.02 and off < 1.6 then
				local s = math.deg(off) + d * 0.35
				if s < bs then
					best, bs = m, s
				end
			end
		end
	end
	return best
end
local function setLock(m)
	lock = m
	Hud.reticle(m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart")))
end
local function lookFlat()
	return V3(-math.sin(yaw), 0, -math.cos(yaw))
end

------------------------------------------------------------------- aim
local rayP = RaycastParams.new()
rayP.FilterType = Enum.RaycastFilterType.Exclude
local function aim()
	local cf = cam.CFrame
	local lr = aliveFoe(lock)
	if lr then
		return lr.Position + lr.AssemblyLinearVelocity * 0.12
	end
	local best, bd = nil, math.cos(math.rad(if UIS.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then 4 else 11))
	for _, m in foes() do
		local r = aliveFoe(m)
		if r then
			local to = r.Position - cf.Position
			local k = to.Unit:Dot(cf.LookVector)
			if k > bd and to.Magnitude < 170 then
				best, bd = r, k
			end
		end
	end
	if best then
		return best.Position + best.AssemblyLinearVelocity * 0.12
	end
	rayP.FilterDescendantsInstances = { char, workspace:FindFirstChild("Vfx"), workspace:FindFirstChild("Scenery") }
	local h = workspace:Raycast(cf.Position + cf.LookVector * dist, cf.LookVector * 220, rayP)
	return if h then h.Position else cf.Position + cf.LookVector * 220
end

local A = { shown = setmetatable({}, { __mode = "k" }) } -- shared bits of input and movement state, filled in further down. shown: when a blow of mine was last seen to land on a foe
A.Moves = require(RS.Shared.Moves)
A.Stride, A.Eye, A.Steps = require(box:WaitForChild("Stride")), require(box:WaitForChild("Eye")), require(box:WaitForChild("Steps"))
-- which way a melee action should go
local function meleeDir(reach)
	local lr = aliveFoe(lock)
	if lr then
		return unit(flat(lr.Position - root.Position)), lr
	end
	local want = if A.Stride.raw.Magnitude > 0.1 then unit(A.Stride.raw) else lookFlat()
	local best, bs = nil, math.huge
	for _, m in foes() do
		local r = aliveFoe(m)
		if r then
			local to = flat(r.Position - root.Position)
			local ang = math.deg(math.acos(math.clamp(unit(to):Dot(want), -1, 1)))
			if to.Magnitude < reach + 9 and ang < 80 then
				local s = to.Magnitude + ang * 0.15
				if s < bs then
					best, bs = r, s
				end
			end
		end
	end
	if best then
		return unit(flat(best.Position - root.Position)), best
	end
	return want, nil
end

------------------------------------------------------------------- predicted actions
local inHall, inRun, inDream
local act = { busy = 0, rollAt = 0, stun = 0, dir = nil, steps = nil, t0 = 0, rate = 1, target = nil, combo = 0, comboT = 0, reach = 0 }
local push = { v = Vector3.zero, t0 = 0, dur = 0 }
local guarding, sprinting, wantGuard = false, false, false
local buffered
local Fx = {} -- what the server asks to be shown; filled in below

local function swingFx(m, clip, rate, delay_)
	local c = Clips[clip]
	local r = m and m:FindFirstChild("HumanoidRootPart")
	if not c or not c.trail or not r or (r.Position - cam.CFrame.Position).Magnitude > 130 then
		return
	end
	local big = clip:find("Great") or clip:find("Hal") or clip == "Whirl" or clip == "MoonH" or clip == "LeapSlam" or clip == "SwordH"
	local t0 = if m == char then act.t0 else nil
	for i, h in Rig.hitTimes(clip, rate, delay_ or 0) do
		task.delay(math.max(0, h - 0.07), function()
			if r.Parent and (not t0 or act.t0 == t0) then
				Audio.play(if big then "swingBig" else "swing", r, 1 / math.sqrt(m:GetScale()))
			end
		end)
	end
end

local WHITE = Color3.new(1, 1, 1)
-- only for weapon arts and skills. Ordinary swings are drawn by the weapon's own trail (Rigs), which follows the blade
local function crescent(clip, h, reach, color)
	local t0 = act.t0
	task.delay(math.max(0, h - 0.02), function()
		if not root or act.t0 ~= t0 then
			return
		end
		local tilt = if clip == "Moon1" then -52 elseif clip == "Moon2" or clip == "Hal2" then 48 elseif clip == "Twin2" then -14 elseif clip == "Twin3" or clip == "Sword3" or clip == "Great3" or clip == "GreatH" or clip == "LeapSlam" then 82 elseif clip == "Sword2" or clip == "Great2" then -10 else 12
		Vfx.slash(root.CFrame * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.rad(tilt)), reach * 0.72, color)
	end)
end

-- show a blow landing the moment the blade meets the foe; the server still decides the damage
local impact
local guessed = {}
local function predict(clip, w, reach, heavy, gone)
	for _, h in Rig.hitTimes(clip, w.rate, 0) do
		local t0 = act.t0
		task.delay(math.max(0, h - (gone or 0)), function()
			if not root or act.t0 ~= t0 or act.clip ~= clip or not able() then
				return
			end
			local look, cosA = flat(root.CFrame.LookVector).Unit, math.cos(math.rad(w.arc / 2))
			for _, m in foes() do
				local r = aliveFoe(m)
				if r then
					local to = flat(r.Position - root.Position)
					local rad = 1.5 * m:GetScale()
					if clock() - (A.shown[m] or 0) > 0.1 and to.Magnitude < reach + rad - 0.5 and math.abs(r.Position.Y - root.Position.Y) < 16 and (to.Magnitude < rad + 2 or look:Dot(to.Unit) >= cosA) then
						if m:GetAttribute("Guarding") and flat(r.CFrame.LookVector).Unit:Dot(-unit(to)) > 0.35 then
							continue -- it will land on the shield
						end
						guessed[m] = clock()
						impact(m, r, if heavy then "heavy" else "light", true)
					end
				end
			end
		end)
	end
end

local function weapon()
	return D.Weapons[me:GetAttribute("Weapon") or "Sword"]
end
local function trailColor()
	local el = me:GetAttribute("Element")
	if el and el ~= "" then
		return D.Elements[el].color
	end
	local r = me:GetAttribute("Rarity") or 1
	return if r > 1 then D.Rarity[r].color else Color3.fromRGB(255, 240, 214)
end

local function start(clip, rate, busy, dir, target, reach)
	if guarding then
		guarding = false
	end
	act.busy = clock() + busy
	act.dir, act.target, act.reach = dir, target, reach or 0
	act.steps, act.t0, act.rate = Clips[clip].step, clock(), rate
	act.clip, act.charging, act.can = clip, nil, nil
	act.hits, act.hitsT = Rig.hitTimes(clip, rate, 0), act.t0
	Rigs.play(char, clip, rate, 0)
	swingFx(char, clip, rate)
end
local function faceNow(dir)
	if dir and dir.Magnitude > 0.5 then
		align.CFrame = CFrame.lookAlong(Vector3.zero, dir)
		align.Responsiveness = 60
	end
end

local Do = {}
-- out of breath? What was just paid is taken off at once, before the server has said so
function A.spent()
	local owed = if clock() - (A.owedT or -9) < 0.25 then A.owed else 0
	return me:GetAttribute("Spent") == true or (me:GetAttribute("Stamina") or 0) - owed <= 0
end
function A.pay(n)
	A.owed = n + (if clock() - (A.owedT or -9) < 0.25 then A.owed else 0)
	A.owedT = clock()
end
-- a staff with nothing left to cast with is swung like a stick. The server does the same
function A.knock(cost, kind)
	if weapon().kind ~= "cast" or (me:GetAttribute("Mana") or 0) >= cost then
		return false
	end
	A.pay(10)
	local dir, t = meleeDir(8.5)
	local busy = Clips.Sword1.dur * 0.72
	act.combo, act.comboT = 1, clock() + busy
	send(kind, nil, if kind == "light" then 1 else false)
	start("Sword1", 1, busy, dir, t, 8.5)
	faceNow(dir)
	return true
end
function Do.light()
	if A.knock(D.Mana.cast, "light") then
		return
	end
	local w = weapon()
	A.pay(w.sta)
	local n = #w.light
	act.combo = if clock() - act.comboT < 0.75 then act.combo % n + 1 else 1
	-- the same button means something else out of a roll, a sprint or the air
	local how
	if clock() - act.rollAt < 0.38 then
		how = "roll"
	elseif w.kind == "melee" and hum.FloorMaterial == Enum.Material.Air and not A.Climb.on and not Dream.glide.on then
		how = "jump"
	elseif w.kind == "melee" and sprinting and (A.surge or 0) > 0.12 then
		how = "run"
	end
	local clip = if how == "roll" then w.roll elseif how == "run" then w.run elseif how == "jump" then w.light[1] else w.light[act.combo]
	if how then
		act.combo = 1
	end
	local busy = Clips[clip].dur * 0.72 / w.rate
	act.comboT = clock() + busy
	if w.kind == "melee" then
		local dir, t = meleeDir(if how == "run" then w.range + 6 else w.range)
		send("light", nil, act.combo, how)
		start(clip, w.rate, busy, dir, t, w.range)
		faceNow(dir)
		predict(clip, w, w.range, how == "run")
	else
		local a = aim()
		local dir = unit(flat(a - root.Position))
		send("light", a, act.combo, how)
		start(clip, w.rate, busy, dir)
		faceNow(dir)
	end
end
function Do.heavy()
	if A.knock(D.Mana.great, "heavy") then
		return
	end
	local w = weapon()
	A.pay(w.sta * 1.8)
	-- from the air the blow comes down with you
	local air = w.kind == "melee" and hum.FloorMaterial == Enum.Material.Air and not A.Climb.on and not Dream.glide.on
	local clip = if air then w.light[#w.light] else w.heavy
	local busy = Clips[clip].dur * 0.8 / w.rate
	act.combo = 0
	local a, dir, t = nil, nil, nil
	if w.kind == "melee" then
		dir, t = meleeDir(w.range + 4)
	else
		a = aim()
		dir = unit(flat(a - root.Position))
	end
	send("heavy", a, air)
	start(clip, w.rate, busy, dir, t, w.range)
	act.can = not air and clock() > (A.counterT or 0) -- this one can be held back and grown
	A.counterT = 0
	faceNow(dir)
	if air then
		local mine = root
		local v = mine.AssemblyLinearVelocity
		mine.AssemblyLinearVelocity = V3(v.X, math.max(v.Y, 16), v.Z)
		task.delay(math.max(0.05, (Rig.hitTimes(clip, w.rate, 0)[1] or 0.3) - 0.12), function()
			if root == mine and act.clip == clip then
				mine.AssemblyLinearVelocity = V3(mine.AssemblyLinearVelocity.X, -85, mine.AssemblyLinearVelocity.Z)
				task.wait(0.12)
				if root == mine then
					Vfx.boom(mine.Position - V3(0, 2.6, 0) + flat(mine.CFrame.LookVector) * 4, 8, trailColor(), "dust")
				end
			end
		end)
	end
	if w.kind == "melee" then
		predict(clip, w, w.range + 1.5, true)
	end
end
-- the button is still down: hold the blow at the top of its swing
function A.hold()
	local e = Rigs.live[char]
	if not e or not act.can or not Clips[act.clip].wind then
		act.can = nil
		return
	end
	local t = clock()
	act.can, act.charging, act.from = nil, t, act.t0
	act.t0, act.steps, act.busy = t, nil, t + 2.4
	e.rig.holdT = 9
	send("hold")
	local mine = act.t0
	local w = char:FindFirstChild("Weapon")
	Vfx.charge(char, 0.75, trailColor())
	task.delay(0.75, function()
		if act.charging and act.t0 == mine and w then
			Vfx.glint(char, trailColor(), 1.4)
			Audio.play("ready", root)
		end
	end)
end
function A.release()
	local e = Rigs.live[char]
	local w, t = weapon(), clock()
	local clip = act.clip
	local k = math.clamp((t - act.charging) / 0.75, 0, 1)
	local wind = Clips[clip].wind / w.rate
	local gone = math.min(t - act.from, wind) -- how far into the swing the arms really are
	act.charging = nil
	send("release", if w.kind == "melee" then nil else aim())
	if e then
		e.rig.holdT = 0
	end
	act.t0, act.steps = t - gone, Clips[clip].step
	act.hitsT = act.t0 -- the blow falls later now, and a roll still has to wait for it
	act.busy = act.t0 + Clips[clip].dur * 0.8 / w.rate
	if w.kind == "melee" then
		local dir, tg = meleeDir(w.range + 4)
		act.dir, act.target = dir, tg
		faceNow(dir)
		predict(clip, w, w.range + 1.5, true, gone)
	end
	for _, h in Rig.hitTimes(clip, w.rate, 0) do
		local mine = act.t0
		task.delay(math.max(0, h - gone - 0.07), function()
			if act.t0 == mine and root then
				Audio.play("swingBig", root, 1 - 0.2 * k, 1 + 0.4 * k)
			end
		end)
	end
end
-- the next weapon on the belt
function Do.swap()
	if #string.split(me:GetAttribute("Bag") or "", ";") < 2 then
		Hud.note("Only one weapon on your belt")
		return
	end
	send("swap")
	start("Swap", 1, 0.22, nil)
	act.combo = 0
	Audio.play("metal", root, 1.2, 0.5)
end
function Do.item(i)
	local s = string.split(me:GetAttribute("Pouch") or "", ";")[i]
	local id = s and s:match("^%a+")
	local item = id and D.Items[id]
	if not item then
		return
	end
	local a = aim()
	send("item", i, a)
	start(if item.throw then "Throw" else "Drink", if item.throw then 1 else 1.7, if item.throw then 0.42 else 0.6, if item.throw then unit(flat(a - root.Position)) else nil)
	if item.throw then
		faceNow(act.dir)
	end
	Audio.play(if item.throw then "swing" else "coin", root, 0.9)
end
function Do.art()
	local w = weapon()
	local s = w.art
	if (me:GetAttribute("Mana") or 0) < D.artCost(me:GetAttribute("Hero") or "Blade", me:GetAttribute("Weapon") or "Sword") then
		Fx.noMana()
		return
	end
	local a = aim()
	local dir, t = unit(flat(a - root.Position)), nil
	if w.kind == "melee" then
		dir, t = meleeDir(if s.clip == "DashSlash" or s.id == "Draw" or s.id == "Step" then 28 else w.range + 6)
	end
	send("art", a)
	start(s.clip, s.rate, s.busy, dir, t, 6)
	faceNow(dir)
	if w.kind == "melee" and Clips[s.clip].trail then
		for _, h in Rig.hitTimes(s.clip, s.rate, 0) do
			crescent(s.clip, h, 11, trailColor())
		end
	end
end
local SK = { Blade = { "DashSlash", 1.1, 0.6 }, Bastion = { "Bulwark", 1, 0.75 }, Oracle = { "Plant", 1.6, 0.9 }, Ranger = { "Bow1", 1.2, 0.55 } }
local UL = { Blade = { "LeapSlam", 1.1, 1.5 }, Bastion = { "Roar", 1.6, 1.1 }, Oracle = { "CastBig", 1.15, 1.3 }, Ranger = { "BowUp", 1.2, 1 } }
if D.NewKit.Bastion then
	SK.Bastion, UL.Bastion = { "Whirl", 1.25, 1.16 }, { "LeapSlam", 1.1, 1.5 }
end
if D.NewKit.Ranger then
	SK.Ranger = { "DashSlash", 1.25, 0.5 }
end
if D.NewKit.Blade then
	SK.Blade, UL.Blade = { "Throw", 1, 0.5 }, { "Bash", 1, 2.6 }
end
function A.verse(a) -- three traces held: a short song, or the long one that mends. Fewer: a hand put out, nothing that holds you up
	local list = string.split(me:GetAttribute("Mix") or "", ",")
	if #list == 3 then
		return if list[1] == "Salt" and list[2] == "Salt" and list[3] == "Salt" then SK.Oracle else { "CastBig", 1.8, 0.75 }
	end
	send("skill", a)
	return nil
end
local function special(kind, tab)
	local h = me:GetAttribute("Hero") or "Blade"
	local s = tab[h]
	local a = aim()
	if h == "Oracle" and kind == "skill" and D.NewKit.Oracle then
		s = A.verse(a)
		if not s then
			return
		end
	end
	local dir, t = unit(flat(a - root.Position)), nil
	local hooks = h == "Blade" and kind == "skill" and D.NewKit.Blade
	if h == "Blade" and not hooks then
		dir, t = meleeDir(26)
	elseif h == "Ranger" and kind == "skill" and D.NewKit.Ranger then
		dir = meleeDir(24) -- at whoever is near, and out the other side
	elseif h == "Bastion" and kind == "ult" then
		local way, near = meleeDir(40)
		a = if near then near.Position else a
		if D.NewKit.Bastion then
			dir, t = way, near
		end
	end
	send(kind, a)
	start(s[1], s[2], s[3], dir, t, 6)
	faceNow(dir)
	if h == "Bastion" and kind == "skill" then
		act.steps = nil -- he stands, they come to him
	end
	if h == "Blade" and D.NewKit.Blade and kind == "ult" then
		local e = Rigs.live[char]
		if e then
			e.rig.holdT = 9
		end
		act.steps, A.blast = nil, act.t0
		Vfx.charge(char, Clips.Bash.wind + D.Blast.full, D.Colors.gold)
	elseif h == "Blade" and not hooks then
		crescent(s[1], if kind == "ult" then 0.95 else 0.33, 12, D.Colors.gold)
	end
end
-- the hand opens
function A.loose()
	A.blast = nil
	local e, dir = Rigs.live[char], meleeDir(D.Blast.strong[3])
	if e then
		e.rig.holdT = 0
	end
	act.busy = clock() + 0.68
	act.dir = dir
	faceNow(dir)
	send("loose", root.Position + dir * 20)
	local mine = root
	task.delay(0.1, function()
		if root ~= mine then
			return
		end
		if hum.FloorMaterial == Enum.Material.Air then
			local v = mine.AssemblyLinearVelocity
			mine.AssemblyLinearVelocity = V3(v.X, 52, v.Z)
		else
			Fx.recoil(-dir * 0.3)
		end
	end)
end
function Do.skill()
	if workspace:GetServerTimeNow() >= (me:GetAttribute("SkillAt") or 0) then
		special("skill", SK)
	end
end
function Do.ult()
	if (me:GetAttribute("Ult") or 0) >= 1 then
		special("ult", UL)
	end
end
function Do.flask()
	local hurt = (me:GetAttribute("HP") or 0) < (me:GetAttribute("MaxHP") or 0)
	local free = not hurt and me:GetAttribute("Test") == true and (root.Position - D.Test).Magnitude < 700 -- in the test zone it can always be looked at
	if not free and (me:GetAttribute("Flasks") or 0) <= 0 then
		Hud.note("Your flask is dry")
	elseif hurt or free then
		send("flask")
		start("Drink", 1.15, 0.95, nil)
		task.delay(0.35, Audio.play, "drink", root)
	end
end
local function roll()
	local t = clock()
	if not able() or t < act.rollAt or t < act.stun then
		return t < act.rollAt or t < act.stun
	end
	-- a blow that is already falling has to land first: out of the wind-up or the follow-through, never out of the cut itself
	if act.hitsT == act.t0 and #act.hits <= 2 and t < act.busy then
		for _, h in act.hits do
			if t > act.t0 + h - 0.14 and t < act.t0 + h + 0.12 then
				buffered.t = t -- the press stays fresh for as long as it is made to wait
				return true
			end
		end
	end
	if t - (A.footT or -9) > 0.1 then -- nobody rolls on air. Pressed just before the ground, it comes out on the ground
		return t - buffered.t < 0.2
	end
	local stands = D.NewKit.Bastion and me:GetAttribute("Hero") == "Bastion"
	if stands and guarding and not A.planted then
		A.planted = true
		A.setAt = t + 0.25
		send("plant")
		Rigs.play(char, "Brace", 1, 0)
		Fx.plant(root)
		return false
	end
	if t < (A.setAt or 0) then
		return true
	end
	A.pay(D.Stamina.roll)
	local way = A.Moves.Styles[char:GetAttribute("Style") or ""] -- a dodge of its own, see Shared.Moves
	act.rollAt = t + (if way then way.dodge.dur + way.dodge.rest else 0.42)
	local look = flat(root.CFrame.LookVector).Unit
	local asked = A.Stride.raw.Magnitude > 0.1
	local dir = if asked then unit(A.Stride.raw) else look
	-- with a foe held in view the eyes stay on it: back or to the side, the body goes over without turning away
	local lr = aliveFoe(lock)
	local how = nil
	if lr and asked and not sprinting then
		local to = unit(flat(lr.Position - root.Position))
		local f, r = dir:Dot(to), dir:Dot(to:Cross(UP))
		how = if f < -0.7 then "Back" elseif math.abs(f) <= 0.7 then (if r > 0 then "Right" else "Left") else nil
		if how then
			look = to
		end
	end
	local mine = way and (if asked then (if how and way.dodge.clip == "Roll" then nil else way.dodge) else way.back)
	if stands and A.planted and way then -- the guard comes straight back up behind it
		mine = way.short
	end
	if mine then
		if not asked then
			dir = -look -- no direction: back, with the eyes in front
			how = "Back"
		elseif way.dodge.clip ~= "Roll" then
			how = nil
		end
		act.rollAt = t + mine.dur + mine.rest
		send("roll", mine.clip)
		start(mine.clip, mine.rate, mine.dur, dir)
	else
		send("roll", how)
		start("Roll" .. (how or ""), 1.1, 0.4, dir)
	end
	act.steps, act.clip = nil, "Roll"
	faceNow(if how then look else dir)
	push.v, push.t0, push.dur, push.kind = dir * (if mine then mine.speed else 47), t, if mine then mine.dur else 0.4, "roll"
	Audio.play("roll", root)
	local function dust(k, back)
		if root and hum.FloorMaterial ~= Enum.Material.Air then
			local at = root.Position - V3(0, 2.9, 0)
			A.Steps.dig(at, back, k, (A.Steps.under(at, char)))
		end
	end
	dust(0.6, -dir)
	task.delay(0.34, dust, 0.35, dir) -- and where it comes up again
	return false
end

A.TIRING = { light = true, heavy = true, art = true, skill = true, ult = true, roll = true }
local function want(kind)
	if me:GetAttribute("Held") then
		send("light") -- fighting free
		return
	end
	if Hud.modal or not able() then
		return
	end
	if inHall() and kind ~= "roll" and kind ~= "flask" and root.Position.Z < D.Hall.origin.Z + D.Hall.yardZ then
		return -- blades stay sheathed indoors
	end
	if A.TIRING[kind] and A.spent() then
		Hud.breathless()
	end
	buffered = { kind = kind, t = clock() }
end
local function pump()
	if not buffered then
		return
	end
	if clock() - buffered.t > 0.38 or not able() then
		buffered = nil
		return
	end
	if A.TIRING[buffered.kind] and A.spent() then
		return -- it waits its short while, in case the breath comes back
	end
	if buffered.kind == "roll" then
		if not roll() then
			buffered = nil
		end
	elseif clock() >= act.busy then
		local k = buffered.kind
		buffered = nil
		Do[k]()
	end
end

local function guard(on)
	wantGuard = on
	if on then
		return
	end
	if guarding or A.planted then
		send("guard", false)
	end
	if guarding then
		Rigs.stop(char, 0.12)
	end
	guarding, A.planted = false, false
end

------------------------------------------------------------------- interact
local near
local function findNear()
	near = nil
	if not able() then
		return
	end
	local bd = 12
	for _, i in CS:GetTagged("Interact") do
		local d = (i.Position - root.Position).Magnitude
		local mine = i:GetAttribute("For")
		if d < bd and (not mine or mine == me.UserId) then
			near, bd = i, d
		end
	end
end
local function use()
	if Hud.modal == "shrine" then
		Hud.closeShrine()
	elseif near and able() and not Hud.modal and near:GetAttribute("Kind") == "hall" then
		local id = near:GetAttribute("Talk")
		faceNow(unit(flat(near.Position - root.Position)))
		Audio.play("coin", nil, 0.7)
		if D.Folk[id] or not D.Stations[id] then
			Hud.talk(id)
		elseif D.Stations[id].act then
			send(table.unpack(D.Stations[id].act))
			if D.Stations[id].act[1] == "try" then
				Audio.play("metal", nil, 0.8, 0.6)
			end
		else
			Hud.open[D.Stations[id].open]()
		end
	elseif (me:GetAttribute("Downed") or 0) > 0 and #Players:GetPlayers() == 1 then
		send("giveup")
	elseif near and able() and not Hud.modal then
		if near:GetAttribute("Kind") ~= "weapon" then
			faceNow(unit(flat(near.Position - root.Position)))
		end
		send("interact", near)
	end
end

------------------------------------------------------------------- input actions
local playing
local ctx = Instance.new("InputContext")
ctx.Name = "BelltideInput"
do
	-- PlayerGui throws away loose children on every respawn, so the bindings live in a gui that is kept
	local keep = Instance.new("ScreenGui")
	keep.Name, keep.ResetOnSpawn = "BelltideControls", false
	keep.Parent = me:WaitForChild("PlayerGui")
	ctx.Parent = keep
end
local K = Enum.KeyCode
local function action(name, keys, down, up)
	local a = Instance.new("InputAction")
	a.Name, a.Type = name, Enum.InputActionType.Bool
	for _, k in keys do
		local b = Instance.new("InputBinding")
		b.KeyCode = k
		b.Parent = a
	end
	a.Pressed:Connect(function()
		if not UIS:GetFocusedTextBox() then
			Hud.did(name)
			down()
		end
	end)
	if up then
		a.Released:Connect(up)
	end
	a.Parent = ctx
	return a
end
A.Light = action("Light", { K.MouseLeftButton, K.ButtonR1 }, function() want("light") end)
A.Heavy = action("Heavy", { K.MouseRightButton, K.ButtonR2 }, function()
	A.heavyDown = true
	if guarding and UIS.PreferredInput == Enum.PreferredInput.Gamepad and clock() > (A.counterT or 0) then
		Hud.did("Art")
		want("art") -- L1 + R2
	else
		want("heavy")
	end
end, function()
	A.heavyDown = false
end)
A.Swap = action("Swap", { K.Z, K.DPadLeft }, function()
	if Hud.relicChoice and UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		Hud.relicChoice(1)
	else
		want("swap")
	end
end)
A.Art = action("Art", { K.X }, function() want("art") end)
A.Roll = action("Roll", { K.Q, K.LeftControl, K.ButtonB }, function()
	if Hud.modal == "shrine" then
		Hud.closeShrine()
	elseif Hud.modal == "talk" then
		Hud.closeTalk()
	elseif Hud.modal == "panel" then
		Hud.closePanel()
	elseif Hud.modal == "reward" then
		Hud.later()
	else
		want("roll")
	end
end)
A.Skill = action("Skill", { K.C, K.ButtonL2 }, function() want("skill") end)
A.Ult = action("Ult", { K.V, K.DPadUp }, function()
	if Hud.relicChoice and UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		Hud.relicChoice(2)
	else
		A.ultDown = true
		want("ult")
	end
end, function()
	A.ultDown = false
end)
A.Flask = action("Flask", { K.R, K.ButtonX }, function() want("flask") end)
A.Guard = action("Guard", { K.F, K.ButtonL1 }, function() guard(true) end, function() guard(false) end)
A.Interact = action("Interact", { K.E, K.ButtonY }, use)
A.Lock = action("Lock", { K.T, K.MouseMiddleButton, K.ButtonR3 }, function()
	if lock then
		setLock(nil)
	elseif able() then
		local m = acquire()
		if m then
			setLock(m)
		else
			yaw = math.atan2(-root.CFrame.LookVector.X, -root.CFrame.LookVector.Z)
		end
	end
end)
action("Sprint", { K.LeftShift, K.ButtonL3 }, function()
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		sprinting = not sprinting
	else
		sprinting = true
	end
	send("sprint", sprinting)
end, function()
	if UIS.PreferredInput ~= Enum.PreferredInput.Gamepad then
		sprinting = false
		send("sprint", false)
	end
end)
UIS.JumpRequest:Connect(function()
	local t = clock()
	if t - (A.jumpAsk or -9) > 0.1 then -- a held button asks again every frame. Only a new press counts
		A.jumpT = t
	end
	A.jumpAsk = t
end)
-- a flick to one side takes the next foe on that side
function A.flick(side)
	local t = clock()
	if t - (A.flickT or -9) < 0.25 then
		return
	end
	local m = beside(side)
	if m then
		A.flickT = t
		setLock(m)
	end
end
action("Map", { K.M, K.ButtonSelect }, Hud.toggleMap)
action("Sheet", { K.Tab }, function()
	if Hud.modal == "panel" then
		Hud.closePanel()
	elseif not Hud.modal then
		Hud.sheet()
	end
end)
action("SkipStep", { K.N }, function()
	if Hud.lessonOn then
		send("lessonSkip")
	end
end)
action("Debug", { K.P, K.F2 }, function()
	if Hud.modal == "panel" then
		Hud.closePanel()
	elseif me:GetAttribute("Dev") and not Hud.modal then
		Hud.debug()
	end
end)
-- mark whatever the player is looking at for the whole party
local markRay = RaycastParams.new()
markRay.FilterType = Enum.RaycastFilterType.Exclude
local function mark()
	if not root or not playing() then
		return
	end
	if (me:GetAttribute("Downed") or 0) > 0 then
		send("mark")
		return
	end
	local cf = cam.CFrame
	local best, bd = nil, math.cos(math.rad(5))
	local function look(inst, pos, reach)
		local to = pos - cf.Position
		local k = to.Unit:Dot(cf.LookVector)
		if k > bd and to.Magnitude < reach then
			best, bd = inst, k
		end
	end
	if aliveFoe(lock) then
		best = lock
	else
		for _, m in foes() do
			local r = aliveFoe(m)
			if r then
				look(m, r.Position, 300)
			end
		end
		for _, i in CS:GetTagged("Interact") do
			if i:GetAttribute("For") then
				continue
			end
			look(i, i.Position, 220)
		end
	end
	if best then
		send("mark", nil, best)
		return
	end
	markRay.FilterDescendantsInstances = { char, workspace:FindFirstChild("Vfx"), workspace:FindFirstChild("Scenery") }
	local h = workspace:Raycast(cf.Position + cf.LookVector * dist, cf.LookVector * 650, markRay)
	if h then
		send("mark", h.Position)
	end
end
A.Item = action("Item", {}, function() want("item", Hud.pouchAt or 1) end)
A.Mark = action("Mark", { K.G }, mark)
for i, k in { { K.One }, { K.Two }, { K.Three, K.DPadRight } } do
	action("Relic" .. i, k, function()
		if Hud.relicChoice then
			Hud.relicChoice(i)
		elseif i == 3 and UIS.PreferredInput == Enum.PreferredInput.Gamepad then
			Hud.did("Mark")
			mark()
		elseif playing() and not Hud.modal then
			want("item", i)
		end
	end)
end

action("Reroll", { K.Four, K.DPadDown }, function()
	if Hud.reroll then
		Hud.reroll()
	elseif Hud.lessonOn then
		send("lessonSkip")
	elseif UIS.PreferredInput == Enum.PreferredInput.Gamepad and playing() and not Hud.modal then
		want("item", 1)
	end
end)

local stick = Vector2.zero
UIS.InputChanged:Connect(function(io, gp)
	if io.KeyCode == K.Thumbstick2 then
		local v = Vector2.new(io.Position.X, io.Position.Y)
		stick = if v.Magnitude > 0.15 then v else Vector2.zero
		if math.abs(v.X) < 0.35 then
			A.flicked = false
		elseif lock and not A.flicked and math.abs(v.X) > 0.7 then
			A.flicked = true -- once, until the stick has come back
			A.flick(math.sign(v.X))
		end
	elseif io.UserInputType == Enum.UserInputType.MouseWheel and not gp then
		if lock then
			local m = clock() - (A.wheelT or 0) > 0.12 and (beside(if io.Position.Z > 0 then 1 else -1) or acquire(lock))
			A.wheelT = clock() -- a trackpad sends one push as a long row of small ones
			if m then
				setLock(m)
			end
		else
			zoom = math.clamp(zoom - io.Position.Z * 1.6, 7, 22)
		end
	end
end)
local dragging
UIS.TouchStarted:Connect(function(io, gp)
	if not gp and io.Position.X > cam.ViewportSize.X * 0.4 then
		dragging = io
		A.swipe, A.swiped = 0, false
	end
end)
UIS.TouchMoved:Connect(function(io)
	if io == dragging and not Hud.modal then
		if lock then -- with a foe held the same thumb picks the next one
			A.swipe += io.Delta.X
			if math.abs(A.swipe) > 55 and not A.swiped then -- once for each time the thumb comes down
				A.flick(math.sign(A.swipe))
				A.swiped = true
			end
			return
		end
		yaw -= io.Delta.X * 0.0065
		pitch = math.clamp(pitch - io.Delta.Y * 0.005, -1.2, 0.65)
	end
end)
UIS.TouchEnded:Connect(function(io)
	if io == dragging then
		dragging = nil
	end
end)
local function touchSetup()
	local b = Hud.touch()
	if b and not A.touched then
		A.touched = true
		for name, btn in b do
			if A[name] then
				local i = Instance.new("InputBinding")
				i.UIButton = btn
				i.Parent = A[name]
			end
		end
	end
end
touchSetup()
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(touchSetup)

------------------------------------------------------------------- movement (before physics)
local lift = { v = Vector3.zero, t0 = 0, stop = 0 }
A.Climb = Safe.part(script.Parent, "Climb", { "step", "other" })
A.Wild = Safe.part(script.Parent, "Wild", { "pin", "clear", "attach" })
RunService.PreSimulation:Connect(function(dt)
	if not root or not root.Parent then
		return
	end
	local t = clock()
	local me_ = Rigs.live[char]
	A.Stride.read(hum)
	if not able() then
		A.Stride.halt(hum)
		if me_ then
			me_.rig.want = nil
		end
		hum.WalkSpeed = 0
		drive.Enabled = false
		guarding, buffered = false, nil
		return
	end
	if A.Wild.pin(root, hum, align, drive) then
		A.Stride.halt(hum)
		if me_ then
			me_.rig.want = nil
		end
		buffered, guarding = nil, false
		return
	end
	-- when the ground was last under these feet. Going up is a jump, whatever the floor says
	local rising = hum:GetState() == Enum.HumanoidStateType.Jumping or hum.FloorMaterial == Enum.Material.Air and root.AssemblyLinearVelocity.Y > 8 or t < lift.stop or A.Climb.on or Dream.glide.on
	if rising then
		A.footT = -9
	elseif hum.FloorMaterial ~= Enum.Material.Air then
		A.footT = t
	end
	-- a roll or a blow is not cut short by a jump: the press waits a moment for the end of it. It also reaches back to an edge only just left
	local bound = t < act.busy - 0.03 or guarding
	if bound ~= (A.bound or false) and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
		A.bound = bound
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not bound)
	end
	local leapt = false
	if rising and not bound then
		A.jumpT = nil -- already on the way up. On the way down it is kept for the landing
	elseif A.jumpT and not bound and not A.bound and t - A.jumpT < 0.3 and t - (A.footT or -9) < 0.1 and not Hud.modal then
		A.jumpT = nil
		act.busy = math.min(act.busy, t)
		hum.JumpHeight = if sprinting and not A.spent() then 9.5 else 8
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		A.footT, A.leapT, leapt = -9, t, true
	end
	if not leapt then -- the body has to leave the ground first; a blow asked for with it follows in the air
		pump()
	end
	if act.can and A.heavyDown and t < act.busy and t - act.t0 > 0.2 then
		A.hold()
	elseif act.charging and (not A.heavyDown or t - act.charging > 1.9) then
		A.release()
	end
	if A.blast then
		local held = t - act.t0
		if A.blast ~= act.t0 then
			A.blast = nil
		elseif held > Clips.Bash.wind and (not A.ultDown or held > Clips.Bash.wind + D.Blast.full + 0.25) then
			A.loose()
		elseif hum.FloorMaterial == Enum.Material.Air and root.AssemblyLinearVelocity.Y < -4 then -- he hangs in the air meanwhile
			root.AssemblyLinearVelocity = V3(root.AssemblyLinearVelocity.X * 0.9, -4, root.AssemblyLinearVelocity.Z * 0.9)
		end
	end
	if guarding and A.spent() then
		guarding, A.planted = false, false
		send("guard", false)
		Rigs.stop(char, 0.15)
	end
	if wantGuard and not guarding and not leapt and t >= act.busy and not Hud.modal and not A.spent() then
		guarding = true
		send("guard", true)
		if A.planted then
			send("plant")
		end
		Rigs.play(char, if A.planted then "Brace" else "Guard", 1, 0)
	end
	local busy = t < act.busy
	-- a long run gathers pace; a fight or a turn on the spot loses it
	local spent = me:GetAttribute("Spent") == true
	local rushing = sprinting and not spent
	A.surge = if rushing and not busy and not lock and not Hud.modal and A.Stride.raw.Magnitude > 0.6 then math.min(1, (A.surge or 0) + dt * 0.9) else math.max(0, (A.surge or 0) - dt * 3)
	local ranger = (if me:GetAttribute("Hero") == "Ranger" then 1.08 else 1) * (me:GetAttribute("Fleet") or 1)
	local auto = UIS.PreferredInput == Enum.PreferredInput.Touch and not lock and A.Stride.raw.Magnitude > (if A.auto then 0.8 else 0.95)
	if auto ~= (A.auto or false) then
		A.auto = auto
		sprinting = auto
		send("sprint", auto)
	end
	-- on a pad the sprint is a switch: standing still puts it out again, so the next one is a new start
	A.restT = if A.Stride.raw.Magnitude > 0.1 then 0 else (A.restT or 0) + dt
	if sprinting and A.restT > 0.3 and UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		sprinting = false
		send("sprint", false)
	end
	local top = (if Hud.modal then 0 elseif guarding then D.Move.guard * (if A.planted then D.Plant.walk else 1) elseif busy then D.Move.busy elseif rushing then D.Move.sprint + (D.Move.surge - D.Move.sprint) * (A.surge or 0) elseif spent then D.Move.walk * D.Stamina.slow else D.Move.walk) * ranger * (if me:GetAttribute("Fast") then 4 else 1)
	hum.JumpHeight = if (busy or guarding or Hud.modal) and t - (A.leapT or -9) > 0.1 then 0 elseif rushing then 9.5 else 8

	-- facing
	local lr = aliveFoe(lock)
	local move = A.Stride.raw
	local face
	if busy then
		if act.target and act.target.Parent and act.clip ~= "Roll" and (act.charging or t - act.t0 < 0.3) then
			face = unit(flat(act.target.Position - root.Position))
		end
	elseif guarding then
		face = if lr then unit(flat(lr.Position - root.Position)) else lookFlat()
	elseif lr and not rushing then
		face = unit(flat(lr.Position - root.Position))
	elseif move.Magnitude > 0.1 then
		face = move.Unit
	end
	if face and face.Magnitude > 0.5 and not Dream.glide.on and not A.Climb.on then
		if busy then
			align.CFrame, align.Responsiveness = CFrame.lookAlong(Vector3.zero, face), 50
		else
			align.CFrame, align.Responsiveness = CFrame.lookAlong(Vector3.zero, A.Stride.turn(dt, root, face, A.Stride.v.Magnitude)), 90
		end
	end
	if busy or Dream.glide.on or A.Climb.on then
		A.Stride.idle = true
	end

	-- lunges, rolls, knockback
	local v
	if t - push.t0 < push.dur then
		local k = (t - push.t0) / push.dur
		v = push.v * (if push.kind == "roll" then 1.05 - 0.6 * k * k elseif push.kind == "yank" then 1 else (1 - k) ^ 1.5)
		if push.kind == "yank" and push.to then -- brakes as it arrives, and stands still for what is left of the pull
			local left = flat(push.to - root.Position):Dot(push.v.Unit) - push.stop
			v = push.v.Unit * math.clamp(left * 14, 0, push.v.Magnitude)
		end
	elseif busy and act.steps then
		local ct = (t - act.t0) * act.rate
		for _, s in act.steps do
			if ct >= s[1] and ct <= s[2] then
				local dir = act.dir or flat(root.CFrame.LookVector).Unit
				local sp = s[3] * act.rate
				-- do not run through the target
				if act.target and act.target.Parent then
					local gap = flat(act.target.Position - root.Position).Magnitude
					local stopAt = 3.2 + act.target.Size.X * 0.9
					if gap < stopAt then
						sp = 0
					elseif s[3] < 40 then
						sp = math.clamp((gap - stopAt) / ((s[2] - s[1]) / act.rate), 0, sp * 2.4) -- magnetism closes small gaps
					end
				end
				v = dir * sp
			end
		end
		v = v or Vector3.zero
	elseif busy and act.clip ~= "Drink" and act.clip ~= "Roll" then
		v = nil
	end
	-- wind stones: thrown up a cliff, steering a little on the way
	if t > lift.stop then
		for _, u in CS:GetTagged("Updraft") do
			local gap = root.Position - u.Position
			if math.abs(gap.Y) < 6 and flat(gap).Magnitude < 7 then
				lift.v, lift.t0, lift.stop = u:GetAttribute("Push") or Vector3.zero, t, t + 6
				hum:ChangeState(Enum.HumanoidStateType.Freefall)
				root.AssemblyLinearVelocity = V3(0, u:GetAttribute("Power") or 120, 0)
				Audio.play("swing", root, 0.6, 1)
				Vfx.emit("glow", root.Position, 20, D.Colors.sea, 1.4)
				break
			end
		end
	elseif t - lift.t0 > 0.5 and hum.FloorMaterial ~= Enum.Material.Air then
		lift.stop = 0
	end
	if t < lift.stop then
		v = lift.v + move * 14
	end
	local held = A.Climb.step(dt, root, hum, align, move, inRun() and not v and not busy and not guarding and not Hud.modal and not me:GetAttribute("Dream"), send)
	v = held or v
	-- the way in: from the bridge in the sky down to the island
	A.dive = 0
	if me:GetAttribute("Dream") and not Hud.modal then
		local fly, dive = Dream.fly(dt, root, hum, align, cam.CFrame.LookVector, move, send)
		if fly then
			v = fly
			A.dive = 1 + dive
			act.busy, act.steps, buffered = t + 0.06, nil, nil
		end
	end
	drive.Enabled = v ~= nil
	if v then
		drive.PlaneVelocity = Vector2.new(v.X, v.Z)
	end
	A.Stride.step(dt, root, hum, top, v ~= nil, hum.FloorMaterial == Enum.Material.Air)
	if me_ then
		me_.rig.want = if v then flat(v) else A.Stride.ask
		A.Steps.watch(dt, char, root, me_.rig, rushing and move.Magnitude > 0.6 and not busy)
	end

	-- the head follows the view
	local e = me_
	if e then
		local rl = root.CFrame:VectorToObjectSpace(cam.CFrame.LookVector)
		local ly = math.deg(math.atan2(-rl.X, -rl.Z))
		if math.abs(ly) > 110 then
			ly = 0
		end
		local r = e.rig
		r.lookYaw += (math.clamp(ly, -55, 55) - r.lookYaw) * math.min(1, dt * 7)
		r.lookPitch += (math.clamp(math.deg(math.asin(math.clamp(rl.Y, -1, 1))), -25, 30) - r.lookPitch) * math.min(1, dt * 7)
	end
end)

------------------------------------------------------------------- camera
local camRay = RaycastParams.new()
camRay.FilterType = Enum.RaycastFilterType.Include
local function subject()
	if spectating then
		for _, p in Players:GetPlayers() do
			if p ~= me and p:GetAttribute("Alive") and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
				return p.Character.HumanoidRootPart
			end
		end
	end
	return root
end
local bars = {}
do
	local g = Instance.new("ScreenGui")
	g.Name, g.IgnoreGuiInset, g.DisplayOrder, g.ResetOnSpawn = "Letterbox", true, 4, false
	g.Parent = me.PlayerGui
	for i = 0, 1 do
		local f = Instance.new("Frame")
		f.BackgroundColor3, f.BorderSizePixel = Color3.new(), 0
		f.AnchorPoint, f.Position = Vector2.new(0, i), UDim2.fromScale(0, i)
		f.Size = UDim2.fromScale(1, 0)
		f.Parent = g
		bars[i + 1] = f
	end
end
local letter = 0
local tour = 0
local acc = 0
function playing()
	local ph = state:GetAttribute("Phase")
	return (ph == "day" or ph == "final") and me:GetAttribute("Ready") == true and (root ~= nil or spectating) or me:GetAttribute("Test") == true and root ~= nil or inHall()
end
function inHall()
	return me:GetAttribute("Hall") == true and root ~= nil
end
function inRun()
	return playing() and not inHall()
end
function inDream() -- out with the party: the training yard and a memory hear nothing of the night
	return inRun() and me:GetAttribute("Test") ~= true
end

-- a giant that steps between the eye and the hero turns to glass, so nobody fights blind
local ghost = { k = 0 }
function A.ghost(dt, eye, at)
	local ref = RS:FindFirstChild("BossRef")
	local m = ref and ref.Value
	if m ~= ghost.m then
		ghost.m, ghost.parts, ghost.k = m, nil, 0
	end
	local r = m and m:FindFirstChild("HumanoidRootPart")
	if not r or m:GetScale() < 1.5 then
		return
	end
	local to = at - eye
	local along = (r.Position - eye):Dot(to.Unit)
	local miss = flat(r.Position - (eye + to.Unit * along)).Magnitude
	local want = if along > 0 and along < to.Magnitude + 1 and miss < 2.6 * m:GetScale() then 1 else 0
	local k = ghost.k + math.clamp(want - ghost.k, -dt * 4, dt * 5)
	if k == ghost.k then
		return
	end
	ghost.k = k
	if not ghost.parts then
		ghost.parts = {}
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.95 then
				table.insert(ghost.parts, p)
			end
		end
	end
	for _, p in ghost.parts do
		p.LocalTransparencyModifier = 0.9 * k
	end
end

RunService:BindToRenderStep("BelltideCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local play = playing() and Hud.modal ~= "title"
	local t = clock()
	local free = Hud.modal ~= nil and Hud.modal ~= "sleep" or not play
	UIS.MouseBehavior = if free then Enum.MouseBehavior.Default else Enum.MouseBehavior.LockCenter
	UIS.MouseIconEnabled = free
	local cf
	local wantFov = 70
	if not play then
		-- slow drift around the island behind the menus
		tour += dt * 0.035
		local c = D.Hall.origin + V3(-8, 52, 20)
		local a = 1.05 + 0.5 * math.sin(tour)
		cf = CFrame.lookAt(c + V3(math.cos(a) * 235, 2 + 14 * math.sin(tour * 1.7), math.sin(a) * 235), c)
		focus = c
		wantFov = 62
	else
		local sub = subject()
		local lr = aliveFoe(lock)
		if lock and (not lr or (lr.Position - sub.Position).Magnitude > 220) then
			local was = lock
			setLock(acquire(was, 34))
			lr = aliveFoe(lock)
		end
		if not free then
			local d = UIS:GetMouseDelta()
			local s = 0.0042 * UserSettings():GetService("UserGameSettings").MouseSensitivity
			yaw -= d.X * s + (if lr then 0 else stick.X * math.abs(stick.X) * dt * 3.4)
			pitch = math.clamp(pitch - d.Y * s + stick.Y * math.abs(stick.Y) * dt * 2.2, -1.25, 0.7)
		end
		local going = sub.AssemblyLinearVelocity
		local far, wide = A.Eye.pace(dt, flat(going).Magnitude, if sub == root then A.surge or 0 else 0) -- the eye falls back and sinks as a sprint builds
		local head = sub.Position + V3(0, 2.3 - 0.8 * A.Eye.run, 0)
		local wantDist = zoom + far + (if (A.dive or 0) > 0 then 4 else 0)
		local bossRef = RS:FindFirstChild("BossRef")
		local giant = bossRef and bossRef.Value and bossRef.Value:FindFirstChild("HumanoidRootPart")
		if giant then
			A.giantT, A.giantS = t, bossRef.Value:GetScale()
		end
		if not lr and t - (A.giantT or -99) < 4 then
			wantDist = math.max(wantDist, 9 + 3.2 * A.giantS)
		end
		if lr then
			local to = lr.Position - head
			local big = lock:GetScale()
			local wy = math.atan2(-to.X, -to.Z)
			local wp = math.clamp(math.atan2(to.Y, flat(to).Magnitude) - 0.2, -0.7, 0.3)
			local k = 1 - math.exp(-dt * 9)
			yaw += ((wy - yaw + math.pi) % (2 * math.pi) - math.pi) * k
			pitch += (wp - pitch) * k
			wantDist = math.max(zoom, 11 + 3.6 * big)
			head += V3(0, 0.7 * big, 0)
		end
		local crowd = 0
		if not lr and root then
			for _, m in foes() do
				local r = aliveFoe(m)
				local d = r and (r.Position - root.Position).Magnitude or 99
				if d < 18 then
					crowd = math.max(crowd, (1 - math.max(d - 9, 0) / 9) * (if m:GetScale() > 1.15 then 1 else 0.6))
				end
			end
		end
		A.crowd = (A.crowd or 0) + (crowd - (A.crowd or 0)) * (1 - math.exp(-dt * 3))
		wantDist += 4.5 * A.crowd -- step back and up, so whoever is in front is not hidden behind the player
		head += V3(0, 1.7 * A.crowd, 0)
		A.Eye.focus = focus
		local at = A.Eye.follow(dt, head, going, lr ~= nil or (A.dive or 0) > 0 or free)
		focus = A.Eye.focus
		local w = weapon()
		local rot = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
		local side = if w.kind ~= "melee" and not lr then 2.4 else 0
		local pivot = at + rot.RightVector * side
		camRay.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Hall") and workspace.Hall:FindFirstChild("Shell") }
		pivot = A.Eye.clear(sub.Position + V3(0, 1.4, 0), pivot, camRay)
		A.Eye.dist = dist
		dist = A.Eye.room(dt, pivot, -rot.LookVector, wantDist, camRay)
		A.dip = (A.dip or 0) * math.exp(-dt * 9)
		cf = CFrame.new(pivot - rot.LookVector * dist - V3(0, A.dip, 0)) * rot
		Scenery.clear(dt, cf.Position, pivot)
		A.ghost(dt, cf.Position, pivot)
		wantFov = 70 + 11 * (A.dive or 0) + wide
		if char then
			local fade = if spectating then 0 else math.clamp((5 - dist) / 2.5, 0, 1)
			if fade ~= A.fade then
				A.fade = fade
				for _, p in char:GetDescendants() do
					if p:IsA("BasePart") or p:IsA("Decal") then
						p.LocalTransparencyModifier = fade
					end
				end
			end
		end
		Hud.crosshair(w.kind ~= "melee" and not lock and not free)
		-- lean in on whoever is speaking
		local who = Hud.talking and workspace.Hall:FindFirstChild("Folk") and workspace.Hall.Folk:FindFirstChild(Hud.talking)
		A.talk = (A.talk or 0) + ((if who then 1 else 0) - (A.talk or 0)) * (1 - math.exp(-dt * 6))
		if who then
			local r = who.HumanoidRootPart.CFrame
			A.talkCf = CFrame.lookAt(r * V3(2.6, 2.1, -8.2), r * V3(-0.9, 0.9, 0))
		end
		if A.talk > 0.01 and A.talkCf then
			cf = cf:Lerp(A.talkCf, A.talk)
			wantFov = 70 - 18 * A.talk
		end
		if Hud.fit.on then -- at the mirror
			cf, wantFov = Hud.fit.view()
		end
		if cine then
			local r = cine.model and cine.model:FindFirstChild("HumanoidRootPart")
			if t > cine.stop + (if cine.at then 0.4 else 0) or not r and not cine.at then
				cine = nil
			elseif cine.at then
				local k = math.min(1, (t - cine.t0) / 0.5)
				local p0 = cine.from.Position
				cf = cine.from:Lerp(CFrame.lookAt(p0 + V3(0, 3 * k, 0), cine.at + V3(0, 5, 0)), k * k * (3 - 2 * k))
				wantFov = 58
			else
				local s = cine.model:GetScale()
				local k = (t - cine.t0) / (cine.stop - cine.t0)
				local dir = CFrame.Angles(0, 0.35 - 0.5 * k, 0) * r.CFrame.LookVector
				cf = CFrame.lookAt(r.Position + dir * (13 - 2.5 * k) * s + V3(0, 0.3 * s, 0), r.Position + V3(0, 1.1 * s, 0))
				wantFov = 56
			end
		end
	end
	letter += ((if cine then 0.1 else 0) - letter) * math.min(1, dt * 7)
	bars[1].Size, bars[2].Size = UDim2.fromScale(1, letter), UDim2.fromScale(1, letter)
	-- shake and punch
	if A.shove then
		local q = A.shove
		q.t += dt
		local k = math.min(q.t / 0.045, 1) * math.exp(-q.t * 9)
		cf *= CFrame.new(q.dir * k * q.amt)
		if q.t > 0.6 then
			A.shove = nil
		end
	end
	local s = math.clamp((shakeEnd - t) / shakeLen, 0, 1)
	if s > 0 then
		local a = shakeAmt * s * s
		cf *= CFrame.new(math.noise(t * 22, 1) * a * 1.4, math.noise(t * 22, 7) * a * 1.4, 0) * CFrame.Angles(math.noise(t * 25, 3) * a * 0.06, math.noise(t * 25, 5) * a * 0.06, math.noise(t * 25, 9) * a * 0.09)
	else
		shakeAmt = 0
	end
	if Dream.view then
		cf, wantFov, fov, kick = Dream.view.cf, Dream.view.fov, Dream.view.fov, 0
	end
	fov += (wantFov - fov) * (1 - math.exp(-dt * 6))
	kick *= math.exp(-dt * 11)
	cam.FieldOfView = math.clamp(fov - kick, 30, 100)
	cam.CFrame, cam.Focus = cf, if Dream.view then cf else CFrame.new(focus)
end)

------------------------------------------------------------------- slow loop: menus, prompts, scenery
RunService.PreRender:Connect(function(dt)
	Hud.step(dt)
	Scenery.step(dt, if root and playing() then root.Position else cam.CFrame.Position)
	acc += dt
	if acc > 0.1 then
		acc = 0
		-- the white floor of cloud exists only for those standing above it
		A.Wild.clear(root, cam)
		local high = cam.CFrame.Position.Y > 330 and cam.CFrame.Position.Z < -8200
		if high ~= A.high and workspace:FindFirstChild("Spire") then
			A.high = high
			for _, p in workspace.Spire:GetChildren() do
				if p.Name == "Cloud" then
					p.LocalTransparencyModifier = if high then 0 else 1
				end
			end
		end
		findNear()
		Hud.prompt(if Hud.modal then nil else near)
		if Hud.modal == "shrine" and near == nil then
			Hud.closeShrine()
		end
		local m = state:GetAttribute("Music") or "menu"
		local st = state:GetAttribute("Stage") or 0
		if me:GetAttribute("Hall") or me:GetAttribute("Test") then
			m = if me:GetAttribute("Hall") and workspace:FindFirstChild("HubRooms") then D.Hub.music else "menu"
		end
		if m:find("explore") and (st == 1 or st == 3) then
			m = "tide"
		end
		Audio.music(m)
	end
end)

------------------------------------------------------------------- footsteps
Rigs.onStep = function(m, r, speed, side, at, hard)
	local d = (r.Position - cam.CFrame.Position).Magnitude
	if d > 90 then
		return
	end
	local s = m:GetScale()
	if s > 1.9 then
		Vfx.emit("smoke", r.Position - V3(0, 2.6 * s, 0), 3, Color3.fromRGB(170, 160, 150), 0.8)
		Vfx.shake(0.1 * (1 - d / 90), 0.15)
		Audio.play("rock", r, 0.7, 0.25)
	else
		local v = r.AssemblyLinearVelocity
		A.Steps.step(m, r, side, at, flat(v).Magnitude, hard, m == char)
	end
end
Rigs.onHop = function(m, r, speed)
	if m:GetScale() <= 1.9 then
		A.Steps.hop(m, r, speed, m == char)
	end
end
Rigs.onLand = function(m, r, v)
	local hard = A.Steps.fall(m, r, v, m == char)
	if m == char then -- the view dips with the knees
		A.dip = math.max(A.dip or 0, 0.22 + 0.9 * hard)
		if hard > 0.35 then
			A.Stride.land(0.3 * hard)
			Vfx.shake(0.25 * hard, 0.18)
		end
	end
end

------------------------------------------------------------------- effects from the server
local function posOf(m)
	local r = m and m:FindFirstChild("HumanoidRootPart")
	return r and r.Position, r
end
function Fx.anim(m, clip, rate, hold)
	if m then
		Rigs.play(m, clip, rate, hold)
		if clip ~= "" then
			swingFx(m, clip, rate, hold)
			A.Blow.voice(m, clip)
			if m:GetAttribute("Beast") and clip ~= "Spent" then
				A.Blow.beast(m, clip)
				return
			end
			if clip == "Spent" then
				A.Blow.spent(m)
			elseif clip == "Rally" then
				A.Blow.rally(m)
			end
			if clip == "Roar" or clip == "Call" or clip == "Drown" then
				local p, r = posOf(m)
				task.delay(0.75 / rate, function()
					Audio.play(if m:GetAttribute("Boss") then "roarBig" else "roar", r)
					Vfx.shake(0.7 * math.clamp(1 - (p - cam.CFrame.Position).Magnitude / 160, 0, 1), 1)
				end)
			end
		end
	end
end
function Fx.arrive(cf)
	yaw, pitch, dist = math.atan2(-cf.LookVector.X, -cf.LookVector.Z), -0.12, zoom
	focus = cf.Position + V3(0, 5, 0)
	lock = nil
	act.busy, act.stun = 0, 0
	spectating = false
	Hud.reticle(nil)
end
function Fx.snap(cf)
	if char then
		char:PivotTo(cf + V3(0, 3.2, 0))
		yaw, pitch = math.atan2(-cf.LookVector.X, -cf.LookVector.Z), -0.18
		focus = cf.Position + V3(0, 5, 0)
		align.CFrame = cf.Rotation
	end
end
function Fx.heal(r, n)
	if r then
		Vfx.emit("glow", r.Position, 16, Color3.fromRGB(150, 236, 150), 1.1)
		if r == root then
			Hud.number(r.Position + V3(0, 2, 0), "+" .. n, 24, Color3.fromRGB(150, 236, 150))
			Audio.play("shimmer", nil, 1.2, 0.4)
		end
	end
end
function Fx.mark(plr, kind, label, pos, target)
	if plr and inDream() then
		Hud.mark(plr.Name, plr, kind, label, pos, target)
		Audio.play("shimmer", nil, if kind == "help" then 0.7 else 1.5, 0.5)
	end
end
function Fx.downed(c, name)
	if not inRun() or c ~= char and not inDream() then
		return
	end
	if c == char then
		setLock(nil)
		Vfx.shake(0.8, 0.5)
		Audio.play("bell2", nil, 0.6, 1.2)
	else
		Hud.note(name .. " is sinking. Strike them to raise them", D.Colors.blood)
		local q, r = Players:GetPlayerFromCharacter(c), c and c:FindFirstChild("HumanoidRootPart")
		if q and r then
			Hud.mark("down" .. q.Name, q, "help", "Strike to raise", r.Position, r, 30)
		end
	end
end
function Fx.revive(c)
	Rigs.stop(c, 0.25)
	if c then
		Hud.unmark("down" .. c.Name)
	end
	local p = posOf(c)
	if p then
		Vfx.boom(p - V3(0, 2.5, 0), 9, D.Colors.gold, "arrive")
	end
	if c == char then
		act.busy, act.stun = 0, 0
	end
end
function Fx.perfect()
	Scenery.pulse = 1
	A.Blow.perfect(char, root)
	Hud.number(root.Position + V3(0, 3, 0), "PERFECT", 24, D.Colors.sea)
end
function Fx.parry(pos, c)
	A.Blow.parry(pos, c, c == char)
	if c == char then
		guarding = false
	end
end
function Fx.block(pos, c)
	A.Blow.block(pos, c, c == char)
end
function Fx.struck(clip, len, kb, frac)
	if Hud.modal == "reward" then -- no time for this now
		Hud.later()
	end
	if not root then
		return
	end
	if clip then
		Rigs.play(char, clip, if clip == "Knockdown" then 1.25 elseif clip == "Stagger" then 1.9 else 1, 0)
		act.busy, act.stun, act.steps, act.target, act.clip = clock() + len, clock() + len * 0.7, nil, nil, clip
		act.t0, act.charging, act.can = clock(), nil, nil
		guarding, buffered = false, nil
	end
	push.v, push.t0, push.dur, push.kind = kb, clock(), if clip == "Knockdown" then 0.5 else 0.22, "kb"
	Hud.hurt(frac)
	A.Blow.struck(char, root, kb, frac, clip)
end
Fx.chain = function(from, to)
	if from then
		Vfx.chain(from, to)
	end
end
Fx.vanish = function(m, dur, color)
	if m then
		Vfx.vanish(m, dur, color)
	end
end
function Fx.yank(to, stop) -- hauled in on a chain
	if not root then
		return
	end
	local d = flat(to - root.Position)
	local far = math.max(0, d.Magnitude - stop)
	guarding, buffered = false, nil
	act.busy = clock() + 0.45
	if far > 1 then
		push.v, push.t0, push.dur, push.kind = d.Unit * math.min(far / 0.34, 170), clock(), math.max(0.42, far / 170 + 0.12), "yank"
		push.to, push.stop = to, stop
	end
	Vfx.shake(0.6, 0.3)
end
function Fx.hurt(r)
	if r and r ~= root then
		Vfx.emit("spark", r.Position, 8, D.Colors.blood, 0.8)
	end
end
Fx.boom, Fx.comet, Fx.geyser, Fx.bell, Fx.arrows, Fx.tide, Fx.zap, Fx.burst = Vfx.boom, Vfx.comet, Vfx.geyser, Vfx.bell, Vfx.arrows, Vfx.tide, Vfx.zap, Vfx.burst
Fx.blast, Fx.refuge, Fx.song, Fx.take = Vfx.blast, Vfx.refuge, Vfx.song, Vfx.take
Fx.swell, Fx.strike = Vfx.swell, Vfx.strike
Fx.proj, Fx.projEnd, Fx.ring, Fx.cancel = Vfx.proj, Vfx.projEnd, Vfx.wave, Vfx.cancel
function Fx.ward(r, dur)
	if r then
		Vfx.ward(r, dur)
	end
end
function Fx.plant(r) -- feet driven into the ground
	if r and (r ~= root or clock() - (A.plantT or -9) > 0.3) then
		A.plantT = if r == root then clock() else A.plantT
		Vfx.emit("dust", r.Position - V3(0, 2.7, 0), 9, Color3.fromRGB(128, 122, 116), 0.9)
		Vfx.debris(r.Position - V3(0, 2.7, 0), 3, 3)
		Audio.play("rock", r, 1.1, 0.6)
		Audio.play("metal", r, 0.7, 0.6)
	end
end
function Fx.undertow(r, reach)
	if r then
		Vfx.ring(r.Position, 0, reach, 0.34, Color3.fromRGB(190, 178, 156))
		Audio.play("swingBig", r, 0.7, 1.2)
	end
end
function Fx.ultcast(r, color)
	if r then
		Vfx.boom(r.Position - V3(0, 2.6, 0), 9, color, "dust")
		Vfx.emit("glow", r.Position, 26, color, 1.2)
		Vfx.light(r.Position, color, 46, 0.7)
		Audio.play("bell2", r, 1.2)
		if r == root then
			kick = 8
			Scenery.pulse = 0.5
		end
	end
end
function Fx.levelup(r, lv)
	if r then
		Vfx.boom(r.Position - V3(0, 2.8, 0), 8, D.Colors.gold, "arrive")
		Audio.play("shimmer", r)
		if r == root and lv > 0 then
			Hud.note("Level " .. lv, D.Colors.gold)
		end
	end
end
Fx.relicGot = Hud.relicGot
function Fx.reward(title, cards, rerolls, waiting)
	setLock(nil)
	guard(false)
	Hud.reward(title, cards, rerolls, waiting)
	Audio.play("bell2", nil, 1.3)
	Audio.play("shimmer", nil, 0.8)
end
function Fx.item(id, pos)
	Hud.gotItem(id)
	Audio.play("coin", nil, 1.1)
	if pos then
		Vfx.emit("glow", pos, 6, D.Items[id].color, 0.9)
	end
end
function Fx.results(won, reached, secs, rows, final)
	for _, r in rows do
		if r.me == me.UserId then
			Hud.results(won, reached, secs, rows, final)
		end
	end
end
function Fx.tolls(n, pos)
	if not inRun() then
		return
	end
	Hud.tolls(n)
	if pos then
		Vfx.emit("glow", pos, 8, D.Colors.gold, 0.9)
	end
end
function Fx.tele(what, pos, r, dur, color, owner)
	Vfx.tele(pos, r, dur, color, owner, what)
	-- ground that opens late is heard too: it grumbles under you, and rings just before it bursts
	if what == "circle" and root and dur > 0.35 and (pos - root.Position).Magnitude < 50 then
		local t = clock()
		A.late = if A.late and t - A.late.t < 0.5 then A.late else { t = t, n = 0 }
		A.late.n += 1
		if A.late.n <= 3 then -- a whole field of them is one sound, not twelve
			Audio.play("rock", pos, 0.55, 0.45)
			task.delay(dur - 0.3, Audio.play, "tellArea", pos, 1.35, 0.9)
		end
	end
end
-- the camera is carried a little way in a direction and comes back
function A.push(dir, amt)
	if (me:GetAttribute("P_oShake") or 0) < 2 and dir == dir then
		A.shove = { dir = dir, amt = amt * (if me:GetAttribute("P_oShake") == 1 then 0.5 else 1), t = 0 }
	end
end
-- a pad in the hand feels it too
local Haptic = game:GetService("HapticService")
function A.buzz(big, small, len)
	if UIS.PreferredInput ~= Enum.PreferredInput.Gamepad or (me:GetAttribute("P_oShake") or 0) >= 2 then
		return
	end
	A.buzzN = (A.buzzN or 0) + 1
	local n = A.buzzN
	pcall(function()
		Haptic:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, big)
		Haptic:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, small)
	end)
	task.delay(len, function()
		if n == A.buzzN then
			pcall(function()
				Haptic:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, 0)
				Haptic:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, 0)
			end)
		end
	end)
end
-- everything the eye and ear get from a blow, apart from the number
A.Blow = require(script.Parent:WaitForChild("Blow"))
A.Blow.start({ push = A.push, buzz = A.buzz, kick = function(n)
	kick = if n < 0 then n else math.max(kick, n)
end })
function impact(m, r, kind, mine, at, by, weapon, again)
	by = by or char
	at = at or r.Position + unit(flat(root.Position - r.Position)) * math.min(1.2 * m:GetScale(), (root.Position - r.Position).Magnitude * 0.5) + V3(0, 0.6, 0)
	A.Blow.land(m, r, kind, by, weapon or me:GetAttribute("Weapon"), at, mine, if mine then trailColor() else WHITE, again)
end
function Fx.hit(m, amt, kind, plr, color)
	local p, r = posOf(m)
	if not p then
		return
	end
	local mine = plr == me
	local at = p
	if plr and plr.Character and kind ~= "dot" then
		local q = posOf(plr.Character)
		if q then
			at = p + unit(flat(q - p)) * math.min(1.2 * m:GetScale(), (q - p).Magnitude * 0.5) + V3(0, 0.6, 0)
		end
	end
	Hud.foeBar(m)
	if kind == "dot" then
		Hud.number(p + V3(0, 2, 0), tostring(amt), 17, color or D.Colors.ember)
		return
	end
	if kind == "blocked" then -- the shield's own sparks and ring say the rest
		Hud.number(p + V3(0, 2, 0), tostring(amt), 15, Color3.fromRGB(160, 158, 154))
		return
	end
	local heavy = kind ~= "light"
	local g = mine and guessed[m]
	if g and clock() - g < 0.45 then
		guessed[m] = nil -- already shown
		if kind == "crit" then -- but it was worth more than anybody could have guessed
			impact(m, r, kind, mine, at, nil, nil, true)
		end
	else
		A.shown[m] = if mine then clock() else A.shown[m] -- the answer can be here before the guess
		impact(m, r, kind, mine, at, plr and plr.Character, plr and plr:GetAttribute("Weapon"))
	end
	if mine then
		Hud.number(at + V3(0, 1.4 * m:GetScale(), 0), tostring(amt), if kind == "crit" then 38 elseif heavy then 31 else 25, if kind == "crit" then D.Colors.gold elseif heavy then Color3.fromRGB(255, 226, 180) else WHITE)
		if m:GetAttribute("Boss") then
			Hud.bossHit(amt)
		end
	end
end
local spots = setmetatable({}, { __mode = "k" })
function Fx.unmarked(m, broke)
	if m and spots[m] then
		local p = spots[m].Position
		spots[m]:Destroy()
		spots[m] = nil
		if broke then
			Vfx.emit("contact", p, 1, D.Colors.thorn, 1.4)
			Vfx.emit("spark", p, 18, D.Colors.thorn, 1.2)
			Audio.play("parry", p, 0.8, 1)
		end
	end
end
function Fx.marked(m, last) -- one thorn of light in the chest
	local body = m and (m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart"))
	if not body then
		return
	end
	Fx.unmarked(m)
	local k = m:GetScale()
	local b = Instance.new("Part")
	b.Name, b.Size, b.Material, b.Color = "Thornmark", Vector3.new(0.4, 0.75, 0.4) * k, Enum.Material.Neon, D.Colors.thorn
	b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow, b.Massless = false, false, false, false, true
	b.CFrame = body.CFrame * CFrame.new(0, 0.1 * k, -body.Size.Z / 2 - 0.15 * k) * CFrame.Angles(0, math.rad(45), 0)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = body, b, b
	b.Parent = m
	spots[m] = b
	task.delay(last, function()
		if spots[m] == b then
			Fx.unmarked(m)
		end
	end)
end
function Fx.broken(m)
	local p = posOf(m)
	if p then
		Vfx.emit("flash", p, 3, D.Colors.gold, 1.6 * m:GetScale())
		Vfx.emit("spark", p, 40, D.Colors.gold, 1.6)
		Vfx.ring(p, 1, 8 * m:GetScale(), 0.5, D.Colors.gold)
		Hud.number(p + V3(0, 3 * m:GetScale(), 0), "STANCE BROKEN", 30, D.Colors.gold)
		Audio.play("parry", p, 0.6, 1.2)
		kick = math.max(kick, 6)
		Scenery.pulse = 0.4
	end
end
function Fx.phase(m, color)
	if m then
		Vfx.flash(m, color, 1.6)
		Vfx.charge(m, 0.9, color)
		local h = Instance.new("Highlight")
		h.FillTransparency, h.OutlineColor, h.OutlineTransparency = 1, color, 0.35
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = m
	end
end
function Fx.death(m, boss, color)
	if not m then
		return
	end
	Hud.foeBar(m)
	local _, r = posOf(m)
	Audio.play(if boss then "roarBig" else "growl", r, if boss then 0.8 else 1.1)
	task.spawn(Vfx.dissolve, m, boss, color)
	if boss then
		Vfx.shake(1, 1.2)
		kick = 14
		Scenery.pulse = 1
	end
end
function Fx.rise(pos, s)
	Vfx.emit("smoke", pos, 10, Color3.fromRGB(110, 150, 160), s)
	Vfx.ring(pos, 1, 5 * s, 0.5, D.Colors.sea, 8)
end
function Fx.alert(m)
	local h = m and m:FindFirstChild("Head")
	if h then
		Hud.number(h.Position + V3(0, 2 * m:GetScale(), 0), "!", 38, Color3.fromRGB(255, 104, 84))
		Audio.play("growl", h, 1.2, 0.7)
	end
end
local SEA2 = Color3.fromRGB(150, 178, 205)
function Fx.tell(m, lead, kind, first)
	if m and m.Parent then
		Vfx.tell(m, lead, kind, first, if able() then root else nil)
		if first and Vfx.marks() and (kind == "red" or kind == "grab") then
			local h = m:FindFirstChild("Head")
			if h then
				Hud.number(h.Position + V3(0, 1.6 * m:GetScale(), 0), "DODGE", 30, D.Tell.kinds[kind].color)
			end
		end
	end
end
function Fx.spent(m, dur)
	if m and m.Parent and Vfx.marks() then
		Vfx.spent(m, dur)
		if m:GetAttribute("Boss") then
			local p = posOf(m)
			Hud.number(p + V3(0, 3.4 * m:GetScale(), 0), "OPENING", 24, D.Colors.sea)
		end
	end
end
function Fx.pips(m, n, need) -- parries that have added up so far
	local p = posOf(m)
	if p then
		Hud.number(p + V3(0, 3 * m:GetScale(), 0), ("PARRIED %d / %d"):format(n, need), 26, D.Colors.gold)
	end
end
function Fx.timing(which)
	if root and (Hud.lessonOn or Vfx.marks()) then
		Hud.number(root.Position + V3(0, 3, 0), if which == "early" then "GUARDED TOO EARLY" else "GUARDED TOO LATE", 18, SEA2)
	end
end
function Fx.noMana()
	Hud.noMana()
	Audio.play("wood", nil, 0.7, 0.6)
end
function Fx.hold(c, on, k)
	local e = c and Rigs.live[c]
	if not e or c == char then
		return
	end
	e.rig.holdT = if on then 9 else 0
	if on then
		Vfx.charge(c, 0.75, D.Heroes[c:GetAttribute("Hero") or "Blade"].color)
	end
end
function Fx.poke(r, reach)
	if r then
		Vfx.slash(r.CFrame * CFrame.new((math.random() - 0.5) * 1.6, (math.random() - 0.5) * 1.4, -2) * CFrame.Angles(0, math.rad(90), math.rad(90)), reach * 0.4, D.Colors.bone)
		Audio.play("swing", r, 1.5)
	end
end
function Fx.petal(r, reach, i)
	if r then
		Vfx.slash(r.CFrame * CFrame.new(0, 0.3 * (i % 4) - 0.5, 0) * CFrame.Angles(0, math.rad(i * 80), math.rad((i % 3 - 1) * 24)), reach, D.Colors.thorn)
		Vfx.emit("glow", r.Position, 5, D.Colors.thorn, 1)
		Audio.play("swing", r, 1.1 + i * 0.05)
	end
end
function Fx.grave(m, dur)
	if m then
		Vfx.flash(m, D.Colors.violet, 0.5)
		local r = m:FindFirstChild("HumanoidRootPart")
		local t0 = clock()
		task.spawn(function()
			while r and r.Parent and clock() - t0 < dur and not m:GetAttribute("Dead") do
				Vfx.emit("glow", r.Position + UP * 2 * m:GetScale(), 3, D.Colors.violet, 1)
				task.wait(0.5)
			end
		end)
	end
end
function Fx.hour(at, r, dur)
	for i = 0, 3 do
		task.delay(i * dur / 4, Vfx.ring, at, r * 0.98, r, 0.9, D.Colors.frost, 6)
	end
	Audio.play("bell2", at, 0.5, 1.2)
end
function Fx.turn2(at) -- you stepped through it: look back at it
	if root then
		local d = flat(at - root.Position)
		if d.Magnitude > 0.5 then
			yaw = math.atan2(-d.X, -d.Z)
			faceNow(d.Unit)
			act.dir = d.Unit
		end
	end
end
function Fx.recoil(dir)
	push.v, push.t0, push.dur, push.kind, push.to = dir * 46, clock(), 0.26, "yank", nil
end
function Fx.art(c, kind)
	local _, r = posOf(c)
	if r then
		Vfx.emit("glow", r.Position, 18, Color3.fromRGB(120, 170, 255), 1.1)
		Vfx.light(r.Position, Color3.fromRGB(120, 170, 255), 22, 0.4)
		Audio.play("cast", r, 0.8)
		if kind == "Scimitar" then
			for i = 0, 3 do
				task.delay(0.24 + i * 0.075, function()
					if r.Parent then
						Vfx.slash(r.CFrame * CFrame.Angles(0, math.rad(i * 95), 0) * CFrame.new(0, 0.3 * i - 0.4, 0), 8, D.Colors.blood)
						Audio.play("swing", r, 1.1 + i * 0.08)
					end
				end)
			end
		end
	end
end
Fx.lesson = Hud.lesson
function Fx.taught()
	Hud.banner("Well fought", "Now go to the Round Table, and ring the small bell", D.Colors.gold, 3)
	Audio.play("bell")
	Audio.play("shimmer")
end
-- the four stories
function Fx.taleReady(id)
	Hud.banner(D.Tales[id].title:upper(), D.Folk[id].name .. " will want to hear about this", D.Heroes[id].color, 3)
	Audio.play("shimmer")
end
function Fx.talePaid(id, k)
	local pay = D.Tales[id].chapters[k].pay
	local got = {}
	if pay.marks then
		table.insert(got, "+" .. pay.marks .. " marks")
	end
	if pay.dye then
		table.insert(got, "a new colour, at the mirror")
	end
	Hud.banner(pay.name or "THANK YOU", (if pay.desc then pay.desc .. ".  " else "") .. table.concat(got, ",  "), D.Colors.gold, 4)
	Audio.play("bell", nil, 1.1)
	Audio.play("shimmer")
end
function Fx.memory(what, x)
	if what == "say" then
		Hud.memory(x)
	elseif what == "gate" then
		Hud.gate(x)
	elseif what == "end" then
		Hud.memory(nil)
	elseif what == "won" then
		Hud.memory(nil)
		setLock(nil)
		task.wait(1.2)
		Dream.scene(x, D.Tales[x].chapters[4].close, function()
			send("tale", x, "finish")
			task.wait(0.2)
			send("leave")
		end)
	end
end
function Fx.toll2(at, r, color)
	for i = 0, 2 do
		task.delay(i * 0.09, Vfx.ring, at, 2, r * (1.05 - 0.2 * i), 0.55, color, 18 - 5 * i)
	end
	Vfx.boom(at, r * 0.7, color, "dust")
	Vfx.debris(at, r * 0.6, 8)
	Audio.play("bell", at, 0.62, 1.3)
	Vfx.shake(0.7 * math.clamp(1 - (at - cam.CFrame.Position).Magnitude / 120, 0, 1), 0.4)
end
function Fx.gale(pos, dir)
	for i = 0, 5 do
		Vfx.emit("glow", pos + dir * i * 7, 4, D.Colors.sea, 1.2)
	end
	Vfx.emit("smoke", pos, 8, Color3.fromRGB(200, 214, 220), 0.8)
	Audio.play("swingBig", pos, 1.5, 1.1)
	Vfx.shake(0.3 * math.clamp(1 - (pos - cam.CFrame.Position).Magnitude / 60, 0, 1), 0.2)
end
function Fx.charge(m, dur, color)
	if m then
		Vfx.charge(m, dur, color)
	end
end
Fx.note = Hud.note
function Fx.echo(r, reach)
	if r then
		Vfx.slash(r.CFrame * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(-24)), reach * 0.8, D.Colors.sea)
		Audio.play("swing", r, 1.35)
	end
end
function Fx.glowUp(r, color)
	if r then
		Vfx.emit("fire", r.Position, 18, color, 1)
		Vfx.light(r.Position, color, 22, 0.6)
	end
end
Fx.briar, Fx.flood = Vfx.briar, Vfx.flood
function Fx.riteStart(id, pos)
	local def = D.Rites[id]
	Vfx.boom(pos, 12, def.color, "arrive")
	Audio.play("bell", pos, 0.8, 1.2)
end
function Fx.riteWon(id, pos)
	local def = D.Rites[id]
	Vfx.boom(pos, 14, def.color, "arrive")
	Audio.play("shimmer", pos)
	if root and (root.Position - pos).Magnitude < 260 then
		Hud.banner(def.title, "The rite is answered", def.color:Lerp(WHITE, 0.2), 1.6)
	end
end
function Fx.riteLost(title, pos)
	if root and (root.Position - pos).Magnitude < 300 then
		Hud.note("The rite falls silent", D.Colors.blood)
	end
end
function Fx.shrine(i)
	if i then
		Vfx.emit("glow", i.Position, 40, D.Colors.gold, 1.6)
		Vfx.light(i.Position, D.Colors.gold, 40, 1)
		Audio.play("bell", i)
	end
end
function Fx.openShrine()
	Hud.shrine()
end
function Fx.chest(i)
	if i then
		Audio.play("wood", i)
		task.delay(0.4, function()
			Vfx.emit("glow", i.Position, 26, D.Colors.gold, 1.4)
			Vfx.light(i.Position + UP * 2, D.Colors.gold, 26, 0.8)
			Audio.play("shimmer", i)
		end)
	end
end
function Fx.pickup(r, rarity, name)
	if r then
		Vfx.emit("glow", r.Position, 16, D.Rarity[rarity].color, 1.2)
		if r == root then
			act.combo = 0
			Hud.note(name, D.Rarity[rarity].color)
			Audio.play("metal", nil, 0.8, 0.6)
		end
	end
end
function Fx.smash(pos, color)
	Vfx.debris(pos, 4, 7)
	Vfx.emit("smoke", pos, 5, color, 0.7)
	Audio.play("wood", pos)
end
function Fx.merchant(inst, stock, mine)
	Hud.merchant(inst, stock, mine)
end
function Fx.cleared(title, pos)
	if inDream() and root and (not pos or flat(root.Position - pos).Magnitude < 420) then
		Hud.banner(title, "The dream lets go of this place", D.Colors.sea, 2)
	end
end
function Fx.banner(title, sub, style)
	if inDream() then
		local dream = D.Realm.Shifts[state:GetAttribute("Shift") or ""]
		Hud.banner(title, sub, if dream and title == dream.dream then dream.color elseif style == "tide" then D.Colors.sea elseif style == "day" then D.Colors.bone else D.Colors.gold, 3)
		Audio.play("bell", nil, if style == "tide" then 0.75 else 1)
	end
end
function Fx.begin()
	table.clear(guessed)
	spectating = false
	Hud.closeAll()
	Hud.resetRun()
	act.busy, act.stun = 0, 0
	local r = me.Character and me.Character:WaitForChild("HumanoidRootPart", 3)
	yaw, pitch = if r then math.atan2(-r.CFrame.LookVector.X, -r.CFrame.LookVector.Z) else 0, -0.18
	focus = if r then r.Position else focus
	if (me:GetAttribute("P_runs") or 0) == 0 then
		Hud.startHints()
	end
end
local function letGo()
	setLock(nil)
	if guarding then
		guard(false)
	end
end
function Fx.sleep(long)
	letGo()
	Dream.sleep(char, long)
end
function Fx.gather(at, long, far)
	letGo()
	task.delay(if far then 0.5 else 0, function()
		yaw, pitch = math.atan2(-at.LookVector.X, -at.LookVector.Z), 0.12
	end)
	Dream.gather(at.Position, long, far)
end
function Fx.wake(long, leaves)
	Dream.begin()
	pitch = -0.1
	Dream.wake(me.Character, long, leaves)
end
Fx.leap, Fx.landed = Dream.leap, Dream.landed
Fx.climb = A.Climb.other
function Fx.stir(at) -- something under the sand has heard you
	if not inDream() then
		return
	end
	setLock(nil)
	Audio.play("bell", nil, 0.42, 1.5)
	Vfx.shake(0.5, 2.6)
	for i = 0, 4 do
		task.delay(i * 0.45, function()
			Vfx.ring(at, 60 - i * 12, 4, 0.6, Color3.fromRGB(214, 190, 170), 8)
			Vfx.debris(at, 10 + i * 3, 10 + i * 4)
			Audio.play("rock", at, 0.5 + i * 0.05, 1.2)
		end)
	end
	task.delay(2.4, function()
		Vfx.boom(at, 34, Color3.fromRGB(226, 200, 176), "ult")
		Vfx.shake(1.6, 0.9)
	end)
end
function Fx.seal(what, pos, x)
	local blue = Color3.fromRGB(150, 190, 255)
	if what == "chime" then
		Audio.play("bell", pos, x, 1.1)
		Vfx.ring(pos, 1, 12, 0.6, D.Colors.gold, 3)
	elseif what == "ping" then
		Audio.play("bell", pos, x, 0.8)
		Vfx.ring(pos, 0.5, 5, 0.7, blue, 1)
	elseif what == "wrong" or what == "out" then
		Audio.play("rock", pos, 1.2, 0.8)
		Vfx.ring(pos, 6, 1, 0.4, D.Colors.blood, 2)
	elseif what == "fire" then
		Audio.play("swingBig", pos, 0.8, 1)
		Vfx.emit("glow", pos, 18, D.Colors.ember, 1.4)
	else
		Audio.play("bell", pos, 0.6, 1.3)
		Audio.play("rock", pos, 0.7, 1)
		Vfx.pillar(pos - V3(0, 6, 0), 9, 90, blue, 2.2)
		Vfx.ring(pos, 3, 30, 1, blue, 6)
	end
end
function Fx.bellDown(at)
	if inDream() then
		Hud.clearCards()
		Dream.bellDown(at)
	end
end
function Fx.toll(at)
	if inDream() then
		Dream.toll(at)
	end
end
function Fx.woken()
	task.wait(1.6)
	Audio.play("bell", nil, 1.1)
	Audio.play("shimmer")
	Hud.banner("ROWAN IS AWAKE", "Go and say something kind", D.Colors.gold, 4)
end
function Fx.spectate()
	spectating = true
	setLock(nil)
	Hud.note("You are too deep asleep to move. Your friends can still win this", D.Colors.blood)
end
local lostBit
function Fx.lost(pos, n) -- the tolls left where you fell: a small light only you can see, and a mark to find it by
	if lostBit then
		lostBit:Destroy()
		lostBit = nil
	end
	Hud.unmark("tolls")
	if not pos then
		return
	end
	local b = Instance.new("Part")
	b.Name, b.Shape, b.Size, b.Material, b.Color = "LostTolls", Enum.PartType.Ball, Vector3.new(0.7, 0.7, 0.7), Enum.Material.Neon, D.Colors.gold
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
	b.Position = pos
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = D.Colors.gold, 14, 1.6, b
	b.Parent = workspace
	lostBit = b
	Hud.mark("tolls", me, "find", "Your " .. n .. " tolls", pos, nil, 1e9)
end
function Fx.fallen(lost, old)
	spectating = false
	setLock(nil)
	Hud.banner("PULLED UNDER", if lost > 0 then "You lose a level. Your " .. lost .. " tolls lie where you fell" elseif (old or 0) > 0 then "You lose a level, and the tolls you left behind" else "You lose a level. The bell calls you back", D.Colors.blood, 2.2)
end
function Fx.bossIntro(m, name, color)
	if not m or not inDream() then
		return
	end
	Hud.closeShrine()
	Hud.later()
	cine = { model = m, t0 = clock(), stop = clock() + 3.2 }
	task.delay(1.5, function()
		if aliveFoe(m) then
			Hud.banner(name:match("^(.-),") or name, name:match(", (.+)$") or "", color, 1.9)
		end
	end)
	task.delay(3.2, function()
		if aliveFoe(m) and able() then
			setLock(m)
		end
	end)
end
function Fx.slain(name, final)
	if not inDream() then
		return
	end
	spectating = false
	setLock(nil)
	Hud.banner(if final then "SOVEREIGN FELLED" else "NIGHT ENDURED", name, D.Colors.gold, 3.4)
	Audio.play("bell", nil, 0.7, 1.3)
end
function Fx.fade(t)
	if not inDream() then
		return
	end
	Hud.fade(t)
end
A.Wild.attach(Fx, {
	root = function() return root end, char = function() return char end, lock = function() return lock end, setLock = setLock,
	kick = function(n) kick = math.max(kick, n) end, pulse = function(n) Scenery.pulse = math.max(Scenery.pulse or 0, n) end,
	release = function() act.busy, act.steps, act.target, act.charging, buffered = 0, nil, nil, nil, nil end,
	counter = function() A.counterT = clock() + 1.1 end,
}, Hud)
Safe.part(script.Parent, "Rooms", { "quiet" }).quiet(function()
	return Hud.modal ~= nil or cine ~= nil or lock ~= nil
end)
Safe.part(script.Parent, "Lean")
Safe.part(script.Parent, "Zone", { "start" }).start(Fx, Hud, Audio)
Safe.part(script.Parent, "Entrance")(Fx, { Vfx = Vfx, Audio = Audio, inDream = inDream, look = function(at, sec) -- the eye turns to the place before anything is there
	Hud.closeShrine()
	Hud.later()
	setLock(nil)
	cine = { at = at, t0 = clock(), stop = clock() + sec, from = cam.CFrame }
end })
Net.Fx.OnClientEvent:Connect(function(kind, ...)
	local f = Fx[kind]
	if f then
		f(...)
	end
end)

do -- the lights round an Oracle and on the foes
	local function mix(p)
		local function show()
			local list = {}
			for id in string.gmatch(p:GetAttribute("Mix") or "", "%a+") do
				table.insert(list, D.traceColor(id))
			end
			if p.Character then
				Vfx.circle(p.Character, "mix", list, 2.3, 1.2)
			end
		end
		p:GetAttributeChangedSignal("Mix"):Connect(show)
		p.CharacterAdded:Connect(show)
		show()
	end
	for _, p in Players:GetPlayers() do
		mix(p)
	end
	Players.PlayerAdded:Connect(mix)
	local CS = game:GetService("CollectionService")
	local function foe(m)
		local function show()
			local id = m:GetAttribute("Trace")
			Vfx.circle(m, "trace", if id then { D.traceColor(id) } else {}, 1.6 * m:GetScale(), 3.4 * m:GetScale())
		end
		local function song()
			local c = D.Colors.sea
			Vfx.circle(m, "song", if m:GetAttribute("Song") then { c, c, c, c } else {}, 2.4 * m:GetScale(), 0.4)
		end
		m:GetAttributeChangedSignal("Trace"):Connect(show)
		m:GetAttributeChangedSignal("Song"):Connect(song)
		show()
		song()
	end
	CS:GetInstanceAddedSignal("Rig"):Connect(foe)
	for _, m in CS:GetTagged("Rig") do
		foe(m)
	end
end
me:GetAttributeChangedSignal("Alive"):Connect(function()
	if me:GetAttribute("Alive") then
		spectating = false
	end
end)
-- the title over the hall, then the first step through the gate
task.spawn(function()
	local t0 = clock()
	while not inHall() and clock() - t0 < 20 do
		task.wait(0.1)
	end
	while game:GetService("ReplicatedFirst"):FindFirstChild("Loading") and not me:GetAttribute("Loaded") and clock() - t0 < 75 do -- the loading screen is still up
		task.wait(0.1)
	end
	if inHall() then
		local up = false
		Hud.title(function()
			up = true
		end)
		Audio.play("bell")
		repeat
			task.wait(0.1)
		until up
		if me:GetAttribute("Ready") or me:GetAttribute("Test") then
			return
		end
		focus = root and root.Position or focus
		task.wait(0.4)
		if (me:GetAttribute("P_runs") or 0) == 0 and (me:GetAttribute("P_taught") or 0) == 0 then
			Hud.story(D.Intro, function()
				Hud.choice("Is this your first dream?", { { "Teach me to fight", "About three minutes. You can skip any step", function() send("lesson") end, "blades" }, { "I know how to fight", "You can always learn later from Brannoc, in the yard", function()
					Hud.banner("Belltide", "The Hall of Oaths", D.Colors.gold, 3)
				end, "bell" } }, "BELLTIDE")
			end)
		else
			Hud.banner("Belltide", "The Hall of Oaths", D.Colors.gold, 3)
		end
	end
end)
Audio.preload()
Rigs.start()
Dream.start()
me:SetAttribute("Up", true) -- the loading screen is waiting to hear this
