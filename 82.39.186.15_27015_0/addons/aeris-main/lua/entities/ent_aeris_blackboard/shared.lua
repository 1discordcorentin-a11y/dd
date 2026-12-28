-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_blackboard/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Tableau d'école"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.Category = "Aeris - Académie"
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Key")
	self:NetworkVar("Int", 0, "Mode")
end

