-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/alchimie/ark_alch_fonts.lua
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

-- ───────────────────────────────────────────────────────────────
-- Arkaïa — Alchimie — polices JANSINA (tailles du design 1920, mises
-- à l'échelle de l'écran). Recrées au changement de résolution.
-- ───────────────────────────────────────────────────────────────

ArkAlchimie = ArkAlchimie or {}
ArkAlchimie.Fonts = ArkAlchimie.Fonts or {}

local SIZES = { 12, 14, 15, 16, 18, 20, 24, 25, 32, 40, 48, 110 }

local lastStageW = 0

function ArkAlchimie.StageRect()
    local w = math.min(ScrW(), ScrH() * 16 / 9)
    local h = w * 9 / 16
    return math.floor((ScrW() - w) / 2), math.floor((ScrH() - h) / 2), w, h
end

function ArkAlchimie.RebuildFonts()
    local _, _, stageW = ArkAlchimie.StageRect()
    if stageW == lastStageW then return end
    lastStageW = stageW
    local scale = stageW / 1920
    for _, s in ipairs(SIZES) do
        surface.CreateFont("ArkAlchimie_" .. s, {
            font = "JANSINA",
            size = math.max(6, math.Round(s * scale)),
            weight = 400,
            antialias = true,
        })
    end
end

function ArkAlchimie.Font(size1920)
    local best, bd = 16, math.huge
    for _, s in ipairs(SIZES) do
        local d = math.abs(s - size1920)
        if d < bd then bd, best = d, s end
    end
    return "ArkAlchimie_" .. best
end

ArkAlchimie.RebuildFonts()

