-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_base/shared.lua







local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = FW.L("ent_base")
ENT.Category = FW.L("category")
ENT.Author = "ForestWorks"

ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "FWOwner")
	self:SetupFWData()
end

function ENT:SetupFWData()
end

function ENT:CanTool(ply)
	return IsValid(ply) and ply:IsSuperAdmin()
end


function ENT:Getowning_ent()
	return self:GetFWOwner()
end

function ENT:Setowning_ent(ply)
	self:SetFWOwner(ply)
end

