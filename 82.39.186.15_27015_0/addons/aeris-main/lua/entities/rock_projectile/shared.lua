-- oink.industries
-- lua source: addons/aeris-main/lua/entities/rock_projectile/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pierre"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "FadeStart")
	self:NetworkVar("Float", 1, "FadeDuration")
end

