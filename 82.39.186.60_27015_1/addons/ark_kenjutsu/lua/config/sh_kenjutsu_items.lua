-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/config/sh_kenjutsu_items.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

ArkItemConfig = ArkItemConfig or {}

ArkItemConfig["lame_couperet"] = {
    name = "Lame Couperet",
    description = "Épée légendaire chargée de foudre raiton.",
    model = "models/slayn/arkaia/arkaia_sword_darui/arkaia_sword_darui.mdl",
    rarity = "legendaire",
    type = "kenjutsu",
    swordSWEP = "ark_swep_lame_couperet",
    damage = 75,
    cooldown = 20,
    canDrop = true,
    canSell = false,
    category = "weapon",
}

ArkItemConfig["epee_foudre"] = {
    name = "Épée de la Foudre",
    description = "Lame légendaire forgée par la puissance de Raijin. Le porteur peut foudroyer ses ennemis sur sa trajectoire.",
    model = "models/slayn/arkaia/arkaia_dieu_de_la_foudre_1_2/arkaia_dieu_de_la_foudre_1_2.mdl",
    rarity = "unique",
    type = "kenjutsu",
    swordSWEP = "ark_swep_epee_foudre",
    damage = 130,
    cooldown = 16,
    canDrop = true,
    canSell = false,
    category = "weapon",
}

ArkItemConfig["epee_foudre_rare"] = {
    name = "Épée de Foudre",
    description = "Épée rare : traînée de foudre au sol, stun 1s sur les cibles touchées.",
    model = "models/arkaia/slayn/686/epee_props/katana_early/katana_early.mdl",
    rarity = "rare",
    type = "kenjutsu",
    swordSWEP = "ark_swep_epee_foudre_rare",
    damage = 120,
    cooldown = 16,
    canDrop = true,
    canSell = false,
    category = "weapon",
}

ArkItemConfig["scellement_de_feu"] = {
    name        = "Scellement du feu",
    description = "Lame légendaire aux flammes violettes. Chaque coupe libère une brûlure ardente. Son élu peut libérer des flammes violettes qui ralentissent et brûlent les ennemis à proximité, se réinitialisant tant qu'ils restent dans les flammes.",
    model       = "models/fire_model/arkaia/itononome/sword_itononome_land.mdl",
    rarity      = "legendaire",
    type        = "kenjutsu",
    isSword     = true,
    swordSWEP   = "ark_swep_scellement_de_feu",
    damage      = 5,
    cooldown    = 18,
    canDrop     = true,
    canSell     = false,
    category    = "weapon",
}

ArkItemConfig["enma"] = {
    name = "Bâton d'Enma",
    description = "Bâton légendaire du Troisième Hokage. Extension d'Enma : le bâton s'allonge et augmente massivement la portée des attaques pendant 20 secondes.",
    model = "models/slayn/arkaia/arkaia_jutsu_hiruzen_baton_henma_worldmodel/arkaia_jutsu_hiruzen_baton_henma_worldmodel.mdl",
    rarity = "legendaire",
    type = "kenjutsu",
    swordSWEP = "ark_swep_enma",
    damage = 190,
    cooldown = 30,
    canDrop = true,
    canSell = false,
    category = "weapon",
}

ArkItemConfig["shuriken_fuma"] = {
    name = "Shuriken Fuma",
    description = "Shuriken rare : coup spécial = lancer le projectile, E pour téléportation.",
    model = "models/slayn/arkaia/arkaia_arme_shuriken/arkaia_arme_shuriken.mdl",
    rarity = "rare",
    type = "kenjutsu",
    swordSWEP = "ark_swep_fuma_shuriken",
    damage = 42,
    cooldown = 14,
    canDrop = true,
    canSell = false,
    category = "weapon",
}

