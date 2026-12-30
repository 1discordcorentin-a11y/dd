-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/revive/sh_revive.lua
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

-- Hmz

ARK_Revive = ARK_Revive or {}

ARK_Revive.Duration = 30

ARK_Revive.Distance = 120

ARK_Revive.DrawDistance = 700

ARK_Revive.MinGrade = "tokubetsu_jonin"

function ARK_Revive_GetGradeRank(grade)
    if not grade or grade == "" or not ARK_GRADES_ORDERED then return nil end
    for i, key in ipairs(ARK_GRADES_ORDERED) do
        if key == grade then return i end
    end
    return nil
end

function ARK_Revive_IsRevivableGrade(grade)
    local rank    = ARK_Revive_GetGradeRank(grade)
    local minRank = ARK_Revive_GetGradeRank(ARK_Revive.MinGrade)
    if not rank or not minRank then return false end
    return rank >= minRank
end

function ARK_IsInReviveZone(pos)
    if not pos or not ARK_ZoneContient then return false end

    local zones = ARK_COORDS and ARK_COORDS.ReviveZones
        and (ARK_COORDS.ReviveZones[game.GetMap()] or ARK_COORDS.ReviveZones[ARK_MAP])
    if not zones then return false end

    -- boite ou polygone (sh_ark_coordinates.lua, ARK_ZoneContient)
    for _, zone in ipairs(zones) do
        if ARK_ZoneContient(zone, pos) then
            return true
        end
    end

    return false
end

