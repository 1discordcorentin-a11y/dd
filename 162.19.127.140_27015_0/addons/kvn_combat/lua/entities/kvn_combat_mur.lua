-- oink.industries
-- lua source: addons/kvn_combat/lua/entities/kvn_combat_mur.lua







AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mur du ring"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}


local MODELE = "models/hunter/blocks/cube025x025x025.mdl"

function ENT:Initialize()
	if SERVER then
		self:SetModel(MODELE)
		self:SetSolid(SOLID_BBOX)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetCollisionBounds(self.KvnMin or Vector(-4, -4, -72), self.KvnMax or Vector(4, 4, 72))
	else
		self:SetRenderBounds(self:OBBMins(), self:OBBMaxs())
	end
	self:DrawShadow(false)
end

function ENT:CanProperty()
	return false
end

function ENT:CanTool()
	return false
end

if SERVER then
	function ENT:UpdateTransmitState()
		return TRANSMIT_PVS
	end

	function ENT:OnTakeDamage() end

	function ENT:GravGunPickupAllowed()
		return false
	end

	function ENT:GravGunPunt()
		return false
	end
else
	function ENT:Draw() end

	function ENT:DrawTranslucent() end
end

