-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_camp_spell/shared.lua
ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.Base = "base_anim"
ENT.PrintName = "Sort de camp"
ENT.Author = "Aeris"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "SpellType")
end

