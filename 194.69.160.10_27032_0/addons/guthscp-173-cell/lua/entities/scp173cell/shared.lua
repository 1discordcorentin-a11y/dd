-- oink.industries
-- lua source: addons/guthscp-173-cell/lua/entities/scp173cell/shared.lua

ENT.Base = "base_gmodentity"
ENT.Type = "anim"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.PrintName = "SCP-173 Cell [Universal]" 
ENT.Category = "SCP"
ENT.Author = "VechniyRabotnik and Isaac"

function ENT:GetIsOccupied()
    return self:GetNWBool("IsOccupied", false)
end

function ENT:SetIsOccupied(value)
    self:SetNWBool("IsOccupied", value)
end

function ENT:SetOccupyingPlayer(player)
    self:SetNWEntity("OccupyingPlayer", player) 
end

function ENT:GetOccupyingPlayer()
    return self:GetNWEntity("OccupyingPlayer")  
end
