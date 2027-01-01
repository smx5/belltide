--!strict
-- The storm that follows the Gale Widow: glowing eyes that leave a streak, wind circling her, petals, mist and lightning,
-- plus the shapes of her attacks (funnel, wind blade, vanishing gust). Client only.
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Shapes = RS:WaitForChild("Assets"):WaitForChild("Fx")
local S = {}
local TEX = { arcs = "rbxassetid://76782946090940", petal = "rbxassetid://102909035576259", mist = "rbxassetid://124139141509770", trail = "rbxassetid://81758490986494" }
S.tex = TEX
local STORM, PALE, WHITE = Color3.fromRGB(255, 214, 72), Color3.fromRGB(216, 220, 242), Color3.new(1, 1, 1)
local sin, cos, random, max, min, clamp = math.sin, math.cos, math.random, math.max, math.min, math.clamp

local bin: Folder? = nil
local function home(): Instance
	if not (bin and bin.Parent) then
		local f = Instance.new("Folder")
		f.Name, f.Parent = "Storm", workspace
		bin = f
	end
	return bin :: Instance
end
local function lamp(): number -- lights are for the dark: by day they only wash her out
	return 1 - .72 * clamp(Lighting:GetSunDirection().Y * 4, 0, 1)
end
local function NS(...: { number }): NumberSequence
	local k = {}
	for i, p in { ... } do
		k[i] = NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0)
	end
	return NumberSequence.new(k)
end
S.lamp = lamp
local function sized(s: number, ...: { number }): NumberSequence
	local k = {}
	for i, p in { ... } do
		k[i] = NumberSequenceKeypoint.new(p[1], min(p[2] * s, 10), min((p[3] or 0) * s, 3))
	end
	return NumberSequence.new(k)
end
local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local o = Instance.new(class) :: any
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function tween(o: Instance, t: number, props: any, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play()
end

------------------------------------------------------------------- recipes
local function arcs(parent: Instance, s: number, color: Color3): ParticleEmitter
	return make("ParticleEmitter", parent, {
		Name = "Arcs", Texture = TEX.arcs, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2, FlipbookMode = Enum.ParticleFlipbookMode.Random, FlipbookStartRandom = true, FlipbookFramerate = NumberRange.new(24),
		Color = ColorSequence.new(WHITE:Lerp(color, .6), color), LightEmission = .9, LightInfluence = 0, Brightness = 1.5, Lifetime = NumberRange.new(.07, .17), Speed = NumberRange.new(0),
		Rotation = NumberRange.new(0, 360), Size = sized(s, { 0, 1.3, .5 }, { 1, 1.7, .5 }), Transparency = NS({ 0, 0 }, { .6, .1 }, { 1, 1 }), LockedToPart = true, ZOffset = .4, Rate = 0,
	})
end
local function petals(parent: Instance, s: number): ParticleEmitter
	return make("ParticleEmitter", parent, {
		Name = "Petals", Texture = TEX.petal, Color = ColorSequence.new(Color3.fromRGB(244, 232, 226), Color3.fromRGB(206, 190, 190)), LightEmission = .05, LightInfluence = .9, Lifetime = NumberRange.new(1.5, 2.8),
		Speed = NumberRange.new(1 * s, 3.2 * s), SpreadAngle = Vector2.new(180, 180), Drag = 1.1, Acceleration = Vector3.new(1.4, -1.5, .8) * s, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-260, 260),
		Size = sized(s, { 0, 0 }, { .1, .21, .07 }, { .85, .19, .07 }, { 1, 0 }), Squash = NS({ 0, 0 }, { .2, 1.1 }, { .4, -.4 }, { .6, 1.2 }, { .8, -.3 }, { 1, .8 }), Transparency = NS({ 0, 0 }, { .85, .1 }, { 1, 1 }), Rate = 0,
	})
end
local function mist(parent: Instance, s: number, flat: boolean): ParticleEmitter -- flat: turning discs that lie on the ground
	return make("ParticleEmitter", parent, {
		Name = "Mist", Texture = TEX.mist, Color = ColorSequence.new(Color3.fromRGB(206, 210, 232), Color3.fromRGB(150, 156, 190)), LightEmission = .15, LightInfluence = .8, Lifetime = NumberRange.new(1.1, 2.1),
		Speed = if flat then NumberRange.new(.25) else NumberRange.new(2 * s, 6 * s), SpreadAngle = if flat then Vector2.zero else Vector2.new(180, 40), EmissionDirection = Enum.NormalId.Top, Drag = 2,
		Orientation = if flat then Enum.ParticleOrientation.VelocityPerpendicular else Enum.ParticleOrientation.FacingCamera, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-150, -70),
		Size = sized(s, { 0, 1.6 }, { 1, if flat then 5.6 else 4.4, .6 }), Transparency = NS({ 0, 1 }, { .25, if flat then .62 else .5, .1 }, { 1, 1 }), Rate = 0,
	})
end
local function burst(pos: Vector3, life: number): Attachment
	local a = make("Attachment", workspace.Terrain, { WorldPosition = pos })
	Debris:AddItem(a, life)
	return a
end
local function shape(name: string, color: Color3, glow: number): any
	local p = (Shapes:FindFirstChild(name) :: MeshPart):Clone()
	local sa = p:FindFirstChildOfClass("SurfaceAppearance") :: SurfaceAppearance
	sa.Color, sa.EmissiveTint, sa.EmissiveStrength = color, color, glow
	return p
end

------------------------------------------------------------------- what surrounds her
local Aura = {}
Aura.__index = Aura
function S.aura(m: Model): any
	local root = m:FindFirstChild("HumanoidRootPart") :: BasePart
	local s = m:GetScale()
	local self: any = setmetatable({ m = m, root = root, s = s, t = random() * 20, trails = {}, emit = {}, wind = {}, heat = 0, hidden = false, on = true, flick = 0 }, Aura)
	-- eyes
	for _, a in m:GetChildren() do
		local h = a:IsA("Accessory") and a:GetAttribute("Piece") == "Eyes" and a:FindFirstChild("Handle") :: BasePart?
		if h then
			for _, side in { -1, 1 } do
				local at = {}
				for i, y in { .42, -.10 } do
					at[i] = make("Attachment", h, { Position = Vector3.new(side * h.Size.X * .42, h.Size.Y * y, 0) })
				end
				table.insert(self.trails, make("Trail", h, {
					Attachment0 = at[1], Attachment1 = at[2], Color = ColorSequence.new(STORM), LightEmission = 1, LightInfluence = 0, Brightness = 2, FaceCamera = true, Lifetime = .42, MinLength = .04,
					Transparency = NS({ 0, .1 }, { .4, .45 }, { 1, 1 }), WidthScale = NS({ 0, 1 }, { 1, .1 }),
				}))
			end
		end
	end
	-- wind circling the body
	local air = make("Part", home(), { Name = "Gale", Size = Vector3.one * .2, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CFrame = root.CFrame })
	self.air = air
	for i = 1, 3 do
		local a0, a1 = make("Attachment", air, {}), make("Attachment", air, {})
		local tr = make("Trail", air, {
			Attachment0 = a0, Attachment1 = a1, Texture = TEX.trail, TextureMode = Enum.TextureMode.Stretch, Color = ColorSequence.new(PALE), LightEmission = .55, LightInfluence = .3, FaceCamera = false, Lifetime = .62, MinLength = .08,
			Transparency = NS({ 0, .35 }, { .5, .6 }, { 1, 1 }), WidthScale = NS({ 0, .25 }, { .3, 1 }, { 1, .5 }),
		})
		table.insert(self.trails, tr)
		self.wind[i] = { a0 = a0, a1 = a1, ph = i * 2.1, w = 2.5 + i * .55, r = (1.75 + i * .35) * s, y = (i - 2) * 1.7 * s }
	end
	-- petals round her, mist at her feet
	local body = make("Part", nil, { Name = "Weather", Size = Vector3.new(5, 5.4, 5) * s, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false })
	local feet = make("Part", nil, { Name = "Weather", Size = Vector3.new(2.6, .2, 2.6) * s, Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false })
	body.Parent, feet.Parent = home(), home()
	self.body, self.feet = body, feet
	local hum = m:FindFirstChildOfClass("Humanoid")
	self.foot = root.Size.Y / 2 + (if hum then hum.HipHeight else 2 * s)
	self.petal, self.mist = petals(body, s), mist(feet, s, true)
	self:arm()
	return self
end
function Aura.arm(self: any) -- lightning on the lance
	local w = self.m:FindFirstChild("Weapon")
	local gem = w and w:FindFirstChild("LanceGem")
	if not gem or self.gem == gem then
		return
	end
	self.gem = gem
	self.arcs = arcs(gem, self.s, STORM)
	self.sparks = make("ParticleEmitter", gem, {
		Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(STORM), LightEmission = 1, LightInfluence = 0, Lifetime = NumberRange.new(.3, .8), Speed = NumberRange.new(.5 * self.s, 2 * self.s),
		SpreadAngle = Vector2.new(180, 180), Size = sized(self.s, { 0, .16, .06 }, { 1, 0 }), Acceleration = Vector3.new(0, 2 * self.s, 0), Rate = 0,
	})
	self.light = make("PointLight", gem, { Color = STORM, Range = 5.5 * self.s, Brightness = 1 })
end
function Aura.step(self: any, dt: number, striking: boolean, far: boolean)
	self.t += dt
	if not self.gem then
		self:arm()
	end
	local on = not (self.hidden or far)
	if on ~= self.on then
		self.on = on
		for _, t in self.trails do
			t.Enabled = on
		end
		if self.light then
			self.light.Enabled = on
		end
	end
	self.heat = if striking then 1 else max(0, self.heat - dt * 1.6)
	local k, s, t = self.heat, self.s, self.t
	self.petal.Rate = if on then 5 + 26 * k else 0
	self.mist.Rate = if on then 2.6 + 4 * k else 0
	if self.arcs then
		self.arcs.Rate = if on then 5 + 17 * k else 0
		self.sparks.Rate = if on then 7 + 30 * k else 0
		self.flick -= dt
		if self.flick <= 0 then
			self.flick = .04 + random() * .12
			self.light.Brightness = (.7 + random() * .8 + k * 1.6) * lamp()
		end
	end
	if not on then
		return
	end
	local p = self.root.Position
	self.air.CFrame = CFrame.new(p)
	self.body.CFrame = CFrame.new(p)
	self.feet.CFrame = CFrame.new(p - Vector3.new(0, self.foot - .3 * s, 0))
	for _, w in self.wind do
		local a = t * w.w + w.ph
		local r = w.r * (1 + .16 * sin(t * 1.3 + w.ph)) * (1 + .15 * k)
		local y = w.y + sin(t * .9 + w.ph * 2) * 1.1 * s
		local at = Vector3.new(cos(a) * r, y, sin(a) * r)
		local h = (.16 + .12 * sin(t * 2.1 + w.ph)) * s
		w.a0.Position, w.a1.Position = at + Vector3.new(0, h, 0), at - Vector3.new(0, h, 0)
	end
end
function Aura.stop(self: any)
	for _, p in { self.air, self.body, self.feet } do
		p:Destroy()
	end
end

------------------------------------------------------------------- moves
function S.gather(at: Instance, s: number, dur: number, color: Color3) -- lightning crawling to the point of the lance
	local e = arcs(at, s, color)
	e.Rate, e.Size = 24, sized(s, { 0, .8, .4 }, { 1, 1.6, .5 })
	local l = make("PointLight", at, { Color = color, Range = 11 * s, Brightness = 0 })
	tween(l, dur, { Brightness = 3 * lamp() }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(dur, function()
		e.Enabled = false
		tween(l, .2, { Brightness = 0 })
	end)
	Debris:AddItem(e, dur + .3)
	Debris:AddItem(l, dur + .3)
end
function S.gust(pos: Vector3, foot: number, s: number, color: Color3, dur: number) -- she folds into the wind, or steps out of it
	local fx = {}
	for i = 1, 2 do
		local f = shape("Funnel", if i == 1 then PALE else color, if i == 1 then .55 else 1.2)
		local k = if i == 1 then 1 else .62
		f.Size = Vector3.new(3.1 * k, 7.4, 3.1 * k) * s
		f.CFrame = CFrame.new(pos + Vector3.new(0, 7.4 / 2 * s - foot, 0)) * CFrame.Angles(0, random() * 6, 0)
		f.Parent = home()
		fx[i] = { f, 1 / k }
		tween(f, dur, { Transparency = 1, Size = Vector3.new(5.2 * k, 8.6, 5.2 * k) * s }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(f, dur + .05)
	end
	local r = shape("Ring", PALE, .7)
	r.Size = Vector3.new(4, .5, 4) * s
	r.CFrame = CFrame.new(pos + Vector3.new(0, .25 * s - foot, 0))
	r.Parent = home()
	tween(r, dur * 1.1, { Transparency = 1, Size = Vector3.new(12, .5, 12) * s })
	Debris:AddItem(r, dur * 1.1)
	fx[3] = { r, .8 }
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < dur do
			local dt = task.wait()
			for _, f in fx do
				if f[1].Parent then
					f[1].CFrame *= CFrame.Angles(0, -9 * f[2] * dt, 0)
				end
			end
		end
	end)
	local a = burst(pos, 3)
	local p = petals(a, s)
	p.Speed, p.Drag = NumberRange.new(5 * s, 13 * s), 2.4
	p:Emit(34)
	local g = burst(pos - Vector3.new(0, foot - .6 * s, 0), 3)
	mist(g, s, false):Emit(12)
	arcs(a, s * 1.7, color):Emit(5)
	local l = make("PointLight", a, { Color = color, Range = 14 * s, Brightness = 3 * lamp() })
	tween(l, dur, { Brightness = 0 })
end
-- a wind blade or a funnel in flight; step it along, then stop it
local Move = {}
Move.__index = Move
local side = 1
function S.blade(pos: Vector3, dir: Vector3, color: Color3): any
	side = -side
	local list = {}
	for i, q in { { 13, 1, 24, color:Lerp(WHITE, .35), 1.5 }, { 12, .92, 24, PALE, .5 }, { 7, .8, -62, PALE, .7 } } do
		local p = shape("Blade", q[4], q[5])
		p.Size = Vector3.new(q[1], .5, q[1] * .46) * 1
		p.Parent = home()
		list[i] = { p = p, cf = CFrame.Angles(0, 0, math.rad(q[3] * side)) * CFrame.new(0, 0, (1 - q[2]) * 14), spin = 0, size = p.Size }
	end
	local core = make("Part", home(), { Size = Vector3.new(9, 2.6, 1), Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CFrame = CFrame.lookAlong(pos, dir) })
	local m, pt, a = mist(core, 1.1, false), petals(core, 1.7), arcs(core, 1.7, color)
	m.Rate, pt.Rate, a.Rate = 26, 16, 16
	m.Speed, m.Lifetime = NumberRange.new(1, 4), NumberRange.new(.4, .9)
	make("PointLight", core, { Color = color, Range = 15, Brightness = 2 * lamp() })
	return setmetatable({ list = list, core = core, t = 0, grow = .16, em = { m, pt, a } }, Move)
end
function S.funnel(pos: Vector3, color: Color3): any
	local list = {}
	for i, q in { { 9.4, 12.5, PALE, .35, -7 }, { 7, 11, Color3.fromRGB(168, 174, 206), .3, -10.5 }, { 4, 9.5, color, 1.1, -15 } } do
		local p = shape("Funnel", q[3], q[4])
		p.Size = Vector3.new(q[1], q[2], q[1])
		p.Parent = home()
		list[i] = { p = p, cf = CFrame.new(0, q[2] / 2 - 2.3, 0), spin = q[5], size = p.Size, turn = i * 2 }
	end
	local r = shape("Ring", PALE, .5)
	r.Size = Vector3.new(11, .9, 11)
	r.Parent = home()
	list[4] = { p = r, cf = CFrame.new(0, -1.9, 0), spin = -6, size = r.Size, turn = 0 }
	local core = make("Part", home(), { Size = Vector3.new(5, 9, 5), Transparency = 1, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CFrame = CFrame.new(pos) })
	local low = make("Attachment", core, { Position = Vector3.new(0, -5.6, 0) })
	local m, pt, a = mist(low, 1.5, false), petals(core, 2.1), arcs(core, 2.6, color)
	m.Rate, pt.Rate, a.Rate = 15, 20, 9
	pt.Acceleration = Vector3.new(0, 5, 0)
	make("PointLight", core, { Color = color, Range = 18, Brightness = 1.6 * lamp() })
	return setmetatable({ list = list, core = core, up = true, t = 0, grow = .35, em = { m, pt, a } }, Move)
end
function Move.step(self: any, dt: number, cf: CFrame)
	self.t += dt
	local k = clamp(self.t / self.grow, 0, 1)
	k = 1 - (1 - k) * (1 - k)
	local base = if self.up then CFrame.new(cf.Position) * CFrame.Angles(sin(self.t * 2.3) * .07, 0, cos(self.t * 1.9) * .07) else cf
	for _, q in self.list do
		if q.spin ~= 0 then
			q.turn += q.spin * dt
		end
		if k < 1 then
			q.p.Size = q.size * (.25 + .75 * k)
		elseif not q.full then
			q.full = true
			q.p.Size = q.size
		end
		q.p.CFrame = base * q.cf * CFrame.Angles(0, q.turn or 0, 0)
	end
	self.core.CFrame = if self.up then CFrame.new(cf.Position + Vector3.new(0, 3.4, 0)) else cf
end
function Move.stop(self: any)
	for _, q in self.list do
		tween(q.p, .28, { Transparency = 1, Size = q.size * 1.25 })
		Debris:AddItem(q.p, .3)
	end
	for _, e in self.em do
		e.Enabled = false
	end
	local l = self.core:FindFirstChildOfClass("PointLight")
	if l then
		tween(l, .25, { Brightness = 0 })
	end
	Debris:AddItem(self.core, 2.4)
end
return S
