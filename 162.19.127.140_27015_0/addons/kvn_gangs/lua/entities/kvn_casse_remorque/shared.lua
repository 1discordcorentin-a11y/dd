-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_casse_remorque/shared.lua







ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Remorque (casse)"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true



function ENT:Collisions()
	local g = self:GetNW2Int("Graine", -1)
	if g < 0 then return false end
	if self.kvnCollisions == g then return true end
	self.kvnCollisions = g
	self:PhysicsInitMultiConvex(KvnGangs.Scn.BoitesRemorque(g))
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_NONE)
	self:EnableCustomCollisions(true)
	local p = self:GetPhysicsObject()
	if IsValid(p) then
		p:EnableMotion(false)
		p:SetMaterial("metal")
	end
	return true
end

