-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_shukaku_aura_fx.lua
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

-- Post-process screen FX déclenché à l'activation de l'Aura de
-- Chakra Bestial (RP + PVP). ScreenFade orangé + DrawColorModify
-- en pulse pendant 1.5s côté caster uniquement.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

local FADE_COLOR = Color(220, 160, 60, 100)
local PULSE_DUR  = 1.5

local active = false
local startTime = 0

net.Receive("Ark_ShukakuAura_ActivationFX", function()
    local on = net.ReadBool()
    if not on then active = false return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    lp:ScreenFade(SCREENFADE.IN, FADE_COLOR, 0.20, 0.05)
    active = true
    startTime = CurTime()

    timer.Simple(PULSE_DUR + 0.05, function() active = false end)
end)

-- table reutilisee (zero alloc par frame)
local shukakuPulseColorTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 1,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

hook.Add("RenderScreenspaceEffects", "Ark_ShukakuAuraFX_Pulse", function()
    if not active then return end

    local elapsed = CurTime() - startTime
    if elapsed >= PULSE_DUR then active = false return end

    local frac = 1 - (elapsed / PULSE_DUR)

    shukakuPulseColorTab["$pp_colour_addr"]       = 0.06 * frac
    shukakuPulseColorTab["$pp_colour_addg"]       = 0.04 * frac
    shukakuPulseColorTab["$pp_colour_brightness"] = 0.04 * frac
    shukakuPulseColorTab["$pp_colour_contrast"]   = 1 + (0.20 * frac)
    DrawColorModify(shukakuPulseColorTab)
end)

