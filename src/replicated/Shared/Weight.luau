-- What each kind of weapon feels like when it lands. Every number that makes a blow light or heavy is in this one table.
-- stop: how long both bodies hang, for a light blow, a heavy one and a critical. shove: studs a small foe is driven back, light and heavy.
-- shake: how far the view trembles, light and heavy. push: how far it is carried with the blade. kick: how much it closes in.
-- bend: how far a body folds, against a longsword. rise: how fast it gets there. rest: how long it takes to stand up again.
-- buzz: the big motor, the small motor, seconds. sound: { name, pitch, loudness, seconds later }, more for a heavy one.
-- spray: { how many, how wide the fan is, how fast, how big } and what shape it has. mark: { drops, size, how far they fly }
local W = {}

W.fam = {
	Twins = { stop = { 0.032, 0.055, 0.08 }, shove = { 0.5, 1 }, shake = { 0.07, 0.18 }, push = { 0.08, 0.26 }, kick = { 0.7, 2 }, bend = 0.86, rise = 0.035, rest = 0.3, buzz = { 0.08, 0.5, 0.05 },
		sound = { { "hit", 1.5, 0.62 }, { "swing", 1.9, 0.3 } }, heavy = { { "metal", 1.8, 0.3, 0.04 } }, spray = { 9, 16, 1.25, 0.55 }, shape = "needle", mark = { 3, 0.55, 5 } },
	Scimitar = { stop = { 0.042, 0.075, 0.11 }, shove = { 0.8, 1.5 }, shake = { 0.1, 0.24 }, push = { 0.14, 0.36 }, kick = { 0.9, 2.5 }, bend = 0.95, rise = 0.042, rest = 0.36, buzz = { 0.16, 0.45, 0.07 },
		sound = { { "hit", 1.22, 0.75 }, { "swing", 1.4, 0.4 } }, heavy = { { "splash", 1.5, 0.35 } }, spray = { 16, 30, 1.1, 0.75 }, shape = "arc", mark = { 6, 0.7, 7 } },
	Moonblade = { stop = { 0.036, 0.105, 0.17 }, shove = { 0.7, 1.7 }, shake = { 0.06, 0.26 }, push = { 0.2, 0.5 }, kick = { 0.6, 3.4 }, bend = 0.92, rise = 0.03, rest = 0.44, buzz = { 0.1, 0.35, 0.05 },
		sound = { { "hit", 1.36, 0.55 }, { "metal", 1.75, 0.32 } }, heavy = { { "parry", 0.7, 0.35, 0.09 } }, spray = { 10, 8, 1.6, 0.5 }, shape = "line", mark = { 5, 0.5, 10 } },
	Sword = { stop = { 0.055, 0.1, 0.14 }, shove = { 1.2, 2.2 }, shake = { 0.14, 0.32 }, push = { 0.18, 0.46 }, kick = { 1.1, 3.2 }, bend = 1, rise = 0.05, rest = 0.42, buzz = { 0.28, 0.35, 0.09 },
		sound = { { "hit", 1, 1 } }, heavy = { { "boom", 1.8, 0.3 } }, spray = { 12, 24, 1, 0.8 }, shape = "arc", mark = { 5, 0.8, 6 } },
	Handbell = { stop = { 0.06, 0.12, 0.15 }, shove = { 1.5, 2.8 }, shake = { 0.12, 0.3 }, push = { 0.1, 0.24 }, kick = { 1.5, 2.8 }, bend = 0.98, rise = 0.06, rest = 0.52, buzz = { 0.3, 0.6, 0.2 },
		sound = { { "hit", 0.86, 0.6 }, { "bell2", 2.1, 0.55 } }, heavy = { { "bell", 1.35, 0.6 } }, spray = { 10, 80, 0.7, 0.9 }, shape = "ring", mark = { 3, 0.75, 3 } },
	Spear = { stop = { 0.05, 0.09, 0.13 }, shove = { 1.7, 3 }, shake = { 0.11, 0.28 }, push = { 0.28, 0.6 }, kick = { 1.8, 3.8 }, bend = 0.96, rise = 0.04, rest = 0.4, buzz = { 0.34, 0.15, 0.07 },
		sound = { { "hit", 1.12, 0.85 }, { "wood", 1.35, 0.4 } }, heavy = { { "arrow", 0.55, 0.5 } }, spray = { 11, 7, 1.5, 0.65 }, shape = "cone", mark = { 4, 0.65, 9 } },
	Halberd = { stop = { 0.07, 0.12, 0.16 }, shove = { 2, 3.4 }, shake = { 0.18, 0.38 }, push = { 0.3, 0.62 }, kick = { 1.3, 3.4 }, bend = 1.1, rise = 0.058, rest = 0.5, buzz = { 0.48, 0.3, 0.12 },
		sound = { { "hit", 0.84, 1 }, { "wood", 0.8, 0.5 } }, heavy = { { "metal", 0.6, 0.55, 0.02 } }, spray = { 18, 34, 1.15, 0.95 }, shape = "arc", mark = { 7, 0.9, 8 } },
	Greatsword = { stop = { 0.085, 0.14, 0.18 }, shove = { 2.5, 4 }, shake = { 0.24, 0.46 }, push = { 0.36, 0.72 }, kick = { 1.6, 4.2 }, bend = 1.2, rise = 0.066, rest = 0.58, buzz = { 0.62, 0.3, 0.16 },
		sound = { { "hitBig", 1, 0.95 }, { "boom", 1.9, 0.28 } }, heavy = { { "boom", 1.35, 0.5 }, { "swingBig", 0.7, 0.5, 0.05 } }, spray = { 22, 28, 1.2, 1.15 }, shape = "slab", mark = { 8, 1.15, 8 } },
	Maul = { stop = { 0.115, 0.17, 0.21 }, shove = { 3.2, 5 }, shake = { 0.32, 0.6 }, push = { 0.3, 0.6 }, kick = { 2.2, 5 }, bend = 1.36, rise = 0.085, rest = 0.74, buzz = { 0.9, 0.2, 0.24 },
		sound = { { "hitBig", 0.76, 1.1 }, { "boom", 1.2, 0.5 } }, heavy = { { "rock", 0.8, 0.8, 0.03 }, { "boom", 0.75, 0.6 } }, spray = { 16, 70, 0.75, 1.5 }, shape = "burst", mark = { 6, 1.4, 4 } },
	-- these two never touch the foe with their own hands: a hum that sinks in, and a thud
	Staff = { stop = { 0.016, 0.05, 0.08 }, shove = { 0.6, 2 }, shake = { 0.04, 0.24 }, push = { 0, 0.1 }, kick = { 0.3, 1.8 }, bend = 0.9, rise = 0.09, rest = 0.62, buzz = { 0.12, 0.7, 0.16 }, far = true,
		sound = { { "cast", 0.62, 0.7 }, { "shimmer", 0.7, 0.35, 0.03 } }, heavy = { { "boom", 1.5, 0.4 } }, spray = { 12, 180, 0.45, 0.9 }, shape = "motes", mark = { 3, 0.8, 2.5 } },
	Bow = { stop = { 0.026, 0.07, 0.1 }, shove = { 1, 2.4 }, shake = { 0.06, 0.26 }, push = { 0, 0.14 }, kick = { 0.5, 2.2 }, bend = 0.93, rise = 0.032, rest = 0.34, buzz = { 0.4, 0, 0.05 }, far = true,
		sound = { { "wood", 0.62, 0.9 }, { "hit", 0.92, 0.55 } }, heavy = { { "boom", 2, 0.35 } }, spray = { 8, 10, 1.35, 0.6 }, shape = "cone", mark = { 3, 0.6, 7 } },
}

-- degrees a body folds at its furthest: a light blow, a heavy one, a critical. Bosses are seen to feel it, no more
W.bend = { small = { 38, 52, 62 }, knight = { 24, 38, 48 }, big = { 14, 22, 31 }, elite = { 10, 16, 24 }, boss = { 7, 11, 17 }, player = { 24, 34, 40 } }
function W.size(def) -- which of those a foe is
	return if not def then "player" elseif def.boss then "boss" elseif def.elite then "elite" elseif def.dummy then "small" elseif def.scale > 1.3 then "big" elseif def.poise >= 60 then "knight" else "small"
end
W.give = { small = 1, knight = 0.6, big = 0.3, elite = 0, boss = 0, player = 0 } -- how much of the shove it takes

-- the way each cut travels, seen from behind the one who swings
W.cut = {
	Sword1 = "left", Sword2 = "right", Sword3 = "down", SwordH = "left", RollCut = "right", RunCut = "down", DashSlash = "left",
	Great1 = "left", Great2 = "right", Great3 = "down", GreatFall = "down", GreatH = "down", RollGreat = "right", RunGreat = "left", LeapSlam = "down",
	Spear1 = "thrust", Spear2 = "thrust", Spear3 = "left", RollSpear = "thrust", RunSpear = "thrust", Moon3 = "thrust",
	Twin1 = "left", Twin2 = "right", Twin3 = "down", Twin4 = "left", TwinRoll = "down", Hal1 = "left", Hal2 = "right", Whirl = "left",
	Moon1 = "rise", Moon2 = "down", MoonH = "right", Bell1 = "left", Bell2 = "right", Peal = "burst", Claw1 = "left", Claw2 = "down", Clasp = "burst", Rake = "down", Reap = "left", Stomp = "burst", Pound = "down", Bite = "thrust", Bash = "thrust", Rend = "left", Plant = "burst", Bulwark = "burst",
}
-- the way it drives a body, in the world. look: where the one who swings is facing
local SIDE = { left = { 0.86, -1 }, right = { 0.86, 1 }, down = { 0.12, 0 }, rise = { 0.4, 1 }, thrust = { 0, 0 }, burst = { 0, 0 } }
function W.drive(cut, look)
	local s = SIDE[cut or "thrust"] or SIDE.thrust
	local right = Vector3.new(-look.Z, 0, look.X)
	return (look * (1 - s[1] * 0.55) + right * s[1] * s[2]).Unit
end

-- what comes out of a body, and what it leaves on the ground
local rgb = Color3.fromRGB
W.stuff = {
	ink = { color = rgb(22, 18, 40), bright = rgb(86, 70, 140), kind = "ink" }, -- the dream itself, dark as a night with no bell
	tide = { color = rgb(14, 44, 54), bright = rgb(96, 190, 190), kind = "ink" }, -- the drowned are full of sea
	stone = { color = rgb(104, 100, 98), bright = rgb(255, 226, 170), kind = "chip" },
	light = { color = rgb(196, 224, 255), bright = rgb(214, 236, 255), kind = "light" },
	petal = { color = rgb(150, 26, 62), bright = rgb(255, 130, 160), kind = "chip" },
	straw = { color = rgb(196, 160, 92), bright = rgb(240, 214, 150), kind = "chip" },
}
W.of = { Mourner = "petal", Waystone = "stone", Warden = "stone", Bellhound = "ink", Tocsin = "ink", Husk = "tide", Harpooner = "tide", Archer = "tide", Knight = "tide", Captain = "ink", Cantor = "light", Choirmaster = "light", PalePrior = "light", Sealkeeper = "stone", RotKeeper = "petal", Gatebreaker = "stone", Brute = "ink", Thief = "light", GaleWidow = "light", ThornRegent = "petal", RegentShade = "petal", Bellringer = "tide", Leviathan = "tide", Dummy = "straw", FrostCaptain = "light", Lio = "light" }

function W.get(D, weapon) -- the family a weapon belongs to
	local w = D.Weapons[weapon or ""]
	return W.fam[w and w.fam or "Sword"] or W.fam.Sword
end
return W
