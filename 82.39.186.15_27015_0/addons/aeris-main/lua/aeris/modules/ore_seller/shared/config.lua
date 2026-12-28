-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ore_seller/shared/config.lua
Aeris.OreSeller.Config = Aeris.OreSeller.Config or {}

Aeris.OreSeller.Config.MaxDistance = 200

Aeris.OreSeller.Config.OrePrices = {
    ["coal"] = 5,
    ["bronze"] = 8,
    ["fer"] = 8,
    ["cuivre"] = 12,
    ["argent"] = 20,
    ["or"] = 30,
	["verdelite"] = 24,
	["abyssine"] = 26,
	["geodite"] = 35,
	["heliolite"] = 38,
	["givrine"] = 40,
	["magmatite"] = 55,
}

Aeris.OreSeller.Config.UI = {
    title = "Marchand de minerais",
    npc_model = "models/aeris/pnj/vendeuse/vendeuse.mdl",
}

Aeris.OreSeller.Config.Rarities = {
    common = Color(100, 100, 100),
    rare = Color(49, 148, 31),
    epic = Color(60, 80, 200),
    legendary = Color(180, 130, 0),
}

Aeris.OreSeller.Config.RarityKeys = {"common", "rare", "epic", "legendary"}

