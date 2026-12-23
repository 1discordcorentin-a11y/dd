-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_refiner/shared.lua




local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_machine_base"
ENT.PrintName = FW.L("ent_refiner")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "Refiner"


ENT.EntryPoint = Vector(0, -40, 27.6)
ENT.EntryAngle = Angle(0, 90, 0)

