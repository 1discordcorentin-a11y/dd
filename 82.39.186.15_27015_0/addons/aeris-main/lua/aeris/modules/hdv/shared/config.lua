-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hdv/shared/config.lua
Aeris.HDV.Config = Aeris.HDV.Config or {}

Aeris.HDV.Config.MaxListings = 1000

Aeris.HDV.Config.UI = {
    title         = "Hôtel de vente",
    npc_model     = "models/player/group01/male_07.mdl",
    max_listings  = 20,
    per_page      = 12,
    listing_duration = 86400,
}

Aeris.HDV.Config.Categories = {
    { id = "all",   label = "Toutes catégories" },
    { id = "food",  label = "Nourriture"        },
    { id = "tools", label = "Outils"            },
    { id = "misc",  label = "Divers"            },
}

Aeris.HDV.Config.SortOptions = {
    { id = "recent",     label = "Plus récent"      },
    { id = "price_asc",  label = "Prix croissant"   },
    { id = "price_desc", label = "Prix décroissant" },
}

Aeris.HDV.Config.Durations = {
    { label = "24H", hours = 24, fee = 0 },
    { label = "48H", hours = 48, fee = 1500 },
    { label = "72H", hours = 72, fee = 3000 },
}

Aeris.HDV.Config.Materials = {
    coin          = Material("aeris/coin.png",       "smooth noclamp"),
    icon_refresh  = Material("aeris/hdv/refresh.png", "smooth noclamp"),
    icon_dropdown = Material("aeris/hdv/dropdown.png", "smooth noclamp"),
}

