-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/atelier/ark_atelier_fonts.lua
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
-- Arkaïa — Atelier — polices JANSINA (tailles du design 1920, mises
-- à l'échelle de l'écran). Recrées au changement de résolution.
-- ───────────────────────────────────────────────────────────────

ArkAtelier = ArkAtelier or {}
ArkAtelier.Fonts = ArkAtelier.Fonts or {}

-- Tailles de référence à 1920 de large, mises à l'échelle par la hauteur.
local SIZES = { 12, 14, 15, 16, 17, 18, 20, 24, 30, 40, 48, 110 }

local lastStageW = 0

-- Largeur du "stage" 16/9 centré (identique au HTML : min(100vw, 177.78vh)).
function ArkAtelier.StageRect()
    local w = math.min(ScrW(), ScrH() * 16 / 9)
    local h = w * 9 / 16
    return math.floor((ScrW() - w) / 2), math.floor((ScrH() - h) / 2), w, h
end

function ArkAtelier.RebuildFonts()
    local _, _, stageW = ArkAtelier.StageRect()
    if stageW == lastStageW then return end
    lastStageW = stageW
    local scale = stageW / 1920
    for _, s in ipairs(SIZES) do
        surface.CreateFont("ArkAtelier_" .. s, {
            font = "JANSINA",
            size = math.max(6, math.Round(s * scale)),
            weight = 400,
            antialias = true,
        })
    end
end

-- Nom de police pour une taille @1920 (arrondie à la taille connue la + proche).
function ArkAtelier.Font(size1920)
    local best, bd = 16, math.huge
    for _, s in ipairs(SIZES) do
        local d = math.abs(s - size1920)
        if d < bd then bd, best = d, s end
    end
    return "ArkAtelier_" .. best
end

ArkAtelier.RebuildFonts()

