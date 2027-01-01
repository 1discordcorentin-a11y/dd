-- oink.industries
-- lua source: addons/bspp_lance/lua/entities/bspp_lance_borne.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Borne incendie"
ENT.Category = "Sapeurs-Pompiers de Paris"
ENT.Spawnable = true
ENT.AdminOnly = true

local MODELE = "models/john/borne_incendie.mdl"

local PIED = Vector(-19, 1, 0)

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Invisible")
end

function BsppLance.PlacerPied(pos, ang)
	return (LocalToWorld(-PIED, angle_zero, pos, ang))
end

function ENT:SpawnFunction(ply, trace, classe)
	if not trace.Hit then return end

	local ang = Angle(0, ply:EyeAngles().y - 90, 0)
	local borne = ents.Create(classe)
	borne:SetPos(BsppLance.PlacerPied(trace.HitPos, ang))
	borne:SetAngles(ang)
	borne:Spawn()

	return borne
end

function ENT:Initialize()
	BsppLance.Bornes[self] = true
	if CLIENT then return end

	self:SetModel(MODELE)
	self:DrawShadow(not self:GetInvisible())
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)

	local phys = self:GetPhysicsObject()
	if IsValid(phys) then phys:EnableMotion(false) end

	if self:GetInvisible() then self:SetNotSolid(true) end
end

function ENT:UpdateTransmitState()
	return TRANSMIT_ALWAYS
end

function ENT:OnRemove()
	BsppLance.Bornes[self] = nil
end

if CLIENT then
	function ENT:Draw(flags)
		if not self:GetInvisible() then self:DrawModel(flags) end
	end
end

