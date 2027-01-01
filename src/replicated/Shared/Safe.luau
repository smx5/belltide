-- One broken piece must not take the whole game with it. The parts nobody needs in order to play are started through here:
-- if one fails, the rest still starts, and the reason is written once in the output, in words that can be sent to somebody.
local Safe = { failed = {} }
local told = {}

local function tell(text) -- loud in the output, but only once for each fault
	if told[text] then
		return
	end
	told[text] = true
	task.spawn(error, text, 0)
end
-- start a part that is nice to have. quiet = the functions other parts will still call on it
function Safe.part(parent, name, quiet)
	local at = parent:WaitForChild(name, 8)
	local ok, r = false, "it is missing from " .. parent.Name
	if at then
		ok, r = pcall(require, at)
	end
	if ok then
		return r
	end
	table.insert(Safe.failed, name)
	tell(('[Belltide] "%s" did not start, so the game runs without it. Reason: %s'):format(name, tostring(r)))
	local hush = {}
	for _, f in quiet or {} do
		hush[f] = function() end
	end
	return setmetatable(hush, { __call = function() end })
end
-- one step of the clock for one system. A fault in it skips that system for this frame, never the others
function Safe.step(name, f, ...)
	local ok, r = pcall(f, ...)
	if not ok then
		tell(("[Belltide] %s: %s"):format(name, tostring(r)))
	end
	return ok
end
return Safe
