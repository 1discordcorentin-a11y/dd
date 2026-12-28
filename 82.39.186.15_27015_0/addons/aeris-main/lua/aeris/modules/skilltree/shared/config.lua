-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/skilltree/shared/config.lua
Aeris.Skilltree.Config = Aeris.Skilltree.Config or {}

local CFG = Aeris.Skilltree.Config

CFG.DualTypeLevelMultiplier = 2

CFG.Skills = CFG.Skills or {}

CFG.Skills["fire"] = {
    {
        id = "flammeche",
        level_needed = 1,
        is_new = true
    },
    {
        id = "roue_de_feu",
        level_needed = 8,
        is_new = true
    },
    {
        id = "explosion_mines",
        level_needed = 15,
    },
    {
        id = "souffle_de_feu",
        level_needed = 22,
    },
    {
        id = "deflagration",
        level_needed = 29,
        is_new = true
    },
    {
        id = "surchauffe",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["water"] = {
    {
        id = "bulles",
        level_needed = 1,
    },
    {
        id = "arlong_3",
        level_needed = 8,
    },
    {
        id = "prison_eau",
        level_needed = 15,
    },
    {
        id = "siphon",
        level_needed = 22,
        is_new = true
    },
    {
        id = "surf",
        level_needed = 30,
        is_new = true
    },
    {
        id = "hydrocanon",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["electrik"] = {
    {
        id = "thunder",
        level_needed = 1,
    },
    {
        id = "eclair",
        level_needed = 8,
        is_new = true
    },
    {
        id = "tonnerre",
        level_needed = 15,
        is_new = true
    },
    {
        id = "inuarashi_4",
        level_needed = 22,
    },
    {
        id = "fatal_foudre",
        level_needed = 29,
        is_new = true
    },
    {
        id = "etincelle",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["ice"] = {
    {
        id = "eclats_glace",
        level_needed = 1,
        is_new = true
    },
    {
        id = "aura_polaire",
        level_needed = 8,
    },
    {
        id = "ice",
        level_needed = 15,
    },
    {
        id = "jugement_glacial",
        level_needed = 22,
    },
    {
        id = "laser_glace",
        level_needed = 29,
        is_new = true
    },
    {
        id = "stalactite",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["poison"] = {
    {
        id = "zone_de_poison",
        level_needed = 1,
    },
    {
        id = "toxik",
        level_needed = 8,
        is_new = true
    },
    {
        id = "flavor",
        level_needed = 15,
    },
    {
        id = "souffle_de_poison",
        level_needed = 22,
    },
    {
        id = "bombe_beurk",
        level_needed = 29,
        is_new = true
    },
    {
        id = "direct_toxik",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["air"] = {
    {
        id = "axe",
        level_needed = 1,
    },
    {
        id = "bond",
        level_needed = 8,
    },
    {
        id = "tornade",
        level_needed = 15,
        is_new = true
    },
    {
        id = "tourbillon_aspirant",
        level_needed = 22,
    },
    {
        id = "lame_d_air",
        level_needed = 29,
        is_new = true
    },
    {
        id = "rapace",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["fight"] = {
    {
        id = "blackleg_1",
        level_needed = 1,
    },
    {
        id = "dynamo_poing",
        level_needed = 8,
        is_new = true
    },
    {
        id = "blackleg_4",
        level_needed = 15,
    },
    {
        id = "blackleg_7",
        level_needed = 22,
    },
    {
        id = "aurasphere",
        level_needed = 29,
        is_new = true
    },
    {
        id = "close_combat",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["ghost"] = {
    {
        id = "eclosion_impact",
        level_needed = 1,
    },
    {
        id = "disparition",
        level_needed = 8,
    },
    {
        id = "ombre_portee",
        level_needed = 15,
        is_new = true
    },
    {
        id = "eclosion",
        level_needed = 22,
    },
    {
        id = "ball_ombre",
        level_needed = 29,
        is_new = true
    },
    {
        id = "griffe_ombre",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["rock"] = {
    {
        id = "jet_pierres",
        level_needed = 1,
        is_new = true
    },
    {
        id = "garde_large",
        level_needed = 8,
    },
    {
        id = "eboulement",
        level_needed = 15,
    },
    {
        id = "rock_wall",
        level_needed = 22,
    },
    {
        id = "lame_de_roc",
        level_needed = 29,
        is_new = true
    },
    {
        id = "rayon_gemme",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["plant"] = {
    {
        id = "eco_sphere",
        level_needed = 1,
        is_new = true
    },
    {
        id = "noeud_herbe",
        level_needed = 8,
    },
    {
        id = "zone_d_herbe",
        level_needed = 15,
    },
    {
        id = "martobois",
        level_needed = 22,
        is_new = true
    },
    {
        id = "tranch_herbe",
        level_needed = 29,
        is_new = true
    },
    {
        id = "lance_soleil",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["ground"] = {
    {
        id = "seisme",
        level_needed = 1,
    },
    {
        id = "pieges",
        level_needed = 8,
    },
    {
        id = "tir_de_boue",
        level_needed = 15,
        is_new = true
    },
    {
        id = "tunnel",
        level_needed = 22,
    },
    {
        id = "telluriforce",
        level_needed = 29,
        is_new = true
    },
    {
        id = "pietisol",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["steel"] = {
    {
        id = "griffe_acier",
        level_needed = 1,
        is_new = true
    },
    {
        id = "blindage",
        level_needed = 8,
    },
    {
        id = "ancrage",
        level_needed = 15,
    },
    {
        id = "magnet_bomb",
        level_needed = 22,
    },
    {
        id = "luminocanon",
        level_needed = 29,
        is_new = true
    },
    {
        id = "tete_de_fer",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["dark"] = {
    {
        id = "vibrobscur",
        level_needed = 1,
        is_new = true
    },
    {
        id = "blackhole",
        level_needed = 8,
    },
    {
        id = "zone_des_tenebres",
        level_needed = 15,
    },
    {
        id = "aboiement",
        level_needed = 22,
        is_new = true
    },
    {
        id = "machouille",
        level_needed = 29,
        is_new = true
    },
    {
        id = "tranche_nuit",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["fairy"] = {
    {
        id = "lumiere_du_neant",
        level_needed = 1,
    },
    {
        id = "doux_baiser",
        level_needed = 8,
    },
    {
        id = "eclat_magique",
        level_needed = 15,
    },
    {
        id = "vent_feerique",
        level_needed = 22,
        is_new = true
    },
    {
        id = "pouvoir_lunaire",
        level_needed = 29,
        is_new = true
    },
    {
        id = "calinerie",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["insect"] = {
    {
        id = "nuee_de_dards",
        level_needed = 1,
    },
    {
        id = "bourdon",
        level_needed = 8,
        is_new = true
    },
    {
        id = "secretion",
        level_needed = 15,
    },
    {
        id = "harcelement",
        level_needed = 22,
        is_new = true
    },
    {
        id = "plaie_croix",
        level_needed = 29,
        is_new = true
    },
    {
        id = "vampirisme",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["neutral"] = {
    {
        id = "griffes_neutral",
        level_needed = 1,
    },
    {
        id = "lancer_oeuf",
        level_needed = 8,
    },
    {
        id = "zone",
        level_needed = 15,
    },
    {
        id = "tranche",
        level_needed = 22,
        is_new = true
    },
    {
        id = "giga_impact",
        level_needed = 36,
        is_new = true
    },
    {
        id = "ultralaser",
        level_needed = 50,
        is_new = true
    },
}

CFG.Skills["psychic"] = {
    {
        id = "vague_endormissement",
        level_needed = 1,
    },
    {
        id = "psyko",
        level_needed = 8,
        is_new = true
    },
    {
        id = "explosion_psychique",
        level_needed = 15,
    },
    {
        id = "lien_psychique",
        level_needed = 22,
    },
    {
        id = "rafale_psy",
        level_needed = 29,
        is_new = true
    },
    {
        id = "choc_psy",
        level_needed = 36,
        is_new = true
    },
}

CFG.Skills["dragon"] = {
    {
        id = "geyser_draconique",
        level_needed = 1,
    },
    {
        id = "tourelle_draconique",
        level_needed = 8,
    },
    {
        id = "draco_griffe",
        level_needed = 15,
        is_new = true
    },
    {
        id = "draco_souffle",
        level_needed = 22,
        is_new = true
    },
    {
        id = "colere",
        level_needed = 29,
        is_new = true
    },
    {
        id = "draco_meteore",
        level_needed = 36,
        is_new = true
    },
}

local STARTER = {
    id = "charge",
    level_needed = 1,
    is_new = true
}

for _, tSkills in pairs(CFG.Skills) do
    table.insert(tSkills, 1, STARTER)
end

CFG.ReplacedAttacks = {
    climatact_2 = "flammeche",
    energy_ball = "eco_sphere",
    tourbillon_insectes = "bourdon",
    slash_draconique = "draco_griffe",
    boule_d_ombre = "vibrobscur",
    raz_de_maree = "surf",
    disque_de_feu = "roue_de_feu",
    arlong_4 = "siphon",
    marteau = "martobois",
    climatact_5 = "tonnerre",
    inuarashi_1 = "eclair",
    boule_de_neige = "eclats_glace",
    sabo_1 = "dynamo_poing",
    pluie_corrosive = "toxik",
    boule_de_boue = "tir_de_boue",
    air_tornado = "tornade",
    ralentissement = "psyko",
    infestation = "harcelement",
    lancer_de_pierres = "jet_pierres",
    aile_explosion = "ombre_portee",
    eclair_draconique = "draco_souffle",
    foudre_enfer = "aboiement",
    meulage = "griffe_acier",
    typhon_passionne = "vent_feerique",
}

