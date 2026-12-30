-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat_styles/sh_combat_styles.lua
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

if SERVER then
    util.AddNetworkString("ARK_CombatStyle_Sync")
end

ARK_STYLES = ARK_STYLES or {}

ARK_STYLES.List = {
    taijutsu = {
        name = "Taijutsu",
        icon = "icon16/fist.png",
        desc = "Specialiste du corps-a-corps. Bonus aux degats physiques et vitesse.",
        passives = {
            { stat = "physical_damage_bonus", value_key = "style_taijutsu_dmg_bonus", desc = "+15% degats physiques" },
            { stat = "speed_bonus",           value_key = "style_taijutsu_speed_bonus", desc = "+10% vitesse deplacement" },
        }
    },
    ninjutsu = {
        name = "Ninjutsu",
        icon = "icon16/wand.png",
        desc = "Maitre des jutsus. Reduction du cout de chakra et bonus aux degats jutsu.",
        passives = {
            { stat = "chakra_cost_reduction", value_key = "style_ninjutsu_chakra_red", desc = "-15% cout chakra" },
            { stat = "jutsu_damage_bonus",    value_key = "style_ninjutsu_jutsu_dmg",  desc = "+10% degats jutsu" },
        }
    },
    kenjutsu = {
        name = "Kenjutsu",
        icon = "icon16/sport_raquet.png",
        desc = "Expert du sabre. Vitesse d'attaque accrue et chance de critique.",
        passives = {
            { stat = "attack_speed_bonus", value_key = "style_kenjutsu_atk_speed",   desc = "+15% vitesse attaque" },
            { stat = "crit_chance",        value_key = "style_kenjutsu_crit_chance",  desc = "10% chance critique" },
        }
    },
}

local PLAYER = FindMetaTable("Player")

function PLAYER:Ark_GetCombatStyle()
    return self:GetNWString("Ark_CombatStyle", "")
end

function PLAYER:Ark_HasStyle(style)
    return self:Ark_GetCombatStyle() == style
end

if SERVER then include("ark_sv_blocs/ark_core/combat_styles/sh_combat_styles.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/ark_core/combat_styles/sh_combat_styles.lua, plus envoyee aux joueurs

print("[ARKAIA STYLES] Systeme Combat Styles charge")

