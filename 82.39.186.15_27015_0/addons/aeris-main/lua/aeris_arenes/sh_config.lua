-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/sh_config.lua
local SUPPORTED_MAPS = {
	test1_trois_biomes_v10 = true,
	test1_trois_biomes_v11 = true,
	test1_trois_biomes_v12 = true,
	rp_aeris_v1 = true,
	rp_aeris_v2 = true,
}
local TYPE_ICONS = "aeris/hud/types/icons_arena/"
local TRAVEL_ICONS = "aeris/minimap/blips/tp_"
local currentMap = game.GetMap()

AerisArenes.MAP = SUPPORTED_MAPS[currentMap] and currentMap or "rp_aeris_v1"

AerisArenes.GAMES = {
	glace = {label = "Arène Glace", icon = TYPE_ICONS .. "ice.png", color = Color(150, 215, 255)},
	roche = {label = "Arène Roche", icon = TYPE_ICONS .. "rock.png", color = Color(205, 170, 120)},
	plante = {label = "Arène Plante", icon = TYPE_ICONS .. "plant.png", color = Color(120, 215, 110), exclusive = true, trainerOnly = true},
	feu = {label = "Arène Feu", icon = TYPE_ICONS .. "fire.png", color = Color(255, 130, 70), exclusive = true, strips = true},
	eau = {label = "Arène Eau", icon = TYPE_ICONS .. "water.png", color = Color(90, 165, 255), exclusive = true},
	combat = {label = "Arène Combat", icon = TYPE_ICONS .. "fight.png", color = Color(240, 110, 90), exclusive = true},
	spectre = {label = "Arène Spectre", icon = TYPE_ICONS .. "ghost.png", color = Color(165, 120, 235), exclusive = true},
	fee = {label = "Arène Fée", icon = TYPE_ICONS .. "fairy.png", color = Color(255, 150, 210)},
}
AerisArenes.STADIUM = {label = "Stade de combat", icon = TYPE_ICONS .. "neutral.png", color = Color(255, 215, 110)}
AerisArenes.TRAVELS = {
	port_azur = {label = "Vers l'Île Secrète", icon = TRAVEL_ICONS .. "ile_secrete.png", action = "Monter", color = Color(110, 215, 255)},
	port_nenuphar = {label = "Vers la Plaine", icon = TRAVEL_ICONS .. "plaine.png", action = "Redescendre", color = Color(120, 215, 110)},
	coin_glace = {label = "Vers les Neiges", icon = TRAVEL_ICONS .. "neiges.png", action = "Redescendre", color = Color(150, 215, 255)},
	coin_volcan = {label = "Vers les Sources Fumantes", icon = TRAVEL_ICONS .. "sources.png", action = "Monter", color = Color(255, 125, 70)},
	coin_roche = {label = "Vers la Caverne d'Or", icon = TRAVEL_ICONS .. "caverne.png", action = "Redescendre", color = Color(205, 170, 120)},
	coin_desert = {label = "Vers le Temple Oublié", icon = TRAVEL_ICONS .. "temple.png", action = "Monter", color = Color(240, 200, 120)},
	ville_marais = {label = "Vers le Marais", icon = TRAVEL_ICONS .. "marais.png", action = "Franchir l'arche", color = Color(120, 230, 170)},
	ville_foret = {label = "Vers la Forêt Féerique", icon = TRAVEL_ICONS .. "foret.png", action = "Franchir l'arche", color = Color(150, 130, 255)},
	ville_spectre = {label = "Vers les Terres Spectrales", icon = TRAVEL_ICONS .. "spectre.png", action = "Franchir l'arche", color = Color(180, 120, 255)},
	arche_marais = {label = "Vers l'Île Secrète", icon = TRAVEL_ICONS .. "ile_secrete.png", action = "Redescendre", color = Color(110, 215, 255)},
	arche_foret = {label = "Vers le Temple Oublié", icon = TRAVEL_ICONS .. "temple.png", action = "Redescendre", color = Color(240, 200, 120)},
	arche_spectre = {label = "Vers les Sources Fumantes", icon = TRAVEL_ICONS .. "sources.png", action = "Redescendre", color = Color(255, 125, 70)},
}
AerisArenes.EXIT = {label = "Sortie du stade", icon = TYPE_ICONS .. "neutral.png", color = Color(28, 123, 236)}

AerisArenes.LAKE_COURSES = {
	nage = {
		id = 1,
		label = "Course du lac",
		icon = TYPE_ICONS .. "water.png",
		action = "Nager de balise en balise",
		rule = "passe les 8 balises lumineuses dans l'ordre, le plus vite possible.",
		pointLabel = "Balise",
		color = Color(95, 190, 255),
	},
	saut = {
		id = 2,
		label = "Saut des nénuphars",
		icon = TYPE_ICONS .. "plant.png",
		action = "Sauter jusqu'à l'île",
		rule = "rejoins l'île sans toucher l'eau.",
		pointLabel = "Étape",
		color = Color(150, 230, 120),
		dry = true,
	},
}
AerisArenes.LAKE_BOARD_SIZE = 5
AerisArenes.LAKE_TIME_LIMIT = 360

AerisArenes.USE_RANGE = 130
AerisArenes.COVER_TIME = 0.45
AerisArenes.REVEAL_TIME = 2.35
AerisArenes.TIME_LIMIT = 900

AerisArenes.BUILD_RANKS = {
	animateur = true,
	builder = true,
}

