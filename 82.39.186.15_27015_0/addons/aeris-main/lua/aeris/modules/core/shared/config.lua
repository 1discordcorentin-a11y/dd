-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/config.lua
Aeris.Config = Aeris.Config or {}

Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

Aeris.Config.PokemonTypes = {
	["fire"] = {
		name = "Feu",
		color1 = Color(255, 141, 40),
		color2 = Color(255, 56, 60),
	},
	["water"] = {
		name = "Eau",
		color1 = Color(28, 184, 247),
		color2 = Color(19, 113, 220),
	},
	["plant"] = {
		name = "Plante",
		color1 = Color(126, 211, 33),
		color2 = Color(86, 158, 27),
	},
	["electrik"] = {
		name = "Electrik",
		color1 = Color(255, 214, 0),
		color2 = Color(255, 171, 0),
	},
	["ice"] = {
		name = "Glace",
		color1 = Color(123, 208, 197),
		color2 = Color(99, 174, 1645),
	},
	["insect"] = {
		name = "Insecte",
		color1 = Color(152, 191, 46),
		color2 = Color(103, 133, 20),
	},
	["fairy"] = {
		name = "Fée",
		color1 = Color(233, 149, 224),
		color2 = Color(137, 83, 131),
	},
	["rock"] = {
		name = "Rock",
		color1 = Color(208, 197, 141),
		color2 = Color(159, 151, 110),
	},
	["air"] = {
		name = "Vol",
		color1 = Color(159, 185, 233),
		color2 = Color(112, 132, 168),
	},
	["ground"] = {
		name = "Sol",
		color1 = Color(217, 122, 76),
		color2 = Color(147, 91, 64),
	},
	["dark"] = {
		name = "Ténèbres",
		color1 = Color(88, 87, 98),
		color2 = Color(48, 47, 61),
	},
	["dragon"] = {
		name = "Dragon",
		color1 = Color(4, 121, 192),
		color2 = Color(25, 79, 112),
	},
	["steel"] = {
		name = "Acier",
		color1 = Color(81, 137, 155),
		color2 = Color(49, 87, 99),
	},
	["ghost"] = {
		name = "Spectre",
		color1 = Color(91, 106, 179),
		color2 = Color(69, 79, 129),
	},
	["fight"] = {
		name = "Combat",
		color1 = Color(204, 64, 92),
		color2 = Color(116, 38, 53),
	},
	["psychic"] = {
		name = "Psychique",
		color1 = Color(238, 115, 114),
		color2 = Color(121, 62, 61),
	},
	["poison"] = {
		name = "Poison",
		color1 = Color(167, 97, 197),
		color2 = Color(115, 63, 136),
	},
	["neutral"] = {
		name = "Neutre",
		color1 = Color(139, 139, 139),
		color2 = Color(85, 85, 85),
	},
}

Aeris.Config.AdminRanks = {
	["superadmin"] = true,
}

Aeris.Config.StaffRanks = {
	["superadmin"] = true,
	["moderateur"] = true,
	["animateur"] = true,
}

