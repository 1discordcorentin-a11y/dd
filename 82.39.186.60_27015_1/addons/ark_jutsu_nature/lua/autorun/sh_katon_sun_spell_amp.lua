-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/sh_katon_sun_spell_amp.lua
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

local CC_JUTSU_ID = "katon_chute_celeste"

local DEFAULT_BONUS_PERCENT = 20

local function ccGetSunBonusPercentRow(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    local lvl = ARK_GetJutsuLevel and ARK_GetJutsuLevel(ply, CC_JUTSU_ID) or 1
    if lvl < 1 then lvl = 1 end

    if SERVER and ARK_JUTSU_SV and ARK_JUTSU_SV.GetJutsuConfig then
        local cfg = ARK_JUTSU_SV.GetJutsuConfig("Katon", CC_JUTSU_ID, lvl)
        if cfg then return cfg end
    end

    local katon = JUTSU_SKILL_TREES and JUTSU_SKILL_TREES.Katon
    local def = katon and katon[CC_JUTSU_ID]
    if def and def.levels and def.levels[lvl] then
        return def.levels[lvl]
    end

    return nil
end

function ARK_KatonSunOutgoingDamageMul(ply)
    if not SERVER then return 1 end
    if not IsValid(ply) or not ply:IsPlayer() then return 1 end

    if ply.Ark_CC_SunActive ~= true then return 1 end
    if not ply:GetNWBool("Ark_ChuteSunActive", false) then return 1 end

    local row = ccGetSunBonusPercentRow(ply)
    local pct = row and tonumber(row.katon_spell_damage_bonus_percent)
    if pct == nil then pct = DEFAULT_BONUS_PERCENT end
    pct = math.Clamp(pct, 0, 500)

    return 1 + pct / 100
end

