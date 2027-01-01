-- Who may write a profile, and how changes from two servers come together. Knows nothing about the game: see Run for what is kept.
local Saves = { hold = 150, wait = 5, tries = 8 } -- seconds a silent server keeps its claim; seconds between asking again; times to ask

local function retry(fn)
	for i = 1, 4 do
		local ok, r = pcall(fn)
		if ok then
			return true, r
		end
		task.wait(1.5 ^ i)
	end
	return false, nil
end
local function mine(old, visit)
	return type(old.lock) ~= "table" or old.lock.by == visit
end

-- reads a profile and claims it for this visit. While another server still holds it, waits for that one to finish
function Saves.claim(store, key, visit, waiting)
	for i = 1, Saves.tries do
		local held, prof
		local ok = retry(function()
			store:UpdateAsync(key, function(old)
				old = if type(old) == "table" then old else {}
				held = i < Saves.tries and not mine(old, visit) and os.time() - (tonumber(old.lock.at) or 0) < Saves.hold
				if held then
					return nil
				end
				old.lock = { by = visit, at = os.time() }
				prof = old
				return old
			end)
		end)
		if not ok or not held then
			return ok, prof
		end
		if i == 1 and waiting then
			waiting()
		end
		task.wait(Saves.wait)
	end
	return false, nil
end

-- c.now and c.base: numbers, of which only the difference is written. c.sets: tables of ids that only ever grow.
-- c.whole: things that replace what was there, as long as the profile is still ours
function Saves.merge(old, c)
	old = if type(old) == "table" then old else {}
	if old.stamp == c.stamp then -- an earlier try got through after all
		return nil
	end
	old.stamp = c.stamp
	for k, v in c.now do
		local was = if type(old[k]) == "number" then old[k] else 0
		if c.least[k] then
			old[k] = if was == 0 then v elseif v == 0 then was else math.min(was, v)
		elseif c.most[k] then
			old[k] = math.max(was, v)
		else
			old[k] = math.max(0, was + v - (c.base[k] or 0))
		end
	end
	for k, ids in c.sets do
		old[k] = if type(old[k]) == "table" then old[k] else {}
		for id in ids do
			old[k][id] = true
		end
	end
	if mine(old, c.visit) then
		for k, v in c.whole do
			old[k] = v
		end
		old.lock = if c.leaving then nil else { by = c.visit, at = os.time() }
	end
	return old
end
function Saves.write(store, key, c)
	return (retry(function()
		store:UpdateAsync(key, function(old)
			return Saves.merge(old, c)
		end)
	end))
end
-- box: { base, unsent }. A package that may or may not have arrived goes out again as it was, before anything newer
function Saves.send(store, key, box, pack)
	repeat
		local again = box.unsent
		box.unsent = again or pack()
		if not Saves.write(store, key, box.unsent) then
			return false
		end
		box.base, box.unsent = box.unsent.now, nil
	until not again
	return true
end
function Saves.release(store, key, visit)
	retry(function()
		store:UpdateAsync(key, function(old)
			if type(old) ~= "table" or type(old.lock) ~= "table" or old.lock.by ~= visit then
				return nil
			end
			old.lock = nil
			return old
		end)
	end)
end
return Saves
