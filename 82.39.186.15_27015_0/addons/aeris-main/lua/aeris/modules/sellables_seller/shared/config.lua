-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/sellables_seller/shared/config.lua
Aeris.SellablesSeller.Config = Aeris.SellablesSeller.Config or {}

Aeris.SellablesSeller.Config.MaxDistance = 200

Aeris.SellablesSeller.Config.UI = {
    title = "Vendeur",
    npc_model = "models/aeris/pnj/employe/employe.mdl",
}

Aeris.SellablesSeller.Config.Rarities = {
    [1] = Color(100, 100, 100),
    [2] = Color(49, 148, 31),
    [3] = Color(60, 80, 200),
    [4] = Color(180, 60, 140),
    [5] = Color(180, 130, 0),
}

