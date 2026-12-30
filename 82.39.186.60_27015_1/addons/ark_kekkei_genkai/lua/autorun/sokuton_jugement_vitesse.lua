-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sokuton_jugement_vitesse.lua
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

local JUTSU_ID = "sokuton_4"
local KG_NAME = "Sokuton"

local NET_JUDGE = "Ark_Sokuton_Judge_Vfx"

local FX_VORTEX = "arkaia_1_hozuki_clan_vortex_add_5x"
local FX_DOME = "arkaia_meiton_dome_add_2"
local FX_REPULSE = "arkaia_futon_repulsion_2"
local FX_TICK_HIT = "arkaia_slashhit_helper_1_2"

local TICK_INTERVAL = 0.2
local PER_TARGET_MULT = 0.30

local function spawnTimedParticle(effectName, pos, ang, life)
    local fx = ents.Create("info_particle_system")
    if not IsValid(fx) then return nil end
    fx:SetKeyValue("effect_name", effectName)
    fx:SetKeyValue("start_active", "1")
    fx:SetPos(pos)
    fx:SetAngles(ang or angle_zero)
    fx:Spawn()
    fx:Activate()
    fx:Fire("Start")
    fx:Fire("Stop", "", math.max(0.04, (life or 0.5) - 0.04))
    fx:Fire("Kill", "", math.max(0.1, life or 0.5))
    return fx
end

local POSE_PRE_EXPLO = 0.84
local POSE_SEQ = "lobby_etc_emotion_pose_type01_start"
local POSE_ARK_KEY = "sokuton_judge_windup"

local function inZoneCylinder(ent, center, radius, zBelow, zAbove)
    local pos = ent:GetPos()
    local r2 = radius * radius
    local d2 = (pos.x - center.x) ^ 2 + (pos.y - center.y) ^ 2
    if d2 > r2 then return false end
    local zLo = pos.z
    local zHi = ent:WorldSpaceCenter().z
    if zHi < center.z - zBelow or zLo > center.z + zAbove then return false end
    return true
end

local function isZoneVictim(caster, e)
    if not IsValid(e) or e == caster then return false end
    if e:IsPlayer() then return e:Alive() and not (ARK_EstModeStaff and ARK_EstModeStaff(e)) end
    if e:IsNPC() then return e:Health() > 0 end
    if e.IsNextBot and e:IsNextBot() then return e:Health() > 0 end
    return false
end

-- `groundAtXY` et `traceGroundZUnderXY` ont été retirés : ils cherchaient le
-- sol depuis des hauteurs absolues (960, 4096) et n'avaient qu'un seul
-- appelant, le centre de zone plus bas — celui-là même qu'ils faussaient. Le
-- sol se cherche maintenant depuis les pieds du lanceur, sur place.

if SERVER then include("ark_sv_blocs/autorun/sokuton_jugement_vitesse.lua")(NET_JUDGE, POSE_ARK_KEY, POSE_SEQ, JUTSU_ID, KG_NAME, TICK_INTERVAL, PER_TARGET_MULT, POSE_PRE_EXPLO, isZoneVictim, inZoneCylinder, spawnTimedParticle) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sokuton_jugement_vitesse.lua, plus envoyee aux joueurs

if CLIENT then
    local fxHosts = {}

    local function removeFxHost(caster)
        if not IsValid(caster) then return end
        local k = caster:EntIndex()
        local h = fxHosts[k]
        fxHosts[k] = nil
        if not IsValid(h) then return end
        if h.StopParticlesNamed then
            h:StopParticlesNamed(FX_VORTEX)
            h:StopParticlesNamed(FX_DOME)
        else
            h:StopParticles()
        end
        h:Remove()
    end

    local function createFxHost(center)
        local m = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl", RENDERGROUP_OTHER)
        if not IsValid(m) then return nil end
        m:SetNoDraw(true)
        m:SetPos(center + Vector(0, 0, 8))
        m:Spawn()
        ParticleEffectAttach(FX_VORTEX, PATTACH_ABSORIGIN_FOLLOW, m, 0)
        ParticleEffectAttach(FX_DOME, PATTACH_ABSORIGIN_FOLLOW, m, 0)
        return m
    end

    net.Receive(NET_JUDGE, function()
        local op = net.ReadUInt(3)
        if op == 0 then
            local caster = net.ReadEntity()
            local center = net.ReadVector()
            if not IsValid(caster) then return end
            removeFxHost(caster)
            local h = createFxHost(center)
            fxHosts[caster:EntIndex()] = h
            if caster == LocalPlayer() then
                caster.ArkSokutonJudge_CamPull = 76
            end
        elseif op == 1 then
            -- Un message par tick : compteur puis liste d'EntIndex. Ne jamais
            -- sortir en cours de lecture : une entite non repliquee ici ne
            -- doit pas priver les suivantes de leur impact.
            local n = net.ReadUInt(8)
            for _ = 1, n do
                local ent = Entity(net.ReadUInt(16))
                if IsValid(ent) then
                    ParticleEffect(FX_TICK_HIT, ent:WorldSpaceCenter(), angle_zero)
                end
            end
        elseif op == 2 then
            local caster = net.ReadEntity()
            if IsValid(caster) and caster == LocalPlayer() then
                caster.ArkSokutonJudge_CamPull = nil
            end
        elseif op == 3 then
            local caster = net.ReadEntity()
            local center = net.ReadVector()
            if IsValid(caster) then removeFxHost(caster) end
            ParticleEffect(FX_REPULSE, center + Vector(0, 0, 12), Angle(0, 0, 0))
        elseif op == 4 then
            local caster = net.ReadEntity()
            if IsValid(caster) and caster == LocalPlayer() then
                caster.ArkSokutonJudge_CamPull = nil
            end
            if IsValid(caster) then
                removeFxHost(caster)
            else
                for k, h in pairs(fxHosts) do
                    if IsValid(h) then
                        if h.StopParticlesNamed then
                            h:StopParticlesNamed(FX_VORTEX)
                            h:StopParticlesNamed(FX_DOME)
                        else
                            h:StopParticles()
                        end
                        h:Remove()
                    end
                    fxHosts[k] = nil
                end
            end
        end
    end)

    hook.Add("CalcView", "ArkSokutonJudge_Cam", function(ply, pos, angles, fov)
        if ply ~= LocalPlayer() then return end
        local pull = ply.ArkSokutonJudge_CamPull
        if not pull or pull <= 0 then return end
        local newpos = pos - angles:Forward() * pull
        return { origin = newpos, angles = angles, fov = (ARK_CamFov and ARK_CamFov(fov) or fov) }
    end)
end

