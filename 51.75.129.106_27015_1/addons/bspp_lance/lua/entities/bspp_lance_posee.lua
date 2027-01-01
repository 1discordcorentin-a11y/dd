-- oink.industries
-- lua source: addons/bspp_lance/lua/entities/bspp_lance_posee.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Lance posée"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

local LANCE_MINS, LANCE_MAXS = Vector(-11, -2.6, -7.5), Vector(7.7, 2.6, 6)
local RACCORD_MINS, RACCORD_MAXS = Vector(-3.5, -4.5, -4.5), Vector(3.5, 4.5, 4.5)

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Tuyau")
end

function ENT:EstAlimentation()
	local tuyau = self:GetTuyau()

	return IsValid(tuyau) and tuyau:EstAlimentation()
end

function ENT:Initialize()
	BsppLance.Posees[self] = true
	self:DrawShadow(false)

	if CLIENT then
		self:SetRenderBounds(LANCE_MINS * 2, LANCE_MAXS * 2)

		return
	end

	local alimentation = self:EstAlimentation()
	self:SetModel("models/props_junk/popcan01a.mdl")
	self:PhysicsInitBox(
		alimentation and RACCORD_MINS or LANCE_MINS,
		alimentation and RACCORD_MAXS or LANCE_MAXS,
		"metal"
	)
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

	local phys = self:GetPhysicsObject()

	if IsValid(phys) then
		phys:SetMass(12)
		phys:SetDamping(0.4, 3)
		phys:Wake()
	end
end

function ENT:OnRemove()
	BsppLance.Posees[self] = nil
end

if CLIENT then
	function ENT:Draw()
		local objet = self:EstAlimentation() and "alimentation" or "lance"
		BsppLance.DessinerObjet(objet, self:GetPos(), self:GetAngles())
	end
end

