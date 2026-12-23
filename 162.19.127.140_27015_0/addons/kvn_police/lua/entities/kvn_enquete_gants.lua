-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_enquete_gants.lua







AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gants"
ENT.Spawnable = false

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props_junk/cardboard_box004a.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
	end

	function ENT:Use(ply)
		if self.Pris or not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
		if ply:GetPos():DistToSqr(self:GetPos()) > 120 * 120 then return end
		self.Pris = true
		local en = KvnPolice and KvnPolice.Enquete
		local d = en and en.Config.DureeGants or 1200
		ply.KvnEnqGantsFin = CurTime() + d
		ply:EmitSound("physics/cardboard/cardboard_box_impact_soft2.wav", 60)
		if KvnPolice and KvnPolice.Notifier then
			KvnPolice.Notifier(ply, "succes", "Gants enfilés : " .. math.floor(d / 60) .. " min, ou jusqu'à ta mort.")
		end
		SafeRemoveEntityDelayed(self, 0)
	end
	return
end

function ENT:Draw()
	self:DrawModel()
end

