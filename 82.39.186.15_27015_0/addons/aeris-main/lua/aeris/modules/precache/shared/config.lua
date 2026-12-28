-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/precache/shared/config.lua
Aeris.Precache.Config = Aeris.Precache.Config or {}

local CFG = Aeris.Precache.Config

CFG.Enabled = true
CFG.AllowSkip = true

CFG.FrameBudget = 0.012
CFG.UnfocusedBudget = 0.04
CFG.DoneDelay = 5

CFG.Tips = {
	"Appuyez sur F4 pour ouvrir votre collection de Pokémon.",
	"Rejoignez le Discord pour suivre les mises à jour du serveur.",
	"La capture d'un Pokémon sauvage se fait avec son accord.",
	"Revendez les Pokémon pêchés au marchand pour gagner de l'argent."
}
CFG.TipInterval = 6

CFG.SkippedDirs = {
	["materials/aeris/map"] = true
}

CFG.Categories = {
	{
		id = "models",
		name = "Modèles",
		icon = "model",
		weight = 0.02,
		extensions = {mdl = true},
		roots = {
			"models/aeris/chests",
			"models/aeris/createur_za",
			"models/aeris/dresseur/custom",
			"models/aeris/dresseur/homme/tenue",
			"models/aeris/dresseur/femme/tenue",
			"models/player",
			"models/loeve",
			"models/craphead_scripts",
			"models/daichi",
			"models/sog_attack"
		},
		files = {
			"models/nasss_stuff_kojin008.mdl"
		}
	},
	{
		id = "sounds",
		name = "Sons",
		icon = "sound",
		weight = 0.02,
		extensions = {wav = true, mp3 = true, ogg = true},
		roots = {
			"sound/aeris"
		},
		files = {}
	},
	{
		id = "materials",
		name = "Matériaux",
		icon = "material",
		weight = 1,
		extensions = {png = true},
		roots = {
			"materials/aeris"
		},
		files = {}
	},
	{
		id = "particles",
		name = "Particules",
		icon = "particle",
		weight = 0.02,
		extensions = {},
		roots = {},
		files = {}
	},
	{
		id = "attacks",
		name = "Attaques",
		icon = "attack",
		weight = 300,
		extensions = {},
		roots = {},
		files = {}
	}
}

CFG.Materials = {
	model = "aeris/precache/model.png",
	sound = "aeris/precache/sound.png",
	material = "aeris/precache/material.png",
	particle = "aeris/precache/particle.png",
	attack = "aeris/stats/icons/attack.png",
	tip = "aeris/precache/tip.png",
	check = "aeris/precache/check.png",
	pokeball = "aeris/precache/pokeball.png"
}

CFG.Colors = {
	gradientTop = Color(91, 187, 246),
	gradientBottom = Color(25, 128, 244),
	panel = Color(231, 242, 253),
	panelBorder = Color(92, 177, 253),
	card = Color(254, 254, 254),
	cardBorder = Color(0, 0, 0, 26),
	track = Color(228, 238, 253),
	brand = Color(28, 123, 236),
	brandStrong = Color(36, 103, 249),
	cyan = Color(0, 192, 232),
	link = Color(22, 119, 242),
	ink = Color(11, 34, 82),
	text = Color(24, 40, 59),
	textMenu = Color(14, 40, 80),
	shadow = Color(0, 0, 0, 64),
	buttonBorder = Color(0, 0, 0, 51),
	white = Color(255, 255, 255)
}

