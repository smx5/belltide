-- The sign before each guardian, and what the ground and the air do while it arrives. The body itself moves in Clips.Enter...
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local D = require(RS:WaitForChild("Shared"):WaitForChild("Data"))
local V3, rgb = Vector3.new, Color3.fromRGB

return function(Fx, kit)
	local Vfx, Audio = kit.Vfx, kit.Audio
	local Sign, Land = {}, {}

	local function ball(size, at, color, life)
		local p = Instance.new("Part")
		p.Shape, p.Material, p.Color = Enum.PartType.Ball, Enum.Material.Neon, color
		p.Size, p.Position = Vector3.one * size, at
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = workspace
		task.delay(life, p.Destroy, p)
		return p
	end
	local function move(p, dur, to, style, dir)
		TweenService:Create(p, TweenInfo.new(dur, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.In), to):Play()
	end

	-- the Vesper Knight: one star leaves the sky
	function Sign.VesperKnight(at, color, sec)
		local from = at + V3(-90, 260, -60)
		local star = ball(5, from, color:Lerp(rgb(255, 255, 255), 0.5), sec + 0.1)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = V3(0, 2, 0), V3(0, -2, 0)
		a.Parent, b.Parent = star, star
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1, tr.Color, tr.LightEmission, tr.Lifetime = a, b, ColorSequence.new(color), 1, 0.7
		tr.Transparency = NumberSequence.new(0.2, 1)
		tr.Parent = star
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = color, 60, 4
		l.Parent = star
		Audio.play("shimmer", nil, 0.5, 1.2)
		move(star, sec, { Position = at + V3(0, 2, 0) }, Enum.EasingStyle.Cubic)
		Vfx.ring(at, 26, 6, sec, color, 6)
	end
	function Land.VesperKnight(at, color)
		Vfx.boom(at, 26, color, "ult")
		Vfx.debris(at, 14, 16)
		Vfx.shake(1.4, 0.9)
		Audio.play("boom", at, 0.7, 1.2)
		task.delay(2.2, function()
			Audio.play("metal", at, 0.55, 1.2)
		end)
	end

	-- the Bellringer: three strokes from under the ground, each nearer
	function Sign.Bellringer(at, color, sec)
		for i = 0, 2 do
			task.delay(i * sec / 3, function()
				Audio.play("bell", at, 0.42 + i * 0.05, 1 + i * 0.2)
				Vfx.ring(at, 44 - i * 13, 4, 0.45, color, 10)
				Vfx.debris(at, 5 + i * 4, 6 + i * 3)
				Vfx.shake(0.3 + i * 0.25, 0.35)
			end)
		end
	end
	function Land.Bellringer(at, color)
		Vfx.boom(at, 20, color, "ground")
		Vfx.debris(at, 11, 16)
		Vfx.shake(1.1, 0.7)
		Audio.play("rock", at, 0.5, 1.3)
		for i, t in { 0.6, 1.4, 1.9 } do -- each hand that comes down
			task.delay(t, function()
				Vfx.debris(at, 8, 7)
				Vfx.shake(0.5 + i * 0.1, 0.25)
				Audio.play("rock", at, 0.62 + i * 0.05)
			end)
		end
		task.delay(2.4, function()
			Audio.play("roarBig", at)
			Vfx.ring(at, 3, 40, 0.8, color, 12)
			Vfx.shake(0.9, 0.9)
		end)
	end

	-- the Pale Prior: eight lights, one after another, and then he is let down between them
	local lights = {}
	function Sign.PalePrior(at, color, sec)
		for i = 1, 8 do
			task.delay((i - 1) * sec / 8, function()
				local a = i / 8 * 6.283
				local p = Vfx.floor(at + V3(math.cos(a) * 20, 0, math.sin(a) * 20)) + V3(0, 3, 0)
				local b = ball(1.6, p, color:Lerp(rgb(255, 255, 255), 0.4), 5.4)
				lights[i] = b
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness = color, 22, 2
				l.Parent = b
				Vfx.emit("glow", p, 8, color, 1)
				Audio.play("bell2", p, 0.8 + i * 0.1, 0.8)
			end)
		end
	end
	function Land.PalePrior(at, color)
		Vfx.pillar(at, 7, 90, color, 2.2)
		Audio.play("shimmer", nil, 0.6, 1.1)
		for i, b in lights do -- they rise with his hands, then go out together
			if b.Parent then
				move(b, 1.9, { Position = b.Position + V3(0, 9, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.delay(2.4, function()
					if b.Parent then
						Vfx.emit("glow", b.Position, 6, color, 1)
						b:Destroy()
					end
				end)
			end
		end
		table.clear(lights)
		task.delay(2.4, function()
			Audio.play("bell", at, 0.6, 1.1)
			Vfx.ring(at, 2, 30, 0.9, color, 5)
		end)
	end

	-- the Gale Widow: the wind walks in from three sides
	function Sign.GaleWidow(at, color, sec)
		Audio.play("swingBig", at, 0.35, 1.4)
		for k = 0, 2 do
			task.spawn(function()
				for i = 0, 8 do
					local f = i / 8
					local a, r = k * 2.094 + f * 3.4, 46 * (1 - f) + 2
					local p = Vfx.floor(at + V3(math.cos(a) * r, 0, math.sin(a) * r))
					Vfx.ring(p, 1, 6, 0.35, color, 5)
					Vfx.emit("smoke", p + V3(0, 2, 0), 3, rgb(200, 206, 214), 1.4)
					task.wait(sec / 9)
				end
			end)
		end
	end
	function Land.GaleWidow(at, color)
		Vfx.boom(at, 18, color, "arrive")
		Vfx.shake(0.8, 0.6)
		Audio.play("swingBig", at, 0.5, 1.4)
		for i = 0, 5 do
			task.delay(i * 0.26, Vfx.ring, at + V3(0, 0.4, 0), 14 - i * 1.6, 4, 0.4, color, 4)
		end
		task.delay(1.85, function()
			Audio.play("zap", at, 0.7, 1.3)
			Vfx.zap(at + V3(0, 70, 0), at)
			Vfx.ring(at, 2, 34, 0.6, color, 9)
			Vfx.shake(1, 0.4)
		end)
	end

	function Sign.Leviathan(at, color)
		Audio.play("growl", at, 0.5, 1.4)
		Vfx.ring(at, 40, 6, 1.2, color, 12)
	end
	function Land.Leviathan(at, color)
		Vfx.geyser(at, 20, color)
		Vfx.debris(at, 18, 18)
		Vfx.shake(1.6, 1.2)
		Audio.play("splash", at, 0.5, 1.4)
		Audio.play("boom", at, 0.6, 1.2)
		for _, t in { 0.6, 1.4 } do
			task.delay(t, function()
				Vfx.debris(at, 12, 9)
				Vfx.shake(0.7, 0.3)
				Audio.play("rock", at, 0.5)
			end)
		end
		task.delay(2.4, function()
			Audio.play("roarBig", at, 0.85, 1.2)
			Vfx.ring(at, 4, 60, 1, color, 16)
			Vfx.shake(1.3, 1)
		end)
	end

	function Sign.ThornRegent(at, color, sec)
		for i = 0, 11 do -- thorns come up in a ring and close in
			task.delay(i * sec / 14, function()
				local a = i * 2.4
				local r = 24 - i * 1.7
				local p = Vfx.floor(at + V3(math.cos(a) * r, 0, math.sin(a) * r))
				Vfx.debris(p, 2, 3)
				Vfx.emit("glow", p, 5, color, 1)
				Audio.play("wood", p, 0.6 + i * 0.04, 0.8)
			end)
		end
	end
	function Land.ThornRegent(at, color)
		Vfx.emit("glow", at + V3(0, 3, 0), 30, color, 1.6)
		Audio.play("shimmer", at, 0.55, 1.1)
		Vfx.ring(at, 18, 5, 0.9, color, 5)
		task.delay(1.5, function() -- and it opens
			Vfx.boom(at, 22, color, "arrive")
			Vfx.emit("glow", at + V3(0, 6, 0), 40, color, 2)
			Vfx.shake(0.7, 0.6)
			Audio.play("bell2", at, 0.6, 1.4)
		end)
	end

	function Fx.omen(kind, at)
		if not kit.inDream() then
			return
		end
		local color = D.Enemies[kind].color
		kit.look(at, D.Omen)
		Sign[kind](at, color, D.Omen)
		task.delay(D.Omen + 0.05, Land[kind], at, color)
	end
	-- what walks in front of it
	function Fx.horn(at, wave)
		if not kit.inDream() then
			return
		end
		Audio.play("bell", nil, if wave == 1 then 0.5 else 0.42, 1.2)
		Audio.play("roar", at, 0.7, 0.8)
		Vfx.ring(at, 4, 36, 0.8, rgb(150, 110, 190), 6)
	end
end
