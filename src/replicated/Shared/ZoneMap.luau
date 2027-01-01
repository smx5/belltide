-- Where everything in the test zone stands. All of it is worked out from the game's own lists, so a new weapon or a new foe
-- gets its place by itself. Positions are relative to D.Test, whose floor is y = 0. ServerStorage.TestGen builds it,
-- Game.Zone runs the plates, Belltide.Zone shows the weapons and the foes.
local D = require(script.Parent.Data)
local Moves = require(script.Parent.Moves)
local V, CF = Vector3.new, CFrame.new
local Z = { weapons = {}, families = {}, foes = {}, pads = {}, straw = {} }
Z.plaza = V(0, 0, 146)
Z.plazaR = 50

------------------------------------------------------------------- weapons: a column for each family, the plain one nearest the path
Z.arms = { z = 146, x = -118, wide = 23, deep = 16 }
do
	local by = {}
	for _, id in D.Arms do
		local fam = D.Weapons[id].fam
		by[fam] = by[fam] or {}
		table.insert(by[fam], if id == fam then 1 else #by[fam] + 1, id)
	end
	for i, fam in D.Families do
		local col, side = (i - 1) // 2, if i % 2 == 1 then -1 else 1
		local x = Z.arms.x - col * Z.arms.wide
		table.insert(Z.families, { id = fam, name = D.FamName[fam], at = V(x, 0, Z.arms.z + side * 11), side = side })
		local far = 0
		for j, id in by[fam] or {} do
			far = 22 + (j - 1) * Z.arms.deep
			table.insert(Z.weapons, { id = id, fam = fam, at = V(x, 0, Z.arms.z + side * far), side = side })
		end
		table.insert(Z.straw, { at = V(x, 0, Z.arms.z + side * (far + 13)), yaw = if side < 0 then math.pi else 0 })
	end
	Z.arms.x1 = Z.arms.x - ((#D.Families - 1) // 2) * Z.arms.wide
	Z.range = V(Z.arms.x1 - 34, 0, 196) -- shoot north from here
	for _, d in { 40, 80, 120 } do
		table.insert(Z.straw, { at = Z.range + V((d - 80) / 40 * 7, 0, -d), yaw = math.pi })
	end
end

------------------------------------------------------------------- foes: the common ones, the captains, then the great ones round their own ring
do
	local groups = { common = {}, captain = {}, boss = {} }
	for id, e in D.Enemies do
		if not e.dummy and not e.story then
			table.insert(groups[if e.boss then "boss" elseif e.elite then "captain" else "common"], id)
		end
	end
	local function rank(id)
		local e = D.Enemies[id]
		return (if e.final then 1e6 else 0) + e.hp
	end
	for _, list in groups do
		table.sort(list, function(a, b)
			return if rank(a) == rank(b) then a < b else rank(a) < rank(b)
		end)
	end
	local function stand(id, group, cf, r, wide)
		-- cf looks out at whoever is walking up
		local e = D.Enemies[id]
		table.insert(Z.foes, { id = id, name = e.name, group = group, cf = cf, r = r, wide = wide, fight = cf * CF(-4.4, 0, -(r + 9)), rest = cf * CF(4.4, 0, -(r + 9)), home = (cf * CF(0, 0, -(r + 26))).Position, far = if group == "boss" then 165 else 120 })
	end
	local z = -206
	local function rows(list, group, wide, most, field)
		local n = math.max(1, math.ceil(#list / most))
		local head = z
		for r = 1, n do
			local from = (r - 1) * most
			local here = math.min(most, #list - from)
			z -= field
			for i = 1, here do
				local half = here / 2
				local x = (i - half - 0.5) * wide
				x += if i <= half then -8 else 8 -- the path goes through the middle
				if here % 2 == 1 then -- an odd one: the row stands off the path to the left
					x = if i <= here // 2 + 1 then -8 - (here // 2 + 1 - i + 0.5) * wide else 8 + (i - here // 2 - 1.5 + 0) * wide
				end
				local id = list[from + i]
				stand(id, group, CF(x, 0, z) * CFrame.Angles(0, math.pi, 0), 2.6 + 2.2 * D.Enemies[id].scale, wide)
			end
			z -= 16
		end
		return { from = head, to = z, n = #list }
	end
	Z.common = rows(groups.common, "common", 28, 10, 50)
	Z.captains = rows(groups.captain, "captain", 34, 10, 58)
	local ringR = 64
	local arcR = math.max(96, #groups.boss * 50 / math.pi)
	Z.ring = V(0, 0, z - 30 - ringR)
	Z.ringR = ringR
	for i, id in groups.boss do
		local a = math.rad(180) * (i - 0.5) / #groups.boss
		local at = Z.ring + V(-math.cos(a) * arcR, 0, -math.sin(a) * arcR)
		stand(id, "boss", CFrame.lookAt(at, Z.ring), 3 + 2.3 * D.Enemies[id].scale, 46)
		Z.foes[#Z.foes].home = Z.ring
	end
	Z.north = Z.ring.Z - arcR - 34
	-- a gentle one to practise breathing on, in the stamina corner
	local cf = CF(186, 0, 184) * CFrame.Angles(0, math.pi / 2, 0)
	Z.spar = { id = "Knight", name = D.Enemies.Knight.name, group = "spar", cf = cf, r = 5, wide = 28, fight = cf * CF(-4.4, 0, -13), rest = cf * CF(4.4, 0, -13), home = (cf * CF(0, 0, -24)).Position, far = 80 }
end

------------------------------------------------------------------- people, for the row nearest the plaza in the gallery
Z.folk = {}
do
	local list = {}
	for _, id in { "Blade", "Bastion", "Oracle", "Ranger" } do
		table.insert(list, { from = "Heroes", id = id, name = D.Heroes[id].name or id, about = "Oath", weapon = D.Heroes[id].weapon })
	end
	for _, id in { "Keeper", "Peddler", "Smith", "Archivist", "Drill" } do
		table.insert(list, { from = "Folk", id = id, name = id, about = "Folk of the hall" })
	end
	for i, q in list do
		local k = i - #list / 2 - 0.5
		q.cf = CF(k * 14 + (if k < 0 then -10 else 10), 0, 264)
		table.insert(Z.folk, q)
	end
end

------------------------------------------------------------------- how each oath moves: a row each. Whoever comes in from the north sees them run from left to right
Z.moves = { at = V(272, 0, 496), x = { now = 356, new = 340, first = 318, apart = 17 }, frames = 8, rows = {}, kinds = {} }
for i, id in Moves.Order do
	local z = 446 + (i - 1) * 38
	table.insert(Z.moves.rows, { id = id, z = z, try = V(340, 0, z - 13) })
end
Z.moves.rest = V(356, 0, 446 - 13)
for i, k in Moves.Kinds do
	table.insert(Z.moves.kinds, { id = k.id, name = k.name, say = k.say, at = V(326 - (i - 1) * 16, 0, 410) })
end

------------------------------------------------------------------- walk-on pads between the places. look is the way you face when you arrive
local function pad(name, at, to, look)
	table.insert(Z.pads, { name = name, at = at, to = to, look = look })
end
local S, N, E, W = Vector3.zAxis, -Vector3.zAxis, Vector3.xAxis, -Vector3.xAxis
local home = Z.plaza + V(0, 0, 8)
Z.doors = { -- the pads on the plaza, left to right
	{ "WEAPONS", V(-92, 0, 146), W }, { "MODELS", V(0, 0, 236), S }, { "FINDS", V(-92, 0, -60), W }, { "OPEN RING", V(0, 0, 12), N },
	{ "FOES", V(0, 0, -194), N }, { "CAPTAINS", V(0, 0, Z.captains.from - 6), N }, { "BOSSES", V(0, 0, Z.ring.Z + Z.ringR + 14), N }, { "VFX", V(212, 0, 280), (E + S * 0.5).Unit }, { "STAMINA", V(126, 0, 184), E }, { "MOVEMENT", V(92, 0, 146), E }, { "HOW THEY MOVE", V(272, 0, 392), S },
}
for i, d in Z.doors do
	-- a fan in front of you as you arrive, open in the middle for the path
	local half = #Z.doors / 2
	local a = math.rad(if i <= half then 202 + (i - 1) * 48 / (half - 1) else 290 + (i - half - 1) * 48 / (half - 1))
	pad(d[1], Z.plaza + V(math.cos(a) * 41, 0, math.sin(a) * 41), d[2], d[3])
end
for _, at in { V(-104, 0, 128), V(Z.arms.x1 - 22, 0, 146), V(-96, 0, -82), V(26, 0, -186), V(26, 0, Z.captains.from - 8), V(30, 0, Z.ring.Z + Z.ringR + 12), V(24, 0, 240), V(214, 0, 268), V(104, 0, 124), V(346, 0, -140), V(112, 0, -80), V(134, 0, 170), V(246, 0, 394) } do
	pad("BACK TO THE PLAZA", at, home, N)
end
Z.vfx = V(275, 0, 318)
Z.stamina = V(160, 0, 184)
Z.models = { z = 262, half = 172 }
Z.finds = V(-160, 0, -60)
return Z
