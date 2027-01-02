-- All tuning lives here: heroes, weapons, relics, enemies, bosses, run timings.
local D = {}
local rgb = Color3.fromRGB

D.Colors = {
	gold = rgb(232, 198, 128), sea = rgb(126, 226, 220), blood = rgb(196, 44, 52), bone = rgb(238, 228, 208),
	ink = rgb(12, 12, 18), violet = rgb(176, 138, 255), ember = rgb(255, 138, 62), frost = rgb(150, 214, 255), storm = rgb(255, 232, 120), thorn = rgb(222, 58, 92), water = rgb(60, 170, 175),
}

D.Run = {
	dayFree = 270, shrink1 = 90, hold = 120, shrink2 = 75, -- seconds per phase of a day
	r0 = 2700, r1 = 900, r2 = 115,
	tideDamage = 0.035, tideNight = 0.07, -- fraction of max health per second outside the circle, by day and at nightfall
	bossRest = 120, finalPrep = 240, lobbyWait = 12, endTime = 22,
	maxLevel = 15,
}
-- how fast people are on their feet, in studs per second. One place for the whole game's pace
-- push: stamina to start a sprint. tire: stamina a second to keep one up with a foe after you; elsewhere it is free
D.Move = { walk = 14.5, sprint = 23.5, surge = 31, guard = 7, busy = 6, push = 6, tire = 11 }
-- breath. wait: how long after the last spend before it comes back; refill: a second; guard: how much of that behind a raised guard; floor: how far below nothing a last blow may go.
-- Spend it all and you are out of breath: `spent` is the longer wait, `back` the share of the bar that ends it, `slow` how you walk meanwhile, `reel` how long a blow then throws you, once
D.Stamina = { wait = 0.7, refill = 42, guard = 0.25, floor = -25, spent = 1, back = 0.3, slow = 0.8, reel = 1.15, roll = 17 }
D.Pace = { foes = 0.84, wait = 1.12, swing = 0.9 } -- foe speed, pause between foe attacks, weapon speed
function D.levelCost(lv) return math.floor(90 * 1.33 ^ (lv - 1)) end
-- the four dials for how hard the game is. The debug menu turns them live; 1 is as shipped
D.Balance = { foeHp = 1, foeDmg = 1, bossHp = 1, bossDmg = 1 }
-- how a fight reads. lead: the shortest warning before a first blow. cue: how long before EVERY blow the body hitches and the weapon glints, always the same, so it can be learned
D.Tell = { cue = 0.36, boss = 0.86, elite = 0.76, foe = 0.62, follow = 0.46,
	kinds = { -- one colour and one sound each, everywhere in the game
		swing = { color = rgb(255, 236, 190), say = "Block, parry or roll" }, heavy = { color = rgb(255, 236, 190), say = "Heavy. Parry or roll, a block costs a lot" },
		red = { color = rgb(255, 58, 52), say = "Cannot be blocked. Roll" }, grab = { color = rgb(255, 58, 52), say = "A grab. Roll" }, area = { color = rgb(255, 236, 190), say = "Get off the mark" },
	} }
-- mana: spent on weapon arts and on everything a staff casts, earned back by fighting well. cast and great: a staff's small and great spell; knock: what a blow with an empty staff earns on top
D.Mana = { cast = 5, great = 12, knock = 4, regen = 1.1, hit = 2.2, shot = 1.7, crit = 14, perfect = 8, parry = 12, kill = 5, elite = 25 }
-- what each kind of blow is worth next to a plain light one: damage, stance damage
D.Blows = {
	roll = { 1.1, 1.4 }, run = { 1.35, 1.9 }, jump = { 1.35, 2 }, -- light attacks out of a roll, a sprint and the air
	heavy = { 1.95, 2.4 }, charged = { 3.05, 5.2 }, plunge = { 2.6, 4 }, counter = { 1.45, 1.9 }, -- counter multiplies the heavy it is part of
	crit = 4.2, broken = 1.2, -- the one blow into a broken stance, and everything else while it lasts
}
D.Parries = { foe = 1, elite = 2, boss = 3 } -- clean parries needed to break a stance outright

----------------------------------------------------------------- heroes
D.HeroOrder = { "Blade", "Bastion", "Oracle", "Ranger" }
D.Heroes = {
	Blade = { title = "THE BLADE", weapon = "Sword", color = D.Colors.gold,
		blurb = "Relentless duelist. Closes any gap.", skill = "Tidecutter", skillDesc = "Dash through foes in a single cut", skillCd = 8,
		ult = "Last Toll", ultDesc = "Leap and shatter the ground", passive = "Perfect dodges restore stamina" },
	Bastion = { title = "THE BASTION", weapon = "Maul", color = D.Colors.ember,
		blurb = "Unmoving wall. Breaks stances.", skill = "Bulwark", skillDesc = "Ward nearby allies from harm", skillCd = 14,
		ult = "Great Bell", ultDesc = "Call down the bell on your foes", passive = "Takes 15% less damage, and blocks with less effort" },
	Oracle = { title = "THE ORACLE", weapon = "Staff", color = D.Colors.sea,
		blurb = "Voice of the deep. Mends and burns.", skill = "Mending Tide", skillDesc = "Healing waters for all allies near", skillCd = 16,
		ult = "Starfall", ultDesc = "Rain comets on your target", passive = "Flasks also heal nearby allies. Weapon arts cost a quarter less mana" },
	Ranger = { title = "THE RANGER", weapon = "Bow", color = rgb(150, 212, 132),
		blurb = "Never where the blow lands.", skill = "Fan Volley", skillDesc = "Loose five arrows at once", skillCd = 7,
		ult = "Thornrain", ultDesc = "Blacken the sky with arrows", passive = "Moves 8% faster. Blood and frost build up quicker" },
}

-- the kits after Nightreign, one hero at a time. false gives that hero the old one back
D.NewKit = { Blade = true, Ranger = true, Bastion = true, Oracle = true }
-- what an Oracle's party leaves on a foe: Salt from a staff's small spell, Star from its great one, an element from any blade that carries one.
-- last: seconds it stays; reach: how far off it can be taken; rest: seconds after a verse; mana: what one trace gives back. Our guess
D.Trace = { last = 12, reach = 48, rest = 4, mana = 7, colors = { Salt = D.Colors.sea, Star = D.Colors.gold } }
function D.traceColor(id) return D.Trace.colors[id] or D.Elements[id].color end
D.Song = { reach = 60, last = 12, heal = 0.012, mana = 1.5 } -- share of your health and the mana each blow on a branded foe gives back. Our guess
D.Blast = { full = 1.2, weak = { 4.5, 110, 17, 7 }, strong = { 7.5, 200, 26, 10 } } -- seconds held for all of it; damage, stance damage, how far, how wide to each side. Our guess
D.Refuge = { reach = 15, last = 6 } -- the ground a Bastion came down on. Our guess
D.Plant = { cost = 0.35, heavy = 0.06, light = 0, walk = 0.6 } -- a Bastion's planted guard: share of a block's breath, what gets through, how fast the feet go next to a plain guard. Our guess
D.Mark = { last = 10, boss = 0.05, elite = 0.08, foe = 0.15, rest = 20 } -- seconds it stays, the share of its health that breaks it, seconds before a boss can be broken so again. Our guess
if D.NewKit.Ranger then
	D.Heroes.Ranger.skill, D.Heroes.Ranger.skillDesc, D.Heroes.Ranger.skillCd = "Thornmark", "Dash through a foe untouched and mark its weak spot. Everyone hurts it more, and together you can break it", 10
	D.Heroes.Ranger.ult, D.Heroes.Ranger.ultDesc = "The Long Thorn", "One great arrow through foes, walls and hills. It raises the fallen it passes"
end
if D.NewKit.Bastion then
	D.Heroes.Bastion.skill, D.Heroes.Bastion.skillDesc, D.Heroes.Bastion.skillCd = "Millstone", "Turn with your whole weight: small foes all around are dragged into the blows", 13
	D.Heroes.Bastion.passive = "Takes 15% less damage. Dodge while guarding to plant yourself: almost nothing gets through"
	D.Heroes.Bastion.ult, D.Heroes.Bastion.ultDesc = "Bellfall", "Leap and come down like a bell. The fallen near you rise, and on that ground nothing can hurt you or your allies for a while"
end
if D.NewKit.Oracle then
	D.Heroes.Oracle.skill, D.Heroes.Oracle.skillDesc, D.Heroes.Oracle.skillCd = "Gathered Verse", "Spells leave a trace on foes. Take three, then sing: the mix decides the verse. Three of salt mend everyone near", D.Trace.rest
	D.Heroes.Oracle.ult, D.Heroes.Oracle.ultDesc = "Drowned Song", "Brand every foe around you. Whoever strikes them gets health and mana back"
end
if D.NewKit.Blade then
	D.Heroes.Blade.passive = "Lives through one deadly blow, once between wayside bells. Perfect dodges restore stamina"
	D.Heroes.Blade.skill, D.Heroes.Blade.skillDesc, D.Heroes.Blade.skillCd = "Gravehook", "Hook a small foe to your feet, or haul yourself to a great one or a wall", 10
	D.Heroes.Blade.ult, D.Heroes.Blade.ultDesc = "Last Toll", "A blast out of your open hand, and nothing can touch you meanwhile. Hold to make it greater. In the air it throws you up again"
end

----------------------------------------------------------------- attributes: what makes one oath different from the next
D.StatOrder = { "vig", "mnd", "fin", "str", "dex", "int", "fai", "arc" }
D.Stats = {
	vig = { name = "Vigor", desc = "More health" }, mnd = { name = "Mind", desc = "More mana" }, fin = { name = "Endurance", desc = "More stamina" },
	str = { name = "Strength", desc = "Harder blows with greatswords and mauls" }, dex = { name = "Dexterity", desc = "Harder blows with spears, bows and quick blades" },
	int = { name = "Intelligence", desc = "Stronger staves, and frost" }, fai = { name = "Faith", desc = "Stronger staves and healing, fire and storm" }, arc = { name = "Arcane", desc = "Blood and frost build up faster" },
}
-- at level 1 and at level 15
local SPREAD = {
	Blade = { role = "Balanced fighter", vig = { 19, 45 }, mnd = { 16, 30 }, fin = { 20, 39 }, str = { 22, 57 }, dex = { 21, 57 }, int = { 8, 16 }, fai = { 8, 18 }, arc = { 9, 20 } },
	Bastion = { role = "Strength and health", vig = { 30, 66 }, mnd = { 10, 20 }, fin = { 27, 45 }, str = { 25, 70 }, dex = { 9, 20 }, int = { 6, 10 }, fai = { 12, 30 }, arc = { 7, 12 } },
	Oracle = { role = "Magic and healing", vig = { 13, 33 }, mnd = { 40, 70 }, fin = { 13, 32 }, str = { 7, 13 }, dex = { 10, 20 }, int = { 23, 61 }, fai = { 23, 63 }, arc = { 9, 24 } },
	Ranger = { role = "Dexterity and ailments", vig = { 15, 38 }, mnd = { 18, 35 }, fin = { 23, 42 }, str = { 12, 25 }, dex = { 24, 66 }, int = { 8, 16 }, fai = { 8, 15 }, arc = { 21, 55 } },
}
for id, s in SPREAD do
	D.Heroes[id].stats, D.Heroes[id].role = s, s.role
end
function D.statsAt(hero, level)
	local out, k = {}, (level - 1) / (D.Run.maxLevel - 1)
	for _, id in D.StatOrder do
		local s = D.Heroes[hero].stats[id]
		out[id] = math.floor(s[1] + (s[2] - s[1]) * k + 0.5)
	end
	return out
end
function D.grade(n) -- how good a hero is at something, judged by where it ends up
	return if n >= 60 then "S" elseif n >= 48 then "A" elseif n >= 36 then "B" elseif n >= 24 then "C" else "D"
end
D.GradeColor = { S = rgb(255, 206, 96), A = rgb(196, 132, 255), B = rgb(112, 172, 255), C = rgb(196, 214, 150), D = rgb(150, 142, 130) }
-- health, stamina, mana
function D.vitals(st)
	return math.floor(100 + 11 * st.vig), math.floor(75 + 1.5 * st.fin), math.floor(30 + 2.5 * st.mnd)
end
-- how hard a weapon hits in these hands. The same sum on the server and in every number the player is shown
function D.power(hero, level, weapon, rarity)
	local w, st = D.Weapons[weapon], D.statsAt(hero, level)
	local fit = 0
	for id, k in w.scale do
		fit += k * st[id]
	end
	return w.dmg * D.Rarity[rarity].mult * (0.6 + 0.4 * fit / 22) * (1 + 0.016 * (level - 1))
end
function D.scaleGrade(k)
	return if k >= 0.9 then "S" elseif k >= 0.6 then "A" elseif k >= 0.45 then "B" elseif k >= 0.25 then "C" else "D"
end
function D.fits(hero, weapon) -- does this weapon suit this oath?
	local a, b = D.power(hero, 8, weapon, 1) / D.Weapons[weapon].dmg, D.power(hero, 8, D.Heroes[hero].weapon, 1) / D.Weapons[D.Heroes[hero].weapon].dmg
	return a / b
end
function D.artCost(hero, weapon) -- the Oracle's gift
	return math.floor(D.Weapons[weapon].art.cost * (if hero == "Oracle" then 0.75 else 1) + 0.5)
end

----------------------------------------------------------------- weapons
D.Weapons = {
	Sword = { scale = { str = 0.5, dex = 0.5 }, trait = "Finishers shatter stance", roll = "RollCut", run = "RunCut",
		art = { name = "Tidal Crescent", desc = "A cut that leaves the blade and keeps going", cost = 24, clip = "SwordH", rate = 1.2, busy = 0.72 },
		kind = "melee", stance = "sword", len = 5.2, dmg = 34, poise = 13, sta = 13, range = 9.5, arc = 130, rate = 1.05, light = { "Sword1", "Sword2", "Sword3" }, heavy = "SwordH", names = { "Tidewatch Longsword", "Chorister's Edge", "Saltforged Blade", "Vesper's Remorse" } },
	Scimitar = { scale = { dex = 0.6, arc = 0.45 }, trait = "Hits in a row build frenzy", roll = "RollCut", run = "RunCut",
		art = { name = "Red Reel", desc = "Four spinning cuts. Each one draws blood", cost = 22, clip = "SwordH", rate = 1.35, busy = 0.66 },
		kind = "melee", stance = "sword", len = 5, dmg = 27, poise = 9, sta = 10, range = 9, arc = 135, rate = 1.3, light = { "Sword1", "Sword2", "Sword1", "Sword3" }, heavy = "SwordH", names = { "Briar Falchion", "Rosehook", "Thornbite", "Regent's Kiss" } },
	Greatsword = { scale = { str = 0.85, dex = 0.25 }, trait = "Heavy cannot be interrupted", roll = "RollGreat", run = "RunGreat",
		art = { name = "Breakwater", desc = "Split the ground in a line ahead. Cannot be interrupted", cost = 30, clip = "Great3", rate = 1, busy = 1.0 },
		kind = "melee", stance = "great", len = 7.4, dmg = 62, poise = 34, sta = 19, range = 12, arc = 140, rate = 1.02, light = { "Great1", "Great2", "Great3" }, heavy = "GreatH", names = { "Wreckhewer", "Abyssal Greatsword", "Pillar of the Deep", "Leviathan's Spine" } },
	Maul = { scale = { str = 0.95, fai = 0.1 }, trait = "Heavy shakes the ground", roll = "RollGreat", run = "RunGreat",
		art = { name = "Low Toll", desc = "Strike the ground like a bell. Huge stance damage all round", cost = 32, clip = "Plant", rate = 1.45, busy = 0.95 },
		kind = "melee", stance = "great", len = 6.6, dmg = 66, poise = 42, sta = 20, range = 11, arc = 130, rate = 0.96, light = { "Great1", "Great2", "Great3" }, heavy = "GreatH", names = { "Bellringer's Maul", "Tollbreaker", "Widow's Clapper", "Doomsong" } },
	Spear = { scale = { str = 0.25, dex = 0.8 }, trait = "Tip strikes hit 25% harder", roll = "RollSpear", run = "RunSpear",
		art = { name = "Long Reach", desc = "Run a foe through from far away", cost = 22, clip = "DashSlash", rate = 1.15, busy = 0.62 },
		kind = "melee", stance = "spear", len = 8.4, dmg = 38, poise = 14, sta = 14, range = 13.5, arc = 60, rate = 1.05, light = { "Spear1", "Spear2", "Spear3" }, heavy = "DashSlash", names = { "Wrecker's Trident", "Harpooner's Oath", "Coral Pike", "King's Tide" } },
	Staff = { scale = { int = 0.5, fai = 0.5 }, trait = "Every third star bursts wide", roll = "RollCast", run = "RollCast",
		art = { name = "Choir of Stars", desc = "Nine stars that find their own way", cost = 34, clip = "Plant", rate = 1.5, busy = 0.95 },
		kind = "cast", stance = "staff", len = 6.8, dmg = 33, poise = 8, sta = 4, range = 90, arc = 0, rate = 1.1, light = { "Cast1", "Cast2" }, heavy = "CastBig", names = { "Driftwood Staff", "Chimecaller", "Lantern of the Deep", "Prior's Lament" } },
	Bow = { scale = { dex = 0.95, arc = 0.1 }, trait = "25% stronger from afar", roll = "RollBow", run = "RollBow",
		art = { name = "Gale Shaft", desc = "One great arrow through everything in its path", cost = 26, clip = "BowUp", rate = 1.05, busy = 0.95 },
		kind = "bow", stance = "bow", len = 5.6, dmg = 36, poise = 7, sta = 11, range = 150, arc = 0, rate = 1.12, light = { "Bow1" }, heavy = "BowUp", names = { "Yew Longbow", "Gullfeather Bow", "Stormstring", "Last Horizon" } },
}
D.Rarity = {
	{ name = "Common", mult = 1, color = rgb(214, 208, 196) }, { name = "Rare", mult = 1.22, color = rgb(112, 172, 255) },
	{ name = "Epic", mult = 1.5, color = rgb(196, 122, 255) }, { name = "Legendary", mult = 1.9, color = rgb(255, 188, 74) },
}
D.Elements = {
	Ember = { stat = "fai", color = D.Colors.ember, desc = "Burns over time" }, Frost = { stat = "arc", color = D.Colors.frost, desc = "Builds to a freezing burst" },
	Storm = { stat = "fai", color = D.Colors.storm, desc = "Arcs to nearby foes" }, Blood = { stat = "arc", color = D.Colors.thorn, desc = "Builds to a hemorrhage" },
}

----------------------------------------------------------------- relics (pick 1 of 3)
-- `stat` names a rule the server checks; most relics change how a fight is played rather than add a number
D.Relics = {
	{ id = "fang", name = "Echoing Fang", desc = "The last blow of a combo strikes again for half damage", stat = "echo", v = 0.5 },
	{ id = "flow", name = "Rushing Current", desc = "Each hit in a row adds 5% damage, up to 30%. Lost when struck", stat = "flow", v = 0.05 },
	{ id = "jar", name = "Storm in a Bottle", desc = "Every fifth hit calls lightning on your target and three more", stat = "jar", v = 1 },
	{ id = "wound", name = "Open Wound", desc = "Heavy attacks build bleeding with any weapon. Bleeding bursts for 50% more", stat = "wound", v = 0.5 },
	{ id = "rime", name = "Heart of Rime", desc = "Perfect dodges chill foes near you. Chilled foes take 25% more", stat = "chill", v = 0.25 },
	{ id = "cinder", name = "Cinder Crown", desc = "Foes you slay explode", stat = "cinder", v = 1 },
	{ id = "breaker", name = "Breaker's Knuckle", desc = "Breaking a stance sends out a shockwave. +20% stance damage", stat = "poise", v = 0.2 },
	{ id = "exec", name = "Headsman's Coin", desc = "+45% damage to foes whose stance is broken", stat = "exec", v = 0.45 },
	{ id = "finish", name = "Undertow Hook", desc = "+40% damage to foes below a quarter health", stat = "finish", v = 0.4 },
	{ id = "last", name = "Sinking Oath", desc = "+45% damage while below 40% health", stat = "last", v = 0.45 },
	{ id = "glass", name = "Glass Tide", desc = "+35% damage dealt, +20% damage taken", stat = "glass", v = 0.35 },
	{ id = "after", name = "Mirror Eel", desc = "+60% damage for 3s after a perfect dodge", stat = "after", v = 0.6 },
	{ id = "echo", name = "Last Echo", desc = "Perfect dodges restore 7% health", stat = "dodgeHeal", v = 0.07 },
	{ id = "bell", name = "Cracked Handbell", desc = "Perfect dodges take 3s off your skill", stat = "dodgeSkill", v = 3 },
	{ id = "steel", name = "Answering Steel", desc = "Parries strike back four times as hard and restore 6% health", stat = "riposte", v = 0.06 },
	{ id = "stand", name = "Second Bell", desc = "Once a day, a killing blow leaves you standing", stat = "stand", v = 1 },
	{ id = "slayer", name = "Slayer's Chalice", desc = "Kills restore 4% health, elites 25%", stat = "killHeal", v = 0.04 },
	{ id = "leech", name = "Lamprey Ring", desc = "Heal 3% of damage dealt", stat = "leech", v = 0.03 },
	{ id = "flask", name = "Brinefire Flask", desc = "Drinking grants +35% damage for 8s", stat = "brew", v = 0.35 },
	{ id = "extra", name = "Tear of the Choir", desc = "+1 flask charge", stat = "flasks", v = 1 },
	{ id = "lung", name = "Diver's Lung", desc = "Dodges cost 40% less stamina", stat = "lung", v = 0.4 },
	{ id = "hymn", name = "Unfinished Hymn", desc = "Ultimate charges 35% faster", stat = "ult", v = 0.35 },
	{ id = "heart", name = "Anchor Heart", desc = "+20% max health", stat = "hp", v = 0.2 },
	{ id = "oath", name = "Lantern Oath", desc = "You and allies near you take 12% less damage", stat = "aura", v = 0.12 },
}
----------------------------------------------------------------- what outlasts a run: marks buy keepsakes and dyes, victories raise the tide
D.Keeps = {
	{ id = "purse", name = "Drowned Purse", cost = 40, desc = "Begin with 120 tolls" },
	{ id = "dice", name = "Gull-bone Dice", cost = 50, desc = "Two more relic rerolls" },
	{ id = "flask", name = "Dented Flask", cost = 70, desc = "One more flask charge" },
	{ id = "knell", name = "Small Knell", cost = 80, desc = "Begin with your ultimate ready" },
	{ id = "stone", name = "Harbour Whetstone", cost = 110, desc = "Begin with a rare weapon" },
	{ id = "casket", name = "Sealed Casket", cost = 180, desc = "Choose a relic as the run begins" },
}
D.Dyes = {
	{ id = "sworn", name = "Sworn Colours", cost = 0 },
	{ id = "ash", name = "Ashen", cost = 80, a = rgb(202, 196, 188), b = rgb(140, 136, 136) },
	{ id = "blood", name = "Crimson", cost = 140, a = rgb(116, 26, 36), b = rgb(172, 54, 54) },
	{ id = "dusk", name = "Dusk", cost = 200, a = rgb(62, 44, 100), b = rgb(124, 96, 186) },
	{ id = "gild", name = "Gilded", cost = 280, a = rgb(36, 32, 36), b = rgb(204, 158, 72) },
	-- earned, never sold: the end of each character's story
	{ id = "evening", name = "Last Evening", cost = 1, tale = "Blade", a = rgb(150, 70, 58), b = rgb(240, 180, 110) },
	{ id = "eastgate", name = "East Gate", cost = 1, tale = "Bastion", a = rgb(52, 58, 72), b = rgb(150, 190, 214) },
	{ id = "verse", name = "Fourth Verse", cost = 1, tale = "Oracle", a = rgb(32, 84, 104), b = rgb(226, 232, 222) },
	{ id = "lantern", name = "Fish Lantern", cost = 1, tale = "Ranger", a = rgb(34, 66, 56), b = rgb(246, 150, 62) },
}
D.Cloth = { -- the two cloth colours of each oath, which dyes replace
	Blade = { rgb(66, 74, 104), rgb(104, 124, 172) }, Bastion = { rgb(96, 98, 114), rgb(172, 166, 160) },
	Oracle = { rgb(48, 124, 128), rgb(110, 170, 145) }, Ranger = { rgb(98, 136, 74), rgb(110, 86, 70) },
}
function D.dye(model, hero, id)
	local cloth, dye = D.Cloth[hero], nil
	for _, d in D.Dyes do
		dye = if d.id == id then d else dye
	end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and (p.Name == "Trim" or p.Name == "Cape") and p.Material ~= Enum.Material.Neon then
			local slot = p:GetAttribute("Cloth")
			if not slot then
				for i, c in cloth do
					if math.abs(p.Color.R - c.R) + math.abs(p.Color.G - c.G) + math.abs(p.Color.B - c.B) < 0.02 then
						slot = i
						p:SetAttribute("Cloth", i)
					end
				end
			end
			if slot then
				p.Color = if dye and dye.a then (if slot == 1 then dye.a else dye.b) else cloth[slot]
			end
		end
	end
end
-- a glow drifting off the shoulders. Looks only
function D.adorn(model, id)
	local torso = model and model:FindFirstChild("UpperTorso")
	if not torso then
		return
	end
	local was = torso:FindFirstChild("Glow")
	if was then
		was:Destroy()
	end
	for _, a in D.Auras do
		if a.id == id then
			local soft = a.tex == "smoke"
			local e = Instance.new("ParticleEmitter")
			e.Name = "Glow"
			e.Texture = "rbxasset://textures/particles/" .. a.tex .. "_main.dds"
			e.Color, e.LightEmission = ColorSequence.new(a.color), if soft then 0.4 else 1
			e.Rate, e.Lifetime, e.Speed = if soft then 7 else 12, NumberRange.new(0.9, 1.7), NumberRange.new(0.5, 1.8)
			e.Size = if soft then NumberSequence.new(0.9, 2) else NumberSequence.new(0.42, 0)
			e.Transparency = NumberSequence.new(if soft then 0.75 else 0.25, 1)
			e.SpreadAngle, e.Acceleration = Vector2.new(180, 180), Vector3.new(0, 2.2, 0)
			e.Parent = torso
		end
	end
end
D.Tides = {
	{ name = "Low Tide", desc = "A light sleep. The dream as it is" },
	{ name = "Rising Tide", desc = "Foes hit harder and last longer. +25% marks" },
	{ name = "Spring Tide", desc = "One flask fewer. +50% marks" },
	{ name = "Storm Tide", desc = "Night bosses wake enraged. +75% marks" },
	{ name = "Black Tide", desc = "No rerolls, and a stronger sovereign. +100% marks" },
}
D.BonusCap = 1.25 -- damage bonuses add together and stop here

----------------------------------------------------------------- rites: optional fights scattered over the island each day
D.Rites = {
	trial = { title = "BELL OF TRIAL", label = "Ring the Bell of Trial", info = "Three waves for a relic", color = D.Colors.gold },
	pact = { title = "BLOOD PACT", label = "Swear the Blood Pact", info = "You take 20% more damage. Relic, weapon and 200 tolls", color = D.Colors.blood },
	grave = { title = "SEALED GRAVE", label = "Break the seal", info = "Wakes a Sealkeeper guarding a fine weapon", color = D.Colors.violet },
	light = { title = "DROWNED LIGHT", label = "Rekindle the light", info = "Hold the circle for 25 seconds to gain a level", color = D.Colors.sea },
	thief = { title = "TOLL THIEF", label = "Startle the Toll Thief", info = "Run it down before it slips away", color = rgb(255, 214, 90) },
}

----------------------------------------------------------------- enemies
-- attack kinds: melee, slam (circle ahead), leap (travel then slam), proj, wave (ground crescent), ring, rain (circles on players), line, summon
local function a(t) return t end
D.Enemies = {
	Husk = { name = "Drowned Husk", weapon = "Cleaver", stance = "husk", hp = 250, dmg = 40, speed = 13, poise = 30, tolls = 20, scale = 1, attacks = {
		a { clip = "Claw1", kind = "melee", range = 7, reach = 7.5, arc = 110, hold = 0.12, cd = 1.5 },
		a { clip = "Claw2", kind = "melee", range = 14, min = 6, reach = 7.5, arc = 90, hold = 0.2, cd = 2.4, dmg = 1.25 } } },
	Harpooner = { name = "Wrecker", weapon = "Harpoon", stance = "spear", hp = 345, dmg = 50, speed = 13, poise = 36, tolls = 30, scale = 1.06, tint = rgb(150, 160, 150), attacks = {
		a { clip = "Spear1", kind = "melee", range = 11, reach = 12, arc = 45, hold = 0.32, cd = 1.8 },
		a { clip = "Cast1", kind = "proj", proj = "harpoon", range = 60, min = 20, hold = 0.45, cd = 4, dmg = 0.8, speed = 85 } } },
	Archer = { name = "Lantern Archer", weapon = "OldBow", stance = "bow", hp = 225, dmg = 42, speed = 14, poise = 22, tolls = 32, scale = 1.02, keep = 44, attacks = {
		a { clip = "Bow1", kind = "proj", proj = "arrow", range = 95, hold = 0.55, cd = 2.6, speed = 105 },
		a { clip = "Bow1", kind = "proj", proj = "arrow", range = 60, hold = 0.8, cd = 7, dmg = 0.8, speed = 90, count = 3, spread = 24 } } },
	Knight = { name = "Drowned Knight", weapon = "OldSword", stance = "sword", hp = 860, dmg = 64, speed = 14, poise = 80, tolls = 62, scale = 1.12, attacks = {
		a { clip = "Sword1", next = "Sword2", kind = "melee", range = 9, reach = 9.5, arc = 120, hold = 0.34, cd = 1.7 },
		a { clip = "Sword3", kind = "melee", range = 13, min = 6, reach = 10, arc = 70, hold = 0.42, cd = 2.6, dmg = 1.35, heavy = true } } },
	Cantor = { name = "Drowned Cantor", weapon = "Crook", stance = "priest", hp = 360, dmg = 50, speed = 10, poise = 26, tolls = 44, scale = 1.05, keep = 32, attacks = {
		a { clip = "Cast2", kind = "proj", proj = "orb", range = 75, hold = 0.4, cd = 2.6, speed = 46, homing = 1.3 },
		a { clip = "CastBig", kind = "rain", range = 60, radius = 9, count = 1, hold = 0.1, cd = 6, dmg = 1.2 } } },
	Brute = { name = "Bellbound Brute", weapon = "OldMaul", stance = "great", hp = 1780, dmg = 94, speed = 12, poise = 150, tolls = 130, scale = 1.42, attacks = {
		a { clip = "Great1", next = "Great2", kind = "melee", range = 12, reach = 13, arc = 130, hold = 0.34, cd = 2.4 },
		a { clip = "Great3", kind = "slam", range = 15, radius = 10, ahead = 8, hold = 0.45, cd = 3.2, dmg = 1.3, heavy = true } } },
	Sealkeeper = { name = "Sealkeeper", weapon = "Key", stance = "great", hp = 6400, dmg = 92, speed = 15, poise = 230, tolls = 340, scale = 1.6, elite = true, attacks = {
		a { clip = "Great1", next = "Great2", kind = "melee", range = 14, reach = 15, arc = 140, hold = 0.24, cd = 1.8 },
		a { clip = "Great3", kind = "slam", range = 17, radius = 12, ahead = 9, hold = 0.35, cd = 2.8, dmg = 1.3, heavy = true },
		a { clip = "LeapSlam", kind = "leap", range = 55, min = 20, radius = 13, hold = 0.1, cd = 6, dmg = 1.4, heavy = true } } },

	-- inner: closer than this the long arms go over you. It answers that with one slow embrace
	Mourner = { name = "Thorn Mourner", stance = "mourn", hp = 380, dmg = 50, speed = 8.5, poise = 46, tolls = 52, scale = 1.34, color = rgb(190, 226, 206), attacks = {
		a { clip = "Reap", kind = "melee", range = 11, min = 3.5, reach = 11, inner = 5, arc = 130, hold = 0.3, cd = 2.2, w = 3 },
		a { clip = "Rake", kind = "slam", range = 14, min = 6, ahead = 9.5, radius = 4, fx = "rake", hold = 0.3, cd = 3, dmg = 1.3, heavy = true, w = 2 },
		a { clip = "Clasp", kind = "melee", range = 4.5, reach = 6, arc = 200, hold = 0.5, cd = 1.9, dmg = 1.5, heavy = true, w = 3 } } },
	-- crack: from behind every blow finds the light and counts for more, on the front it finds stone
	Waystone = { name = "Waystone Walker", stance = "stone", hp = 980, dmg = 72, speed = 8, poise = 120, tolls = 95, scale = 1.66, crack = true, color = rgb(255, 190, 92), attacks = {
		a { clip = "Claw1", kind = "melee", range = 9, reach = 11, arc = 130, hold = 0.42, cd = 2.6, w = 2 },
		a { clip = "Pound", kind = "slam", range = 13, ahead = 8, radius = 6.5, hold = 0.4, cd = 3.4, dmg = 1.3, heavy = true, w = 3 },
		a { clip = "Stomp", kind = "slam", range = 7, ahead = 1, radius = 11, hold = 0.4, cd = 5, dmg = 0.9, heavy = true, w = 2 } } },

	-- guard: how much its shield takes before it is thrown open. From behind, or in the middle of its own blow, there is no shield
	Warden = { name = "Unburied Warden", weapon = "OldSword", stance = "ward", hp = 620, dmg = 58, speed = 11, poise = 70, tolls = 70, scale = 1.14, guard = 74, color = rgb(255, 132, 48), attacks = {
		a { clip = "Bash", kind = "melee", range = 9, reach = 8.5, arc = 90, hold = 0.16, cd = 2.4, w = 3 },
		a { clip = "Sword1", next = "Sword2", kind = "melee", range = 9, reach = 9.5, arc = 120, hold = 0.36, cd = 2, w = 2 },
		a { clip = "Sword3", kind = "melee", range = 12, min = 5, reach = 10, arc = 70, hold = 0.46, cd = 3, dmg = 1.35, heavy = true, w = 2 } } },

	-- hunts in a pack: it trots round you out of reach, and one at a time they come in
	Bellhound = { name = "Bellhound", hp = 290, dmg = 44, speed = 21, poise = 34, tolls = 26, scale = 1.05, color = rgb(255, 150, 62), prowl = 17, attacks = {
		a { clip = "Bite", kind = "melee", range = 7.5, reach = 8, arc = 80, hold = 0.14, cd = 1.9, w = 2 },
		a { clip = "Rend", kind = "melee", range = 6, reach = 7.5, arc = 150, hold = 0.2, cd = 2.6, dmg = 1.15 },
		a { clip = "LeapSlam", kind = "leap", range = 34, min = 8.5, radius = 5.5, hold = 0.18, cd = 3.4, dmg = 1.25, heavy = true, w = 4, fx = "dust" } } },

	Thief = { name = "Toll Thief", outfit = "Husk", stance = "husk", hp = 300, dmg = 0, speed = 25, poise = 1e6, tolls = 200, scale = 0.8, flee = true, glow = rgb(255, 214, 90), attacks = {} },

	------------------------------------------------------------- night bosses
	VesperKnight = { name = "Vesper Knight, the First Dusk", weapon = "Greatsword", stance = "great", boss = true, music = "boss1", color = D.Colors.violet,
		hp = 23800, dmg = 122, speed = 17, poise = 430, tolls = 900, scale = 2.15, opener = "ring", attacks = {
		-- lock: how long before the blow it stops turning. rest: how long it stands open afterwards. fx "cleave": steel and stone, no magic. Magic is for the second half
		a { clip = "Great1", next = "Great2", then_ = "Great3", kind = "melee", range = 17, reach = 19, arc = 150, hold = 0.26, cd = 1.5, w = 3, lock = 0.3, rest = 1.5 },
		a { clip = "GreatFall", kind = "slam", range = 21, radius = 11, ahead = 13, hold = 0.8, cd = 2, dmg = 1.3, heavy = true, w = 2, lock = 0.4, rest = 1.7, tell = "heavy", fx = "cleave" },
		a { clip = "LeapSlam", kind = "leap", range = 57, min = 30, radius = 14, hold = 0.12, cd = 4, dmg = 1.35, heavy = true, w = 3, land = 0.35, rest = 1.5, tell = "heavy", fx = "cleave" },
		a { clip = "DashSlash", kind = "dash", range = 39, min = 16, reach = 17, arc = 160, hold = 0.62, cd = 3.4, dmg = 1.15, w = 3, unblock = true, lock = 0.3, rest = 1.2 },
		a { clip = "SwordH", kind = "wave", range = 90, min = 14, hold = 0.36, cd = 3, dmg = 0.9, w = 2, phase = 2, count = 2, lock = 0.3 },
		a { clip = "Plant", kind = "ring", range = 60, hold = 0.35, cd = 6, dmg = 1.1, w = 2, phase = 2, tell = "heavy", rest = 1.5, fx = "cleave" },
		a { clip = "Ascend", kind = "skyfall", range = 160, min = 14, radius = 20, count = 1, cd = 16, dmg = 1.2, w = 2, phase = 2, after = 0.4 },
		a { clip = "Great2", kind = "melee", range = 15, reach = 18, arc = 150, hold = 0.2, cd = 1.2, w = 2, lock = 0.3, rest = 0.7 } } },
	PalePrior = { name = "The Pale Prior", weapon = "Staff", stance = "priest", boss = true, music = "boss2", color = D.Colors.sea,
		hp = 24400, dmg = 130, speed = 14, poise = 400, tolls = 1300, scale = 2.3, keep = 24, attacks = {
		a { clip = "Cast2", kind = "proj", proj = "orb", range = 120, hold = 0.22, cd = 1.8, speed = 58, homing = 1.5, count = 5, spread = 60, w = 3 },
		a { clip = "CastBig", kind = "rain", range = 120, radius = 12, count = 4, hold = 0.12, cd = 3, dmg = 1.15, w = 3 },
		a { clip = "Great1", next = "Great2", kind = "melee", range = 16, reach = 19, arc = 160, hold = 0.25, cd = 1.6, w = 3 },
		a { clip = "Plant", kind = "ring", range = 80, hold = 0.25, cd = 5, w = 2, count = 2 },
		a { clip = "Rift", kind = "line", range = 100, min = 14, radius = 9, hold = 0.2, cd = 3.5, dmg = 1.1, w = 2 },
		a { clip = "Call", kind = "summon", range = 200, summon = "Husk", count = 3, cd = 18, w = 2, phase = 2 },
		a { clip = "Nova", kind = "proj", proj = "orb", range = 140, hold = 0.3, cd = 6, speed = 34, count = 12, spread = 360, w = 3, phase = 2 } } },

	Bellringer = { name = "The Drowned Bellringer, Last to Leave", weapon = "BellMaul", stance = "great", boss = true, music = "boss1", color = rgb(255, 166, 70),
		hp = 22500, dmg = 126, speed = 14, poise = 470, tolls = 900, scale = 2.3, attacks = {
		a { clip = "Great1", next = "Great2", kind = "melee", range = 17, reach = 19, arc = 150, hold = 0.38, cd = 1.8, w = 3 },
		a { clip = "Great3", kind = "slam", range = 22, radius = 16, ahead = 12, hold = 0.55, cd = 2.4, dmg = 1.35, heavy = true, w = 3 },
		a { clip = "Haul", kind = "chains", range = 95, min = 9, radius = 6, hold = 0.25, cd = 5, dmg = 0.45, w = 5 },
		a { clip = "Plant", kind = "ring", range = 70, hold = 0.45, cd = 6, dmg = 0.95, w = 3, count = 2 },
		a { clip = "LeapSlam", kind = "leap", range = 90, min = 26, radius = 18, hold = 0.2, cd = 5, dmg = 1.3, heavy = true, w = 2 },
		a { clip = "Rift", kind = "line", range = 100, min = 8, radius = 9, hold = 0.1, cd = 4, dmg = 1.1, w = 3, count = 3, phase = 2 },
		a { clip = "Snatch", kind = "grab", range = 40, min = 6, speed = 66, cd = 12, w = 2 } } },
	GaleWidow = { name = "The Gale Widow, Bride of Storms", outfit = "GaleWidowHD", weapon = "StormLanceHD", stance = "spear", boss = true, music = "boss2", color = rgb(255, 232, 110),
		hp = 23100, dmg = 122, speed = 23, poise = 370, tolls = 1300, scale = 2.1, attacks = {
		a { clip = "Spear1", next = "Spear1", then_ = "Great1", kind = "melee", range = 18, reach = 21, arc = 70, hold = 0.3, cd = 1.4, w = 4 },
		a { clip = "DashSlash", next = "DashSlash", kind = "dash", range = 80, min = 18, reach = 17, arc = 150, hold = 0.36, cd = 3, dmg = 1.05, w = 3 },
		a { clip = "Pierce", next = "Spear1", kind = "melee", vanish = true, range = 120, reach = 21, arc = 60, hold = 0.5, cd = 5, dmg = 1.2, w = 4, unblock = true },
		a { clip = "Gyre", kind = "cyclone", range = 120, hold = 0.1, cd = 8, dmg = 0.75, w = 3, count = 2, spread = 80 },
		a { clip = "SwordH", kind = "wave", range = 100, min = 12, hold = 0.3, cd = 3, dmg = 0.85, w = 2, count = 3 },
		a { clip = "LeapSlam", kind = "leap", range = 90, min = 24, radius = 15, hold = 0.08, cd = 4, dmg = 1.2, heavy = true, w = 2, phase = 2 } } },

	------------------------------------------------------------- sovereigns (final)
	Leviathan = { name = "The Salt Leviathan, King Below", weapon = "Spear", stance = "king", boss = true, final = true, music = "final1", color = D.Colors.frost, turn = { "The Sea Stands Up", "He remembers how deep it was" }, hush = "The Last High Tide",
		hp = 43800, dmg = 150, speed = 18, poise = 560, tolls = 0, scale = 2.7, attacks = {
		a { clip = "Great1", next = "Great2", then_ = "Spear1", kind = "melee", range = 21, reach = 25, arc = 150, hold = 0.24, cd = 1.4, w = 3 },
		a { clip = "Spear1", next = "Spear1", kind = "melee", range = 26, reach = 29, arc = 50, hold = 0.46, cd = 1.8, w = 3, unblock = true },
		a { clip = "LeapSlam", kind = "leap", range = 110, min = 24, radius = 22, hold = 0.1, cd = 4, dmg = 1.35, heavy = true, w = 3 },
		a { clip = "Rift", kind = "line", range = 120, min = 10, radius = 11, hold = 0.2, cd = 3, dmg = 1.1, w = 2, count = 3 },
		a { clip = "DashSlash", kind = "dash", range = 90, min = 22, reach = 20, arc = 140, hold = 0.34, cd = 3, dmg = 1.15, w = 2 },
		a { clip = "Plant", kind = "ring", range = 90, hold = 0.2, cd = 5, w = 3, count = 3, phase = 2 },
		a { clip = "CastBig", kind = "rain", range = 140, radius = 14, count = 7, hold = 0.1, cd = 4, w = 3, phase = 2 },
		a { clip = "Drown", kind = "flood", range = 200, hold = 0.1, cd = 16, w = 5, phase = 2 },
		a { clip = "Ascend", kind = "skyfall", range = 260, min = 14, radius = 27, count = 2, cd = 15, dmg = 1.35, w = 3 },
		a { clip = "Snatch", kind = "grab", range = 46, min = 6, cd = 11, w = 3 },
		a { clip = "Part", kind = "walls", range = 260, count = 3, cd = 17, dmg = 0.85, w = 4, phase = 2 } } },
	ThornRegent = { name = "Thorn Regent, Last Rose", weapon = "Scimitar", stance = "sword", boss = true, final = true, music = "final2", color = D.Colors.thorn, turn = { "The Last Rose Opens", "Every petal has an edge" }, hush = "The Quiet Garden",
		hp = 41200, dmg = 142, speed = 22, poise = 500, tolls = 0, scale = 2.35, attacks = {
		a { clip = "Sword1", next = "Sword2", then_ = "Sword3", kind = "melee", range = 17, reach = 19, arc = 150, hold = 0.24, cd = 1.1, w = 4 },
		a { clip = "DashSlash", next = "DashSlash", kind = "dash", range = 90, min = 16, reach = 18, arc = 170, hold = 0.28, cd = 2, dmg = 1.1, w = 4 },
		a { clip = "SwordH", kind = "wave", range = 110, min = 10, hold = 0.24, cd = 2.4, dmg = 0.9, w = 3, count = 3 },
		a { clip = "LeapSlam", kind = "leap", range = 90, min = 24, radius = 17, hold = 0.08, cd = 4, dmg = 1.3, heavy = true, w = 2 },
		a { clip = "CastBig", kind = "rain", range = 140, radius = 10, count = 9, hold = 0.1, cd = 4, w = 3, phase = 2 },
		a { clip = "Bloom", kind = "wave", range = 110, hold = 0.24, cd = 3, w = 3, count = 8, spread = 360, phase = 2 },
		a { clip = "Sow", kind = "briar", range = 120, radius = 10, count = 3, hold = 0.15, cd = 7, dmg = 0.3, w = 4, phase = 2 },
		a { clip = "Call", kind = "summon", summon = "RegentShade", life = 24, range = 260, count = 2, cd = 24, w = 6, phase = 2 },
		a { clip = "Snatch", kind = "grab", range = 46, min = 6, speed = 92, cd = 12, w = 2 },
		a { clip = "Ascend", kind = "skyfall", range = 260, min = 18, radius = 22, count = 3, cd = 16, dmg = 1.2, w = 2 },
		a { clip = "Part", kind = "walls", range = 260, count = 4, cd = 19, dmg = 0.75, w = 3, phase = 2 } } },
	RegentShade = { name = "Petal of the Regent", outfit = "ThornRegent", weapon = "Scimitar", stance = "sword", color = D.Colors.thorn, glow = D.Colors.thorn,
		hp = 3000, dmg = 80, speed = 21, poise = 130, tolls = 0, scale = 1.7, attacks = {
		a { clip = "Sword1", next = "Sword2", kind = "melee", range = 13, reach = 14, arc = 140, hold = 0.34, cd = 2, w = 3 },
		a { clip = "DashSlash", kind = "dash", range = 60, min = 14, reach = 14, arc = 150, hold = 0.45, cd = 4, w = 3 } } },
}
------------------------------------------------------------- captains and field bosses, built on the common ranks
local function captain(id, base, o)
	local e = table.clone(D.Enemies[base])
	for k, v in o do
		e[k] = v
	end
	e.outfit, e.elite = base, true
	D.Enemies[id] = e
end
local combo = a { clip = "Great1", next = "Great2", kind = "melee", range = 14, reach = 15, arc = 140, hold = 0.3, cd = 1.9, w = 3 }
local slam = a { clip = "Great3", kind = "slam", range = 17, radius = 12, ahead = 9, hold = 0.42, cd = 2.8, dmg = 1.3, heavy = true, w = 2 }
local leap = a { clip = "LeapSlam", kind = "leap", range = 60, min = 20, radius = 13, hold = 0.14, cd = 6, dmg = 1.35, heavy = true, w = 2 }
local rush = a { clip = "DashSlash", kind = "dash", range = 55, min = 16, reach = 14, arc = 150, hold = 0.55, cd = 4, dmg = 1.1, w = 2, unblock = true }
local ringOut = a { clip = "Plant", kind = "ring", range = 50, hold = 0.4, cd = 7, dmg = 0.9, w = 2 }
captain("Castellan", "Knight", { name = "The Castellan, Keeper of an Empty Throne", weapon = "Greatsword", stance = "great", hp = 13200, dmg = 100, speed = 16, poise = 300, tolls = 700, scale = 1.95, tone = rgb(206, 164, 84), drop = 3, attacks = {
	combo, slam, rush, leap, a { clip = "SwordH", kind = "wave", range = 80, min = 12, hold = 0.36, cd = 5, dmg = 0.9, w = 2, count = 3 } } })
captain("Choirmaster", "Cantor", { name = "The Choirmaster", hp = 6900, dmg = 78, speed = 12, poise = 180, tolls = 460, scale = 1.7, keep = 24, tone = rgb(110, 226, 214), attacks = {
	a { clip = "Cast2", kind = "proj", proj = "orb", range = 95, hold = 0.35, cd = 2.6, speed = 46, homing = 1.3, count = 3, spread = 44, w = 3 },
	a { clip = "CastBig", kind = "rain", range = 90, radius = 11, count = 3, hold = 0.14, cd = 4, dmg = 1.15, w = 3 }, ringOut, a { clip = "Great1", kind = "melee", range = 12, reach = 14, arc = 150, hold = 0.34, cd = 2, w = 3 } } })
captain("Captain", "Knight", { name = "Captain of the Watch", hp = 7400, dmg = 84, speed = 16, poise = 210, tolls = 400, scale = 1.55, tone = rgb(130, 92, 190), attacks = {
	a { clip = "Sword1", next = "Sword2", then_ = "Sword3", kind = "melee", range = 12, reach = 13, arc = 130, hold = 0.3, cd = 1.8, w = 4 }, rush, a { clip = "SwordH", kind = "wave", range = 70, min = 14, hold = 0.4, cd = 6, dmg = 0.85, w = 1 } } })
captain("OldHarpooner", "Harpooner", { name = "The Old Harpooner", hp = 7200, dmg = 82, speed = 15, poise = 200, tolls = 420, scale = 1.6, tone = rgb(92, 142, 150), attacks = {
	a { clip = "Spear1", next = "Spear2", kind = "melee", range = 15, reach = 17, arc = 60, hold = 0.32, cd = 1.8, w = 4 }, a { clip = "Haul", kind = "chains", range = 70, min = 14, radius = 6, hold = 0.35, cd = 6, dmg = 0.45, w = 3 }, leap } })
captain("Gatebreaker", "Brute", { name = "The Gatebreaker", hp = 9000, dmg = 100, speed = 13, poise = 270, tolls = 460, scale = 1.9, tone = rgb(176, 84, 62), attacks = {
	combo, slam, leap, a { clip = "Rift", kind = "line", range = 70, min = 8, radius = 8, hold = 0.2, cd = 6, dmg = 1.05, w = 2 } } })
captain("FrostCaptain", "Knight", { name = "Warden of the White Teeth", weapon = "Greatsword", stance = "great", hp = 11400, dmg = 94, speed = 16, poise = 270, tolls = 560, scale = 1.8, tone = rgb(170, 220, 255), drop = 3, attacks = {
	combo, slam, a { clip = "SwordH", kind = "wave", range = 90, min = 10, hold = 0.34, cd = 4, dmg = 0.9, w = 3, count = 3 }, ringOut } })
captain("EmberBrute", "Brute", { name = "The Ember Glutton", hp = 12300, dmg = 102, speed = 13, poise = 300, tolls = 560, scale = 2, tone = rgb(255, 122, 56), glow = rgb(255, 122, 56), drop = 3, attacks = {
	combo, slam, leap, a { clip = "Rift", kind = "line", range = 90, min = 8, radius = 9, hold = 0.24, cd = 5, dmg = 1.05, w = 3, count = 3 }, ringOut } })
captain("RotKeeper", "Sealkeeper", { name = "Keeper of the Red Bloom", hp = 11600, dmg = 92, speed = 15, poise = 270, tolls = 560, scale = 1.85, tone = rgb(206, 52, 78), drop = 3, attacks = {
	combo, slam, leap, a { clip = "Sow", kind = "briar", range = 80, radius = 9, count = 2, hold = 0.2, cd = 9, dmg = 0.28, w = 3 }, a { clip = "Call", kind = "summon", range = 120, summon = "Husk", count = 3, cd = 20, w = 2 } } })
captain("Tocsin", "Bellhound", { name = "Tocsin, Mother of the Pack", hp = 7000, dmg = 84, speed = 21, poise = 200, tolls = 430, scale = 2.05, prowl = 24, attacks = {
	a { clip = "Bite", next = "Rend", kind = "melee", range = 13, reach = 14, arc = 110, hold = 0.3, cd = 1.9, w = 4 },
	a { clip = "Rend", kind = "melee", range = 11, reach = 14, arc = 200, hold = 0.36, cd = 2.6, dmg = 1.1, w = 2 },
	a { clip = "LeapSlam", kind = "leap", range = 62, min = 20, radius = 11, hold = 0.26, cd = 4.5, dmg = 1.35, heavy = true, w = 3, land = 0.3, rest = 1.5, fx = "cleave" },
	a { clip = "Howl", kind = "summon", range = 120, summon = "Bellhound", count = 2, hold = 0.1, cd = 26, w = 2, phase = 1 } } })
D.FieldBosses = { "Tocsin", "Captain", "OldHarpooner", "Gatebreaker", "Choirmaster", "Sealkeeper" }
require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Arms"))(D) -- weapons, relics, marks, items
do -- the whole cast slowed together
	local seen = {}
	for id, e in D.Enemies do
		e.speed = math.floor(e.speed * D.Pace.foes * 10 + 0.5) / 10
		for _, k in e.attacks do
			if not seen[k] then
				seen[k] = true
				k.cd *= D.Pace.wait
			end
		end
	end
	for _, w in D.Weapons do
		w.rate *= D.Pace.swing
	end
end
-- what waits at the small places, drawn fresh each day
D.Packs = {
	camp = { { "Harpooner", "Husk", "Husk", "Husk", "Archer" }, { "Knight", "Husk", "Husk", "Archer" }, { "Brute", "Husk", "Husk" }, { "Harpooner", "Harpooner", "Cantor", "Husk" }, { "Harpooner", "Bellhound", "Bellhound" } },
	ruin = { { "Mourner", "Mourner" }, { "Mourner", "Husk", "Husk" }, { "Waystone" }, { "Warden", "Husk" }, { "Warden", "Warden" }, { "Husk", "Husk", "Husk" }, { "Knight", "Archer" }, { "Cantor", "Husk", "Husk" } },
	rise = { { "Cantor", "Cantor", "Knight" }, { "Cantor", "Archer", "Archer" } },
	font = { { "Husk", "Husk" }, {}, {} },
	roam = { { "Waystone" }, { "Mourner" }, { "Mourner", "Mourner" }, { "Warden" }, { "Bellhound", "Bellhound", "Bellhound" }, { "Bellhound", "Bellhound" }, { "Husk", "Husk", "Husk" }, { "Husk", "Harpooner" }, { "Knight", "Husk" }, { "Cantor", "Husk", "Husk" }, { "Knight", "Knight" }, { "Archer", "Archer", "Husk" } },
}
-- kept out of the world until they have a body worth showing (owner, 2026-12-31). Empty this table to bring them back
D.Off = { Bellhound = true, Tocsin = true, Warden = true, Mourner = true, Waystone = true }
for kind, packs in D.Packs do
	local kept = {}
	for _, set in packs do
		local good = #set == 0
		for _, id in set do
			good = good or not D.Off[id]
		end
		if good then
			for i, id in set do
				set[i] = if D.Off[id] then "Husk" else id
			end
			table.insert(kept, set)
		end
	end
	D.Packs[kind] = kept
end
for i = #D.FieldBosses, 1, -1 do
	if D.Off[D.FieldBosses[i]] then
		table.remove(D.FieldBosses, i)
	end
end
-- wandering merchants, paid in tolls
D.Goods = {
	{ id = "blade", name = "Wrapped Weapon", desc = "One weapon from the better end of the cart", cost = 180 },
	{ id = "stone", name = "Salt Whetstone", desc = "Raise the weapon in your hand by one grade", cost = 260 },
	{ id = "jars", name = "A Handful of Jars", desc = "Two things for your pouch, picked by the merchant", cost = 80 },
	{ id = "relic", name = "Tarnished Relic", desc = "Choose one of three relics", cost = 320 },
	{ id = "flask", name = "Stoppered Flask", desc = "One more flask charge for this run", cost = 240 },
	{ id = "salve", name = "Bitter Salve", desc = "Full health and full flasks, now", cost = 90 },
}
-- one free meal before setting out
D.Meals = {
	{ id = "broth", name = "Marrow Broth", desc = "+10% health for the next run", stat = "hp", v = 0.1 },
	{ id = "fish", name = "Salted Herring", desc = "Dodges cost 20% less stamina", stat = "lung", v = 0.2 },
	{ id = "bread", name = "Bell-ringer's Loaf", desc = "Your ultimate charges 20% faster", stat = "ult", v = 0.2 },
}
-- three of these each day, the same for everyone
D.Bounties = {
	{ text = "Send %d dreams away", stat = "kills", n = 60, marks = 25 }, { text = "Fell %d captains", stat = "elites", n = 3, marks = 30 },
	{ text = "Outlast %d nights", stat = "nights", n = 2, marks = 35 }, { text = "Ring the Great Bell", stat = "wins", n = 1, marks = 50 },
	{ text = "Answer %d rites", stat = "rites", n = 3, marks = 30 }, { text = "Take %d boss rewards", stat = "echoes", n = 4, marks = 25 },
	{ text = "Raise %d fallen friends", stat = "revives", n = 2, marks = 30 }, { text = "Drink from %d fonts", stat = "fonts", n = 2, marks = 20 },
}
D.DailyGift = 25
-- looks only: nothing here makes anyone stronger
D.Auras = {
	{ id = "a_ash", name = "Falling Ash", cost = 120, color = rgb(190, 184, 178), tex = "smoke" }, { id = "a_gold", name = "Gold Motes", cost = 220, color = rgb(255, 206, 110), tex = "sparkles" },
	{ id = "a_sea", name = "Sea Lights", cost = 220, color = rgb(110, 236, 224), tex = "sparkles" }, { id = "a_ember", name = "Embers", cost = 320, color = rgb(255, 120, 50), tex = "fire" }, { id = "a_dusk", name = "Violet Dusk", cost = 420, color = rgb(160, 110, 255), tex = "smoke" },
}
D.Trails = {
	{ id = "t_sea", name = "Tide Cut", cost = 90, color = rgb(110, 236, 224) }, { id = "t_blood", name = "Red Cut", cost = 140, color = rgb(255, 60, 74) }, { id = "t_dusk", name = "Dusk Cut", cost = 180, color = rgb(170, 110, 255) },
	{ id = "t_gild", name = "Gilded Cut", cost = 260, color = rgb(255, 200, 90) }, { id = "t_void", name = "Black Cut", cost = 340, color = rgb(40, 34, 60) },
}
-- things that would cost Robux. asset = 0 means it has not been created on Roblox yet, so nobody gets to see it
D.Store = {
	{ id = "supporter", kind = "pass", asset = 0, name = "Supporter of the Bell", desc = "A gold name in the hall, one exclusive dye and aura, +10% marks" },
	{ id = "wardrobe", kind = "pass", asset = 0, name = "Second Wardrobe", desc = "Save three looks for each oath" },
	{ id = "marks300", kind = "product", asset = 0, marks = 300, name = "Purse of Marks", desc = "300 marks for looks and keepsakes" },
	{ id = "marks1000", kind = "product", asset = 0, marks = 1000, name = "Chest of Marks", desc = "1000 marks for looks and keepsakes" },
	{ id = "skins", kind = "pass", asset = 0, name = "Oath Skins: The Drowned Court", desc = "A full new outfit for each of the four oaths" },
}
for i = #D.Store, 1, -1 do
	if D.Store[i].asset == 0 then
		table.remove(D.Store, i)
	end
end
D.Testers = {} -- user ids allowed to open the debug menu besides the owner
D.Test = Vector3.new(5200, 40, 0) -- the proving ground

D.NightBoss = { { "VesperKnight", "Bellringer" }, { "PalePrior", "GaleWidow" } } -- one of each pair per night
D.Finals = { "Leviathan", "ThornRegent" }
D.Plate = { Warden = true, Knight = true, Captain = true, Gatebreaker = true, Sealkeeper = true, VesperKnight = true, Bellringer = true, Bastion = true } -- these ring when they are struck
require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Chimes"))(D)
D.Omen = 1.35 -- seconds between the sign and the guardian itself
D.Kin = { -- who walks in front of each guardian
	VesperKnight = { lead = "Knight", few = { "Husk" }, say = "The dead of his own guard" },
	Bellringer = { lead = "Brute", few = { "Husk", "Harpooner" }, say = "Everyone who pulled on the rope" },
	PalePrior = { lead = "Cantor", few = { "Husk", "Archer" }, say = "His choir comes in first" },
	GaleWidow = { lead = "Harpooner", few = { "Harpooner", "Archer" }, say = "The wedding guests" },
}
for id, how in { VesperKnight = "EnterKneel", Bellringer = "EnterClimb", PalePrior = "EnterFloat", GaleWidow = "EnterGale", Leviathan = "EnterClimb", ThornRegent = "EnterBloom" } do
	D.Enemies[id].enter = how
end

----------------------------------------------------------------- locations
local Realm = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Realm"))
D.Realm, D.POI = Realm, Realm.POI
for _, poi in D.POI do
	for i, id in poi.mobs do
		poi.mobs[i] = if D.Off[id] then "Husk" else id
	end
end
D.NightSites = { "Kingsmead", "GullsRest", "PaleField", "HeronFlats", "EastLea", "WidowsAcre" }
D.Arena = Vector3.new(0, 6, -5200)
D.ArenaRadius = 250
D.Spire = Vector3.new(0, 400, -9400) -- the white tower before the last fight

----------------------------------------------------------------- the Hall of Oaths: where every run begins
D.Hall = { origin = Vector3.new(0, 60, 5200), spawn = Vector3.new(0, 0, 36), yardZ = 62, dummies = { { -31, 70, 180 }, { -38, 81, 230 }, { -25, 84, 150 }, { 84, 118, 160 }, { 100, 134, 160 }, { 116, 150, 160 } } }
D.Hub = { -- the new hall, see vault New Hub
	walk = true, -- Play in Studio starts there. Players never see it, false brings today's Hall back
	origin = Vector3.new(1600, 60, 5200),
	tree = Vector3.new(0, 9, -262), -- where a run starts
	music = "hub1", -- hub1, hub2 or hub3 in Audio
	stations = { -- where you can touch a thing, several places if it is big
		Table = { Vector3.new(5, 3, 14), Vector3.new(14, 3, -4), Vector3.new(-13, 3, -7) },
		Altar = { Vector3.new(-32.8, 3, 8.8) },
		Foes = { Vector3.new(-118, 3, 54), Vector3.new(-120, 3, 73) },
		Tree = { Vector3.new(0, 12, -235), Vector3.new(-20, 12, -243), Vector3.new(20, 12, -243) },
	},
	folk = { Archivist = { pos = Vector3.new(-111, 0, 58), yaw = -60 }, Peddler = { pos = Vector3.new(-125.5, -2, 153), yaw = -12 }, Cook = { pos = Vector3.new(-252, -2, 180), yaw = -70 }, Gravekeeper = { pos = Vector3.new(-229, -4, 51), yaw = 120 },
		Blade = { pos = Vector3.new(22.9, 0, -30.3), yaw = 150 }, Bastion = { pos = Vector3.new(34.2, 0, -27.7), yaw = 126 }, Ranger = { pos = Vector3.new(41.4, 0, -17.6), yaw = 118 }, Oracle = { pos = Vector3.new(37.0, 0, -8.5), yaw = 96 } },
}
D.Enemies.Dummy = { name = "Straw Sparring Dummy", stance = "none", dummy = true, hp = 9999, dmg = 0, speed = 0, poise = 90, tolls = 0, scale = 1, attacks = {} }
-- pos is relative to the hall; yaw 0 looks north, towards the altar
D.Folk = {
	Keeper = { name = "Maren", title = "Keeper of the Small Bell", look = "Keeper", weapon = "Staff", pos = Vector3.new(7, 1.6, -45.6), yaw = 190,
		greet = { "You are awake. Good. That makes a few of us.", "Listen. That little bell is the only one still ringing.", "There are so few of us awake. I am glad you are one of them." },
		ask = {
			{ "What are the chimes?", "Every dream leaves you something, even the ones you lose. Hang three on the small bell. When it calls you down, they go with you." },
			{ "What happened here?", "The Great Bell used to wake the whole world every morning. One day it did not ring. Sleep came in like a tide, and nobody woke up. That is the Belltide." },
			{ "What must we do?", "Go to the Round Table and ring our small bell. You will fall asleep, and walk into the dream everyone is stuck in. Last two nights there. On the third day, beat the one who guards the Great Bell, and ring it." },
			{ "Who are the monsters?", "People, once. The deeper you sleep, the bigger the dream gets, until it is wearing you. Do not hate them. Wake them." },
			{ "What if we fall?", "Then you wake up here with a sore head. Our small bell always calls you back. You keep your marks, and you try again." },
			{ "Who stopped the bell?", "Nobody will say it out loud. Go into the garden behind me and ask people what they remember of that last night. Then look at who is in the bed." } } },
	Peddler = { name = "Old Tobb", title = "Dream Peddler", look = "Peddler", pos = Vector3.new(-17.7, 0, 41.9), yaw = -23,
		greet = { "Everything on this table came out of somebody's dream. Mostly mine.", "Marks up front. Customers keep falling asleep on me.", "Ah, a face with money behind it." },
		act = { { "Show me your wares", "satchel" } },
		ask = {
			{ "What are marks?", "Little lead tokens. You get some for every dream you walk, win or lose. I take them, you take something useful. Simple." },
			{ "What should I buy first?", "The purse. Tolls on the first day buy you a level at the first bell. After that, the extra flask. Nobody ever regrets a flask." } } },
	Smith = { name = "Hesk", title = "Salt Smith", look = "Smith", weapon = "Maul", pos = Vector3.new(-20.6, 0, 62.4), yaw = -150,
		greet = { "Mind the sparks.", "If it bends, bring it back. If it breaks, bring yourself back.", "I hammer all day. You would think the noise would wake somebody." },
		act = { { "Tell me about weapons", "arms" } },
		ask = {
			{ "Can I use any weapon?", "Any oath, any weapon. But each one asks for something. A maul wants strong arms, a bow wants quick hands, a staff wants a clever head. Before you pick one up, look for the words: suits you well." },
			{ "What do the colours mean?", "Better metal, harder hits. If it glows of its own accord it carries an element: fire keeps burning, frost slows, storm jumps to the next one, blood builds up and bursts." } } },
	Archivist = { name = "Ilvane", title = "Writer of Dreams", look = "Archivist", pos = Vector3.new(42.4, 0, -23.3), yaw = 120,
		greet = { "Quietly, please. No, wait. Loudly. Loudly would be better.", "I write down every dream you bring back. It helps the next one.", "Ink, candles and other people's nightmares. Welcome." },
		act = { { "Open the book of sovereigns", "foes" }, { "Read about relics", "relics" } },
		ask = {
			{ "What is a sovereign?", "The deepest sleeper in the dream. They hold the Great Bell shut, because if it rings, their dream is over. They are not wicked. They are scared of morning." },
			{ "What is the purple tree?", "It grows out of everyone who is asleep. The more who sleep, the taller it stands. Ours is the orange one. It grows the other way: a little more each time the Great Bell rings." },
			{ "What are the coloured lights on the island?", "Rites. Each is a short fight with a prize you can see beforehand. Never start one while the ring is closing." } } },
	Drill = { name = "Brannoc", title = "Drill Master", look = "Drill", weapon = "Spear", pos = Vector3.new(-13.6, 0, 70), yaw = -90,
		greet = { "Hit the straw until it feels sorry for you.", "The dummies do not hit back. Enjoy that.", "Weight on the back foot. No, the other back foot." },
		act = { { "Teach me to fight", "teach" } },
		ask = {
			{ "How do I dodge?", "Roll through the blow, not away from it. Go just as it lands and time slows for you. Your next few hits land harder." },
			{ "How do I parry?", "Watch the arm, not the blade. It winds up, it holds, then it gives one last hitch and the steel glints. Tap your guard on the glint. A small foe falls open at once, a captain after two, a sovereign after three. If the weapon burns red nothing can stop it, so roll." },
			{ "How do I break a boss?", "Hold a heavy blow until it glints, then let go. Do that a few times and its stance breaks. The next heavy is a critical. Also watch for a missed swing. It is open for a moment after." },
			{ "What about fallen friends?", "Strike them. I know how it sounds. The bell in your steel wakes them up." } } },
	Tailor = { name = "Sable", title = "Tailor", look = "Archivist", tint = rgb(120, 52, 92), pos = Vector3.new(73, 0, 11.4), yaw = 66,
		greet = { "Hold still. No, stiller than that.", "If you must walk into a nightmare, walk in looking wonderful.", "I made the blanket for the one out by the tree. Nobody should sleep cold." },
		act = { { "Show me the wardrobe", "tailor" }, if #D.Store > 0 then { "What is on sale?", "shop" } else nil },
		ask = { { "Will this make me stronger?", "Not one bit. It is cloth and light. If you want to last longer, talk to Tobb." } } },
	Warden = { name = "Ysolt", title = "Warden of Bounties", look = "Drill", tint = rgb(150, 44, 40), pos = Vector3.new(38.5, 0, 30.3), yaw = 60,
		greet = { "Three names on the board. There are always three.", "Work first, then marks, then talk.", "Back in one piece. That is worth something." },
		act = { { "Show me the board", "bounties" } },
		ask = { { "How do bounties work?", "The same three for everyone, new ones each day. Do them in any run and the marks are yours at once, even if you wake up early." }, { "Do friends help?", "Dream with friends and everyone brings home a little more. A nightmare hates company." } } },
	Cook = { name = "Pell", title = "Camp Cook", look = "Smith", tint = rgb(180, 120, 60), pos = Vector3.new(-74, 0, 108), yaw = -70,
		greet = { "Eat. You look like you slept badly.", "It is fish. It is always fish. Except when it is not.", "Nobody rings that bell on an empty stomach." },
		act = { { "What is in the pot?", "cook" } },
		ask = { { "Does food matter?", "One bowl lasts one dream. More blood in you, or better lungs, or a louder bell. Pick one." } } },
	Ferryman = { name = "Dunmore", title = "Ferryman", look = "Peddler", tint = rgb(50, 84, 110), pos = Vector3.new(-7, -46.6, 262), yaw = -20,
		greet = { "I used to row people home every evening. Now they are all home.", "I keep the boat ready. Someone will want it when they wake.", "Mind the third plank." },
		act = { { "Set out", "table" }, { "How has the dream changed?", "mood" } },
		ask = { { "Where do we wake up?", "On the old bridge, high over the island. Run, jump, and pick your spot on the way down. You cannot be hurt by falling in a dream. Trust me, I checked." }, { "Is the island always the same?", "Mostly. Some nights a corner of it changes into something else. Snow. Fire. Rot. Once, a city. Dreams do that." } } },
	Gravekeeper = { name = "Anneth", title = "Keeper of the Garden", look = "Keeper", tint = rgb(86, 96, 86), pos = Vector3.new(15, 0.3, -79), yaw = 160,
		greet = { "Mind the lanterns. Each one is lit for somebody who is still asleep out there.", "I read to the one in the bed, in the evenings. I think they listen.", "This is the garden. It is the only place that still smells like morning." },
		ask = { { "Who is in the bed?", "Rowan, who used to ring the Great Bell. We found them at the top of the tower, fast asleep, still holding the rope." }, { "Will they wake up?", "They stir a little each time the bell rings. Ring it a few times and we will see." }, { "Why does the tree glow?", "It likes the bell. Each time you ring it, the tree grows, and our small bell gets louder. That is why you come home a bit stronger. One part in a hundred each time, up to twelve." } } },
	Blade = { name = "Corrin", title = "Oath of the Blade", hero = "Blade", pos = Vector3.new(65, 0.9, 20.6), yaw = -24,
		greet = { "One clean cut. Everything else is decoration.", "Stand close. Closer. That is where they cannot reach you." } },
	Bastion = { name = "Hale", title = "Oath of the Bastion", hero = "Bastion", pos = Vector3.new(72, 0.9, -20.6), yaw = 169,
		greet = { "I do not move. It saves time.", "Get behind me, or be me. Those are the choices." } },
	Oracle = { name = "Sefa", title = "Oath of the Oracle", hero = "Oracle", pos = Vector3.new(72, 0.9, 20.6), yaw = 11,
		greet = { "I can hear them dreaming. Mostly it is about lunch.", "I can mend you, or I can burn what broke you. Ideally both." } },
	Ranger = { name = "Wick", title = "Oath of the Ranger", hero = "Ranger", pos = Vector3.new(65, 0.9, -20.6), yaw = -172,
		greet = { "You walk loudly.", "Far away is my favourite place to stand." } },
}
-- the garden under the great tree. These six are awake like you, and each remembers something about that last night
for id, f in {
	Nell = { name = "Nell", title = "The Baker", look = "Smith", tint = rgb(214, 160, 96), pos = Vector3.new(-22.3, 1.1, -96.8), yaw = 216,
		greet = { "Bread is on. It is for everyone, so take one.", "I baked forty loaves this morning. Then I remembered there are eleven of us.", "Eat something before you go. Heroes always forget to eat." },
		ask = { { "What do you remember of that night?", "Rowan the bell-ringer bought a roll from me every day before dawn. On the last morning, Rowan did not come." } } },
	Garrick = { name = "Garrick", title = "The Old Guard", look = "Drill", tint = rgb(110, 60, 56), pos = Vector3.new(-25.2, 1.1, -121.6), yaw = 204,
		greet = { "Nobody has told me I can stop guarding. So I have not.", "If you are tired, say so. I never did. Look where it got me.", "Quiet night. I do not trust quiet nights." },
		ask = { { "What do you remember of that night?", "Rowan walked past my post, very slow. I asked what was wrong. \"Just tired,\" Rowan said. I said, aren't we all. I should have asked again." } } },
	Wren = { name = "Wren", title = "The Messenger", look = "Peddler", tint = rgb(96, 150, 90), pos = Vector3.new(-6.5, 1.1, -138.2), yaw = 185,
		greet = { "Need something carried? Anything? There is nobody left to send letters to.", "I have run round this garden four hundred times. I counted.", "I still have a bag full of letters. I keep them dry." },
		ask = { { "What do you remember of that night?", "I had a letter for the bell tower. No one answered the door, so I left it on the step. I wish I had knocked twice." } } },
	Aldous = { name = "Aldous", title = "The Singer", look = "Archivist", tint = rgb(120, 80, 160), pos = Vector3.new(17.9, 1.1, -132.2), yaw = 165,
		greet = { "Come and sing with me some time. Badly is fine. Badly is better.", "I used to sing for three hundred people. Now I sing for one tree. The tree listens.", "Shh. No, go on. I only wanted to feel important." },
		ask = { { "What do you remember of that night?", "Rowan had a lovely voice, and stopped singing that winter. I noticed. I did not say anything. I thought someone else would." } } },
	Cuthbert = { name = "Cuthbert", title = "The Clockmaker", look = "Smith", tint = rgb(130, 130, 150), pos = Vector3.new(26.8, 1.1, -108.8), yaw = 148,
		greet = { "What time is it? Nobody knows. That is the trouble with all of this.", "Every clock I own stopped at the same minute. Dawn.", "I am building one that runs on hope. It is slow." },
		ask = { { "What do you remember of that night?", "Rowan rang that bell every single day for nineteen years. Never late. I set my clocks by it. I never once said thank you." } } },
	Edda = { name = "Edda", title = "The Storyteller", look = "Keeper", tint = rgb(170, 120, 130), pos = Vector3.new(12.7, 1.1, -88.2), yaw = 150,
		greet = { "The four in the vestry each have a story. Swear an oath to one of them and ask to hear it. They are better than mine.", "Sit. No? Later, then. I am not going anywhere.", "Every good story is about somebody who did not say something in time." },
		ask = { { "What do you remember of that night?", "You know who it was by now, do you not? The one in the bed under the tree. When that one wakes, do not ask \"why did you do it\". Ask \"are you all right\"." }, { "Tell me about the four", "Corrin lost a friend. Hale is waiting for a brother. Sefa has forgotten a song. Wick is running from somebody small. None of them will say it first. Ask." } } },
} do
	D.Folk[id] = f
end
-- the only bed in the hall. The bell-ringer opens their eyes once you have rung the Great Bell three times
D.Sleepers = {
	{ id = "Rowan", name = "Rowan", title = "The Bell-ringer", look = "Archivist", tint = rgb(236, 190, 110), bed = 7, need = 3,
		dream = { "The bell-ringer. There are dried tears on their face.", "Still asleep. But their hands have moved, as if holding a rope.", "Their eyes are moving. They heard it, that last time. One more might do it." },
		greet = { "You came. I did not think anyone would come.", "I ring it at dawn now. Then Nell brings bread, and we watch the sun come up. All of us." },
		ask = { { "Are you all right?", "I was so tired, and I did not tell anyone. I only wanted to sleep in, one time. But I was the one who wakes everybody. So there was nobody left to wake me." }, { "What happens now?", "Now we take turns. Garrick rings on Mondays. He is much too loud. It is wonderful. If you are ever that tired, tell somebody. Do not wait for a hero to climb a tower." } } },
}
-- the places in and round the hall, smallest first. at is relative to the hall; name shows as you walk in; sound is how it answers
D.Rooms = {
	{ id = "vestry", name = "The Vestry", at = Vector3.new(71, 0, 0), half = Vector3.new(13.5, 0, 24), sound = { reverb = "LivingRoom", HighGain = -5, LowGain = 1 } },
	{ id = "armoury", name = "The Armoury", at = Vector3.new(-71, 0, 0), half = Vector3.new(13.5, 0, 24), sound = { reverb = "StoneRoom", HighGain = 2, LowGain = -1 } },
	{ id = "altar", name = "The Small Bell", at = Vector3.new(0, 0, -47), r = 13, sound = { reverb = "Auditorium", HighGain = 1 } },
	{ id = "library", name = "The Archive", at = Vector3.new(40, 0, -23), r = 14, sound = { reverb = "StoneRoom", HighGain = -3 } },
	{ id = "board", name = "The Bounty Board", at = Vector3.new(43, 0, 25), r = 13, sound = { reverb = "Auditorium" } },
	{ id = "hearth", name = "The Hearth", at = Vector3.new(27, 0, 45), r = 13, sound = { reverb = "StoneRoom", LowGain = 1, HighGain = -2 } },
	{ id = "candles", name = "The Wall of Candles", at = Vector3.new(-46, 0, 27), r = 12, sound = { reverb = "Auditorium", HighGain = -2 } },
	{ id = "cart", name = "The Drifter's Cart", at = Vector3.new(-23, 0, 43), r = 12, sound = { reverb = "Auditorium" } },
	{ id = "bowl", name = "The Broken Side", at = Vector3.new(-31, 0, -31), r = 18, sound = { reverb = "Alley", HighGain = 1 } },
	{ id = "hall", at = Vector3.new(0, 0, 0), r = 58, top = 60, sound = { reverb = "Auditorium" } },
	{ id = "garden", name = "The Garden", at = Vector3.new(0, 0, -112), half = Vector3.new(60, 0, 46), sound = { reverb = "NoReverb" } },
	{ id = "yard", name = "The Yard", at = Vector3.new(0, 0, 112), half = Vector3.new(80, 0, 46), sound = { reverb = "NoReverb" } },
}
D.Rings = 12 -- the tree and the small bell keep growing for this many victories
-- things in the hall that open a panel of their own
D.Stations = {
	Bounties = { label = "The Bounty Board", info = "Three tasks a day, paid in marks", open = "bounties", pos = Vector3.new(44.4, 4, 25.6) },
	WaterTable = { label = "The Water Table", info = "How the dream has changed this time", open = "mood", pos = Vector3.new(-38.11, 4, -22.0) },
	Pot = { label = "The Cook's Pot", info = "One free meal before you sleep", open = "cook", pos = Vector3.new(-67, 3, 114) },
	Proving = { label = "The Proving Stone", info = "Step through to the test zone: try weapons, foes and movement", act = { "proving" }, pos = Vector3.new(58, 3, 84) },
	Leave = { label = "Return to the hall", info = "", act = { "leave" }, test = true, pos = Vector3.new(30, 3, 170) },
	Call = { label = "Call a foe", info = "Any enemy or boss in the game, as often as you like", open = "call", test = true, pos = Vector3.new(24, 3, 4) },
	Table = { label = "The Round Table", info = "Ring the small bell and fall asleep", open = "table", pos = Vector3.new(0, 3, 0) },
	Tree = { label = "The Golden Tree", info = "Stand under it with the others. The leaves take you to the island", act = { "gather" }, hub = true },
	Foes = { label = "The Open Books", info = "Everybody you have met in the dream, and how they fight", open = "foes", hub = true },
	Mirror = { label = "The Mirror", info = "Dye your colours", open = "satchel", pos = Vector3.new(75.4, 4, 0) },
	Altar = { label = "The Small Bell", info = "Hang three chimes on it. They go into the dream with you", open = "chimes", pos = Vector3.new(0, 5, -47) },
}
do -- one rack per weapon, in the armoury. The proving ground has a plate for each: see ZoneMap
	local ids = { "Bow", "Greatsword", "Maul", "Scimitar", "Spear", "Staff", "Sword", "Twins", "Halberd", "Moonblade", "Handbell" } -- the order they stand in, which the builder follows
	D.Racks = ids
	for i, id in ids do
		D.Stations["Rack" .. id] = { label = "Take up the " .. D.FamName[id]:lower(), info = D.Weapons[id].trait, act = { "try", id }, pos = Vector3.new(-73, 3, (i - 6) * 4.1) }
	end
end
-- one story for each oath, in four parts. Hear the start, do one thing in the dream, come back and hear the rest.
-- the last part is played, not told. A line is { who, words, a gesture for A, a gesture for B }; A is the one telling it
D.Tales = {
	Blade = { title = "Good Fight", prop = "DeadTree", B = { name = "Lio", look = "Drill", tint = rgb(206, 120, 70), scale = 0.92 }, chapters = {
		{ title = "The One Who Always Won", goal = { on = "perfect", need = 8, text = "Dodge at the very last moment, 8 times" }, pay = { marks = 150 },
			open = { { "A", "I had a friend called Lio. Every evening we fought with wooden swords, out in the yard." }, { "A", "I always won. Every single time." }, { "B", "One day I will beat you!", nil, "Cheer" }, { "A", "I laughed. I said, you will never beat me." }, { "A", "In the morning Lio was gone. Into the dream, to get stronger. That was the last thing I ever said." }, { "A", "Lio had one trick. Wait until the very last moment, then move. Learn it. Then we will talk." } },
			close = { { "A", "That is it. That is how Lio moved." }, { "A", "I used to call it cheating." }, { "A", "It was not cheating. It was better than anything I did. And I never said so." } } },
		{ title = "A Wooden Sword", goal = { on = "elites", need = 4, text = "Beat 4 captains" }, pay = { gift = { stat = "dodgeHeal", v = 0.04 }, name = "Lio's Trick", desc = "Every perfect dodge heals you a little" },
			open = { { "A", "The ferryman found this on the shore. Lio's practice sword." }, { "A", "There are notches all down one side. One for each time Lio lost to me. Two hundred and eleven." }, { "A", "And at the bottom, in very small letters: still fun." }, { "A", "Captains never forget a face. Beat them. One of them has seen Lio." } },
			close = { { "A", "One of them remembered. A small knight went by, years ago, asking everyone the same question." }, { "A", "\"Am I good yet?\"" }, { "A", "Take this. It is only a trick. But it was the best thing Lio owned." } } },
		{ title = "The Same Stance", goal = { on = "nights", need = 2, text = "Beat 2 night guardians" }, pay = { marks = 300 },
			open = { { "A", "Watch how the night guardians stand, just before they strike. Somebody taught them that. Somebody patient.", "Guard" }, { "A", "Go and look for me. I would only fight badly." } },
			close = { { "A", "I went out myself last night. I could not help it." }, { "A", "There was a knight at the edge of the light. Sword held too high. The way I always told Lio not to." }, { "A", "It saw me. It bowed." }, { "B", "...", nil, "Guard" }, { "A", "It wants the next fight." } } },
		{ title = "Two Hundred and Twelve", goal = { on = "play", need = 1, text = "Fight Lio one more time" }, pay = { marks = 400, dye = "evening", gift = { stat = "dodgeSkill", v = 1 }, name = "Good Fight", desc = "Perfect dodges bring your skill back sooner" },
			open = { { "A", "It is our yard. The same evening. Even the light is the same." }, { "B", "There you are. Same rules as always?", nil, "Sword1" }, { "A", "Same rules. But this time I know what I want to say after." } },
			close = { { "B", "You won. Again.", nil, "Rest" }, { "A", "Listen to me, Lio. That was the best fight of my life. All two hundred and twelve were." }, { "A", "I never minded you losing. I was scared that you would win, and then stop coming." }, { "B", "...You could have just said good fight.", nil, "Interact" }, { "A", "Good fight." }, { "B", "One more?", nil, "Cheer" }, { "A", "One more. Every evening. For as long as you like." } } },
	} },
	Bastion = { title = "The East Gate", prop = "Arch", B = { name = "Orrin", look = "Drill", tint = rgb(90, 110, 140), scale = 1.1 }, chapters = {
		{ title = "Hold the Gate", goal = { on = "block", need = 20, text = "Block 20 blows" }, pay = { marks = 150 },
			open = { { "A", "When the tide came, my brother gave me a job." }, { "B", "Stand at the east gate. Do not move until I come back.", nil, "Interact" }, { "A", "So I stood. People ran past me. Then nobody ran past me." }, { "A", "It has been nine years. I am very good at standing.", "Guard" }, { "A", "Show me that you can do it too. Feet flat. Shield up." } },
			close = { { "A", "Good. You did not step back once. Orrin would have liked you." }, { "A", "Nobody tells you this about standing still. After a while you start to hope that something hits you." } } },
		{ title = "What He Carried", goal = { on = "break", need = 6, text = "Break the stance of 6 big foes" }, pay = { gift = { stat = "poise", v = 0.15 }, name = "Gatekeeper's Arm", desc = "Your blows break stances 15% faster" },
			open = { { "A", "I asked a captain about him once. It laughed. It said everyone who goes in puts something down at the door." }, { "A", "Bring them to their knees. See what falls out of their pockets." } },
			close = { { "A", "This was round its neck. It is his half of the gate key." }, { "A", "He did not drop it. He used it. He locked something, from the inside." }, { "A", "Why would you lock a gate with your own brother standing in front of it?" } } },
		{ title = "Still Standing", goal = { on = "steady", need = 1, text = "Beat a night guardian without falling once" }, pay = { marks = 300 },
			open = { { "A", "I dreamed about the gate. He was on the other side, holding it shut. I could hear how tired he was." }, { "A", "One whole night, on your feet. I want to know if it can be done." } },
			close = { { "A", "You stayed up all night. So did he. So did I." }, { "A", "I always thought I was guarding the town from what was behind me." }, { "A", "Come and stand with me one more time. I think I am ready to turn round." } } },
		{ title = "The Other Side", goal = { on = "play", need = 1, text = "Hold the gate" }, pay = { marks = 400, dye = "eastgate", gift = { stat = "hp", v = 0.08 }, name = "Relieved", desc = "8% more health" },
			open = { { "A", "This is the gate. And this is the hour I never saw, because I was told not to look round." }, { "A", "Whatever comes, it does not get past us.", "Guard" } },
			close = { { "B", "You stayed." }, { "A", "You told me to." }, { "B", "I told you to stand there because it was the safest place in town. I was holding the other side.", nil, "Interact" }, { "B", "I never meant nine years, Hale. I only meant until you were safe." }, { "A", "...Can I sit down now?" }, { "B", "Yes. Sit down. I will take this watch.", "Rest" } } },
	} },
	Oracle = { title = "The Last Verse", prop = "Bell", B = { name = "Mother", look = "Keeper", tint = rgb(120, 170, 180), scale = 1 }, chapters = {
		{ title = "Three Verses", goal = if D.NewKit.Oracle then { on = "skill", need = 20, text = "Take traces or sing verses 20 times" } else { on = "skill", need = 10, text = "Use Mending Tide 10 times" }, pay = { marks = 150 },
			open = { { "A", "I hear all of them. Every dreamer, all at once. It is like living inside a choir." }, { "A", "There is one song I listen for. My mother sang it when the wind was bad." }, { "B", "Hush now, little fish. Listen.", nil, "Rest" }, { "A", "Three verses. I know them all. But there were four." }, { "A", "I fell asleep before the fourth. Every single time." }, { "A", "When somebody is mended, they go quiet for a moment. Make me some quiet." } },
			close = { { "A", "There. In between. Did you hear it?" }, { "A", "She was humming. She always hummed before she sang. She is still out there." } } },
		{ title = "The Stones Sing", goal = { on = "rites", need = 3, text = "Finish 3 rites on the island" }, pay = { gift = { stat = "mana", v = 0.3 }, name = "Her Breath", desc = "You earn 30% more mana" },
			open = { { "A", "The coloured lights on the island. The rites. Listen closely next time." }, { "A", "Under the words there is a tune. I know that tune." } },
			close = { { "A", "That was the second verse. She taught it to a stone, so that it would not be lost." }, { "A", "She sang to everybody, you know. I was so jealous. I thought it was only for me." }, { "A", "Breathe in before you begin. That is how she did it." } } },
		{ title = "The Silence", goal = { on = "art", need = 20, text = "Use weapon arts 20 times" }, pay = { marks = 300 },
			open = { { "A", "The closer I get, the less I hear. As if the whole dream is holding its breath." }, { "A", "Make some noise for me. Something bright. I do not like it this quiet." } },
			close = { { "A", "I heard her tonight. Not the words. Only the breath, just before the last verse." }, { "A", "Then nothing." }, { "A", "Come with me. I do not want to hear it alone." } } },
		{ title = "The Fourth Verse", goal = { on = "play", need = 1, text = "Play the song to the end" }, pay = { marks = 400, dye = "verse", gift = { stat = "ult", v = 0.25 }, name = "Your Own Verse", desc = "Your ultimate fills 25% faster" },
			open = { { "A", "Four bells. One for each verse. They play, and we play it back." }, { "A", "And then the last one. The one I never heard." } },
			close = { { "A", "It stopped. The fourth bell did not play anything. It just waited for me." }, { "B", "You always thought you fell asleep, little fish. You did not. I stopped there. Every night.", nil, "Interact" }, { "A", "Why?" }, { "B", "Because the fourth verse is yours. I wanted to hear what you would do with it." }, { "A", "It was not a very good verse." }, { "B", "It was the best one.", nil, "Cheer" } } },
	} },
	Ranger = { title = "The Fish Lantern", prop = "PineA", B = { name = "Pip", look = "Peddler", tint = rgb(246, 160, 80), scale = 0.72 }, chapters = {
		{ title = "Good at Leaving", goal = { on = "far", need = 30, text = "Hit foes from far away, 30 times" }, pay = { marks = 150 },
			open = { { "A", "I am the fastest person you will ever meet. I have had a lot of practice." }, { "A", "The night the tide came, I ran. My little sister Pip could not keep up." }, { "B", "Wick! Wait!", nil, "Interact" }, { "A", "I said, I will come back for you." }, { "A", "I have been running ever since. Mostly in the wrong direction." }, { "A", "Come on. Shoot something. From as far away as you can." } },
			close = { { "A", "Good eyes." }, { "A", "From far away everything looks small. Even the things you did." } } },
		{ title = "Lights Left On", goal = { on = "places", need = 5, text = "Clear 5 camps or landmarks" }, pay = { gift = { stat = "staRegen", v = 0.25 }, name = "Second Wind", desc = "Stamina comes back 25% faster" },
			open = { { "A", "Pip had a lantern. A silly one, shaped like a fish." }, { "A", "Go and clear some places out there. Look at the doors when you do. Then tell me what you saw." } },
			close = { { "A", "A little painted fish, on every door. And a candle, still warm." }, { "A", "She was not lost. She was leaving lights on." }, { "A", "So that somebody could find the way." } } },
		{ title = "Do Not Wait Up", goal = { on = "nights", need = 2, text = "Beat 2 night guardians" }, pay = { marks = 300 },
			open = { { "A", "There is a small light that follows us at night. When I look at it, it goes away." }, { "A", "Keep the guardians busy. I want a closer look." } },
			close = { { "A", "I called her name. The light stopped." }, { "A", "Then it ran." }, { "A", "I suppose she learned that from me." } } },
		{ title = "The Fish Lantern", goal = { on = "play", need = 1, text = "Catch the light" }, pay = { marks = 400, dye = "lantern", gift = { stat = "finish", v = 0.2 }, name = "Walk With Me", desc = "20% more damage to foes that are nearly beaten" },
			open = { { "A", "There she is. I am the fastest person you will ever meet." }, { "A", "I can catch her." } },
			close = { { "B", "You stopped." }, { "A", "You kept running away from me." }, { "B", "I was running after YOU! You kept turning round!", nil, "Cheer" }, { "A", "I am sorry I left you, Pip." }, { "B", "I know. I left the lights on, silly." }, { "A", "...Will you walk with me? Slowly?" }, { "B", "Slowly is my best speed.", nil, "Cheer" } } },
	} },
}
-- where somebody is in a story: which part, whether it has begun, and how far along
function D.taleAt(step)
	return math.min(4, step // 2 + 1), step % 2 == 1, step >= 8
end
D.Enemies.Lio = { name = "Lio, One Last Evening", outfit = "Knight", weapon = "Sword", stance = "sword", elite = true, story = true, color = rgb(255, 190, 120), hp = 7600, dmg = 74, speed = 18, poise = 200, tolls = 0, scale = 1.12, tone = rgb(206, 120, 70), glow = nil, attacks = {
	{ clip = "Sword1", next = "Sword2", then_ = "Sword3", kind = "melee", range = 11, reach = 12, arc = 130, hold = 0.3, cd = 1.5, w = 4, heavyEnd = true },
	{ clip = "SwordH", kind = "melee", range = 12, reach = 13, arc = 140, hold = 0.65, cd = 2.2, dmg = 1.3, heavy = true, w = 2 },
	{ clip = "DashSlash", kind = "dash", range = 60, min = 14, reach = 12, arc = 160, hold = 0.45, cd = 3.2, dmg = 1.15, w = 3, unblock = true },
	{ clip = "SwordH", kind = "wave", range = 70, min = 12, hold = 0.4, cd = 5, dmg = 0.85, w = 2, count = 1 } } }

-- told once, to somebody who has never been here
D.Intro = {
	"Every morning, the Great Bell woke the world.",
	"One day it did not ring. Everyone stayed asleep.",
	"Their dreams grew and grew, until the dreams became monsters. People call it the Belltide.",
	"But you woke up.",
	"Go into the dream. Survive two nights. On the third day, beat the one who guards the Great Bell, and ring it.",
}
-- the training: each step waits for the player to really do it. `on` is what the server must see, `keys` are the buttons shown (keyboard, gamepad, touch)
D.Lessons = {
	{ title = "Strike", say = "Walk up to the straw man and hit it. Keep going and the blows become a combo", keys = { "Left click", "R1", "Strike" }, on = "hit", need = 4, foe = "Dummy" },
	{ title = "Charged heavy", say = "Hold the heavy attack, wait for the glint, then let go. This is how you break a big foe's stance", keys = { "Hold right click", "Hold R2", "Hold Heavy" }, on = "charge", need = 1, foe = "Dummy" },
	{ title = "Dodge", say = "Watch it draw back. When it hitches and the weapon glints, roll", keys = { "Q", "B", "Dodge" }, on = "dodge", need = 2, foe = "Husk" },
	{ title = "Guard", say = "Face the foe and hold your guard up. Blocking costs stamina, the green bar", keys = { "Hold F", "Hold L1", "Hold Guard" }, on = "block", need = 2, foe = "Husk" },
	{ title = "Parry", say = "Lower your guard. Tap it the moment the weapon glints. The foe falls open: hit it hard", keys = { "F", "L1", "Guard" }, on = "parry", need = 1, foe = "Husk" },
	{ title = "Heal", say = "You are hurt. Drink from your flask. Wayside bells on the island fill it up again", keys = { "R", "X", "Flask" }, on = "flask", need = 1, hurt = 0.35 },
	{ title = "Weapon art", say = "The blue bar is mana. Spend it on your weapon's special attack. Hitting things earns it back", keys = { "X", "L1 + R2", "Art" }, on = "art", need = 1, foe = "Dummy", full = true },
	{ title = "Your own powers", say = "Your skill comes back by itself. Your ultimate fills up as you fight. Use both", keys = { "C, then V", "L2, then D-pad up", "Skill, then Ult" }, on = "power", need = 2, foe = "Dummy", full = true },
	{ title = "Put it together", say = "Beat this knight. If its weapon burns red, you cannot block it, so roll", keys = { "T to lock on", "R3 to lock on", "Lock" }, on = "kill", need = 1, foe = "Knight" },
}
-- choices a player can make about how the game shows and sounds. 0 is always how it ships
D.Options = {
	{ id = "oMark", name = "Attack markers", desc = "Extra help: a closing ring and marks on the ground for every blow", values = { "Off", "On" } },
	{ id = "oCue", name = "Attack sounds", desc = "The note just before a blow lands", values = { "Normal", "Louder", "Quiet", "Off" } },
	{ id = "oFx", name = "Other sounds", desc = "Weapons, steps, monsters and magic", values = { "100%", "60%", "30%", "Off" } },
	{ id = "oMusic", name = "Music", desc = "", values = { "100%", "50%", "Off" } },
	{ id = "oShake", name = "Screen shake", desc = "How much heavy blows move the camera", values = { "Full", "Half", "Off" } },
	{ id = "oSway", name = "Camera sway", desc = "The view leans ahead of a run and settles when it ends", values = { "On", "Off" } },
	{ id = "oLook", name = "Picture", desc = "Automatic puts small details away if your device slows down", values = { "Automatic", "Best", "Lighter", "Lightest" } },
	{ id = "oGoal", name = "Goal line", desc = "What to do next, at the top of the screen", values = { "On", "Off" } },
}
-- what each guardian cannot stand, as in Nightreign: the blade that carries it hurts more and works faster. Numbers are our guess
D.Weak = { VesperKnight = "Storm", Bellringer = "Frost", PalePrior = "Blood", GaleWidow = "Frost", Leviathan = "Storm", ThornRegent = "Ember" }
D.WeakHit, D.WeakFill = 1.25, 2
-- falling: every fall adds a bar that friends have to strike away, three at most. A bar fades after a while, a wayside bell clears them
D.Falls = { most = 3, fade = 90 }
D.Codex = {
	Mourner = "They walked to the first graves to weep for a night, and the night never ended. What they held has grown through them. The arms take everything at a distance and nothing at the foot of the stone: step in close, and step out again when they open.",
	Waystone = "The road was marked with stones so that nobody would lose the way home. When nobody came, the stones went to look. The face is only rock. The light they kept for travellers leaks out behind, and that is where they break.",
	Warden = "Each king of this land was buried with one guard, standing. The kings are dust. Nobody told the guards. A blow on the shield is a blow he will answer: break it with heavy ones, step behind him, or strike while his own arm is out.",
	Bellhound = "They were bred to answer the evening bell and bring the lost home. The bell has cracked, and they still go out at dusk. They circle before they come. Keep the pack in front of you, step aside when one folds low, and strike while it finds its feet.",
	Tocsin = "The first of them, and the mother of most. She calls, and they come. Put the young ones down before you turn to her, and never stand still when her shoulders drop.",
	VesperKnight = "Night guardian. Fights on foot and never stops walking towards you. The great overhead takes its time: wait for the shoulder to drop, then roll. Wounded, it calls down violet blades around itself.",
	Bellringer = "Night guardian. Its anchor chain hauls you across the field, so roll sideways, never backwards. Each toll sends a ring along the ground. Jump late or roll through.",
	PalePrior = "Night guardian. Keeps his distance and fills the air. Break the line of sight, close in during the long prayer, and strike his stance while he chants.",
	GaleWidow = "Night guardian. She vanishes into the wind and reappears behind you. Count one, then roll. Do not chase the cyclones, they come back.",
	Leviathan = "Sovereign. Slow, vast and patient. Comets fall where you stand, so keep moving. When it roars and the water rises, find the dry ground at once.",
	ThornRegent = "Sovereign. The fastest of them all. Every third cut is the hard one. Briars burst in a ring in the second half, and the safe place is right beside the Regent.",
}

return D
