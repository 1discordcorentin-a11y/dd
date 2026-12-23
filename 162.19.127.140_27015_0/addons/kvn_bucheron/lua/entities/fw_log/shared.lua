-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_log")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Log"

function ENT:SetupFWData()
	self:NetworkVar("String", 0, "Species")
	self:NetworkVar("Int", 0, "Quality")
	self:NetworkVar("Int", 1, "LogWeight")

	self:NetworkVar("Vector", 0, "DropFrom")
	self:NetworkVar("Float", 0, "DropAt")
	self:NetworkVar("Bool", 0, "Split")
	self:NetworkVar("String", 1, "Defect")
end

