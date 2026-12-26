-- oink.industries
-- lua source: addons/lbdh_neige/lua/lbdh_neige/sh_config.lua
-- LBDH Neige : réglages partagés (serveur + clients)
-- Les textures enneigées (materials/lbdh_neige/) sont posées par chaque client sur les
-- matériaux de la carte listés ici (voir cl_neige.lua).

LBDH_Neige = LBDH_Neige or {}
local N = LBDH_Neige

-- Niveaux réglés par le staff (!neige) ou la console serveur (lbdh_neige 0-3)
N.NIVEAU_AUCUN = 0
N.NIVEAU_SOL = 1
N.NIVEAU_NEIGE = 2
N.NIVEAU_TEMPETE = 3

N.Libelles = {
	[0] = "pas de neige",
	[1] = "sol enneigé, sans chute de neige",
	[2] = "chute de neige",
	[3] = "tempête de neige",
}

N.MotsNiveaux = {
	["0"] = 0, off = 0, non = 0, aucune = 0, stop = 0,
	["1"] = 1, sol = 1,
	["2"] = 2, on = 2, oui = 2, neige = 2, normal = 2, normale = 2,
	["3"] = 3, tempete = 3, ["tempête"] = 3, blizzard = 3, fort = 3, forte = 3,
}

-- Teintes appliquées aux modèles de végétation ($color2) quand le sol est enneigé
N.TeinteFeuillage = Vector(2.0, 1.7, 2.6)
N.TeinteEcorce = Vector(1.3, 1.3, 1.45)
N.TeinteDetail = Vector(1.9, 1.65, 2.4)
-- Blé et maïs des champs : teinte forte, les épis paraissent couverts de neige
N.TeinteChamps = Vector(3.4, 3.1, 4.2)
N.MotifChamps = { "grain", "corn", "wheat" }

-- Brouillard par niveau (nil = celui de la carte)
N.Brouillard = {
	[2] = { debut = 1500, fin = 8000, densite = 0.8, couleur = Color(178, 186, 198) },
	[3] = { debut = 150, fin = 3000, densite = 0.95, couleur = Color(198, 203, 211) },
}

-- Chute de neige par niveau : flocons par seconde (qualité « normale »), vitesse de chute, vent
N.Chute = {
	[2] = { debit = 110, chuteMin = 70, chuteMax = 110, vent = Vector(16, 9, 0), turbulence = 14, tailleMin = 1.4, tailleMax = 2.8 },
	[3] = { debit = 300, chuteMin = 120, chuteMax = 185, vent = Vector(120, 60, 0), turbulence = 45, tailleMin = 1.6, tailleMax = 3.2 },
}

-- Textures enneigées : préparées à l'avance à partir des vraies textures de la carte,
-- avec une neige différente selon la zone (champs, prés, chemins, routes, rues, toits).
-- Fichiers dans materials/lbdh_neige/ (téléchargés une fois par les joueurs, environ 7 Mo).
local T = "lbdh_neige/"

-- Cartes prises en charge (préfixe du nom de carte)
-- sols : matériau → { paramètre = texture enneigée } ; toits : matériau → texture enneigée
N.Cartes = {
	rp_cavigny = {
		plafond = 1100, -- un peu sous le haut du monde (world_maxs z = 1134)

		sols = {
			-- base : terre, base2 : herbe des prés
			["dayux/grasslbdn1"] = { ["$basetexture"] = T .. "terre_dirtlbdn1", ["$basetexture2"] = T .. "pre_grasslbdn1" },
			-- champs labourés : neige dans les sillons
			["dayux/grasslbdn1_field"] = { ["$basetexture"] = T .. "champ_field1", ["$basetexture2"] = T .. "pre_grasslbdn1" },
			["dayux/grasslbdn1_road"] = { ["$basetexture"] = T .. "route_road1", ["$basetexture2"] = T .. "pre_grasslbdn1" },
			["nature/r_ah_blend_dirt4_road1_details"] = { ["$basetexture"] = T .. "terre_dirt4", ["$basetexture2"] = T .. "route_road1" },
			-- pavés : neige dans les joints
			["nature/blendstoneroad"] = { ["$basetexture"] = T .. "rue_pavement1", ["$basetexture2"] = T .. "route_road1" },
			["nature/ah_blend_pavement1_dirt1"] = { ["$basetexture"] = T .. "rue_pavement1", ["$basetexture2"] = T .. "terre_ahdirt1" },
			["nature/r_pavement1_highres"] = { ["$basetexture"] = T .. "rue_pavement1" },
			-- rues pavées du village
			["stone/stonestreet02a"] = { ["$basetexture"] = T .. "rue_stonestreet02a" },
			["stone/stonestreet02b"] = { ["$basetexture"] = T .. "rue_stonestreet02b" },
			["stone/v_stonestreet01b"] = { ["$basetexture"] = T .. "rue_vstonestreet01b" },
		},

		toits = {
			["tile/ah_slate_roof001"] = T .. "toit_ardoise",
			["tile/ah_slate_roof002"] = T .. "toit_ardoise",
			["stone/v_slateroof04"] = T .. "toit_ardoise",
			["custom/asph_shingles02_a"] = T .. "toit_asph",
			["metal/v_tinroofgray3"] = T .. "toit_tole",
			["tile/r_roof1"] = T .. "toit_tuiles",
			["de_tides/tides_roof_1"] = T .. "toit_tides",
			["building_template/roof_template001b"] = T .. "toit_ardoise",
			-- copies « cubemap » propres à la carte
			["maps/rp_cavigny_v1_5/tile/tileroof004a_-5311_11470_-1049"] = T .. "toit_tuiles_spi",
			["maps/rp_cavigny_v1_5/tile/tileroof002a_-5151_910_455"] = T .. "toit_tuiles_spi",
			["maps/rp_cavigny_v1_5/tile/tileroof002a_-100_-7153_448"] = T .. "toit_tuiles_spi",
			-- toits des maisons du village (modèles « propper » et props de bâtiments)
			["models/propper/gm_woking_v2_d/stone/v_slateroof04"] = T .. "toit_ardoise",
			["models/propper/rp_cavigny_v1_d2/building_template/roof_template001b"] = T .. "toit_ardoise",
			["models/propper/rp_cavigny_v1_d2/dayux/ah_slate_roof002"] = T .. "toit_ardoise",
			["models/propper/rp_cavigny_v1_d2/metal/metalroof006a"] = T .. "toit_tole",
			["models/propper/rp_cavigny_v1_d2/metal/v_tinroofgray3"] = T .. "toit_tole",
			["models/propper/rp_cavigny_v1_d2/props/rubberroof002a"] = T .. "toit_asph",
			["models/propper/rp_cavigny_v1_d2/stone/v_slateroof04"] = T .. "toit_ardoise",
			["models/propper/rp_cavigny_v1_d2/tile/ah_slate_roof001"] = T .. "toit_ardoise",
			["models/propper/rp_cavigny_v1_d2/tile/ah_slate_roof002"] = T .. "toit_ardoise",
			["models/propper/rp_cavigny_v1_d2/tile/r_roof1"] = T .. "toit_tuiles",
			["models/propper/rp_cavigny_v1_d2/tile/roof01a"] = T .. "toit_roof01a",
			["models/propper/rp_cavigny_v1_d2/tile/roofslate01a_spi"] = T .. "toit_ardoise_spi",
			["models/propper/rp_cavigny_v1_d2/tile/rooftile01a_spi"] = T .. "toit_tuiles_spi",
			["models/propper/rp_cavigny_v1_d2/tile/tileroof002a"] = T .. "toit_tuiles_spi",
			["models/propper/rp_cavigny_v1_d2/wood/ah_wooden_shake_roof001"] = T .. "toit_tides",
			["models/propper/rp_cavigny_v1_d2/wood/ah_wooden_shake_roof001_mossy"] = T .. "toit_tides",
			["models/propper/rp_cavigny_v1_d2/wood/shingles006"] = T .. "toit_tides",
			["models/propper/rp_cavigny_v1_d2/wood/wt_tides_rooffix2"] = T .. "toit_tides",
			["models/props/generated_prop/woodshingles002a"] = T .. "toit_tides",
			["models/props_buildings/ah_building_shake_roof001"] = T .. "toit_bois",
			["models/props_buildings/ah_building_metal_roof001"] = T .. "toit_tole",
			["models/props_exterior/tileroof004b"] = T .. "toit_tuiles_spi",
		},

		detail = "detail/detailsprites2",

		vegetation = {
			"models/props_foliage/ah_grass_512x512_001_flowers.mdl",
			"models/props_foliage/ah_grass_256x256_001_flowers.mdl",
			"models/props_foliage/ah_grass_512x1024_001.mdl",
			"models/props_fields/fields_512_v3.mdl",
			"models/props_fields/fields_512_line_v3.mdl",
			"models/props_foliage/hedgerow02_medium_exlong_ash01.mdl",
			"models/props_foliage/hedgerow02_medium_exlong_ash01_lbdn.mdl",
			"models/props_foliage/hedgerow02_medium_ash01.mdl",
			"models/props_foliage/hedgerow02_medium_exlong_poplar01.mdl",
			"models/props_foliage/hedgerow02_medium_exlong_poplar01a.mdl",
			"models/props_foliage/hedgerow02_medium_exlong_poplar01b.mdl",
			"models/props_foliage/hedgerow02_medium_exlong_poplar01_lbdn.mdl",
			"models/props_foliage/hedgerow02_medium_long_poplar01.mdl",
			"models/props_foliage/hedgerow02_medium_long_poplar01a.mdl",
			"models/props_foliage/hedgerow02_large.mdl",
			"models/props_foliage/hedgerow02_small.mdl",
			"models/props_foliage/hedgerow01_small-full.mdl",
			"models/props_foliage/hedgerow01_medium-bushy.mdl",
			"models/props_foliage/hedgerow_08.mdl",
			"models/props_foliage/r_wildhedge1.mdl",
			"models/props_foliage/r_wildhedge1_lbdn.mdl",
			"models/props_foliage/r_hedge4_s.mdl",
			"models/props_foliage/r_hedge4_l.mdl",
			"models/props_foliage/r_hedge4_m_long.mdl",
			"models/props_foliage/r_hedge4_m_exlong.mdl",
			"models/props_foliage/r_hedgerow_bush1.mdl",
			"models/props_foliage/ah_hedge_2048_tall_mix.mdl",
			"models/props_foliage/ah_domestic_hedge256.mdl",
			"models/props_foliage/ah_domestic_hedge128.mdl",
			"models/props_foliage/hedge_small.mdl",
			"models/props_foliage/shapedhedges_01.mdl",
			"models/props_foliage/low_bush01.mdl",
			"models/props_foliage/shrub_small.mdl",
			"models/props_foliage/ah_hawthorn_sm_static.mdl",
			"models/props_foliage/swamp_waterplant01.mdl",
			"models/props_foliage/small_cattails.mdl",
			"models/props_foliage/cattails.mdl",
			"models/props_foliage/ivy_01.mdl",
			"models/props_foliage/ah_ash_tree_lg.mdl",
			"models/props_foliage/ah_ash_tree_med.mdl",
			"models/props_foliage/ah_ash_tree001.mdl",
			"models/props_foliage/ah_ash_tree002.mdl",
			"models/props_foliage/ah_ash_tree_small001.mdl",
			"models/props_foliage/ah_ash_tree_cluster1.mdl",
			"models/props_foliage/ash01.mdl",
			"models/props_foliage/ash02.mdl",
			"models/props_foliage/ash03.mdl",
			"models/props_foliage/r_maple1.mdl",
			"models/props_foliage/rd_appletree01.mdl",
			"models/props_foliage/ac_appletree01.mdl",
			"models/props_foliage/appleorchard_small.mdl",
			"models/props_foliage/tree_poplar_01.mdl",
			"models/props_foliage/oak_tree01.mdl",
			"models/gm_forest/tree_oak1.mdl",
			"models/props_foliage/ah_medium_pine.mdl",
			"models/props_foliage/ah_large_pine.mdl",
			"models/props_foliage/ah_super_large_pine002.mdl",
			"models/props_foliage/tree_pine04.mdl",
			"models/props_foliage/tree_pine05.mdl",
			"models/props_foliage/tree_pine06.mdl",
			"models/props_foliage/tree_pine_large.mdl",
			"models/aoc_trees/pine01.mdl",
			"models/props/de_inferno/largebush01.mdl",
			"models/props/de_inferno/largebush03.mdl",
			"models/props/de_inferno/largebush04.mdl",
			"models/props/de_inferno/largebush05.mdl",
			"models/props/de_inferno/largebush06.mdl",
		},
	},
}

function N.ConfigCarte()
	local carte = string.lower(game.GetMap())

	for prefixe, cfg in pairs(N.Cartes) do
		if string.sub(carte, 1, #prefixe) == prefixe then
			return cfg
		end
	end
end

function N.Niveau()
	return GetGlobalInt("lbdh_neige", 0)
end

-- Ensemble des textures « enneigées » (sols + toits), en minuscules, pour les bruits de pas
local enneiges

local function TexturesEnneigees()
	if enneiges then return enneiges end
	enneiges = {}

	local cfg = N.ConfigCarte()
	if not cfg then return enneiges end

	for nom in pairs(cfg.sols) do
		enneiges[nom] = true
	end

	for nom in pairs(cfg.toits) do
		enneiges[nom] = true
	end

	return enneiges
end

-- Vrai si la trace touche un sol ou un toit enneigé (utilisé par lbdh_walking_sound)
function N.EstEnneige(tr)
	if N.Niveau() <= 0 then return false end
	if not tr or not tr.HitWorld then return false end

	local tex = tr.HitTexture
	if not tex then return false end
	tex = string.lower(tex)

	-- une trace en boîte sur un displacement renvoie ce nom générique :
	-- sur Cavigny, les displacements extérieurs sont les sols enneigés
	if tex == "**displacement**" then return N.ConfigCarte() ~= nil end

	return TexturesEnneigees()[tex] == true
end

