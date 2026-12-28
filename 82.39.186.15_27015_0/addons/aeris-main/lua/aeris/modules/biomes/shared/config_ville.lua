-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/biomes/shared/config_ville.lua
if not AerisArenes.CITY then return end

Aeris.Biomes.Config.City = {
	Leaves = {
		Rate = 7,
		Life = 11,
		Kinds = {
			{material = "aeris/biomes/ville_petale", size = 2.6, color = Color(255, 206, 222)},
			{material = "aeris/biomes/ville_petale", size = 2.2, color = Color(255, 236, 242)},
			{material = "aeris/biomes/ville_feuille", size = 3.6, color = Color(150, 186, 84)},
			{material = "aeris/biomes/ville_feuille", size = 3.8, color = Color(226, 178, 78)}
		}
	},
	Smoke = {Rate = 2.6, Life = 8, Distance = 4200, Max = 7},
	Fountains = {
		["models/aeris/ville/fontaine_grande.mdl"] = {
			curtains = {
				{radius = 88, top = 102, reach = 20, bottom = 23, density = 10},
				{radius = 51, top = 155, reach = 16, bottom = 100, density = 6}
			},
			mist = {radius = 104, height = 26, rate = 9},
			jet = {height = 214, speed = 78, rate = 16},
			volume = 0.55
		},
		["models/aeris/ville/fontaine_murale.mdl"] = {
			curtains = {},
			mist = {radius = 26, height = 18, rate = 3},
			volume = 0.25
		}
	},
	FountainDistance = 2600,
	FountainSound = "sound/ambient/water/water_flow_loop1.wav",
	Loops = {
		{building = "casino", offset = Vector(560, 0, 120), path = "sound/aeris/music/basique/poke_game_corner.mp3",
			volume = 0.28, near = 160, far = 1500},
		{building = "cafe_bistrot", offset = Vector(200, 0, 80), path = "sound/ambient/voices/appartments_crowd_loop1.wav",
			volume = 0.22, near = 120, far = 900}
	},
	Bell = {
		sounds = {"ambient/misc/brass_bell_c.wav", "ambient/misc/brass_bell_e.wav"},
		pos = Vector(-1279, 1760, 7300),
		volume = 0.4,
		gap = 1.6
	},
	Flags = {
		Towers = {["models/aeris/ville/plateau/rempart_tour.mdl"] = Vector(0, 0, 580)},
		Distance = 7500,
		Pole = 150,
		Width = 150,
		Height = 74,
		Columns = 8,
		Colors = {
			Color(66, 118, 196), Color(190, 58, 56), Color(74, 148, 92), Color(226, 164, 60), Color(134, 88, 172)
		}
	},
	Pigeons = {
		Flocks = 3,
		PerFlock = 6,
		MinDistance = 380,
		KeepDistance = 1300,
		ScareDistance = 190,
		Spread = 75,
		FlightSpeed = 330,
		RoofHeight = 1100,
		LoopRadius = 430,
		NightLimit = 0.55
	},
	Obstacles = {
		["models/aeris/ville/arbre_dore.mdl"] = {Vector(-138, -134, 0), Vector(157, 146, 317)},
		["models/aeris/ville/arbre_platane.mdl"] = {Vector(-182, -154, 0), Vector(165, 154, 367)},
		["models/aeris/ville/arbre_tilleul.mdl"] = {Vector(-127, -128, 0), Vector(131, 143, 304)},
		["models/aeris/ville/guirlande.mdl"] = {Vector(-2, -122, 0), Vector(2, 122, 184)},
		["models/aeris/ville/terrasse.mdl"] = {Vector(-74, -74, 0), Vector(74, 74, 108)},
		["models/aeris/ville/lieux/bistrot_parasol.mdl"] = {Vector(-62, -62, 0), Vector(62, 62, 121)},
		["models/aeris/ville/kiosque_musique.mdl"] = {Vector(-167, -159, 0), Vector(200, 171, 300)},
		["models/aeris/ville/mairie.mdl"] = {Vector(-288, -583, 0), Vector(328, 583, 902)},
		["models/aeris/ville/ecole.mdl"] = {Vector(-230, -435, 0), Vector(232, 435, 710)},
		["models/aeris/ville/lieux/casino_toit.mdl"] = {Vector(-496, -582, 0), Vector(419, 582, 930)}
	},
	Circles = {
		{pos = Vector(0, 0, 7350), radius = 760, count = 6},
		{pos = Vector(3000, 4200, 7250), radius = 620, count = 5},
		{pos = Vector(-3400, 3900, 8000), radius = 680, count = 5},
		{pos = Vector(0, -4800, 7400), radius = 640, count = 5}
	}
}

