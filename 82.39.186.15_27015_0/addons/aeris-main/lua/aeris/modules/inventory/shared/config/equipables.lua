-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/config/equipables.lua
Aeris.Items = Aeris.Items or {}



Aeris.Items["ceinture_noire"] = {
    name = "Ceinture Noire",
    icon = "aeris/items/Items a tenir/black-belt.png",
    rarity = 2,
    description = "Boost les attaques de type combat.",
    category = "equipables",

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "combat",
    },
}

Aeris.Items["lunettes_noires"] = {
    name = "Lunettes Noires",
    icon = "aeris/items/Items a tenir/black-glasses.png",
    rarity = 2,
    description = "Boost les attaques de type ténèbres.",
    category = "equipables",

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "dark",
    },
}

Aeris.Items["charbon"] = {
    name = "Charbon",
    icon = "aeris/items/Items a tenir/charcoal.png",
    rarity = 2,
    description = "Boost les attaques de type feu.",
    category = "equipables",

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "fire",
    },
}



Aeris.Items["pokeball"] = {
    name = "Pokéball",
    icon = "aeris/items/Items Cles/poke.png",
    rarity = 1,
    description = "Une pokeball classique.",
    category = "equipables",

    useType = "pokeball",
    useData = {
        rate = 0.5,
        model = "models/aeris/props/pokeball/pokeball.mdl",
    },
}

Aeris.Items["superball"] = {
    name = "Superball",
    icon = "aeris/items/Items Cles/great.png",
    rarity = 2,
    description = "Une superball classique.",
    category = "equipables",

    useType = "pokeball",
    useData = {
        rate = 0.7,
        model = "models/aeris/props/superball/superball.mdl",
    },
}

Aeris.Items["ultraball"] = {
    name = "Hyperball",
    icon = "aeris/items/Items Cles/ultra.png",
    rarity = 2,
    description = "Une hyperball classique.",
    category = "equipables",

    useType = "pokeball",
    useData = {
        rate = 0.85,
        model = "models/aeris/props/ultraball/ultraball.mdl",
    },
}

Aeris.Items["masterball"] = {
    name = "Masterball",
    icon = "aeris/items/Items Cles/master.png",
    rarity = 3,
    description = "Une masterball classique.",
    category = "equipables",

    useType = "pokeball",
    useData = {
        rate = 1,
        model = "models/aeris/props/masterball/masterball.mdl",
    },
}







Aeris.Items["dragon_fang"] = {
    name = "Croc Dragon",
    description = "Booste les attaques de type Dragon.",
    icon = "aeris/items/Items a tenir/dragon-fang.png",
    category = "equipables",
    rarity = 3,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "dragon",
    },
}



Aeris.Items["hard_stone"] = {
    name = "Pierre Dure",
    description = "Booste les attaques de type Roche.",
    icon = "aeris/items/Items a tenir/hard-stone.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "rock",
    },
}



Aeris.Items["magnet"] = {
    name = "Aimant",
    description = "Booste les attaques de type Électrik.",
    icon = "aeris/items/Items a tenir/magnet.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "electric",
    },
}

Aeris.Items["miracle_seed"] = {
    name = "Graine Miracle",
    description = "Booste les attaques de type Plante.",
    icon = "aeris/items/Items a tenir/miracle-seed.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "grass",
    },
}

Aeris.Items["mystic_water"] = {
    name = "Eau Mystique",
    description = "Booste les attaques de type Eau.",
    icon = "aeris/items/Items a tenir/mystic-water.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "water",
    },
}

Aeris.Items["never_melt_ice"] = {
    name = "Glace Éternelle",
    description = "Booste les attaques de type Glace.",
    icon = "aeris/items/Items a tenir/never-melt-ice.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "ice",
    },
}

Aeris.Items["poison_barb"] = {
    name = "Pic Venin",
    description = "Booste les attaques de type Poison.",
    icon = "aeris/items/Items a tenir/poison-barb.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "poison",
    },
}



Aeris.Items["sharp_beak"] = {
    name = "Bec Pointu",
    description = "Booste les attaques de type Vol.",
    icon = "aeris/items/Items a tenir/sharp-beak.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "flying",
    },
}

Aeris.Items["silk_scarf"] = {
    name = "Mouchoir Soie",
    description = "Booste les attaques de type Normal.",
    icon = "aeris/items/Items a tenir/silk-scarf.png",
    category = "equipables",
    rarity = 1,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "normal",
    },
}

Aeris.Items["soft_sand"] = {
    name = "Sable Doux",
    description = "Booste les attaques de type Sol.",
    icon = "aeris/items/Items a tenir/soft-sand.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "ground",
    },
}

Aeris.Items["spell_tag"] = {
    name = "Rune Sort",
    description = "Booste les attaques de type Spectre.",
    icon = "aeris/items/Items a tenir/spell-tag.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "ghost",
    },
}

Aeris.Items["twisted_spoon"] = {
    name = "Cuillère Tordue",
    description = "Booste les attaques de type Psy.",
    icon = "aeris/items/Items a tenir/twisted-spoon.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "psychic",
    },
}

Aeris.Items["metal-coat"] = {
    name = "Peau métal",
    description = "Booste les attaques de type Acier.",
    icon = "aeris/items/Items a tenir/metal-coat.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "steel",
    },
}

Aeris.Items["silver-powder"] = {
    name = "Poudre argentée",
    description = "Booste les attaques de type Insecte.",
    icon = "aeris/items/Items a tenir/silver-powder.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "insect",
    },
}

Aeris.Items["fairy"] = {
    name = "Gemme fée",
    description = "Booste les attaques de type Fée.",
    icon = "aeris/items/Items a tenir/fairy.png",
    category = "equipables",
    rarity = 2,

    useType = "pokemon-inventory-equipable-by-trainer",
    useData = {
        boostType = "fairy",
    },
}

