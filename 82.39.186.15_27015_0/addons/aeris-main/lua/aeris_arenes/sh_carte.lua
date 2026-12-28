-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/sh_carte.lua
AerisArenes.ROOMS = {
	combat = {mins = Vector(-16200, -16200, -16132), maxs = Vector(728, -11072, -9492)},
	eau = {mins = Vector(-16200, -10960, -12190), maxs = Vector(-8322, -5932, -9492)},
	feu = {mins = Vector(-8200, -10960, -11240), maxs = Vector(-2372, -8232, -9492)},
	plante = {mins = Vector(-16200, -5800, -12925), maxs = Vector(136, -1532, -9492)},
	glace = {mins = Vector(800, -16200, -16320), maxs = Vector(13878, -10572, -9492)},
	roche = {mins = Vector(800, -10500, -16320), maxs = Vector(13878, -4872, -9492)},
	spectre = {mins = Vector(-16200, -1300, -16132), maxs = Vector(728, 3828, -9492)},
	fee = {mins = Vector(9320, -4700, -11320), maxs = Vector(12298, -1672, -9492)},
	salle_1 = {mins = Vector(-16200, 4200, -14100), maxs = Vector(600, 16200, -9492), build = true},
	salle_2 = {mins = Vector(800, 4800, -16000), maxs = Vector(16200, 16200, -9492), build = true},
	stade = {mins = Vector(800, -4800, -12867), maxs = Vector(9058, 4538, -9492)},
}

AerisArenes.BUILD_SPAWNS = {
	Vector(-7800, 4600, -14060),
	Vector(8500, 5200, -15960),
}

AerisArenes.PORTALS = {
	glace = {
		kind = "game",
		game = "glace",
		pos = Vector(5185, 9018, -7583),
		exit = Vector(5023, 8968, -7583),
		angles = Angle(0, -163, 0),
	},
	roche = {
		kind = "game",
		game = "roche",
		pos = Vector(5682, -9199, -7623),
		exit = Vector(5755, -9045, -7623),
		angles = Angle(0, 65, 0),
	},
	plante = {
		kind = "game",
		game = "plante",
		pos = Vector(-4892, -9281, -7994),
		exit = Vector(-4979, -9135, -7994),
		angles = Angle(0, 121, 0),
	},
	feu = {
		kind = "game",
		game = "feu",
		pos = Vector(-5712, 8223, -2373),
		exit = Vector(-5569, 8130, -2373),
		angles = Angle(0, -33, 0),
	},
	eau = {
		kind = "game",
		game = "eau",
		pos = Vector(-4566, -9580, -2898),
		exit = Vector(-4487, -9430, -2898),
		angles = Angle(0, 62, 0),
	},
	combat = {
		kind = "game",
		game = "combat",
		pos = Vector(5515, -9901, -2619),
		exit = Vector(5660, -9812, -2619),
		angles = Angle(0, 31, 0),
	},
	port_nenuphar = {
		kind = "travel",
		to = "port_azur",
		pos = Vector(-11184, -11408, -8096),
		exit = Vector(-11024, -11248, -8062),
		angles = Angle(0, 45, 0),
	},
	port_azur = {
		kind = "travel",
		to = "port_nenuphar",
		pos = Vector(-12083, -11768, -2918),
		exit = Vector(-11920, -11888, -2910),
		angles = Angle(0, 45, 0),
	},
	coin_glace = {
		kind = "travel",
		to = "coin_volcan",
		pos = Vector(-11888, 11728, -7627),
		exit = Vector(-11888, 11536, -7605),
		angles = Angle(0, -90, 0),
	},
	coin_volcan = {
		kind = "travel",
		to = "coin_glace",
		pos = Vector(-11440, 11920, -2308),
		exit = Vector(-11344, 12048, -2299),
		angles = Angle(0, 53, 0),
	},
	coin_roche = {
		kind = "travel",
		to = "coin_desert",
		pos = Vector(11248, -10576, -7152),
		exit = Vector(11120, -10448, -7144),
		angles = Angle(0, 135, 0),
	},
	coin_desert = {
		kind = "travel",
		to = "coin_roche",
		pos = Vector(11152, -10288, -2308),
		exit = Vector(11056, -10128, -2300),
		angles = Angle(0, 121, 0),
	},
	--[[ étage 3 désactivé
	spectre = {
		kind = "game",
		game = "spectre",
		pos = Vector(7600, -2881, 10916),
		exit = Vector(7600, -3051, 10916),
		angles = Angle(0, -90, 0),
	},
	]]
	--[[ étage 3 désactivé
	fee = {
		kind = "game",
		game = "fee",
		pos = Vector(0, 9595, 11836),
		exit = Vector(0, 9425, 11836),
		angles = Angle(0, -90, 0),
	},
	]]
	--[[ étage 3 désactivé
	arche_marais = {
		kind = "travel",
		to = "ville_marais",
		pos = Vector(-12176, -12368, -2918),
		exit = Vector(-12304, -12272, -2910),
		angles = Angle(0, 143, 0),
	},
	]]
	--[[ étage 3 désactivé
	ville_marais = {
		kind = "travel",
		to = "arche_marais",
		pos = Vector(-13296, -13680, 10523),
		exit = Vector(-13296, -13488, 10520),
		angles = Angle(0, 90, 0),
	},
	]]
	--[[ étage 3 désactivé
	arche_foret = {
		kind = "travel",
		to = "ville_foret",
		pos = Vector(11280, -10640, -2308),
		exit = Vector(11152, -10512, -2300),
		angles = Angle(0, 135, 0),
	},
	]]
	--[[ étage 3 désactivé
	ville_foret = {
		kind = "travel",
		to = "arche_foret",
		pos = Vector(-8976, 10096, 12091),
		exit = Vector(-8848, 9936, 12094),
		angles = Angle(0, -51, 0),
	},
	]]
	--[[ étage 3 désactivé
	arche_spectre = {
		kind = "travel",
		to = "ville_spectre",
		pos = Vector(-11792, 11792, -2310),
		exit = Vector(-11728, 11632, -2301),
		angles = Angle(0, -68, 0),
	},
	]]
	--[[ étage 3 désactivé
	ville_spectre = {
		kind = "travel",
		to = "arche_spectre",
		pos = Vector(7728, -13424, 10700),
		exit = Vector(7536, -13392, 10711),
		angles = Angle(0, 171, 0),
	},
	]]
	--[[ TP central désactivé
	stade = {
		kind = "stadium",
		pos = Vector(0, -1200, -7887),
		exit = Vector(0, -1030, -7887),
		angles = Angle(0, 90, 0),
	},
	]]
	sortie_1 = {kind = "exit", pos = Vector(8804, -135, -12778)},
	sortie_2 = {kind = "exit", pos = Vector(1032, -124, -12778)},
}

AerisArenes.SQUARE = {exit = Vector(0, -1030, -7887), angles = Angle(0, 90, 0)}

AerisArenes.STADIUM_SPAWNS = {
	{pos = Vector(8544, -135, -12775), angles = Angle(0, 180, 0)},
	{pos = Vector(1292, -124, -12775), angles = Angle(0, 0, 0)},
}

AerisArenes.LAKE = {
	start = Vector(-9158, -8744, -8091.67),
	buoys = {
		nage = Vector(-9331, -8767, -8166),
		saut = Vector(-9056, -8886, -8166),
	},
	nage = {
		{pos = Vector(-9714, -8820, -8202), radius = 170, height = 160},
		{pos = Vector(-10469, -9105, -8202), radius = 170, height = 160},
		{pos = Vector(-10848, -9728, -8202), radius = 170, height = 160},
		{pos = Vector(-10595, -10769, -8202), radius = 170, height = 160},
		{pos = Vector(-9866, -11289, -8202), radius = 170, height = 160},
		{pos = Vector(-8864, -11123, -8202), radius = 170, height = 160},
		{pos = Vector(-8887, -10105, -8202), radius = 170, height = 160},
		{pos = Vector(-8946, -9439, -8202), radius = 170, height = 160},
	},
	saut = {
		{pos = Vector(-8543, -9726, -8178), radius = 120, height = 90},
		{pos = Vector(-8818, -10625, -8178), radius = 120, height = 90},
		{pos = Vector(-9886, -10899, -8179), radius = 120, height = 90},
		{pos = Vector(-10426, -10213, -8190), radius = 120, height = 90},
		{pos = Vector(-10190, -9635, -8179), radius = 120, height = 90},
		{pos = Vector(-9700, -10000, -8170), radius = 380, height = 60},
	},
}

if AerisArenes.CITY then
	AerisArenes.SQUARE = {exit = AerisArenes.CITY.Spawn.pos, angles = AerisArenes.CITY.Spawn.angles}
	for name, portal in pairs(AerisArenes.PORTALS) do
		if portal.kind == "travel" then AerisArenes.PORTALS[name] = nil end
	end
end

