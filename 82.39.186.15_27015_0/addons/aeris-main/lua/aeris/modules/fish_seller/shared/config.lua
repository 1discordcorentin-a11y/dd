-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fish_seller/shared/config.lua
Aeris.FishSeller.Config = Aeris.FishSeller.Config or {}

Aeris.FishSeller.Config.MaxDistance = 200

Aeris.FishSeller.Config.FishPrices = {
    ["espadon"] = 35,
    ["murene"] = 35,
    ["poisson_globe_fugu"] = 35,
    ["poisson_archer"] = 35,
    ["poisson_perroquet"] = 35,
    ["poisson_feu"] = 35,
    ["anguille_electrique"] = 100,
    ["poisson_tambour"] = 100,
    ["raie_manta"] = 100,
    ["thon_rouge"] = 100,
    ["poisson_pierre"] = 100,
    ["carpkoi"] = 220,
    ["poisson_cube"] = 220,
    ["poisson_lanterne"] = 220,
    ["poisson_ombre"] = 220,
    ["poisson_requin"] = 220,
    ["baracuda"] = 750,
    ["poisson_balon_multicolore"] = 750,
    ["poisson_dragon_asiatique"] = 750,
    ["poisson_fou"] = 750,
}

Aeris.FishSeller.Config.UI = {
    title = "Marchand de Pokémon aquatiques",
    npc_model = "models/aeris/pnj/vendeuse/vendeuse.mdl",
}

Aeris.FishSeller.Config.Rarities = {
    common = Color(100, 100, 100),
    rare = Color(49, 148, 31),
    epic = Color(60, 80, 200),
    legendary = Color(180, 130, 0),
}

