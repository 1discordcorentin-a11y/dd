-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_balloon_sign/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Panneau de la montgolfière"
ENT.Author = "Aeris"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Line")
	self:NetworkVar("Int", 1, "Dock")
end

