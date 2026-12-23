-- oink.industries
-- lua source: addons/ld_taser/lua/autorun/sh_ld_taser.lua
if SERVER then AddCSLuaFile() end

LD_Taser = LD_Taser or {}

local stunKey = "LD_Taser.StunnedUntil"
local ragdollKey = "LD_Taser.Ragdoll"

-- Indique si le joueur (Player) occupe un métier immunisé au taser.
function LD_Taser.IsImmune(ply)
    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    local realJob = deceive and deceive.GetRealJob and deceive.GetRealJob(ply) or job
    return (job ~= nil and job.category == "SCP") or (realJob ~= nil and realJob.command == "ia")
end

-- Indique si le joueur (Player) est encore neutralisé ; retourne boolean.
function LD_Taser.IsStunned(ply)
    if not IsValid(ply) then return false end
    local expires = ply:GetNWFloat(stunKey, 0)
    return expires > 0 and expires > CurTime() and ply:Alive()
end

-- Vide les commandes du joueur neutralisé (Player, CUserCmd).
hook.Add("StartCommand", "LD_Taser.BlockInput", function(ply, cmd)
    if not LD_Taser.IsStunned(ply) then return end

    cmd:ClearMovement()
    cmd:ClearButtons()
    cmd:SetImpulse(0)
end)

-- Bloque la sélection d'arme pendant l'effet (Player) ; retourne true si bloquée.
hook.Add("PlayerSwitchWeapon", "LD_Taser.BlockSwitch", function(ply)
    if LD_Taser.IsStunned(ply) then return true end
end)

if CLIENT then
    -- Masque le joueur (Player) pendant l'affichage du ragdoll ; retourne true si masqué.
    hook.Add("PrePlayerDraw", "LD_Taser.HidePlayer", function(ply)
        if LD_Taser.IsStunned(ply) and IsValid(ply:GetNWEntity(ragdollKey)) then return true end
    end)

    -- Masque l'arme à la première personne (Entity, Player) ; retourne true pendant la chute.
    hook.Add("PreDrawViewModel", "LD_Taser.HideViewModel", function(_, ply)
        if LD_Taser.IsStunned(ply) and IsValid(ply:GetNWEntity(ragdollKey)) then return true end
    end)

    return
end

-- Crée le corps temporaire du joueur (Player) ; retourne Entity ou nil.
local function createRagdoll(ply)
    local model = ply:GetModel()
    if not model or not util.IsValidRagdoll(model) then return end

    local ragdoll = ents.Create("prop_ragdoll")
    if not IsValid(ragdoll) then return end

    local pos = ply:GetPos()
    ragdoll:SetModel(model)
    ragdoll:SetPos(pos)
    ragdoll:SetAngles(Angle(0, ply:GetAngles().y, 0))
    ragdoll:SetSkin(ply:GetSkin())
    ragdoll:SetColor(ply:GetColor())
    ragdoll:Spawn()
    ragdoll:Activate()
    ragdoll:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    ragdoll.DoNotDuplicate = true
    ragdoll.PhysgunDisabled = true

    for _, bodygroup in ipairs(ply:GetBodyGroups()) do
        ragdoll:SetBodygroup(bodygroup.id, ply:GetBodygroup(bodygroup.id))
    end

    -- Une petite impulsion permet au corps de basculer depuis sa pose debout.
    local root = ragdoll:GetPhysicsObjectNum(0)
    if IsValid(root) then root:SetVelocity(-ply:GetForward() * 45) end

    return ragdoll
end

-- Neutralise le joueur (Player, durées en secondes) ; retourne le corps d'affichage, si créé.
function LD_Taser.Stun(ply, knockdownTime, recoveryTime)
    if LD_Taser.IsImmune(ply) then return end

    ply:SetNWFloat(stunKey, CurTime() + knockdownTime + recoveryTime)

    local ragdoll = createRagdoll(ply)
    if not IsValid(ragdoll) then return end

    ply:SetNWEntity(ragdollKey, ragdoll)
    SafeRemoveEntityDelayed(ragdoll, knockdownTime)
    return ragdoll
end

-- Retire l'effet et son corps temporaire (Player).
local function clearStun(ply)
    local ragdoll = ply:GetNWEntity(ragdollKey)
    if IsValid(ragdoll) then SafeRemoveEntity(ragdoll) end
    if ply:GetNWFloat(stunKey, 0) == 0 then return end

    ply:SetNWFloat(stunKey, 0)
    ply:SetNWEntity(ragdollKey, NULL)
end

hook.Add("PostPlayerDeath", "LD_Taser.ClearStun", clearStun)
hook.Add("PlayerSpawn", "LD_Taser.ClearStun", clearStun)
hook.Add("PlayerDisconnected", "LD_Taser.ClearStun", clearStun)
hook.Add("OnPlayerChangedTeam", "LD_Taser.ClearStun", clearStun)

-- Bloque le jet d'arme DarkRP (Player) ; retourne false si neutralisé.
hook.Add("canDropWeapon", "LD_Taser.BlockDrop", function(ply)
    if LD_Taser.IsStunned(ply) then return false end
end)

-- Le serveur monte les fichiers locaux. Les clients reçoivent les ressources via le Workshop.
resource.AddWorkshop("1729622779")

