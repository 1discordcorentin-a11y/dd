-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_tree/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_tree")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupFWData()
	self:NetworkVar("String", 0, "Species")
	self:NetworkVar("Int", 0, "Quality")
	self:NetworkVar("Int", 1, "Stage")
	self:NetworkVar("Int", 2, "TreeHealth")
	self:NetworkVar("Int", 3, "MaxTreeHealth")
	self:NetworkVar("Float", 0, "NotchYaw")
	self:NetworkVar("Float", 1, "LastHit")
	self:NetworkVar("Float", 2, "NotchCut")
	self:NetworkVar("Float", 3, "BackCut")
	self:NetworkVar("Int", 4, "Variant")
end

