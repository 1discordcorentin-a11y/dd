-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/metiers/ark_met_fonts.lua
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

-- ============================================================================
--  MÉTIERS — LES POLICES
--
--  DEUX FAMILLES, ET C'EST VOULU.
--
--  `ArkMetiers_*` — JANSINA — porte le texte courant : descriptions, mentors,
--  étiquettes. Elle se lit bien en petit.
--
--  `ArkMetiersT_*` — Chinese Rocks — porte les TITRES, en capitales. C'est la
--  police d'affichage de la charte du serveur (`ArkUI_Display`), celle des
--  bandeaux et des grands titres partout ailleurs.
--
--  POURQUOI PAS JANSINA POUR LES TITRES. Ses capitales sont décoratives : un
--  titre en JANSINA rend des lettres à empattements tarabiscotés qui se lisent
--  mal en grand, et qui ne ressemblent à rien d'autre sur ce serveur. Les
--  titres sont ce qu'on voit en premier ; ils doivent dire d'où ils viennent.
--
--  Les deux suivent le même facteur d'échelle — celui du cadre 16/9 de cet
--  écran, PAS `ScrH()/1080`. Mélanger les deux échelles est l'erreur qui a
--  rogné du texte sur presque tous les écrans convertis (CLAUDE.md §26).
-- ============================================================================

ArkMetiers = ArkMetiers or {}

local SIZES  = { 15, 16, 17, 20, 22, 24, 32, 38, 40, 52 }
local TITRES = { 17, 20, 22, 24, 32, 38, 44, 52, 64 }
local lastStageW = 0

function ArkMetiers.StageRect()
    local w = math.min(ScrW(), ScrH() * 16 / 9)
    local h = w * 9 / 16
    return math.floor((ScrW() - w) / 2), math.floor((ScrH() - h) / 2), w, h
end

function ArkMetiers.RebuildFonts()
    local _, _, stageW = ArkMetiers.StageRect()
    if stageW == lastStageW then return end
    lastStageW = stageW
    local scale = stageW / 1920

    for _, s in ipairs(SIZES) do
        surface.CreateFont("ArkMetiers_" .. s, {
            font = "JANSINA", size = math.max(6, math.Round(s * scale)),
            weight = 400, antialias = true,
        })
    end

    -- Les titres. `extended` est nécessaire : ces écrans affichent « É », « — »
    -- et « ⚠ », et une police sans jeu étendu les rend en carrés vides.
    for _, s in ipairs(TITRES) do
        surface.CreateFont("ArkMetiersT_" .. s, {
            font = "Chinese Rocks Rg", size = math.max(6, math.Round(s * scale)),
            weight = 500, antialias = true, extended = true,
        })
    end
end

--- La police de TITRE la plus proche d'une taille de référence.
function ArkMetiers.Titre(size1920)
    local best, bd = 32, math.huge
    for _, s in ipairs(TITRES) do
        local d = math.abs(s - size1920)
        if d < bd then bd, best = d, s end
    end
    return "ArkMetiersT_" .. best
end

function ArkMetiers.Font(size1920)
    local best, bd = 20, math.huge
    for _, s in ipairs(SIZES) do local d = math.abs(s - size1920) if d < bd then bd, best = d, s end end
    return "ArkMetiers_" .. best
end

ArkMetiers.RebuildFonts()

