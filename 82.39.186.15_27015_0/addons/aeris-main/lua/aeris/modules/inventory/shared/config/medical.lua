-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/config/medical.lua
Aeris.Items = Aeris.Items or {}

Aeris.Items["antidote"] = {
    name = "Antidote",
    description = "Soigne le pokemon de son empoisonnement.",
    icon = "aeris/items/Utilisables/antidote.png",
    category = "medical",
    rarity = 2,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        cures = {"poison"},
    },
}

Aeris.Items["burn-heal"] = {
    name = "Anti-Brûle",
    description = "Soigne le pokemon de sa brûlure.",
    icon = "aeris/items/Utilisables/burn-heal.png",
    category = "medical",
    rarity = 2,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        cures = {"burn"},
    },
}

Aeris.Items["full-heal"] = {
    name = "Total Soin",
    description = "Soigne n'importe quel statut de votre pokemon.",
    icon = "aeris/items/Utilisables/full-heal.png",
    category = "medical",
    rarity = 3,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        cures = {"burn", "freeze", "sleep", "poison", "paralysis"},
    },
}

Aeris.Items["full-restore"] = {
    name = "Guérison",
    description = "Guérit le statut de votre pokemon et lui rend ses PV max.",
    icon = "aeris/items/Utilisables/full-restore.png",
    category = "medical",
    rarity = 5,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        cures = {"burn", "freeze", "sleep", "poison", "paralysis"},
        giveHealth = 100,
    },
}

Aeris.Items["hyper-potion"] = {
    name = "Hyper Potion",
    description = "Régénère énormément de PV à votre pokemon.",
    icon = "aeris/items/Utilisables/hyper-potion.png",
    category = "medical",
    rarity = 3,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        giveHealth = 75,
    },
}

Aeris.Items["max-potion"] = {
    name = "Potion Max",
    description = "Soigne le pokemon de toutes ses blessures.",
    icon = "aeris/items/Utilisables/max-potion.png",
    category = "medical",
    rarity = 4,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        giveHealth = 100,
    },
}

Aeris.Items["paralyze-heal"] = {
    name = "Anti-Paralysie",
    description = "Soigne le pokemon de sa paralysie.",
    icon = "aeris/items/Utilisables/paralyze-heal.png",
    category = "medical",
    rarity = 2,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        cures = {"paralysis"},
    },
}

Aeris.Items["potion"] = {
    name = "Potion",
    description = "Régénère une petite quantité de PV à votre pokemon.",
    icon = "aeris/items/Utilisables/potion.png",
    category = "medical",
    rarity = 1,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        giveHealth = 25,
    },
}

Aeris.Items["super-potion"] = {
    name = "Super Potion",
    description = "Régénère une quantité moyenne de PV à votre pokemon.",
    icon = "aeris/items/Utilisables/super-potion.png",
    category = "medical",
    rarity = 2,

    useType = "pokemon-equipable-by-trainer",
    useData = {
        giveHealth = 50,
    },
}
