-- What a run is made of: every weapon with its own moves, art and gift; the small marks cut into weapons; relics by rank; things to throw and drink.
-- Called once by Data, which hands itself over to be filled in.
local rgb = Color3.fromRGB
local v3 = Vector3.new

return function(D)
	D.Ranks = { { name = "Faint", k = 1 }, { name = "Clear", k = 1.35 }, { name = "Ringing", k = 1.75 } } -- how strongly a relic rings
	D.RankColor = { rgb(112, 172, 255), rgb(196, 122, 255), rgb(255, 188, 74) }

	----------------------------------------------------------------- arts: what mana buys. cost, clip and pace; the server holds what each one does
	local function art(id, name, cost, clip, rate, busy, desc)
		D.Arts[id] = { id = id, name = name, cost = cost, clip = clip, rate = rate, busy = busy, desc = desc }
	end
	D.Arts = {}
	for fam, w in D.Weapons do
		w.fam, w.art.id, w.name = fam, fam, w.names[1]
		D.Arts[fam] = w.art
	end
	art("Needle", "Threaded Needle", 20, "Spear1", 1.25, 0.95, "Seven thrusts in a breath, all on one spot")
	art("Wall", "Sea Wall", 24, "Bulwark", 1.1, 0.7, "Throw foes back and halve all harm for 5 seconds")
	art("Step", "Vesper Step", 22, "SwordH", 1.5, 0.62, "Step through a foe and cut it from behind. Nothing can touch you on the way")
	art("Undertow", "Undertow", 26, "Great3", 1.2, 0.85, "Drag every foe near you to your feet, then strike them all")
	art("Petals", "Petal Storm", 28, "SwordH", 1.1, 0.95, "Ten cuts all around you while you keep moving")
	art("Bloom", "Frost Bloom", 28, "Plant", 1.5, 0.9, "Ice bursts out of the ground. Chills everything near you")
	art("Whirl", "Whale Turn", 30, "Whirl", 1, 1.25, "Three full turns with the whole weapon. Cannot be interrupted")
	art("Grave", "Grave Toll", 28, "Plant", 1.4, 0.9, "Foes near you are marked: they move slowly and take 25% more for 7 seconds")
	art("Thunder", "Thunder Call", 28, "CastBig", 1.7, 0.85, "Lightning on your target, then on up to four more")
	art("Cry", "Doom Cry", 26, "Roar", 2, 0.85, "You and friends near you hit 25% harder for 12 seconds")
	art("Anchor", "Cast Off", 22, "BowUp", 1.35, 0.8, "Throw a harpoon through everything ahead. Small foes are hauled back to you")
	art("Peal", "Mending Peal", 30, "Peal", 1, 0.95, "One clear note. Heals you and friends near you, and strikes foes close by")
	art("Orb", "Drowning Light", 32, "CastBig", 1.6, 0.9, "A slow light that burns all it passes through")
	art("Volley", "Splinter Volley", 22, "Bow1", 1, 0.62, "Seven arrows at arm's length. Leaps you backwards")
	art("Thousand", "Both At Once", 26, "Twin4", 1, 1.0, "Eight cuts, left and right. Each one that lands gives a little health back")
	art("Reap", "Reaping", 26, "Hal2", 0.9, 0.95, "One huge sweep that opens bleeding wounds")
	art("Draw", "Quiet Draw", 24, "MoonH", 1.25, 0.8, "Cross the field in one step. Stronger the longer you have not been hit")
	art("Rain", "Rain Of Edges", 28, "Moon2", 1, 0.8, "Three blades of wind fly out, one after another")
	art("Hour", "The Small Hour", 38, "Peal", 0.9, 1.05, "Everything around you slows almost to a stop for 4 seconds")

	----------------------------------------------------------------- new families
	D.Weapons.Twins = { scale = { dex = 0.7, arc = 0.35 }, trait = "Two blades. Hits in a row build frenzy", roll = "TwinRoll", run = "RunCut", twin = true,
		kind = "melee", stance = "twin", len = 4, dmg = 21, poise = 7, sta = 8, range = 8, arc = 140, rate = 1.2, light = { "Twin1", "Twin2", "Twin1", "Twin3" }, heavy = "Twin4" }
	D.Weapons.Halberd = { scale = { str = 0.6, dex = 0.45 }, trait = "Wide sweeps keep a crowd away", roll = "RollSpear", run = "RunSpear",
		kind = "melee", stance = "spear", len = 8.6, dmg = 48, poise = 24, sta = 18, range = 13.5, arc = 170, rate = 1, light = { "Hal1", "Hal2", "Spear1" }, heavy = "Whirl" }
	D.Weapons.Moonblade = { scale = { dex = 0.85, str = 0.15 }, trait = "Perfect dodges leave your next heavy fully charged", roll = "Moon2", run = "RunCut",
		kind = "melee", stance = "moon", len = 5.8, dmg = 33, poise = 11, sta = 13, range = 10.5, arc = 110, rate = 1.08, light = { "Moon1", "Moon2", "Moon3" }, heavy = "MoonH" }
	D.Weapons.Handbell = { scale = { fai = 0.75, int = 0.2 }, trait = "Every blow heals friends near you a little", roll = "Bell2", run = "Bell1",
		kind = "melee", stance = "sword", len = 3, dmg = 29, poise = 18, sta = 11, range = 14, arc = 100, rate = 1.05, light = { "Bell1", "Bell2", "Bell1", "Peal" }, heavy = "Peal" }
	D.Families = { "Sword", "Scimitar", "Greatsword", "Maul", "Spear", "Staff", "Bow", "Twins", "Halberd", "Moonblade", "Handbell" }
	D.FamName = { Sword = "Sword", Scimitar = "Scimitar", Greatsword = "Greatsword", Maul = "Maul", Spear = "Spear", Staff = "Staff", Bow = "Bow", Twins = "Twin blades", Halberd = "Halberd", Moonblade = "Moonblade", Handbell = "Handbell" }

	----------------------------------------------------------------- every weapon there is
	-- own: a gift that works while it is in your hand { stat, amount, words }. rare: the least fine it is ever found
	D.Arms = {}
	local function finish(id, w)
		w.id = id
		w.names = { w.name, w.name, w.name, w.name }
		w.rare = w.rare or 1
		table.insert(D.Arms, id)
	end
	local function set(id, name, a, own, look)
		local w = D.Weapons[id]
		w.name, w.art, w.own, w.look = name, D.Arts[a], own, look
	end
	set("Twins", "Gull and Tern", "Thousand", { "flow", 0.02, "Hits in a row add up to 12% damage" }, { base = "Scimitar", k = v3(0.8, 0.72, 0.8), c = { steel = rgb(206, 214, 222), wrap = rgb(60, 96, 120), glow = rgb(150, 230, 255) } })
	set("Halberd", "Gatekeeper's Halberd", "Whirl", { "counter", 0.25, "Heavy blows out of a guard hit 25% harder" }, { base = "Spear", c = { steel = rgb(150, 160, 176), pole = rgb(66, 48, 40) }, add = { { "Cleaver", "rust", CFrame.new(0.75, 4.1, 0), v3(1.15, 0.8, 1), rgb(150, 160, 176) }, { "Cleaver", "edge", CFrame.new(1.35, 4.2, 0), v3(1.1, 0.95, 1), rgb(226, 232, 240) } } })
	set("Moonblade", "Evening Blade", "Draw", { "after", 0.2, "20% more damage for 3 seconds after a perfect dodge" }, { base = "Sword", k = v3(0.55, 1.18, 0.8), c = { steel = rgb(190, 198, 220), edge = rgb(248, 250, 255), brass = rgb(58, 54, 76), wrap = rgb(72, 40, 90), glow = rgb(190, 170, 255) } })
	set("Handbell", "Chapel Handbell", "Peal", { "ult", 0.15, "Your ultimate charges 15% faster" }, { base = "Crook", only = {}, add = { { "Crook", "bell", CFrame.new(0, 1.7, 0), v3(2.6, 2.6, 2.6), rgb(206, 164, 88) }, { "Maul", "wood", CFrame.new(0, 0.3, 0), v3(0.8, 0.5, 0.8), rgb(84, 54, 38) } }, tip = 2.6 })
	set("Sword", "Tidewatch Longsword", "Sword", { "poise", 0.1, "Breaks stances 10% faster" })
	set("Scimitar", "Briar Falchion", "Scimitar", { "wound", 0.2, "Heavy blows draw blood, and bleeding bursts for 20% more" })
	set("Greatsword", "Wreckhewer", "Greatsword", { "charge", 0.12, "Charged blows hit 12% harder" })
	set("Maul", "Bellringer's Maul", "Maul", { "poise", 0.15, "Breaks stances 15% faster" })
	set("Spear", "Wrecker's Trident", "Spear", { "roll", 0.2, "Attacks out of a roll hit 20% harder" })
	set("Staff", "Driftwood Staff", "Staff", { "mana", 0.2, "You earn 20% more mana" })
	set("Bow", "Yew Longbow", "Bow", { "full", 0.1, "10% more damage while your health is full" })
	for _, id in D.Families do
		D.Weapons[id].fam = id
		finish(id, D.Weapons[id])
	end
	local function arm(id, fam, name, o)
		local w = table.clone(D.Weapons[fam])
		for k, x in o do
			w[k] = x
		end
		w.look = o.look or { base = fam }
		if not o.look.base then
			w.look.base = if D.Weapons[fam].look then nil else fam
		end
		w.fam, w.name, w.art, w.rare = fam, name, (if o.art then D.Arts[o.art] else D.Weapons[fam].art), o.rare
		D.Weapons[id] = w
		finish(id, w)
	end
	local steel, dark, gold, bone = rgb(190, 200, 214), rgb(44, 42, 56), rgb(232, 190, 104), rgb(232, 222, 198)
	-- swords
	arm("Chorister", "Sword", "Chorister's Edge", { trait = "Thin and quick. Lives on the point", dmg = 27, poise = 8, sta = 10, range = 11, arc = 55, rate = 1.28, scale = { dex = 0.8, str = 0.15 }, light = { "Spear1", "Spear1", "Sword1", "Moon3" }, heavy = "DashSlash", roll = "RollSpear", run = "RunSpear",
		art = "Needle", own = { "crit", 0.25, "Criticals hit 25% harder" }, look = { k = v3(0.45, 1.15, 0.7), c = { steel = bone, edge = rgb(255, 250, 236), wrap = rgb(110, 40, 48), glow = rgb(255, 210, 130) } } })
	arm("Saltforged", "Sword", "Saltforged Blade", { trait = "Heavy for a sword. Comes down hard", dmg = 43, poise = 21, sta = 17, arc = 125, rate = 0.9, scale = { str = 0.8, dex = 0.2 }, light = { "Sword3", "Sword2", "Great1" },
		art = "Wall", own = { "res", 0.06, "You take 6% less damage" }, look = { k = v3(1.45, 1.08, 1.4), c = { steel = rgb(120, 132, 140), edge = rgb(222, 232, 230), brass = rgb(92, 104, 108), glow = rgb(170, 240, 226) } } })
	arm("Vesper", "Sword", "Vesper's Remorse", { trait = "Every fourth cut comes from both sides", dmg = 33, rate = 1.12, light = { "Sword1", "Sword2", "Moon2", "SwordH" }, rare = 3,
		art = "Step", own = { "after", 0.35, "35% more damage for 3 seconds after a perfect dodge" }, look = { k = v3(1, 1.12, 1), c = { steel = rgb(92, 74, 138), edge = rgb(222, 206, 255), brass = dark, wrap = dark, glow = rgb(186, 110, 255) } } })
	-- scimitars
	arm("Rosehook", "Scimitar", "Rosehook", { trait = "A hook on the end. Pulls small foes in", dmg = 29, rate = 1.18, light = { "Sword2", "Sword1", "Hal1" }, scale = { dex = 0.45, arc = 0.6 },
		art = "Undertow", own = { "roll", 0.25, "Attacks out of a roll hit 25% harder" }, look = { k = v3(1.3, 1, 1), c = { steel = rgb(140, 40, 62), edge = rgb(255, 200, 206), glow = rgb(255, 120, 160) } } })
	arm("Thornbite", "Scimitar", "Thornbite", { trait = "Small, fast and never clean", dmg = 23, poise = 6, sta = 8, rate = 1.5, light = { "Sword1", "Sword2", "Sword1", "Sword2", "Moon2" }, el = "Blood",
		own = { "elem", 0.25, "Blood, frost, fire and storm build up 25% faster" }, look = { k = v3(0.75, 0.78, 0.9), c = { steel = rgb(74, 96, 60), edge = rgb(206, 226, 150), glow = rgb(170, 255, 90) } } })
	arm("Kiss", "Scimitar", "Regent's Kiss", { trait = "The longer you dance, the deeper it cuts", dmg = 28, rate = 1.32, light = { "Sword1", "Sword2", "Moon1", "Sword2", "SwordH" }, el = "Blood", rare = 3,
		art = "Petals", own = { "flow", 0.04, "Hits in a row add up to 24% damage" }, look = { k = v3(1.05, 1.15, 1), c = { steel = rgb(196, 38, 70), edge = rgb(255, 214, 220), brass = gold, glow = rgb(255, 70, 110) } } })
	-- greatswords
	arm("Abyssal", "Greatsword", "Abyssal Greatsword", { trait = "Cold enough to slow what it touches", dmg = 58, scale = { str = 0.7, arc = 0.4 }, el = "Frost",
		art = "Bloom", own = { "chill", 0.12, "12% more damage to chilled foes" }, look = { c = { steel = rgb(74, 126, 170), edge = rgb(206, 240, 255), silver = rgb(120, 160, 186), glow = rgb(120, 220, 255) } } })
	arm("Pillar", "Greatsword", "Pillar of the Deep", { trait = "The slowest blade there is. One hit is plenty", dmg = 82, poise = 50, sta = 29, rate = 0.82, range = 13, light = { "Great3", "Great1" }, scale = { str = 1.05 },
		own = { "charge", 0.25, "Charged blows hit 25% harder" }, look = { k = v3(1.4, 1.12, 1.6), c = { steel = rgb(70, 74, 82), edge = rgb(150, 156, 160), silver = rgb(96, 100, 108), iron = dark, glow = rgb(90, 200, 190) } } })
	arm("Spine", "Greatsword", "Leviathan's Spine", { trait = "Cut from something that is still growing", dmg = 66, rate = 1.04, light = { "Great2", "Great1", "Whirl" }, rare = 3,
		art = "Whirl", own = { "slayer", 0.12, "12% more damage to captains and guardians" }, look = { k = v3(1.15, 1.1, 1.1), c = { steel = bone, edge = rgb(255, 250, 232), silver = rgb(196, 184, 156), wrap = rgb(40, 74, 92), glow = rgb(120, 214, 255) } } })
	-- mauls
	arm("Tollbreaker", "Maul", "Tollbreaker", { trait = "Slow. Rings when it lands", dmg = 74, poise = 52, sta = 27, rate = 0.86, light = { "Great3", "Great2" },
		art = "Grave", own = { "exec", 0.25, "25% more damage to foes with a broken stance" }, look = { base = "BellMaul", k = v3(0.8, 0.86, 0.8) } })
	arm("Clapper", "Maul", "Widow's Clapper", { trait = "Light for a maul. Made to be swung from the air", dmg = 54, poise = 32, sta = 18, rate = 1.14, el = "Storm", scale = { str = 0.75, fai = 0.35 },
		art = "Thunder", own = { "jump", 0.3, "Attacks from the air hit 30% harder" }, look = { k = v3(0.72, 1.05, 0.72), c = { stone = rgb(66, 70, 96), stonel = rgb(150, 156, 190), glow = rgb(255, 236, 110) } } })
	arm("Doomsong", "Maul", "Doomsong", { trait = "Hums louder the closer you are to falling", dmg = 70, poise = 46, rate = 0.96, light = { "Great1", "Great2", "Whirl" }, el = "Ember", rare = 3,
		art = "Cry", own = { "last", 0.35, "35% more damage while below 40% health" }, look = { k = v3(1.12, 1.04, 1.12), c = { stone = rgb(52, 34, 34), stonel = rgb(110, 58, 44), brass = rgb(200, 96, 50), glow = rgb(255, 106, 40) } } })
	-- spears
	arm("Harpooner", "Spear", "Harpooner's Oath", { trait = "Made to be thrown, and to come back", dmg = 40, rate = 1, light = { "Spear1", "Hal1", "Spear1" }, scale = { str = 0.5, dex = 0.5 },
		art = "Anchor", own = { "counter", 0.3, "Heavy blows out of a guard hit 30% harder" }, look = { base = "Harpoon", k = v3(1.2, 1.12, 1.3) } })
	arm("CoralPike", "Spear", "Coral Pike", { trait = "All point. Never stops poking", dmg = 28, poise = 9, sta = 10, rate = 1.36, arc = 48, light = { "Spear1", "Spear1", "Spear1", "Moon3" },
		art = "Needle", own = { "leech", 0.012, "Heals 1% of the damage you deal" }, look = { k = v3(0.6, 1.06, 0.8), c = { steel = rgb(246, 130, 110), edge = rgb(255, 222, 206), pole = rgb(120, 60, 66), glow = rgb(255, 150, 130) } } })
	arm("KingsTide", "Spear", "King's Tide", { trait = "A king's spear. It remembers storms", dmg = 42, rate = 1.06, range = 14.5, light = { "Spear1", "Hal2", "Spear1", "Whirl" }, el = "Storm", rare = 3,
		art = "Thunder", own = { "slayer", 0.12, "12% more damage to captains and guardians" }, look = { k = v3(1.15, 1.1, 1), c = { steel = rgb(70, 104, 170), edge = rgb(222, 236, 255), brass = gold, glow = rgb(255, 240, 130) } } })
	-- staves
	arm("Chimecaller", "Staff", "Chimecaller", { trait = "Quick little stars", dmg = 25, sta = 3, rate = 1.42, poise = 6, scale = { fai = 0.85, int = 0.15 },
		art = "Peal", own = { "ult", 0.2, "Your ultimate charges 20% faster" }, look = { base = "Crook", c = { wood = rgb(120, 92, 62), bell = gold, cloth = rgb(180, 60, 70) } } })
	arm("Lantern", "Staff", "Lantern of the Deep", { trait = "Slow, hot and very bright", dmg = 41, sta = 5, rate = 0.94, poise = 12, el = "Ember", scale = { int = 0.75, fai = 0.3 },
		art = "Orb", own = { "art", 0.2, "Weapon arts hit 20% harder" }, look = { c = { bone = rgb(80, 46, 40), brass = rgb(206, 120, 58), pole = dark, glow = rgb(255, 150, 70) } } })
	arm("Lament", "Staff", "Prior's Lament", { trait = "Colder the longer you pray", dmg = 36, rate = 1.12, el = "Frost", rare = 3,
		art = "Hour", own = { "mana", 0.5, "You earn 50% more mana" }, look = { k = v3(1.08, 1.06, 1), c = { bone = rgb(236, 246, 255), brass = rgb(150, 172, 200), pole = rgb(46, 60, 92), glow = rgb(170, 226, 255) } } })
	-- bows
	arm("Gullfeather", "Bow", "Gullfeather Bow", { trait = "Light. Best at arm's length and on the move", dmg = 25, sta = 8, rate = 1.55, scale = { dex = 0.7, arc = 0.4 },
		art = "Volley", own = { "roll", 0.3, "Attacks out of a roll hit 30% harder" }, look = { k = v3(1, 0.8, 0.9), c = { wood = rgb(206, 196, 176), feather = rgb(255, 255, 255), glow = rgb(160, 226, 255) } } })
	arm("Stormstring", "Bow", "Stormstring", { trait = "Every arrow looks for company", dmg = 33, rate = 1.1, el = "Storm",
		art = "Thunder", own = { "elem", 0.3, "Blood, frost, fire and storm build up 30% faster" }, look = { c = { wood = rgb(58, 62, 96), brass = rgb(150, 160, 200), string = rgb(255, 240, 130), glow = rgb(255, 236, 110) } } })
	arm("LastHorizon", "Bow", "Last Horizon", { trait = "Taller than you are. Made for one arrow", dmg = 56, sta = 18, rate = 0.8, poise = 16, range = 190, rare = 3, scale = { dex = 0.75, str = 0.35 },
		own = { "charge", 0.35, "Charged blows hit 35% harder" }, look = { k = v3(1.15, 1.25, 1.15), c = { wood = rgb(40, 36, 52), brass = gold, feather = rgb(196, 70, 64), glow = rgb(255, 190, 90) } } })
	-- twin blades
	arm("Cleavers", "Twins", "The Fishwives", { trait = "Two kitchen knives with opinions", dmg = 26, poise = 11, sta = 11, rate = 1.02, light = { "Twin1", "Twin2", "Twin3" }, scale = { str = 0.55, dex = 0.45 },
		own = { "poise", 0.2, "Breaks stances 20% faster" }, look = { base = "Cleaver", c = { rust = rgb(150, 150, 156), edge = rgb(230, 232, 236) } } })
	arm("RedSisters", "Twins", "The Red Sisters", { trait = "They take turns", dmg = 19, rate = 1.34, el = "Blood", light = { "Twin1", "Twin2", "Twin1", "Twin2", "Twin4" },
		own = { "leech", 0.012, "Heals 1% of the damage you deal" }, look = { base = "Scimitar", k = v3(0.72, 0.8, 0.8), c = { steel = rgb(150, 24, 40), edge = rgb(255, 150, 150), glow = rgb(255, 40, 60) } } })
	arm("FirstLast", "Twins", "First Light, Last Light", { trait = "One burns, one waits", dmg = 23, rate = 1.26, el = "Ember", rare = 3, light = { "Twin1", "Twin2", "Twin3", "Twin4" },
		art = "Petals", own = { "dodgeHeal", 0.05, "Perfect dodges heal you 5%" }, look = { base = "Sword", k = v3(0.7, 0.75, 0.8), c = { steel = rgb(255, 206, 120), edge = rgb(255, 246, 214), brass = rgb(120, 50, 40), glow = rgb(255, 150, 60) } } })
	-- halberds
	arm("Reaper", "Halberd", "Reaper of Reeds", { trait = "Always comes round from behind", dmg = 44, rate = 1.08, el = "Blood", light = { "Hal2", "Hal1", "Hal2", "Whirl" }, scale = { dex = 0.6, arc = 0.45 },
		art = "Reap", own = { "killHeal", 0.03, "Every kill heals you 3%" }, look = { base = "Key", c = { steel = rgb(120, 126, 120), edge = rgb(214, 226, 196), iron = rgb(70, 58, 44), glow = rgb(190, 60, 70) } } })
	arm("Moonhook", "Halberd", "Moonhook", { trait = "Reaches where you are not", dmg = 51, range = 15, rate = 1.02, el = "Frost", rare = 3, light = { "Hal1", "Hal2", "Spear1", "Whirl" },
		art = "Reap", own = { "counter", 0.4, "Heavy blows out of a guard hit 40% harder" }, look = { base = "Spear", k = v3(1, 1.08, 1), c = { steel = rgb(170, 206, 240), pole = rgb(40, 44, 74), brass = rgb(170, 180, 210), glow = rgb(190, 230, 255) }, add = { { "Scimitar", "edge", CFrame.new(0.9, 4.6, 0) * CFrame.Angles(0, 0, math.rad(-62)), v3(1.1, 0.9, 1), rgb(236, 246, 255) } } } })
	-- moonblades
	arm("RainDawn", "Moonblade", "Rain Before Dawn", { trait = "Each cut lets go of a little wind", dmg = 31, rate = 1.16, el = "Storm", light = { "Moon1", "Moon2", "Moon1", "Moon3" },
		art = "Rain", own = { "staRegen", 0.2, "Stamina comes back 20% faster" }, look = { base = "Sword", k = v3(0.5, 1.14, 0.8), c = { steel = rgb(110, 134, 170), edge = rgb(226, 240, 255), brass = rgb(40, 50, 70), wrap = rgb(36, 60, 96), glow = rgb(130, 200, 255) } } })
	arm("QuietCut", "Moonblade", "The Quiet Cut", { trait = "One blow, long prepared", dmg = 41, sta = 17, rate = 0.94, range = 11.5, rare = 3, light = { "Moon2", "Moon1", "MoonH" },
		own = { "charge", 0.35, "Charged blows hit 35% harder" }, look = { base = "Sword", k = v3(0.55, 1.34, 0.8), c = { steel = rgb(36, 34, 44), edge = rgb(255, 255, 255), brass = gold, wrap = rgb(24, 22, 30), glow = rgb(255, 255, 255) } } })
	-- bells
	arm("Fisherbell", "Handbell", "The Fog Bell", { trait = "Rung to keep things away", dmg = 33, poise = 30, rate = 0.94, scale = { fai = 0.5, str = 0.5 }, light = { "Bell1", "Bell2", "Peal" },
		art = "Wall", own = { "res", 0.06, "You take 6% less damage" }, look = { base = "Crook", only = {}, tip = 2.8, add = { { "Crook", "bell", CFrame.new(0, 1.8, 0), v3(3.1, 2.8, 3.1), rgb(98, 124, 118) }, { "Maul", "wood", CFrame.new(0, 0.3, 0), v3(0.9, 0.55, 0.9), rgb(60, 52, 48) } } } })
	arm("SmallHour", "Handbell", "The Small Hour", { trait = "It is always almost morning", dmg = 31, rate = 1.14, rare = 3, el = "Frost",
		art = "Hour", own = { "skill", 0.2, "Your skill comes back 20% sooner" }, look = { base = "Crook", only = {}, tip = 2.6, add = { { "Crook", "bell", CFrame.new(0, 1.7, 0), v3(2.6, 2.9, 2.6), rgb(196, 214, 240) }, { "Maul", "wood", CFrame.new(0, 0.3, 0), v3(0.8, 0.5, 0.8), rgb(40, 40, 66) }, { "Key", "glow", CFrame.new(0, 0.9, 0), v3(2, 2, 1.2), rgb(200, 226, 255) } } } })

	-- build one weapon's model out of the pieces already in the place
	function D.forge(shelf, id)
		local w = D.Weapons[id]
		local L = w and w.look
		if not L or shelf:FindFirstChild(id) and not L.k and not L.c and not L.add then
			return nil
		end
		local src = shelf:FindFirstChild(L.base or (D.Weapons[w.fam].look and D.Weapons[w.fam].look.base) or w.fam)
		if not src then
			return nil
		end
		local m = src:Clone()
		m.Name = id
		local k = L.k or Vector3.one
		m:SetAttribute("Tip", L.tip or (src:GetAttribute("Tip") or 4) * k.Y)
		local paint = L.c or {}
		for _, p in m:GetChildren() do
			if not p:IsA("BasePart") then
				continue
			end
			if L.only and not table.find(L.only, p.Name) then
				p:Destroy()
				continue
			end
			local rel = src.CFrame:ToObjectSpace(p.CFrame)
			p.Size *= k
			p.CFrame = m.CFrame * (CFrame.new(rel.Position * k) * rel.Rotation)
			p.Color = paint[p.Name] or p.Color
		end
		for i, a in L.add or {} do
			local from = shelf:FindFirstChild(a[1])
			local piece = from and from:FindFirstChild(a[2])
			if piece then
				local c = piece:Clone()
				c.Name = a[2] .. i
				c.Size *= a[4]
				c.CFrame = m.CFrame * a[3]
				c.Color = a[5] or c.Color
				c.Parent = m
			end
		end
		return m
	end

	----------------------------------------------------------------- marks: small lasting gifts cut into finer weapons. They work from the belt too
	-- id, words (%s is the amount), amounts by rank, the rule it feeds, how to write the amount
	D.Marks = {}
	D.MarkList = {}
	local function mark(id, words, a, stat, how)
		D.Marks[id] = { id = id, words = words, v = a, stat = stat or id, how = how }
		table.insert(D.MarkList, id)
	end
	mark("charge", "Charged blows hit %s harder", { 0.1, 0.16, 0.24 })
	mark("crit", "Criticals hit %s harder", { 0.12, 0.2, 0.3 })
	mark("art", "Weapon arts hit %s harder", { 0.1, 0.15, 0.22 })
	mark("skill", "Your skill comes back %s sooner", { 0.08, 0.12, 0.18 })
	mark("roll", "Attacks out of a roll hit %s harder", { 0.12, 0.2, 0.3 })
	mark("jump", "Attacks from the air hit %s harder", { 0.12, 0.2, 0.3 })
	mark("counter", "Heavy blows out of a guard hit %s harder", { 0.15, 0.25, 0.35 })
	mark("full", "%s more damage at full health", { 0.07, 0.11, 0.16 })
	mark("last", "%s more damage below 40%% health", { 0.1, 0.16, 0.24 })
	mark("after", "%s more damage for 3s after a perfect dodge", { 0.12, 0.2, 0.3 })
	mark("surge", "%s more damage for 5s after a kill", { 0.07, 0.11, 0.16 })
	mark("finish", "%s more damage to foes nearly beaten", { 0.08, 0.13, 0.2 })
	mark("exec", "%s more damage to a broken stance", { 0.1, 0.16, 0.24 })
	mark("slayer", "%s more damage to captains and guardians", { 0.05, 0.08, 0.12 })
	mark("poise", "Breaks stances %s faster", { 0.06, 0.1, 0.15 })
	mark("elem", "Blood, frost, fire and storm build up %s faster", { 0.12, 0.2, 0.3 })
	mark("leech", "Heals %s of the damage you deal", { 0.004, 0.007, 0.011 })
	mark("killHeal", "Every kill heals you %s", { 0.012, 0.02, 0.03 })
	mark("dodgeHeal", "Perfect dodges heal you %s", { 0.02, 0.03, 0.045 })
	mark("hp", "%s more health", { 0.04, 0.065, 0.1 })
	mark("sta", "%s more stamina", { 0.07, 0.11, 0.16 })
	mark("staRegen", "Stamina comes back %s faster", { 0.07, 0.11, 0.16 })
	mark("mana", "You earn %s more mana", { 0.12, 0.2, 0.3 })
	mark("res", "You take %s less damage", { 0.025, 0.04, 0.06 })
	mark("ult", "Your ultimate charges %s faster", { 0.07, 0.11, 0.16 })
	mark("sip", "Flasks heal %s more", { 0.08, 0.13, 0.2 })
	mark("tolls", "%s more tolls", { 0.07, 0.11, 0.16 })
	mark("luck", "Better finds, by %s", { 0.05, 0.08, 0.12 })
	function D.pct(v)
		local n = v * 100
		return if math.abs(n - math.floor(n + 0.5)) < 0.051 then ("%d%%"):format(math.floor(n + 0.5)) else ("%.1f%%"):format(n)
	end
	function D.markText(id, rank)
		local m = D.Marks[id]
		return m.words:format(D.pct(m.v[rank]))
	end
	-- a weapon's marks travel as one short string: "charge2,leech1"
	function D.readMarks(str)
		local out = {}
		for id, r in (str or ""):gmatch("(%a+)(%d)") do
			if D.Marks[id] then
				table.insert(out, { id = id, r = math.clamp(tonumber(r) or 1, 1, 3) })
			end
		end
		return out
	end

	----------------------------------------------------------------- relics, by rank
	-- the amount in the words follows the rank; `one` have only a single strength. fit: who they suit best
	local fit = {
		fang = { "Blade", "Ranger" }, flow = { "Blade", "Ranger" }, wound = { "Ranger", "Blade" }, rime = { "Ranger" }, breaker = { "Bastion" }, exec = { "Bastion", "Blade" }, glass = { "Ranger", "Oracle" }, after = { "Blade" }, echo = { "Blade" }, bell = { "Blade" }, steel = { "Bastion", "Blade" },
		heart = { "Bastion" }, oath = { "Bastion", "Oracle" }, hymn = { "Oracle" }, lung = { "Ranger" }, last = { "Bastion" }, slayer = { "Bastion" },
	}
	local one = { fang = true, jar = true, cinder = true, stand = true, extra = true }
	for _, r in D.Relics do
		r.fit, r.one = fit[r.id], one[r.id]
	end
	local function relic(id, name, stat, amount, desc, o)
		local r = o or {}
		r.id, r.name, r.stat, r.v, r.desc = id, name, stat, amount, desc
		table.insert(D.Relics, r)
	end
	relic("wrist", "Drummer's Wrist", "charge", 0.25, "Charged blows hit 25% harder", { fit = { "Bastion", "Blade" } })
	relic("kite", "Kite String", "jump", 0.35, "Attacks from the air hit 35% harder", { fit = { "Blade" } })
	relic("latch", "Gate Latch", "counter", 0.4, "Heavy blows out of a guard hit 40% harder", { fit = { "Bastion" } })
	relic("ink", "Bottle of Ink", "art", 0.25, "Weapon arts hit 25% harder", { fit = { "Oracle" } })
	relic("cup", "Full Cup", "full", 0.2, "+20% damage while your health is full", { fit = { "Ranger", "Oracle" } })
	relic("salt", "Salt Circle", "res", 0.08, "You take 8% less damage", { fit = { "Bastion" } })
	relic("ear", "Captain's Ear", "slayer", 0.15, "+15% damage to captains and guardians")
	relic("map", "Someone's Map", "tolls", 0.25, "+25% tolls from everything")
	relic("lens", "Sea Glass Lens", "elem", 0.4, "Blood, frost, fire and storm build up 40% faster", { fit = { "Ranger" } })
	relic("kettle", "Dented Kettle", "sip", 0.3, "Flasks heal 30% more", { fit = { "Oracle" } })
	relic("satchel", "Deep Pockets", "pouch", 1, "Everything you throw or drink from your pouch works half again as well", { one = true })
	relic("shoes", "Borrowed Shoes", "fleet", 0.08, "You move 8% faster", { fit = { "Ranger" } })
	-- only offered to the one they belong to: they change how a power works
	relic("twostep", "Second Chalk Line", "h_step", 1, (if D.NewKit.Blade then "Gravehook" else "Tidecutter") .. " can be used twice before it needs to rest", { one = true, hero = "Blade" })
	relic("wake", "The Wake", "h_wake", 1, if D.NewKit.Blade then "Gravehook sends a wave along the chain" else "Tidecutter leaves a wave that follows your cut", { one = true, hero = "Blade" })
	relic("later", "One More Round", "h_again", 1, "Last Toll lands a second time", { one = true, hero = "Blade" })
	relic("hearth", "Hearthstone Shard", "h_warm", 1, if D.NewKit.Bastion then "Millstone also heals you and allies near you" else "Bulwark also heals everyone it covers", { one = true, hero = "Bastion" })
	relic("hinge", "Iron Hinge", "h_long", 1, if D.NewKit.Bastion then "Millstone pulls from half as far again" else "Bulwark lasts 5 seconds longer", { one = true, hero = "Bastion" })
	relic("peals", "Two Bells", "h_again", 1, if D.NewKit.Bastion then "Bellfall strikes a second time" else "Great Bell falls twice", { one = true, hero = "Bastion" })
	relic("scald", "Boiling Verse", "h_scald", 1, if D.NewKit.Oracle then "The mending verse burns every foe it touches" else "Mending Tide burns every foe it touches", { one = true, hero = "Oracle" })
	relic("breath", "Her Humming", "h_hum", 1, if D.NewKit.Oracle then "The mending verse also gives everyone mana and stamina" else "Mending Tide also gives everyone mana and stamina", { one = true, hero = "Oracle" })
	relic("sky", "Fallen Sky", "h_more", 1, if D.NewKit.Oracle then "Drowned Song lasts half as long again" else "Starfall drops half as many stars again", { one = true, hero = "Oracle" })
	relic("quiver", "Pip's Quiver", "h_more", 1, if D.NewKit.Ranger then "Thornmark ends in a fan of nine arrows" else "Fan Volley looses nine arrows", { one = true, hero = "Ranger" })
	relic("frosttip", "Winter Fletching", "h_cold", 1, if D.NewKit.Ranger then "Thornmark chills what it marks" else "Fan Volley chills what it hits", { one = true, hero = "Ranger" })
	relic("downpour", "Downpour", "h_long", 1, if D.NewKit.Ranger then "A second great arrow follows the first" else "Thornrain falls for twice as long", { one = true, hero = "Ranger" })
	D.RelicById = {}
	for _, r in D.Relics do
		D.RelicById[r.id] = r
	end
	function D.relicAmount(r, rank)
		return if r.one then r.v else math.floor(r.v * D.Ranks[rank or 1].k * 1000 + 0.5) / 1000
	end
	-- the words with the number this rank really gives
	function D.relicText(r, rank)
		local k = D.Ranks[rank or 1].k
		if r.one or (rank or 1) == 1 then
			return r.desc
		end
		local base = ("%d"):format(math.floor(r.v * 100 + 0.5))
		local new_ = ("%d"):format(math.floor(r.v * k * 100 + 0.5))
		local out, n = r.desc:gsub("%f[%d]" .. base .. "%%", new_ .. "%%", 1)
		if n == 0 then -- counted in seconds or steps
			out = r.desc:gsub("%f[%d]" .. ("%d"):format(r.v) .. "s", ("%.1fs"):format(r.v * k), 1)
		end
		if r.id == "flow" then
			out = out:gsub("30%%", ("%d%%%%"):format(math.floor(r.v * k * 600 + 0.5)))
		end
		return out
	end

	----------------------------------------------------------------- boons: plain strength
	D.Boons = {
		{ id = "hp", name = "Deep Breath", stat = "hp", v = { 0.07, 0.11, 0.16 }, words = "%s more health", icon = "heart" },
		{ id = "sta", name = "Long Legs", stat = "sta", v = { 0.12, 0.18, 0.26 }, words = "%s more stamina", icon = "wing" },
		{ id = "might", name = "Steady Hand", stat = "might", v = { 0.05, 0.08, 0.12 }, words = "You hit %s harder with everything", icon = "fist" },
		{ id = "poolm", name = "Clear Head", stat = "pool", v = { 0.2, 0.3, 0.45 }, words = "%s more mana to spend", icon = "drop" },
		{ id = "flask", name = "A Full Flask", stat = "flasks", v = { 1, 1, 1 }, words = "One more flask for the whole run", icon = "flask" },
		{ id = "level", name = "A Year Older", level = 1, words = "Gain a level, now", icon = "up" },
		{ id = "purse", name = "Heavy Purse", tolls = { 260, 480, 820 }, words = "%d tolls", icon = "coin" },
	}
	D.BoonById = {}
	for _, b in D.Boons do
		D.BoonById[b.id] = b
	end
	function D.boonText(b, rank)
		return if b.tolls then b.words:format(b.tolls[rank]) elseif b.stat and b.stat ~= "flasks" then b.words:format(D.pct(b.v[rank])) else b.words
	end

	----------------------------------------------------------------- the pouch: three kinds of thing at a time, up to three of each
	D.Items = {
		ember = { name = "Ember Jar", desc = "Throw it. Bursts into fire and sets foes alight", throw = true, color = D.Colors.ember, icon = "jar" },
		rime = { name = "Rime Jar", desc = "Throw it. Freezes what it hits, and slows the rest", throw = true, color = D.Colors.frost, icon = "jar" },
		storm = { name = "Storm Jar", desc = "Throw it. Lightning jumps between everything near", throw = true, color = D.Colors.storm, icon = "jar" },
		powder = { name = "Bell Powder", desc = "A deafening crack around you. Great for breaking a stance", color = D.Colors.gold, icon = "bell" },
		salve = { name = "Wound Honey", desc = "Heals half your health, slowly. A blow does not stop it", color = rgb(240, 180, 70), icon = "heart" },
		draught = { name = "Blue Draught", desc = "Fills your mana, at once", color = rgb(120, 158, 246), icon = "drop" },
		oilfire = { name = "Lamp Oil", desc = "Your weapon burns for 45 seconds", color = D.Colors.ember, icon = "blade", oil = "Ember" },
		oilblood = { name = "Thorn Sap", desc = "Your weapon draws blood for 45 seconds", color = D.Colors.thorn, icon = "blade", oil = "Blood" },
		feather = { name = "Gull Feather", desc = "You move much faster for 15 seconds, and never tire", color = rgb(226, 236, 240), icon = "wing" },
		ward = { name = "Paper Ward", desc = "The next blow against you does nothing. Lasts 20 seconds", color = rgb(236, 224, 190), icon = "ward" },
	}
	D.ItemOrder = { "ember", "rime", "storm", "powder", "salve", "draught", "oilfire", "oilblood", "feather", "ward" }
	D.Pouch = { slots = 3, stack = 3 }
	D.Belt = 3 -- weapons carried at once

	----------------------------------------------------------------- what a place gives. Shown on the map, drawn anew each run
	D.Gifts = {
		arms = { name = "Weapons", desc = "A choice of three weapons", color = rgb(236, 236, 244), icon = "blade" },
		relic = { name = "Relics", desc = "A choice of three relics", color = rgb(196, 140, 255), icon = "ring" },
		boon = { name = "Strength", desc = "Health, stamina, power or a level", color = rgb(126, 226, 150), icon = "up" },
		mixed = { name = "Spoils", desc = "A weapon, a relic or strength", color = rgb(255, 196, 96), icon = "crown" },
	}
	D.ChestsPerDay = 14
end
