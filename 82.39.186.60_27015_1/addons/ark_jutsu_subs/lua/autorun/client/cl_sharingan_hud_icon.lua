-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sharingan_hud_icon.lua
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

--
-- Resolver d'icône de la pupille pour le SLOT du HUD combat. Le slot
-- sub_sharingan affiche le logo du MS accordé (plus de sharingan si MS),
-- sinon le tomoé selon le niveau. Utilisé par cl_combat_hud.lua.
-- Voir project_uchiha_pupille_unification.

if not CLIENT then return end

local TOMOE_ICON = {
    [1] = "ark_clan/uchiha/ark_1tomo",
    [2] = "ark_clan/uchiha/ark_2tomo",
    [3] = "ark_clan/uchiha/ark_4tomo",
}
local MS_ICON = {
    itachi = "ark_clan/uchiha/itachi",
    shisui = "shisui/ark_shisui",
    sasuke = "ark_clan/uchiha/sasuke",
    madara = "ark_clan/uchiha/indra",
    obito  = "ark_clan/uchiha/sasuke", -- TODO icône Obito
    sarada = "ark_clan/uchiha/sasuke", -- TODO icône Sarada
}
local ACTIVE_FLAGS = {
    "SharinganActive", "Ark_ItachiMSJ_Active", "Ark_ShisuiMSJ_Active",
    "Ark_SasukeMSJ_Active", "Ark_IndraMSJ_Active", "Ark_ObitoMSJ_Active",
    "Ark_SaradaMSJ_Active",
}

local MS_NAME = {
    itachi = "Mangekyou Itachi",
    shisui = "Mangekyou Shisui",
    sasuke = "Mangekyou Sasuke",
    madara = "Mangekyou Madara",
    obito  = "Mangekyou Obito",
    sarada = "Mangekyou Sarada",
}

-- Nom affiché de la pupille : "Mangekyou X" si un MS est accordé, sinon nil
-- (le menu garde "Sharingan"). Le MS est l'évolution du Sharingan.
function ARK_SharinganDisplayName(ply)
    if not IsValid(ply) then return nil end
    return MS_NAME[ply:GetNWString("Ark_MS", "")]
end

-- Retourne (iconPath, isActive) pour le slot pupille. iconPath nil => le HUD
-- garde l'icône par défaut du slot.
function ARK_SharinganSlotIcon(ply)
    if not IsValid(ply) then return nil, false end

    local active = false
    for i = 1, #ACTIVE_FLAGS do
        if ply:GetNWBool(ACTIVE_FLAGS[i], false) then active = true break end
    end

    -- MS accordé -> logo Mangekyou (plus de sharingan).
    local ms = ply:GetNWString("Ark_MS", "")
    if ms ~= "" and MS_ICON[ms] then return MS_ICON[ms], active end

    -- Sinon tomoé selon le niveau appris du sharingan.
    local subs = ply.Ark_SubJutsus
    local lvl = subs and tonumber(subs["sub_sharingan"])
    if lvl then return TOMOE_ICON[math.Clamp(lvl, 1, 3)], active end

    return nil, active
end

