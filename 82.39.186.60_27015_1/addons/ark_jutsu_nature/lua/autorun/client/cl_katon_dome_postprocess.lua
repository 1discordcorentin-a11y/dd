-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_katon_dome_postprocess.lua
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

local BURN_PCF = "arkaia_burn"

local AFTER_LAST_TICK_SEC = 1

local burnPulseState = {}

local function burnEmitterAlive(fx)
    if not fx then return false end
    if fx.IsValid then return fx:IsValid() end
    return true
end

local function killBurnPulse(ply)
    local st = burnPulseState[ply]
    if not st then return end
    if st.timerName and timer.Exists(st.timerName) then
        timer.Remove(st.timerName)
    end
    if st.fx and st.fx.StopEmission then
        pcall(function()
            st.fx:StopEmission(true, true)
        end)
    end
    burnPulseState[ply] = nil
end

local function armBurnPulseShutdown(vic, tid)
    timer.Remove(tid)
    timer.Create(tid, AFTER_LAST_TICK_SEC, 1, function()
        local st = burnPulseState[vic]
        if not st or st.timerName ~= tid then return end
        if st.fx and st.fx.StopEmission then
            pcall(function()
                st.fx:StopEmission(true, true)
            end)
        end
        burnPulseState[vic] = nil
    end)
end

hook.Add("InitPostEntity", "Ark_FireDome_PrecacheBurnPCF", function()
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(BURN_PCF)
    end
end)

local function applyBurnPulse(vic)
    if not IsValid(vic) or not vic:IsPlayer() or not vic:Alive() then return end

    local tid = "ArkFireDomeBurnPulse_" .. vic:EntIndex()
    local st = burnPulseState[vic]

    if st and st.timerName and timer.Exists(st.timerName) then
        timer.Remove(st.timerName)
    end

    local fx = st and st.fx
    if not burnEmitterAlive(fx) then
        if st and st.fx and st.fx.StopEmission then
            pcall(function()
                st.fx:StopEmission(true, true)
            end)
        end
        fx = CreateParticleSystem(vic, BURN_PCF, PATTACH_ABSORIGIN_FOLLOW, 0)
        if not fx then
            -- Repli sans poignee. arkaia_burn porte un enfant sans fin
            -- (arkaia_burn_bis : emetteur continu sans duree, arkaia_88.pcf) :
            -- pose par ParticleEffect, a point fixe, rien ne l'arretait tant que
            -- la victime restait connectee. L'outil de ark_particules coupe cet
            -- enfant AFTER_LAST_TICK_SEC apres la pulsation, comme
            -- armBurnPulseShutdown dans la voie normale ; la gerbe de 3 s du
            -- parent va au bout. Meme systeme, meme point.
            if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
                ARK_PARTICULES.PoserLocal(BURN_PCF, vic:GetPos() + Vector(0, 0, 40), angle_zero, AFTER_LAST_TICK_SEC)
            end
            burnPulseState[vic] = nil
            return
        end
        burnPulseState[vic] = { fx = fx, timerName = tid }
    else
        burnPulseState[vic].timerName = tid
    end

    armBurnPulseShutdown(vic, tid)
end

-- Message BATCHE : le serveur envoie tous les brules du tick d'un coup
-- (WriteUInt count + N WriteEntity) au lieu d'un message par victime =>
-- 1 net/tick au lieu de N (fix spam NET_GUARD).
net.Receive("Ark_FireDome_BurnPulse", function()
    local n = net.ReadUInt(8)
    for _ = 1, n do
        applyBurnPulse(net.ReadEntity())
    end
end)

hook.Add("EntityRemoved", "JutsuFireDome_BurnPulse_Cleanup", function(ent)
    if ent:IsPlayer() then
        killBurnPulse(ent)
    end
end)

local intensity = 0

local EFFECT_STRENGTH = 0.8
local FADE_IN_SPEED = 7
local FADE_OUT_SPEED = 2.5

hook.Add("Think", "JutsuFireDome_PP_Think", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local target = lp:GetNWInt("Ark_FireDomePP", 0) > 0 and 1 or 0
    local spd = (target > intensity) and FADE_IN_SPEED or FADE_OUT_SPEED
    intensity = Lerp(FrameTime() * spd, intensity, target)

    if intensity < 0.002 then
        intensity = 0
    elseif intensity > 0.998 then
        intensity = 1
    end
end)

-- table reutilisee (zero alloc par frame)
local fireDomePpColorTab = {
    ["$pp_colour_inv"] = 0,
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 1,
    ["$pp_colour_mulg"] = 1,
    ["$pp_colour_mulb"] = 1,
}

hook.Add("RenderScreenspaceEffects", "JutsuFireDome_PP_Render", function()
    if intensity <= 0 then return end

    if ARK_ResetPpColourSingleton then
        ARK_ResetPpColourSingleton()
    end

    local t = intensity * EFFECT_STRENGTH

    DrawMotionBlur(0.22 * t, 0.55, 0.035 * t + 0.02)

    DrawMaterialOverlay("slayn/arkaia/arkaia_effects/water_warp01", 0.078 * t)

    fireDomePpColorTab["$pp_colour_addr"] = 0.28 * t
    fireDomePpColorTab["$pp_colour_addg"] = 0.02 * t
    fireDomePpColorTab["$pp_colour_addb"] = 0
    fireDomePpColorTab["$pp_colour_brightness"] = -0.02 * t
    fireDomePpColorTab["$pp_colour_contrast"] = 1 + 0.28 * t
    fireDomePpColorTab["$pp_colour_colour"] = 1 + 0.45 * t
    fireDomePpColorTab["$pp_colour_mulr"] = 1 + 0.35 * t
    fireDomePpColorTab["$pp_colour_mulg"] = math.max(0.12, 1 - 0.78 * t)
    fireDomePpColorTab["$pp_colour_mulb"] = math.max(0.08, 1 - 0.88 * t)
    DrawColorModify(fireDomePpColorTab)

    local br = 1
    local bg = math.Clamp(0.1 + 0.22 * (1 - t), 0, 1)
    local bb = math.Clamp(0.03 + 0.12 * (1 - t), 0, 1)
    DrawBloom(
        0.55 - 0.2 * t,
        2.2 + 1.8 * t,
        10 + 6 * t,
        10 + 6 * t,
        3,
        1 + 0.35 * t,
        br,
        bg,
        bb
    )
end)

