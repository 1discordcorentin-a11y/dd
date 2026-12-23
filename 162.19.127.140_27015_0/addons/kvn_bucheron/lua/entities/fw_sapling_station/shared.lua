-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sapling_station/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_sapling_station")
ENT.Category = FW.L("category")

ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "SaplingStation"

