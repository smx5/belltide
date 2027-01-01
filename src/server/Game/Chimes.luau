-- The server's side of chimes: what a run leaves you, what hangs where, what is melted down.
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local Hero, Act = Ctx.Hero, Ctx.Hero.Act
local rng = Random.new()
local M = {}

local function owns(p, key, n) -- at least n of this very one
	local c = 0
	for _, k in p.chimes do
		c += if k == key then 1 else 0
	end
	return c >= (n or 1)
end
function M.publish(p)
	local hung = {}
	for h, list in p.hung do
		if #list > 0 then
			table.insert(hung, h .. "=" .. table.concat(list, "/"))
		end
	end
	p.plr:SetAttribute("Chimes", table.concat(p.chimes, ";"))
	p.plr:SetAttribute("Hung", table.concat(hung, "|"))
end
-- a save may hold anything: keep only what reads as a chime, and only hang what is owned
function M.load(p, prof)
	p.chimes, p.hung = {}, {}
	if type(prof) == "table" and type(prof.chimes) == "table" then
		for _, k in prof.chimes do
			if #p.chimes < D.ChimeMax and D.chime(k) then
				table.insert(p.chimes, k)
			end
		end
		for h in D.Heroes do
			local list, n = {}, {}
			for _, k in if type(prof.hung) == "table" and type(prof.hung[h]) == "table" then prof.hung[h] else {} do
				if #list < D.ChimeSlots and D.chime(k) then
					n[k] = (n[k] or 0) + 1
					if owns(p, k, n[k]) then
						table.insert(list, k)
					end
				end
			end
			p.hung[h] = list
		end
	end
end
function M.setOut(p) -- they go into the dream with you
	for _, k in p.hung[p.hero] or {} do
		for _, m in D.chime(k).marks do
			table.insert(p.relics, { id = "chime", stat = D.Marks[m.id].stat, v = D.Marks[m.id].v[m.r] })
		end
	end
end
local function hangs(p, key) -- how many of these are hung, on whichever bell has the most
	local top = 0
	for _, list in p.hung do
		local n = 0
		for _, k in list do
			n += if k == key then 1 else 0
		end
		top = math.max(top, n)
	end
	return top
end
local function spare(p, i)
	local k = p.chimes[i]
	local n = 0
	for _, q in p.chimes do
		n += if q == k then 1 else 0
	end
	return n > hangs(p, k)
end
-- after a run: one for having gone, one for each night, and a guardian's own the first time it falls to you
function M.earn(p, beaten, tide)
	local got = {}
	local strong = 0.12 + 0.14 * (tide - 1)
	local function give(key)
		if #p.chimes >= D.ChimeMax then -- the bell rack is full: the plainest spare one makes room
			local at, low = nil, 1e9
			for i, k in p.chimes do
				local c = D.chime(k)
				if not c.boss and c.melt < low and spare(p, i) then
					at, low = i, c.melt
				end
			end
			if not at then
				return
			end
			table.remove(p.chimes, at)
			p.profile.marks += low
		end
		table.insert(p.chimes, key)
		table.insert(got, key)
	end
	give(D.newChime(1, strong, rng))
	for i, id in beaten do
		if D.GuardianChime[id] and not owns(p, id) then
			give(id)
		else
			give(D.newChime(math.min(3, 1 + i), strong + 0.1 * i, rng))
		end
	end
	M.publish(p)
	return got
end

local function may(p, i)
	return p.loaded and (p.hall or not p.alive) and type(i) == "number" and p.chimes[i] ~= nil
end
function Act.hang(p, i)
	if not may(p, i) then
		return
	end
	local key = p.chimes[i]
	local list = p.hung[p.hero] or {}
	p.hung[p.hero] = list
	local at = table.find(list, key)
	if at then
		table.remove(list, at)
	elseif #list < D.ChimeSlots then
		table.insert(list, key)
	else
		Ctx.fxTo(p.plr, "note", "Three hang already. Take one down first", D.Colors.gold)
		return
	end
	M.publish(p)
	Ctx.Run.saveSoon(p)
end
function Act.melt(p, i, key) -- key: the one they were looking at, in case the list has moved since
	if not may(p, i) or p.chimes[i] ~= key then
		return
	end
	local c = D.chime(key)
	if c.boss or not spare(p, i) then
		Ctx.fxTo(p.plr, "note", if c.boss then "A guardian's chime cannot be melted" else "Take it down first", D.Colors.gold)
		return
	end
	table.remove(p.chimes, i)
	p.profile.marks += c.melt
	M.publish(p)
	Ctx.Run.publish(p)
	Ctx.Run.saveSoon(p)
end
return M
