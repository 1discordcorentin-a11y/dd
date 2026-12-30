-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/oxygen/cl_underwater_fx.lua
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
-- Flou + tinte bleue sous l'eau, fade-out propre a la sortie.
-- Calque sur le pattern Nai's UnderwaterSurfaceBlur qui marche.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

-- Kill switch : FX visuels desactives (etait temporaire pour l'event).
-- Passe a true pour reactiver.
local FX_ENABLED = false
if not FX_ENABLED then
    hook.Remove("RenderScreenspaceEffects", "ARK_UnderwaterBlur")
    hook.Remove("Think", "ARK_UnderwaterBlur_Track")
    return
end

local SETTINGS = {
    intensity   = 0.8,
    blurRadius  = 1.5,  -- petit rayon = subtil + cercles bokeh se chevauchent (lisse)
    blurPasses  = 1.3,  -- max samples = anti-pixelisation
    waterLevel  = 3,
    fadeOutTime = 3,
}

local wasUnderwater = false
local fadeOutStart  = 0

local colorTbl = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 1,
    ["$pp_colour_mulr"]       = 1,
    ["$pp_colour_mulg"]       = 1,
    ["$pp_colour_mulb"]       = 1,
}

local function ApplyEffects(intensity)
    if intensity <= 0 then return end

    -- Bokeh : appel identique au code Nai's qui marche
    DrawBokehDOF(SETTINGS.blurRadius * intensity,
                 SETTINGS.blurPasses * intensity,
                 SETTINGS.blurRadius * 2)

    -- Tinte bleue scalee sur l'intensite
    colorTbl["$pp_colour_addb"]       = 0.04 * intensity
    colorTbl["$pp_colour_mulb"]       = 1 + 0.18 * intensity
    colorTbl["$pp_colour_mulr"]       = 1 - 0.15 * intensity
    colorTbl["$pp_colour_brightness"] = -0.05 * intensity
    colorTbl["$pp_colour_contrast"]   = 1 - 0.05 * intensity
    DrawColorModify(colorTbl)
end

hook.Add("RenderScreenspaceEffects", "ARK_UnderwaterBlur", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if wasUnderwater then
        -- Plein flou tant que sous l'eau
        ApplyEffects(SETTINGS.intensity)
    elseif fadeOutStart > 0 then
        -- Fade-out a la sortie
        local elapsed = CurTime() - fadeOutStart
        if elapsed > SETTINGS.fadeOutTime then
            fadeOutStart = 0
            return
        end
        local intensity = SETTINGS.intensity - (elapsed / SETTINGS.fadeOutTime)
        ApplyEffects(intensity)
    end
end)

hook.Add("Think", "ARK_UnderwaterBlur_Track", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local isUnderwater = ply:WaterLevel() >= SETTINGS.waterLevel
    if isUnderwater then
        wasUnderwater = true
    elseif wasUnderwater then
        wasUnderwater = false
        fadeOutStart = CurTime()
    end
end)

