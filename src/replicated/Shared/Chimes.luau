-- Chimes: what comes back with you from every dream, won or lost. Three hang on your own small bell and go into the next one.
-- One chime is one short string: a guardian's name for theirs, or its marks ("charge2,leech1") for the rest.
return function(D)
	local rgb = Color3.fromRGB
	D.ChimeMax, D.ChimeSlots = 36, 3
	D.GuardianChime = {
		VesperKnight = { name = "First Dusk", marks = "after2,roll2", say = "It still falls, very slowly" },
		Bellringer = { name = "The Frayed Rope", marks = "charge2,poise2", say = "Somebody held on to it to the end" },
		PalePrior = { name = "The Held Note", marks = "art2,mana2", say = "He never took a breath" },
		GaleWidow = { name = "A Torn Veil", marks = "jump2,staRegen2", say = "It moves when there is no wind" },
		Leviathan = { name = "The King's Breath", marks = "full2,res2,hp2", say = "Hold it to your ear. That is not the sea" },
		ThornRegent = { name = "The Last Petal", marks = "crit2,leech2,finish2", say = "It has not dried yet" },
	}
	local NOUN = {
		charge = "Anvil", crit = "Needle", art = "Star", skill = "Drum", roll = "Pebble", jump = "Gull", counter = "Gate", full = "Noon", last = "Ember", after = "Shadow",
		surge = "Hound", finish = "Reed", exec = "Axe", slayer = "Crown", poise = "Hammer", elem = "Storm", leech = "Thorn", killHeal = "Harvest", dodgeHeal = "Feather", hp = "Heart",
		sta = "Long Road", staRegen = "Tide", mana = "Well", res = "Shell", ult = "Bell", sip = "Honey", tolls = "Coin", luck = "Clover",
	}
	local PALE = { rgb(140, 190, 230), rgb(196, 142, 255), rgb(255, 188, 74) }
	-- reads one chime; nothing at all if it is not a real one
	function D.chime(str)
		if type(str) ~= "string" or #str > 60 then
			return nil
		end
		local g = D.GuardianChime[str]
		local list, seen = {}, {}
		for part in string.gmatch(if g then g.marks else str, "[^,]+") do
			local id, r = part:match("^(%a+)([123])$")
			if not id or not D.Marks[id] or seen[id] then
				return nil
			end
			seen[id] = true
			table.insert(list, { id = id, r = tonumber(r) })
		end
		if #list == 0 or #list > 3 then
			return nil
		end
		return {
			key = str, marks = list, boss = if g then str else nil, say = g and g.say,
			name = if g then g.name else (if #list == 1 then "" elseif #list == 2 then "Bright " else "Deep ") .. NOUN[list[1].id] .. " Chime",
			color = if g then D.Enemies[str].color:Lerp(rgb(255, 255, 255), 0.15) else PALE[#list], melt = if g then 0 else ({ 8, 18, 32 })[#list],
		}
	end
	-- a new one: how many marks it carries, and how strong they may be
	function D.newChime(n, strong, rng)
		local pool, out = table.clone(D.MarkList), {}
		for i = 1, n do
			local id = table.remove(pool, rng:NextInteger(1, #pool))
			local r = if rng:NextNumber() < strong then 2 else 1
			if r == 2 and rng:NextNumber() < strong - 0.5 then
				r = 3
			end
			out[i] = id .. r
		end
		return table.concat(out, ",")
	end
	-- "Blade=a/b/c|Bastion=..." and back
	function D.hung(str, hero)
		for part in string.gmatch(str or "", "[^|]+") do
			local h, list = part:match("^(%a+)=(.*)$")
			if h == hero then
				local out = {}
				for s in string.gmatch(list, "[^/]+") do
					table.insert(out, s)
				end
				return out
			end
		end
		return {}
	end
end
