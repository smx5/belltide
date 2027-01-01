-- The mark a blade leaves in the air: one curved streak along the way the tip went, thin and bright at the edge, fading
-- inward and behind. A Trail joins one frame to the next with straight pieces, and a fast cut came out as a sheet of glass.
local RunService = game:GetService("RunService")
local Ribbon = {}
Ribbon.__index = Ribbon
local WHITE = Color3.new(1, 1, 1)
local STREAK = "rbxassetid://140563570638162"
local me = game:GetService("Players").LocalPlayer
local all = {}
-- how far out along the blade, how wide against its length, how clear at its best, glow, towards white
local LAYERS = { { 0.985, 0.045, 0, 1, 0.7 }, { 0.9, 0.2, 0.5, 0.55, 0.25 }, { 0.72, 0.34, 0.8, 0.2, 0 } }

function Ribbon.new(w, color)
	local self = setmetatable({ blades = {}, color = color, on = false, heavy = false, held = false, parts = {} }, Ribbon)
	self:blade(w)
	all[w] = self
	w.Destroying:Connect(function()
		self:destroy()
	end)
	return self
end
function Ribbon:blade(w)
	local tip, hilt = w:FindFirstChild("Tip"), w:FindFirstChild("Hilt")
	if tip and hilt then
		table.insert(self.blades, { w = w, tip = tip, hilt = hilt, pts = {}, layers = { {}, {}, {} }, used = 0 })
	end
end
function Ribbon:destroy()
	for _, b in self.blades do
		for _, l in b.layers do
			for _, s in l do
				s.beam:Destroy()
				s.a:Destroy()
				s.b:Destroy()
			end
		end
		b.layers = { {}, {}, {} }
	end
	all[self.blades[1] and self.blades[1].w or 0] = nil
	self.blades = {}
end
local function seg(list, i, l)
	local s = list[i]
	if not s then
		local a, b, m = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		a.Parent, b.Parent = workspace.Terrain, workspace.Terrain
		m.Attachment0, m.Attachment1, m.FaceCamera, m.Segments = a, b, true, 6
		m.Texture, m.TextureMode = STREAK, Enum.TextureMode.Stretch
		m.LightEmission, m.LightInfluence, m.Brightness = l[4], 1 - l[4], if l[4] == 1 then 2.2 else 1
		m.Parent = workspace.Terrain
		s = { a = a, b = b, beam = m }
		list[i] = s
	end
	return s
end
local function frame(at, dir)
	local up = if math.abs(dir.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis
	local z = dir:Cross(up).Unit
	return CFrame.fromMatrix(at, dir, z:Cross(dir), z)
end
function Ribbon:step(dt, eye)
	local life = if self.heavy then 0.2 else 0.15
	for _, b in self.blades do
		local pts = b.pts
		local tip, hilt = b.tip.WorldPosition, b.hilt.WorldPosition
		local last = pts[#pts]
		for i = #pts, 1, -1 do
			pts[i].age += if self.held then dt * 0.3 else dt -- while the blow hangs, so does its mark
			if pts[i].age > life then
				table.remove(pts, i)
			end
		end
		if self.on and (not last or (last.tip - tip).Magnitude > 0.15) then
			if last and (last.tip - tip).Magnitude > 16 then
				table.clear(pts)
			end
			table.insert(pts, { tip = tip, hilt = hilt, age = 0 })
		end
		local n = #pts
		local plain = (tip - eye).Magnitude > 50 or (me:GetAttribute("P_oLook") or 0) ~= 0 -- far off, or a slower device: the bright edge alone
		for li, l in LAYERS do
			local list = b.layers[li]
			local used = if plain and li > 1 then 0 else math.max(0, n - 1)
			for i = 1, used do
				local p, q = pts[i], pts[i + 1]
				local function at(k)
					local o = pts[math.clamp(k, 1, n)]
					return o.hilt:Lerp(o.tip, l[1])
				end
				local p0, p1 = at(i), at(i + 1)
				local chord = p1 - p0
				local s = seg(list, i, l)
				if chord.Magnitude < 0.02 then
					s.beam.Enabled = false
					continue
				end
				local t0 = if i > 1 then (p1 - at(i - 1)) / 2 else chord * 1.5 - (at(i + 2) - p0) / 4
				local t1 = if i + 1 < n then (at(i + 2) - p0) / 2 else chord * 1.5 - (p1 - at(i - 1)) / 4
				t0, t1 = if t0.Magnitude > 0.01 then t0 else chord, if t1.Magnitude > 0.01 then t1 else chord
				s.a.CFrame, s.b.CFrame = frame(p0, t0.Unit), frame(p1, t1.Unit)
				s.beam.CurveSize0, s.beam.CurveSize1 = t0.Magnitude / 3, t1.Magnitude / 3
				-- seen from the side the swept face is thin, seen from above it is broad
				local blade = q.tip - q.hilt
				local face = blade:Cross(chord)
				local open = if li == 1 or face.Magnitude < 0.01 then 1 else 0.22 + 0.78 * math.abs(face.Unit:Dot((p1 - eye).Unit))
				local w = blade.Magnitude * l[2] * open * (if self.heavy then 1.35 else 1)
				local f0, f1 = p.age / life, q.age / life
				s.beam.Width0, s.beam.Width1 = w * (1 - f0 * 0.75), w * (1 - f1 * 0.75)
				s.beam.Transparency = NumberSequence.new(1 - (1 - l[3]) * (1 - f0) ^ 1.3, 1 - (1 - l[3]) * (1 - f1) ^ 1.3)
				local c = if self.heavy then self.color:Lerp(Color3.fromRGB(255, 196, 128), 0.4) else self.color
				s.beam.Color = ColorSequence.new(c:Lerp(WHITE, l[5]))
				s.beam.Enabled = true
			end
			for i = used + 1, #list do
				list[i].beam.Enabled = false
			end
		end
	end
end
RunService.PostSimulation:Connect(function(dt)
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, r in all do
		local busy = r.on
		for _, b in r.blades do
			busy = busy or #b.pts > 0
		end
		if busy or r.was then -- one step more than there are points, which puts the last of it out
			r.was = busy
			r:step(dt, eye)
		end
	end
end)
return Ribbon
