-- Weight in the legs. The stick says where to go; this decides how fast a body can answer: gathering speed over a few
-- steps, a planted stop, a push off the other way, the way speed carries through the air. The engine's own walk does the
-- moving, so stairs, slopes, moving floors and walls stay its business.
local V3, V0 = Vector3.new, Vector3.zero
local exp, min, max, clamp = math.exp, math.min, math.max, math.clamp
local M = { v = V0, raw = V0, ask = V0, heavy = 0, face = nil }
local MARK = 0.9985 -- how long the direction we write is, so that we can tell our own words from the player's
local me = game:GetService("Players").LocalPlayer
local controls, looked = nil, -9
local function flat(v)
	return V3(v.X, 0, v.Z)
end
-- the stock control script knows best what thumbs and keys are doing. Its answer is in the space of the camera
local function sticks()
	if not controls and os.clock() - looked > 1 then
		looked = os.clock()
		local ps = me and me:FindFirstChild("PlayerScripts")
		local pm = ps and ps:FindFirstChild("PlayerModule")
		if pm then
			local ok, c = pcall(function()
				return require(pm):GetControls()
			end)
			controls = if ok and type(c) == "table" and c.GetMoveVector then c else nil
		end
	end
	if not controls then
		return nil
	end
	local ok, v = pcall(controls.GetMoveVector, controls)
	if not ok or typeof(v) ~= "Vector3" then
		controls = nil
		return nil
	end
	local cf = workspace.CurrentCamera.CFrame
	local look = flat(cf.LookVector)
	look = if look.Magnitude > 0.01 then look.Unit else flat(cf.UpVector).Unit
	local d = V3(-look.Z, 0, look.X) * v.X - look * v.Z
	return if d.Magnitude > 1 then d.Unit elseif d.Magnitude < 0.05 then V0 else d
end

-- what the player asks for right now: direction and how far the stick is pushed
function M.read(hum)
	local s = sticks()
	local d = flat(hum.MoveDirection)
	if s then
		M.raw = s
	elseif math.abs(d.Magnitude - MARK) > 2e-4 then -- no such script here: whatever was asked of the body since our own last word
		M.raw = d
	end
	return M.raw
end

-- after a hard landing the first steps are slow
function M.land(k)
	M.heavy = max(M.heavy, k)
	M.v *= 1 - 0.75 * min(1, k * 3)
end

-- one physics step. top: the speed the player may have now. driven: something else is moving the body (a roll, a lunge, a climb)
function M.step(dt, root, hum, top, driven, air)
	local real = flat(root.AssemblyLinearVelocity)
	M.heavy = max(0, M.heavy - dt)
	if driven then
		M.v = if real.Magnitude > 60 then real.Unit * 60 else real
		M.ask = M.raw * top
		M.held = 0
	else
		local ask = M.raw * top * (if M.heavy > 0 then 0.35 else 1)
		local v = M.v
		-- never keep more speed than the body has: a wall takes it away
		local sp = v.Magnitude
		if sp > 1 then
			local along = real:Dot(v / sp)
			M.held = if along < sp - 5 then (M.held or 0) + dt else 0
			if M.held > 0.07 then
				v = v / sp * max(0, along + 5)
				sp = v.Magnitude
			end
		end
		local gap = ask - v
		local need = gap.Magnitude
		if need > 1e-3 then
			local a
			local cos = if sp > 0.5 and ask.Magnitude > 0.5 then ask.Unit:Dot(v / sp) else 1
			if air then
				a = 26 + 3 * need
			elseif ask.Magnitude < 0.5 or cos < -0.25 then
				a = if cos < -0.25 then 84 + 2.2 * sp else 72 + 1.2 * sp -- heels in. A jog stops in a step, a sprint needs two
			elseif ask.Magnitude < sp - 0.5 and cos > 0.8 then
				a = 48 + 3 * need -- easing off
			else
				a = max(56 + 5 * need - 1.5 * max(0, sp - 14), 30, 9 * sp * (1 - cos) + 60 * min(1, 3 * (1 - cos)))
			end
			v = if need <= a * dt then ask else v + gap / need * a * dt
		end
		M.v, M.ask = v, ask
	end
	local s = M.v.Magnitude
	M.hum, M.word = hum, if driven then nil elseif s > 0.05 then M.v / s * MARK else V0
	if s > 0.05 and not driven then
		hum.WalkSpeed = s / MARK
		hum:Move(M.v / s * MARK, false)
	elseif not driven then
		hum.WalkSpeed = 0
		hum:Move(V0, false)
	else
		hum.WalkSpeed = top
	end
	return M.v
end

-- the body comes round to a new heading in a few frames, slower the faster it runs. Returns the way to face
function M.turn(dt, root, to, pace)
	local now = M.face or flat(root.CFrame.LookVector)
	if M.idle then -- something else has been turning the body
		now = flat(root.CFrame.LookVector)
	end
	M.idle = false
	now = if now.Magnitude > 1e-3 then now.Unit else to
	local a = math.atan2(now.Z * to.X - now.X * to.Z, now.X * to.X + now.Z * to.Z)
	local k = 1 - exp(-dt * (15 - 4 * clamp((pace - 15) / 16, 0, 1)))
	local r = CFrame.fromAxisAngle(Vector3.yAxis, a * k) * now
	M.face = flat(r).Unit
	return M.face
end
function M.halt(hum)
	if M.v.Magnitude > 0.05 and hum then
		hum:Move(V0, false)
	end
	M.v, M.ask, M.idle, M.word = V0, V0, true, nil
end
-- The body walks where it was last told to before the frame is drawn, and the stock control script speaks at that moment:
-- "stop" the instant a key is let go, "the other way" the instant it is turned. So our word comes right after its own,
-- or the body would stop dead while the legs are still braking
game:GetService("RunService"):BindToRenderStep("BelltideStride", Enum.RenderPriority.Input.Value + 5, function()
	if M.word and M.hum and M.hum.Parent then
		M.hum:Move(M.word, false)
	end
end)
return M
