-- oink.industries
-- lua source: addons/bspp_lance/lua/entities/bspp_extincteur_pose.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Extincteur"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.EstExtincteurBsppLance = true

local CONFIG = BsppLance.Config

local BOITES = {
	eau = {Vector(-6.7, -3.5, -21.4), Vector(0.3, 3.5, 0)},
	poudre = {Vector(-5.9, -2.7, -16), Vector(-0.5, 2.7, 0)},
}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Genre")
	self:NetworkVar("Float", 0, "Charge")
end

function ENT:Infos()
	return CONFIG.Extincteurs[self:GetGenre()] or CONFIG.Extincteurs[1]
end

function ENT:Initialize()
	if SERVER and self:GetGenre() == 0 then self:SetGenre(self.IndexGenre or 1) end

	local boite = BOITES[self:Infos().id]
	self:DrawShadow(false)

	if CLIENT then
		self:SetRenderBounds(boite[1] * 1.4, boite[2] + Vector(6, 6, 6))

		return
	end

	self:SetCharge(1)
	self:SetModel("models/props_junk/popcan01a.mdl")
	self:PhysicsInitBox(boite[1], boite[2], "metal")
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
	self:SetUseType(SIMPLE_USE)

	local phys = self:GetPhysicsObject()

	if IsValid(phys) then
		phys:SetMaterial("gmod_silent")
		phys:SetMass(10)
		phys:SetDamping(0.3, 6)
		phys:Wake()
	end
end

if CLIENT then
	function ENT:Draw()
		BsppLance.DessinerExtincteur(self:Infos().id, self:GetPos(), self:GetAngles(), true)
	end

	return
end

function ENT:SpawnFunction(ply, trace, classe)
	if not trace.Hit then return end

	local ent = ents.Create(classe)
	ent:SetPos(trace.HitPos + trace.HitNormal * 24)
	ent:SetAngles(Angle(0, ply:EyeAngles().y + 90, 0))
	ent:Spawn()
	ent:Activate()

	return ent
end

function ENT:Use(ply)
	if not ply:IsPlayer() then return end
	if not CONFIG.ExtincteurPourTous and not BsppLance.PeutUtiliser(ply) then return end
	if not BsppLance.DonnerExtincteur(ply, self:GetGenre(), self:GetCharge(), self.pompe) then return end

	self.transfere = true
	self:Remove()
end

function ENT:OnRemove()
	BsppLance.RendreExtincteur(self)
end

