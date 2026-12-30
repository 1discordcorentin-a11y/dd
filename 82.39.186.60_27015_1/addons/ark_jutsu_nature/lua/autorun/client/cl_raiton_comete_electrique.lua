-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_raiton_comete_electrique.lua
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

local MET_SND_CHARGE = "ark_sound/raiton/raiton_meteor_charge.wav"
local MET_SND_ONGOING = "ark_sound/raiton/raiton_meteor_go.wav"
local MET_SND_EXPLODE = "ark_sound/raiton/raiton_mode_foudre_test_explosion.wav"

local MET_D_FULL = 800
local MET_D_ZERO = 9600
local MET_D_FULL_SQ = MET_D_FULL * MET_D_FULL
local MET_D_ZERO_SQ = MET_D_ZERO * MET_D_ZERO

local MET_CHARGE_VOL_MUL = 2.5
local MET_CHARGE_SND_LEVEL = 130

local MET_CHARGE_D_FULL = 3000
local MET_CHARGE_D_FULL_SQ = MET_CHARGE_D_FULL * MET_CHARGE_D_FULL

local function ark_meteor_volume_from_dist_sqr(distSqr)
    if distSqr <= MET_D_FULL_SQ then return 1 end
    if distSqr >= MET_D_ZERO_SQ then return 0 end
    local d = math.sqrt(distSqr)
    return 1 - (d - MET_D_FULL) / (MET_D_ZERO - MET_D_FULL)
end

local function ark_meteor_charge_volume_from_dist_sqr(distSqr)
    if distSqr <= MET_CHARGE_D_FULL_SQ then return 1 end
    if distSqr >= MET_D_ZERO_SQ then return 0 end
    local d = math.sqrt(distSqr)
    return 1 - (d - MET_CHARGE_D_FULL) / (MET_D_ZERO - MET_CHARGE_D_FULL)
end

hook.Add("InitPostEntity", "ARK_RaitonComete_PrecacheSfx", function()
    util.PrecacheSound(MET_SND_CHARGE)
    util.PrecacheSound(MET_SND_ONGOING)
    util.PrecacheSound(MET_SND_EXPLODE)
end)

-- Active-set : evite un ents.FindByClass (scan + alloc table) a CHAQUE
-- frame sur 100% des clients. On track les cometes a la creation/suppression.
local _activeCometes = {}

hook.Add("OnEntityCreated", "ARK_RaitonComete_Track", function(ent)
    if IsValid(ent) and ent:GetClass() == "jutsu_raiton_comete" then
        _activeCometes[ent] = true
    end
end)

-- Seed au load (couvre lua_refresh : les entites existent deja)
for _, e in ipairs(ents.FindByClass("jutsu_raiton_comete")) do
    _activeCometes[e] = true
end

hook.Add("Think", "ARK_RaitonComete_LoopSounds", function()
    if not next(_activeCometes) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local lpPos = lp:GetPos()

    for e in pairs(_activeCometes) do
        if not IsValid(e) then _activeCometes[e] = nil continue end

        local st = e:GetNW2Int("ark_meteor_snd", 0)
        if st == 1 then
            if not e._arkMeteorChargeSnd then
                e._arkMeteorChargeSnd = CreateSound(e, MET_SND_CHARGE)
                if e._arkMeteorChargeSnd then
                    if e._arkMeteorChargeSnd.SetSoundLevel then
                        e._arkMeteorChargeSnd:SetSoundLevel(MET_CHARGE_SND_LEVEL)
                    end
                    e._arkMeteorChargeSnd:Play()
                    e._arkMeteorChargeSnd:ChangeVolume(1, 0)
                end
            end
            if e._arkMeteorOngoingSnd then
                e._arkMeteorOngoingSnd:Stop()
                e._arkMeteorOngoingSnd = nil
            end
            if e._arkMeteorChargeSnd then
                local volCharge = ark_meteor_charge_volume_from_dist_sqr(lpPos:DistToSqr(e:GetPos()))
                local vCharge = math.min(1, math.max(0, volCharge) * MET_CHARGE_VOL_MUL)
                e._arkMeteorChargeSnd:ChangeVolume(vCharge, 0.06)
                if e._arkMeteorChargeSnd.IsPlaying and not e._arkMeteorChargeSnd:IsPlaying() then
                    e._arkMeteorChargeSnd:Play()
                end
            end
        elseif st == 2 then
            if e._arkMeteorChargeSnd then
                e._arkMeteorChargeSnd:Stop()
                e._arkMeteorChargeSnd = nil
            end
            if not e._arkMeteorOngoingSnd then
                e._arkMeteorOngoingSnd = CreateSound(e, MET_SND_ONGOING)
                if e._arkMeteorOngoingSnd then
                    e._arkMeteorOngoingSnd:Play()
                end
            end
            if e._arkMeteorOngoingSnd then
                local vol = ark_meteor_volume_from_dist_sqr(lpPos:DistToSqr(e:GetPos()))
                e._arkMeteorOngoingSnd:ChangeVolume(math.max(vol, 0), 0.06)
                if e._arkMeteorOngoingSnd.IsPlaying and not e._arkMeteorOngoingSnd:IsPlaying() then
                    e._arkMeteorOngoingSnd:Play()
                end
            end
        else
            if e._arkMeteorChargeSnd then
                e._arkMeteorChargeSnd:Stop()
                e._arkMeteorChargeSnd = nil
            end
            if e._arkMeteorOngoingSnd then
                e._arkMeteorOngoingSnd:Stop()
                e._arkMeteorOngoingSnd = nil
            end
        end
    end
end)

hook.Add("EntityRemoved", "ARK_RaitonComete_StopLoopSfx", function(ent)
    _activeCometes[ent] = nil
    if not IsValid(ent) or ent:GetClass() ~= "jutsu_raiton_comete" then return end
    if ent._arkMeteorChargeSnd then
        ent._arkMeteorChargeSnd:Stop()
        ent._arkMeteorChargeSnd = nil
    end
    if ent._arkMeteorOngoingSnd then
        ent._arkMeteorOngoingSnd:Stop()
        ent._arkMeteorOngoingSnd = nil
    end
end)

net.Receive("ARK_RaitonComete_ExplosionSnd", function()
    local pos = net.ReadVector()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local v = ark_meteor_volume_from_dist_sqr(lp:GetPos():DistToSqr(pos))
    if v < 0.02 then return end
    sound.Play(MET_SND_EXPLODE, pos, 95, 100, v)
end)

net.Receive("ARK_RaitonComete_DoubleImpactFx", function()
    local origin = net.ReadVector()
    local maxDist = net.ReadFloat()
    if maxDist < 1 then maxDist = 4000 end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetPos():DistToSqr(origin) > maxDist * maxDist then return end

    if not ArkEA_TriggerBwImpactFrame then return end

    ArkEA_TriggerBwImpactFrame()
end)

