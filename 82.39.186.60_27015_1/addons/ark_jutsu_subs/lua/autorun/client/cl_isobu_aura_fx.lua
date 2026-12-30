-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_isobu_aura_fx.lua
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

-- Hébergé par arkaia-community.com
-- Tous droits réservés.
-- ───────────────────────────────────────────────────────────────
-- Screen FX d'activation de l'aura du chakra Sanbi.
-- Reçoit "Ark_IsobuAura_ActivationFX" du serveur (caster only).
-- Applique : ScreenFade rouge bref + post-process DrawColorModify pendant 1.5s.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local HOOK_ID  = "Ark_IsobuAura_PostProcess"
local FADE_COL = Color(180, 30, 30, 130)

-- table reutilisee (zero alloc par frame)
local isobuAuraColorTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_inv"]        = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 1,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

local function StartAuraScreenFX()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    lp:ScreenFade(SCREENFADE.IN, FADE_COL, 0.18, 0.10)

    local fStart = CurTime()
    local fDur   = 1.5

    hook.Add("RenderScreenspaceEffects", HOOK_ID, function()
        local elapsed = CurTime() - fStart
        if elapsed >= fDur then
            hook.Remove("RenderScreenspaceEffects", HOOK_ID)
            return
        end
        local frac  = elapsed / fDur
        local scale = 1 - frac

        if DrawColorModify then
            isobuAuraColorTab["$pp_colour_addr"]       = 0.10 * scale
            isobuAuraColorTab["$pp_colour_brightness"] = -0.04 * scale
            isobuAuraColorTab["$pp_colour_contrast"]   = 1 + (0.25 * scale)
            isobuAuraColorTab["$pp_colour_colour"]     = 1 + (0.20 * scale)
            isobuAuraColorTab["$pp_colour_mulr"]       = 0.06 * scale
            DrawColorModify(isobuAuraColorTab)
        end
    end)
end

net.Receive("Ark_IsobuAura_ActivationFX", function()
    local activate = net.ReadBool()
    if activate then
        StartAuraScreenFX()
    else
        hook.Remove("RenderScreenspaceEffects", HOOK_ID)
    end
end)

