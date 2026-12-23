-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_plank_bundle/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_bundle")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "PlankBundle"

function ENT:SetupFWData()
	self:NetworkVar("String", 0, "ItemID")
	self:NetworkVar("Int", 0, "Quality")
	self:NetworkVar("Int", 1, "PlankCount")

	self:NetworkVar("Vector", 0, "DropFrom")
	self:NetworkVar("Float", 0, "DropAt")
end

