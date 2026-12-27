-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_heli_line/shared.lua
-- Corde lisse. L'origine de l'entité est le bout bas de la corde.
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Corde lisse"
ENT.Spawnable = false
ENT.mrpHeliLine = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Vehicle")
	self:NetworkVar("Int", 0, "Slot")
	self:NetworkVar("Float", 0, "Length")
	self:NetworkVar("Float", 1, "CutAt")
	self:NetworkVar("Bool", 0, "Grounded")
end

function ENT:GetAnchor()
	local vehicle = self:GetVehicle()
	local spec = ParadoxMRP.Heliborne.Spec(vehicle)

	if not spec then return self:GetPos() end

	return vehicle:LocalToWorld(spec.ropes[self:GetSlot()])
end

