-- Three small tasks a day, the same three for everyone, paid the moment they are done. Plus a daily dole.
local Http = game:GetService("HttpService")
local Ctx = require(script.Parent.Ctx)
local D = Ctx.D
local Bounty = {}
Ctx.Bounty = Bounty

local function today()
	return os.time() // 86400
end
local function picks(day)
	local r, deck, t = Random.new(day), {}, {}
	for i = 1, #D.Bounties do
		deck[i] = i
	end
	for i = 1, 3 do
		t[i] = table.remove(deck, r:NextInteger(1, #deck))
	end
	return t
end
local function show(p)
	p.plr:SetAttribute("P_daily", Http:JSONEncode({ pick = picks(p.daily.day), n = p.daily.n, gift = p.daily.gift }))
end
local function fresh()
	return { day = today(), n = { 0, 0, 0 }, gift = false }
end
local function current(p)
	if p.daily.day ~= today() then
		p.daily = fresh()
		show(p)
	end
	return p.daily
end
function Bounty.load(p, prof)
	local d = type(prof) == "table" and prof.daily
	p.daily = fresh()
	if type(d) == "table" and d.day == p.daily.day and type(d.n) == "table" then
		p.daily.gift = d.gift == true
		for i = 1, 3 do
			p.daily.n[i] = tonumber(d.n[i]) or 0
		end
	end
	show(p)
end
function Ctx.count(p, stat, n)
	if not p.daily or p.test then
		return
	end
	Ctx.tale(p, stat, n or 1)
	local d = current(p)
	for i, k in picks(d.day) do
		local b = D.Bounties[k]
		if b.stat == stat and d.n[i] < b.n then
			d.n[i] = math.min(b.n, d.n[i] + (n or 1))
			if d.n[i] == b.n then
				p.profile.marks += b.marks
				Ctx.fxTo(p.plr, "note", "Bounty done.  +" .. b.marks .. " marks", D.Colors.gold)
				Ctx.Run.publish(p)
				Ctx.Run.saveSoon(p)
			end
			show(p)
		end
	end
end
function Ctx.Hero.Act.gift(p)
	if p.loaded and p.daily and not current(p).gift then
		p.daily.gift = true
		p.profile.marks += D.DailyGift
		show(p)
		Ctx.Run.publish(p)
		Ctx.Run.saveSoon(p)
	end
end
return Bounty
