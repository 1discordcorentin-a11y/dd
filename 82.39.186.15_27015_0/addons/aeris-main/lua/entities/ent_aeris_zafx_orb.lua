-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_zafx_orb.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Projectile Z-A"
ENT.Spawnable = false

function ENT:Initialize()
	self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_NONE)
	self:DrawShadow(false)
end

function ENT:Draw()
end

