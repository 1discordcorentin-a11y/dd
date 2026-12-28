-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/seats/shared/config.lua
local SINGLE = {0}

Aeris.Seats.Config = {
	Reach = 110,
	AimRadius = 24,
	AimHeight = 6,
	MinUp = 0.95,

	SitHeight = 17.3,
	ViewHeight = 48,
	Cooldown = 0.5,
	CheckInterval = 0.2,

	Poses = {
		{sequence = "za_sit1", back = 4, calf = 11},
		{sequence = "za_sit2", back = -1, calf = 14.5},
		{sequence = "za_sit3", back = 7, calf = 13.3},
		{sequence = "za_sit4", back = 0, calf = 13.8},
		{sequence = "drive_airboat", back = -4, calf = 40, height = -7.7, pitch = -14, hands = Vector(17, 20, 9)}
	},
	FreePoses = 4,

	Weapons = {
		keys = true,
		aeris_phone = true,
		aeris_cafe_drink = true
	},

	FurnitureClass = "ent_aeris_furniture",

	Models = {
		["models/aeris/interieurs/ar_chaise.mdl"] = {back = -8.5, front = 9.4, height = 17.2, places = SINGLE},
		["models/aeris/interieurs/chaise_bois.mdl"] = {back = -8.5, front = 10, height = 18.4, places = SINGLE},
		["models/aeris/interieurs/chaise_visiteur.mdl"] = {back = -8.5, front = 10, height = 19.6, places = SINGLE},
		["models/aeris/interieurs/ae_chaise_claire.mdl"] = {back = -8.5, front = 10, height = 19.6, places = SINGLE},
		["models/aeris/interieurs/ae_chaise_bras.mdl"] = {back = -8.5, front = 10, height = 19.6, places = SINGLE},
		["models/aeris/interieurs/chaise_bureau.mdl"] = {back = -10, front = 9, height = 20.4, places = SINGLE},
		["models/aeris/interieurs/fauteuil_poste.mdl"] = {back = -10, front = 9, height = 20.4, places = SINGLE},
		["models/aeris/interieurs/fauteuil_agent.mdl"] = {back = -10, front = 9, height = 20.4, places = SINGLE},
		["models/aeris/interieurs/fauteuil_chef.mdl"] = {back = -9, front = 14.5, height = 21, places = SINGLE},
		["models/aeris/interieurs/tabouret.mdl"] = {back = -8.6, front = 8.6, height = 18, places = SINGLE},
		["models/aeris/interieurs/banc_bois.mdl"] = {back = -10, front = 12, height = 18.8, places = {-26, 0, 26}},
		["models/aeris/interieurs/banc_2.mdl"] = {back = -8, front = 13.5, height = 18.4, places = {-16, 16}},
		["models/aeris/interieurs/banc_3.mdl"] = {back = -8, front = 13.5, height = 18.4, places = {-33, 0, 33}},
		["models/aeris/interieurs/ae_banquette.mdl"] = {back = -7, front = 12.5, height = 19, places = {-17, 17}},
		["models/aeris/interieurs/ae_club.mdl"] = {back = -7, front = 14, height = 18, places = SINGLE},
		["models/aeris/pokecentre/pokecentre_canape.mdl"] = {
			back = -90,
			front = -66,
			height = 19,
			yaws = {11.25, 33.75, 56.25, 78.75},
			places = SINGLE
		},
		["models/pokemon/bois/banc.mdl"] = {back = -9, front = 12.9, height = 20, yaw = -90, places = {-39, -13, 13, 39}},
		["models/aeris/nature/banc_01.mdl"] = {back = -9, front = 13, height = 0.2, yaw = -90, places = {-28, 0, 28}},
		["models/aeris/maison/canape_01.mdl"] = {back = 9, front = 36, height = 16.4, places = {-40, -2, 36}},
		["models/aeris/maison/canape_02.mdl"] = {back = -8, front = 19, height = 18, places = {-22, 22}},
		["models/props_manor/couch_01.mdl"] = {back = -4, front = 26, height = 35.5, places = {-19, 19}},
		["models/aeris/maison/chaise_01.mdl"] = {back = -12, front = 16, height = 34, places = SINGLE},
		["models/pokemon/foret/chair_01.mdl"] = {back = -8, front = 9, height = 18.8, yaw = -90, places = SINGLE},
		["models/aeris/etage2/marche_coussin.mdl"] = {back = -20, front = 22, height = 18, places = SINGLE}
	}
}

if AerisArenes.CITY then table.Merge(Aeris.Seats.Config.Models, AerisArenes.CITY.Seats) end

