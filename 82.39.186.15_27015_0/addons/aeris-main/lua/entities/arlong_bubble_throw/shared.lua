-- oink.industries
-- lua source: addons/aeris-main/lua/entities/arlong_bubble_throw/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Arlong Bubble"
ENT.Author = "Kojin"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Particle")
end

