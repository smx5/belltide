--!strict
--!native
--!optimize 2
-- Moving cloth. Every strip of a skinned garment (coat tails, veil, ribbons, tresses, capes, lance streamers) is a string
-- of weighted points in the world: it has momentum, drags in the air, catches the wind, falls when the body tips over,
-- rests on the legs and the floor, and always wants to return to the shape it was cut in. Sleeves and trousers just bend with their joint.
local Cloth = {}
Cloth.__index = Cloth
local V0, UP, DOWN = Vector3.zero, Vector3.yAxis, -Vector3.yAxis
local sin, cos, sqrt, max, min, clamp, ceil, exp, acos = math.sin, math.cos, math.sqrt, math.max, math.min, math.clamp, math.ceil, math.exp, math.acos

-- w: how firmly the first link keeps its shape, soft: how much looser each next link is, air: how much wind it catches,
-- hang: 0 follows the body, 1 always hangs from gravity, most: largest swing (radians), inn: how far it may sink inwards, join: how much neighbours move together
type Kind = { w: number, soft: number, air: number, hang: number, most: number, inn: number, join: number, coat: boolean?, ring: boolean?, free: boolean? }
local KIND: { [string]: Kind } = {
	Coat = { w = 9.6, soft = .87, air = .72, hang = .4, most = 1.7, inn = .05, join = .22, coat = true, ring = true },
	Cape = { w = 13, soft = .8, air = .7, hang = .2, most = .8, inn = .02, join = .25 },
	Veil = { w = 6.8, soft = .8, air = 1.25, hang = .92, most = 1.3, inn = .4, join = 0 },
	Ribbon = { w = 6.4, soft = .8, air = 1.1, hang = .75, most = 1.4, inn = .2, join = 0 },
	Tress = { w = 9, soft = .8, air = .7, hang = .6, most = 1, inn = .04, join = 0 },
	Streamer = { w = 5.5, soft = .75, air = 1.2, hang = 1, most = 1.5, inn = 9, join = 0, free = true },
}
type Chain = {
	n: number, bones: { Bone }, rot: { CFrame }, inv: { CFrame }, -- resting frames in the garment's space
	at: Vector3, d: { Vector3 }, len: { number }, out: Vector3, phase: number, w: { number }, c: { number }, ca: { number },
	x: { Vector3 }, v: { Vector3 }, t: { Vector3 }, e: { Vector3 }, left: Chain?, right: Chain?,
}
type Garment = { part: MeshPart, kind: Kind, chains: { Chain }, last: CFrame }

local function build(h: MeshPart, top: Bone, kind: Kind, scale: number): Garment
	local list: { Chain } = {}
	for _, first in top:GetChildren() do
		if not first:IsA("Bone") then
			continue
		end
		local c: Chain = { n = 0, bones = {}, rot = {}, inv = {}, at = V0, d = {}, len = {}, out = V0, phase = 0, w = {}, c = {}, ca = {}, x = {}, v = {}, t = {}, e = {} }
		local b: Bone?, frame = first, top.CFrame
		local at: { Vector3 } = {}
		while b do
			frame *= b.CFrame
			c.n += 1
			at[c.n], c.bones[c.n], c.rot[c.n], c.inv[c.n] = frame.Position, b, frame.Rotation, frame.Rotation:Inverse()
			b = b:FindFirstChildOfClass("Bone")
		end
		at[c.n + 1] = at[c.n] + (if c.n > 1 then at[c.n] - at[c.n - 1] else DOWN * .5 * scale)
		c.at = at[1]
		for i = 1, c.n do
			local d = at[i + 1] - at[i]
			c.d[i], c.len[i] = d.Unit, d.Magnitude
			local w = kind.w * kind.soft ^ (i - 1)
			c.w[i], c.c[i] = w * w, .64 * w
			c.ca[i] = min(kind.air * 1.6 * scale, c.c[i] * .8)
			c.x[i], c.v[i], c.t[i], c.e[i] = V0, V0, V0, V0
		end
		local flat = Vector3.new(at[1].X, 0, at[1].Z)
		c.out = if flat.Magnitude > .01 then flat.Unit else Vector3.zAxis
		table.insert(list, c)
	end
	table.sort(list, function(p, q)
		return math.atan2(p.out.Z, p.out.X) < math.atan2(q.out.Z, q.out.X)
	end)
	for i, c in list do
		c.phase = i * 1.7
		if kind.join > 0 then
			c.left = list[i - 1] or (if kind.ring then list[#list] else nil)
			c.right = list[i + 1] or (if kind.ring then list[1] else nil)
		end
	end
	return { part = h, kind = kind, chains = list, last = CFrame.new(0, 1e6, 0) }
end

function Cloth.new(model: Model): any
	local scale = model:GetScale()
	local garments: { Garment } = {}
	local follow = {}
	local joints: { [string]: AnimationConstraint } = {}
	local coatPart: MeshPart? = nil
	for _, d in model:GetDescendants() do
		if d:IsA("AnimationConstraint") then
			joints[d.Name] = d
		end
	end
	for _, h in model:GetDescendants() do
		if not (h:IsA("MeshPart") and h.HasSkinnedMesh) then
			continue
		end
		local top = h:FindFirstChildOfClass("Bone")
		if not top then
			continue
		end
		local limb = nil
		for _, b in top:GetChildren() do
			if b:IsA("Bone") then
				limb = if b.Name:find("Elbow$") then b.Name:gsub("Sleeve", "") elseif b.Name:find("Knee$") then b.Name:gsub("Trouser", "") else nil
				local j = limb and joints[limb]
				if j and j.Attachment0 then
					local r = (top.CFrame * b.CFrame).Rotation
					local a0 = j.Attachment0.CFrame.Rotation
					table.insert(follow, { bone = b, joint = j, pre = r:Inverse() * a0, post = a0:Inverse() * r })
				end
			end
		end
		if limb then
			continue
		end
		for name, kind in KIND do
			if top.Name:find(name) then
				table.insert(garments, build(h, top, kind, scale))
				if kind.coat then
					coatPart = h
				end
				break
			end
		end
	end
	local capes = {}
	local torso = model:FindFirstChild("UpperTorso") :: BasePart?
	for _, side in { "Left", "Right" } do
		local cape = model:FindFirstChild(side .. "Cape")
		local w = cape and cape:FindFirstChild("CapeJoint") :: Weld?
		local arm = model:FindFirstChild(side .. "UpperArm") :: BasePart?
		local at = torso and torso:FindFirstChild(side .. "ShoulderRigAttachment") :: Attachment?
		if w and arm and at then
			table.insert(capes, { w = w, c0 = w.C0, arm = arm, at = at, s = V0, sg = if side == "Left" then -1 else 1 })
		end
	end
	-- belt and coat hang between hips and chest
	local waist = {}
	local hips = model:FindFirstChild("LowerTorso") :: BasePart?
	local pin = hips and hips:FindFirstChild("WaistRigAttachment") :: Attachment?
	if hips and torso and pin then
		for _, a in model:GetChildren() do
			-- Roblox holds an accessory by a rigid constraint between two attachments of the same name
			local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
			local seat = h and h:FindFirstChildOfClass("Attachment")
			local on = seat and hips:FindFirstChild(seat.Name) :: Attachment?
			if seat and on then
				table.insert(waist, { seat = seat, rest = seat.CFrame * on.CFrame:Inverse(), on = on.CFrame })
			end
		end
	end
	local legs = {}
	if coatPart then
		for _, side in { "Left", "Right" } do
			local sg = if side == "Left" then -1 else 1
			local up, low = model:FindFirstChild(side .. "UpperLeg") :: BasePart?, model:FindFirstChild(side .. "LowerLeg") :: BasePart?
			if up and low then
				table.insert(legs, { part = up, a = Vector3.new(0, .45, 0) * scale, b = Vector3.new(sg * .04, -.5, 0) * scale, r = .5 * scale })
				table.insert(legs, { part = low, a = Vector3.new(sg * .04, .46, 0) * scale, b = Vector3.new(sg * .14, -.55, 0) * scale, r = .56 * scale })
			end
		end
	end
	if #garments == 0 and #capes == 0 and #follow == 0 then
		return nil
	end
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	local hum = model:FindFirstChildOfClass("Humanoid")
	return setmetatable({
		garments = garments, follow = follow, capes = capes, torso = torso, root = root, last = root.Position, vel = V0, t = math.random() * 40, scale = scale,
		legs = legs, waist = waist, hips = hips, pin = pin, foot = root.Size.Y / 2 + (if hum then hum.HipHeight else 0),
		gale = if model:GetAttribute("Outfit") == "tailored" then 1 else .4, -- storm characters carry their own wind
	}, Cloth)
end

-- how far a point has to travel along o to come out of the far side of a capsule (0: the capsule is not in the way)
local function through(x: Vector3, o: Vector3, a: Vector3, ba: Vector3, r: number): number
	local oa = x - a
	local baba, bard, baoa, rdoa = ba:Dot(ba), ba:Dot(o), ba:Dot(oa), o:Dot(oa)
	local k = baba - bard * bard
	local y = if bard > 0 then baba else 0
	if k > baba * 1e-3 then
		local b = baba * rdoa - baoa * bard
		local h = b * b - k * (baba * (oa:Dot(oa) - r * r) - baoa * baoa)
		if h < 0 then
			return 0
		end
		local t = (sqrt(h) - b) / k
		y = baoa + t * bard
		if y > 0 and y < baba then
			return max(t, 0)
		end
	end
	local oc = if y <= 0 then oa else oa - ba
	local b = o:Dot(oc)
	local h = b * b - oc:Dot(oc) + r * r
	return if h > 0 then max(sqrt(h) - b, 0) else 0
end

local function swing(s: Vector3): CFrame -- tips "straight down" towards the flat direction s, |s| radians
	local a = s.Magnitude
	if a < 1e-4 then
		return CFrame.identity
	end
	return CFrame.fromAxisAngle(Vector3.new(-s.Z, 0, s.X) / a, a)
end

function Cloth.step(self: any, dt: number)
	self.t += dt
	local time, scale, root = self.t, self.scale, self.root
	local here = root.Position
	local v = (here - self.last) / max(dt, 1e-3)
	self.last = here
	self.vel = self.vel:Lerp(if v.Magnitude > 160 then V0 else v, 1 - exp(-dt * 12))
	local speed = self.vel.Magnitude
	local torso = self.torso
	for _, f in self.follow do
		f.bone.Transform = f.pre * f.joint.Transform.Rotation * f.post
	end
	if #self.waist > 0 then
		local half = CFrame.identity:Lerp(self.hips.CFrame:ToObjectSpace(torso.CFrame).Rotation, .5)
		local p = self.pin.Position
		local back = CFrame.new(p) * half:Inverse() * CFrame.new(-p)
		for _, k in self.waist do
			k.seat.CFrame = k.rest * back * k.on
		end
	end
	for _, c in self.capes do
		local d = torso.CFrame:VectorToObjectSpace(-c.arm.CFrame.UpVector)
		local flat = Vector3.new(d.X, 0, d.Z)
		local s = V0
		if flat.Magnitude > .02 then
			s = flat.Unit * clamp((acos(clamp(-d.Y, -1, 1)) - .25) * .62, 0, 1.15)
			if s.X * c.sg < 0 then
				s = Vector3.new(0, 0, s.Z)
			end
		end
		c.s = c.s:Lerp(s, 1 - exp(-dt * 16))
		local p = c.at.Position
		c.w.C0 = CFrame.new(p) * swing(c.s) * CFrame.new(-p) * c.c0
	end
	local legs = self.legs
	for _, l in legs do
		local cf = l.part.CFrame
		l.A = cf * l.a
		l.BA = cf * l.b - l.A
	end
	-- the wind turns slowly and comes in gusts
	local gust = .5 + .5 * sin(time * .61) * sin(time * .23 + 1)
	local turn = time * .11
	local wind = Vector3.new(cos(turn), .12, sin(turn)) * (2 + 5 * gust) * scale * .5
	local own = self.gale * scale * (1 + 1.7 * gust)
	local floorY = here.Y - self.foot + .05 * scale
	local look = root.CFrame.LookVector
	local steps = clamp(ceil(dt / .021), 1, 5)
	local h = dt / steps
	for _, g in self.garments do
		local kind: Kind = g.kind
		local H1: CFrame, H0: CFrame = g.part.CFrame, g.last
		g.last = H1
		local fresh = (H1.Position - H0.Position).Magnitude > 8 * scale + 170 * dt -- a blink or a respawn, not a dash
		if fresh then
			H0 = H1
		end
		local l = H1.LookVector
		l = Vector3.new(l.X, 0, l.Z)
		local upright = CFrame.lookAlong(V0, if l.Magnitude > .35 then l else Vector3.new(look.X, 0, look.Z))
		local hang, most, inn, join = kind.hang, kind.most, kind.inn * scale, kind.join
		local cosMost, sinMost = cos(most), sin(most)
		for s = 1, if fresh then 1 else steps do
			local H = if s == steps then H1 else H0:Lerp(H1, s / steps)
			for _, c: Chain in g.chains do
				local o = upright:VectorToWorldSpace(c.out)
				local ph = c.phase
				local prevX, prevT = H * c.at, H * c.at
				local swirl = Vector3.new(-o.Z, .3, o.X) * own
				for i = 1, c.n do
					local d = H:VectorToWorldSpace(c.d[i])
					local dir = if kind.free then (DOWN + d * .12).Unit else (d + (upright:VectorToWorldSpace(c.d[i]) - d) * hang).Unit
					local len = c.len[i]
					local t = prevT + dir * len
					local x, vel
					if fresh then
						x, vel = t, V0
					else
						local old = c.x[i]
						vel = c.v[i]
						local ripple = sin(time * 2.3 + ph - i * .9)
						local air = wind * (.75 + .5 * ripple) + swirl * (.7 + .5 * sin(time * 1.7 + ph * .6 - i * .7)) + o * ripple * scale * .8
							+ (UP * .4 + o) * sin(time * 12 + ph * 2 - i * 1.5) * min(speed * .16, 7) -- flapping when she runs
						local ca = c.ca[i]
						vel += ((t - old) * c.w[i] + ((t - c.t[i]) / h - vel) * (c.c[i] - ca) + (air - vel) * ca) * h
						x = old + vel * h
						if join > 0 then
							local a, b = c.left, c.right
							local e = c.e[i]
							local sum, k = V0, 0
							if a and a.e[i] then
								sum += a.e[i]
								k += 1
							end
							if b and b.e[i] then
								sum += b.e[i]
								k += 1
							end
							if k > 0 then
								x += (sum / k - e) * join
							end
						end
						local deep = (t - x):Dot(o) - inn * i
						if deep > 0 then -- cloth does not sink into the body
							x += o * deep
						end
						if kind.coat then
							for pass = 1, 2 do
								local mid = (prevX + x) * .5
								local push = 0
								for _, q in legs do
									push = max(push, through(x, o, q.A, q.BA, q.r), 1.7 * through(mid, o, q.A, q.BA, q.r))
								end
								if push <= 0 then
									break
								end
								x += o * min(push, 2.4 * scale)
								x = prevX + (x - prevX).Unit * len
							end
							if x.Y < floorY then
								x = Vector3.new(x.X, floorY, x.Z)
							end
						end
						local u = (x - prevX).Unit
						local dot = u:Dot(dir)
						if dot < cosMost then
							local side = u - dir * dot
							u = if side.Magnitude > 1e-3 then dir * cosMost + side.Unit * sinMost else dir
						end
						x = prevX + u * len
						vel = (x - old) / h
						local m = vel.Magnitude
						if m > 110 then
							vel *= 110 / m
						end
					end
					c.x[i], c.v[i], c.t[i], c.e[i] = x, vel, t, x - t
					prevX, prevT = x, t
				end
			end
		end
		-- turn the points into bone rotations
		for _, c: Chain in g.chains do
			local from = H1 * c.at
			local undo = CFrame.identity
			for i = 1, c.n do
				local to = c.x[i]
				local q = CFrame.fromRotationBetweenVectors(c.d[i], H1:VectorToObjectSpace(to - from).Unit)
				c.bones[i].Transform = c.inv[i] * undo * q * c.rot[i]
				undo = q:Inverse()
				from = to
			end
		end
	end
end

return Cloth
