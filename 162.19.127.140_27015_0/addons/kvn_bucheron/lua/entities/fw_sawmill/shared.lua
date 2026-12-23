-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sawmill/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_machine_base"
ENT.PrintName = FW.L("ent_sawmill")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Sawmill"


ENT.EntryPoint = Vector(4, -39.6, 39.2)
ENT.EntryAngle = Angle(0, 90, 0)

