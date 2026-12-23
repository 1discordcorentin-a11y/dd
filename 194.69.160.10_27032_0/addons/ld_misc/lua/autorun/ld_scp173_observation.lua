-- oink.industries
-- lua source: addons/ld_misc/lua/autorun/ld_scp173_observation.lua
if SERVER then AddCSLuaFile() end

local lookedKey = "guthscp173:looked"
local angleKey = "guthscp173:eye_angles"
local hookID = "LD.SCP173.Observation"
local statueClass = "ld_scp173_frozen_model"
local zeroVelocity = Vector(0, 0, 0)

local statueEntity = {
    Type = "anim",
    Base = "base_anim",
    Spawnable = false,
}

if CLIENT then
    -- Affiche la statue aux observateurs et en troisieme personne (-> nil).
    ---@param self Entity
    function statueEntity.Draw(self)
        local ply = self:GetNWEntity("LD.SCP173.Source")
        if not IsValid(ply) then return end
        local viewer = LocalPlayer()
        if IsValid(viewer) then
            if ply == viewer and not viewer:ShouldDrawLocalPlayer() then return end
            if viewer:GetObserverMode() == OBS_MODE_IN_EYE and viewer:GetObserverTarget() == ply then return end
        end
        self:DrawModel()
    end
end

scripted_ents.Register(statueEntity, statueClass)

-- Ignore les modes de deplacement geres par une autre mecanique (Player -> boolean).
local function canFreeze(ply)
    return ply:Alive() and not ply:GetNWBool("IsInCage", false)
        and ply:GetMoveType() ~= MOVETYPE_NOCLIP and not ply:InVehicle()
end

-- Identifie une statue immobilisee par le regard (Player -> boolean).
local function isFrozen(ply)
    return ply:GetNWBool(lookedKey, false) and canFreeze(ply)
end

hook.Remove("Move", hookID)
hook.Remove("CalcMainActivity", hookID)

if SERVER then
    -- Restaure le type de mouvement pris en charge par ce fichier (Player -> nil).
    local function releaseMovement(ply)
        local previous = ply.LDSCP173PreviousMoveType
        if previous == nil then return end
        ply.LDSCP173PreviousMoveType = nil
        if ply:Alive() and not ply:GetNWBool("IsInCage", false) and ply:GetMoveType() == MOVETYPE_NONE then
            ply:SetMoveType(previous)
        end
    end

    -- Retire la statue et rend au joueur son mode de rendu precedent (Player -> nil).
    local function removeStatue(ply)
        local statue = ply.LDSCP173Statue
        if IsValid(statue) then statue:Remove() end
        ply.LDSCP173Statue = nil
        local mode = ply.LDSCP173PreviousRenderMode
        ply.LDSCP173PreviousRenderMode = nil
        if mode ~= nil then
            ply:SetNWEntity("LD.SCP173.Statue", NULL)
            if ply:GetRenderMode() == RENDERMODE_NONE then ply:SetRenderMode(mode) end
        end
    end

    -- Cree un modele statique sans collision avec la pose et l'orientation initiales (Player, Vector -> nil).
    local function createStatue(ply, pos)
        local statue = ents.Create(statueClass)
        if not IsValid(statue) then return end
        local angle = ply:GetNWAngle(angleKey, ply:EyeAngles())
        statue:SetModel(ply:GetModel())
        statue:SetPos(pos)
        statue:SetAngles(Angle(0, angle.y, 0))
        statue:Spawn()
        statue:SetMoveType(MOVETYPE_NONE)
        statue:SetSolid(SOLID_NONE)
        statue:SetNWEntity("LD.SCP173.Source", ply)
        statue:SetModelScale(ply:GetModelScale(), 0)
        statue:SetSkin(ply:GetSkin())
        statue:SetColor(ply:GetColor())
        statue:SetMaterial(ply:GetMaterial())
        for index = 0, ply:GetNumBodyGroups() - 1 do
            statue:SetBodygroup(index, ply:GetBodygroup(index))
        end
        local sequence = statue:SelectWeightedSequence(ACT_HL2MP_IDLE)
        statue:ResetSequence(sequence >= 0 and sequence or ply:GetSequence())
        statue:SetCycle(0)
        statue:SetPlaybackRate(0)

        ply:DeleteOnRemove(statue)
        ply.LDSCP173Statue = statue
        ply.LDSCP173PreviousRenderMode = ply:GetRenderMode()
        ply:SetNWEntity("LD.SCP173.Statue", statue)
        ply:SetRenderMode(RENDERMODE_NONE)
    end

    local tracked = {}
    for _, ply in ipairs(player.GetAll()) do
        if ply.LDSCP173PreviousMoveType ~= nil or ply.LDSCP173PreviousRenderMode ~= nil then tracked[ply] = true end
    end

    -- Maintient la statue pendant un clignement, tant que le joueur reste sur place.
    local function syncObserved(ply)
        local frozen = isFrozen(ply)
        if frozen then
            tracked[ply] = true
            local moveType = ply:GetMoveType()
            if moveType == MOVETYPE_WALK or moveType == MOVETYPE_LADDER then
                ply.LDSCP173PreviousMoveType = moveType
                ply:SetLocalVelocity(zeroVelocity)
                ply:SetMoveType(MOVETYPE_NONE)
            end
        else
            releaseMovement(ply)
        end

        if not frozen and ply.LDSCP173PreviousRenderMode == nil then
            tracked[ply] = nil
            return
        end
        local pos = ply:GetPos()
        local statue = ply.LDSCP173Statue
        local canShow = canFreeze(ply) and not ply:GetNoDraw() and ply:HasWeapon("guthscp_173")
        if IsValid(statue) and canShow and statue:GetModel() == ply:GetModel()
            and statue:GetPos():DistToSqr(pos) <= 1 then return end

        removeStatue(ply)
        if frozen and canShow then createStatue(ply, pos) end
        if not frozen then tracked[ply] = nil end
    end

    -- Utilise le filtre Guth des porteurs de SCP-173, et termine les états déjà engagés.
    hook.Add("Tick", hookID, function()
        local module = guthscp and guthscp.modules and guthscp.modules.guthscp173
        local filter = module and module.filter
        if not filter or not module.get_scps_173 then
            for _, ply in ipairs(player.GetAll()) do syncObserved(ply) end
            return
        end

        if filter:get_count() > 0 then
            for _, ply in ipairs(module.get_scps_173()) do
                if IsValid(ply) then syncObserved(ply) end
            end
        end
        for ply in pairs(tracked) do
            if not IsValid(ply) then
                tracked[ply] = nil
            elseif not filter:is_in(ply) then
                syncObserved(ply)
            end
        end
    end)

    hook.Add("DoPlayerDeath", hookID, removeStatue)
    hook.Add("PlayerDisconnected", hookID, function(ply) tracked[ply] = nil end)
end

-- Teste le champ de vision et la ligne de vue depuis les yeux (Entity, Player -> boolean).
local function isLookingAt(ply, scp)
    if not IsValid(ply) or not IsValid(scp) then return false end
    if CLIENT and not ply:IsPlayer() then return false end

    local eye = ply:EyePos()
    local aim = ply:GetAimVector()
    local fov = (ply:IsPlayer() and ply:GetFOV() or 90) + 25
    local threshold = math.max(0, math.cos(math.rad(fov / 2)))
    -- Calcule les points suivants uniquement si le premier n'est pas visible.
    -- La majorité des tests hors champ n'a besoin d'aucune table de trace.
    local sight
    for index = 1, 3 do
        local point
        if index == 1 then
            point = scp:WorldSpaceCenter()
        elseif index == 2 then
            point = scp:EyePos()
        else
            point = scp:GetPos()
        end
        if aim:Dot((point - eye):GetNormalized()) <= threshold then continue end
        sight = sight or {start = eye, filter = {ply, scp}, mask = MASK_VISIBLE}
        sight.endpos = point
        if not util.TraceLine(sight).Hit then return true end
    end
    return false
end

if CLIENT then
    hook.Remove("PostPlayerDraw", hookID)
    hook.Remove("EntityRemoved", hookID)
    hook.Remove("Think", hookID)
    for _, ply in ipairs(player.GetAll()) do
        local statue = ply.LDSCP173Statue
        if IsValid(statue) then statue:Remove() end
        ply.LDSCP173Statue = nil
    end
end

-- Installe les adaptations a chaque chargement de GuthSCP-173 (-> nil).
local function install()
    local guth = _G.guthscp
    local module = guth and guth.modules and guth.modules.guthscp173
    if not module or not module.is_scp_173 then return end

    module.is_looking_at = isLookingAt
    if CLIENT then
        hook.Add("PrePlayerDraw", "guthscp173:eye_angle", function(ply)
            if IsValid(ply:GetNWEntity("LD.SCP173.Statue")) then return true end
            if not module.is_scp_173(ply) then return end
            local angle = ply:GetNWAngle(angleKey, ply:EyeAngles())
            ply:SetRenderAngles(Angle(0, angle.y, 0))
        end)
    end
end

install()
timer.Simple(0, install)
hook.Add("InitPostEntity", hookID, install)
hook.Add("OnReloaded", hookID, install)
hook.Add("guthscp.config:applied", hookID, function(id)
    if id == "guthscp173" then timer.Simple(0, install) end
end)

