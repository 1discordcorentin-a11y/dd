-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_kuton_fragmentation_realite_fx.lua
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

if not CLIENT then return end

local CHROMA_PEAK = 50
local SINGULARITY_RAMPE_SEC = 0.7

local lastSingularitySig = 0
local lastFragmentSig = 0

local singularityRampStart, singularityRampEnd = nil, nil
local fragmentRampStart, fragmentRampEnd = nil, nil

local lastScaf = { on = nil, val = nil }

local function ArkKutonApplyChromaticAberration(intensity)
    local cvOn = GetConVar("pp_scaf")
    local cvInt = GetConVar("pp_scaf_intensity")
    if not cvOn or not cvInt then return end

    intensity = math.Clamp(tonumber(intensity) or 0, 0, CHROMA_PEAK)
    if intensity <= 0 then
        if lastScaf.on ~= false then
            RunConsoleCommand("pp_scaf", "0")
            lastScaf.on = false
            lastScaf.val = nil
        end
        return
    end

    local changed = lastScaf.on ~= true
        or not lastScaf.val
        or math.abs(lastScaf.val - intensity) >= 0.02
    if not changed then return end

    if lastScaf.on ~= true then
        RunConsoleCommand("pp_scaf", "1")
        lastScaf.on = true
    end
    RunConsoleCommand("pp_scaf_intensity", string.format("%.4f", intensity))
    lastScaf.val = intensity
end

local function rampLinear(peak, t0, t1, now)
    if not t0 or not t1 or t1 <= t0 then return 0 end
    if now >= t1 then return 0 end
    if now <= t0 then return peak end
    return peak * ((t1 - now) / (t1 - t0))
end

hook.Add("Think", "Ark_Kuton_ChromaticAberration_PP", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then
        ArkKutonApplyChromaticAberration(0)
        return
    end

    local rt = RealTime()

    local sSig = lp:GetNWInt("Ark_KutonSingularityChromaSig", 0)
    if sSig ~= lastSingularitySig then
        lastSingularitySig = sSig
        singularityRampStart = rt
        singularityRampEnd = rt + SINGULARITY_RAMPE_SEC
    end

    local fSig = lp:GetNWInt("Ark_KutonFragmentChromaSig", 0)
    if fSig ~= lastFragmentSig then
        lastFragmentSig = fSig
        local dur = lp:GetNWFloat("Ark_KutonFragmentChromaDur", 2)
        dur = math.max(0.05, dur)
        fragmentRampStart = rt
        fragmentRampEnd = rt + dur
    end

    local inten = 0
    if fragmentRampEnd and rt < fragmentRampEnd then
        inten = rampLinear(CHROMA_PEAK, fragmentRampStart, fragmentRampEnd, rt)
    elseif singularityRampEnd and rt < singularityRampEnd then
        inten = rampLinear(CHROMA_PEAK, singularityRampStart, singularityRampEnd, rt)
    end

    ArkKutonApplyChromaticAberration(inten)
end)

