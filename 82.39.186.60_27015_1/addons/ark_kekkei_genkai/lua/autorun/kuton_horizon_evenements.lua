-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/kuton_horizon_evenements.lua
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

AddCSLuaFile()

local JUTSU_ID = "kuton_ph_5"
local KG_NAME = "Kuton"
local PARTICLE_NAME = "arkaia_nnk_rift_explosion"

if SERVER then
    util.AddNetworkString("Ark_KutonHorizon_ImpactFrame")
    util.AddNetworkString("Ark_KutonHorizon_PlayWorldSnd")
end

-- LE SOL SE PREND SOUS LE LANCEUR. Il se prenait sous le ciel (lanceur + 4000 u) : sous un toit,
-- la trace s'arretait sur le toit, et sur un terrain haut elle partait hors de la carte. Le tube
-- (sol -> ciel) ne contenait alors personne : aucun degat (report #6). Le ciel ne bouge pas,
-- l'explosion garde sa place.
local function GetEpicenterFromCasterPos(casterPos, skyHeight)
    local skyPos = casterPos + Vector(0, 0, skyHeight)
    local tr = util.TraceLine({
        start = casterPos + Vector(0, 0, 16),
        endpos = casterPos - Vector(0, 0, 12000),
        mask = MASK_SOLID_BRUSHONLY,
    })
    local groundPos = (tr.Hit and tr.Fraction < 1 and not tr.AllSolid) and tr.HitPos or casterPos
    return skyPos, groundPos
end

local function GetParticleEffectName(ent)
    if not IsValid(ent) then return "" end
    local iv = ent.GetInternalVariable and ent:GetInternalVariable("effect_name")
    if iv and iv ~= "" then return tostring(iv) end
    local kv = ent.GetKeyValues and ent:GetKeyValues()
    if kv and kv.effect_name and kv.effect_name ~= "" then return tostring(kv.effect_name) end
    return ""
end

if SERVER then include("ark_sv_blocs/autorun/kuton_horizon_evenements.lua")(GetParticleEffectName, PARTICLE_NAME, JUTSU_ID, KG_NAME, GetEpicenterFromCasterPos) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/kuton_horizon_evenements.lua, plus envoyee aux joueurs

if CLIENT then
    CreateClientConVar("ark_kuton_horizon_debug_trigger", "0", true, false, "Affiche la trigger box verticale de kuton_ph_5")
    CreateClientConVar("ark_kuton_horizon_debug_explosion", "0", true, false, "Affiche le radius d'explosion de kuton_ph_5")
    CreateClientConVar("ark_kuton_horizon_debug_sound", "0", true, false, "Affiche les rayons sonores du spell")

    concommand.Add("ark_kuton_horizon_debug", function(_, _, args)
        local v = tonumber(args[1] or "1") or 0
        local on = (v > 0) and "1" or "0"
        RunConsoleCommand("ark_kuton_horizon_debug_trigger", on)
        RunConsoleCommand("ark_kuton_horizon_debug_explosion", on)
        RunConsoleCommand("ark_kuton_horizon_debug_sound", on)
    end)

    local worldSnd = nil
    local worldSndPos = vector_origin
    local worldSndEnd = 0
    local worldSndFullRadius = 0
    local worldSndHearRadius = 0

    local function StopWorldSound()
        if worldSnd then
            worldSnd:Stop()
            worldSnd = nil
        end
        worldSndPos = vector_origin
        worldSndEnd = 0
    end

    hook.Add("PostDrawTranslucentRenderables", "Ark_KutonHorizon_DebugDraw", function()
        if not render or not render.DrawWireframeBox then return end

        local dbgAll = GetConVar("kuton_showdebug") and GetConVar("kuton_showdebug"):GetBool()
        local showTrig = dbgAll or GetConVar("ark_kuton_horizon_debug_trigger"):GetBool()
        local showExpl = dbgAll or GetConVar("ark_kuton_horizon_debug_explosion"):GetBool()
        local showSound = dbgAll or GetConVar("ark_kuton_horizon_debug_sound"):GetBool()
        if not showTrig and not showExpl and not showSound then return end

        local casters = {}
        local now = CurTime()

        if dbgAll then
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) and p:IsPlayer() then
                    if (p:GetNWFloat("Ark_KutonHorizonEnd", 0) or 0) > now and (p:GetNWFloat("Ark_KutonHorizonRadius", 0) or 0) > 0 then
                        casters[#casters + 1] = p
                    end
                end
            end
        else
            local lp = LocalPlayer()
            if not IsValid(lp) or not lp:GetNWBool("Ark_KutonHorizonActive", false) then return end
            casters[1] = lp
        end

        if #casters == 0 then return end

        render.SetColorMaterial()

        for _, caster in ipairs(casters) do
            if not IsValid(caster) then continue end

            local skyPos = caster:GetNWVector("Ark_KutonHorizonSkyPos", vector_origin)
            local groundPos = caster:GetNWVector("Ark_KutonHorizonGroundPos", vector_origin)
            local radius = caster:GetNWFloat("Ark_KutonHorizonRadius", 0)
            local expRadius = caster:GetNWFloat("Ark_KutonHorizonExplosionRadius", 0)
            local sndFull = caster:GetNWFloat("Ark_KutonHorizonSoundFullRadius", 0)
            local sndHear = caster:GetNWFloat("Ark_KutonHorizonSoundHearRadius", 0)
            if radius <= 0 then continue end

            if showTrig then
                local h = math.abs(skyPos.z - groundPos.z)
                local c = Vector(skyPos.x, skyPos.y, (skyPos.z + groundPos.z) * 0.5)
                render.DrawWireframeBox(c, angle_zero, Vector(-radius, -radius, -h * 0.5), Vector(radius, radius, h * 0.5), Color(180, 60, 255, 220), true)
                render.DrawWireframeSphere(skyPos, radius, 28, 28, Color(180, 60, 255, 120), true)
                render.DrawWireframeSphere(groundPos, radius, 28, 28, Color(180, 60, 255, 120), true)
            end

            if showExpl and expRadius > 0 then
                render.DrawWireframeSphere(skyPos, expRadius, 30, 30, Color(255, 110, 40, 230), true)
            end

            if showSound and sndFull > 0 then
                render.DrawWireframeSphere(groundPos, sndFull, 28, 28, Color(50, 180, 255, 220), true)
                if sndHear > sndFull then
                    render.DrawWireframeSphere(groundPos, sndHear, 32, 32, Color(50, 255, 120, 220), true)
                end
            end
        end
    end)

    net.Receive("Ark_KutonHorizon_PlayWorldSnd", function()
        local groundPos = net.ReadVector()
        local fullRadius = math.max(0, net.ReadFloat())
        local hearRadius = math.max(fullRadius, net.ReadFloat())
        local path = net.ReadString()
        local life = math.max(0.1, net.ReadFloat())
        if path == "" then return end

        StopWorldSound()

        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        worldSnd = CreateSound(lp, path)
        if not worldSnd then return end

        worldSndPos = groundPos
        worldSndFullRadius = fullRadius
        worldSndHearRadius = hearRadius
        worldSndEnd = CurTime() + life
        worldSnd:PlayEx(1, 100)
    end)

    hook.Add("Think", "Ark_KutonHorizon_WorldSndThink", function()
        if not worldSnd then return end
        if CurTime() >= worldSndEnd then
            StopWorldSound()
            return
        end
        local lp = LocalPlayer()
        if not IsValid(lp) then
            StopWorldSound()
            return
        end

        local lpos = lp:GetPos()
        local dx = lpos.x - worldSndPos.x
        local dy = lpos.y - worldSndPos.y
        local d = math.sqrt(dx * dx + dy * dy)

        local vol
        if d <= worldSndFullRadius then
            vol = 1
        elseif d >= worldSndHearRadius then
            vol = 0
        else
            vol = 1 - ((d - worldSndFullRadius) / math.max(1, worldSndHearRadius - worldSndFullRadius))
        end

        if worldSnd.ChangeVolume then
            worldSnd:ChangeVolume(math.Clamp(vol, 0, 1), 0.05)
        end
    end)

    net.Receive("Ark_KutonHorizon_ImpactFrame", function()
        local origin = net.ReadVector()
        local maxDist = net.ReadFloat()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if lp:GetPos():DistToSqr(origin) > (maxDist * maxDist) then return end

        local frames = tonumber(ARK_EA_TIMECODE_BW_FRAMES) or 12
        if ArkEA_TriggerBwImpactFrame then
            ArkEA_TriggerBwImpactFrame(frames)
        end
    end)

    hook.Add("ShutDown", "Ark_KutonHorizon_AudioCleanup", function()
        StopWorldSound()
    end)
end

