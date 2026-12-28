-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/config/farming.lua
Aeris.Items = Aeris.Items or {}

Aeris.Items["amaze"] = {
    name = "Fertibondium Étonnant",
    description = "Un engrais qui peut provoquer des mutations surprenantes.",
    icon = "aeris/items/Farming/amaze.png",
    category = "farming",
    rarity = 3,
}
Aeris.Items["black"] = {
    name = "Fertibondium Noir",
    description = "Un engrais noir qui ralentit la croissance mais améliore la qualité.",
    icon = "aeris/items/Farming/black.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["blue"] = {
    name = "Fertibondium Bleu",
    description = "Un engrais bleu qui accélère la croissance des baies.",
    icon = "aeris/items/Farming/blue.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["boost"] = {
    name = "Fertibondium Boost",
    description = "Un engrais puissant qui stimule fortement la croissance.",
    icon = "aeris/items/Farming/boost.png",
    category = "farming",
    rarity = 3,
}
Aeris.Items["damp"] = {
    name = "Fertibondium Humide",
    description = "Un engrais humide qui favorise la récolte abondante.",
    icon = "aeris/items/Farming/damp.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["gooey"] = {
    name = "Fertibondium Gluant",
    description = "Un engrais gluant qui retient l'humidité du sol.",
    icon = "aeris/items/Farming/gooey.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["green"] = {
    name = "Fertibondium Vert",
    description = "Un engrais vert qui favorise une croissance régulière.",
    icon = "aeris/items/Farming/green.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["growth"] = {
    name = "Fertibondium Croissance",
    description = "Un engrais classique qui accélère la pousse des plantes.",
    icon = "aeris/items/Farming/growth.png",
    category = "farming",
    rarity = 1,
}
Aeris.Items["pink"] = {
    name = "Fertibondium Rose",
    description = "Un engrais rose qui augmente le rendement des récoltes.",
    icon = "aeris/items/Farming/pink.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["red"] = {
    name = "Fertibondium Rouge",
    description = "Un engrais rouge qui améliore la saveur des baies.",
    icon = "aeris/items/Farming/red.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["rich"] = {
    name = "Fertibondium Riche",
    description = "Un engrais nutritif qui enrichit le sol.",
    icon = "aeris/items/Farming/rich.png",
    category = "farming",
    rarity = 3,
}
Aeris.Items["stable"] = {
    name = "Fertibondium Stable",
    description = "Un engrais stable qui assure une croissance constante.",
    icon = "aeris/items/Farming/stable.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["surprise"] = {
    name = "Fertibondium Surprise",
    description = "Un engrais imprévisible aux effets variés.",
    icon = "aeris/items/Farming/surprise.png",
    category = "farming",
    rarity = 3,
}
Aeris.Items["white"] = {
    name = "Fertibondium Blanc",
    description = "Un engrais blanc qui prolonge le temps de floraison.",
    icon = "aeris/items/Farming/white.png",
    category = "farming",
    rarity = 2,
}
Aeris.Items["yellow"] = {
    name = "Fertibondium Jaune",
    description = "Un engrais jaune qui réduit le temps de séchage.",
    icon = "aeris/items/Farming/yellow.png",
    category = "farming",
    rarity = 2,
}

Aeris.Items["fishing_rod_common"] = {
    name = "Canne Commune",
    icon = "aeris/items/fishingrod_common.png",
    rarity = 1,
    category = "farming",
    description = "Une canne à pêche basique pour attraper du poisson.",

    useType = "fishingrod",
}

Aeris.Items["coal"] = {
    name = "Charbon",
    icon = "materials/aeris/farm/minerais_de_charbon.png",
    rarity = 1,
    category = "farming",
    description = "Un charbon pour alimenter le four.",
}

Aeris.Items["fer"] = {
    name = "Fer",
    icon = "materials/aeris/farm/minerais_de_fer.png",
    rarity = 1,
    category = "farming",
    description = "Un morceau de fer.",
}

Aeris.Items["cuivre"] = {
    name = "Cuivre",
    icon = "materials/aeris/farm/minerais_de_cuivre.png",
    rarity = 1,
    category = "farming",
    description = "Un morceau de cuivre.",
}

Aeris.Items["argent"] = {
    name = "Argent",
    icon = "materials/aeris/farm/minerais_dargent.png",
    rarity = 2,
    category = "farming",
    description = "Un morceau d'argent.",
}

Aeris.Items["or"] = {
    name = "Or",
    icon = "materials/aeris/farm/minerais_dor.png",
    rarity = 3,
    category = "farming",
    description = "Un morceau d'or.",
}

Aeris.Items["verdelite"] = {
	name = "Verdélite",
	icon = "materials/aeris/farm/minerais_de_verdelite.png",
	rarity = 2,
	category = "farming",
	description = "Un cristal vert aux reflets de jeune pousse. Se trouve uniquement en plaine.",
}

Aeris.Items["abyssine"] = {
	name = "Abyssine",
	icon = "materials/aeris/farm/minerais_de_abyssine.png",
	rarity = 2,
	category = "farming",
	description = "Un cristal turquoise poli par les vagues. Se trouve uniquement sur les îles.",
}

Aeris.Items["geodite"] = {
	name = "Géodite",
	icon = "materials/aeris/farm/minerais_de_geodite.png",
	rarity = 3,
	category = "farming",
	description = "Un éclat violet caché au cœur des géodes. Se trouve uniquement dans la roche.",
}

Aeris.Items["heliolite"] = {
	name = "Héliolite",
	icon = "materials/aeris/farm/minerais_de_heliolite.png",
	rarity = 3,
	category = "farming",
	description = "Un cristal ambré gorgé de soleil. Se trouve uniquement dans le désert.",
}

Aeris.Items["givrine"] = {
	name = "Givrine",
	icon = "materials/aeris/farm/minerais_de_givrine.png",
	rarity = 3,
	category = "farming",
	description = "Un cristal de glace qui ne fond jamais. Se trouve uniquement dans la glace.",
}

Aeris.Items["magmatite"] = {
	name = "Magmatite",
	icon = "materials/aeris/farm/minerais_de_magmatite.png",
	rarity = 4,
	category = "farming",
	description = "Une roche fendue par un magma encore vif. Se trouve uniquement au volcan.",
}

Aeris.Items["pioche_en_bois"] = {
    name = "Pioche en bois",
    icon = "materials/aeris/farm/pioche_en_bois.png",
    rarity = 1,
    category = "farming",
    description = "Une pioche en bois pour miner des ressources.",
    useType = "pickaxe",
    useData = {
        drop_chance = 0.00,
    },
}

Aeris.Items["pioche_en_pierre"] = {
    name = "Pioche en pierre",
    icon = "materials/aeris/farm/pioche_en_pierre.png",
    rarity = 2,
    category = "farming",
    description = "Une pioche en pierre plus résistante.",
    useType = "pickaxe",
    useData = {
        drop_chance = 0.10,
    },
}

Aeris.Items["pioche_en_fer"] = {
    name = "Pioche en fer",
    icon = "materials/aeris/farm/pioche_en_fer.png",
    rarity = 3,
    category = "farming",
    description = "Une pioche en fer robuste pour miner efficacement.",
    useType = "pickaxe",
    useData = {
        drop_chance = 0.20,
    },
}

Aeris.Items["bait_common"] = {
    name = "Appât Commune",
    icon = "aeris/items/bait_common.png",
    rarity = 1,
    category = "farming",
    description = "Un appât basique pour la pêche.",
}

Aeris.Items["bait_classic"] = {
    name = "Appât Classique",
    icon = "aeris/items/bait_classic.png",
    rarity = 2,
    category = "farming",
    description = "Un appât de qualité standard pour attirer plus de poissons.",
}

Aeris.Items["bait_rare"] = {
    name = "Appât Rare",
    icon = "aeris/items/bait_rare.png",
    rarity = 3,
    category = "farming",
    description = "Un appât rare pour attirer les poissons les plus rares.",
}

