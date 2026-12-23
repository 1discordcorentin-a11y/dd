-- oink.industries
-- lua source: addons/kvn_noel/lua/entities/kvn_noel_glace.lua










AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Glace de Noël"
ENT.Spawnable = false
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.KavenNePasSupprimer = true

if SERVER then
	function ENT:Configurer(mn, mx, matiere)
		local centre = (mn + mx) * 0.5
		self:SetPos(centre)
		self.kvnMin, self.kvnMax = mn - centre, mx - centre
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:PhysicsInitBox(self.kvnMin, self.kvnMax)
		local ph = self:GetPhysicsObject()
		if IsValid(ph) then
			ph:EnableMotion(false)
			ph:SetMaterial(matiere or "ice")
		end
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(self.kvnMin, self.kvnMax)
		self:SetNoDraw(true)
		self:DrawShadow(false)
	end

	function ENT:OnTakeDamage() end
	function ENT:CanTool() return false end
	function ENT:UpdateTransmitState() return TRANSMIT_PVS end
	return
end

function ENT:Draw() end

