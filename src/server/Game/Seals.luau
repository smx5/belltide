-- The sealed towers. Every run each tower gets a different way in.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Ctx = require(script.Parent.Ctx)
local D, now = Ctx.D, Ctx.now
local V3, rgb = Vector3.new, Color3.fromRGB
local BLUE, EMBER, ASH = rgb(120, 170, 255), rgb(255, 150, 62), rgb(58, 56, 66)
local Seals = {}
local KINDS = {
	three = { "Break the seal", "Three seals hold the tower shut", "Three seals stand around the tower. Break them all" },
	bells = { "Ring this bell", "From the smallest voice to the deepest", "Ring the three bells, from the smallest voice to the deepest" },
	fires = { "Light the fire", "All three must burn at once", "Light all three fires before the first one dies" },
	runner = { "", "", "A light is running from you. Catch it" },
	high = { "", "", "The seal hangs high on the back of the tower. Climb" },
	unseen = { "Break the unseen seal", "There it is", "The seal cannot be seen. Listen for it" },
}
Seals.kinds = { "three", "bells", "fires", "runner", "high", "unseen" }
local towers = {}
local folder

local function part(size, cf, col, shape)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size, p.CFrame, p.Color, p.Material = size, cf, col, Enum.Material.Neon
	if shape then
		p.Shape = shape
	end
	p.Parent = folder
	return p
end
local function glow(p, col, r)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Parent = col, r, 1.6, p
	return l
end
local function near(pos, r)
	local best, bd
	for _, p in Ctx.Players do
		if p.alive and not p.downed and p.root then
			local d = (p.root.Position - pos).Magnitude
			if d < (bd or r) then
				best, bd = p, d
			end
		end
	end
	return best, bd
end
local function show(s, on) -- a pedestal and the light on it
	s.orb.Transparency = if on then 0 else 1
	s.base.Transparency, s.base.CanCollide = if on then 0 else 1, on
end
local function interact(s, on)
	if on then
		s.spot:AddTag("Interact")
	else
		s.spot:RemoveTag("Interact")
	end
end
local function open(t, p, pos)
	if t.open then
		return
	end
	t.open = true
	for _, s in t.spots do
		interact(s, false)
	end
	t.sign:RemoveTag("Interact")
	t.door.Transparency, t.door.CanCollide, t.door.CanQuery = 1, false, false
	Ctx.fx("seal", "open", t.door.Position)
	if p then
		Ctx.fxTo(p.plr, "note", "The tower stands open", rgb(150, 190, 255))
	end
end
local function fire(s, on)
	s.lit = on and now() or nil
	s.orb.Color = if on then EMBER else ASH
	for _, o in s.orb:GetChildren() do
		o:Destroy()
	end
	if on then
		local f = Instance.new("Fire")
		f.Size, f.Heat, f.Color, f.SecondaryColor, f.Parent = 7, 9, EMBER, rgb(255, 214, 120), s.orb
		glow(s.orb, EMBER, 26)
	end
	interact(s, not on)
end

function Seals.reset(force)
	if folder then
		folder:Destroy()
	end
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Seals", workspace
	table.clear(towers)
	local doors = CS:GetTagged("RiseDoor")
	table.sort(doors, function(a, b)
		return tostring(a:GetAttribute("Rise")) < tostring(b:GetAttribute("Rise"))
	end)
	local bag = table.clone(Seals.kinds)
	for i, d in doors do
		local kind = if force then force[(i - 1) % #force + 1] else table.remove(bag, math.random(#bag))
		if #bag == 0 then
			bag = table.clone(Seals.kinds)
		end
		d.Transparency, d.CanCollide, d.CanQuery = 0.35, true, true
		d:SetAttribute("Seal", kind)
		local t = { kind = kind, door = d, spots = {}, at = d.CFrame * CFrame.new(0, -d.Size.Y / 2, 16), told = {}, n = 0, ping = 0 }
		local words = KINDS[kind]
		for _, s in CS:GetTagged("Seal") do
			if s.Parent == d.Parent then
				local spot = { spot = s, i = #t.spots + 1 }
				for _, o in s.Parent:GetChildren() do
					if o:IsA("BasePart") and o ~= s and (o.Position - s.Position).Magnitude < 8 then
						if o.Name == "Orb" then
							spot.orb = o
						elseif math.abs(o.Size.X - 3.4) < 0.1 and math.abs(o.Size.Y - 6) < 0.1 then
							spot.base = o
						end
					end
				end
				if spot.orb and spot.base then
					for _, o in spot.orb:GetChildren() do
						o:Destroy()
					end
					spot.orb.Color = BLUE
					s:SetAttribute("Broken", false)
					s:SetAttribute("Label", words[1])
					s:SetAttribute("Info", words[2])
					table.insert(t.spots, spot)
					towers[s] = t
				end
			end
		end
		local sign = part(V3(5, 6, 3), d.CFrame * CFrame.new(0, -2, -3), BLUE)
		sign.Transparency, sign.Name = 1, "SealSign"
		sign:SetAttribute("Kind", "seal")
		sign:SetAttribute("Label", "Read the sealed door")
		sign:SetAttribute("Info", words[3])
		sign:AddTag("Interact")
		t.sign, towers[sign] = sign, t
		for k, s in t.spots do
			local on = kind == "three" or kind == "bells" or kind == "fires" or kind == "unseen" and k == 1
			show(s, on)
			interact(s, on)
			if kind == "fires" then
				fire(s, false)
			elseif kind == "unseen" and on then
				show(s, false)
			end
		end
		if kind == "bells" then
			local order = { 1, 2, 3 }
			for k = 3, 2, -1 do
				local j = math.random(k)
				order[k], order[j] = order[j], order[k]
			end
			for k, s in t.spots do
				s.voice = order[k]
				s.orb.Transparency = 1
				local b = RS.Assets.Props.Bell:Clone()
				b:ScaleTo(({ 0.09, 0.145, 0.22 })[s.voice])
				local cf, size = b:GetBoundingBox()
				local foot = s.base.Position + V3(0, 3, 0)
				b:PivotTo(b:GetPivot() + (foot + V3(0, size.Y / 2, 0) - cf.Position))
				for _, q in b:GetDescendants() do
					if q:IsA("BasePart") then
						q.Anchored, q.CanCollide, q.CanQuery = true, false, false
					end
				end
				b.Parent = folder
				s.bell = b
			end
		elseif kind == "runner" then
			t.a, t.tired = math.random() * 6.28, 0
			t.light = part(V3(2.2, 2.2, 2.2), t.at, BLUE, Enum.PartType.Ball)
			glow(t.light, BLUE, 22)
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position, a0.Parent, a1.Parent = V3(0, 0.9, 0), V3(0, -0.9, 0), t.light, t.light
			local tr = Instance.new("Trail")
			tr.Attachment0, tr.Attachment1, tr.Color, tr.LightEmission, tr.Lifetime = a0, a1, ColorSequence.new(BLUE), 1, 0.7
			tr.Transparency, tr.WidthScale, tr.FaceCamera, tr.Parent = NumberSequence.new(0.2, 1), NumberSequence.new(1, 0), true, t.light
		elseif kind == "high" then
			local back = t.at * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, -17.6)
			t.light = part(V3(3.4, 3.4, 0.8), back * CFrame.new(0, 74, 0) * CFrame.Angles(0, 0, math.pi / 4), BLUE)
			glow(t.light, BLUE, 30)
			local graves = workspace.World:FindFirstChild("Graves")
			local g = graves and graves:FindFirstChild("Gravestone")
			if g then
				for _, y in { 24, 50 } do
					local c = g:Clone()
					c:PivotTo(back * CFrame.new(0, y, 0))
					c.Parent = folder
				end
			end
		end
		table.insert(towers, t)
	end
end

function Seals.use(p, inst)
	local t = towers[inst]
	if not t or t.open then
		return
	end
	if inst == t.sign then
		Ctx.fxTo(p.plr, "note", KINDS[t.kind][3], rgb(150, 190, 255))
		return
	end
	local s
	for _, q in t.spots do
		if q.spot == inst then
			s = q
		end
	end
	if not s or inst:GetAttribute("Broken") then
		return
	end
	Ctx.Hero.anim(p, "Interact", 1, 0, true)
	if t.kind == "bells" then
		Ctx.fx("seal", "chime", s.orb.Position, ({ 1.7, 1.15, 0.75 })[s.voice])
		if s.voice == t.n + 1 then
			t.n += 1
			if t.n >= 3 then
				task.wait(0.5)
				open(t, p)
			end
		elseif s.voice ~= t.n then
			t.n = if s.voice == 1 then 1 else 0
			task.wait(0.35)
			Ctx.fx("seal", "wrong", s.orb.Position)
			Ctx.fxTo(p.plr, "note", "Out of order. Begin again with the smallest")
		end
	elseif t.kind == "fires" then
		fire(s, true)
		Ctx.fx("seal", "fire", s.orb.Position)
		local n = 0
		for _, q in t.spots do
			n += if q.lit then 1 else 0
		end
		if n >= #t.spots then
			open(t, p)
		elseif n == 1 then
			Ctx.fxTo(p.plr, "note", "It will not burn for long")
		end
	else
		inst:SetAttribute("Broken", true)
		interact(s, false)
		s.orb.Transparency = 1
		Ctx.fx("smash", inst.Position, BLUE)
		t.n += 1
		if t.kind == "unseen" or t.n >= #t.spots then
			open(t, p)
		else
			Ctx.fxTo(p.plr, "note", ("%d of %d seals broken"):format(t.n, #t.spots))
		end
	end
end

local acc = 0
Run.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.05 then
		return
	end
	local step = acc
	acc = 0
	local t0 = now()
	for _, t in ipairs(towers) do
		if t.open then
			continue
		end
		local p, d = near(t.at.Position, 170)
		if not p then
			continue
		end
		if d < 95 and not t.told[p] then
			t.told[p] = true
			Ctx.fxTo(p.plr, "note", KINDS[t.kind][3], rgb(150, 190, 255))
		end
		if t.kind == "fires" then
			for _, s in t.spots do
				if s.lit and t0 - s.lit > 26 then
					fire(s, false)
					Ctx.fx("seal", "out", s.orb.Position)
				end
			end
		elseif t.kind == "runner" then
			local q, gap = near(t.light.Position, 46)
			if q then
				local rel = t.at:PointToObjectSpace(q.root.Position)
				local pa = math.atan2(rel.Z, rel.X)
				local turn = (t.a - pa + math.pi) % (2 * math.pi) - math.pi
				t.dir = if gap < 24 or not t.dir then (if turn >= 0 then 1 else -1) else t.dir
				t.tired = math.min(t.tired + step, 14)
				t.a += t.dir * step * (29 - t.tired * 0.75) / 38
			else
				t.tired = math.max(0, t.tired - step)
			end
			local w = (t.at * CFrame.new(math.cos(t.a) * 38, 0, math.sin(t.a) * 38)).Position
			local y = Ctx.terrain(w.X, w.Z).Y + 3.4 + math.sin(t0 * 5) * 0.7
			local cur = t.light.Position
			t.light.Position = V3(w.X, cur.Y + (y - cur.Y) * math.min(1, step * 9), w.Z)
			if q and (q.root.Position - t.light.Position).Magnitude < 6.5 then
				Ctx.fx("smash", t.light.Position, BLUE)
				t.light:Destroy()
				open(t, q)
			end
		elseif t.kind == "high" then
			local q = near(t.light.Position, 7.5)
			if q then
				Ctx.fx("smash", t.light.Position, BLUE)
				t.light:Destroy()
				open(t, q)
			end
		elseif t.kind == "unseen" and t.spots[1] then
			local s = t.spots[1]
			local _, gap = near(s.spot.Position, 60)
			show(s, gap ~= nil and gap < 15)
			if gap and t0 > t.ping then
				t.ping = t0 + 0.5 + gap / 24 -- quicker as you come closer
				Ctx.fx("seal", "ping", s.orb.Position, 1.3 + (60 - gap) / 80)
			end
		end
	end
end)
return Seals
