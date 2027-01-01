-- What a blow leaves on the ground for about a second: dark ink out of the dream, sea water out of the drowned, chips off stone,
-- a little spilt light out of spirits. Thrown the way the weapon was going, lying on the ground as it really slopes. Pooled and capped.
local TweenService = game:GetService("TweenService")
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local me = game:GetService("Players").LocalPlayer

local Marks = { cap = 44, each = 8, life = 1.15, log = nil } -- log: the tests listen here
local bin = Instance.new("Folder")
bin.Name = "Marks"
bin.Parent = workspace
local pool, at = {}, 0

local function take()
	at = at % Marks.cap + 1
	local q = pool[at]
	if not q then
		local p = Instance.new("Part")
		p.Name = "Mark"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size, p.Transparency = Vector3.one, 1
		local mesh = Instance.new("SpecialMesh")
		mesh.Parent = p
		p.Parent = bin
		q = { p = p, mesh = mesh, n = 0 }
		pool[at] = q
	end
	q.n += 1
	return q
end
local function tween(o, t, goal, style, dir)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal):Play()
end

local LOOK = {
	ink = { Enum.MeshType.Sphere, Enum.Material.SmoothPlastic, 0.12, 0.1 }, -- mesh, material, how clear, how thick
	light = { Enum.MeshType.Sphere, Enum.Material.Neon, 0.35, 0.06 },
	chip = { Enum.MeshType.Brick, Enum.Material.Slate, 0, 0.5 },
}
local function lay(g, n, dir, stuff, wide, long)
	local q = take()
	local mine, p, look = q.n, q.p, LOOK[stuff.kind]
	local along = dir - n * dir:Dot(n)
	along = if along.Magnitude > 0.05 then along.Unit else n:Cross(Vector3.xAxis).Unit
	local thick = look[4] * (if stuff.kind == "chip" then wide else 1)
	q.mesh.MeshType = look[1]
	p.Material, p.Color = look[2], stuff.color
	p.CFrame = CFrame.fromMatrix(g + n * (if stuff.kind == "chip" then thick * 0.5 else 0.03), along:Cross(n), n) * (if stuff.kind == "chip" then CFrame.Angles(math.random() * 0.7, math.random() * 6.28, math.random() * 0.7) else CFrame.identity)
	q.mesh.Scale = Vector3.new(wide * 0.3, thick, long * 0.3)
	p.Transparency = look[3]
	tween(q.mesh, 0.09, { Scale = Vector3.new(wide, thick, long) })
	if Marks.log then
		Marks.log(p, g, n, along)
	end
	task.delay(Marks.life * 0.66, function()
		if q.n == mine then
			tween(p, Marks.life * 0.34, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(q.mesh, Marks.life * 0.34, { Scale = Vector3.new(wide * 0.8, thick * 0.3, long * 0.85) })
		end
	end)
end

-- from: where the body stands. dir: the way the blow drives. spec: { drops, size, how far they fly }
function Marks.throw(from, dir, stuff, spec, k, scale)
	local cam = workspace.CurrentCamera.CFrame.Position
	local d = (from - cam).Magnitude
	if d > 110 then
		return 0
	end
	local thrift = (me and me:GetAttribute("P_oLook") or 0) -- the Picture setting: lighter and lightest leave less behind
	local n = math.clamp(math.floor((if thrift >= 3 then 0.35 elseif thrift == 2 then 0.65 else 1) * spec[1] * k * (if d > 60 then 0.5 else 1) + 0.5), 1, Marks.each)
	local side = Vector3.new(-dir.Z, 0, dir.X)
	for i = 1, n do
		local u = (i - 0.5) / n -- the big ones fall near, the small ones fly on
		local far = (0.6 + spec[3] * u ^ 1.4 * (0.75 + math.random() * 0.5)) * scale ^ 0.5
		local pos = from + dir * far + side * (math.random() - 0.5) * (0.5 + far * 0.34)
		task.delay(0.06 + far * 0.022, function()
			local g, normal = Vfx.floor(pos)
			if g == pos or math.abs(g.Y - from.Y) > 9 * scale + 4 then
				return -- nothing under it to fall on
			end
			local wide = spec[2] * (1.15 - 0.7 * u) * (0.8 + math.random() * 0.5) * (0.8 + 0.25 * k) * scale ^ 0.4
			lay(g, normal, dir, stuff, wide, wide * (if stuff.kind == "chip" then 1.2 else 1.5 + 1.6 * u))
		end)
	end
	return n
end
return Marks
