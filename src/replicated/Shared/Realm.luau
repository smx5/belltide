-- The island: every place on it, the roads between them, and the four ways the sea can change it from run to run.
-- Shared by the terrain generator, the server (camps, loot, night fields) and the map on screen.
local R = {}
local rgb = Color3.fromRGB
R.span = 2250 -- the map picture covers +-span studs

-- kind: castle, town, fort, major (landmarks) | field (night arenas, a field boss by day) | font (+1 flask) | camp | rise (tower) | ruin
-- h left out: the ground stays as high as it naturally is there
local function P(kind, title, x, z, r, h, o)
	local p = o or {}
	p.kind, p.title, p.x, p.z, p.r, p.h = kind, title, x, z, r, h
	p.mobs, p.tier = p.mobs or {}, p.tier or 1
	p.big = kind == "castle" or kind == "town" or kind == "fort" or kind == "major"
	return p
end
R.POI = {
	Keep = P("castle", "KINGSREST KEEP", 0, 0, 205, 166, { tier = 3, elite = "Castellan", mobs = { "Knight", "Knight", "Knight", "Knight", "Archer", "Archer", "Archer", "Brute", "Brute", "Cantor", "Harpooner", "Harpooner" } }),
	Cathedral = P("major", "CATHEDRAL OF THE DROWNED CHOIR", 80, -1230, 115, 205, { tier = 2, elite = "Choirmaster", mobs = { "Knight", "Knight", "Cantor", "Cantor", "Cantor", "Husk", "Husk", "Husk" } }),
	Gravewatch = P("major", "GRAVEWATCH", 880, -700, 92, 128, { elite = "Sealkeeper", mobs = { "Warden", "Warden", "Husk", "Husk", "Husk", "Archer", "Cantor" } }),
	FortVesper = P("fort", "FORT VESPER", -1080, -180, 100, 132, { tier = 2, elite = "Captain", mobs = { "Knight", "Knight", "Archer", "Archer", "Harpooner", "Brute" } }),
	Wreckers = P("major", "WRECKER'S COVE", 1330, 1010, 95, 5, { elite = "OldHarpooner", mobs = { "Harpooner", "Harpooner", "Harpooner", "Husk", "Husk", "Brute" } }),
	Saltmarsh = P("major", "THE SALTMARSH", -1000, 1080, 110, 3, { elite = "Sealkeeper", mobs = { "Mourner", "Mourner", "Husk", "Husk", "Archer", "Harpooner", "Cantor" } }),
	GoldenGrove = P("major", "THE GOLDEN GROVE", 1370, -60, 95, 78, { tier = 2, mobs = { "Knight", "Knight", "Bellhound", "Bellhound", "Bellhound", "Cantor", "Brute" } }),
	WarCamp = P("major", "TIDEBREAK CAMP", 80, 1330, 85, 24, { mobs = { "Harpooner", "Harpooner", "Knight", "Archer", "Husk", "Husk", "Husk" } }),
	Watchtower = P("major", "THE GULL'S WATCH", -760, -820, 70, 186, { tier = 2, mobs = { "Knight", "Harpooner", "Archer", "Archer", "Brute" } }),
	Chapel = P("major", "CHAPEL OF ASH", 640, 470, 75, 58, { mobs = { "Mourner", "Mourner", "Cantor", "Husk", "Knight" } }),
	Belfry = P("major", "THE BELFRY", -90, 640, 85, 54, { mobs = { "Husk", "Husk", "Husk", "Harpooner", "Knight" } }),
	Harrow = P("town", "HARROWGATE", -600, 430, 120, 58, { mobs = { "Husk", "Husk", "Husk", "Husk", "Harpooner", "Harpooner", "Knight", "Archer" } }),
	Saltward = P("fort", "FORT SALTWARD", 640, 1060, 85, 34, { tier = 2, elite = "Gatebreaker", mobs = { "Knight", "Harpooner", "Harpooner", "Archer", "Archer", "Husk" } }),
	Quarry = P("major", "THE HOLLOW QUARRY", 690, -160, 78, 88, { tier = 2, mobs = { "Waystone", "Brute", "Husk", "Husk", "Waystone", "Archer" } }),
	HighMarch = P("major", "THE OLD MARCH WALL", -420, -560, 72, 150, { mobs = { "Warden", "Archer", "Bellhound", "Bellhound", "Bellhound" } }),

	Kingsmead = P("field", "KINGSMEAD", -480, -30, 95, 92),
	GullsRest = P("field", "GULLS' REST", 330, 900, 95, 36),
	PaleField = P("field", "THE PALE FIELD", 420, -860, 95, 150),
	HeronFlats = P("field", "HERON FLATS", -560, 980, 95, 22),
	EastLea = P("field", "EASTWATCH LEA", 1010, 240, 95, 62),
	WidowsAcre = P("field", "WIDOW'S ACRE", -1500, 380, 90, 60),

	Font1 = P("font", "FONT OF THE FIRST BELL", 330, -480, 34), Font2 = P("font", "FONT OF THE HIGH WIND", -330, -1290, 34),
	Font3 = P("font", "FONT OF GOLD WATER", 1290, -480, 34), Font4 = P("font", "FONT OF THE WEST STAIR", -1430, -420, 34),
	Font5 = P("font", "FONT OF THE GATE", -300, 330, 34), Font6 = P("font", "FONT OF QUIET HANDS", 280, 600, 34),
	Font7 = P("font", "FONT OF REEDS", -820, 760, 34), Font8 = P("font", "FONT OF LOST SHIPS", 1000, 1310, 34),

	Camp1 = P("camp", "RAIDERS' CAMP", -230, -900, 38), Camp2 = P("camp", "RAIDERS' CAMP", 700, -1180, 38), Camp3 = P("camp", "LANTERN CAMP", 1050, -30, 38),
	Camp4 = P("camp", "SIEGE CAMP", 380, 270, 38), Camp5 = P("camp", "LANTERN CAMP", -790, 80, 38), Camp6 = P("camp", "REEDCUTTERS' CAMP", -1060, 560, 38),
	Camp7 = P("camp", "WRECKERS' CAMP", -180, 1060, 38), Camp8 = P("camp", "WRECKERS' CAMP", 960, 820, 38), Camp9 = P("camp", "LANTERN CAMP", 1560, 330, 38),
	Camp10 = P("camp", "WRECKERS' CAMP", 430, 1460, 38), Camp11 = P("camp", "RAIDERS' CAMP", -1560, -60, 38),

	Rise1 = P("rise", "THE SALT RISE", -1010, -1240, 36, nil, { tier = 2 }), Rise2 = P("rise", "THE STAR RISE", -230, -350, 36, nil, { tier = 2 }),
	Rise3 = P("rise", "THE GREEN RISE", 1500, 690, 36, nil, { tier = 2 }), Rise4 = P("rise", "THE LAST RISE", 420, -1470, 36, nil, { tier = 2 }),

	Ruin1 = P("ruin", "SUNKEN COURT", -1320, 80, 42, 97), Ruin2 = P("ruin", "BROKEN CLOISTER", 560, -600, 42), Ruin3 = P("ruin", "BROKEN CLOISTER", -640, -330, 42),
	Ruin4 = P("ruin", "SUNKEN COURT", 880, -1390, 42), Ruin5 = P("ruin", "SUNKEN COURT", -700, 1420, 42), Ruin6 = P("ruin", "BROKEN CLOISTER", 330, 1170, 42),
}
-- exact posts (x, height above the place, z) for places with walls and floors
local v = Vector3.new
R.POI.Keep.lair = v(0, 18, -58)
R.POI.Keep.spots = { v(-22, 1, 118), v(22, 1, 118), v(-16, 17, -18), v(16, 17, -18), v(120, 41, 120), v(-120, 41, 120), v(-120, 41, -120), v(-84, 1, 10), v(86, 1, 14), v(0, 17, -34), v(-62, 17, 14), v(62, 17, 14), v(70, 1, 88) }
R.POI.Harrow.spots = { v(30, 1, 6), v(-30, 1, -6), v(4, 1, 30), v(-6, 1, -32), v(73, 1, 20), v(-72, 1, 22), v(18, 1, 73), v(-20, 1, -74), v(0, 1, 24) }
R.POI.Saltward.lair = v(0, 1, -34)
R.POI.Saltward.spots = { v(-34, 1, -26), v(34, 1, -26), v(-36, 1, 26), v(36, 1, 26), v(-20, 27, -60), v(20, 27, -60), v(0, 1, 4) }
R.Roads = {
	{ "Keep", "Belfry" }, { "Keep", "Kingsmead" }, { "Keep", "Quarry" }, { "Kingsmead", "FortVesper" }, { "Kingsmead", "Harrow" }, { "Kingsmead", "HighMarch" },
	{ "HighMarch", "Watchtower" }, { "HighMarch", "Font2" }, { "Font2", "Cathedral" }, { "Cathedral", "PaleField" }, { "PaleField", "Gravewatch" }, { "PaleField", "Font1" }, { "Font1", "Quarry" },
	{ "Gravewatch", "GoldenGrove" }, { "Quarry", "EastLea" }, { "GoldenGrove", "EastLea" }, { "EastLea", "Chapel" }, { "Chapel", "Belfry" }, { "Chapel", "GullsRest" }, { "EastLea", "Wreckers" },
	{ "GullsRest", "Saltward" }, { "Saltward", "Wreckers" }, { "GullsRest", "WarCamp" }, { "WarCamp", "HeronFlats" }, { "Belfry", "Harrow" }, { "Harrow", "HeronFlats" }, { "HeronFlats", "Saltmarsh" },
	{ "Harrow", "WidowsAcre" }, { "WidowsAcre", "FortVesper" }, { "WidowsAcre", "Saltmarsh" }, { "FortVesper", "Font4" }, { "Watchtower", "FortVesper" },
}
-- where the ship can put the party ashore
R.Landings = {
	{ "the west stair", -1600, 200 }, { "the drowned coast", -420, 1540 }, { "the southern strand", 700, 1500 }, { "the golden shore", 1660, 60 }, { "the north cliffs", -120, -1560 }, { "the wrecks", 1500, 860 },
}
R.Mountains = { -- x, z, reach, height
	{ -1330, -960, 640, 250 }, { 1240, -1120, 560, 230 }, { 60, -1560, 420, 130 }, { 640, -400, 260, 110 }, { -1640, -300, 330, 150 }, { -120, 300, 0, 0 }, { 760, 1480, 280, 90 }, { -860, -420, 240, 120 }, { 1560, -420, 300, 120 },
}

-- the sea's moods: one of these, or none, each run. Inside its circle land, foes and places are different
R.Shifts = {
	Frost = { title = "THE WHITE TEETH", line = "Snow lies on everything. The peaks of the north-west have grown teeth", color = rgb(190, 226, 255), x = -1300, z = -960, r = 520,
		poi = { Summit = P("major", "THE WHITE TEETH", -1240, -930, 90, 292, { tier = 3, elite = "FrostCaptain", boon = true, mobs = { "Knight", "Knight", "Knight", "Archer", "Archer", "Brute" } }) },
		roads = { { "Summit", "Watchtower" }, { "Summit", "Font4" } } },
	Ember = { title = "THE EMBER MAW", line = "The forests are ash. The north-east has split open and burns", color = rgb(255, 122, 56), x = 1250, z = -1070, r = 520,
		poi = { Maw = P("major", "THE EMBER MAW", 1250, -1070, 180, 44, { tier = 3, elite = "EmberBrute", boon = true, mobs = { "Brute", "Brute", "Knight", "Knight", "Cantor", "Cantor", "Husk", "Husk" } }) },
		roads = { { "Maw", "Gravewatch" }, { "Maw", "Font3" } } },
	Rot = { title = "THE BLIGHTED FEN", line = "Something red has grown over the island, and it is thickest in the south-west", color = rgb(226, 74, 92), x = -1150, z = 900, r = 540,
		poi = { Rotheart = P("major", "THE BLIGHTED FEN", -1270, 760, 120, 6, { tier = 3, elite = "RotKeeper", boon = true, mobs = { "Husk", "Husk", "Husk", "Husk", "Husk", "Cantor", "Cantor", "Brute" } }) },
		roads = { { "Rotheart", "Saltmarsh" }, { "Rotheart", "WidowsAcre" } } },
	City = { title = "THE DROWNED QUARTER", line = "The sea has been over everything. It left a city behind in the south-east", color = rgb(110, 226, 214), x = 1160, z = 760, r = 480,
		poi = { Quarter = P("major", "THE DROWNED QUARTER", 1130, 710, 200, 13, { tier = 3, elite = "OldHarpooner", boon = true, mobs = { "Knight", "Knight", "Knight", "Archer", "Archer", "Archer", "Harpooner", "Harpooner", "Cantor", "Husk" } }) },
		roads = { { "Quarter", "EastLea" }, { "Quarter", "Wreckers" }, { "Quarter", "Saltward" } } },
}
-- two more landmarks stand somewhere else on the island in each dream
local function extra(id, key, ...)
	local p = P("major", ...)
	p.extra = true
	R.Shifts[id].poi[key] = p
end
extra("Frost", "Fleet", "THE FROZEN FLEET", 100, 1550, 62, nil, { tier = 2, elite = "OldHarpooner", mobs = { "Harpooner", "Harpooner", "Archer", "Knight", "Husk", "Husk" } })
extra("Frost", "Ribs", "THE GIANT'S RIBS", 900, -250, 62, nil, { tier = 2, mobs = { "Brute", "Brute", "Knight", "Archer", "Archer" } })
extra("Ember", "Cinders", "CINDERWICK", -550, -1350, 66, nil, { tier = 2, elite = "Captain", mobs = { "Husk", "Husk", "Husk", "Knight", "Knight", "Cantor" } })
extra("Ember", "Forge", "THE FORGE OF ASH", 1000, 1150, 60, nil, { tier = 2, elite = "Gatebreaker", mobs = { "Brute", "Knight", "Knight", "Husk", "Husk" } })
extra("Rot", "Capwood", "THE CAPWOOD", 1200, 400, 66, nil, { tier = 2, mobs = { "Husk", "Husk", "Husk", "Husk", "Cantor", "Brute" } })
extra("Rot", "Heart", "THE SLEEPING HEART", 550, -1200, 58, nil, { tier = 2, elite = "Sealkeeper", mobs = { "Cantor", "Cantor", "Husk", "Husk", "Husk" } })
extra("City", "Orrery", "THE TIDE CLOCK", 450, -1150, 58, nil, { tier = 2, elite = "Choirmaster", mobs = { "Cantor", "Cantor", "Knight", "Knight", "Archer" } })
extra("City", "Gate", "THE LAST GATE", -900, 600, 62, nil, { tier = 2, elite = "Castellan", mobs = { "Knight", "Knight", "Knight", "Archer", "Archer" } })

-- how the whole island looks in each dream. ground: terrain colours. pine/gold/dead/stone: what stands on it. foe: what its people are stained with
R.Shifts.Frost.boon = { stat = "might", v = 0.2, name = "The White Hand", desc = "You strike 20% harder for the rest of the dream" }
R.Shifts.Ember.boon = { forge = true, name = "The Maw's Temper", desc = "Your weapon has been remade as fine as weapons get" }
R.Shifts.Rot.boon = { stat = "hp", v = 0.3, name = "Red Nectar", desc = "30% more health for the rest of the dream" }
R.Shifts.City.boon = { stat = "stand", v = 1, name = "The Drowned Promise", desc = "Once a day, a killing blow leaves you standing" }
R.Shifts.Frost.dream = "THE WHITE DREAM"
R.Shifts.Ember.dream = "THE BURNING DREAM"
R.Shifts.Rot.dream = "THE RED DREAM"
R.Shifts.City.dream = "THE DROWNED DREAM"
R.Calm = { Grass = rgb(136, 140, 92), LeafyGrass = rgb(118, 126, 88), Ground = rgb(158, 138, 108), Mud = rgb(112, 100, 82) } -- the ground when no dream is on it
R.Shifts.Frost.look = {
	ground = { Grass = rgb(206, 218, 232), LeafyGrass = rgb(186, 202, 222), Ground = rgb(150, 154, 170), Rock = rgb(108, 118, 142), Slate = rgb(92, 102, 128), Sand = rgb(196, 208, 224), Mud = rgb(122, 130, 148), Cobblestone = rgb(158, 166, 182), Snow = rgb(228, 236, 246), Salt = rgb(214, 224, 238), Limestone = rgb(196, 210, 230) },
	swap = { { "Grass", "Salt" }, { "LeafyGrass", "Limestone" } }, -- real snow, not white grass
	pine = { rgb(206, 220, 238), rgb(178, 198, 224), rgb(74, 98, 124) }, gold = { rgb(214, 226, 240), rgb(160, 188, 220) }, dead = rgb(120, 128, 150), stone = rgb(176, 192, 216), foe = rgb(150, 186, 226),
	air = rgb(176, 192, 220), decay = rgb(120, 140, 186), cl = rgb(176, 188, 214), tint = rgb(236, 243, 255), sat = -0.16, haze = 2.4, den = 0.38, k = 0.7, weather = "snow",
}
R.Shifts.Ember.look = {
	ground = { Grass = rgb(126, 108, 92), LeafyGrass = rgb(116, 108, 92), Ground = rgb(150, 118, 100), Rock = rgb(92, 78, 80), Slate = rgb(80, 68, 74), Sand = rgb(112, 88, 76), Mud = rgb(84, 68, 62), Cobblestone = rgb(96, 80, 74), Snow = rgb(120, 110, 110), Salt = rgb(132, 114, 108), Limestone = rgb(98, 82, 80) },
	swap = { { "Grass", "Salt" } },
	pine = { rgb(40, 34, 36), rgb(52, 42, 42), rgb(122, 44, 28) }, gold = { rgb(222, 88, 34), rgb(244, 128, 48) }, dead = rgb(38, 32, 34), stone = rgb(70, 58, 62), foe = rgb(150, 62, 40),
	air = rgb(150, 98, 72), decay = rgb(108, 46, 32), cl = rgb(92, 66, 60), tint = rgb(255, 232, 214), sat = 0.02, haze = 2.6, den = 0.38, k = 0.75, weather = "ash",
}
R.Shifts.Rot.look = {
	swap = { { "LeafyGrass", "Salt" } }, -- the leafy ground has violet flecks no colour can hide
	ground = { Grass = rgb(142, 120, 86), LeafyGrass = rgb(142, 110, 78), Salt = rgb(142, 106, 80), Ground = rgb(150, 126, 104), Rock = rgb(88, 80, 80), Slate = rgb(74, 66, 70), Sand = rgb(164, 138, 116), Mud = rgb(104, 80, 70), Cobblestone = rgb(122, 110, 102), Snow = rgb(196, 182, 178) },
	pine = { rgb(126, 56, 42), rgb(92, 48, 42), rgb(64, 54, 50) }, gold = { rgb(196, 104, 78), rgb(168, 72, 62) }, dead = rgb(84, 62, 60), stone = rgb(108, 98, 96), foe = rgb(150, 46, 62),
	air = rgb(158, 118, 106), decay = rgb(98, 52, 54), cl = rgb(112, 88, 88), tint = rgb(255, 238, 228), sat = -0.04, haze = 2.8, den = 0.4, k = 0.6, weather = "spore",
}
R.Shifts.City.look = {
	ground = { Grass = rgb(122, 146, 130), LeafyGrass = rgb(104, 124, 112), Ground = rgb(142, 152, 144), Rock = rgb(66, 88, 102), Slate = rgb(54, 74, 92), Sand = rgb(160, 188, 178), Mud = rgb(84, 108, 110), Cobblestone = rgb(120, 142, 142), Snow = rgb(186, 220, 222) },
	pine = { rgb(38, 78, 84), rgb(54, 98, 96), rgb(62, 76, 88) }, gold = { rgb(110, 226, 214), rgb(196, 120, 190) }, dead = rgb(150, 178, 180), stone = rgb(88, 120, 128), foe = rgb(60, 150, 156),
	air = rgb(116, 144, 144), decay = rgb(46, 70, 88), cl = rgb(84, 106, 112), tint = rgb(236, 250, 248), sat = -0.08, haze = 2.8, den = 0.42, k = 0.72, weather = "mist",
}
R.Shifts.City.poi.Quarter.lair = Vector3.new(0, 1, 12)
R.Shifts.City.poi.Quarter.spots = { Vector3.new(74, 1, 0), Vector3.new(-74, 1, 0), Vector3.new(0, 1, 84), Vector3.new(0, 1, 120), Vector3.new(0, 1, -92), Vector3.new(116, 1, 0), Vector3.new(-122, 1, 0), Vector3.new(30, 1, 30), Vector3.new(-30, 1, 30), Vector3.new(0, 1, 50) }
R.Shifts.Frost.poi.Summit.lair = Vector3.new(0, 1, 10)
R.ShiftOrder = { "Frost", "Ember", "Rot", "City" }

-- every place that exists while a given shift is active: small places inside its circle are swallowed
function R.active(shift)
	local s = R.Shifts[shift or ""]
	if not s then
		return R.POI
	end
	local out = {}
	for id, p in R.POI do
		if p.big or p.kind == "field" or (p.x - s.x) ^ 2 + (p.z - s.z) ^ 2 > (s.r * 0.92) ^ 2 then
			out[id] = p
		end
	end
	for id, p in s.poi do
		out[id] = p
	end
	return out
end
return R
