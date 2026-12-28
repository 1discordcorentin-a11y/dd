-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/shared/config_effects.lua
local CONFIG = Aeris.Weather.Config

CONFIG.Gameplay = {
	RainFishing = 1.1,
	RainBurn = 0.9,
	SnowSpeed = 0.95,
	StrongWind = 0.9,
	WindFlyDrain = 1.1,
	AfterRainTime = 300,
	AfterRainBerries = 1.1,
	AttackTypes = {
		orage = {type = "electrik", name = "Électrik", multiplier = 1.1},
		brouillard = {type = "ghost", name = "Spectre", multiplier = 1.1}
	}
}

CONFIG.SnowCover = {
	FadeTime = 60,
	Snow = "aeris/biomes/v6_neige",
	Textures = {
		glace = {
			["aeris/biomes/v6_neige_chemin"] = 0.9,
			["aeris/biomes/v6_neige_falaise_net"] = 0.4,
			["aeris/arene_ext/terrain_neige"] = 0.6
		},
		plaine = {
			["aeris/biomes/v6_herbe"] = 0.9,
			["aeris/biomes/v6_chemin"] = 0.9,
			["aeris/biomes/v6_sousbois"] = 0.9,
			["aeris/biomes/v6_falaise_net"] = 0.4,
			["aeris/biomes/v6_foret_falaise"] = 0.4,
			["aeris/ville/pave"] = 0.8,
			["aeris/ville/rosace"] = 0.8,
			["models/aeris/pokepolice/stone_light"] = 0.8,
			["aeris/arene_ext/terrain"] = 0.6
		},
		roche = {
			["aeris/biomes/v6_roc_sol"] = 0.9,
			["aeris/biomes/v6_roc_chemin"] = 0.9,
			["aeris/biomes/v6_roc_falaise_net"] = 0.4,
			["aeris/arene_ext/terrain_roc"] = 0.6
		},
		volcan = {
			["aeris/etage2/volcan_sol"] = 0.9,
			["aeris/etage2/volcan_chemin"] = 0.9,
			["aeris/etage2/volcan_croute"] = 0.9,
			["aeris/etage2/volcan_falaise_net"] = 0.4,
			["aeris/arene_ext/terrain_volcan"] = 0.6
		},
		desert = {
			["aeris/etage2/desert_sable"] = 0.9,
			["aeris/etage2/desert_chemin"] = 0.9,
			["aeris/etage2/desert_craquele"] = 0.9,
			["aeris/etage2/desert_dalles"] = 0.9,
			["aeris/etage2/desert_falaise_net"] = 0.4,
			["aeris/arene_ext/terrain_desert"] = 0.6
		},
		iles = {
			["aeris/etage2/ocean_sable"] = 0.9,
			["aeris/etage2/ocean_herbe"] = 0.9,
			["aeris/etage2/ocean_falaise_net"] = 0.4,
			["aeris/arene_ext/terrain_ocean"] = 0.6
		}
	},
	Materials = {
		"aeris/arene_ext/terrain",
		"aeris/arene_ext/terrain_desert",
		"aeris/arene_ext/terrain_neige",
		"aeris/arene_ext/terrain_ocean",
		"aeris/arene_ext/terrain_roc",
		"aeris/arene_ext/terrain_volcan",
		"aeris/biomes/v6_b_herbe_chemin",
		"aeris/biomes/v6_b_herbe_falaise",
		"aeris/biomes/v6_b_herbe_foret",
		"aeris/biomes/v6_b_herbe_neige",
		"aeris/biomes/v6_b_herbe_roc",
		"aeris/biomes/v6_b_herbe_sable",
		"aeris/biomes/v6_b_herbe_sousbois",
		"aeris/biomes/v6_b_neige_chemin",
		"aeris/biomes/v6_b_neige_falaise",
		"aeris/biomes/v6_b_neige_roc",
		"aeris/biomes/v6_b_roc_chemin",
		"aeris/biomes/v6_b_roc_falaise",
		"aeris/etage2/b_bord_des_oce",
		"aeris/etage2/b_bord_vol_des",
		"aeris/etage2/b_bord_vol_oce",
		"aeris/etage2/b_des_chemin",
		"aeris/etage2/b_des_craquele",
		"aeris/etage2/b_des_dalles",
		"aeris/etage2/b_des_falaise",
		"aeris/etage2/b_oce_falaise",
		"aeris/etage2/b_oce_herbe",
		"aeris/etage2/b_vol_chemin",
		"aeris/etage2/b_vol_croute",
		"aeris/etage2/b_vol_falaise",
		"aeris/ville/bordure",
		"aeris/ville/pave",
		"aeris/ville/rosace"
	}
}

local GAMEPLAY = CONFIG.Gameplay

local function describe(text, multiplier)
	return string.format(text, math.Round(math.abs(multiplier - 1) * 100))
end

local function describeType(weather, def)
	local effects = {}

	if def.rain > 0 then
		effects[#effects + 1] = describe("Pêche : +%d %% de chances de poisson rare ou mieux", GAMEPLAY.RainFishing)
		effects[#effects + 1] = describe("Brûlures : -%d %% de dégâts", GAMEPLAY.RainBurn)
	end

	if def.snow > 0 then
		effects[#effects + 1] = describe("Déplacements au sol : -%d %% de vitesse", GAMEPLAY.SnowSpeed)
	end

	local boost = GAMEPLAY.AttackTypes[weather]
	if boost then
		effects[#effects + 1] = describe("Attaques " .. boost.name .. " : +%d %% de dégâts", boost.multiplier)
	end

	if def.wind >= GAMEPLAY.StrongWind then
		effects[#effects + 1] = describe("Vol en combat : endurance usée %d %% plus vite", GAMEPLAY.WindFlyDrain)
	end

	return effects
end

CONFIG.Effects = {}
for weather, def in pairs(CONFIG.Types) do
	CONFIG.Effects[weather] = describeType(weather, def)
end

CONFIG.AfterRainEffects = {
	describe("Buissons : +%d %% de baies en moyenne", GAMEPLAY.AfterRainBerries)
}

