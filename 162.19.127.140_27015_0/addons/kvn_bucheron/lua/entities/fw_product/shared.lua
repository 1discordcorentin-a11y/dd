-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_product/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_product")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupFWData()
	self:NetworkVar("String", 0, "RecipeID")
	self:NetworkVar("Int", 0, "Quality")
end

