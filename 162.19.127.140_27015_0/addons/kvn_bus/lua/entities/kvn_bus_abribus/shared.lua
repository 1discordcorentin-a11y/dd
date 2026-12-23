-- oink.industries
-- lua source: addons/kvn_bus/lua/entities/kvn_bus_abribus/shared.lua


ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Abribus"
ENT.Author = "KAVEN"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Arret")
end

