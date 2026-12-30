-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/kuton_laser_chunin.lua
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

local JUTSU_ID = "kuton_ph_2"
local KG_NAME = "Kuton"

local ANIM_SEQ = "arkaia_ninjutsu_attack_dlcnj06_outonehand"
local ANIM_FREEZE_TIME = 0.35
local PARTICLE_NAME = "arkaia_nnk_laser"

local SND_VOID_LASER = "ark_sound/void_laser.wav"
local VOID_LASER_SND_LEVEL = 90

local LASER_DAMAGE_RESIST = 0.35

local function DistPointSegSqr(p, a, b)
    local ab = b - a
    local abLen2 = ab:LengthSqr()
    if abLen2 < 1e-6 then return p:DistToSqr(a) end
    local t = math.Clamp((p - a):Dot(ab) / abLen2, 0, 1)
    local closest = a + ab * t
    return p:DistToSqr(closest)
end

local function GetLeftHandPos(ply)
    if not IsValid(ply) then return vector_origin end
    local bone = ply:LookupBone("ValveBiped.Bip01_L_Hand")
    if not bone then
        return ply:GetShootPos() + ply:GetAimVector() * 16
    end
    local mat = ply:GetBoneMatrix(bone)
    if not mat then
        return ply:GetShootPos() + ply:GetAimVector() * 16
    end
    return mat:GetTranslation()
end

local function BeamWorldEndPos(start, dir, maxDist, ply)
    local traveled = 0
    local pos = start
    local remain = maxDist
    local filterEnts = { ply }

    while remain > 2 do
        local tr = util.TraceLine({
            start = pos,
            endpos = pos + dir * remain,
            filter = filterEnts,
            mask = MASK_SHOT_HULL,
        })

        if not tr.Hit then
            return pos + dir * remain
        end

        local seg = tr.Fraction * remain
        traveled = traveled + seg

        if tr.HitWorld then
            return tr.HitPos
        end

        if IsValid(tr.Entity) and tr.Entity:IsPlayer() then
            pos = tr.HitPos + dir * 3
            remain = maxDist - traveled
            filterEnts[#filterEnts + 1] = tr.Entity
        else
            return tr.HitPos
        end
    end

    return pos
end

if SERVER then include("ark_sv_blocs/autorun/kuton_laser_chunin.lua")(SND_VOID_LASER, LASER_DAMAGE_RESIST, GetLeftHandPos, BeamWorldEndPos, DistPointSegSqr, JUTSU_ID, VOID_LASER_SND_LEVEL, KG_NAME, ANIM_SEQ) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/kuton_laser_chunin.lua, plus envoyee aux joueurs

if CLIENT then

    hook.Add("UpdateAnimation", "Ark_KutonLaserChunin_AnimPause", function(ply, vel, maxSeqGroundSpeed)
        if not IsValid(ply) or not ply:Alive() then return end
        if not ply:GetNWBool("Ark_KutonLaserAnim", false) then return end

        local seq = ply:LookupSequence(ANIM_SEQ)
        if seq < 0 then return end

        local dur = ply:SequenceDuration(seq)
        if dur <= 0.01 then dur = 1.6 end

        local t0 = ply:GetNWFloat("Ark_KutonLaserAnimStart", 0)
        local laserEnd = ply:GetNWFloat("Ark_KutonLaserEnd", 0)
        local elapsed = CurTime() - t0
        local freezeC = math.Clamp(ANIM_FREEZE_TIME / dur, 0, 0.99)

        ply:SetSequence(seq)

        if elapsed < ANIM_FREEZE_TIME then
            ply:SetCycle(math.Clamp(elapsed / dur, 0, 0.99))
        elseif CurTime() < laserEnd then
            ply:SetCycle(freezeC)
        else
            local post = CurTime() - laserEnd
            ply:SetCycle(math.Clamp(freezeC + post / dur, 0, 0.99))
        end
    end)

    local laserParticleHosts = {}
    local laserPortalParticleHosts = {}

    local function KillLaserHost(ply)
        local hostA = laserParticleHosts[ply]
        if IsValid(hostA) then
            hostA:StopParticles()
            hostA:Remove()
        end
        laserParticleHosts[ply] = nil

        local hostB = laserPortalParticleHosts[ply]
        if IsValid(hostB) then
            hostB:StopParticles()
            hostB:Remove()
        end
        laserPortalParticleHosts[ply] = nil
    end

    local function EnsureLaserHost(tbl, ply)
        if IsValid(tbl[ply]) then return tbl[ply] end
        local host = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl", RENDERGROUP_OTHER)
        if not IsValid(host) then return nil end
        host:SetNoDraw(true)
        host:SetMoveType(MOVETYPE_NONE)
        tbl[ply] = host
        ParticleEffectAttach(PARTICLE_NAME, PATTACH_ABSORIGIN_FOLLOW, host, 0)
        return host
    end

    ARK_FxScan = ARK_FxScan or {}
    ARK_FxScan._pending = ARK_FxScan._pending or {}
    local function _fxstub(k) return function(...) table.insert(ARK_FxScan._pending, {kind=k, args={...}}) end end
    ARK_FxScan.RegisterBool     = ARK_FxScan.RegisterBool     or _fxstub("bool")
    ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")
    ARK_FxScan.RegisterCustom   = ARK_FxScan.RegisterCustom   or _fxstub("custom")

    local laserActive = {}
    ARK_FxScan.RegisterFloatEnd("Ark_KutonLaserEnd", laserActive,
        nil,
        function(ply) KillLaserHost(ply) end
    )

    hook.Add("Think", "Ark_KutonLaserChunin_FX", function()
        if not next(laserActive) then return end
        local now = CurTime()

        for ply in pairs(laserActive) do
            if not IsValid(ply) or not ply:Alive() then
                KillLaserHost(ply)
                laserActive[ply] = nil
                continue
            end

            local laserEnd = ply:GetNWFloat("Ark_KutonLaserEnd", 0)
            local beamOn = laserEnd > now

            if not beamOn then
                KillLaserHost(ply)
                laserActive[ply] = nil
                continue
            end

            local startA = GetLeftHandPos(ply)
            local dirA = ply:GetAimVector()
            dirA:Normalize()
            local angA = (-dirA):Angle()

            local hostA = EnsureLaserHost(laserParticleHosts, ply)
            if IsValid(hostA) then
                hostA:SetPos(startA)
                hostA:SetAngles(angA)
            end

            local portalOn = ply:GetNWBool("Ark_KutonLaserPortalActive", false)
            if portalOn then
                local startB = ply:GetNWVector("Ark_KutonLaserPortalStart", vector_origin)
                local dirB = ply:GetNWVector("Ark_KutonLaserPortalDir", vector_origin)
                if dirB:LengthSqr() > 1e-6 then
                    dirB:Normalize()
                    local angB = (-dirB):Angle()
                    local hostB = EnsureLaserHost(laserPortalParticleHosts, ply)
                    if IsValid(hostB) then
                        hostB:SetPos(startB)
                        hostB:SetAngles(angB)
                    end
                else
                    local hostB = laserPortalParticleHosts[ply]
                    if IsValid(hostB) then
                        hostB:StopParticles()
                        hostB:Remove()
                    end
                    laserPortalParticleHosts[ply] = nil
                end
            else
                local hostB = laserPortalParticleHosts[ply]
                if IsValid(hostB) then
                    hostB:StopParticles()
                    hostB:Remove()
                end
                laserPortalParticleHosts[ply] = nil
            end
        end
    end)

    hook.Add("ShutDown", "Ark_KutonLaserChunin_FXCleanup", function()
        for ply, _ in pairs(laserParticleHosts) do
            KillLaserHost(ply)
        end
    end)
end

