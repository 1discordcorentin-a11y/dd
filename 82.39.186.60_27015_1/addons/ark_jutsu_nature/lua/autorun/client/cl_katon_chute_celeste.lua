-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_katon_chute_celeste.lua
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

local RING_SEGS = 88
local RING_Z_OFF = 2

local RING_MAX_DRAW_DIST = 9000

-- Geometrie fixe ; le centre et le rayon restent evalues a chaque rendu.
local ringCos, ringSin = {}, {}
for i = 0, RING_SEGS do
    local a = (i / RING_SEGS) * math.pi * 2
    ringCos[i], ringSin[i] = math.cos(a), math.sin(a)
end
local ringP1, ringP2 = Vector(), Vector()

local function ccGroundPosUnder(ply)
    if not IsValid(ply) then return nil end
    local p = ply:GetPos()
    local tr = util.TraceLine({
        start = p + Vector(0, 0, 24),
        endpos = p - Vector(0, 0, 8192),
        filter = ply,
        mask = MASK_SOLID,
    })
    if tr.Hit then
        return tr.HitPos + tr.HitNormal * RING_Z_OFF
    end
    return p
end

local function ccDrawSunRingPass(center, radius, segs, col)
    if radius < 4 then return end
    for i = 1, segs do
        ringP1:SetUnpacked(ringCos[i - 1] * radius, ringSin[i - 1] * radius, 0)
        ringP2:SetUnpacked(ringCos[i] * radius, ringSin[i] * radius, 0)
        ringP1:Add(center)
        ringP2:Add(center)
        render.DrawLine(ringP1, ringP2, col, false)
    end
end

-- Active Set : peuple par ARK_FxScan (5Hz) avec les casters Ark_ChuteSunActive.
-- Declare AVANT les hooks pour etre capturable en upvalue.
local sunActive = {}

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

ARK_FxScan.RegisterBool("Ark_ChuteSunActive", sunActive)

hook.Add("PostDrawTranslucentRenderables", "ArkCC_SunRangeRing", function()
    -- Early-bail : personne ne cast -> zero scan/NW read (etait un
    -- player.GetAll() + GetNWBool par joueur a chaque frame en war).
    if not next(sunActive) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local cam = EyePos()
    local segs = RING_SEGS

    for caster in pairs(sunActive) do
        if IsValid(caster) and caster:Alive() then
            local r = caster:GetNWFloat("Ark_ChuteSunRadius", 0)
            if r >= 32 then
                local center = ccGroundPosUnder(caster)
                if center then
                    if cam:Distance(center) <= RING_MAX_DRAW_DIST + r then
                        local seed = caster:EntIndex() * 0.41
                        local t = CurTime()
                        local pulse = 0.7 + 0.3 * math.sin(t * 3.05 + seed)
                        local glimmer = 0.88 + 0.12 * math.sin(t * 6.8 + seed * 1.7)
                        local shine = pulse * glimmer
                        local isSelf = (caster == lp)
                        local coreA = math.floor((isSelf and 210 or 175) * shine)
                        local hotA = math.floor((isSelf and 115 or 92) * pulse)

                        render.SetColorMaterial()

                        ccDrawSunRingPass(center, r + 18, segs, Color(255, 190, 110, math.floor(22 * shine)))
                        ccDrawSunRingPass(center, r + 9, segs, Color(255, 205, 95, math.floor(38 * pulse)))
                        ccDrawSunRingPass(center, r + 3, segs, Color(255, 220, 100, math.floor(55 * glimmer)))
                        ccDrawSunRingPass(center, r, segs, Color(255, 230, 140, coreA))
                        ccDrawSunRingPass(center, math.max(r - 6, r * 0.993), segs, Color(255, 248, 200, hotA))
                    end
                end
            end
        end
    end
end)

local sunBlend = 0
local FADE_IN_SPD = 3.0
local FADE_OUT_SPD = 4.5

hook.Add("Think", "ArkCC_SunPPThink", function()
    if not next(sunActive) and sunBlend <= 0 then return end   -- 19/12/2026 : avant LocalPlayer, meme sortie
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local want = 0
    if next(sunActive) then
        local lpPos = lp:GetPos()
        for p in pairs(sunActive) do
            if IsValid(p) and p:Alive() then
                local rad = p:GetNWFloat("Ark_ChuteSunRadius", 0)
                if rad > 1 and lpPos:DistToSqr(p:GetPos()) <= rad * rad then
                    want = 1
                    break
                end
            end
        end
    end

    local spd = (want > sunBlend) and FADE_IN_SPD or FADE_OUT_SPD
    sunBlend = Lerp(FrameTime() * spd, sunBlend, want)
    if sunBlend < 0.002 then sunBlend = 0 end
    if sunBlend > 0.998 then sunBlend = 1 end
end)

-- table reutilisee (zero alloc par frame)
local sunPpColorTab = {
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

hook.Add("RenderScreenspaceEffects", "ArkCC_SunPP", function()
    if sunBlend <= 0 then return end
    if ARK_ResetPpColourSingleton then
        ARK_ResetPpColourSingleton()
    end

    local t = sunBlend * 0.38

    sunPpColorTab["$pp_colour_addr"] = 0.16 * t
    sunPpColorTab["$pp_colour_addg"] = 0.08 * t
    sunPpColorTab["$pp_colour_addb"] = 0.015 * t
    sunPpColorTab["$pp_colour_brightness"] = 0.05 * t
    sunPpColorTab["$pp_colour_contrast"] = 1 + 0.07 * t
    sunPpColorTab["$pp_colour_colour"] = 1 + 0.1 * t
    sunPpColorTab["$pp_colour_mulr"] = 1 + 0.22 * t
    sunPpColorTab["$pp_colour_mulg"] = math.max(0.75, 1 - 0.05 * t)
    sunPpColorTab["$pp_colour_mulb"] = math.max(0.55, 1 - 0.2 * t)
    DrawColorModify(sunPpColorTab)

    DrawBloom(
        0.58,
        1.05 + 0.55 * t,
        7,
        7,
        2,
        1 + 0.12 * t,
        1,
        math.Clamp(0.14 + 0.08 * (1 - t), 0, 1),
        math.Clamp(0.05 + 0.04 * (1 - t), 0, 1)
    )
end)

local PFX_SUN_AURA_1 = "arkaia_1_susanoo_aura_red"
local PFX_SUN_AURA_2 = "arkaia_taijutsu_aura_saiyan_bis_a_suna_2"

local sunAuraByCaster = {}

local function ccKillSunAuraSlot(slot)
    if not slot then return end
    for i = 1, 2 do
        local fx = slot[i]
        if fx then
            if fx.StopEmission then
                pcall(function()
                    fx:StopEmission(true, true)
                end)
            end
            slot[i] = nil
        end
    end
end

local function ccSunAuraFxAlive(fx)
    if not fx then return false end
    if fx.IsValid then
        local ok, v = pcall(function()
            return fx:IsValid()
        end)
        return ok and v
    end
    return true
end

local function ccEnsureSunAuraOnPlayer(ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if not CreateParticleSystem then return end
    local idx = ply:EntIndex()
    if not sunAuraByCaster[idx] then
        sunAuraByCaster[idx] = { nil, nil }
    end
    local slot = sunAuraByCaster[idx]
    local names = { PFX_SUN_AURA_1, PFX_SUN_AURA_2 }
    for i = 1, 2 do
        if not ccSunAuraFxAlive(slot[i]) then
            local ok, res = pcall(CreateParticleSystem, ply, names[i], PATTACH_ABSORIGIN_FOLLOW, 0)
            slot[i] = (ok and res) or nil
            if not slot[i] and ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
                -- Repli sans poignee. Les deux auras sont des emetteurs continus
                -- SANS duree (arkaia_water_particle_2.pcf, arkaia_door_dup1.pcf) :
                -- posees par ParticleEffect, a point fixe, elles restaient a vie,
                -- et ce repli repasse a chaque reparation (ArkCC_SunAura_Repair,
                -- toutes les 0,5 s) : une aura sans fin de plus a chaque passage.
                -- L'outil de ark_particules coupe chaque pose a la reparation
                -- suivante, qui en repose une sur le joueur. Meme systeme, meme point.
                ARK_PARTICULES.PoserLocal(names[i], ply:GetPos() + Vector(0, 0, 40), angle_zero, 0.5)
            end
        end
    end
end

hook.Add("InitPostEntity", "ArkCC_SunAuraPrecache", function()
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(PFX_SUN_AURA_1)
        game.PrecacheParticleSystem(PFX_SUN_AURA_2)
    end
end)

timer.Create("ArkCC_SunAura_Repair", 0.5, 0, function()
    if not next(sunActive) and not next(sunAuraByCaster) then return end   -- 19/12/2026 : rien a poser ni a retirer
    local want = {}
    for p in pairs(sunActive) do
        if IsValid(p) and p:Alive() then
            local idx = p:EntIndex()
            want[idx] = true
            ccEnsureSunAuraOnPlayer(p)
        end
    end
    local toClear = {}
    for idx, slot in pairs(sunAuraByCaster) do
        if not want[idx] then
            ccKillSunAuraSlot(slot)
            toClear[#toClear + 1] = idx
        end
    end
    for _, idx in ipairs(toClear) do
        sunAuraByCaster[idx] = nil
    end
end)

hook.Add("EntityRemoved", "ArkCC_SunAuraCleanup", function(ent)
    if not ent:IsPlayer() then return end
    local idx = ent:EntIndex()
    local slot = sunAuraByCaster[idx]
    if slot then
        ccKillSunAuraSlot(slot)
        sunAuraByCaster[idx] = nil
    end
end)

