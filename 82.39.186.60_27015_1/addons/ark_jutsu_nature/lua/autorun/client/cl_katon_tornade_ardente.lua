-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_katon_tornade_ardente.lua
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

if not ARK_EA_CINE then
    include("autorun/sh_katon_tornade_ardente.lua")
end

local ppIntensity = 0
local explosionKillSeq = 0

local arkEaPulse = nil

local arkEaBwPulseQueue = {}
local matArkEaBw = Material("pp/colour")
matArkEaBw:SetTexture("$fbtexture", render.GetScreenEffectTexture())

local function arkEaResetPpColourMaterial(m)
    if ARK_ResetPpColourSingleton then
        ARK_ResetPpColourSingleton()
    else
        m:SetFloat("$pp_colour_inv", 0)
        m:SetFloat("$pp_colour_addr", 0)
        m:SetFloat("$pp_colour_addg", 0)
        m:SetFloat("$pp_colour_addb", 0)
        m:SetFloat("$pp_colour_brightness", 0)
        m:SetFloat("$pp_colour_contrast", 1)
        m:SetFloat("$pp_colour_mulr", 1)
        m:SetFloat("$pp_colour_mulg", 1)
        m:SetFloat("$pp_colour_mulb", 1)
        m:SetFloat("$pp_colour_colour", 1)
    end
end

local function arkEaDrawBwDark()
    render.CopyRenderTargetToTexture(render.GetScreenEffectTexture())
    matArkEaBw:SetFloat("$pp_colour_addr", 0)
    matArkEaBw:SetFloat("$pp_colour_addg", 0)
    matArkEaBw:SetFloat("$pp_colour_addb", 0)
    matArkEaBw:SetFloat("$pp_colour_brightness", 0)
    matArkEaBw:SetFloat("$pp_colour_contrast", 1)
    matArkEaBw:SetFloat("$pp_colour_mulr", 0)
    matArkEaBw:SetFloat("$pp_colour_mulg", 0)
    matArkEaBw:SetFloat("$pp_colour_mulb", 0)
    matArkEaBw:SetFloat("$pp_colour_colour", 0)
    matArkEaBw:SetFloat("$pp_colour_inv", 1)
    render.SetMaterial(matArkEaBw)
    render.DrawScreenQuad()
    arkEaResetPpColourMaterial(matArkEaBw)
end

local function arkEaDrawBwLight()
    render.CopyRenderTargetToTexture(render.GetScreenEffectTexture())
    matArkEaBw:SetFloat("$pp_colour_addr", 0.06)
    matArkEaBw:SetFloat("$pp_colour_addg", 0.06)
    matArkEaBw:SetFloat("$pp_colour_addb", 0.06)
    matArkEaBw:SetFloat("$pp_colour_brightness", tonumber(ARK_EA_TIMECODE_BW_LIGHT_BRIGHTNESS) or 0.38)
    matArkEaBw:SetFloat("$pp_colour_contrast", tonumber(ARK_EA_TIMECODE_BW_LIGHT_CONTRAST) or 1.12)
    matArkEaBw:SetFloat("$pp_colour_mulr", 1)
    matArkEaBw:SetFloat("$pp_colour_mulg", 1)
    matArkEaBw:SetFloat("$pp_colour_mulb", 1)
    matArkEaBw:SetFloat("$pp_colour_colour", 1)
    matArkEaBw:SetFloat("$pp_colour_inv", 0)
    render.SetMaterial(matArkEaBw)
    render.DrawScreenQuad()
    arkEaResetPpColourMaterial(matArkEaBw)
end

local EA_BW_MENU_JUTSU_ID = "katon_tornade_ardente"

local function arkEaCfgCopy(cfg)
    local t = {}
    if not cfg then return t end
    for k, v in pairs(cfg) do
        t[k] = v
    end
    return t
end

local function arkEaResolveBwSecs()
    local dFb = tonumber(ARK_EA_TIMECODE_BW_DARK_SEC) or 0.08
    local lFb = tonumber(ARK_EA_TIMECODE_BW_LIGHT_SEC) or 0.04
    local trees = JUTSU_SKILL_TREES
    if not trees or not trees.Katon then
        return math.max(0, dFb), math.max(0, lFb)
    end
    local jdef = trees.Katon[EA_BW_MENU_JUTSU_ID]
    if not jdef or not jdef.levels then
        return math.max(0, dFb), math.max(0, lFb)
    end
    local maxLv = tonumber(jdef.max_level) or 5
    local lvl = 1
    local lp = LocalPlayer()
    if IsValid(lp) and ARK_GetJutsuLevel then
        local lv = ARK_GetJutsuLevel(lp, EA_BW_MENU_JUTSU_ID)
        if lv and lv >= 1 then
            lvl = math.min(math.floor(lv), maxLv)
        end
    end
    local cfg = jdef.levels[lvl] or jdef.levels[1]
    if not cfg then
        return math.max(0, dFb), math.max(0, lFb)
    end
    local merged = arkEaCfgCopy(cfg)
    if ARK_EQ and ARK_EQ.ApplyToConfig then
        merged = ARK_EQ.ApplyToConfig(merged, EA_BW_MENU_JUTSU_ID, lvl) or merged
    end
    local d = tonumber(merged.bw_impact_dark_sec)
    local l = tonumber(merged.bw_impact_light_sec)
    if d == nil then d = dFb end
    if l == nil then l = lFb end
    return math.max(0, d), math.max(0, l)
end

local function arkEaBwBuildPulse()
    local d, l = arkEaResolveBwSecs()
    return { d = d, l = l }
end

local function arkEaBwDequeue()
    return table.remove(arkEaBwPulseQueue, 1)
end

local function arkEaPulseBegin(p)
    if not p or (p.d <= 0 and p.l <= 0) then return false end
    local t = RealTime()
    local dE = t + p.d
    local lE = t + p.d + p.l
    arkEaPulse = { dEnd = dE, lEnd = lE }
    return true
end

function ArkEA_TriggerBwImpactFrame(_frames)
    local pulse = arkEaBwBuildPulse()
    if pulse.d <= 0 and pulse.l <= 0 then return end

    if not arkEaPulse then
        if not arkEaPulseBegin(pulse) then return end
    else
        arkEaBwPulseQueue[#arkEaBwPulseQueue + 1] = pulse
    end
end

if not ArkEABwImpactMasterHooked then
    ArkEABwImpactMasterHooked = true

    hook.Add("RenderScreenspaceEffects", "ArkEA_BwImpactFrame", function()
        if not arkEaPulse and arkEaBwPulseQueue[1] == nil then return end   -- 19/12/2026 : rien en cours ni en file
        local now = RealTime()
        if not arkEaPulse then
            local nextP = arkEaBwDequeue()
            if not nextP then
                return
            end
            if not arkEaPulseBegin(nextP) then
                return
            end
        end

        local p = arkEaPulse
        if not p then
            return
        end
        if now < p.dEnd then
            arkEaDrawBwDark()
            return
        end
        if now < p.lEnd then
            arkEaDrawBwLight()
            return
        end

        arkEaPulse = nil
    end, 400000)
end

local ambients = {}

local function arkEACleanupAmbient(castIdx)
    local a = ambients[castIdx]
    if not a then return end
    if a.loopTid and timer.Exists(a.loopTid) then timer.Remove(a.loopTid) end
    if a.hookName then hook.Remove("Think", a.hookName) end
    if a.snd then
        pcall(function()
            a.snd:Stop()
        end)
    end
    ambients[castIdx] = nil
end

net.Receive("ArkEA_ZoneAmbStart", function()
    local origin = net.ReadVector()
    local innerR = net.ReadFloat()
    local outerR = net.ReadFloat()
    local dur = net.ReadFloat()
    local castIdx = net.ReadUInt(16)

    arkEACleanupAmbient(castIdx)

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local path = ARK_EA_AMBIENT_SOUND or "ark_sound/katon/katon_explosion_ardente_ambient.wav"
    if util and util.PrecacheSound then
        util.PrecacheSound(path)
    end

    local snd = CreateSound(lp, path)
    if not snd then return end

    snd:Play()
    snd:ChangeVolume(1, 0)

    local endT = CurTime() + dur
    local hookName = "ArkEA_AmbVol_" .. castIdx
    local state = { snd = snd, endT = endT, lastVol = 1, loopTid = nil, hookName = hookName }
    ambients[castIdx] = state

    local sd = SoundDuration(path)
    if sd and sd > 0.25 and sd < dur - 0.15 then
        local loopTid = "ArkEA_AmbLoop_" .. castIdx
        state.loopTid = loopTid
        timer.Create(loopTid, math.max(0.2, sd * 0.97), 0, function()
            local st = ambients[castIdx]
            if not st or not st.snd then
                if timer.Exists(loopTid) then timer.Remove(loopTid) end
                return
            end
            if CurTime() >= st.endT then
                if timer.Exists(loopTid) then timer.Remove(loopTid) end
                return
            end
            pcall(function()
                st.snd:Stop()
                st.snd:Play()
                st.snd:ChangeVolume(st.lastVol or 0, 0)
            end)
        end)
    end

    hook.Add("Think", hookName, function()
        local st = ambients[castIdx]
        if not st or not st.snd then
            hook.Remove("Think", hookName)
            return
        end
        if CurTime() >= st.endT then
            arkEACleanupAmbient(castIdx)
            return
        end
        local p = LocalPlayer()
        if not IsValid(p) then return end
        local d = p:GetPos():Distance(origin)
        local vol
        if d <= innerR then
            vol = 1
        elseif d >= outerR then
            vol = 0
        else
            vol = 1 - (d - innerR) / math.max(outerR - innerR, 1)
        end
        vol = math.Clamp(vol, 0, 1)
        st.lastVol = vol
        pcall(function()
            st.snd:ChangeVolume(vol, 0.06)
        end)
    end)
end)

net.Receive("ArkEA_ZoneAmbStop", function()
    arkEACleanupAmbient(net.ReadUInt(16))
end)

-- Arret anticipe d'une pose de repli faite par l'outil de ark_particules
-- (ARK_PARTICULES.PoserLocal) : son numero est range sur l'entite, sous `champ`.
local function arkEA_EteindreRepli(ent, champ)
    local serie = ent[champ]
    if serie == nil then return end
    ent[champ] = nil
    if serie and ARK_PARTICULES and ARK_PARTICULES.EteindreLocal then
        ARK_PARTICULES.EteindreLocal(serie)
    end
end

local function arkEA_KillCasterGroundSnow(ply)
    if not IsValid(ply) then return end
    arkEA_EteindreRepli(ply, "ArkEA_GroundSnowSerie")
    local nm = ARK_EA_PFX_EXPLOSION_CASTER_GROUND or "arkaia_9_snowarea_ground_copy"
    local posFallback = ply.ArkEA_GroundSnowPos
    local pcsFx = ply.ArkEA_GroundSnowPCS
    local host = ply.ArkEA_GroundSnowHost
    ply.ArkEA_GroundSnowPCS = nil
    ply.ArkEA_GroundSnowHost = nil
    ply.ArkEA_GroundSnowPos = nil
    pcall(function()
        if ply.StopParticlesNamed then
            ply:StopParticlesNamed(nm)
        end
    end)
    if pcsFx then
        pcall(function()
            if pcsFx.StopEmission then
                pcsFx:StopEmission(true, true)
            elseif pcsFx.StopEmissionAndDestroyImmediately then
                pcsFx:StopEmissionAndDestroyImmediately()
            end
        end)
    end
    if IsValid(host) then
        pcall(function()
            host:StopParticles()
        end)
        host:Remove()
    end
    pcall(function()
        if ParticleEffectStop then
            local o = posFallback or ply:GetPos()
            ParticleEffectStop(nm, o)
            ParticleEffectStop(nm, o + Vector(0, 0, 32))
        end
    end)
end

local function arkEATraceGroundUnderFeet(ply)
    if not IsValid(ply) then return vector_origin end
    local feet = ply:GetPos()
    local trStart = feet + Vector(0, 0, 24)
    local tr = util.TraceLine({
        start = trStart,
        endpos = trStart + Vector(0, 0, -4096),
        filter = ply,
        mask = MASK_SOLID,
    })
    return tr.Hit and tr.HitPos or feet
end

local function arkEA_KillSpellGroundPfx(ply)
    if not IsValid(ply) then return end
    local nm = ARK_EA_PFX_SPELL_GROUND or "arkaia_futon_a_absorbe_bis_b"
    local posFallback = ply.ArkEA_SpellGroundPos
    local pcsFx = ply.ArkEA_SpellGroundPfxPCS
    local host = ply.ArkEA_SpellGroundPfxHost
    ply.ArkEA_SpellGroundPfxPCS = nil
    ply.ArkEA_SpellGroundPfxHost = nil
    ply.ArkEA_SpellGroundPos = nil
    ply.ArkEA_SpellGroundPfxDidFallback = nil
    arkEA_EteindreRepli(ply, "ArkEA_SpellGroundSerie")
    pcall(function()
        if ply.StopParticlesNamed then
            ply:StopParticlesNamed(nm)
        end
    end)
    if pcsFx then
        pcall(function()
            if pcsFx.StopEmission then
                pcsFx:StopEmission(true, true)
            elseif pcsFx.StopEmissionAndDestroyImmediately then
                pcsFx:StopEmissionAndDestroyImmediately()
            end
        end)
    end
    if IsValid(host) then
        pcall(function()
            host:StopParticles()
        end)
        host:Remove()
    end
    pcall(function()
        if ParticleEffectStop then
            local o = posFallback or ply:GetPos()
            ParticleEffectStop(nm, o)
            ParticleEffectStop(nm, o + Vector(0, 0, 32))
        end
    end)
end

local function arkEASpellGroundFxActive(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if ply.ArkEA_EACancelLocal then return false end
    if not ply:GetNWBool("ArkEA_CineActive", false) then return false end
    return ply:GetNWFloat("ArkEA_SpellEnd", 0) > CurTime()
end

local function arkEAEnsureSpellGroundPfx(ply, groundPos)
    local nm = ARK_EA_PFX_SPELL_GROUND or "arkaia_futon_a_absorbe_bis_b"
    ply.ArkEA_SpellGroundPos = groundPos
    local host = ply.ArkEA_SpellGroundPfxHost
    if IsValid(host) then
        host:SetPos(groundPos)
        return
    end
    if ply.ArkEA_SpellGroundPfxDidFallback then return end

    local mdl = ARK_EA_RING_MODEL or "models/hunter/misc/sphere025x025.mdl"
    host = ClientsideModel(mdl)
    if not IsValid(host) then
        -- Repli sans porteur. Le cercle au sol est un emetteur continu SANS
        -- duree (arkaia_2.pcf) : pose par ParticleEffect, il restait a vie,
        -- ParticleEffectStop n'existant pas. L'outil de ark_particules
        -- l'eteint a la fin du sort (ArkEA_SpellEnd), ou plus tot par
        -- arkEA_KillSpellGroundPfx. Meme systeme, meme point.
        ply.ArkEA_SpellGroundPfxDidFallback = true
        if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
            ply.ArkEA_SpellGroundSerie = ARK_PARTICULES.PoserLocal(nm, groundPos, angle_zero,
                ply:GetNWFloat("ArkEA_SpellEnd", 0) - CurTime())
        end
        return
    end
    host:SetPos(groundPos)
    host:SetColor(Color(255, 255, 255, 0))
    host:SetRenderMode(RENDERMODE_NONE)
    host:SetNoDraw(false)
    host:DrawShadow(false)
    host:SetModelScale(0.02, 0)
    ply.ArkEA_SpellGroundPfxHost = host

    local pcsFx
    if CreateParticleSystem then
        local ok, res = pcall(CreateParticleSystem, host, nm, PATTACH_ABSORIGIN_FOLLOW, 0)
        if ok and res then pcsFx = res end
    end
    if pcsFx then
        ply.ArkEA_SpellGroundPfxPCS = pcsFx
    elseif ParticleEffect then
        ParticleEffect(nm, groundPos, Angle(0, 0, 0), host)
    end
end

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

local arkEA_SpellGroundActive = {}
ARK_FxScan.RegisterBool("ArkEA_CineActive", arkEA_SpellGroundActive,
    nil,
    function(ply)
        if ply.ArkEA_SpellGroundPfxHost or ply.ArkEA_SpellGroundPfxPCS or ply.ArkEA_SpellGroundPfxDidFallback or ply.ArkEA_SpellGroundPos then
            arkEA_KillSpellGroundPfx(ply)
        end
    end
)

hook.Add("Think", "ArkEA_SpellGroundPfx", function()
    if not next(arkEA_SpellGroundActive) then return end

    for ply in pairs(arkEA_SpellGroundActive) do
        if not IsValid(ply) then continue end
        if arkEASpellGroundFxActive(ply) then
            arkEAEnsureSpellGroundPfx(ply, arkEATraceGroundUnderFeet(ply))
        elseif ply.ArkEA_SpellGroundPfxHost or ply.ArkEA_SpellGroundPfxPCS or ply.ArkEA_SpellGroundPfxDidFallback or ply.ArkEA_SpellGroundPos then
            arkEA_KillSpellGroundPfx(ply)
        end
    end
end)

local function killExplosionFX(fx, host)
    if fx then
        pcall(function()
            if fx.StopEmission then
                fx:StopEmission(true, true)
            elseif fx.StopEmissionAndDestroyImmediately then
                fx:StopEmissionAndDestroyImmediately()
            end
        end)
    end
    if IsValid(host) then
        host:StopParticles()
        host:Remove()
    end
end

local function arkEA_KillMainExplosionPfx(caster)
    if not IsValid(caster) then return end
    local tid = caster.ArkEA_ExplosionKillTimer
    if tid and timer.Exists(tid) then timer.Remove(tid) end
    caster.ArkEA_ExplosionKillTimer = nil
    killExplosionFX(caster.ArkEA_BoomPCS, caster.ArkEA_BoomHost)
    caster.ArkEA_BoomPCS = nil
    caster.ArkEA_BoomHost = nil
    local nm = caster.ArkEA_BoomPfxName
    local pos = caster.ArkEA_BoomPfxPos
    caster.ArkEA_BoomPfxName = nil
    caster.ArkEA_BoomPfxPos = nil
    if nm and pos and ParticleEffectStop then
        pcall(function()
            ParticleEffectStop(nm, pos)
            ParticleEffectStop(nm, pos + Vector(0, 0, 32))
        end)
    end
end

net.Receive("ArkEA_EndSpellCleanup", function()
    local ent = net.ReadEntity()
    if IsValid(ent) and ent == LocalPlayer() then
        ent.ArkEA_EACancelLocal = nil
    end
    arkEA_KillMainExplosionPfx(ent)
    arkEA_KillCasterGroundSnow(ent)
    arkEA_KillSpellGroundPfx(ent)
end)

net.Receive("ArkEA_TimecodedPFX", function()
    local caster = net.ReadEntity()
    local pos = net.ReadVector()
    local zoneRadius = net.ReadFloat()
    if zoneRadius < 1 then zoneRadius = 380 end
    local nCaster = ARK_EA_PFX_TIMECODE_CASTER or "arkaia_explosion_glow_2_2"
    local nZone = ARK_EA_PFX_TIMECODE_ZONE or "arkaia_battery_01_explosion_01_circular_packet_glow"
    local nFlash = ARK_EA_PFX_TIMECODE_FLASH or "arkaia_explosion_2_flash"
    local nFlare = ARK_EA_PFX_TIMECODE_FLARE or "arkaia_striderbuster_explode_flash"
    local nFlashbangAdd = ARK_EA_PFX_TIMECODE_FLASHBANG_ADD or "arkaia_1_komyoton_flashbang_add"
    local nWaveMokuton = ARK_EA_PFX_TIMECODE_WAVE_MOKUTON or "arkaia_explosion_wave_little_mokuton_2"
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(nCaster)
        game.PrecacheParticleSystem(nZone)
        game.PrecacheParticleSystem(nFlash)
        game.PrecacheParticleSystem(nFlare)
        game.PrecacheParticleSystem(nFlashbangAdd)
        game.PrecacheParticleSystem(nWaveMokuton)
    end
    if IsValid(caster) then
        pcall(function()
            if ParticleEffectAttach then
                ParticleEffectAttach(nCaster, PATTACH_ABSORIGIN_FOLLOW, caster, 0)
                ParticleEffectAttach(nFlash, PATTACH_ABSORIGIN_FOLLOW, caster, 0)
                ParticleEffectAttach(nFlare, PATTACH_ABSORIGIN_FOLLOW, caster, 0)
                ParticleEffectAttach(nFlashbangAdd, PATTACH_ABSORIGIN_FOLLOW, caster, 0)
            elseif ParticleEffect then
                local o = caster:GetPos() + Vector(0, 0, 40)
                local oc = caster:WorldSpaceCenter()
                ParticleEffect(nCaster, o, Angle(0, 0, 0), caster)
                ParticleEffect(nFlash, o, Angle(0, 0, 0), caster)
                ParticleEffect(nFlare, oc, Angle(0, 0, 0), caster)
                ParticleEffect(nFlashbangAdd, oc, Angle(0, 0, 0), caster)
            end
        end)
    end
    pcall(function()
        if ParticleEffect then
            ParticleEffect(nZone, pos, Angle(0, 0, 0), nil)
            ParticleEffect(nWaveMokuton, pos, Angle(0, 0, 0), nil)
        end
    end)

    local bwMul = tonumber(ARK_EA_TIMECODE_BW_RADIUS_MUL) or 2
    local lp = LocalPlayer()
    if IsValid(caster) and IsValid(lp) then
        local center = caster:GetPos() + Vector(0, 0, 24)
        if lp:GetPos():Distance(center) <= zoneRadius * bwMul then
            ArkEA_TriggerBwImpactFrame()
        end
    end
end)

-- Registre local des entités du jutsu : évite ents.FindByClass à chaque frame
-- (scan global + allocation de table par frame, même quand aucune tornade n'existe)
local arkEaRings = {}
local arkEaTornades = {}

-- (19/12/2026) La classe se lit des la creation : une fermeture et une minuterie ne sont plus creees que pour ces deux
-- classes, au lieu de chaque entite qui entre dans le champ du joueur (des milliers a l'arrivee dans une zone). Le
-- delai d'une image est garde pour elles.
hook.Add("OnEntityCreated", "ArkEA_TrackEnts", function(ent)
    if not IsValid(ent) then return end
    local c = ent:GetClass()
    if c ~= "jutsu_katon_ea_ring" and c ~= "jutsu_futur_katon_tornade" then return end
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        local cls = ent:GetClass()
        if cls == "jutsu_katon_ea_ring" then
            arkEaRings[ent] = true
        elseif cls == "jutsu_futur_katon_tornade" then
            arkEaTornades[ent] = true
        end
    end)
end)

hook.Add("EntityRemoved", "ArkEA_UntrackEnts", function(ent)
    arkEaRings[ent] = nil
    arkEaTornades[ent] = nil
end)

-- Seed une fois au chargement : couvre le cas lua_refresh avec des entités déjà présentes
for _, e in ipairs(ents.FindByClass("jutsu_katon_ea_ring")) do arkEaRings[e] = true end
for _, e in ipairs(ents.FindByClass("jutsu_futur_katon_tornade")) do arkEaTornades[e] = true end

hook.Add("Think", "ArkEA_RingModelScale", function()
    if not next(arkEaRings) then return end
    for e in pairs(arkEaRings) do
        if IsValid(e) and e.GetRingScale then
            local s = e:GetRingScale()
            if s and s > 0 then
                s = math.max(s, 0.02)
                -- Conserver chaque nouvelle taille et reparer un reset moteur/PVS.
                if e._ArkEAAppliedScale ~= s or e:GetModelScale() ~= e._ArkEAActualScale then
                    e:SetModelScale(s, 0)
                    e._ArkEAAppliedScale = s
                    e._ArkEAActualScale = e:GetModelScale()
                end
            end
        end
    end
end)

net.Receive("ArkEA_ExplosionFX", function()
    local p = net.ReadVector()
    local spellEndT = net.ReadFloat()
    local caster = net.ReadEntity()

    local name = ARK_EA_PFX_EXPLOSION or "arkaia_explosion_3_2"
    local groundPfx = ARK_EA_PFX_EXPLOSION_CASTER_GROUND or "arkaia_9_snowarea_ground_copy"
    if game.PrecacheParticleSystem then
        game.PrecacheParticleSystem(name)
        game.PrecacheParticleSystem(groundPfx)
    end

    -- Duree de l'explosion et de la neige au sol, calculee avant les poses
    -- pour que les replis sans porteur (plus bas) la donnent a l'outil.
    local maxT = math.max(0.05, (ARK_EA_SPELL_TOTAL_SEC or 14) - (ARK_EA_EXPLOSION_DELAY_SEC or 2))
    if spellEndT and spellEndT > CurTime() then
        maxT = math.max(0.05, spellEndT - CurTime())
    end

    if IsValid(caster) then
        arkEA_KillMainExplosionPfx(caster)
        pcall(function()
            local feet = caster:GetPos()
            local trStart = feet + Vector(0, 0, 24)
            local tr = util.TraceLine({
                start = trStart,
                endpos = trStart + Vector(0, 0, -4096),
                filter = caster,
                mask = MASK_SOLID,
            })
            local groundPos = tr.Hit and tr.HitPos or feet
            caster.ArkEA_GroundSnowPos = groundPos

            local oldFx = caster.ArkEA_GroundSnowPCS
            local oldHost = caster.ArkEA_GroundSnowHost
            caster.ArkEA_GroundSnowPCS = nil
            caster.ArkEA_GroundSnowHost = nil
            arkEA_EteindreRepli(caster, "ArkEA_GroundSnowSerie")
            if oldFx then
                pcall(function()
                    if oldFx.StopEmission then
                        oldFx:StopEmission(true, true)
                    end
                end)
            end
            if IsValid(oldHost) then
                oldHost:StopParticles()
                oldHost:Remove()
            end

            local snowHost = ClientsideModel("models/hunter/misc/sphere025x025.mdl")
            if not IsValid(snowHost) then
                -- Repli sans porteur. La neige au sol est un emetteur continu
                -- SANS duree (arkaia_hyoton.pcf) : posee par ParticleEffect, elle
                -- restait a vie, ParticleEffectStop n'existant pas. L'outil de
                -- ark_particules l'eteint a maxT, comme le nettoyage prevu, ou plus
                -- tot par arkEA_KillCasterGroundSnow. Meme systeme, meme point.
                if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
                    caster.ArkEA_GroundSnowSerie = ARK_PARTICULES.PoserLocal(groundPfx, groundPos, angle_zero, maxT)
                end
                return
            end
            snowHost:SetPos(groundPos)
            snowHost:SetColor(Color(255, 255, 255, 0))
            snowHost:SetRenderMode(RENDERMODE_NONE)
            snowHost:SetNoDraw(false)
            snowHost:DrawShadow(false)
            snowHost:SetModelScale(0.02, 0)
            caster.ArkEA_GroundSnowHost = snowHost

            local pcsFx
            if CreateParticleSystem then
                local ok, res = pcall(CreateParticleSystem, snowHost, groundPfx, PATTACH_ABSORIGIN_FOLLOW, 0)
                if ok and res then
                    pcsFx = res
                end
            end
            if pcsFx then
                caster.ArkEA_GroundSnowPCS = pcsFx
            elseif ParticleEffect then
                ParticleEffect(groundPfx, groundPos, Angle(0, 0, 0), snowHost)
            end
        end)
    end

    local casterForSnow = caster
    timer.Simple(maxT, function()
        arkEA_KillCasterGroundSnow(casterForSnow)
    end)

    local fx
    local host

    if CreateParticleSystemNoEntity then
        local ok, res = pcall(CreateParticleSystemNoEntity, name, p, Angle(0, 0, 0))
        if ok then fx = res end
    end

    if not fx then
        host = ClientsideModel("models/hunter/misc/sphere025x025.mdl")
        if IsValid(host) then
            host:SetPos(p)
            host:SetColor(Color(255, 255, 255, 0))
            host:SetRenderMode(RENDERMODE_NONE)
            host:SetNoDraw(false)
            host:DrawShadow(false)
            host:SetModelScale(0.02, 0)
            local ok2, res2 = pcall(CreateParticleSystem, host, name, PATTACH_ABSORIGIN_FOLLOW, 0)
            if ok2 then fx = res2 end
        end
    end

    if not fx then
        -- Dernier repli, sans poignee : arkaia_explosion_3_2 porte des
        -- emetteurs continus SANS duree (arkaia_lorazi_2.pcf) et le
        -- ParticleEffectStop du nettoyage n'existe pas. L'outil de
        -- ark_particules l'eteint a maxT, comme le nettoyage prevu.
        if ARK_PARTICULES and ARK_PARTICULES.PoserLocal then
            ARK_PARTICULES.PoserLocal(name, p, angle_zero, maxT)
        end
        if IsValid(caster) then
            local killTid = "ArkEA_ExplosionKill_" .. caster:EntIndex()
            if timer.Exists(killTid) then timer.Remove(killTid) end
            caster.ArkEA_ExplosionKillTimer = killTid
            caster.ArkEA_BoomPfxName = name
            caster.ArkEA_BoomPfxPos = p
            timer.Create(killTid, maxT, 1, function()
                arkEA_KillMainExplosionPfx(caster)
                if timer.Exists(killTid) then timer.Remove(killTid) end
            end)
        else
            explosionKillSeq = explosionKillSeq + 1
            local killTid = "ArkEA_ExplosionKill_O_" .. explosionKillSeq
            timer.Create(killTid, maxT, 1, function()
                if ParticleEffectStop then
                    ParticleEffectStop(name, p)
                end
                if timer.Exists(killTid) then timer.Remove(killTid) end
            end)
        end
        return
    end

    if IsValid(caster) then
        local killTid = "ArkEA_ExplosionKill_" .. caster:EntIndex()
        if timer.Exists(killTid) then timer.Remove(killTid) end
        caster.ArkEA_ExplosionKillTimer = killTid
        caster.ArkEA_BoomPCS = fx
        caster.ArkEA_BoomHost = host
        caster.ArkEA_BoomPfxName = name
        caster.ArkEA_BoomPfxPos = p
        timer.Create(killTid, maxT, 1, function()
            arkEA_KillMainExplosionPfx(caster)
            if timer.Exists(killTid) then timer.Remove(killTid) end
        end)
    else
        explosionKillSeq = explosionKillSeq + 1
        local killTid = "ArkEA_ExplosionKill_O_" .. explosionKillSeq
        timer.Create(killTid, maxT, 1, function()
            killExplosionFX(fx, host)
            if timer.Exists(killTid) then timer.Remove(killTid) end
        end)
    end
end)

hook.Add("Think", "ArkEA_BaseYawCleanup", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- 19/12/2026 : le cap d'abord (presque toujours vide), puis les deux lectures
    if ply.ArkEA_BaseYaw and (ply.ArkEA_EACancelLocal or not ply:GetNWBool("ArkEA_CineActive", false)) then
        ply.ArkEA_BaseYaw = nil
    end
end)

local function eaCineMergeViewPunch(ply, ang)
    if not ang or not IsValid(ply) or not ply.GetViewPunchAngles then return ang end
    local punch = ply:GetViewPunchAngles()
    if not punch then return ang end
    if punch.p == 0 and punch.y == 0 and punch.r == 0 then return ang end
    return ang + punch
end

local function eaCineMergeShakeOrigin(ply, camPos, engineOrigin)
    if not IsValid(ply) or not camPos or not engineOrigin then return camPos end
    return camPos + (engineOrigin - ply:EyePos())
end

local EA_CINE_CAM_HULL = Vector(4, 4, 4)
local function eaClampCameraToGeometry(ply, desiredPos)
    if not IsValid(ply) or not desiredPos then return desiredPos end
    local traceStart = ply:EyePos()
    local tr = util.TraceHull({
        start = traceStart,
        endpos = desiredPos,
        filter = ply,
        mins = -EA_CINE_CAM_HULL,
        maxs = EA_CINE_CAM_HULL,
        mask = MASK_SOLID
    })
    local pos = tr.HitPos
    if tr.Fraction < 1.0 then
        pos = pos + tr.HitNormal * 4
    end
    return pos
end

local function eaCalcView(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end

    if ply.ArkEA_EACancelLocal then
        local gv = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, angles, fov)
        if gv then
            return {
                origin = eaCineMergeShakeOrigin(ply, gv.origin, origin),
                angles = eaCineMergeViewPunch(ply, gv.angles),
                fov = gv.fov,
                drawviewer = gv.drawviewer,
            }
        end
        return
    end
    if not ply:GetNWBool("ArkEA_CineActive", false) then return end

    local seqStart = ply:GetNWFloat("ArkEA_SeqStart", 0)
    if seqStart <= 0 then return end

    local spellEnd = ply:GetNWFloat("ArkEA_SpellEnd", 0)
    if spellEnd <= seqStart + 0.01 then
        local extra = 4
        if type(ARK_EA_CineCoreTotal) == "function" then
            spellEnd = seqStart + ARK_EA_CineCoreTotal() + extra
        else
            spellEnd = seqStart + 6
        end
    end

    if not ply.ArkEA_BaseYaw then
        ply.ArkEA_BaseYaw = ply:EyeAngles().y
    end

    local c = ARK_EA_CINE
    if not c then return end

    local t = CurTime() - seqStart
    local B, H, D = c.BUILD, c.HOLD, c.DEZOOM or c.CLIMAX or 0.55
    local tCoreEnd = B + H + D

    local baseY = ply.ArkEA_BaseYaw
    local target = ply:GetPos() + Vector(0, 0, 40)

    local FAR, NEAR, CLIMAX_FAR = 400, 92, 780
    local H0, H1 = 52, 118

    local yawDeg, dist, zOff, fovAdd

    if t <= B then
        local u = t / math.max(B, 0.01)
        yawDeg = baseY + u * 360
        dist = Lerp(u, FAR, NEAR)
        zOff = Lerp(u, H0, H0 * 0.5)
        fovAdd = 0
    elseif t <= B + H then
        local u = (t - B) / math.max(H, 0.01)
        yawDeg = baseY + 360 + u * 22
        dist = Lerp(u, NEAR, NEAR * 0.9)
        zOff = H0 * 0.48
        fovAdd = 0
    elseif t <= tCoreEnd then

        local u = (t - B - H) / math.max(D, 0.01)
        yawDeg = baseY + 360 + 22 + u * 55
        dist = Lerp(u, NEAR * 0.9, CLIMAX_FAR)
        zOff = Lerp(u, H0 * 0.48, H1)
        fovAdd = u * 16
    else

        local slowDur = math.max(spellEnd - seqStart - tCoreEnd, 0.15)
        local frac = math.Clamp((t - tCoreEnd) / slowDur, 0, 1)
        local yawDezoomEnd = baseY + 360 + 22 + 55
        yawDeg = yawDezoomEnd + frac * 360
        dist = CLIMAX_FAR
        zOff = H1
        fovAdd = 16
    end

    local rad = math.rad(yawDeg)
    local orbitPos = target + Vector(math.cos(rad) * dist, math.sin(rad) * dist, zOff)
    orbitPos = eaClampCameraToGeometry(ply, orbitPos)
    local orbitAng = (target - orbitPos):Angle()
    local orbitFov = fov + fovAdd

    local timeLeft = spellEnd - CurTime()
    local T_RET = tonumber(ARK_EA_CINE_RETURN_LAST_SEC) or 1
    local T_HO = math.max(0, tonumber(ARK_EA_CINE_ORBIT_TO_BEHIND_SEC) or 0.22)
    local win = T_RET + T_HO

    local function smooth01(x)
        x = math.Clamp(x, 0, 1)
        return x * x * (3 - 2 * x)
    end

    if timeLeft <= win then
        local eyePos = ply:EyePos()
        local eyeAng = ply:EyeAngles()
        local backDist = tonumber(ARK_EA_CINE_RETURN_BEHIND_DIST) or 118
        local flatBack = Angle(0, eyeAng.y, 0):Forward() * -backDist
        local behindPos = eyePos + flatBack

        local outPos, outAng, outFov, drawviewer

        if timeLeft > T_RET and T_HO > 0.001 then
            local a = (win - timeLeft) / T_HO
            a = smooth01(a)
            outPos = orbitPos + (behindPos - orbitPos) * a
            outPos = eaClampCameraToGeometry(ply, outPos)
            outAng = LerpAngle(a, (target - outPos):Angle(), (eyePos - outPos):Angle())
            outFov = Lerp(a, orbitFov, fov + 16)
            drawviewer = true
        elseif timeLeft > T_RET then
            outPos = eaClampCameraToGeometry(ply, behindPos)
            outAng = (eyePos - outPos):Angle()
            outFov = fov + 16
            drawviewer = true
        else
            local u = 1 - timeLeft / math.max(T_RET, 0.001)
            u = smooth01(u)
            local gv = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, eyeAng, fov)
            if gv then
                outPos = behindPos + (gv.origin - behindPos) * u
                outPos = eaClampCameraToGeometry(ply, outPos)
                outAng = LerpAngle(u, (eyePos - outPos):Angle(), gv.angles)
                outFov = Lerp(u, fov + 16, gv.fov)
                if gv.drawviewer then
                    drawviewer = true
                else
                    drawviewer = u < 0.88
                end
            else
                outPos = behindPos + (eyePos - behindPos) * u
                outPos = eaClampCameraToGeometry(ply, outPos)
                outAng = LerpAngle(u, (eyePos - outPos):Angle(), eyeAng)
                outFov = Lerp(u, fov + 16, fov)
                drawviewer = u < 0.88
            end
        end

        return {
            origin = eaCineMergeShakeOrigin(ply, outPos, origin),
            angles = eaCineMergeViewPunch(ply, outAng),
            fov = outFov,
            drawviewer = drawviewer,
        }
    end

    return {
        origin = eaCineMergeShakeOrigin(ply, orbitPos, origin),
        angles = eaCineMergeViewPunch(ply, orbitAng),
        fov = orbitFov,
        drawviewer = true,
    }
end

hook.Add("CalcView", "ArkEA_CalcView", eaCalcView, -32768)

hook.Add("InputMouseApply", "ArkEA_BlockMouse", function(cmd, x, y, ang)
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNWBool("ArkEA_CineActive", false) then return end
    if ply.ArkEA_EACancelLocal then return end
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    return true
end)

hook.Add("CreateMove", "ArkEA_BlockMove", function(cmd)
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNWBool("ArkEA_Frozen", false) then return end
    if ply.ArkEA_EACancelLocal then return end

    -- Cancel-au-mouvement : tenter de bouger (WASD / saut) annule la technique a tout
    -- moment (meme chemin que la touche E). Le serveur (ArkEA_CancelCast) fait le reste.
    if cmd:GetForwardMove() ~= 0 or cmd:GetSideMove() ~= 0
        or bit.band(cmd:GetButtons(), IN_JUMP) ~= 0 then
        ply.ArkEA_EACancelLocal = true
        net.Start("ArkEA_CancelCast")
        net.WriteUInt(1, 8)
        net.SendToServer()
        return
    end

    if cmd.ClearMovement then
        cmd:ClearMovement()
    else
        cmd:SetForwardMove(0)
        cmd:SetSideMove(0)
        cmd:SetUpMove(0)
    end
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_DUCK)
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_USE)
    cmd:RemoveKey(IN_SPEED)
end, -40000)

hook.Add("Move", "ArkEA_ClMoveFreeze", function(ply, mv)
    if ply ~= LocalPlayer() then return end
    if not IsValid(ply) or not ply:GetNWBool("ArkEA_Frozen", false) then return end
    if ply.ArkEA_EACancelLocal then return end
    mv:SetVelocity(Vector(0, 0, 0))
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
end)

hook.Add("PlayerFootstep", "ArkEA_SuppressFootstep", function(ply)
    if ply ~= LocalPlayer() then return end
    if ply.ArkEA_EACancelLocal then return end
    if ply:GetNWBool("ArkEA_Frozen", false) then
        return true
    end
end)

hook.Add("Think", "ArkEA_PPThink", function()
    if ppIntensity <= 0 and not next(arkEaTornades) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local target = 0
    local lpPos = lp:GetPos()

    for e in pairs(arkEaTornades) do
        if IsValid(e) then
            local untilT = e:GetNWFloat("EA_PPActiveUntil", 0)
            if untilT > CurTime() then
                local owner = e:GetOwner()
                local isCaster = IsValid(owner) and owner == lp
                if not isCaster then
                    local r = e:GetNWFloat("EA_Radius", 380)
                    if lpPos:DistToSqr(e:GetPos()) <= r * r then
                        target = 1
                        break
                    end
                end
            end
        end
    end

    local spd = (target > ppIntensity) and 6 or 2.8
    ppIntensity = Lerp(FrameTime() * spd, ppIntensity, target)
    if ppIntensity < 0.004 then ppIntensity = 0 end
    if ppIntensity > 0.996 then ppIntensity = 1 end
end)

local PP_STRENGTH = 0.75

-- table reutilisee (zero alloc par frame)
local arkEaPpColorTab = {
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

hook.Add("RenderScreenspaceEffects", "ArkEA_PP", function()
    if ppIntensity <= 0 then return end
    if ARK_ResetPpColourSingleton then
        ARK_ResetPpColourSingleton()
    end
    local t = ppIntensity * PP_STRENGTH

    DrawMotionBlur(0.18 * t, 0.5, 0.03 * t + 0.02)
    DrawMaterialOverlay("slayn/arkaia/arkaia_effects/water_warp01", 0.068 * t)

    arkEaPpColorTab["$pp_colour_addr"] = 0.32 * t
    arkEaPpColorTab["$pp_colour_addg"] = 0.04 * t
    arkEaPpColorTab["$pp_colour_addb"] = 0
    arkEaPpColorTab["$pp_colour_brightness"] = -0.03 * t
    arkEaPpColorTab["$pp_colour_contrast"] = 1 + 0.22 * t
    arkEaPpColorTab["$pp_colour_colour"] = 1 + 0.38 * t
    arkEaPpColorTab["$pp_colour_mulr"] = 1 + 0.4 * t
    arkEaPpColorTab["$pp_colour_mulg"] = math.max(0.15, 1 - 0.72 * t)
    arkEaPpColorTab["$pp_colour_mulb"] = math.max(0.1, 1 - 0.85 * t)
    DrawColorModify(arkEaPpColorTab)

    DrawBloom(
        0.52 - 0.18 * t,
        2.0 + 1.6 * t,
        10 + 5 * t,
        10 + 5 * t,
        3,
        1 + 0.28 * t,
        1,
        math.Clamp(0.12 + 0.2 * (1 - t), 0, 1),
        math.Clamp(0.04 + 0.1 * (1 - t), 0, 1)
    )
end)

local EA_KEY_CANCEL = KEY_E or 18
local arkEaLastKeyEDown = false
hook.Add("Think", "ArkEA_CancelExplosionArdenteKeyE", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then
        arkEaLastKeyEDown = false
        return
    end

    if not ply:GetNWBool("ArkEA_CineActive", false) then
        arkEaLastKeyEDown = false
        if ply.ArkEA_EACancelLocal and not ply:GetNWBool("ArkEA_Frozen", false) then
            ply.ArkEA_EACancelLocal = nil
        end
        return
    end

    if gui.IsGameUIVisible() or (vgui and vgui.CursorVisible and vgui.CursorVisible()) then
        arkEaLastKeyEDown = input.IsKeyDown(EA_KEY_CANCEL)
        return
    end

    local down = input.IsKeyDown(EA_KEY_CANCEL)
    if down and not arkEaLastKeyEDown then
        ply.ArkEA_EACancelLocal = true
        arkEACleanupAmbient(ply:EntIndex())
        arkEA_KillMainExplosionPfx(ply)
        arkEA_KillCasterGroundSnow(ply)
        arkEA_KillSpellGroundPfx(ply)
        pcall(function()
            ply:StopParticles()
        end)
        net.Start("ArkEA_CancelCast")
        net.WriteUInt(1, 8)
        net.SendToServer()
    end
    arkEaLastKeyEDown = down
end)

