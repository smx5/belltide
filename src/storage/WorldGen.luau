--!strict
--!native
--!optimize 2
-- Sculpts the island. W.use(shift) picks which version of it, W.build(...) writes the ground.
-- Run at edit time for the whole island, and by the server between runs for the circle a shift changes.
local RS = game:GetService("ReplicatedStorage")
local Realm = require(RS.Shared.Realm) :: any
local W = {}
local noise, clamp, sqrt, floor, max, min, abs = math.noise, math.clamp, math.sqrt, math.floor, math.max, math.min, math.abs
local M = Enum.Material

local function smooth(a: number, b: number, x: number): number
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end
local function fbm(x: number, z: number, f: number, seed: number): number
	local v, amp = 0, 0.5
	for _ = 1, 4 do
		v += noise(x * f, z * f, seed) * amp
		f *= 2.03
		amp *= 0.5
	end
	return v
end
local function ridge(x: number, z: number, f: number, seed: number): number -- 0..1, sharp crests
	local v, amp = 0, 0.6
	for _ = 1, 3 do
		v += (1 - min(1, abs(noise(x * f, z * f, seed)) * 2.4)) * amp
		f *= 2.1
		amp *= 0.42
	end
	return v
end
W.smooth, W.lerp, W.fbm = smooth, lerp, fbm

type Poi = { x: number, z: number, h: number, r: number, id: string }
type Road = { ax: number, az: number, ah: number, bx: number, bz: number, bh: number, len: number, k: number, ta: number, tb: number }
local pois: { Poi }, roads: { Road } = {}, {}
local near: { Poi }, nearR: { Road } = {}, {}
local shift: any, shiftId = nil, ""

-- flat shelves with hard drops between them; here and there a drop eases into a slope you can walk
local function shelf(H: number, x: number, z: number): number
	local STEP, BASE = 44, 14
	if H > 190 then -- mountains climb in bigger strides
		STEP, BASE = 78, 190
	end
	local u = (max(H, BASE) - BASE) / STEP
	local i = floor(u)
	local f = u - i
	local soft = smooth(0.1, 0.3, noise(x / 250, z / 250, 17.7))
	local hw = lerp(0.018, 0.42, soft)
	return BASE + (i + 0.9 * smooth(0.5 - hw, 0.5 + hw, f) + 0.1 * f) * STEP
end
-- the land before anything was built on it. Returns height, marsh, distance inland, how deep inside the shift
local function natural(x: number, z: number): (number, number, number, number, number?)
	local r = sqrt(x * x + z * z)
	local cx, cz = x / max(r, 1), z / max(r, 1)
	local R = 1880 + 190 * noise(cx * 1.4, cz * 1.4, 9.2) + 120 * noise(cx * 4.1, cz * 4.1, 2.7) + 44 * noise(x / 90, z / 90, 5)
	local d = R - r
	if d < -150 then
		return -44, 0, d, 0
	end
	local cliff = smooth(0.38, 0.58, 0.5 - z / 2100 + 0.5 * noise(cx * 2, cz * 2, 14))
	local north = smooth(1000, -1400, z)
	local t = (fbm(x, z, 1 / 640, 21.5) + 0.5) * 4
	local H = 30 + 104 * north + (t / 4 - 0.5) * lerp(150, 210, north) + 9 * fbm(x, z, 1 / 70, 4.4)
	for _, m in Realm.Mountains do
		local q = sqrt((x - m[1]) ^ 2 + (z - m[2]) ^ 2)
		if q < m[3] then
			local w = 1 - q / m[3]
			w = w * w * (3 - 2 * w)
			H += w * m[4] * (0.3 + 0.95 * ridge(x, z, 1 / 330, 3.3))
		end
	end
	local rv = abs(noise(x / 760, z / 760, 31.4) + 0.12 * noise(x / 140, z / 140, 6.6))
	local cut = 1 - smooth(0.035, 0.075, rv)
	H -= cut * lerp(50, 105, north) * smooth(0, 120, d)
	for _, p in Realm.POI do -- the land leans towards the places built on it, so they stand on shelves of their own
		if p.h then
			local q = sqrt((x - p.x) ^ 2 + (z - p.z) ^ 2)
			if q < p.r + 260 then
				H = lerp(H, p.h, 1 - smooth(p.r, p.r + 260, q))
			end
		end
	end
	local water: number? = nil
	local run = 0.015 + 0.03 * max(0, noise(x / 170, z / 170, 23.3)) -- the stream, wider in places
	if rv < run + 0.008 and d > 235 and H < 190 then
		local level = 14 + math.round((max(H, 14) - 14) / 44) * 44
		H = lerp(shelf(H, x, z), level - 1.7, 1 - smooth(run, run + 0.008, rv))
		water = level - 0.5
	else
		H = shelf(H, x, z)
	end
	local marsh = 1 - smooth(170, 380, sqrt((x + 1000) ^ 2 + (z - 1080) ^ 2))
	H = lerp(H, 2 + 12 * noise(x / 44, z / 44, 8.8) + 4 * noise(x / 15, z / 15, 1.8), marsh)
	H = max(H, 5 - 7 * marsh)
	local w = 0
	if shift then
		local q = sqrt((x - shift.x) ^ 2 + (z - shift.z) ^ 2)
		w = 1 - smooth(shift.r * 0.68, shift.r, q)
		if w > 0 then
			if shiftId == "Frost" then
				H = lerp(H, shelf(H + w * (40 + 170 * ridge(x, z, 1 / 330, 7.7)), x, z), smooth(0, 0.2, w))
			elseif shiftId == "Ember" then
				local rim = math.exp(-((q - 285) / 62) ^ 2)
				H = lerp(H, lerp(H * 0.6 + 40, 44 + 6 * noise(x / 24, z / 24, 3), 1 - smooth(200, 270, q)) + rim * (110 + 90 * ridge(x, z, 1 / 120, 2.2)), w)
			elseif shiftId == "Rot" then
				H = lerp(H, 3.5 + 13 * noise(x / 46, z / 46, 5.1) + 5 * noise(x / 17, z / 17, 9), w)
				marsh = max(marsh, w)
			else
				H = lerp(H, 13 + 2 * noise(x / 40, z / 40, 1), w)
			end
		end
	end
	if marsh > 0.05 then
		H = max(H, -1.5) -- wading depth, never deeper
		water = nil
	end
	if w > 0.03 then
		water = nil
	end
	if H > 380 then
		H = 380 + (H - 380) * 0.3 -- nothing climbs past the build height
	end
	local hb = lerp(-22, H, smooth(-70, 230, d))
	local hc = lerp(-36, H, smooth(-14, 24, d + 14 * noise(x / 30, z / 30, 6)))
	return lerp(hb, hc, cliff), marsh, d, w, water
end

function W.use(id: string?)
	shiftId = id or ""
	shift = Realm.Shifts[shiftId]
	pois, roads = {}, {}
	local at: { [string]: Poi } = {}
	local function add(k: string, p: any)
		local h = p.h or max(8, (natural(p.x, p.z)))
		if shift and p.h and shiftId ~= "Frost" and shift.poi[k] == nil and p.kind ~= "field" then
			local q = sqrt((p.x - shift.x) ^ 2 + (p.z - shift.z) ^ 2)
			if q < shift.r * 0.8 then
				h = min(p.h, 16)
			end
		end
		at[k] = { x = p.x, z = p.z, h = h, r = p.r, id = k }
		table.insert(pois, at[k])
	end
	for k, p in Realm.active(shiftId) do
		add(k, p)
	end
	table.sort(pois, function(a, b)
		return a.r < b.r
	end)
	local k = 0
	local function road(e: any)
		local a, b = at[e[1]], at[e[2]]
		k += 1
		if a and b then
			local len = sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
			local ta, tb = a.r / len, 1 - b.r / len -- the climb happens between the two places, never inside them
			if tb - ta < 0.2 then
				ta, tb = 0.4, 0.6
			end
			table.insert(roads, { ax = a.x, az = a.z, ah = a.h, bx = b.x, bz = b.z, bh = b.h, len = len, k = k, ta = ta, tb = tb })
		end
	end
	for _, e in Realm.Roads do
		road(e)
	end
	if shift then
		k = 200
		for _, e in shift.roads do
			road(e)
		end
	end
	near, nearR = pois, roads
	W.pois, W.roads = pois, roads
end

local function focus(x: number, z: number, r: number) -- keep only what can touch this square
	near, nearR = {}, {}
	for _, p in pois do
		if sqrt((p.x - x) ^ 2 + (p.z - z) ^ 2) < p.r + 230 + r then
			table.insert(near, p)
		end
	end
	for _, e in roads do
		local dx, dz = e.bx - e.ax, e.bz - e.az
		local t = clamp(((x - e.ax) * dx + (z - e.az) * dz) / (e.len * e.len), 0, 1)
		if sqrt((x - e.ax - dx * t) ^ 2 + (z - e.az - dz * t) ^ 2) < 190 + r then
			table.insert(nearR, e)
		end
	end
end

-- height, marsh, distance inland, distance to a road, shift weight, level of any stream here
function W.height(x: number, z: number): (number, number, number, number, number, number?)
	local h, marsh, d, w, water = natural(x, z)
	if d < -150 then
		return h, marsh, d, 999, w
	end
	local rd, rh = 1e9, 0
	for _, e in nearR do
		local dx, dz = e.bx - e.ax, e.bz - e.az
		local t = clamp(((x - e.ax) * dx + (z - e.az) * dz) / (e.len * e.len), 0, 1)
		local wob = noise(t * e.len / 170, e.k * 7.3, 3.1) * 90 * math.sin(math.pi * t)
		local px, pz = e.ax + dx * t - dz / e.len * wob, e.az + dz * t + dx / e.len * wob
		local q = sqrt((x - px) ^ 2 + (z - pz) ^ 2)
		if q < rd then
			rd, rh = q, lerp(e.ah, e.bh, clamp((t - e.ta) / (e.tb - e.ta), 0, 1))
		end
	end
	if rd < 110 then
		local wide = 26 + min(44, abs(h - rh) * 0.5)
		h = lerp(h, max(rh, 3) + 1.2 * noise(x / 18, z / 18, 2), (1 - smooth(11, wide, rd)) * smooth(-10, 40, d))
	end
	for _, p in near do
		local q = sqrt((x - p.x) ^ 2 + (z - p.z) ^ 2)
		local out = p.r + 18 + min(40, abs(h - p.h) * 0.35)
		if q < out then
			local target = p.h + 1 * noise(x / 21, z / 21, 7)
			local k = 1 - smooth(p.r * 0.88, out, q)
			if p.id == "Saltmarsh" or p.id == "Rotheart" then
				target = max(-1.4, 1.8 + 6 * noise(x / 26, z / 26, 8.8))
				k *= 0.85
			end
			-- a road keeps its own slope where it climbs up to a place
			if rd < 16 and q > p.r * 0.95 then
				k *= smooth(8, 16, rd)
			end
			h = lerp(h, target, k)
		end
	end
	return h, marsh, d, rd, w, if water and h < water - 0.4 then water else nil
end

function W.material(x: number, z: number, h: number, slope: number, marsh: number, d: number, rd: number, w: number): Enum.Material
	local n = noise(x / 40, h / 14, z / 40)
	if w > 0.35 then
		if shiftId == "Frost" then
			return if slope > 1.5 then (if n > 0 then M.Glacier else M.Rock) elseif rd < 6 then M.Ground else M.Snow
		elseif shiftId == "Ember" then
			local q = sqrt((x - shift.x) ^ 2 + (z - shift.z) ^ 2)
			if slope > 1.1 then
				return if n > 0.1 then M.Basalt else M.Rock
			end
			return if q < 215 and noise(x / 26, z / 26, 6.6) > 0.16 then M.CrackedLava else (if noise(x / 30, z / 30, 1) > 0 then M.Basalt else M.Ground)
		elseif shiftId == "Rot" then
			return if slope > 1.2 then M.Rock elseif h < 2 or noise(x / 22, z / 22, 3) > -0.05 then M.Mud else M.Ground
		elseif slope < 1.1 then
			return if noise(x / 30, z / 30, 4) > 0 then M.Pavement else M.Cobblestone
		end
	end
	if slope > 1.3 then
		return if n > 0.12 then M.Slate else M.Rock
	end
	if h > 250 + 24 * noise(x / 50, z / 50, 2) then
		return M.Snow
	end
	if h < 3.5 and marsh < 0.3 then
		return M.Sand
	end
	if marsh > 0.45 then
		return if h < 1.6 then M.Mud else (if noise(x / 17, z / 17, 3) > 0.1 then M.LeafyGrass else M.Mud)
	end
	if rd < 7 + 2.5 * noise(x / 9, z / 9, 1) then
		return if noise(x / 11, z / 11, 5) > 0.05 then M.Ground else M.Cobblestone
	end
	if h < 7 then
		return M.Sand
	end
	return if noise(x / 70, z / 70, 12) > 0.06 then M.LeafyGrass else M.Grass
end

-- one square of ground, 32 x 32 voxels
local N, S = 32, 128
local FLOOR, TOP = -60, 520
function W.chunk(x0: number, z0: number)
	focus(x0 + S / 2, z0 + S / 2, 92)
	local T = workspace.Terrain
	local hs, mt = {}, {}
	local lo, hi = 1e9, -1e9
	for i = 1, N + 1 do
		local col, inf = table.create(N + 1, 0), table.create(N + 1)
		for k = 1, N + 1 do
			local h, a, b, c, w = W.height(x0 + i * 4 - 2, z0 + k * 4 - 2)
			col[k] = h
			inf[k] = { a, b, c, w } :: any
			lo, hi = min(lo, h), max(hi, h)
		end
		hs[i], mt[i] = col, inf
	end
	local y0 = max(FLOOR, floor((lo - 34) / 4) * 4)
	local y1 = max(4, math.ceil((hi + 6) / 4) * 4)
	local ny = (y1 - y0) / 4
	if y0 > FLOOR then
		T:FillBlock(CFrame.new(x0 + S / 2, (FLOOR + y0) / 2, z0 + S / 2), Vector3.new(S, y0 - FLOOR, S), M.Rock)
	end
	T:FillBlock(CFrame.new(x0 + S / 2, (y1 + TOP) / 2, z0 + S / 2), Vector3.new(S, TOP - y1, S), M.Air)
	local mats, occ = table.create(N), table.create(N)
	for i = 1, N do
		local mi, oi = table.create(ny), table.create(ny)
		for j = 1, ny do
			mi[j], oi[j] = table.create(N, M.Air), table.create(N, 0)
		end
		for k = 1, N do
			local h = hs[i][k]
			local q: any = mt[i][k]
			local slope = max(abs(hs[i + 1][k] - h), abs(hs[i][k + 1] - h)) / 4
			local m = W.material(x0 + i * 4 - 2, z0 + k * 4 - 2, h, slope * 1.2, q[1], q[2], q[3], q[4])
			if m == M.Grass then -- no blades growing up through floors
				for _, p in near do
					local kind = Realm.POI[p.id] and Realm.POI[p.id].kind
					local r = if kind == "field" then 34 elseif kind == "camp" or kind == "ruin" then 0 else p.r
					if (x0 + i * 4 - 2 - p.x) ^ 2 + (z0 + k * 4 - 2 - p.z) ^ 2 < r * r then
						m = M.LeafyGrass
						break
					end
				end
			end
			for j = 1, ny do
				local y = y0 + j * 4 - 2
				local f = clamp((h - y) / 4 + 0.04, 0, 1) -- the drawn surface sits 1.8 above the plain fill fraction
				if f > 0 then
					mi[j][k], oi[j][k] = if y < h - 28 then M.Rock else m, f
				elseif y < 0 then
					mi[j][k], oi[j][k] = M.Water, 1
				end
			end
		end
		mats[i], occ[i] = mi, oi
	end
	T:WriteVoxels(Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + S, y1, z0 + S)), 4, mats, occ)
end
-- everything within r of a point; budget: seconds of work between pauses
function W.build(cx: number, cz: number, r: number, budget: number): number
	local n, t = 0, os.clock()
	for x0 = floor((cx - r) / S) * S, cx + r, S do
		for z0 = floor((cz - r) / S) * S, cz + r, S do
			W.chunk(x0, z0)
			n += 1
			if os.clock() - t > budget then
				task.wait()
				t = os.clock()
			end
		end
	end
	near, nearR = pois, roads
	return n
end
W.use(nil)
return W
