-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/config.lua
Aeris.Inventory.Config = Aeris.Inventory.Config or {}

Aeris.Inventory.Config.BaseSlots = 30
Aeris.Inventory.Config.VIPSlots = 50
Aeris.Inventory.Config.VIPPlusSlots = 70

Aeris.Inventory.Config.UseQuantities = {1, 5, 10, 20}

Aeris.Inventory.Config.DropMaxDistance = 100
Aeris.Inventory.Config.GiveMaxDistance = 200

Aeris.Inventory.Config.DropLifetimeMinutes = 10
Aeris.Inventory.Config.DropMaxPerPlayer = 20

Aeris.Inventory.Config.Categories = {
    medical = {
        name = "Médical",
        icon = "aeris/items/Utilisables/potion.png",
    },
    food = {
        name = "Alimentation",
        icon = "aeris/items/Nourriture/oran.png",
    },
    equipables = {
        name = "Objets Tenus",
        icon = "aeris/items/Items a tenir/leftovers.png",
    },
    evolution = {
        name = "Évolution",
        icon = "aeris/items/evolution/armor.png",
    },
    farming = {
        name = "Ressources",
        icon = "aeris/items/Farming/growth.png",
    },
    keys = {
        name = "Objets Clés",
        icon = "aeris/items/Items Cles/poke.png",
    },
    sellables = {
        name = "Vente",
        icon = "aeris/items/Ventes/nugget.png",
    },
    accessories = {
        name = "Accessoires",
        icon = "aeris/accessory/settings.png",
    },
}

Aeris.Items = Aeris.Items or {}

