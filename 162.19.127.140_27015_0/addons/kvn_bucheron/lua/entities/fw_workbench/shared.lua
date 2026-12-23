-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_workbench/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_machine_base"
ENT.PrintName = FW.L("ent_workbench")
ENT.Category = FW.L("category")

ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Workbench"

