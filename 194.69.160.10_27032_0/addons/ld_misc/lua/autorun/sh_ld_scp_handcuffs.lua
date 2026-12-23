-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/sh_ld_scp_handcuffs.lua
if SERVER then AddCSLuaFile() end

local nightstickClass = "glorifiedhandcuffs_nightstick"
local nightstickHullMins = Vector(-5, -5, -5)
local nightstickHullMaxs = Vector(5, 5, 5)

-- Renvoie la fiche du métier réel de la cible (Entity), si c'est un joueur.
local function getRealJob(target)
    if not IsValid(target) or not target:IsPlayer() then return end
    if deceive and deceive.GetRealJob then return deceive.GetRealJob(target) end
    return RPExtraTeams and RPExtraTeams[target:Team()]
end

-- Indique si la cible (Entity) est immunisée au Stun Gun historique.
local function isStungunImmune(target)
    local job = getRealJob(target)
    return job ~= nil and (job.category == "SCP" or job.command == "ia")
end

-- Indique si la cible (Entity) est l'IA du site ou un SCP, y compris SCP-073 classé Scientifique.
local function isNightstickImmune(target)
    local job = getRealJob(target)
    return job ~= nil and (job.category == "SCP" or job.command == "scp073" or job.command == "ia")
end

-- Indique si la cible (Entity) est un SCP ou l'IA du site, protégée du menottage.
local function isHandcuffImmune(target)
    local job = getRealJob(target)
    return job ~= nil and (job.category == "SCP" or job.command == "scp073" or job.command == "ia")
end

-- Renvoie le nom du minuteur d'étourdissement de la cible (Player).
local function nightstickTimer(target)
    return "LD.SCP.NightstickStun." .. target:UserID()
end

-- Applique le coup de matraque (Weapon) et revalide la cible avant la poussée différée.
local function nightstickAttack(weapon)
    local owner = weapon:GetOwner()
    local handcuffs = _G.GlorifiedHandcuffs
    if not IsValid(owner) or not handcuffs then return end

    weapon:SetNextPrimaryFire(CurTime() + 0.45)
    local config = handcuffs.Config
    local start = owner:GetShootPos()
    owner:LagCompensation(true)
    local trace = util.TraceHull({
        start = start,
        endpos = start + owner:GetAimVector() * config.NIGHTSTICK_STUN_PUSH_DISTANCE,
        mins = nightstickHullMins,
        maxs = nightstickHullMaxs,
        filter = owner
    })
    owner:LagCompensation(false)
    owner:SetAnimation(PLAYER_ATTACK1)

    local target = trace.Entity
    if not trace.Hit or isNightstickImmune(target) then
        weapon:SendWeaponAnim(ACT_VM_MISSCENTER)
        if SERVER then weapon:EmitSound("Weapon_Stunstick.Melee_Miss") end
        return
    end

    weapon:SendWeaponAnim(ACT_VM_HITCENTER)
    if CLIENT then return end

    local sound = "physics/concrete/concrete_impact_hard" .. math.random(1, 3) .. ".wav"
    if IsValid(target) and target:IsPlayer() then
        sound = "physics/body/body_medium_impact_hard" .. math.random(1, 4) .. ".wav"
        if not target:IsFrozen() then
            target:Freeze(true)
            timer.Create(nightstickTimer(target), config.NIGHTSTICK_STUN_TIME, 1, function()
                if IsValid(target) and not handcuffs.IsPlayerHandcuffed(target) then
                    target:Freeze(false)
                end
            end)
        end
    end

    timer.Simple(0.12, function()
        if not IsValid(weapon) or not IsValid(owner) or not IsValid(target) or isNightstickImmune(target) then return end
        if target:IsPlayer() then
            target:SetVelocity((target:GetPos() - owner:GetPos()) * 5)
        end
        weapon:EmitSound(sound)
        hook.Run("GlorifiedHandcuffs.BatonUsed", owner, target)
    end)
end

local stunRestrictions = {
    nightstick = isNightstickImmune,
    wep_jack_job_drpstungun = isStungunImmune
}
local protectedStuns = {}

-- Protège la cible au point d'application du stun de l'arme (table SWEP, nom de classe).
-- Retourne true quand le SWEP a été modifié.
local function restrictStun(swep, class)
    local isImmune = stunRestrictions[class]
    if not isImmune or not swep.Stun or swep.Stun == protectedStuns[class] then return false end

    local stun = swep.Stun
    swep.Stun = function(weapon, target, ...)
        if isImmune(target) then return end
        return stun(weapon, target, ...)
    end
    protectedStuns[class] = swep.Stun
    return true
end

-- Applique la protection aux SWEP enregistrés (table SWEP, nom de classe).
hook.Add("PreRegisterSWEP", "LD.SCP.RestrictNightstick", function(swep, class)
    if class == nightstickClass then
        swep.PrimaryAttack = nightstickAttack
    elseif SERVER then
        restrictStun(swep, class)
    end
end)

-- Met aussi à jour les armes enregistrées avant le correctif ou déjà distribuées.
local function refreshWeapons()
    local nightstick = weapons.GetStored(nightstickClass)
    if nightstick and nightstick.PrimaryAttack ~= nightstickAttack then
        nightstick.PrimaryAttack = nightstickAttack
        weapons.Register(nightstick, nightstickClass)
    end

    if SERVER then
        for class in pairs(stunRestrictions) do
            local swep = weapons.GetStored(class)
            if swep and restrictStun(swep, class) then weapons.Register(swep, class) end
        end
    end
end

hook.Add("InitPostEntity", "LD.SCP.RefreshRestraintWeapons", refreshWeapons)
hook.Add("OnReloaded", "LD.SCP.RefreshRestraintWeapons", refreshWeapons)
refreshWeapons()

if CLIENT then return end

local protectedCuff
local protectedArrest
local protectedCuffStatus

-- Installe les gardes serveur à l'application du menottage ou de l'arrestation.
local function restrictHandcuffs()
    local handcuffs = _G.GlorifiedHandcuffs
    if not handcuffs or not handcuffs.PlayerHandcuffPlayer or not handcuffs.ArrestPlayer then return end

    if handcuffs.PlayerHandcuffPlayer ~= protectedCuff then
        local handcuffPlayer = handcuffs.PlayerHandcuffPlayer
        protectedCuff = function(owner, target)
            if isHandcuffImmune(target) then return end
            return handcuffPlayer(owner, target)
        end
        handcuffs.PlayerHandcuffPlayer = protectedCuff
    end

    if handcuffs.ArrestPlayer ~= protectedArrest then
        local arrestPlayer = handcuffs.ArrestPlayer
        protectedArrest = function(target, time, owner)
            if isHandcuffImmune(target) then return end
            return arrestPlayer(target, time, owner)
        end
        handcuffs.ArrestPlayer = protectedArrest
    end

    if handcuffs.SetPlayerHandcuffedStatus and handcuffs.SetPlayerHandcuffedStatus ~= protectedCuffStatus then
        local setCuffStatus = handcuffs.SetPlayerHandcuffedStatus
        protectedCuffStatus = function(target, handcuffed)
            if handcuffed and isHandcuffImmune(target) then return end
            return setCuffStatus(target, handcuffed)
        end
        handcuffs.SetPlayerHandcuffedStatus = protectedCuffStatus
    end
end

hook.Add("GlorifiedHandcuffs.FinishedLoading", "LD.SCP.RestrictHandcuffs", restrictHandcuffs)
hook.Add("InitPostEntity", "LD.SCP.RestrictHandcuffs", restrictHandcuffs)
hook.Add("OnReloaded", "LD.SCP.RestrictHandcuffs", restrictHandcuffs)
restrictHandcuffs()

-- Retire les menottes et l'étourdissement lors de l'entrée dans un métier immunisé (Player).
hook.Add("OnPlayerChangedTeam", "LD.SCP.ClearRestraints", function(ply)
    if not isHandcuffImmune(ply) then return end

    local wasStunned = false
    if isNightstickImmune(ply) then
        local stunTimer = nightstickTimer(ply)
        wasStunned = timer.Exists(stunTimer)
        timer.Remove(stunTimer)
    end

    local handcuffs = _G.GlorifiedHandcuffs
    local isHandcuffed = handcuffs and handcuffs.IsPlayerHandcuffed and handcuffs.IsPlayerHandcuffed(ply)
    if isHandcuffed then
        handcuffs.SetPlayerHandcuffedStatus(ply, false)
    elseif wasStunned and not isHandcuffed then
        ply:Freeze(false)
    end
end)

