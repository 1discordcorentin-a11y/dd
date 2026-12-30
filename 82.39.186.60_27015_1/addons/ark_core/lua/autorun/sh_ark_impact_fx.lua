-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_impact_fx.lua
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

if SERVER then
    util.AddNetworkString("ARK_VFX_Impact")
    AddCSLuaFile()
    return
end

ARK_VFX = ARK_VFX or {}

local IMPACT_HOOK_ID = "ARK_VFX.Impact"

local DEFAULT = {
    firstDuration            = 0.20,
    secondDelay              = 0.25,
    secondDuration           = 0.12,
    resetDelay               = 0.60,
    whiteFlashColor          = Color(255, 255, 255, 110),
    whiteFlashIn             = 0.08,
    whiteFlashHold           = 0.02,
    transitionWhiteFlashIn   = 0.05,
    transitionWhiteFlashHold = 0.02,
    phase1AddWhite           = 0.06,
    phase1Invert             = 0.01,
    phase1Brightness         = 0.08,
    phase1Contrast           = 0.28,
    phase2Brightness         = -0.06,
    phase2Contrast           = 0.28,
    phase2Invert             = 0.09,
    randomWhiteBoost         = 0.04,
    randomBlackBoost         = 0.06,
    randomWhiteAdd           = 0.03,
    randomBlackInvert        = 0.04,
    sobelStrength            = 0.005,
    mbForward                = 0.10,
    mbStrength               = 0.35,
    mbDelay                  = 0.01,
    secondScale              = 0.70,
}

local function BuildCfg(t)
    local c = {}
    for k, v in pairs(DEFAULT) do c[k] = v end
    if t then
        for k, v in pairs(t) do c[k] = v end
    end
    return c
end

local function ResetState()
    if ARK_VFX._ImpactHook then
        hook.Remove("RenderScreenspaceEffects", IMPACT_HOOK_ID)
        ARK_VFX._ImpactHook = nil
    end
    ARK_VFX._ImpactState = nil
end

-- table reutilisee (zero alloc par frame)
local impactPhase1ColorTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_inv"]        = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 0,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

-- table reutilisee (zero alloc par frame)
local impactPhase2ColorTab = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_inv"]        = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 0,
    ["$pp_colour_mulr"]       = 0,
    ["$pp_colour_mulg"]       = 0,
    ["$pp_colour_mulb"]       = 0,
}

local function EnsureHook()
    if ARK_VFX._ImpactHook then return end
    ARK_VFX._ImpactHook = true

    hook.Add("RenderScreenspaceEffects", IMPACT_HOOK_ID, function()
        local s = ARK_VFX._ImpactState
        if not s then ResetState() return end

        local now = CurTime()
        if now >= (s.overallEndTime or 0) then ResetState() return end

        local phaseEnd = s.phaseEndTime or 0
        if now >= phaseEnd then return end

        local cfg   = s.cfg or DEFAULT
        local dur   = math.max(s.phaseDuration or 0.0001, 0.0001)
        local frac  = 1 - math.Clamp((phaseEnd - now) / dur, 0, 1)
        local scale = (s.scale or 1) * (1 - frac)

        if DrawMotionBlur then
            DrawMotionBlur(cfg.mbForward, cfg.mbStrength * scale, cfg.mbDelay)
        end

        if (s.phase or 0) == 0 then
            impactPhase1ColorTab["$pp_colour_addr"]       = cfg.phase1AddWhite * scale
            impactPhase1ColorTab["$pp_colour_addg"]       = cfg.phase1AddWhite * scale
            impactPhase1ColorTab["$pp_colour_addb"]       = cfg.phase1AddWhite * scale
            impactPhase1ColorTab["$pp_colour_inv"]        = cfg.phase1Invert * scale
            impactPhase1ColorTab["$pp_colour_brightness"] = cfg.phase1Brightness * scale
            impactPhase1ColorTab["$pp_colour_contrast"]   = 1 + (cfg.phase1Contrast * scale)
            DrawColorModify(impactPhase1ColorTab)
        else
            impactPhase2ColorTab["$pp_colour_inv"]        = cfg.phase2Invert * scale
            impactPhase2ColorTab["$pp_colour_brightness"] = cfg.phase2Brightness * scale
            impactPhase2ColorTab["$pp_colour_contrast"]   = 1 + (cfg.phase2Contrast * scale)
            DrawColorModify(impactPhase2ColorTab)
        end

        if DrawSobel then
            DrawSobel(cfg.sobelStrength * scale)
        end
    end)
end

function ARK_VFX.PlayImpact(tConfig)
    local cfg = BuildCfg(tConfig)
    local lp  = LocalPlayer()
    if not IsValid(lp) then return end

    ARK_VFX._ImpactToken = (ARK_VFX._ImpactToken or 0) + 1
    local token = ARK_VFX._ImpactToken

    local toneBias  = math.Rand(-1, 1)
    local whiteBias = math.max(toneBias, 0)
    local blackBias = math.max(-toneBias, 0)
    cfg.phase1Brightness = cfg.phase1Brightness + (cfg.randomWhiteBoost * whiteBias)
    cfg.phase1AddWhite   = cfg.phase1AddWhite   + (cfg.randomWhiteAdd   * whiteBias)
    cfg.phase2Brightness = cfg.phase2Brightness - (cfg.randomBlackBoost * blackBias)
    cfg.phase2Invert     = cfg.phase2Invert     + (cfg.randomBlackInvert * blackBias)
    cfg.firstDuration    = math.max(cfg.firstDuration, cfg.secondDelay)

    local function SetState(iPhase, iDur, fScale)
        local now = CurTime()
        ARK_VFX._ImpactState = {
            token          = token,
            phase          = iPhase,
            scale          = fScale or 1,
            cfg            = cfg,
            phaseDuration  = iDur,
            phaseStartTime = now,
            phaseEndTime   = now + iDur,
            overallEndTime = now + cfg.resetDelay,
        }
    end

    SetState(0, cfg.firstDuration, 1)
    lp:ScreenFade(SCREENFADE.IN, cfg.whiteFlashColor, cfg.whiteFlashIn, cfg.whiteFlashHold)
    EnsureHook()

    timer.Simple(cfg.secondDelay, function()
        if not IsValid(lp) then return end
        if ARK_VFX._ImpactToken ~= token then return end
        lp:ScreenFade(SCREENFADE.IN, cfg.whiteFlashColor, cfg.transitionWhiteFlashIn, cfg.transitionWhiteFlashHold)
        SetState(1, cfg.secondDuration, cfg.secondScale)
    end)

    timer.Simple(cfg.resetDelay, function()
        if ARK_VFX._ImpactToken ~= token then return end
        ResetState()
    end)
end

net.Receive("ARK_VFX_Impact", function()
    local pOwner  = net.ReadEntity()
    local pVictim = net.ReadEntity()
    local lp      = LocalPlayer()
    if not IsValid(lp) then return end
    if lp ~= pOwner and lp ~= pVictim then return end
    ARK_VFX.PlayImpact()
end)

