-- oink.industries
-- lua source: addons/aeris-main/lua/entities/steel_gear/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Meulage Engrenage"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AdminSpawnable = false

ENT.SpinSpeed = 720
ENT.HaloParticle = "normal_projectile_copy"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "SpinSide")
end

